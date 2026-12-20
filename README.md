# KOM4321 CACC Tasarımı — MATLAB/Simulink Kodları

1 lider + 3 takipçili konvoy için ACC ve CACC modelleri, V2V gecikmesi, çok öncül CACC ve olay senaryoları. MATLAB R2026b ile denendi.

| Yer | İçerik | Gereken |
|-----|--------|---------|
| `kazanclar.m` | Projenin tek kazanç kaynağı (Kp, Kd, Kf); İP3 taramasıyla donduruldu. ACC aynı Kp, Kd ile Kf = 0 | — |
| `konvoy_parametreleri.m` | Araç, sınır ve kazanç parametreleri (tek kaynak; kazançları `kazanclar.m`'den okur). ACC/CACC yönetim dosyaları, `cacc_dogrulama` ve `Gecikme/` betikleri buradan okur | — |
| `gamma_homojen.m`, `sup_gamma_homojen.m` | Analitik string stability: Gamma(jw) ve tepe değeri (rapor Denk. 7, 9) | — |
| `lider_ivme_olustur.m` | Lider ivme profilini `[t a]` tablosuna çevirir | — |
| `konvoy_model_olustur.m` | `ACC_konvoy.slx` ve `CACC_konvoy.slx` modellerini sıfırdan kurar | Simulink |
| `ACC/` | `ACC_yonetim.m` (parametre + simülasyon + metrik), `ACC_konvoy.slx` (lider gecikmeli), `acc_model_olustur.m`, `ACC_gorsellestirme.m` | Simulink |
| `CACC/` | `CACC_yonetim.m` (ACC/CACC karşılaştırması, sabit/değişken gecikme, gecikme-headway haritası), `CACC_konvoy.slx` (lider aktüatör gecikmesi `lider_lag`, en yeni mesaj kuralı `en_yeni_mesaj`), `cacc_model_olustur.m`, `cacc_dogrulama.m` (İP2/İP4 kabul testleri ve kurulum betiklerinin denetimi), `CACC_gorsellestirme.m` | Simulink (R2026b) |
| `CACC_Coklu/` | Simulink gerektirmeyen çok öncül modeli ve olay senaryoları; `coklu_olay_sim.m` toplu koşuların modelidir (Simulink ile 1e-15 m içinde aynı). Çok öncül betikleri kendi kazançlarını kullanır (ek çalışma) | Yalnızca MATLAB |
| `Gecikme/` | `kazanc_taramasi.m` (İP3, 378 set), `gecikme_deneyi.m` (Aşama A sabit `tauc` = 0–200 ms, Aşama B S5 10 tohum ve sınıra yakın noktalar, Aşama C feedforward süzgeci), `harita_simulasyon.m` (İP6, 208 noktalı simülasyon haritası ve analitik sınırla karşılaştırma), `d0_marj_incelemesi.m`, `degisken_gecikme_siniri.m` (değişken gecikmede string stability sınırı, ~30 dakika), `kontrol_sinyali.m` (kontrol komutunun uç değerleri ve sınırlara uzaklığı), `gecikme_sekilleri.m` (on rapor şekli). Ortak fonksiyonlar `konvoy_*.m`, `h_sinirlari.m`, `ham_komut.m`. Tablolar `Gecikme/sonuclar/` altına CSV/MAT | Yalnızca MATLAB |

Çalıştırma: ilgili klasöre geç, yönetim dosyasını çalıştır (F5).

```matlab
cd CACC
CACC_yonetim
cacc_dogrulama          % kabul testleri

cd ../Gecikme
kazanc_taramasi         % ~1 dk
gecikme_deneyi          % ~5 dk
harita_simulasyon       % ~6 dk
degisken_gecikme_siniri % ~30 dk
kontrol_sinyali         % ~2 dk
```

`sekilleri_uret` bütün yönetim betiklerini koşturur ve şekilleri bu deponun bir üst klasörüne, `../sekiller/` altına PNG olarak yazar (proje notları oradan okur). `gecikme_sekilleri`, sonuç dosyaları yoksa ya da `kazanclar.m` değiştiyse ilgili betikleri kendisi yeniden koşturur.

Kazanç değiştirmek için yalnız `kazanclar.m` düzenlenir; ardından `sekilleri_uret` tabloları ve şekilleri yeniler (`kontrol_sinyali.csv` için `kontrol_sinyali` ayrıca koşturulur).

Denklemler, parametre seçimleri ve sonuçların açıklaması `notlar/` klasöründedir; depoyu indirip `notlar/index.html` dosyasını tarayıcıda açın. Bunlar proje notlarının kopyasıdır, asılları depo dışındadır. Kontrol sinyali grafiği: `notlar/teknik/sekiller/rapor_gecikme_kontrol.png`. `*.mp4` videoları ve Simulink önbelleği Git'e girmez; betiklerle yeniden üretilir.
