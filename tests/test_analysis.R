source("src/veri_madenciligi_kodlari.R")

expect_error <- function(expr, pattern) {
  error <- tryCatch({ force(expr); NULL }, error = identity)
  stopifnot(inherits(error, "error"), grepl(pattern, conditionMessage(error)))
}

data <- read_attrition(default_data_path)
stopifnot(nrow(data) == 1470L, ncol(data) == 35L)
first <- prepare_split(data)
second <- prepare_split(data)
stopifnot(
  identical(first$train_index, second$train_index),
  length(intersect(first$train_index, first$test_index)) == 0L,
  identical(sort(c(first$train_index, first$test_index)), seq_len(nrow(data))),
  abs(nrow(first$train) / nrow(data) - 0.7) < 0.01,
  identical(names(first$train), names(first$test)),
  !any(c("EmployeeNumber", "EmployeeCount", "Over18", "StandardHours") %in% names(first$train)),
  all(table(first$train$Attrition) > 0L),
  all(table(first$test$Attrition) > 0L),
  abs(mean(first$train$Attrition == "Yes") - mean(first$test$Attrition == "Yes")) < 0.01
)

for (feature in names(first$train)[vapply(first$train, is.factor, logical(1))]) {
  stopifnot(identical(levels(first$train[[feature]]), levels(first$test[[feature]])))
}

actual <- c("Yes", "Yes", "No", "No")
predicted <- c("Yes", "No", "No", "No")
score <- score_predictions("Example", predicted, actual)
stopifnot(
  score$TP == 1L, score$TN == 2L, score$FP == 0L, score$FN == 1L,
  score$Accuracy == 0.75, score$Sensitivity == 0.5, score$Specificity == 1,
  score$BalancedAccuracy == 0.75, score$Precision == 1,
  isTRUE(all.equal(score$F1, 2 / 3))
)
expect_error(score_predictions("Invalid", c("Maybe", "No"), c("Yes", "No")), "aligned")
expect_error(read_attrition("missing.csv"), "Data file not found")

invalid <- tempfile(fileext = ".csv")
write.csv(data.frame(Attrition = c("Yes", "Maybe")), invalid, row.names = FALSE)
expect_error(read_attrition(invalid), "Attrition must contain")
unlink(invalid)

args <- commandArgs(trailingOnly = TRUE)
output <- if (length(args)) args[1] else "outputs"
metrics <- read.csv(file.path(output, "metrics.csv"))
partitions <- read.csv(file.path(output, "partition_summary.csv"))
stopifnot(
  identical(metrics$Model, c("Majority baseline", "Decision Tree", "Random Forest", "Naive Bayes")),
  all(metrics$TP + metrics$TN + metrics$FP + metrics$FN == nrow(first$test)),
  all(metrics$Accuracy >= 0 & metrics$Accuracy <= 1),
  all(metrics$Sensitivity >= 0 & metrics$Sensitivity <= 1),
  all(metrics$Specificity >= 0 & metrics$Specificity <= 1),
  all(is.finite(metrics$BalancedAccuracy)),
  isTRUE(all.equal(metrics$Accuracy, (metrics$TP + metrics$TN) / nrow(first$test))),
  identical(as.integer(partitions$Rows), c(nrow(first$train), nrow(first$test))),
  metrics$Sensitivity[1] == 0, metrics$Specificity[1] == 1
)

files <- file.path(output, c("metrics.csv", "partition_summary.csv", "session_info.txt",
                            "korelasyon_matrisi.png", "karar_agaci.png", "degisken_onem_duzeyleri.png"))
stopifnot(all(file.exists(files)), all(file.info(files)$size > 0))
cat("Input, stratified split, metrics and CLI output checks passed.\n")
