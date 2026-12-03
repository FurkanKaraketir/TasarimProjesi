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
% Başlık yoktur; açıklama Word'deki şekil altyazısındadır.
% Kullanım: sekilleri_uret içinden veya doğrudan (teknik/kodlar/Gecikme içinde).

kok_g = fileparts(mfilename('fullpath'));
dosya = fullfile(kok_g, 'sonuclar', 'gecikme_sonuclari.mat');
if ~isfile(dosya) || isempty(whos('-file', dosya, 'ozetC'))
    run(fullfile(kok_g, 'gecikme_deneyi.m'));     % içinde clear var
    kok_g = fileparts(mfilename('fullpath'));
    dosya = fullfile(kok_g, 'sonuclar', 'gecikme_sonuclari.mat');
end
addpath(fullfile(kok_g, '..', 'CACC_Coklu'));
R = load(dosya);
A = R.asamaA;  p = R.p;  dt = R.dt;
renk = lines(5);
gri  = [0.45 0.45 0.45];
kostur = @(pp, h, s, ol) coklu_olay_sim(setfield(pp, 'v0', s.v0), h, ...
    setfield(ol, 'dur_korumasi', true), s.profil, s.T, dt); %#ok<SFLD>
bicim = @(ax) set(ax, 'FontName', 'Times New Roman', 'FontSize', 9, 'Layer', 'top', ...
    'TitleHorizontalAlignment', 'left', 'TitleFontWeight', 'normal');

%% Şekil 1: Aşama A ölçütleri
olc = {'RMSE_e_top', '\Sigma RMSE(e_i) (m)',        '(a) Spacing-error RMSE'
       't_yerlesme', 'Settling time (s)',           '(b) Settling time, |e_i| < 0.1 m'
       'e_oran_max', 'max_i ||e_i||_\infty / ||e_{i-1}||_\infty', '(c) Peak spacing-error ratio'
       'max_jerk',   'max |j_i| (m/s^3)',            '(d) Peak jerk'};
sen = {'S2', 'S4'};
f1 = figure('Name', 'Stage A metrics', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f1, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for k = 1:size(olc, 1)
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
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
lg = legend(ax, l, {'S2 braking, CACC h = 0.6 s', 'S4 stop-and-go, CACC h = 0.6 s', ...
    'ACC, h = 0.6 s (same color = same scenario)', 'ACC, h = 1.2 s'}, 'NumColumns', 2);
lg.Layout.Tile = 'south';  set(lg, 'FontName', 'Times New Roman', 'FontSize', 9);

%% Şekil 2: S2 mesafe hataları
s2 = R.S(strcmp({R.S.ad}, 'S2'));
durum = {R.p_acc, 0,     '(a) ACC, h = 0.6 s'
         p,       0,     '(b) CACC, h = 0.6 s, \tau_c = 0 ms'
         p,       0.100, '(c) CACC, h = 0.6 s, \tau_c = 100 ms'
         p,       0.200, '(d) CACC, h = 0.6 s, \tau_c = 200 ms'};
f2 = figure('Name', 'S2 spacing errors', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 11]);
tl = tiledlayout(f2, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
eksen = gobjects(1, 4);
for k = 1:4
    o = kostur(durum{k, 1}, R.h_cacc, s2, struct('tauc', durum{k, 2}));
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    for i = 1:3
        plot(ax, o.tout, o.e_log(:, i), 'Color', renk(i + 2*(i == 3), :), 'LineWidth', 1.3);
    end
    xline(ax, [5 8], ':', 'Color', gri, 'HandleVisibility', 'off');
    xlim(ax, [0 25]);  xlabel(ax, 'Time (s)');  ylabel(ax, 'e_i = d_i - d_{des,i} (m)');
    title(ax, durum{k, 3});  bicim(ax);
    eksen(k) = ax;
end
linkaxes(eksen, 'y');
lg = legend(eksen(1), {'Follower 1', 'Follower 2', 'Follower 3'}, 'NumColumns', 3);
lg.Layout.Tile = 'south';  set(lg, 'FontName', 'Times New Roman', 'FontSize', 9);

%% Şekil 3: S3, analitik |Gamma(jw)| ve ölçülen oranlar
S3 = R.S3;
w = logspace(-1, log10(3), 400);
egri = {R.p_acc, 0.6, 0,     gri,        ':',  'ACC, h = 0.6 s'
        R.p_acc, 1.2, 0,     gri,        '--', 'ACC, h = 1.2 s'
        p,       0.6, 0,     renk(1, :), '-',  'CACC, \tau_c = 0 ms'
        p,       0.6, 0.100, renk(2, :), '-',  'CACC, \tau_c = 100 ms'
        p,       0.6, 0.200, renk(5, :), '-',  'CACC, \tau_c = 200 ms'};
f3 = figure('Name', 'S3 string stability', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 9]);
ax = axes(f3);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
l = gobjects(1, size(egri, 1));
for k = 1:size(egri, 1)
    [pp, hh, tc] = egri{k, 1:3};
    l(k) = plot(ax, w, abs(gamma_w(pp, hh, tc, w)), egri{k, 5}, 'Color', egri{k, 4}, 'LineWidth', 1.4);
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

%% Şekil 4: Aşama B
B = R.asamaB(strcmp(R.asamaB.durum, 'nominal'), :);
Z = R.ozetB(strcmp(R.ozetB.durum, 'nominal'), :);
olB = struct('tauc', 0, 'tauc_rastgele', R.tauc_B, 'tutma', R.tutma, 'arac_bazli', false, ...
             'en_yeni_mesaj', true, 'tohum', 1);
o = kostur(p, R.h_cacc, s2, olB);
f4 = figure('Name', 'Stage B', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f4, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(tl, [1 2]);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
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
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    b = B(strcmp(B.senaryo, sen{s}), :);
    x = b.RMSE_e_top;  n = numel(x);
    ort = mean(x);  yari = Z.GA95_ust(strcmp(Z.senaryo, sen{s}) & strcmp(Z.olcut, 'RMSE_e_top')) - ort;
    c100 = A.RMSE_e_top(strcmp(A.senaryo, sen{s}) & strcmp(A.yapi, 'CACC') & abs(A.tauc_ms - 100) < 1e-6);
    c150 = A.RMSE_e_top(strcmp(A.senaryo, sen{s}) & strcmp(A.yapi, 'CACC') & abs(A.tauc_ms - 150) < 1e-6);
    bant = fill(ax, [0.5 n+0.5 n+0.5 0.5], c100*[0.9 0.9 1.1 1.1], [0.92 0.92 0.92], 'EdgeColor', 'none');
    ga   = fill(ax, [0.5 n+0.5 n+0.5 0.5], ort + yari*[-1 -1 1 1], renk(1, :), ...
        'FaceAlpha', 0.2, 'EdgeColor', 'none');
    l1 = yline(ax, c100, 'k-',  'LineWidth', 1.2);
    l2 = yline(ax, c150, 'k--', 'LineWidth', 1.1);
    l3 = yline(ax, ort, '-', 'Color', renk(1, :), 'LineWidth', 1.2);
    l4 = plot(ax, b.tohum, x, 'o', 'Color', renk(1, :), 'MarkerFaceColor', renk(1, :), 'MarkerSize', 4);
    xlim(ax, [0.5 n + 0.5]);  xticks(ax, 1:n);  ylim(ax, c100*[0.86 1.14]);
    xlabel(ax, 'Random seed');  ylabel(ax, '\Sigma RMSE(e_i) (m)');  title(ax, etiket{s});
    bicim(ax);
end
lg = legend(ax, [l4 l3 ga l1 l2 bant], {'\tau_c(t), one seed', 'mean of seeds', ...
    '95% confidence interval', 'constant 100 ms', 'constant 150 ms', '\pm10% of 100 ms (RQ3)'}, ...
    'NumColumns', 3);
lg.Layout.Tile = 'south';  set(lg, 'FontName', 'Times New Roman', 'FontSize', 9);

%% Şekil 5: S5, kararlılık sınırına yakın noktalar
durumlar = {'sinir_h', 'sinir_tauc'};
f5 = figure('Name', 'Stage B near boundary', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f5, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
harf = 'abcd';  k = 0;
for s = 1:2
    for d = 1:2
        k = k + 1;
        ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
        z = R.ozetB(strcmp(R.ozetB.durum, durumlar{d}) & strcmp(R.ozetB.senaryo, sen{s}) & ...
                    strcmp(R.ozetB.olcut, 'RMSE_e_top'), :);
        b = R.asamaB(strcmp(R.asamaB.durum, durumlar{d}) & strcmp(R.asamaB.senaryo, sen{s}), :);
        n = height(b);
        bant = fill(ax, [0.5 n+0.5 n+0.5 0.5], z.sabit_ort*[0.9 0.9 1.1 1.1], [0.92 0.92 0.92], 'EdgeColor', 'none');
        ga   = fill(ax, [0.5 n+0.5 n+0.5 0.5], [z.GA95_alt z.GA95_alt z.GA95_ust z.GA95_ust], renk(1, :), ...
            'FaceAlpha', 0.2, 'EdgeColor', 'none');
        l1 = yline(ax, z.sabit_ort, 'k-',  'LineWidth', 1.2);
        l2 = yline(ax, z.sabit_ust, 'k--', 'LineWidth', 1.1);
        l3 = yline(ax, z.ortalama, '-', 'Color', renk(1, :), 'LineWidth', 1.2);
        l4 = plot(ax, b.tohum, b.RMSE_e_top, 'o', 'Color', renk(1, :), 'MarkerFaceColor', renk(1, :), 'MarkerSize', 4);
        y = [b.RMSE_e_top; z.sabit_ort*[0.88; 1.12]; z.sabit_ust];
        xlim(ax, [0.5 n + 0.5]);  xticks(ax, 1:n);  ylim(ax, [min(y) max(y)] + 0.06*(max(y) - min(y))*[-1 1]);
        xlabel(ax, 'Random seed');  ylabel(ax, '\Sigma RMSE(e_i) (m)');
        title(ax, [sprintf('(%s) %s, h = %.2f s, ', harf(k), sen{s}, z.h_s), '\tau_c(t) ~ ', ...
            sprintf('U[%.0f, %.0f] ms', z.tauc_alt_ms, z.tauc_ust_ms)]);
        bicim(ax);
    end
end
lg = legend(ax, [l4 l3 ga l1 l2 bant], {'\tau_c(t), one seed', 'mean of seeds', '95% confidence interval', ...
    'constant mean delay', 'constant upper bound', '\pm10% of constant mean (RQ3)'}, 'NumColumns', 3);
lg.Layout.Tile = 'south';  set(lg, 'FontName', 'Times New Roman', 'FontSize', 9);

%% Şekil 6: Aşama C, feedforward süzgeci
C = R.ozetC;  senC = {'S2', 'S2_siddetli', 'S4'};  adC = {'S2 braking', 'S2 severe', 'S4 stop-and-go'};
rC = renk([1 4 2], :);
f6 = figure('Name', 'Stage C filter', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 12]);
tl = tiledlayout(f6, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
olcC = {'max_jerk', 'max |j_i| (m/s^3)', '(a) Peak jerk'; 'RMSE_e_top', '\Sigma RMSE(e_i) (m)', '(b) Spacing-error RMSE'};
lC = gobjects(1, 3);
for k = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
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
ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
tf_iz = 0:0.01:0.6;  tcs = [0 0.1 0.2];  rS = renk([1 2 5], :);  lS = gobjects(1, 3);
for j = 1:3
    g = arrayfun(@(tf) max(abs(gamma_w(setfield(p, 'ff_filtre', tf), R.h_cacc, tcs(j), logspace(-3, 2, 3000)))), tf_iz); %#ok<SFLD>
    lS(j) = plot(ax, tf_iz, g, 'Color', rS(j, :), 'LineWidth', 1.4);
end
yline(ax, 1, 'k-', 'LineWidth', 0.8);
xlabel(ax, 'Feedforward filter time constant \tau_f (s)');  ylabel(ax, 'sup_\omega |\Gamma(j\omega)|');
title(ax, '(c) String stability at h = 0.6 s');
legend(ax, lS, {'\tau_c = 0 ms', '\tau_c = 100 ms', '\tau_c = 200 ms'}, 'Location', 'northwest');
bicim(ax);
ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
tf_goster = [0 0.1 0.3];  rT = renk([1 2 5], :);  lT = gobjects(1, 3);
for j = 1:3
    o = kostur(setfield(p, 'ff_filtre', tf_goster(j)), R.h_cacc, s2, struct('tauc', R.tauc_C)); %#ok<SFLD>
    jerk = (o.u_log(:, 2) - o.a_log(:, 2))/p.tau;
    lT(j) = plot(ax, o.tout, jerk, 'Color', rT(j, :), 'LineWidth', 1.2);
end
xlim(ax, [3 12]);  xlabel(ax, 'Time (s)');  ylabel(ax, 'j_1 (m/s^3)');
title(ax, '(d) Follower 1 jerk in S2, \tau_c = 100 ms');
legend(ax, lT, {'\tau_f = 0 (no filter)', '\tau_f = 0.1 s', '\tau_f = 0.3 s'}, 'Location', 'southeast');
bicim(ax);
lg = legend(nexttile(tl, 1), lC, adC, 'NumColumns', 3);
lg.Layout.Tile = 'south';  set(lg, 'FontName', 'Times New Roman', 'FontSize', 9);

%% Yerel fonksiyonlar
function G = gamma_w(p, h, tauc, w)
% Homojen konvoy, u mesajı: Gamma(s) = V_i/V_{i-1} (rapor Denk. 7), gecikme_deneyi.m ile aynı
s = 1j*w;
ff = p.ka*(p.tau*s + 1).*s.^2.*exp(-tauc*s);
if isfield(p, 'ff_filtre') && p.ff_filtre > 0, ff = ff ./ (p.ff_filtre*s + 1); end
G = (ff + p.kv*s + p.Kp) ./ (p.tau*s.^3 + s.^2 + (p.kv + p.Kp*h)*s + p.Kp);
end
