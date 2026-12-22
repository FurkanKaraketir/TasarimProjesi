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
% V2V gecikmesi kanalın parçasıdır, bu yüzden kontrolcü çerçevesinin dışında
% çizilir. Radar d_i ve Delta v_i'yi doğrudan ölçer; e_i = d_i - d0 - h v_i
% için v_i geri beslenir. Komut önce sınırlanır, sonra arkadaki araca gönderilir
% (coklu_sim/coklu_olay_sim de sınırlanmış u'yu saklayıp gönderir).
yeni_sekil('Report: CACC block diagram', 16, 5.91, [-0.4 19.1], [0 7.2]);
cerceve(3.65, 1.9, 8.4, 5.0, 'CACC controller, follower i');
cerceve(12.8, 2.3, 5.4, 2.2, 'Vehicle i');
yazi(0.2, 6.0, {'u_{i-1}', '(V2V)'}, 9);
kutu(2.55, 6.0, 1.7, 0.9, {'e^{-\tau_c s}'}, beyaz);
kutu(7.6, 6.0, 1.2, 0.9, {'K_f'}, beyaz);
yazi(0.5, 3.5, {'d_i, \Delta v_i', '(radar)'}, 9);
kutu(4.95, 3.5, 1.7, 0.9, {'e_i, \Delta v_i'}, beyaz);
kutu(7.6, 3.5, 2.8, 0.9, {'K_p e_i + K_d \Delta v_i'}, beyaz);
toplam(9.7, 3.5);
kutu(11.0, 3.5, 1.3, 0.9, {''}, beyaz);  doyum_ikonu(11.0, 3.5);
pp = konvoy_parametreleri();
yazi(11.0, 2.7, sprintf('[%g, %g] m/s^2', pp.u_min, pp.u_max), 8);
kutu(14.15, 3.5, 2.0, 0.9, {'1 / (\tau s + 1)'}, beyaz);
kutu(16.05, 3.5, 0.9, 0.9, {'1/s'}, beyaz);
kutu(17.5, 3.5, 0.9, 0.9, {'1/s'}, beyaz);
ok([0.9 6.0], [1.7 6.0]);  ok([3.4 6.0], [7.0 6.0]);
cizgi([8.2 6.0; 9.7 6.0]); ok([9.7 6.0], [9.7 3.85]);
ok([1.5 3.5], [4.1 3.5]);  ok([5.8 3.5], [6.2 3.5]);  ok([9.0 3.5], [9.35 3.5]);
ok([10.05 3.5], [10.35 3.5]);
ok([11.65 3.5], [13.15 3.5]); yazi(12.35, 3.85, 'u_i', 9);
ok([15.15 3.5], [15.6 3.5]); yazi(15.37, 3.85, 'a_i', 9);
ok([16.5 3.5], [17.05 3.5]); yazi(16.77, 3.85, 'v_i', 9);
ok([17.95 3.5], [18.85 3.5]); yazi(18.55, 3.85, 'p_i', 9);
cizgi([12.65 3.5; 12.65 6.3; 13.5 6.3]); ok([13.5 6.3], [14.1 6.3]);
yazi(16.0, 6.3, 'u_i to follower i+1', 9);
cizgi([16.77 3.5; 16.77 1.3; 4.95 1.3]); ok([4.95 1.3], [4.95 3.05]);
yazi(10.8, 1.0, 'v_i', 9);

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
