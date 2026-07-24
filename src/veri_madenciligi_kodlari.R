if(!require(rpart)) install.packages("rpart")
if(!require(rpart.plot)) install.packages("rpart.plot")
if(!require(caret)) install.packages("caret")
if(!require(randomForest)) install.packages("randomForest") 
if(!require(corrplot)) install.packages("corrplot")        
if(!require(ggplot2)) install.packages("ggplot2")
if(!require(e1071)) install.packages("e1071")

library(rpart)
library(rpart.plot)
library(caret)
library(randomForest)
library(corrplot)
library(ggplot2)
library(e1071)

print("Veri setini seçiniz (WA_Fn-UseC_-HR-Employee-Attrition.csv)...")
dosya_yolu <- file.choose()
veri <- read.csv(dosya_yolu)

veri$EmployeeCount <- NULL
veri$Over18 <- NULL
veri$StandardHours <- NULL
veri$EmployeeNumber <- NULL

veri$Attrition <- as.factor(veri$Attrition)
veri[sapply(veri, is.character)] <- lapply(veri[sapply(veri, is.character)], as.factor)

sayisal_veri <- veri[sapply(veri, is.numeric)]
korelasyon <- cor(sayisal_veri)

corrplot(korelasyon, method = "color", type = "upper", 
         tl.col = "black", tl.cex = 0.6, main = "Değişkenler Arası İlişki Matrisi")

set.seed(123)
indeks <- createDataPartition(veri$Attrition, p = 0.7, list = FALSE)
egitim <- veri[indeks, ]
test <- veri[-indeks, ]

print("Model 1: Karar Ağacı kuruluyor...")
model_tree <- rpart(Attrition ~ ., data = egitim, method = "class")
rpart.plot(model_tree, main = "Karar Ağacı Modeli", extra = 104)
pred_tree <- predict(model_tree, test, type = "class")

print("Model 2: Random Forest kuruluyor (Biraz sürebilir)...")
model_rf <- randomForest(Attrition ~ ., data = egitim, ntree = 100)

varImpPlot(model_rf, main = "Hangi Faktörler İstifayı Tetikliyor?") 
pred_rf <- predict(model_rf, test)

print("Model 3: Naive Bayes kuruluyor...")
model_nb <- naiveBayes(Attrition ~ ., data = egitim)
pred_nb <- predict(model_nb, test)

9cm_tree <- confusionMatrix(pred_tree, test$Attrition, positive = "Yes")
cm_rf <- confusionMatrix(pred_rf, test$Attrition, positive = "Yes")
cm_nb <- confusionMatrix(pred_nb, test$Attrition, positive = "Yes")

print("==========================================================")
print("                 PERFORMANS TABLOSU                       ")
print("==========================================================")
sonuc <- data.frame(
  Model = c("Karar Ağacı (Decision Tree)", "Random Forest", "Naive Bayes"),
  Dogruluk_Accuracy = c(
    round(cm_tree$overall['Accuracy'], 3),
    round(cm_rf$overall['Accuracy'], 3),
    round(cm_nb$overall['Accuracy'], 3)
  ),
  Hassasiyet_Sensitivity = c( 
    round(cm_tree$byClass['Sensitivity'], 3),
    round(cm_rf$byClass['Sensitivity'], 3),
    round(cm_nb$byClass['Sensitivity'], 3)
  )
)
print(sonuc)
print("==========================================================")

summary(veri)
