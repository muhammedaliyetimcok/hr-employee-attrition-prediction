# İnsan Kaynakları Verilerinde Çalışan Kaybı (Attrition) Tahmini

Bilecik Şeyh Edebali Üniversitesi — İktisadi ve İdari Bilimler Fakültesi
Yönetim Bilişim Sistemleri — Veri Madenciliği Dersi Sunum Raporu

**Danışman:** Doç. Dr. Nur Kuban Torun
**Hazırlayan:** Muhammed Ali Yetimçok

## Proje Özeti

Bu proje, IBM HR Analytics veri seti üzerinde sınıflandırma algoritmaları kullanılarak
çalışanların işten ayrılma (attrition) riskinin önceden tahmin edilmesini amaçlamaktadır.
Amaç, İnsan Kaynakları departmanlarının riskli çalışanları erkenden tespit edip
proaktif aksiyon alabilmesi için veriye dayalı bir karar destek mekanizması sunmaktır.

Üç farklı sınıflandırma algoritması kurulmuş ve karşılaştırılmıştır:

- **Karar Ağacı (CART / rpart)**
- **Random Forest**
- **Naive Bayes**

## Veri Seti

- **Kaynak:** [Kaggle — IBM HR Analytics Employee Attrition & Performance](https://www.kaggle.com/)
- **Dosya:** [`data/WA_Fn-UseC_-HR-Employee-Attrition.csv`](data/WA_Fn-UseC_-HR-Employee-Attrition.csv)
- **Boyut:** 1470 çalışan (satır), 35 özellik (sütun)
- **Hedef değişken:** `Attrition` (Yes / No)
- **Öne çıkan değişkenler:** `Age`, `MonthlyIncome`, `OverTime`, `DistanceFromHome`

## Yöntem

1. **Veriyi Anlama:** Değişkenler arası ilişki matrisi (korelasyon) incelenmiştir.
2. **Veriyi Hazırlama:**
   - Sıfır varyanslı sütunlar (`EmployeeCount`, `Over18`, `StandardHours`, `EmployeeNumber`) çıkarılmıştır.
   - String tipindeki değişkenler `factor` tipine dönüştürülmüştür.
   - Veri seti %70 eğitim / %30 test olarak ayrılmıştır (`caret::createDataPartition`).
3. **Modelleme:** `rpart`, `randomForest` ve `e1071::naiveBayes` ile üç model kurulmuştur.
4. **Değerlendirme:** Modeller test seti üzerinde Doğruluk (Accuracy) ve Hassasiyet (Sensitivity) metrikleriyle karşılaştırılmıştır.

## Sonuçlar

| Algoritma      | Doğruluk (Accuracy) | Hassasiyet (Sensitivity) |
|----------------|:--------------------:|:--------------------------:|
| Karar Ağacı    | 0.832 (%83,2)         | 0.225 (%22,5)               |
| Random Forest  | 0.861 (%86,1)         | 0.183 (%18,3)               |
| Naive Bayes    | 0.777 (%77,7)         | 0.690 (%69,0)                |

**Yorum:** Random Forest genel doğrulukta en başarılı model olsa da, işten ayrılacak
çalışanları yakalama (sensitivity) konusunda Naive Bayes diğer modellere göre belirgin
şekilde daha başarılıdır. Bir İK departmanı için "ayrılacak bir personeli kaçırmak"
(False Negative), "sadık bir personeli şüpheli sanmaktan" (False Positive) daha maliyetli
olduğundan, bu proje kapsamında **Naive Bayes** modeli stratejik olarak daha değerli
bulunmuştur.

En belirleyici değişkenin `OverTime` (Fazla Mesai) olduğu, bunu `MonthlyIncome`
(Aylık Gelir) ve `Age` (Yaş) değişkenlerinin izlediği tespit edilmiştir.

## Repo Yapısı

```
.
├── data/
│   └── WA_Fn-UseC_-HR-Employee-Attrition.csv   # IBM HR Analytics veri seti
├── src/
│   └── veri_madenciligi_kodlari.R              # Analiz kodu (R)
├── figures/
│   ├── korelasyon_matrisi.png                  # Değişkenler arası ilişki matrisi
│   ├── karar_agaci.png                         # Budanmış karar ağacı görseli
│   └── degisken_onem_duzeyleri.png             # Random Forest değişken önem grafiği
├── report/
│   └── Veri_Madenciligi_Proje_Raporu.docx      # Tam proje raporu (Word)
└── README.md
```

## Kullanılan Kütüphaneler (R)

`rpart`, `rpart.plot`, `caret`, `randomForest`, `corrplot`, `ggplot2`, `e1071`

## Çalıştırma

```r
source("src/veri_madenciligi_kodlari.R")
# Kod çalıştırıldığında bir dosya seçme penceresi açılır (file.choose());
# açılan pencereden data/WA_Fn-UseC_-HR-Employee-Attrition.csv dosyasını seçin.
```

> **Not:** Kaynak dosyada (satır 55) `cm_tree` değişken atamasının başında fazladan bir
> `9` karakteri bulunmaktadır (`9cm_tree <- ...`). Bu satır orijinal proje dosyasından
> olduğu gibi korunmuştur; çalıştırmadan önce düzeltilmesi gerekir.

## Uygulama Senaryosu (Özet)

1. Naive Bayes modeli ay başında yüksek riskli çalışanları işaretler.
2. Karar ağacı kuralları ile bu çalışanların risk nedenleri incelenir (ör. yoğun fazla mesai + ortalama altı maaş).
3. İK yöneticisi ilgili çalışanlarla kariyer görüşmesi planlar ve iş yükü/mesai dengesi sağlanır.
