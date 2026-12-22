%% ÜST KARARLILIK SINIRININ SİMÜLASYONLA DOĞRULANMASI (küçük genlikli S3)
% harita_simulasyon.m S3'ü 1 m/s genlikle koşar; lider ivmesi 2 m/s^2'yi aşmasın diye frekans
% 2 rad/s ile sınırlıdır. Üst sınırda |Gamma(jw)| tepesi bunun üstündedir, bu yüzden orada
% doğrulama yapılamamıştı. Bu betik genliği 0.2 m/s'ye indirir (6 rad/s'de 1.2 m/s^2) ve
% S3'ü 1-8 rad/s bandındaki analitik tepe frekansında koşar.
% Her gecikme için h_max: sınıflandırma "string-stable" olan en büyük h.
%   analitik: sup|Gamma| <= 1 ve <= 1.01;  simülasyon: ölçülen genlik oranı <= 1.01.
% Kullanım (teknik/kodlar/Gecikme içinde):  ust_sinir_dogrulama     Süre: birkaç dakika.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));
p = konvoy_parametreleri();  kazanc = kazanclar();
genlik = 0.2;  T = 120;  dt = 0.01;  tol = 1.01;
h_sim = 0.4:0.1:1.6;  tc_sim = 0:0.025:0.225;
h_an  = 0.10:0.01:2.00;
w = logspace(0, log10(8), 2000);
noktalar = table();  sinir = table();
for tc = tc_sim
    for h = h_sim
        [g, k] = max(abs(gamma_homojen(p, h, tc, w)));  w_s = w(k);
        s = sinus_senaryosu(w_s, T, dt);  s.profil(:, 2) = genlik*s.profil(:, 2);
        o = konvoy_kostur(p, h, s, struct('tauc', tc), dt);
        oran = max(s3_genlik_orani(o, w_s, T));
        u_tepe = max(abs(o.u_log), [], 'all');
        noktalar = [noktalar; table(1e3*tc, h, w_s, g, oran, u_tepe, sup_gamma_homojen(p, h, tc), ...
            'VariableNames', {'tauc_ms', 'h_s', 'w_rad_s', 'Gamma_analitik', 'S3_oran', 'u_tepe', 'sup_gamma'})]; %#ok<AGROW>
    end
    n = noktalar(abs(noktalar.tauc_ms - 1e3*tc) < 1e-6, :);
    G = sup_gamma_homojen(p, h_an, tc);
    en = @(v, x) max([x(v), NaN]);
    sinir = [sinir; table(1e3*tc, en(G(:)' <= 1 + 1e-6, h_an), en(G(:)' <= tol, h_an), ...
        en(n.S3_oran' <= tol, h_sim), min(G), ...
        'VariableNames', {'tauc_ms', 'hmax_analitik', 'hmax_analitik_tol', 'hmax_S3', 'en_kucuk_supGamma'})]; %#ok<AGROW>
end
disp(sinir)
ayni = (noktalar.Gamma_analitik <= tol) == (noktalar.S3_oran <= tol);
fprintf('1.01 toleransıyla aynı sınıf: %d / %d nokta\n', nnz(ayni), height(noktalar));
fprintf('En büyük |oran - |Gamma||: %.4f, en büyük |u|: %.2f m/s^2, frekans %.2f-%.2f rad/s\n', ...
    max(abs(noktalar.S3_oran - noktalar.Gamma_analitik)), max(noktalar.u_tepe), min(noktalar.w_rad_s), max(noktalar.w_rad_s));
hedef = fullfile(kok, 'sonuclar');
writetable(noktalar, fullfile(hedef, 'ust_sinir_noktalar.csv'));
writetable(sinir, fullfile(hedef, 'ust_sinir_karsilastirma.csv'));
save(fullfile(hedef, 'ust_sinir_dogrulama.mat'), 'kazanc', 'p', 'genlik', 'noktalar', 'sinir');
