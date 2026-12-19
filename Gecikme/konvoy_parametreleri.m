function p = konvoy_parametreleri()
%KONVOY_PARAMETRELERI  MATLAB kopyası (coklu_olay_sim) için ortak parametre yapısı.
% Araç ve sınırlar ara rapor Tablo 3 ile aynı; kazançlar ../kazanclar.m dosyasından gelir.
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
