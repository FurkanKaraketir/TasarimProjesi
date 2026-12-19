function o = konvoy_kostur(p, h, s, ol, dt)
%KONVOY_KOSTUR  Senaryo s'yi MATLAB kopyasıyla koşturur (v >= 0 koruması açık).
% ol: coklu_olay_sim olay yapısı (en azından tauc). Bkz. CACC_Coklu/coklu_olay_sim.m
p.v0 = s.v0;
ol.dur_korumasi = true;
o = coklu_olay_sim(p, h, ol, s.profil, s.T, dt);
end
