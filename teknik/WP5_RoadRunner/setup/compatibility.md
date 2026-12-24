# R2026a ortamı ve kaynak karşılaştırması

- Kaynak [master / 98bdaa12527f77bd425ea9a9f16eca8fdef88829](https://github.com/FurkanKaraketir/TasarimProjesi/tree/98bdaa12527f77bd425ea9a9f16eca8fdef88829/teknik/kodlar). İlk çalıştırmadan önce kodlar klasörü depo dışına backup_98bdaa1 olarak kopyalandı. WP5 üretimleri yalnız kardeş klasöre yazılır.
- Windows 11 Pro, MATLAB 26.1.0.3251617 R2026a Update 2. Simulink 26.1, Automated Driving Toolbox 26.1 ve Control System Toolbox 26.1 kurulu. MATLAB, SIMULINK, Automated_Driving_Toolbox ve Control_Toolbox için license('test',...) sonucu 1. Bu son ürün WP5 döngüsünde kontrol sentezi için kullanılmıyor.
- RoadRunner R2026a Update 4 (1.12.4.abec15e9323). MATLAB içindeki RoadRunner ve RoadRunner_Scenario dizeleriyle license('test',...) sonucu 0 idi. Ayrı uygulamanın kullanılabilirliği doğrudan proje açma, sahne kaydetme, Scenario sunucusuna bağlanma ve Simulink aktörlerini yürütme ile sınandı. roadrunnerAPI kurulu RoadRunner ile birlikte gelir ve roadrunner nesnesi oluşturulduktan sonra yol üzerinde bulunur.
- Simulink.MDLInfo her iki orijinalde R2026b döndürdü. load_system iki modeli de "created with a newer version (R2026b)" nedeniyle açamadı. Tercihleri değiştirmeden konvoy_model_olustur ile R2026a'da yeniden üretildi. B sürümünde çalışma veya ikili eşdeğerlik iddiası yoktur.
- Ara raporun ilk Kp değeri 0,4. Son rapor ve kazanclar.m üzerindeki dondurulmuş Kp 1,0. Kd 0,8 ve Kf 0,8 (ACC için sıfır). konvoy_parametreleri.m içindeki tau 0,5 s, L 5 m, d0 2 m, sınırlar −3,5 ve +2 m/s². ACC_yonetim.m bağımsız örneğinde h 1,2 s. Eş koşul için CACC_yonetim.m içinden h 0,6 s, dt 0,01 s, sabit gecikme 0,1 s ve en yeni mesaj seçimi okunur. ACC modelinde V2V kolu yoktur. CACC öncülün istenen ivmesini iletir. Varsayılan yönetim manevrası yerine Gecikme/konvoy_senaryolari.m içindeki S2 ve S4 profil matrisleri kullanılır.
- Gecikme/konvoy_kostur, CACC_Coklu/coklu_olay_sim içindeki durma korumasını etkinleştirir. SLX kurucusunda bu koşul yoktur. Base kopyaları kontrol denklemlerini doğrudan yeniden üretir. S4 için Stop kopyalarında hız integratörünün alt sınırı sıfırdır. Adımda hız sıfır ve ivme durumu negatif olduğunda ivme integratörü sıfırlanır. Böylece koruma hem bağımsız Simulink referansında hem canlı kopyalarda aynıdır. MATLAB RK4 kopyasının adım sonu izdüşümüyle Simulink sınırlı integratörü sayısal olarak farklıdır. Bu farkı consistency.csv ayrı gösterir. RoadRunner'a gönderilen koordinatlara sonradan sınır uygulanmaz.
- Önceki yerel TASARIM/RoadRunner klasöründen yalnızca konvoy_modelleri.m içindeki mesaj oluşturma yöntemi uyarlanmıştır. Eski 0,02 s ayarı, 0,55 m toleransı, modelleri ve sonuçları kullanılmaz.

## MathWorks kaynakları

Kurulu R2026a için yerel help ve RoadRunner bin/win64/Tools/MATLAB/api sınıf belgeleriyle arayüzler kontrol edildi. Sürüme özel çevrim içi arşive otomatik erişim sınırlıydı. Genel başvuru sayfaları aşağıdadır.

- [Truck Platooning with RoadRunner Scenario](https://www.mathworks.com/help/driving/ug/truck-platooning-with-roadrunner-scenario.html)
- [RoadRunner Scenario](https://www.mathworks.com/help/roadrunner-scenario/)
- [Simulink aktör arayüzü](https://www.mathworks.com/help/driving/ref/roadrunnerscenario.html)
- [R2026a exportVideo](https://www.mathworks.com/help/driving/ref/roadrunner.exportvideo.html)
- [R2026a setCameraMode](https://www.mathworks.com/help/driving/ref/roadrunner.setcameramode.html)

## Entegrasyon sınamaları

1. R2026a Scenario, yeni bir senaryoda 60 s bitiş koşulu üretti. Yalnız MaxSimulationTime atandığında S4 6.001 örnekte kesildi ve zaman denetimi koşuyu reddetti. wp5_live kök fazın SimulationTimeCondition değerini ve üst süre sınırını birlikte ayarlar.
2. İlk denemede birim yönelim matrisi aktörleri yola dik gösterdi. RoadRunner sedanının yerel +Y ekseni ileriyi, +X ekseni sağı gösterir. [Pose matrisi](https://www.mathworks.com/help/driving/ug/what-is-roadrunner-pose-matrix.html) için dünya Z çevresinde −90° dönüş kullanıldı. Kontrol her örnekte Pose(1,2) > 0,9999 ister. Yerel ileri ofseti f, sağ ofseti l için aktör orijini (119 + p − f, −1,75 + l) olarak yazılır. Geri okuma (X + f − 119, Y − l + 1,75) ile yapılır. Doğrulamada bağımsız referans (p, 0) alınır. Düz yoldaki hız vektörü (v, 0, 0).
3. Standart araç API’sinde Size yalnızca kutu araçta ayarlanabilir. Bu projedeki Sedan.fbx kopyasının FBX UnitScaleFactor değeri 5 / 4,5556 oranıyla ölçeklendi. Geometri kontrolü gerçek gövde ve çarpışma kutusu için 5,000009 m, genişlik için 2,126813 m verdi. Kurulu kütüphane ve önceki ekip projesi değişmedi.
4. Follow kamerasında LockToActorOrientation geçerli değildir. Odak kimliği 3, yükseklik 62 m, mesafe 46 m kullanılır. R2026a bu makinede Masaüstü altına doğrudan video yazarken kodlayıcı hatası verdi. Aynı kayıt ASCII karakterli geçici klasörde üretildi ve süre kontrolünden sonra Exports altına taşındı. Yalnız başarı mesajına güvenilmez. Doğrudan RoadRunner kareleri kullanılır. Durum şeridindeki v ve d sayıları bağımsız Simulink referansındandır.
5. Aynı adla yeniden model oluştururken önceki WP5 kopyası MATLAB yolunda olduğu için gölgeleme uyarısı gelebilir. Simülasyon sırasında Scenario, sembolik T_stop değerini sayısal senaryo süresiyle geçersiz kıldığını bildirir. Tam koşularda süreler eşittir. Bağlantı testleri özellikle 1 s ile sınırlandırılır.
