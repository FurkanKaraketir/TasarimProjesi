%% CACC RAPOR ŞEKLİ - İngilizce gecikme-headway haritası
% Analitik sup|Gamma(jw)| haritası (homojen konvoy, V2V mesajı istenen ivme u).
% Gri bölge: seçilen Kf için string-unstable. Siyah çizgi seçilen Kf, mavi kesikli
% çizgi karşılaştırma için Kf = 0.5 sınırı; kırmızı noktalı çizgi ACC sınırı (Kf = 0);
% kazançlar ../kazanclar.m dosyasından gelir.
% koyu gri kesikli dikey çizgiler Stage A sabit gecikmeleri (25-200 ms).
% Simulink gerekmez. Başlık yoktur; açıklama Word'deki şekil altyazısındadır.
% Kullanım: sekilleri_uret içinden (rapor_gecikme_headway.png).

addpath(fullfile(fileparts(mfilename('fullpath')), '..'));
kz = kazanclar();
tau = 0.5;  Kp = kz.Kp;  Kd = kz.Kd;       % CACC_yonetim.m ile aynı
Kf_sec = kz.Kf;  Kf_karsi = 0.5;           % seçilen ve karşılaştırma feedforward kazancı
h_op = 0.6;  tauc_op = 0.100;              % seçilen çalışma noktası
h_iz    = 0.10:0.01:2.00;                  % (s)
tauc_iz = 0:0.005:0.300;                   % (s)
w = logspace(-3, 2, 3000);  s = 1j*w;

sup_g = @(h, Kf, tauc) max(abs((Kf*(tau*s + 1).*s.^2.*exp(-tauc*s) + Kd*s + Kp) ./ ...
                               (tau*s.^3 + s.^2 + (Kd + Kp*h)*s + Kp)));
harita = @(Kf) arrayfun(@(i) sup_g(h_iz(1 + mod(i-1, numel(h_iz))), Kf, ...
                tauc_iz(1 + floor((i-1)/numel(h_iz)))), 1:numel(h_iz)*numel(tauc_iz));
G08 = reshape(harita(Kf_sec), numel(h_iz), numel(tauc_iz));
G05 = reshape(harita(Kf_karsi), numel(h_iz), numel(tauc_iz));

% ACC sınırı (Kf = 0, gecikmeden bağımsız)
h_acc = h_iz(find(arrayfun(@(h) sup_g(h, 0, 0), h_iz) <= 1 + 1e-6, 1));

figure('Name', 'Report: delay-headway map', 'Color', 'w', ...
    'Units', 'centimeters', 'Position', [2 2 16 10]);
hold on; box on;
x = 1e3*tauc_iz;
kararsiz = double(G08 > 1 + 1e-6);
imagesc(x, h_iz, kararsiz, 'AlphaData', 0.35*kararsiz);
colormap(gca, [1 1 1; 0.45 0.45 0.45]); clim([0 1]);
[~, c1] = contour(x, h_iz, G08, [1 + 1e-6, 1 + 1e-6], 'k-',  'LineWidth', 1.8);
[~, c2] = contour(x, h_iz, G05, [1 + 1e-6, 1 + 1e-6], 'b--', 'LineWidth', 1.4);
c3 = yline(h_acc, 'r:', 'LineWidth', 1.6);
c5 = xline([25 50 100 150 200], '--', 'Color', [0.35 0.35 0.35], 'LineWidth', 0.9);   % Stage A gecikmeleri
c5 = c5(1);
c4 = plot(1e3*tauc_op, h_op, 'kp', 'MarkerSize', 11, 'MarkerFaceColor', 'y');
axis xy; xlim([0 300]); ylim([0.1 2.0]);
xlabel('V2V communication delay \tau_c (ms)'); ylabel('Time headway h (s)');
legend([c1 c2 c3 c5 c4], {sprintf('CACC boundary, K_f = %.1f', Kf_sec), ...
    sprintf('CACC boundary, K_f = %.1f', Kf_karsi), ...
    sprintf('ACC boundary (K_f = 0), h = %.2f s', h_acc), 'Stage A constant delays', ...
    'Operating point of Figure 1'}, ...
    'Location', 'northwest');
set(gca, 'FontName', 'Times New Roman', 'FontSize', 10, 'Layer', 'top');
