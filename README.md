# HR Employee Attrition Prediction

Bilecik Şeyh Edebali Üniversitesi — Yönetim Bilişim Sistemleri, Veri Madenciliği dersi

**Hazırlayan:** Muhammed Ali Yetimçok  
**Danışman:** Doç. Dr. Nur Kuban Torun

## Proje özeti

IBM HR Analytics veri setinde çalışan kaybını (`Attrition`) tahmin etmek için CART karar ağacı, Random Forest ve Naive Bayes modelleri karşılaştırıldı. Dengesiz sınıflar nedeniyle doğruluk metriği, duyarlılık ve dengeli doğrulukla birlikte değerlendirildi.

## Veri seti

- [IBM HR Analytics Employee Attrition & Performance](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) (Kaggle; IBM veri bilimcileri tarafından oluşturulmuş kurgusal veri seti).
- [CSV dosyası](data/WA_Fn-UseC_-HR-Employee-Attrition.csv), 1.470 satır, 35 sütun.
- Hedef: `Attrition` (Yes / No).
- Veri kaynağının belirttiği lisans: Open Database / Database Contents.

## Yöntem

1. Hedef değişken bazında tabakalı, sabit rastgelelik tohumu ile %70 eğitim / %30 test ayrımı.
2. Çalışan kimliği, bilinen sabit sütunlar ve eğitim verisinde varyasyonu olmayan değişkenlerin çıkarılması; kategorik seviyelerin yalnızca eğitim kümesinden belirlenmesi.
3. Karar ağacı, 100 ağaçlı Random Forest ve Laplace düzeltmeli Naive Bayes'in yalnızca eğitim verisiyle kurulması.
4. Ayrı test kümesinde çoğunluk sınıfı baz çizgisi ile modellerin karşılaştırılması: accuracy, sensitivity (Yes), specificity, balanced accuracy, precision ve F1.

Korelasyon matrisi yalnızca eğitim kümesi üzerinden hesaplanır. Random Forest değişken önem grafiği nedensellik ispatı değildir. Test kümesi model seçmek veya hiperparametre ayarlamak için kullanılmaz; raporlanan ölçümler tek bir ayrımın sonuçlarıdır.

## Çalıştırma

R 4.5.x ile, depo kök dizininden:

```r
install.packages(c("rpart", "rpart.plot", "caret", "randomForest", "corrplot", "e1071"),
                 repos = "https://cloud.r-project.org")
```

```sh
Rscript src/veri_madenciligi_kodlari.R
Rscript tests/test_analysis.R
```

Farklı dosya yolu ve çıktı klasörü belirtilebilir:

```sh
Rscript src/veri_madenciligi_kodlari.R data/WA_Fn-UseC_-HR-Employee-Attrition.csv outputs
```

RStudio üzerinden:

```r
source("src/veri_madenciligi_kodlari.R")
run_analysis()
```

`outputs/` dizininde metrikler (CSV), bölünme özeti, paket sürümleri, üç grafik oluşur. [GitHub Actions](https://github.com/muhammedaliyetimcok/hr-employee-attrition-prediction/actions) aynı komutları çalıştırır; üretilen dosyalar çalışma sayfasından indirilebilir.

## Güncel sonuçlar

R 4.5.2, tohum 123; eğitim kümesi 1.030, test kümesi 440 kayıt (369 No, 71 Yes). İki bağımsız CI çalıştırmasında aşağıdaki metrikler aynı çıktı:

| Model | Accuracy | Sensitivity | Specificity | Balanced accuracy | F1 |
|---|---:|---:|---:|---:|---:|
| Çoğunluk baz çizgisi | 0.839 | 0.000 | 1.000 | 0.500 | 0.000 |
| Karar Ağacı | 0.832 | 0.225 | 0.949 | 0.587 | 0.302 |
| Random Forest | 0.850 | 0.127 | 0.989 | 0.558 | 0.214 |
| Naive Bayes | 0.780 | 0.704 | 0.794 | 0.749 | 0.508 |

Random Forest en yüksek doğruluğu elde etse de, pozitif sınıfı yakalamakta çoğunluk baz çizgisinden yalnızca sınırlı iyileşme sağlar. Naive Bayes dengeli doğruluk ve F1 açısından bu ayrımda en yüksek sonucu verir. Bu değerler bağımsız bir gerçek dünya doğrulaması değildir.

[Doğrulama ve üretilen dosyalar](https://github.com/muhammedaliyetimcok/hr-employee-attrition-prediction/actions/runs/51674385770).

## Orijinal çalışma

Aşağıdaki değerler ders sunumunun arşivlenmiş sonuçlarıdır. Güncel kodun sonuçları olarak sunulmaz; modelleme ve değerlendirme akışı güncellendiği için yeniden çalıştırılan metrikler farklı olabilir.

| Algoritma | Accuracy | Sensitivity |
|---|---:|---:|
| Karar Ağacı | 0.832 | 0.225 |
| Random Forest | 0.861 | 0.183 |
| Naive Bayes | 0.777 | 0.690 |

Orijinal [rapor](report/Veri_Madenciligi_Proje_Raporu.docx) ve [görseller](figures/) tarihsel proje çıktıları olarak korunmuştur.

## Sınırlamalar

Kurgusal ve kesitsel veri üzerinde yapılan eğitim amaçlı analiz, gerçek çalışanların gelecekte işten ayrılmasını güvenilir biçimde öngördüğünü göstermez. Veri seti yaş, cinsiyet ve medeni durum gibi özellikler içerir; modellerin gruplar açısından adilliği veya başka şirketlere genellenebilirliği doğrulanmamıştır. Bireysel işe alım, işten çıkarma, terfi, performans veya ücret kararlarında kullanılmamalıdır. Daha ileri analiz için önceden belirlenmiş ölçütlerle çapraz doğrulama, bağımsız veri ve adillik değerlendirmesi gerekir.

## Dizinler

| Dizin | İçerik |
|---|---|
| `data/` | Kaynak veri |
| `src/` | R analiz kodu |
| `tests/` | Veri, bölünme, metrik ve çıktı kontrolleri |
| `figures/`, `report/` | Ders çalışmasının arşivlenmiş çıktıları |
| `outputs/` | Yeniden üretilebilen yerel çıktılar (Git dışında) |

**English summary:** Academic comparison of three R classification models on IBM's fictional attrition dataset, with reproducible stratified evaluation, a majority baseline, and automated checks for generated outputs. Not intended for employment decisions.
