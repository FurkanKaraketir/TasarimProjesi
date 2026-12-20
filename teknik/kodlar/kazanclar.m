function k = kazanclar()
%KAZANCLAR  Projede kullanılan ACC/CACC kazançları (tek kaynak).
% Değerler İP3 kazanç ızgara taramasıyla seçildi: Gecikme/kazanc_taramasi.m
% (ara rapor Bölüm 2.3: 378 set, h = 0.6 s'de 0-200 ms boyunca Denk. 8 ve 9,
% tauc = 100 ms'de en küçük string-stable h, bir ızgara adımı eşitlik penceresiyle;
% eşitlikte S2 RMSE, sonra tepe jerk). Donduruldu: 3 Aralık 2026 (İP3, 11. hafta öncesi).
% Önceki elle seçilmiş değerler: Kp = 0.4, Kd = 0.8, Kf = 0.8 (ara rapor Tablo 3).
% ACC tabanı aynı Kp ve Kd ile, Kf = 0 alınarak çalışır.
% Kullanım: k = kazanclar();  k.Kp, k.Kd, k.Kf

k.Kp = 1.0;     % Oransal (mesafe hatası) kazancı (1/s^2)
k.Kd = 0.8;     % Türevsel (bağıl hız) kazancı (1/s)
k.Kf = 0.8;     % Feedforward kazancı (-)
k.kaynak = 'İP3 ızgara taraması (Gecikme/kazanc_taramasi.m), 3 Aralık 2026';
end
