%% HABERLEŞME DENEMELERİ ŞEKİLLERİ (İngilizce, rapor için)
% iletisim_denemeleri.m ile aynı ayarlarla birkaç örnek koşuyu yeniden yapar (~3 dakika).
% Şekiller (açılış sırası):
%   1 rapor_iletisim_h06_sinir - h = 0.6 s, sabit 100-300 ms: sinüs yanıtı ve |Gamma(jw)|
%   2 rapor_iletisim_sicrama   - 100 -> 300 ms sıçramalarında dalga büyümesi (kısa ve uzun sıçrama)
%   3 rapor_iletisim_acc_dusus - S4: düz CACC ile 250 ms eşikte ACC'ye düşen CACC
%   4 iletisim_h_rampa         - ACC'ye düşerken h'yi 1.2 s'ye açmak (sinüs 1.2 rad/s)
%   5 rapor_iletisim_kesinti   - S4'te 20 s tam kesinti: son mesajı tutmak ile eşikler
% Not ve yorum: teknik/Iletisim_Kaybi_Denemeleri.html
% Kullanım: sekilleri_uret içinden veya doğrudan (teknik/kodlar/Gecikme içinde).

kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));
G.p = konvoy_parametreleri();  G.h = 0.6;  G.dt = 0.005;  G.tut = 0.1;
G.renk = [0.40 0.40 0.40; 0.13 0.47 0.71; 1.00 0.50 0.05; 0.84 0.15 0.16];   % lider, 1, 2, 3
G.kirmizi = [0.84 0.15 0.16];
Sc = konvoy_senaryolari();  G.S4 = Sc(strcmp({Sc.ad}, 'S4'));
G.araclar = {'Leader', 'Follower 1', 'Follower 2', 'Follower 3'};

sekil_sinir(G);      % 1 rapor_iletisim_h06_sinir
sekil_sicrama(G);    % 2 rapor_iletisim_sicrama
sekil_acc_dusus(G);  % 3 rapor_iletisim_acc_dusus
sekil_h_rampa(G);    % 4 iletisim_h_rampa
sekil_kesinti(G);    % 5 rapor_iletisim_kesinti

%% Şekil fonksiyonları
function sekil_sinir(G)
% Şekil 1: sabit gecikmede h = 0.6 s'nin sınırı
p = G.p;  T = 120;  w = 1.7;  s3 = sinus(w, T, G.dt);
tcs = [0.1 0.2 0.25 0.3];  r4 = [0.13 0.47 0.71; 0.17 0.63 0.17; 1 0.5 0.05; 0.84 0.15 0.16];
f = figure('Name', 'h = 0.6 s limit', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 18 14]);
tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
gen = zeros(numel(tcs), p.N + 1);
for j = 1:numel(tcs)
    o = konvoy_kostur(p, G.h, s3, struct('tauc', tcs(j)), G.dt);
    v = o.v_log(o.tout >= T - 30, :);  gen(j, :) = (max(v) - min(v))/2;
    if tcs(j) == 0.1 || tcs(j) == 0.3
        ax = eksen(nexttile(tl, 1 + (tcs(j) == 0.3)));
        for i = 1:4, plot(ax, o.tout - (T - 15), o.v_log(:, i) - 20, 'LineWidth', 1.2, 'Color', G.renk(i, :)); end
        xlim(ax, [0 15]);  ylim(ax, [-0.5 0.5]);  xlabel(ax, 'Time (s)');  ylabel(ax, 'v_i - 20 (m/s)');
        title(ax, sprintf('(%s) h = 0.6 s, \\tau_c = %d ms', char('a' + (tcs(j) == 0.3)), round(1e3*tcs(j))));
        if tcs(j) == 0.3
            lg = legend(ax, G.araclar, 'NumColumns', 4, 'Box', 'off');  lg.Layout.Tile = 'north';
        end
    end
end
ax = eksen(nexttile(tl, 3));
for j = 1:numel(tcs)
    plot(ax, 0:p.N, gen(j, :)/gen(j, 1), '-o', 'Color', r4(j, :), 'LineWidth', 1.3, ...
        'MarkerFaceColor', r4(j, :), 'MarkerSize', 4);
end
yline(ax, 1, 'k--');  set(ax, 'YScale', 'log');  ylim(ax, [0.5 1.6]);  yticks(ax, [0.6 0.8 1 1.2 1.4]);
xticks(ax, 0:p.N);  xlabel(ax, 'Vehicle index i (0 = leader)');  ylabel(ax, '|V_i| / |V_0|');
title(ax, '(c) Speed amplitude along the platoon, \omega = 1.7 rad/s');
legend(ax, arrayfun(@(x) sprintf('\\tau_c = %d ms', round(1e3*x)), tcs, 'UniformOutput', false), 'Location', 'northwest');
ax = eksen(nexttile(tl, 4));
ww = logspace(-1, 1, 2000);
for j = 1:numel(tcs), plot(ax, ww, abs(gamma_tf(p, G.h, tcs(j), ww)), 'Color', r4(j, :), 'LineWidth', 1.3); end
yline(ax, 1, 'k--');  xline(ax, w, ':', '\omega = 1.7 rad/s', 'LabelVerticalAlignment', 'bottom');
set(ax, 'XScale', 'log');  ylim(ax, [0.6 1.2]);  xlabel(ax, '\omega (rad/s)');  ylabel(ax, '|\Gamma(j\omega)|');
title(ax, '(d) Analytic string-stability transfer');
end

function sekil_sicrama(G)
% Şekil 2: kısa ve uzun 300 ms sıçramalarında dalga büyümesi
p = G.p;  T = 200;  w = 1.7;  s3 = sinus(w, T, G.dt);  n = round(2*(2*pi/w)/G.dt);
sabit = [0 0];
for k = 1:2
    o = konvoy_kostur(p, G.h, s3, struct('tauc', 0.1 + 0.2*(k == 2)), G.dt);
    rr = rms(o.v_log(o.tout > 30, :) - 20);  sabit(k) = rr(end)/rr(1);
end
durum = {1, 0.3, '1 s jumps to 300 ms, %.0f%% of the time'; ...
         10, 0.1, 'One 10 s jump to 300 ms, %.0f%% of the time'};
f = figure('Name', 'Delay jumps', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 18 12]);
tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for c = 1:2
    tb = sicrama_tablosu(T, G.tut, durum{c, 2}, durum{c, 1}, 2);
    o = konvoy_kostur(p, G.h, s3, struct('tauc', 0, 'tauc_tablo', tb, 'tutma', G.tut, ...
        'en_yeni_mesaj', true, 'arac_bazli', false), G.dt);
    tt = (0:numel(tb) - 1)*G.tut;
    ax = eksen(nexttile(tl, c));
    stairs(ax, tt, 1e3*tb, 'Color', G.kirmizi, 'LineWidth', 1.1);
    xlim(ax, [0 T]);  ylim(ax, [0 350]);  ylabel(ax, '\tau_c (ms)');
    pay = 100*mean(tb(1:round(T/G.tut)) > 0.2);     % bu koşuda gerçekten 300 ms'de geçen süre
    title(ax, sprintf(['(%s) ' durum{c, 3}], char('a' + c - 1), pay), 'FontSize', 9);
    ax = eksen(nexttile(tl, c + 2));
    dv = abs(o.v_log - 20);  oran = movmax(dv(:, end), n)./movmax(dv(:, 1), n);
    yl = [0.4 1.8];
    golge(ax, tt, tb > 0.2, yl, [1 0.85 0.85]);
    plot(ax, o.tout, oran, 'Color', G.renk(2, :), 'LineWidth', 1.2);  yline(ax, 1, 'k--');
    yline(ax, sabit(2), ':', 'constant 300 ms', 'LabelHorizontalAlignment', 'left', 'FontSize', 8);
    yline(ax, sabit(1), ':', 'constant 100 ms', 'LabelHorizontalAlignment', 'left', 'FontSize', 8);
    xlim(ax, [30 T]);  ylim(ax, yl);  xlabel(ax, 'Time (s)');  ylabel(ax, 'Follower 3 / leader amplitude');
    title(ax, sprintf('(%s) Amplitude ratio (shaded: 300 ms)', char('c' + c - 1)), 'FontSize', 9);
end
end

function sekil_acc_dusus(G)
% Şekil 3: S4 dur-kalk, düz CACC ile 250 ms eşikte ACC'ye düşme
p = G.p;  s = G.S4;
tb = sicrama_tablosu(s.T, G.tut, 0.3, 5, 2);
ol = struct('tauc', 0, 'tauc_tablo', tb, 'tutma', G.tut, 'en_yeni_mesaj', true, 'arac_bazli', false, ...
    'f_mesaj', 10, 'tohum', 2);
oc = konvoy_kostur(p, G.h, s, ol, G.dt);
ol.zaman_asimi = 0.25;  od = konvoy_kostur(p, G.h, s, ol, G.dt);
f = figure('Name', 'ACC fallback', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 12]);
tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = eksen(nexttile(tl));
stairs(ax, (0:numel(tb) - 1)*G.tut, 1e3*tb, 'Color', G.kirmizi, 'LineWidth', 1.1);
xlim(ax, [0 s.T]);  ylim(ax, [0 350]);  ylabel(ax, '\tau_c (ms)');
title(ax, '(a) Delay: 100 ms, 5 s jumps to 300 ms; 10 Hz messages');
ax = eksen(nexttile(tl));
for i = 1:3, plot(ax, oc.tout, oc.d_log(:, i), 'Color', G.renk(i + 1, :), 'LineWidth', 1.1); end
yline(ax, p.d0, 'k--', 'd_0');  xlim(ax, [0 s.T]);  ylim(ax, [0 15]);  ylabel(ax, 'Gap d_i (m)');
title(ax, sprintf('(b) Plain CACC (late messages used): smallest gap %.2f m', min(oc.d_log, [], 'all')));
legend(ax, G.araclar(2:4), 'Location', 'northeast', 'NumColumns', 3);
ax = eksen(nexttile(tl));
golge(ax, od.tout, od.v2v_log < 0.5, [0 15], [1 0.88 0.75]);
for i = 1:3, plot(ax, od.tout, od.d_log(:, i), 'Color', G.renk(i + 1, :), 'LineWidth', 1.1); end
yline(ax, p.d0, 'k--', 'd_0');  xlim(ax, [0 s.T]);  ylim(ax, [0 15]);
ylabel(ax, 'Gap d_i (m)');  xlabel(ax, 'Time (s)');
title(ax, sprintf('(c) Switch to ACC when message age > 250 ms (shaded): smallest gap %.2f m', min(od.d_log, [], 'all')));
end

function sekil_h_rampa(G)
% Şekil 4: ACC'ye düşerken h'yi 1.2 s'ye açmak
p = G.p;  T = 200;  s3 = sinus(1.2, T, G.dt);
tb = sicrama_tablosu(T, G.tut, 0.1, 10, 2);
taban = struct('tauc', 0, 'tauc_tablo', tb, 'tutma', G.tut, 'en_yeni_mesaj', true, 'arac_bazli', false, ...
    'f_mesaj', 10, 'tohum', 2);
yontem = {'(b) Plain CACC (late messages used)', Inf, []; '(c) Switch to ACC, h stays 0.6 s', 0.25, []; ...
          '(d) Switch to ACC, h ramps to 1.2 s at 0.1 s/s', 0.25, 1.2};
f = figure('Name', 'ACC fallback with h ramp', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 15]);
tl = tiledlayout(f, 4, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = eksen(nexttile(tl));
stairs(ax, (0:numel(tb) - 1)*G.tut, 1e3*tb, 'Color', G.kirmizi, 'LineWidth', 1.1);
xlim(ax, [60 110]);  ylim(ax, [0 350]);  ylabel(ax, '\tau_c (ms)');
title(ax, '(a) Delay: 100 ms with a 10 s jump to 300 ms; 10 Hz messages; leader 20 + 0.3 sin(1.2t) m/s');
for m = 1:3
    ol = taban;  ol.zaman_asimi = yontem{m, 2};  ol.h_kayip = yontem{m, 3};  ol.h_hiz = 0.1;
    o = konvoy_kostur(p, G.h, s3, ol, G.dt);
    ax = eksen(nexttile(tl));
    for i = 1:4, plot(ax, o.tout, o.v_log(:, i), 'Color', G.renk(i, :), 'LineWidth', 1.1); end
    xlim(ax, [60 110]);  ylim(ax, [10 28]);  ylabel(ax, 'v_i (m/s)');
    title(ax, sprintf('%s: smallest gap %.1f m', yontem{m, 1}, min(o.d_log, [], 'all')));
    if m == 1, legend(ax, G.araclar, 'NumColumns', 4, 'Location', 'south'); end
end
xlabel(ax, 'Time (s)');
end

function sekil_kesinti(G)
% Şekil 5: S4'te 4-24 s tam kesinti, son mesajı tutmak ile zaman aşımı eşikleri
p = G.p;  s = G.S4;
Y = {'Hold last message (no timeout)', Inf, []; 'Timeout 0.25 s', 0.25, 1.2; 'Timeout 0.5 s (recommended)', 0.5, 1.2; ...
    'Timeout 1 s', 1, 1.2; 'Timeout 2 s', 2, 1.2};
r = [0.40 0.40 0.40; 0.17 0.63 0.17; 1.00 0.50 0.05; 0.13 0.47 0.71; 0.84 0.15 0.16];
f = figure('Name', 'Full V2V outage', 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 12]);
tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
a1 = eksen(nexttile(tl));  a2 = eksen(nexttile(tl));
golge(a1, [4 24], [1 1], [0 16], [1 0.9 0.8]);  golge(a2, [4 24], [1 1], [0.5 1.3], [1 0.9 0.8]);
hl = gobjects(1, size(Y, 1));
for m = 1:size(Y, 1)
    o = konvoy_kostur(p, G.h, s, struct('tauc', 0.1, 'f_mesaj', 10, 'kesinti', [4 24], ...
        'zaman_asimi', Y{m, 2}, 'h_kayip', Y{m, 3}, 'h_hiz', 0.05), G.dt);
    plot(a1, o.tout, min(o.d_log, [], 2), 'Color', r(m, :), 'LineWidth', 1.2);
    hl(m) = plot(a2, o.tout, o.h_log(:, end), 'Color', r(m, :), 'LineWidth', 1.2);
end
yline(a1, p.d0, 'k--', 'd_0');  xlim(a1, [0 s.T]);  ylim(a1, [0 16]);  ylabel(a1, 'Smallest gap (m)');
title(a1, '(a) S4 stop-and-go, V2V completely lost 4-24 s (shaded)');
xlim(a2, [0 s.T]);  ylim(a2, [0.5 1.3]);  ylabel(a2, 'h of follower 3 (s)');  xlabel(a2, 'Time (s)');
legend(a2, hl, Y(:, 1), 'Location', 'northeast');       % sağ üst köşe boş, eğrileri örtmez
title(a2, '(b) Time-headway: after the timeout h opens slowly (0.05 s/s) to 1.2 s');
end

%% Yardımcılar
function s = sinus(w, T, dt)
s = sinus_senaryosu(w, T, dt);  s.profil(:, 2) = 0.3*s.profil(:, 2);
end

function G = gamma_tf(p, h, tauc, w)
s = 1i*w;
G = (p.ka*(p.tau*s + 1).*s.^2.*exp(-tauc*s) + p.kv*s + p.Kp) ./ (p.tau*s.^3 + s.^2 + (p.kv + p.Kp*h)*s + p.Kp);
end

function ax = eksen(ax)
hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');  set(ax, 'Layer', 'top');
end

function golge(ax, t, maske, yl, renk)
% maske'nin doğru olduğu zaman aralıklarını gölgeler
t = t(:);  d = diff([0; maske(:); 0]);  bas = find(d == 1);  son = find(d == -1) - 1;
for q = 1:numel(bas)
    patch(ax, t([bas(q) son(q) son(q) bas(q)]), yl([1 1 2 2]), renk, 'EdgeColor', 'none', 'HandleVisibility', 'off');
end
end
