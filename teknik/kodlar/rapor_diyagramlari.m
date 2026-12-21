%% RAPOR DİYAGRAMLARI - İngilizce akış şeması ve blok diyagramları
% Ara raporun Methodology bölümündeki üç diyagramı çizer (simülasyon yok):
%   1) yöntem akış şeması (iş paketleriyle), 2) takipçi i için CACC blok
%   diyagramı, 3) RoadRunner Scenario - Simulink eş-simülasyon mimarisi.
% Başlık yoktur; açıklama Word'deki şekil altyazısındadır.
% Kullanım: sekilleri_uret içinden (rapor_akis_semasi.png,
% rapor_blok_diyagrami.png, rapor_es_simulasyon.png).

close all force
renk_m = [0.86 0.92 1.00];   % model / kontrol
renk_g = [1.00 0.94 0.82];   % gecikme / haberleşme
renk_a = [0.88 0.96 0.88];   % analiz / çıktı
renk_r = [0.95 0.88 0.97];   % RoadRunner / raporlama

%% 1) Yöntem akış şeması
yeni_sekil('Report: methodology flowchart', 16, 19.5, [-0.6 16.6], [1.2 20.2]);
kutu(8, 19.2, 9.0, 1.3, {'Literature review, research questions RQ1-RQ3', '(WP1)'}, renk_r);
kutu(8, 16.9, 9.0, 1.3, {'Third-order vehicle model, platoon, leader profiles', '(WP2)'}, renk_m);
kutu(4.5, 14.5, 5.6, 1.5, {'ACC / CACC controller design,', 'gain tuning (WP3)'}, renk_m);
kutu(11.5, 14.5, 5.6, 1.5, {'V2V delay model: constant \tau_c', 'and time-varying \tau_c(t) (WP4)'}, renk_g);
kutu(4.5, 12.0, 5.6, 1.5, {'Frequency domain: sup|\Gamma(j\omega)|,', 'analytical h-\tau_c map'}, renk_a);
kutu(11.5, 12.0, 5.6, 1.5, {'Time domain: Simulink runs,', 'S1-S5 \times {ACC, CACC} \times \tau_c'}, renk_a);
kutu(8, 9.6, 10.0, 1.5, {'Metrics: RMSE and peak errors, jerk, settling time,', 'minimum gap, peak ratios (WP6)'}, renk_a);
romb(8, 7.0, 5.4, 2.0, {'Analytical and simulated', 'boundaries agree?'});
kutu(8, 4.4, 8.0, 1.5, {'Delay-headway design map,', 'answers to RQ1-RQ3'}, renk_a);
kutu(0.9, 7.0, 2.4, 1.9, {'Check model,', 'gains,', 'saturation'}, [1 1 1]);
kutu(14.2, 7.0, 3.4, 1.9, {'RoadRunner', 'co-simulation,', 'demo (WP5)'}, renk_r);
kutu(8, 2.1, 8.0, 1.2, {'Interim and final report, presentation (WP7)'}, renk_r);
ok([8 18.55], [8 17.55]);
ok([6 16.25], [4.5 15.25]);   ok([10 16.25], [11.5 15.25]);
ok([4.5 13.75], [4.5 12.75]); ok([11.5 13.75], [11.5 12.75]);
ok([4.5 11.25], [4.5 10.35]); ok([11.5 11.25], [11.5 10.35]);
ok([8 8.85], [8 8.0]);
ok([8 6.0], [8 5.15]);        yazi(8.45, 5.6, 'yes', 9);
ok([5.3 7.0], [2.1 7.0]);     yazi(3.7, 7.35, 'no', 9);
cizgi([0.9 7.95; 0.9 14.5]);  ok([0.9 14.5], [1.7 14.5]);
ok([14.2 11.25], [14.2 7.95]);
ok([8 3.65], [8 2.7]);
cizgi([14.2 6.05; 14.2 2.1]); ok([14.2 2.1], [12 2.1]);

%% 2) Takipçi i için CACC blok diyagramı
yeni_sekil('Report: CACC block diagram', 17, 8.2, [-0.4 18.6], [0 7.2]);
cerceve(1.7, 1.9, 7.9, 5.2, 'CACC controller of follower i  (ACC: K_f = 0)');
cerceve(10.2, 2.5, 7.0, 2.1, 'Vehicle i (third-order model)');
yazi(0.2, 6.0, {'u_{i-1}', '(V2V)'}, 9);
kutu(3.6, 6.0, 2.4, 0.9, {'e^{-\tau_c s}'}, renk_g);   yazi(3.6, 5.3, 'V2V delay', 8);
kutu(6.6, 6.0, 1.6, 0.9, {'K_f'}, renk_m);
yazi(0.2, 3.5, {'p_{i-1}, v_{i-1}', '(radar)'}, 9);
kutu(3.6, 3.5, 2.4, 1.3, {'d_i = p_{i-1} - p_i - L', '\Delta v_i = v_{i-1} - v_i'}, renk_m);
kutu(6.6, 3.5, 2.6, 1.3, {'K_p (d_i - d_0 - h v_i)', '+ K_d \Delta v_i'}, renk_m);
toplam(8.7, 3.5);
kutu(10.8, 3.5, 1.4, 0.9, {''}, [1 1 1]);  doyum_ikonu(10.8, 3.5);
pp = konvoy_parametreleri();
yazi(10.8, 1.95, {'Saturation', sprintf('[%g, %g] m/s^2', pp.u_min, pp.u_max)}, 8);
kutu(12.9, 3.5, 1.9, 0.9, {'1 / (\tau s + 1)'}, renk_m);
kutu(14.8, 3.5, 0.9, 0.9, {'1/s'}, renk_m);
kutu(16.4, 3.5, 0.9, 0.9, {'1/s'}, renk_m);
ok([1.3 6.0], [2.4 6.0]);  ok([4.8 6.0], [5.8 6.0]);
cizgi([7.4 6.0; 8.7 6.0]); ok([8.7 6.0], [8.7 3.85]);
ok([1.3 3.5], [2.4 3.5]);  ok([4.8 3.5], [5.3 3.5]);  ok([7.9 3.5], [8.35 3.5]);
ok([9.05 3.5], [10.1 3.5]); yazi(9.4, 3.85, 'u_i', 9);
ok([11.5 3.5], [11.95 3.5]); ok([13.85 3.5], [14.35 3.5]); yazi(14.1, 3.85, 'a_i', 9);
ok([15.25 3.5], [15.95 3.5]); yazi(15.6, 3.85, 'v_i', 9);
ok([16.85 3.5], [18.1 3.5]); yazi(17.75, 3.85, 'p_i', 9);
cizgi([9.8 3.5; 9.8 6.6; 10.6 6.6]); ok([10.6 6.6], [11.2 6.6]);
yazi(13.6, 6.6, 'u_i to follower i+1 (V2V)', 9);
cizgi([15.6 3.5; 15.6 1.3; 6.6 1.3]); ok([6.6 1.3], [6.6 2.85]);
cizgi([17.6 3.5; 17.6 0.5; 3.6 0.5]); ok([3.6 0.5], [3.6 2.85]);
yazi(11.5, 1.0, 'v_i', 9); yazi(11.5, 0.2, 'p_i', 9);

%% 3) Eş-simülasyon mimarisi
yeni_sekil('Report: co-simulation architecture', 17, 7.0, [-0.2 18.2], [-0.2 6.5]);
kutu(2.6, 5.0, 5.0, 2.4, {'\bfRoadRunner Scenario\rm', 'straight single-lane road,', '1 leader + 3 follower actors,', 'scenario playback'}, renk_r);
kutu(9.0, 5.0, 4.6, 2.4, {'\bfSimulink\rm', 'third-order vehicle models,', 'ACC / CACC controllers,', 'fixed step 0.01 s'}, renk_m);
kutu(15.4, 5.0, 5.0, 2.4, {'\bfV2V channel model\rm', 'Transport Delay (constant \tau_c),', 'Variable Time Delay (\tau_c(t)),', 'optional packet loss'}, renk_g);
kutu(9.0, 1.0, 9.0, 2.0, {'\bfMATLAB management and analysis scripts\rm', 'parameters, batch runs over h, \tau_c and S1-S5,', 'metrics, sup|\Gamma(j\omega)|, tables and figures'}, renk_a);
ok([6.7 5.6], [5.1 5.6]);   yazi(5.9, 5.95, 'p_i, v_i', 8);
ok([5.1 4.4], [6.7 4.4]);   yazi(5.9, 4.05, 'sim. time', 8);
ok([11.3 5.6], [12.9 5.6]); yazi(12.1, 5.95, 'u_i(t)', 8);
ok([12.9 4.4], [11.3 4.4]); yazi(12.1, 4.05, 'u_{i-1}(t-\tau_c)', 8);
ok([8.2 2.0], [8.2 3.8]);   yazi(6.9, 2.9, {'h, \tau_c, K_p,', 'K_d, K_f, profile'}, 8);
ok([9.8 3.8], [9.8 2.0]);   yazi(11.1, 2.9, {'logs e_i, v_i,', 'a_i, d_i'}, 8);

%% Yerel fonksiyonlar
function yeni_sekil(ad, gen, yuk, xl, yl)
figure('Name', ad, 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 gen yuk]);
axes('Position', [0 0 1 1]); hold on; axis equal off;
xlim(xl); ylim(yl);
end

function kutu(x, y, w, h, metin, renk)
rectangle('Position', [x - w/2, y - h/2, w, h], 'Curvature', 0.12, ...
    'FaceColor', renk, 'EdgeColor', 'k', 'LineWidth', 0.9);
yazi(x, y, metin, 9);
end

function romb(x, y, w, h, metin)
patch(x + [0 w/2 0 -w/2], y + [h/2 0 -h/2 0], [1 1 1], 'EdgeColor', 'k', 'LineWidth', 0.9);
yazi(x, y, metin, 9);
end

function toplam(x, y)
t = linspace(0, 2*pi, 60); r = 0.35;
patch(x + r*cos(t), y + r*sin(t), [1 1 1], 'EdgeColor', 'k', 'LineWidth', 0.9);
yazi(x, y, '\Sigma', 10);
end

function doyum_ikonu(x, y)
% Doyum (saturation) simgesi: eksenler ve düz-eğik-düz karakteristik
plot(x + [-0.55 0.55], [y y], '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.6);
plot([x x], y + [-0.35 0.35], '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.6);
plot(x + [-0.5 -0.18 0.18 0.5], y + [-0.25 -0.25 0.25 0.25], 'k-', 'LineWidth', 1.3);
end

function cerceve(x, y, w, h, etiket)
rectangle('Position', [x, y, w, h], 'LineStyle', '--', 'EdgeColor', [0.4 0.4 0.4]);
text(x + 0.1, y + h - 0.05, etiket, 'VerticalAlignment', 'top', ...
    'FontName', 'Times New Roman', 'FontSize', 8, 'FontAngle', 'italic', 'Color', [0.3 0.3 0.3]);
end

function yazi(x, y, metin, boyut)
text(x, y, metin, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
    'FontName', 'Times New Roman', 'FontSize', boyut, 'Interpreter', 'tex');
end

function cizgi(P)
plot(P(:, 1), P(:, 2), 'k-', 'LineWidth', 0.9);
end

function ok(p1, p2)
plot([p1(1) p2(1)], [p1(2) p2(2)], 'k-', 'LineWidth', 0.9);
d = (p2 - p1) / norm(p2 - p1); n = [-d(2) d(1)];
L = 0.28; W = 0.12;
uc = [p2; p2 - L*d + W*n; p2 - L*d - W*n];
patch(uc(:, 1), uc(:, 2), 'k', 'EdgeColor', 'k');
end
