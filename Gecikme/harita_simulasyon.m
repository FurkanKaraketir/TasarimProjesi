%% SİMÜLASYONLA GECİKME-HEADWAY HARİTASI VE ANALİTİK SINIRLA KARŞILAŞTIRMA (İP6)
% Ara rapor Bölüm 2.6: h = 0.1:0.1:1.6 s ve tauc = 0:25:300 ms (16 x 13 = 208 nokta).
% Her noktada S2 ve S3 koşar. S3 frekansı: |Gamma(jw)|'nin iç tepesi varsa (string-unstable
% nokta) tepe frekansı, yoksa (sup yalnız w -> 0'da) {0.2, 0.5, 0.8, 1.2, 2.0} rad/s içinden en
% az sönümlenen frekans (rapor 2.6). Rapor yalnız sabit kümeyi kullanıyordu; dar bir kararsız
% bant iki küme frekansının arasına düştüğünde S3 onu kaçırıyordu, bu yüzden tepe frekansı
% doğrudan kullanılır. Ölçülen hız genlik oranlarının en büyüğü 1.01'i aşmıyorsa nokta
% simülasyonda string-stable sayılır (rapor 2.6, zaman alanı toleransı).
% Her gecikme için h_min iki haritadan okunur; fark en çok bir ızgara adımı (0.1 s) olmalı.
% Bu İP6'nın başarı ölçütüdür (Tablo 10). Ölçüt iki biçimde raporlanır: (a) katı: analitik
% sınır sup|Gamma| <= 1, (b) eşik eşleşmiş: analitik sınır da zaman alanı toleransıyla
% (sup|Gamma| <= 1.01). Simülasyon 1.01 toleransı kullandığı için 1 < sup <= 1.01 bölgesindeki
% noktalar (a)'da uyumsuz görünür; bu bir model hatası değil, eşik farkıdır.
% Kullanım (teknik/kodlar/Gecikme içinde):  harita_simulasyon     Süre: birkaç dakika.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));

p = konvoy_parametreleri();
h_sim  = 0.1:0.1:1.6;
tc_sim = 0:0.025:0.300;
h_an   = 0.10:0.01:2.00;            % analitik harita (rapor 2.6)
tc_an  = 0:0.005:0.300;
S3_w   = [0.2 0.5 0.8 1.2 2.0];
w_ince = logspace(log10(0.1), log10(2), 400);   % iç tepe araması (rad/s); 1 m/s genlikte w <= 2 ivmeyi 2 m/s^2 altında tutar
S3_T   = 120;
tol_zaman = 1.01;                   % zaman alanı oran toleransı (rapor 2.6)
dt = 0.01;
S = konvoy_senaryolari();  s2 = S(strcmp({S.ad}, 'S2'));

%% 1. Analitik harita ve sınır
fprintf('Analitik harita...\n');
G_an = zeros(numel(h_an), numel(tc_an));
for j = 1:numel(tc_an)
    G_an(:, j) = sup_gamma_homojen(p, h_an, tc_an(j));
end
kararli_an = G_an <= 1 + 1e-6;
kararli_an_tol = G_an <= tol_zaman;

%% 2. Simülasyon haritası
nh = numel(h_sim);  nt = numel(tc_sim);
S3_oran = NaN(nh, nt);  S3_w_sec = NaN(nh, nt);  S3_gamma = NaN(nh, nt);
S2_e_oran = NaN(nh, nt);  S2_a_oran = NaN(nh, nt);  S2_min_d = NaN(nh, nt);  S2_doyma = false(nh, nt);
fprintf('Simülasyon haritası: %d nokta', nh*nt);
for j = 1:nt
    for i = 1:nh
        g_ince = abs(gamma_homojen(p, h_sim(i), tc_sim(j), w_ince));
        [g_tepe, k] = max(g_ince);
        if g_tepe > 1 + 1e-6 && w_ince(k) > w_ince(1)      % iç tepe: kararsız bant
            w_s = w_ince(k);
        else                                                 % sup yalnız w -> 0'da
            [~, k] = max(abs(gamma_homojen(p, h_sim(i), tc_sim(j), S3_w)));
            w_s = S3_w(k);
        end
        S3_w_sec(i, j) = w_s;
        S3_gamma(i, j) = abs(gamma_homojen(p, h_sim(i), tc_sim(j), w_s));
        s3 = sinus_senaryosu(w_s, S3_T, dt);
        o = konvoy_kostur(p, h_sim(i), s3, struct('tauc', tc_sim(j)), dt);
        S3_oran(i, j) = max(s3_genlik_orani(o, w_s, S3_T));
        m = konvoy_metrikleri(konvoy_kostur(p, h_sim(i), s2, struct('tauc', tc_sim(j)), dt), p, s2);
        S2_e_oran(i, j) = m.e_oran_max;  S2_a_oran(i, j) = m.a_oran_max;
        S2_min_d(i, j) = m.min_d;  S2_doyma(i, j) = m.doyma;
    end
    fprintf('.');
end
fprintf('\n');
kararli_S3 = S3_oran <= tol_zaman;
kararli_S2 = S2_e_oran <= tol_zaman;

%% 3. Sınırların karşılaştırılması (her sim gecikmesinde h_min)
ilk = @(v, x) ifelse(any(v), x(find(v, 1)), NaN);
karsilastirma = table();
for j = 1:nt
    ja = find(abs(tc_an - tc_sim(j)) < 1e-9);
    hmin_an = ilk(kararli_an(:, ja), h_an);
    hmin_S3 = ilk(kararli_S3(:, j), h_sim);
    hmin_S2 = ilk(kararli_S2(:, j), h_sim);
    hmin_an_tol = ilk(kararli_an_tol(:, ja), h_an);
    uyum = sinir_uyumu(hmin_an, hmin_S3);
    uyum_tol = sinir_uyumu(hmin_an_tol, hmin_S3);
    % aynı ızgarada nokta nokta uyum (analitik değer sim ızgarasında)
    kararli_an_iz = sup_gamma_homojen(p, h_sim, tc_sim(j)) <= 1 + 1e-6;
    karsilastirma = [karsilastirma; table(1e3*tc_sim(j), hmin_an, hmin_an_tol, hmin_S3, hmin_S2, ...
        hmin_S3 - hmin_an, uyum, uyum_tol, nnz(kararli_an_iz(:) ~= kararli_S3(:, j)), any(S2_doyma(:, j)), ...
        'VariableNames', {'tauc_ms', 'hmin_analitik', 'hmin_analitik_tol', 'hmin_S3', 'hmin_S2', 'fark_S3', ...
                          'uyum', 'uyum_tol', 'farkli_nokta_S3', 'S2_doyma_var'})]; %#ok<AGROW>
end
basari = all(karsilastirma.uyum);
basari_tol = all(karsilastirma.uyum_tol);

%% 4. Ekrana yaz ve kaydet
k = kazanclar();
fprintf('\n=== Kp = %.1f, Kd = %.1f, Kf = %.1f; analitik ve simülasyon sınırları ===\n', k.Kp, k.Kd, k.Kf);
disp(karsilastirma);
fprintf('S3 noktaları: %d / %d noktada analitik ile aynı sınıf\n', nh*nt - sum(karsilastirma.farkli_nokta_S3), nh*nt);
fprintf('En büyük |ölçülen S3 oranı - analitik |Gamma(w*)||: %.4f\n', max(abs(S3_oran(:) - S3_gamma(:))));
if basari, d = 'GEÇTİ'; else, d = 'KALDI'; end
fprintf('İP6 başarı ölçütü, katı (analitik sup <= 1): %s\n', d);
if basari_tol, d = 'GEÇTİ'; else, d = 'KALDI'; end
fprintf('İP6 başarı ölçütü, eşik eşleşmiş (analitik sup <= %.2f): %s\n', tol_zaman, d);

hedef = fullfile(kok, 'sonuclar');
if ~exist(hedef, 'dir'), mkdir(hedef); end
writetable(karsilastirma, fullfile(hedef, 'harita_karsilastirma.csv'));
kazanc = k;
save(fullfile(hedef, 'harita_simulasyon.mat'), 'kazanc', 'p', 'h_sim', 'tc_sim', 'h_an', 'tc_an', 'G_an', ...
    'S3_oran', 'S3_w_sec', 'S3_gamma', 'S2_e_oran', 'S2_a_oran', 'S2_min_d', 'S2_doyma', ...
    'kararli_S3', 'kararli_S2', 'tol_zaman', 'karsilastirma', 'basari', 'basari_tol');
fprintf('Sonuçlar kaydedildi: %s\n', hedef);

function u = sinir_uyumu(h_an, h_sim)
if isnan(h_an) && isnan(h_sim), u = true;
elseif isnan(h_an) || isnan(h_sim), u = false;
else, u = abs(h_sim - h_an) <= 0.1 + 1e-9;
end
end

function y = ifelse(c, a, b)
if c, y = a; else, y = b; end
end
