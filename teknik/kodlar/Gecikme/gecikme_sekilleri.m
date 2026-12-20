%% GECİKME DENEYİ ŞEKİLLERİ - Aşama A ve Aşama B (İngilizce, rapor için)
% gecikme_deneyi.m'nin kaydettiği sonuclar/gecikme_sonuclari.mat dosyasını okur; dosya
% yoksa önce deneyi koşturur. Zaman yanıtları için birkaç koşuyu aynı ayarlarla yeniden yapar.
% Şekiller (açılış sırası):
%   1 rapor_gecikme_asamaA  - S2 ve S4 ölçütleri tauc'ye karşı, ACC referansları
%   2 rapor_gecikme_zaman   - S2 mesafe hataları: ACC h = 0.6 s ve CACC 0/100/200 ms
%   3 rapor_gecikme_S3      - analitik |Gamma(jw)| ve S3'te ölçülen genlik oranları
%   4 rapor_gecikme_asamaB  - değişken gecikme örneği ve S5 RMSE dağılımı (nominal nokta)
%   5 rapor_gecikme_sinir   - S5, kararlılık sınırına yakın iki noktada
%   6 rapor_gecikme_suzgec  - Aşama C: feedforward süzgecinin jerk, RMSE ve sup|Gamma| etkisi
%   7 rapor_kazanc_taramasi - İP3: 378 setin tauc = 100 ms'deki h_min değeri, seçilen set
%   8 rapor_gecikme_harita_sim - İP6: simülasyon haritası (S3, S2) ve analitik sınır
%   9 rapor_gecikme_degisken_sinir - değişken gecikmede büyütmenin başladığı frekans
%  10 rapor_gecikme_kontrol - u_i kontrol sinyalleri ve u_min, u_max sınırları
% Başlık yoktur; açıklama Word'deki şekil altyazısındadır.
% Sonuç dosyası yoksa ya da ../kazanclar.m'deki kazançlarla üretilmemişse ilgili betik
% (gecikme_deneyi, kazanc_taramasi, harita_simulasyon, degisken_gecikme_siniri) önce koşturulur;
% bu yarım saati aşabilir.
% Kullanım: sekilleri_uret içinden veya doğrudan (teknik/kodlar/Gecikme içinde).
% Yapı: her şekil kendi sekil_* fonksiyonundadır; ortak veriler G yapısında taşınır.

kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));

%% Sonuç dosyaları: yoksa ya da eski kazançlarla üretilmişse ilgili betik koşturulur
on_kosul('gecikme_sonuclari.mat', 'ozetC',      true,  fullfile(kok, 'gecikme_deneyi.m'));
on_kosul('kazanc_taramasi.mat',   'secilen',    false, fullfile(kok, 'kazanc_taramasi.m'));
on_kosul('harita_simulasyon.mat', 'basari_tol', true,  fullfile(kok, 'harita_simulasyon.m'));
on_kosul('degisken_gecikme_siniri.mat', 'manevra', true, fullfile(kok, 'degisken_gecikme_siniri.m'));

%% Ortak veriler ve şekiller (açılış sırası sekilleri_uret.m'deki dosya adlarıyla eşleşir)
R = load(fullfile(kok, 'sonuclar', 'gecikme_sonuclari.mat'));
G.kok    = kok;
G.renk   = lines(5);
G.gri    = [0.45 0.45 0.45];
G.sen    = {'S2', 'S4'};
G.s2     = R.S(strcmp({R.S.ad}, 'S2'));
G.kostur = @(pp, h, s, ol) konvoy_kostur(pp, h, s, ol, R.dt);

sekil_asamaA(R, G);    % 1 rapor_gecikme_asamaA
sekil_zaman(R, G);     % 2 rapor_gecikme_zaman
sekil_S3(R, G);        % 3 rapor_gecikme_S3
sekil_asamaB(R, G);    % 4 rapor_gecikme_asamaB
sekil_sinir(R, G);     % 5 rapor_gecikme_sinir
sekil_suzgec(R, G);    % 6 rapor_gecikme_suzgec
sekil_kazanc(G);       % 7 rapor_kazanc_taramasi
sekil_harita(R, G);    % 8 rapor_gecikme_harita_sim
sekil_degisken(G);     % 9 rapor_gecikme_degisken_sinir
sekil_kontrol(R, G);   % 10 rapor_gecikme_kontrol

%% Şekil fonksiyonları
function sekil_asamaA(R, G)
% Şekil 1: Aşama A ölçütleri
A = R.asamaA;  renk = G.renk;  gri = G.gri;  sen = G.sen;
olc = {'RMSE_e_top', '\Sigma RMSE(e_i) (m)',        '(a) Spacing-error RMSE'
       't_yerlesme', 'Settling time (s)',           '(b) Settling time, |e_i| < 0.1 m'
       'e_oran_max', 'max_i ||e_i||_\infty / ||e_{i-1}||_\infty', '(c) Peak spacing-error ratio'
       'max_jerk',   'max |j_i| (m/s^3)',            '(d) Peak jerk'};
f1 = figure('Name', 'Stage A metrics', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f1, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:size(olc, 1)
    ax = eksen_ac(nexttile(tl));
    for s = 1:2
        sec = strcmp(A.senaryo, sen{s});
        c   = A(sec & strcmp(A.yapi, 'CACC'), :);
        a06 = A(sec & strcmp(A.yapi, 'ACC') & abs(A.h_s - 0.6) < 1e-9, :);
        a12 = A(sec & strcmp(A.yapi, 'ACC') & abs(A.h_s - 1.2) < 1e-9, :);
        yline(ax, a06.(olc{k, 1}), ':',  'Color', renk(s, :), 'LineWidth', 1.4);
        yline(ax, a12.(olc{k, 1}), '--', 'Color', renk(s, :), 'LineWidth', 1.1);
        plot(ax, c.tauc_ms, c.(olc{k, 1}), '-o', 'Color', renk(s, :), ...
            'MarkerFaceColor', renk(s, :), 'MarkerSize', 4, 'LineWidth', 1.4);
    end
    if strcmp(olc{k, 1}, 'e_oran_max'), yline(ax, 1, 'k-', 'LineWidth', 0.8); end
    xlim(ax, [0 200]);  xticks(ax, 1e3*R.tauc_A);
    xlabel(ax, 'V2V delay \tau_c (ms)');  ylabel(ax, olc{k, 2});  title(ax, olc{k, 3});
    bicim(ax);
end
l = gobjects(1, 4);
l(1) = plot(ax, NaN, NaN, '-o', 'Color', renk(1, :), 'MarkerFaceColor', renk(1, :), 'MarkerSize', 4, 'LineWidth', 1.4);
l(2) = plot(ax, NaN, NaN, '-o', 'Color', renk(2, :), 'MarkerFaceColor', renk(2, :), 'MarkerSize', 4, 'LineWidth', 1.4);
l(3) = plot(ax, NaN, NaN, ':',  'Color', gri, 'LineWidth', 1.4);
l(4) = plot(ax, NaN, NaN, '--', 'Color', gri, 'LineWidth', 1.1);
alt_lejant(ax, l, {'S2 braking, CACC h = 0.6 s', 'S4 stop-and-go, CACC h = 0.6 s', ...
    'ACC, h = 0.6 s (same color = same scenario)', 'ACC, h = 1.2 s'}, 2);
end

function sekil_zaman(R, G)
% Şekil 2: S2 mesafe hataları
p = R.p;  renk = G.renk;  gri = G.gri;
durum = {R.p_acc, 0,     '(a) ACC, h = 0.6 s'
         p,       0,     '(b) CACC, h = 0.6 s, \tau_c = 0 ms'
         p,       0.100, '(c) CACC, h = 0.6 s, \tau_c = 100 ms'
         p,       0.200, '(d) CACC, h = 0.6 s, \tau_c = 200 ms'};
f2 = figure('Name', 'S2 spacing errors', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 11]);
tl = tiledlayout(f2, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
eksen = gobjects(1, 4);
for k = 1:4
    o = G.kostur(durum{k, 1}, R.h_cacc, G.s2, struct('tauc', durum{k, 2}));
    ax = eksen_ac(nexttile(tl));
    for i = 1:3
        plot(ax, o.tout, o.e_log(:, i), 'Color', renk(i + 2*(i == 3), :), 'LineWidth', 1.3);
    end
    xline(ax, [5 8], ':', 'Color', gri, 'HandleVisibility', 'off');
    xlim(ax, [0 25]);  xlabel(ax, 'Time (s)');  ylabel(ax, 'e_i = d_i - d_{des,i} (m)');
    title(ax, durum{k, 3});  bicim(ax);
    eksen(k) = ax;
end
linkaxes(eksen, 'y');
alt_lejant(eksen(1), {'Follower 1', 'Follower 2', 'Follower 3'}, 3);
end

function sekil_S3(R, G)
% Şekil 3: S3, analitik |Gamma(jw)| ve ölçülen oranlar
p = R.p;  renk = G.renk;  gri = G.gri;
S3 = R.S3;
w = logspace(-1, log10(3), 400);
egri = {R.p_acc, 0.6, 0,     gri,        ':',  'ACC, h = 0.6 s'
        R.p_acc, 1.2, 0,     gri,        '--', 'ACC, h = 1.2 s'
        p,       0.6, 0,     renk(1, :), '-',  'CACC, \tau_c = 0 ms'
        p,       0.6, 0.100, renk(2, :), '-',  'CACC, \tau_c = 100 ms'
        p,       0.6, 0.200, renk(5, :), '-',  'CACC, \tau_c = 200 ms'};
f3 = figure('Name', 'S3 string stability', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 9]);
ax = eksen_ac(axes(f3));
l = gobjects(1, size(egri, 1));
for k = 1:size(egri, 1)
    [pp, hh, tc] = egri{k, 1:3};
    l(k) = plot(ax, w, abs(gamma_homojen(pp, hh, tc, w)), egri{k, 5}, 'Color', egri{k, 4}, 'LineWidth', 1.4);
    yapi = 'CACC';  if pp.ka == 0, yapi = 'ACC'; end
    sec = strcmp(S3.yapi, yapi) & abs(S3.h_s - hh) < 1e-9 & abs(S3.tauc_ms - 1e3*tc) < 1e-6;
    plot(ax, S3.w_rad_s(sec), S3.oran_3(sec), 'o', 'Color', egri{k, 4}, ...
        'MarkerFaceColor', 'w', 'MarkerSize', 6, 'LineWidth', 1.2);
end
yline(ax, 1, 'k-', 'LineWidth', 0.8);
l(end + 1) = plot(ax, NaN, NaN, 'o', 'Color', 'k', 'MarkerFaceColor', 'w', 'MarkerSize', 6);
set(ax, 'XScale', 'log');  xlim(ax, w([1 end]));
xlabel(ax, 'Angular frequency \omega (rad/s)');  ylabel(ax, '|\Gamma(j\omega)| = |V_i / V_{i-1}|');
legend(ax, l, [egri(:, 6)', {'S3 simulation, |V_3| / |V_2|'}], 'Location', 'southwest', 'NumColumns', 2);
bicim(ax);
end

function sekil_asamaB(R, G)
% Şekil 4: Aşama B
A = R.asamaA;  p = R.p;  renk = G.renk;  gri = G.gri;  sen = G.sen;
B = R.asamaB(strcmp(R.asamaB.durum, 'nominal'), :);
Z = R.ozetB(strcmp(R.ozetB.durum, 'nominal'), :);
olB = struct('tauc', 0, 'tauc_rastgele', R.tauc_B, 'tutma', R.tutma, 'arac_bazli', false, ...
             'en_yeni_mesaj', true, 'tohum', 1);
o = G.kostur(p, R.h_cacc, G.s2, olB);
f4 = figure('Name', 'Stage B', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f4, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = eksen_ac(nexttile(tl, [1 2]));
gor = o.tout <= 10;
stairs(ax, o.tout(gor), 1e3*o.tauc_log(gor), 'Color', gri, 'LineWidth', 1.1);
plot(ax, o.tout(gor), 1e3*o.tauc_etkin_log(gor), 'Color', renk(1, :), 'LineWidth', 1.4);
yline(ax, 1e3*mean(R.tauc_B), 'k--', 'LineWidth', 0.9);
ylim(ax, [0 1e3*R.tauc_B(2)*1.45]);
xlabel(ax, 'Time (s)');  ylabel(ax, '\tau_c (ms)');
title(ax, '(a) Time-varying delay, seed 1');
legend(ax, {'drawn \tau_c(t) ~ U[50, 150] ms, hold 0.5 s', 'age of used message t - \sigma(t)', ...
    'mean, 100 ms'}, 'Location', 'north', 'NumColumns', 3);
bicim(ax);
etiket = {'(b) S2 braking', '(c) S4 stop-and-go'};
for s = 1:2
    ax = eksen_ac(nexttile(tl));
    b = B(strcmp(B.senaryo, sen{s}), :);
    x = b.RMSE_e_top;
    ort = mean(x);  yari = Z.GA95_ust(strcmp(Z.senaryo, sen{s}) & strcmp(Z.olcut, 'RMSE_e_top')) - ort;
    c100 = A.RMSE_e_top(strcmp(A.senaryo, sen{s}) & strcmp(A.yapi, 'CACC') & abs(A.tauc_ms - 100) < 1e-6);
    c150 = A.RMSE_e_top(strcmp(A.senaryo, sen{s}) & strcmp(A.yapi, 'CACC') & abs(A.tauc_ms - 150) < 1e-6);
    cizgiler = tohum_paneli(ax, b.tohum, x, c100, c150, ort, ort + yari*[-1 1], renk(1, :));
    ylim(ax, c100*[0.86 1.14]);  title(ax, etiket{s});
    bicim(ax);
end
alt_lejant(ax, cizgiler, {'\tau_c(t), one seed', 'mean of seeds', ...
    '95% confidence interval', 'constant 100 ms', 'constant 150 ms', '\pm10% of 100 ms (RQ3)'}, 3);
end

function sekil_sinir(R, G)
% Şekil 5: S5, kararlılık sınırına yakın noktalar
renk = G.renk;  sen = G.sen;
durumlar = {'sinir_h', 'sinir_tauc'};
f5 = figure('Name', 'Stage B near boundary', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f5, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
harf = 'abcd';  k = 0;
for s = 1:2
    for d = 1:2
        k = k + 1;
        ax = eksen_ac(nexttile(tl));
        z = R.ozetB(strcmp(R.ozetB.durum, durumlar{d}) & strcmp(R.ozetB.senaryo, sen{s}) & ...
                    strcmp(R.ozetB.olcut, 'RMSE_e_top'), :);
        b = R.asamaB(strcmp(R.asamaB.durum, durumlar{d}) & strcmp(R.asamaB.senaryo, sen{s}), :);
        cizgiler = tohum_paneli(ax, b.tohum, b.RMSE_e_top, z.sabit_ort, z.sabit_ust, z.ortalama, ...
            [z.GA95_alt z.GA95_ust], renk(1, :));
        y = [b.RMSE_e_top; z.sabit_ort*[0.88; 1.12]; z.sabit_ust];
        ylim(ax, [min(y) max(y)] + 0.06*(max(y) - min(y))*[-1 1]);
        title(ax, [sprintf('(%s) %s, h = %.2f s, ', harf(k), sen{s}, z.h_s), '\tau_c(t) ~ ', ...
            sprintf('U[%.0f, %.0f] ms', z.tauc_alt_ms, z.tauc_ust_ms)]);
        bicim(ax);
    end
end
alt_lejant(ax, cizgiler, {'\tau_c(t), one seed', 'mean of seeds', '95% confidence interval', ...
    'constant mean delay', 'constant upper bound', '\pm10% of constant mean (RQ3)'}, 3);
end

function sekil_suzgec(R, G)
% Şekil 6: Aşama C, feedforward süzgeci
p = R.p;  renk = G.renk;
C = R.ozetC;  senC = {'S2', 'S2_siddetli', 'S4'};  adC = {'S2 braking', 'S2 severe', 'S4 stop-and-go'};
rC = renk([1 4 2], :);
f6 = figure('Name', 'Stage C filter', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f6, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
olcC = {'max_jerk', 'max |j_i| (m/s^3)', '(a) Peak jerk'; 'RMSE_e_top', '\Sigma RMSE(e_i) (m)', '(b) Spacing-error RMSE'};
lC = gobjects(1, 3);
for k = 1:2
    ax = eksen_ac(nexttile(tl));
    for s = 1:3
        c = C(strcmp(C.senaryo, senC{s}), :);
        lC(s) = plot(ax, c.tau_f_s, c.(olcC{k, 1}), '-o', 'Color', rC(s, :), 'MarkerFaceColor', rC(s, :), ...
            'MarkerSize', 4, 'LineWidth', 1.4);
        dy = c.doyma;
        plot(ax, c.tau_f_s(dy), c.(olcC{k, 1})(dy), 'x', 'Color', 'k', 'MarkerSize', 8, 'LineWidth', 1.2);
    end
    xlabel(ax, 'Feedforward filter time constant \tau_f (s)');  ylabel(ax, olcC{k, 2});  title(ax, olcC{k, 3});
    bicim(ax);
end
ax = eksen_ac(nexttile(tl));
tf_iz = 0:0.01:0.6;  tcs = [0 0.1 0.2];  rS = renk([1 2 5], :);  lS = gobjects(1, 3);
for j = 1:3
    g = arrayfun(@(tf) max(abs(gamma_homojen(setfield(p, 'ff_filtre', tf), R.h_cacc, tcs(j), logspace(-3, 2, 3000)))), tf_iz); %#ok<SFLD>
    lS(j) = plot(ax, tf_iz, g, 'Color', rS(j, :), 'LineWidth', 1.4);
end
yline(ax, 1, 'k-', 'LineWidth', 0.8);
xlabel(ax, 'Feedforward filter time constant \tau_f (s)');  ylabel(ax, 'sup_\omega |\Gamma(j\omega)|');
title(ax, '(c) String stability at h = 0.6 s');
legend(ax, lS, {'\tau_c = 0 ms', '\tau_c = 100 ms', '\tau_c = 200 ms'}, 'Location', 'northwest');
bicim(ax);
ax = eksen_ac(nexttile(tl));
tf_goster = [0 0.1 0.3];  rT = renk([1 2 5], :);  lT = gobjects(1, 3);
for j = 1:3
    o = G.kostur(setfield(p, 'ff_filtre', tf_goster(j)), R.h_cacc, G.s2, struct('tauc', R.tauc_C)); %#ok<SFLD>
    jerk = (o.u_log(:, 2) - o.a_log(:, 2))/p.tau;
    lT(j) = plot(ax, o.tout, jerk, 'Color', rT(j, :), 'LineWidth', 1.2);
end
xlim(ax, [3 12]);  xlabel(ax, 'Time (s)');  ylabel(ax, 'j_1 (m/s^3)');
title(ax, '(d) Follower 1 jerk in S2, \tau_c = 100 ms');
legend(ax, lT, {'\tau_f = 0 (no filter)', '\tau_f = 0.1 s', '\tau_f = 0.3 s'}, 'Location', 'southeast');
bicim(ax);
alt_lejant(nexttile(tl, 1), lC, adC, 3);
end

function sekil_kazanc(G)
% Şekil 7: İP3 kazanç taraması, tauc = 100 ms'de h_min
KT = load(fullfile(G.kok, 'sonuclar', 'kazanc_taramasi.mat'));
kz = kazanclar();
f7 = figure('Name', 'Gain grid search', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 10.5]);
tl = tiledlayout(f7, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
hm = KT.sonuc.hmin_100ms;
c_lim = [min(hm(~isnan(hm))) max(hm(~isnan(hm)))];
for kf = KT.Kf_iz
    ax = eksen_ac(nexttile(tl), false);
    sec = abs(KT.sonuc.Kf - kf) < 1e-9;
    H = NaN(numel(KT.Kd_iz), numel(KT.Kp_iz));
    for r = find(sec)'
        H(abs(KT.Kd_iz - KT.sonuc.Kd(r)) < 1e-9, abs(KT.Kp_iz - KT.sonuc.Kp(r)) < 1e-9) = KT.sonuc.hmin_100ms(r);
    end
    imagesc(ax, KT.Kp_iz, KT.Kd_iz, H, 'AlphaData', ~isnan(H));
    set(ax, 'Color', [0.82 0.82 0.82]);  clim(ax, c_lim);  axis(ax, 'xy', 'tight');
    if abs(kz.Kf - kf) < 1e-9
        plot(ax, kz.Kp, kz.Kd, 'kp', 'MarkerSize', 11, 'MarkerFaceColor', 'w');
    end
    if abs(KT.secilen.Kf - kf) < 1e-9 && ~(abs(KT.secilen.Kp - kz.Kp) + abs(KT.secilen.Kd - kz.Kd) + abs(KT.secilen.Kf - kz.Kf) < 1e-9)
        plot(ax, KT.secilen.Kp, KT.secilen.Kd, 'ko', 'MarkerSize', 9, 'LineWidth', 1.4);
    end
    title(ax, sprintf('K_f = %.1f  (%d of %d sets pass)', kf, nnz(sec & ~isnan(hm)), nnz(sec)));
    xlabel(ax, 'K_p (1/s^2)');  ylabel(ax, 'K_d (1/s)');
    bicim(ax);
end
cb = colorbar(ax);  cb.Layout.Tile = 'east';  cb.Label.String = 'h_{min} at \tau_c = 100 ms (s)';
set(cb, 'FontName', 'Times New Roman', 'FontSize', 9);
end

function sekil_harita(R, G)
% Şekil 8: İP6 simülasyon haritası ve analitik sınır
renk = G.renk;
HS = load(fullfile(G.kok, 'sonuclar', 'harita_simulasyon.mat'));
f8 = figure('Name', 'Simulated map', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 8.5]);
tl = tiledlayout(f8, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
panel = {HS.kararli_S3, '(a) S3 sinusoidal disturbance: max |V_i|/|V_{i-1}| \leq 1.01'
         HS.kararli_S2, '(b) S2 braking: max_i ||e_i||_\infty/||e_{i-1}||_\infty \leq 1.01'};
[TT, HH] = meshgrid(1e3*HS.tc_sim, HS.h_sim);
l3 = gobjects(0);
for k = 1:2
    ax = eksen_ac(nexttile(tl), false);
    kararsiz = double(HS.G_an > 1 + 1e-6);
    imagesc(ax, 1e3*HS.tc_an, HS.h_an, kararsiz, 'AlphaData', 0.3*kararsiz);
    colormap(ax, [1 1 1; 0.45 0.45 0.45]);  clim(ax, [0 1]);
    [~, l0] = contour(ax, 1e3*HS.tc_an, HS.h_an, HS.G_an, [1 + 1e-6, 1 + 1e-6], 'k-', 'LineWidth', 1.6);
    [~, l5] = contour(ax, 1e3*HS.tc_an, HS.h_an, HS.G_an, [HS.tol_zaman, HS.tol_zaman], 'k--', 'LineWidth', 1.0);
    st = panel{k, 1};
    l1 = plot(ax, TT(st), HH(st), 'o', 'Color', renk(1, :), 'MarkerSize', 4, 'LineWidth', 1);
    l2 = plot(ax, TT(~st), HH(~st), 'x', 'Color', [0.8 0.1 0.1], 'MarkerSize', 5, 'LineWidth', 1.1);
    if k == 2 && any(HS.S2_doyma(:))
        l3 = plot(ax, TT(HS.S2_doyma), HH(HS.S2_doyma), 's', 'Color', 'k', 'MarkerSize', 7);
    end
    l4 = plot(ax, 100, R.h_cacc, 'kp', 'MarkerSize', 10, 'MarkerFaceColor', 'y');
    axis(ax, 'xy');  xlim(ax, [0 300]);  ylim(ax, [0.05 1.65]);
    xlabel(ax, 'V2V delay \tau_c (ms)');  ylabel(ax, 'Time headway h (s)');  title(ax, panel{k, 2});
    bicim(ax);
end
ogeler = [l0 l5 l1 l2 l4];  adlar = {'analytical boundary, sup|\Gamma| = 1', 'sup|\Gamma| = 1.01 (simulation tolerance)', ...
    'simulation: string stable', ...
    'simulation: amplifying', 'operating point'};
if ~isempty(l3), ogeler = [ogeler l3];  adlar{end+1} = 'input limit reached (S2)'; end
alt_lejant(ax, ogeler, adlar, 3);
end

function sekil_degisken(G)
% Şekil 9: değişken gecikmede büyütmenin başladığı frekans w_kr
D = load(fullfile(G.kok, 'sonuclar', 'degisken_gecikme_siniri.mat'));
w_ust = D.A.w(end);  tavan = w_ust + 0.7;         % tavan: 10 rad/s'ye kadar büyütme yok
f9 = figure('Name', 'Varying-delay boundary', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 14]);
tl = tiledlayout(f9, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

ax = eksen_ac(nexttile(tl));
renk5 = [0.45 0.45 0.45; parula(numel(D.g_ayrinti))*0.85];
l = plot(ax, D.A.w, D.oran_v', 'LineWidth', 1.4);
for i = 1:numel(l), l(i).Color = renk5(i, :); end
yline(ax, D.A.tol, 'k--', 'LineWidth', 1, 'HandleVisibility', 'off');
xlim(ax, [0 w_ust]);  xlabel(ax, '\omega (rad/s)');  ylabel(ax, 'worst ||v_i||_2 / ||v_{i-1}||_2');
title(ax, sprintf('(a) Mean %.0f ms, h = %.1f s', 1e3*D.ort_nom, D.h_nom));
adlar = compose('\\pm%d ms', round(1e3*D.g_ayrinti));  adlar{1} = 'constant';
legend(ax, l, adlar, 'Location', 'northwest', 'FontSize', 8);  bicim(ax);

ax = eksen_ac(nexttile(tl), false);
W = D.w_kr;  W(isinf(W)) = tavan;
imagesc(ax, W, 'AlphaData', ~isnan(W));
colormap(ax, interp1([0; 0.5; 1], [0.96 0.62 0.55; 1.00 0.93 0.70; 0.72 0.88 0.72], linspace(0, 1, 64)'));
clim(ax, [1 tavan]);
for i = 1:size(W, 1)
    for j = 1:size(W, 2)
        if isnan(W(i, j)), continue; end
        yazi = sprintf('%g', D.w_kr(i, j));
        if isinf(D.w_kr(i, j)), yazi = sprintf('>%d', w_ust); end
        text(ax, j, i, yazi, 'HorizontalAlignment', 'center', 'FontName', 'Times New Roman', 'FontSize', 8);
    end
end
axis(ax, 'xy');  axis(ax, 'tight');
xticks(ax, 1:2:numel(D.ort_iz));  xticklabels(ax, compose('%d', round(1e3*D.ort_iz(1:2:end))));
yticks(ax, 1:numel(D.g_iz));      yticklabels(ax, compose('%d', round(1e3*D.g_iz)));
xlabel(ax, 'Mean delay (ms)');  ylabel(ax, 'Half-width g (ms)');
title(ax, '(b) Onset frequency \omega_c (rad/s)');  bicim(ax);

ax = eksen_ac(nexttile(tl));
onset_cizgileri(ax, 1e3*D.tutma_iz, D.w_tutma, renk5([3 4 5], :), tavan);
set(ax, 'XScale', 'log');  xlim(ax, 1e3*D.tutma_iz([1 end]));  xticks(ax, [50 100 200 500 1000 2000 5000]);
xlabel(ax, 'Hold time (ms)');  ylabel(ax, '\omega_c (rad/s)');  ylim(ax, [0 tavan + 0.5]);
title(ax, sprintf('(c) Mean %.0f ms, h = %.1f s', 1e3*D.ort_nom, D.h_nom));
bicim(ax);

ax = eksen_ac(nexttile(tl));
onset_cizgileri(ax, D.h_iz, D.w_h, renk5([1 3 4 5], :), tavan);
xlabel(ax, 'Time headway h (s)');  ylabel(ax, '\omega_c (rad/s)');  ylim(ax, [0 tavan + 0.5]);
title(ax, sprintf('(d) Mean %.0f ms, hold %.1f s', 1e3*D.ort_nom, D.tutma_nom));
bicim(ax);
end

function sekil_kontrol(R, G)
% Şekil 10: lider ve takipçilerin kontrol sinyali; kesikli: sınırlayıcıdan önceki komut
p = R.p;  renk = [G.gri; G.renk([1 2 5], :)];
S = @(ad) R.S(strcmp({R.S.ad}, ad));
degisken = struct('tauc', 0.1, 'tauc_rastgele', [0.05 0.15], 'tutma', 0.5, 'arac_bazli', false, ...
    'en_yeni_mesaj', true, 'tohum', 1);
durum = {p,       S('S2'),          struct('tauc', 0.1), [0 25], '(a) CACC, S2 braking, \tau_c = 100 ms'
         p,       S('S2_siddetli'), struct('tauc', 0.2), [0 25], '(b) CACC, hard braking, \tau_c = 200 ms'
         p,       S('S4'),          degisken,            [0 70], '(c) CACC, S4, \tau_c(t) \in [50, 150] ms'
         R.p_acc, S('S2'),          struct('tauc', 0),   [0 25], '(d) ACC, S2 braking (contrast)'};
f10 = figure('Name', 'Control signals', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12.5]);
tl = tiledlayout(f10, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:4
    [pp, s, ol, xl, baslik] = durum{k, :};
    o = G.kostur(pp, R.h_cacc, s, ol);
    ax = eksen_ac(nexttile(tl));  l = gobjects(1, 6);
    l(5) = yline(ax, p.u_max, '-', 'Color', [0.8 0 0], 'LineWidth', 1.2);
    yline(ax, p.u_min, '-', 'Color', [0.8 0 0], 'LineWidth', 1.2);
    ham = ham_komut(o, pp);
    for i = 1:p.N, plot(ax, o.tout, ham(:, i), '--', 'Color', renk(i + 1, :), 'LineWidth', 0.9); end
    for i = 1:p.N + 1, l(i) = plot(ax, o.tout, o.u_log(:, i), 'Color', renk(i, :), 'LineWidth', 1.2); end
    l(6) = plot(ax, NaN, NaN, 'k--', 'LineWidth', 0.9);
    xlim(ax, xl);  ylim(ax, [-6 5.5]);  yticks(ax, -6:2:4);
    xlabel(ax, 'Time (s)');  ylabel(ax, 'u_i (m/s^2)');  title(ax, baslik);  bicim(ax);
end
alt_lejant(ax, l, {'Leader', 'Follower 1', 'Follower 2', 'Follower 3', 'limits u_{min}, u_{max}', 'before limiter'}, 3);
end

%% Yardımcı fonksiyonlar
function onset_cizgileri(ax, x, W, renkler, tavan)
% Şekil 9 (c), (d): w_kr çizgileri; büyütme bulunmayan noktalar tavanda üçgenle gösterilir.
for i = 1:size(W, 1)
    yok = isinf(W(i, :));  y = W(i, :);  y(yok) = tavan;
    plot(ax, x, y, '-', 'Color', renkler(i, :), 'LineWidth', 1.3);
    plot(ax, x(~yok), y(~yok), 'o', 'Color', renkler(i, :), 'MarkerFaceColor', renkler(i, :), 'MarkerSize', 4);
    plot(ax, x(yok), y(yok), '^', 'Color', renkler(i, :), 'MarkerFaceColor', 'w', 'MarkerSize', 5);
end
end

function cizgiler = tohum_paneli(ax, tohum, x, ref, ust, ort, ga_sinir, renk1)
% Şekil 4 ve 5: tohum başına RMSE. Değişken gecikmeli koşular (nokta), ortalamaları ve %95 GA,
% sabit gecikmeli referans (düz) ve üst sınır (kesikli), referansın +-%10 bandı (gri).
% cizgiler: lejant sırasıyla [tohum ortalama GA referans üst_sınır bant]
n = numel(x);
bant = fill(ax, [0.5 n+0.5 n+0.5 0.5], ref*[0.9 0.9 1.1 1.1], [0.92 0.92 0.92], 'EdgeColor', 'none');
ga   = fill(ax, [0.5 n+0.5 n+0.5 0.5], ga_sinir([1 1 2 2]), renk1, 'FaceAlpha', 0.2, 'EdgeColor', 'none');
l1 = yline(ax, ref, 'k-',  'LineWidth', 1.2);
l2 = yline(ax, ust, 'k--', 'LineWidth', 1.1);
l3 = yline(ax, ort, '-', 'Color', renk1, 'LineWidth', 1.2);
l4 = plot(ax, tohum, x, 'o', 'Color', renk1, 'MarkerFaceColor', renk1, 'MarkerSize', 4);
xlim(ax, [0.5 n + 0.5]);  xticks(ax, 1:n);
xlabel(ax, 'Random seed');  ylabel(ax, '\Sigma RMSE(e_i) (m)');
cizgiler = [l4 l3 ga l1 l2 bant];
end

function on_kosul(dosya, degisken, kazanca_bagli, betik)
% Sonuç dosyası güncel değilse betiği koşturur. Betik bu fonksiyonun çalışma alanında
% koştuğu için içindeki 'clear' bu betiğin değişkenlerini silmez.
if ~sonuc_guncel(dosya, degisken, kazanca_bagli), run(betik); end
end

function ax = eksen_ac(ax, izgara)
% Eksene hold ve kutu açar; izgara = false değilse ızgara da açar.
hold(ax, 'on');
if nargin < 2 || izgara, grid(ax, 'on'); end
box(ax, 'on');
end

function bicim(ax)
% Rapor yazı tipi ve başlık biçimi
set(ax, 'FontName', 'Times New Roman', 'FontSize', 9, 'Layer', 'top', ...
    'TitleHorizontalAlignment', 'left', 'TitleFontWeight', 'normal');
end

function alt_lejant(ax, varargin)
% Şeklin altına, bütün panellere ortak lejant: alt_lejant(ax, [ogeler,] adlar, n_sutun)
lg = legend(ax, varargin{1:end-1}, 'NumColumns', varargin{end});
lg.Layout.Tile = 'south';  set(lg, 'FontName', 'Times New Roman', 'FontSize', 9);
end
