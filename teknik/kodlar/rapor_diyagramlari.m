%% RAPOR DİYAGRAMLARI - İngilizce akış şeması ve blok diyagramları
% Final raporun Methodology bölümündeki üç diyagramı siyah-beyaz çizer
% (simülasyon yok): 1) yöntem akış şeması (iş paketleriyle), 2) takipçi i
% için CACC blok diyagramı, 3) RoadRunner Scenario - Simulink eş-simülasyon
% mimarisi. Kutularda kısa etiketler vardır; ayrıntı Word'deki şekil
% altyazısındadır. Şekiller Word'e konacakları boyutta çizilir (akış şeması
% 14.7 cm, diğerleri 16 cm genişlik), böylece yazılar raporda 9 punto kalır.
% Kullanım: sekilleri_uret içinden (rapor_akis_semasi.png,
% rapor_blok_diyagrami.png, rapor_es_simulasyon.png).

close all force
beyaz = [1 1 1];

%% 1) Yöntem akış şeması
xc = 7.25; xl = 4.2; xr = 10.3;
yeni_sekil('Report: methodology flowchart', 14.7, 12.1, [-0.1 14.6], [2.1 14.2]);
kutu(xc, 13.6, 7.5, 0.9, {'Literature review, RQ1-RQ3 (WP1)'}, beyaz);
kutu(xc, 12.1, 7.5, 0.9, {'Vehicle and platoon model (WP2)'}, beyaz);
kutu(xl, 10.6, 4.8, 0.9, {'Controller design (WP3)'}, beyaz);
kutu(xr, 10.6, 4.8, 0.9, {'V2V delay model (WP4)'}, beyaz);
kutu(xl, 9.1, 4.8, 0.9, {'Analytical: sup|\Gamma(j\omega)|'}, beyaz);
kutu(xr, 9.1, 4.8, 0.9, {'Simulation: S1-S5'}, beyaz);
kutu(xc, 7.6, 7.5, 0.9, {'Performance metrics (WP6)'}, beyaz);
romb(xc, 5.9, 4.0, 1.4, {'Boundaries', 'agree?'});
kutu(xc, 4.2, 6.0, 0.9, {'Delay-headway map, RQ1-RQ3'}, beyaz);
kutu(xc, 2.7, 6.0, 0.9, {'Report and presentation (WP7)'}, beyaz);
kutu(0.95, 5.9, 1.5, 1.0, {'Check', 'model'}, beyaz);
kutu(12.3, 5.9, 2.6, 1.2, {'RoadRunner', 'demo (WP5)'}, beyaz);
ok([xc 13.15], [xc 12.55]);
ok([xc-1.2 11.65], [xl 11.05]);  ok([xc+1.2 11.65], [xr 11.05]);
ok([xl 10.15], [xl 9.55]);       ok([xr 10.15], [xr 9.55]);
ok([xl 8.65], [xl 8.05]);        ok([xr-1.2 8.65], [xr-1.2 8.05]);
ok([xc 7.15], [xc 6.6]);
ok([xc 5.2], [xc 4.65]);         yazi(xc+0.6, 4.93, 'yes', 9);
ok([xc-2.0 5.9], [1.7 5.9]);     yazi(3.45, 6.15, 'no', 9);
cizgi([0.95 6.4; 0.95 10.6]);    ok([0.95 10.6], [1.8 10.6]);
ok([12.3 8.65], [12.3 6.5]);
ok([xc 3.75], [xc 3.15]);
cizgi([12.3 5.3; 12.3 2.7]);     ok([12.3 2.7], [10.25 2.7]);

%% 2) Takipçi i için CACC blok diyagramı
yeni_sekil('Report: CACC block diagram', 16, 6.06, [-0.4 18.6], [0 7.2]);
cerceve(1.7, 1.9, 7.45, 5.0, 'CACC controller, follower i');
cerceve(10.05, 2.3, 7.15, 2.2, 'Vehicle i');
yazi(0.2, 6.0, {'u_{i-1}', '(V2V)'}, 9);
kutu(3.6, 6.0, 2.0, 0.9, {'e^{-\tau_c s}'}, beyaz);
kutu(6.6, 6.0, 1.2, 0.9, {'K_f'}, beyaz);
yazi(0.2, 3.5, {'p_{i-1}, v_{i-1}', '(radar)'}, 9);
kutu(3.6, 3.5, 2.0, 0.9, {'d_i, \Delta v_i'}, beyaz);
kutu(6.4, 3.5, 2.9, 0.9, {'K_p e_i + K_d \Delta v_i'}, beyaz);
toplam(8.6, 3.5);
kutu(11.0, 3.5, 1.4, 0.9, {''}, beyaz);  doyum_ikonu(11.0, 3.5);
pp = konvoy_parametreleri();
yazi(11.0, 2.75, sprintf('[%g, %g] m/s^2', pp.u_min, pp.u_max), 8);
kutu(12.9, 3.5, 1.9, 0.9, {'1 / (\tau s + 1)'}, beyaz);
kutu(14.8, 3.5, 0.9, 0.9, {'1/s'}, beyaz);
kutu(16.4, 3.5, 0.9, 0.9, {'1/s'}, beyaz);
ok([1.3 6.0], [2.6 6.0]);  ok([4.6 6.0], [6.0 6.0]);
cizgi([7.2 6.0; 8.6 6.0]); ok([8.6 6.0], [8.6 3.85]);
ok([1.3 3.5], [2.6 3.5]);  ok([4.6 3.5], [4.95 3.5]);  ok([7.85 3.5], [8.25 3.5]);
ok([8.95 3.5], [10.3 3.5]); yazi(9.75, 3.85, 'u_i', 9);
ok([11.7 3.5], [11.95 3.5]); ok([13.85 3.5], [14.35 3.5]); yazi(14.1, 3.85, 'a_i', 9);
ok([15.25 3.5], [15.95 3.5]); yazi(15.6, 3.85, 'v_i', 9);
ok([16.85 3.5], [18.1 3.5]); yazi(17.75, 3.85, 'p_i', 9);
cizgi([9.45 3.5; 9.45 6.3; 10.6 6.3]); ok([10.6 6.3], [11.2 6.3]);
yazi(13.4, 6.3, 'u_i to follower i+1', 9);
cizgi([15.6 3.5; 15.6 1.3; 6.4 1.3]); ok([6.4 1.3], [6.4 3.05]);
cizgi([17.6 3.5; 17.6 0.5; 3.6 0.5]); ok([3.6 0.5], [3.6 3.05]);
yazi(11.5, 1.0, 'v_i', 9); yazi(11.5, 0.2, 'p_i', 9);

%% 3) Eş-simülasyon mimarisi
yeni_sekil('Report: co-simulation architecture', 16, 5.83, [-0.2 18.2], [-0.1 6.6]);
kutu(2.6, 5.0, 5.0, 1.8, {'\bfRoadRunner Scenario\rm', 'road, 4 actors, playback'}, beyaz);
kutu(9.0, 5.0, 4.6, 1.8, {'\bfSimulink\rm', 'vehicles, controllers'}, beyaz);
kutu(15.4, 5.0, 5.0, 1.8, {'\bfV2V channel model\rm', 'constant and variable delay'}, beyaz);
kutu(9.0, 1.0, 9.0, 1.6, {'\bfMATLAB scripts\rm', 'batch runs, metrics, figures'}, beyaz);
ok([6.7 5.5], [5.1 5.5]);   yazi(5.9, 6.25, 'p_i, v_i', 8);
ok([5.1 4.5], [6.7 4.5]);   yazi(5.9, 3.75, 'sim. time', 8);
ok([11.3 5.5], [12.9 5.5]); yazi(12.1, 6.25, 'u_i(t)', 8);
ok([12.9 4.5], [11.3 4.5]); yazi(12.1, 3.75, 'u_{i-1}(t-\tau_c)', 8);
ok([8.2 1.8], [8.2 4.1]);   yazi(6.6, 2.95, 'parameters', 8);
ok([9.8 4.1], [9.8 1.8]);   yazi(11.0, 2.95, 'logs', 8);

%% Yerel fonksiyonlar
function yeni_sekil(ad, gen, yuk, xl, yl)
figure('Name', ad, 'Color', 'w', 'Units', 'centimeters', 'Position', [2 2 gen yuk]);
axes('Position', [0 0 1 1]); hold on; axis equal off;
xlim(xl); ylim(yl);
end

function kutu(x, y, w, h, metin, renk)
rectangle('Position', [x - w/2, y - h/2, w, h], 'Curvature', 0.08, ...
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
plot(x + [-0.55 0.55], [y y], 'k:', 'LineWidth', 0.5);
plot([x x], y + [-0.35 0.35], 'k:', 'LineWidth', 0.5);
plot(x + [-0.5 -0.18 0.18 0.5], y + [-0.25 -0.25 0.25 0.25], 'k-', 'LineWidth', 1.3);
end

function cerceve(x, y, w, h, etiket)
rectangle('Position', [x, y, w, h], 'LineStyle', '--', 'EdgeColor', 'k', 'LineWidth', 0.6);
text(x + 0.1, y + h - 0.05, etiket, 'VerticalAlignment', 'top', ...
    'FontName', 'Times New Roman', 'FontSize', 8, 'FontAngle', 'italic', 'Color', 'k');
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
