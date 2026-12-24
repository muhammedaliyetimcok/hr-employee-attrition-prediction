# HR Employee Attrition Prediction

Bilecik Şeyh Edebali Üniversitesi — Yönetim Bilişim Sistemleri, Veri Madenciliği dersi

**Hazırlayan:** Muhammed Ali Yetimçok  
**Danışman:** Doç. Dr. Nur Kuban Torun

## Proje özeti

IBM HR Analytics veri seti üzerinde üç sınıflandırma yaklaşımı karşılaştırılıyor: CART karar ağacı, Random Forest ve Naive Bayes. Çalışma, dengesiz sınıflarda tek başına doğruluk metriğinin neden yanıltıcı olabildiğini gösteren akademik bir R projesidir.

## Veri seti

- [IBM HR Analytics Employee Attrition & Performance](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) (Kaggle; IBM veri bilimcileri tarafından oluşturulmuş kurgusal veri seti).
- [CSV dosyası](data/WA_Fn-UseC_-HR-Employee-Attrition.csv), 1.470 satır, 35 sütun.
- Hedef: `Attrition` (Yes / No).
- Veri kaynağının belirttiği lisans: Open Database / Database Contents.

## Yöntem

1. Hedef değişken bazında tabakalı, sabit tohumlu %70 eğitim / %30 test ayrımı.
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

`outputs/` dizininde metrikler (CSV), bölünme özeti, paket sürümleri, üç grafik oluşur. [GitHub Actions](https://github.com/muhammedaliyetimcok/hr-employee-attrition-prediction/actions) aynı komutları çalıştırır ve sonuçları indirilir dosya olarak saklar.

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
