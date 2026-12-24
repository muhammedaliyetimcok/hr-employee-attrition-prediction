default_data_path <- file.path("data", "WA_Fn-UseC_-HR-Employee-Attrition.csv")

packages <- c("rpart", "rpart.plot", "caret", "randomForest", "corrplot", "e1071")

check_dependencies <- function() {
  missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) {
    stop("Install missing R packages: ", paste(missing, collapse = ", "), call. = FALSE)
  }
}

read_attrition <- function(path) {
  if (!file.exists(path)) stop("Data file not found: ", path, call. = FALSE)
  data <- read.csv(path, fileEncoding = "UTF-8-BOM", stringsAsFactors = FALSE)
  if (!"Attrition" %in% names(data) || !all(data$Attrition %in% c("No", "Yes"))) {
    stop("Attrition must contain only No and Yes.", call. = FALSE)
  }
  if (anyNA(data) || any(!vapply(data, function(x) {
    !is.numeric(x) || all(is.finite(x))
  }, logical(1)))) {
    stop("Input contains missing or non-finite values.", call. = FALSE)
  }
  data$Attrition <- factor(data$Attrition, levels = c("No", "Yes"))
  if (any(table(data$Attrition) < 4L)) {
    stop("Each outcome class must have at least four rows.", call. = FALSE)
  }
  data
}

prepare_split <- function(data, seed = 123L) {
  set.seed(seed)
  train_index <- as.vector(caret::createDataPartition(data$Attrition, p = 0.7, list = FALSE))
  train <- data[train_index, , drop = FALSE]
  test <- data[-train_index, , drop = FALSE]

  excluded <- c("EmployeeNumber", "EmployeeCount", "Over18", "StandardHours")
  features <- setdiff(names(train), c("Attrition", excluded))
  features <- features[vapply(train[features], function(x) length(unique(x)) > 1L, logical(1))]
  if (length(features) < 2L) stop("At least two nonconstant predictors are required.", call. = FALSE)
  columns <- c("Attrition", features)
  train <- train[columns]
  test <- test[columns]

  for (feature in features) {
    if (is.character(train[[feature]]) || is.factor(train[[feature]])) {
      train[[feature]] <- factor(train[[feature]])
      unseen <- setdiff(unique(as.character(test[[feature]])), levels(train[[feature]]))
      if (length(unseen)) {
        stop("Unseen categories in test predictor: ", feature, call. = FALSE)
      }
      test[[feature]] <- factor(test[[feature]], levels = levels(train[[feature]]))
    }
  }

  if (any(table(train$Attrition) == 0L) || any(table(test$Attrition) == 0L)) {
    stop("Both outcome classes must be represented in both partitions.", call. = FALSE)
  }

  list(train = train, test = test, train_index = train_index,
       test_index = setdiff(seq_len(nrow(data)), train_index))
}

score_predictions <- function(model_name, prediction, actual) {
  predicted <- factor(prediction, levels = c("No", "Yes"))
  actual <- factor(actual, levels = c("No", "Yes"))
  if (length(predicted) != length(actual) || !length(actual) ||
      anyNA(predicted) || anyNA(actual)) {
    stop("Predictions and outcomes must be nonempty, aligned No/Yes values.", call. = FALSE)
  }
  matrix <- table(Predicted = predicted, Actual = actual)
  tp <- matrix["Yes", "Yes"]
  tn <- matrix["No", "No"]
  fp <- matrix["Yes", "No"]
  fn <- matrix["No", "Yes"]
  ratio <- function(num, den) if (den == 0) NA_real_ else num / den
  sensitivity <- ratio(tp, tp + fn)
  specificity <- ratio(tn, tn + fp)
  data.frame(
    Model = model_name, Accuracy = ratio(tp + tn, sum(matrix)),
    Sensitivity = sensitivity, Specificity = specificity,
    BalancedAccuracy = mean(c(sensitivity, specificity)),
    Precision = ratio(tp, tp + fp), F1 = ratio(2 * tp, 2 * tp + fp + fn),
    TP = as.integer(tp), TN = as.integer(tn), FP = as.integer(fp), FN = as.integer(fn)
  )
}

save_plot <- function(path, draw) {
  grDevices::png(path, width = 1500, height = 1000, res = 130)
  on.exit(grDevices::dev.off())
  draw()
}

run_analysis <- function(input_path = default_data_path, output_dir = "outputs", seed = 123L) {
  check_dependencies()
  data <- read_attrition(input_path)
  split <- prepare_split(data, seed)
  train <- split$train
  test <- split$test

  set.seed(seed)
  tree <- rpart::rpart(Attrition ~ ., data = train, method = "class")
  forest <- randomForest::randomForest(Attrition ~ ., data = train, ntree = 100, importance = TRUE)
  bayes <- e1071::naiveBayes(Attrition ~ ., data = train, laplace = 1)

  majority <- names(which.max(table(train$Attrition)))
  predictions <- list(
    "Majority baseline" = rep(majority, nrow(test)),
    "Decision Tree" = predict(tree, test, type = "class"),
    "Random Forest" = predict(forest, test),
    "Naive Bayes" = predict(bayes, test)
  )

  results <- do.call(rbind, lapply(names(predictions), function(name) {
    score_predictions(name, predictions[[name]], test$Attrition)
  }))
  rownames(results) <- NULL

  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  write.csv(results, file.path(output_dir, "metrics.csv"), row.names = FALSE)
  write.csv(data.frame(
    Partition = c("Train", "Test"), Rows = c(nrow(train), nrow(test)),
    AttritionRate = c(mean(train$Attrition == "Yes"), mean(test$Attrition == "Yes"))
  ), file.path(output_dir, "partition_summary.csv"), row.names = FALSE)
  writeLines(c(paste("Seed:", seed), capture.output(sessionInfo())),
             file.path(output_dir, "session_info.txt"))

  numeric_train <- train[vapply(train, is.numeric, logical(1))]
  if (ncol(numeric_train) >= 2L) {
    save_plot(file.path(output_dir, "korelasyon_matrisi.png"), function() {
      corrplot::corrplot(cor(numeric_train), method = "color", type = "upper",
                         tl.col = "black", tl.cex = 0.6)
    })
  }
  save_plot(file.path(output_dir, "karar_agaci.png"), function() {
    rpart.plot::rpart.plot(tree, main = "Decision tree", extra = 104)
  })
  save_plot(file.path(output_dir, "degisken_onem_duzeyleri.png"), function() {
    randomForest::varImpPlot(forest, type = 2, main = "Random Forest feature importance")
  })

  print(results, row.names = FALSE, digits = 3)
  invisible(list(metrics = results, split = split))
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) > 2L) stop("Usage: Rscript src/veri_madenciligi_kodlari.R [input.csv] [output_directory]")
  input <- if (length(args) >= 1L) args[1] else default_data_path
  output <- if (length(args) == 2L) args[2] else "outputs"
  run_analysis(input, output)
}
