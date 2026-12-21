function S = konvoy_senaryolari()
%KONVOY_SENARYOLARI  Rapor Tablo 4'teki lider manevraları S1, S2, S2 şiddetli, S4.
% Her eleman: ad, aciklama, v0 (m/s), T (s), t_son (son manevranın bitişi, s),
% profil ([t a] matrisi, coklu_olay_sim için). S3 için bkz. sinus_senaryosu.m.
% Profil satırı: [başlangıç(s) bitiş(s) ivme(m/s^2)]
S(1) = senaryo('S1', 'sabit hız 25 m/s, t=10 s''de +-0.2 m/s^2 darbe', 25, 60, [10 11 0.2; 11 12 -0.2]);
S(2) = senaryo('S2', '25 m/s''den -3 m/s^2, 3 s', 25, 40, [5 8 -3]);
S(3) = senaryo('S2_siddetli', '25 m/s''den -3.5 m/s^2 (ISO fren sınırında), 16 m/s''ye', 25, 40, [5 5+9/3.5 -3.5]);
S(4) = senaryo('S4', 'iki dur-kalk: 15->0 (-2), 5 s dur, 0->15 (+1.5), 10 s seyir', 15, 70, ...
               [5 12.5 -2; 17.5 27.5 1.5; 37.5 45 -2; 50 60 1.5]);
end

function s = senaryo(ad, aciklama, v0, T, prof)
s.ad = ad;  s.aciklama = aciklama;  s.v0 = v0;  s.T = T;
s.t_son = max(prof(:, 2));
L = [0 0];
for k = 1:size(prof, 1)
    L = [L; prof(k, 1) 0; prof(k, 1) prof(k, 3); prof(k, 2) prof(k, 3); prof(k, 2) 0]; %#ok<AGROW>
end
s.profil = [L; T 0];
end
