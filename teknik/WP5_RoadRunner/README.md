# KOM4321 • WP5 | RoadRunner ve Simulink

Bu klasörün tamamını ve yanındaki `kodlar` klasörünü birlikte taşıyın. Yerel RoadRunner varlıkları, .mat kayıtları ve videolar Git dışında tutulur. Paylaşım için yalnızca Git ile izlenen dosyalar yetersizdir. Kurulu RoadRunner varlıklarını kurumunuzun lisans koşullarına uygun biçimde kullanın.

## Çalıştırma

1. MATLAB R2026a'da çalışma klasörünü `teknik/WP5_RoadRunner` yapın. Önceden açtığınız WP5 modellerini ve aynı RoadRunner projesini kapatın. Betik bu klasördeki kendi üretimlerini yeniler. Özel düzenlemeleriniz varsa önce ayrı adla saklayın.
2. Windows'ta varsayılan RoadRunner yolu `C:\Program Files\RoadRunner R2026a\bin\win64` olarak alınır. Farklıysa MATLAB'da `setenv('WP5_RR_BIN','D:\RoadRunner R2026a\bin\win64')` benzeri bir yol ayarlayın.
3. Komut penceresinde `run_WP5` yazın. Simulink, Automated Driving Toolbox, Control System Toolbox ve RoadRunner Scenario gereklidir. Video bilgi şeridi için Computer Vision Toolbox ve Image Processing Toolbox, MP4 için Windows MPEG-4 kodlayıcısı kullanılır. Harici bir MATLAB sürümü gerekmez.
4. Sonuçları [doğrulama tablosunda](results/validation.csv) ve [tutarlılık tablosunda](results/consistency.csv) kontrol edin. Kesilen çalıştırmada eski dosyalar kalabileceğinden MATLAB'ın hatasız tamamlanmasını bekleyin. Tekrar üretim için yeterli disk alanı ve birkaç dakikadan uzun çalışma süresi gerekebilir.

```matlab
run_WP5                      % yenile, bağlantı testleri, dört koşu ve videolar
run_WP5(false,1:4,true,false) % mevcut referanslarla, videosuz doğrulama
run_WP5(false,2,false,false)  % yalnız S2_CACC, mevcut referanslarla
```

İndeks sırası S2_ACC, S2_CACC, S4_ACC ve S4_CACC. `false` ile yeniden kurulum atlandığında kaynak parametrelerini değiştirmemiş olmanız gerekir. Tek koşuda o koşunun özet CSV'si üretilir. Ana doğrulama tablosu dört koşunun birlikte tamamlandığı çalıştırmaya aittir.

## Dosyalar ve veri akışı

- [Uyumluluk notu](setup/compatibility.md) sürüm ve lisans sınamalarını, rapor ve kaynak farklarını açıklar. `models/Base_*.slx` doğrudan kurucudan gelir. Eklenen Positions ve x_log sinyalleri lider konum integratöründen ve Takipci 1–3 bloklarının birinci çıkışından alınır. v_log, a_log, d_log ve e_log kaynak modelin kayıtlarıdır.
- `models/Stop_S4_*.slx` durma koşulunu içerir. `models/RR_*_V0…V3.slx` aynı dinamiği eşzamanlı çalıştıran ayrı Simulink davranışlarıdır. Her kopya tek bir aktörün konumunu ve hızını yazar. Başka bir bilgisayara taşındığında MATLAB proje yolunu yeniden bağlar.
- RoadRunner'da `scenes/WP5` klasörünü proje olarak açın. Sahne [Highway](scenes/WP5/Scenes/Highway.rrscene), [senaryolar](scenarios/README.md) ise bu projenin Scenarios klasöründedir. Canlı çalıştırmayı MATLAB başlatır. RoadRunner içindeki varsayılan örneklerin WP5 ile ilişkisi yoktur.
- `results/bases.mat` korumasız kopyalar, `reference.mat` bağımsız Simulink referansları, `*_raw.mat` ham Simulink ve korumalı MATLAB sonuçları, `*_live.mat` geri okunan RoadRunner verileridir. `*_Vehicle_*.csv` iki saati, dünya koordinatlarını, merkez konumlarını, hatayı ve hızları içerir. Liderin takip ölçütleri tanımsız olduğundan NaN yazılır.
- `figures` altında PNG ve vektör PDF grafikleri, `videos` altında MP4 çıktıları, `report` altında İngilizce rapor eki yer alır. Ham video kaynakları `scenes/WP5/Exports` altındadır.
- `tests/wp5_check.m` eş zaman, yön, şerit, yol uçları, geri hareket ve çakışma koşullarını denetler. Kabul ölçütü her araçta **maksimum konum hatası < 0,1 m**. Hata iki boyutlu merkez uzaklığıdır. Zaman ekseninde kaydırma, en yakın komşu seçimi veya yeniden örnekleme yoktur. `tests/wp5_audit.m` geri okunan konum ve hızdan boşluk ve takip hatasını ayrıca türetir.
- Araç sırası tüm grafik ve videolarda lider, takipçi 1, 2 ve 3'tür. Boşluk sırası 0–1, 1–2 ve 2–3'tür. Aktör numarası = araç indisi + 1. Konum ve boşluk metre, zaman saniye, hız m/s, ivme m/s² cinsindendir.


## Teslim ve ek kontroller

[Dosya listesi](report/manifest.csv) üretim ve yerel proje dosyalarını gösterir. Geçici önbellekler ve listenin kendisi kapsam dışıdır. R2026a_run.txt tam çalışmanın günlüğüdür. R2026a_negative_and_reopen.txt içindeki 0,101 m FAIL, doğrulayıcıya kasten hatalı veri verilen ayrı testtir. Kabul tablosu yalnız gerçek koşuları içerir. Grafik renkleri son kontrolde araç indisine sabitlenerek aynı verilerden yeniden üretildi.

Ek kontrol için ana klasörde aşağıdaki komutları kullanın.

```matlab
addpath tests
wp5_rejection_tests(string(pwd))
wp5_reopen(string(pwd))
```

Yerel paylaşım arşivinde büyük ham Exports videoları ve Simulink önbelleği bulunmaz. Arşivi açtıktan sonra yalnız MATLAB üzerinden run_WP5 çalıştırın. Bu işlem davranışların mutlak yollarını yeni konuma bağlar ve ham kayıtları yeniden üretir. Bu makinede ASCII karakterli geçici klasör kullanıldığında dışa aktarım başarılı oldu. Başka bir bilgisayarda TEMP yolunun ASCII karakterlerden oluşması gerekir.
