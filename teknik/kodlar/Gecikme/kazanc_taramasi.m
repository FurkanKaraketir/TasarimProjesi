%% İP3 KAZANÇ IZGARA TARAMASI (ara rapor Bölüm 2.3)
% Kp in {0.2, 0.3, ..., 1.0} 1/s^2, Kd in {0.4, 0.6, ..., 1.6} 1/s, Kf in {0.5, 0.6, ..., 1.0}
% -> 9 x 7 x 6 = 378 set. Bir set şu koşullarla elenmez:
%   Denk. 8 (tek araç kararlılığı) ve Denk. 9 (sup|Gamma| <= 1) h = 0.6 s'de, 0-200 ms
%   arasındaki her sabit gecikme için (5 ms adım).
% Kalan setlerden tauc = 100 ms'de en küçük string-stable h (h_min, 0.01 s adım) seçilir;
% eşitlikte S2'de (h = 0.6 s, tauc = 100 ms) toplam RMSE(e), sonra tepe jerk küçük olan.
% Eşitlik penceresi: en iyi h_min'den en çok bir ızgara adımı (0.01 s) büyük olan setler eşit
% sayılır. Rapordaki kural yalnız tam eşitliği sayıyordu; ilk sıralar arasındaki fark 0.001 s
% düzeyindeydi (ızgaranın altında) ve seçim bu farkla belirleniyordu (ekip kararı, 3 Aralık 2026).
% Seçilen set için İP3 kabul ölçütleri de kontrol edilir (Tablo 10). Seçim ../kazanclar.m
% dosyasına elle yazılır; bu betik dosyayı değiştirmez.
% Kullanım (teknik/kodlar/Gecikme içinde):  kazanc_taramasi     Süre: ~1 dakika.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));

Kp_iz = 0.2:0.1:1.0;
Kd_iz = 0.4:0.2:1.6;
Kf_iz = 0.5:0.1:1.0;
h_cacc = 0.6;
tauc_iz = 0:0.005:0.200;        % Denk. 9 kontrolü (s)
tauc_sec = 0.100;               % seçim gecikmesi (s)
h_iz = 0.10:0.01:2.00;          % h_min ızgarası, analitik harita ile aynı (s)
dt = 0.01;
w = logspace(-3, 2, 5000);

p0 = konvoy_parametreleri();
S = konvoy_senaryolari();  s2 = S(strcmp({S.ad}, 'S2'));

%% 1. Analitik eleme
[KP, KD, KF] = ndgrid(Kp_iz, Kd_iz, Kf_iz);
n = numel(KP);
sonuc = table(KP(:), KD(:), KF(:), false(n, 1), false(n, 1), NaN(n, 1), NaN(n, 1), NaN(n, 1), ...
    'VariableNames', {'Kp', 'Kd', 'Kf', 'denk8', 'denk9_0_200ms', 'supGamma_max', 'hmin_100ms', 'hmax_100ms'});
fprintf('Analitik eleme: %d set', n);
for k = 1:n
    p = p0;  p.Kp = KP(k);  p.kv = KD(k);  p.ka = KF(k);
    % Denk. 8: tau*s^3 + s^2 + (Kd + Kp*h)*s + Kp kararlı <=> katsayılar > 0 ve Kd + Kp*h > tau*Kp
    sonuc.denk8(k) = p.kv + p.Kp*h_cacc > p.tau*p.Kp && p.Kp > 0 && p.kv + p.Kp*h_cacc > 0;
    g = zeros(size(tauc_iz));
    for j = 1:numel(tauc_iz)
        g(j) = max(abs(gamma_homojen(p, h_cacc, tauc_iz(j), w)));
    end
    sonuc.supGamma_max(k) = max(g);
    sonuc.denk9_0_200ms(k) = all(g <= 1 + 1e-6);
    if sonuc.denk8(k) && sonuc.denk9_0_200ms(k)
        [sonuc.hmin_100ms(k), sonuc.hmax_100ms(k)] = h_sinirlari(p, tauc_sec, h_iz);
    end
    if mod(k, 54) == 0, fprintf('.'); end
end
fprintf('\n');
gecen = sonuc.denk8 & sonuc.denk9_0_200ms;
fprintf('Denk. 8 sağlayan: %d, Denk. 8 ve 9 (0-200 ms) sağlayan: %d\n', nnz(sonuc.denk8), nnz(gecen));
if ~any(gecen)
    error(['Hiçbir set h = 0.6 s''de 0-200 ms boyunca string-stable değil (rapor risk tablosu, İP3). ' ...
           'Arama genişletilmeli ve danışmana danışılmalı.']);
end

%% 2. Eşitlik bozma: geçen setler için S2 (h = 0.6 s, tauc = 100 ms)
sonuc.S2_RMSE_e = NaN(n, 1);  sonuc.S2_max_jerk = NaN(n, 1);  sonuc.S2_e_oran = NaN(n, 1);
sonuc.S2_t_yerlesme = NaN(n, 1);  sonuc.S2_doyma = false(n, 1);
idx = find(gecen);
fprintf('S2 koşuları: %d set', numel(idx));
for k = idx'
    p = p0;  p.Kp = KP(k);  p.kv = KD(k);  p.ka = KF(k);
    m = konvoy_metrikleri(konvoy_kostur(p, h_cacc, s2, struct('tauc', tauc_sec), dt), p, s2);
    sonuc.S2_RMSE_e(k) = m.RMSE_e_top;  sonuc.S2_max_jerk(k) = m.max_jerk;
    sonuc.S2_e_oran(k) = m.e_oran_max;  sonuc.S2_t_yerlesme(k) = m.t_yerlesme;  sonuc.S2_doyma(k) = m.doyma;
end
fprintf('\n');

aday = sortrows(sonuc(gecen, :), {'hmin_100ms', 'S2_RMSE_e', 'S2_max_jerk'});
pencere = 0.01;                                         % bir ızgara adımı (s)
esit = aday(aday.hmin_100ms <= min(aday.hmin_100ms) + pencere + 1e-9, :);
esit = sortrows(esit, {'S2_RMSE_e', 'S2_max_jerk'});
secilen = esit(1, :);

%% 3. Seçilen set için İP3 kabul ölçütleri (Tablo 10)
p = p0;  p.Kp = secilen.Kp;  p.kv = secilen.Kd;  p.ka = secilen.Kf;
p_acc = p;  p_acc.ka = 0;
% ACC sınırı: Denk. 10 kapalı biçim ile sayısal tarama
h_ince = 0.05:0.001:3;
K1 = p.kv + p.Kp*h_ince;
b = 1 - 2*p.tau*K1;  c = K1.^2 - p.kv^2 - 2*p.Kp;
kapali = c >= 0 & (b >= 0 | b.^2 <= 4*p.tau^2*c);
h_acc_kapali = h_ince(find(kapali, 1));
h_acc_sayisal = h_sinirlari(p_acc, 0, h_ince);
m_acc = konvoy_metrikleri(konvoy_kostur(p_acc, h_cacc, s2, struct('tauc', 0), dt), p, s2);
iyilesme = 100*(1 - secilen.S2_RMSE_e/m_acc.RMSE_e_top);
olc = {
    'Denk. 8 (h = 0.6 s)',                              secilen.denk8
    'ACC sınırı: Denk. 10 ile sayısal tarama uyumlu',   abs(h_acc_kapali - h_acc_sayisal) <= 0.006
    'CACC Denk. 9, h = 0.6 s, 100 ms',                  sup_gamma_homojen(p, h_cacc, tauc_sec) <= 1 + 1e-6
    'S2 RMSE(e) ACC''den en az %40 düşük (aynı h)',     iyilesme >= 40};

%% 4. Ekrana yaz ve kaydet
fprintf('\n=== En iyi 15 set (h_min @ 100 ms, sonra S2 RMSE, sonra jerk) ===\n');
disp(aday(1:min(15, height(aday)), {'Kp', 'Kd', 'Kf', 'supGamma_max', 'hmin_100ms', 'hmax_100ms', ...
    'S2_RMSE_e', 'S2_max_jerk', 'S2_e_oran', 'S2_t_yerlesme', 'S2_doyma'}));
fprintf('Kf değerine göre geçen set sayısı ve en küçük h_min:\n');
for kf = Kf_iz
    a = aday(abs(aday.Kf - kf) < 1e-9, :);
    if isempty(a), fprintf('  Kf = %.1f: 0 set\n', kf);
    else, fprintf('  Kf = %.1f: %3d set, h_min = %.2f s\n', kf, height(a), min(a.hmin_100ms)); end
end
fprintf('\nEşitlik penceresindeki setler (h_min <= %.2f s): %d\n', min(aday.hmin_100ms) + pencere, height(esit));
fprintf('\nSEÇİLEN: Kp = %.1f, Kd = %.1f, Kf = %.1f  ->  h_min(100 ms) = %.2f s, S2 RMSE = %.3f m, jerk = %.2f m/s^3\n', ...
    secilen.Kp, secilen.Kd, secilen.Kf, secilen.hmin_100ms, secilen.S2_RMSE_e, secilen.S2_max_jerk);
fprintf('ACC sınırı (aynı Kp, Kd): Denk. 10 -> %.3f s, sayısal -> %.3f s\n', h_acc_kapali, h_acc_sayisal);
fprintf('S2, h = 0.6 s: ACC RMSE = %.3f m, CACC RMSE = %.3f m (%.0f%% düşük)\n', m_acc.RMSE_e_top, secilen.S2_RMSE_e, iyilesme);
fprintf('İP3 kabul ölçütleri:\n');
for k = 1:size(olc, 1)
    if olc{k, 2}, d = 'GEÇTİ'; else, d = 'KALDI'; end
    fprintf('  %-48s %s\n', olc{k, 1}, d);
end
k_simdi = kazanclar();
if abs(k_simdi.Kp - secilen.Kp) + abs(k_simdi.Kd - secilen.Kd) + abs(k_simdi.Kf - secilen.Kf) > 1e-9
    fprintf('\nNot: ../kazanclar.m henüz bu seti içermiyor (şu an Kp = %.1f, Kd = %.1f, Kf = %.1f).\n', ...
        k_simdi.Kp, k_simdi.Kd, k_simdi.Kf);
end

hedef = fullfile(kok, 'sonuclar');
if ~exist(hedef, 'dir'), mkdir(hedef); end
writetable(sonuc, fullfile(hedef, 'kazanc_taramasi_tum.csv'));
writetable(aday,  fullfile(hedef, 'kazanc_taramasi_gecen.csv'));
save(fullfile(hedef, 'kazanc_taramasi.mat'), 'sonuc', 'aday', 'secilen', 'Kp_iz', 'Kd_iz', 'Kf_iz', ...
    'h_cacc', 'tauc_iz', 'tauc_sec', 'h_iz', 'pencere', 'esit', 'h_acc_kapali', 'h_acc_sayisal', 'm_acc', 'iyilesme', 'olc');
fprintf('Sonuçlar kaydedildi: %s\n', hedef);
