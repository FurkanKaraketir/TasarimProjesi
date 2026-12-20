function p = konvoy_parametreleri()
%KONVOY_PARAMETRELERI  Araç, sınır ve kazanç parametreleri (tek kaynak).
% Araç ve sınırlar ara rapor Tablo 3 ile aynı; kazançlar kazanclar.m dosyasından gelir.
% Kullananlar: ACC/CACC yönetim dosyaları ve cacc_dogrulama (Simulink), Gecikme/ betikleri
% (coklu_olay_sim). Alan adları coklu_olay_sim ile uyumludur: kv = Kd, ka = Kf.
% Çok öncül betikleri (CACC_Coklu/CACC_coklu_*) ek çalışma olduğu için kendi değerlerini kullanır.
k = kazanclar();
p.tau   = 0.5;     % Aktüatör zaman sabiti (s)
p.Kp    = k.Kp;    % Oransal kazanç (1/s^2)
p.kv    = k.Kd;    % Kd, hız farkı kazancı (1/s)
p.ka    = k.Kf;    % Kf, feedforward kazancı (-)
p.ff_u  = 1;       % V2V mesajı: öncülün istenen ivmesi u
p.d0    = 2;       % Durma mesafesi (m), Razzaghpour et al. (2023) [2]
p.L     = 5;       % Araç uzunluğu (m), [2]
p.u_min = -4;      % (m/s^2), [2]
p.u_max = 3;       % (m/s^2), [2]
p.N     = 3;       % Takipçi sayısı
p.lider_lag = 1;   % Lider de tau*a' + a = u (homojen konvoy)
end
