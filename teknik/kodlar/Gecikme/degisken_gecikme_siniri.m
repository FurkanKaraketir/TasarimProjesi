%% DEĞİŞKEN GECİKMEDE STRING STABILITY SINIRI - ne zaman bozuluyor?
% Sabit gecikmede sup|Gamma| <= 1 koşulu, gecikme zamanla değişince kanıt değildir: gecikme
% sıçradıkça kullanılan mesaj da sıçrar. Bu betik bozulma sınırını simülasyonla arar.
%
% Bozucu : lider hızı 20 + A*sin(w*t), ivme genliği 0.3 m/s^2 (ivme sınırına ulaşılmaz).
% Ölçüt  : araçtan araca L2 hız oranı ||v_i - 20|| / ||v_{i-1} - 20||, i = 1..3. Üç aracın ve
%          10 tohumun en büyüğü 1.01'i (rapor 2.6 toleransı) aşarsa o frekans "büyütüyor" sayılır.
% w_kr   : büyütmenin başladığı en küçük frekans (rad/s); Inf = 10 rad/s'ye kadar büyütme yok.
% Gecikme: tauc(t) ~ U[ort - g, ort + g], her 'tutma' saniyede yeni değer, en yeni mesaj kuralı.
%
%   1. Ayrıntı  : ort = 100 ms, farklı g için oran - frekans eğrileri
%   2. Harita   : w_kr(ort, g), h = 0.6 s, tutma = 0.5 s
%   3. Tutma    : w_kr, gecikmenin değişim sıklığına karşı
%   4. Headway  : w_kr, h'ye karşı
%   5. Manevra  : S2 ve S4'te enerji oranı ||e_i|| / ||e_{i-1}||, artan g ile
% Sonuç bir simülasyon taramasıdır, kanıt değildir; kötü bir gecikme dizisi daha erken bozabilir.
% Kullanım (teknik/kodlar/Gecikme içinde):  degisken_gecikme_siniri     Süre: ~30 dakika.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));
p = konvoy_parametreleri();
kazanc = kazanclar();

%% 1. Ayarlar
A.p = p;  A.dt = 0.01;  A.T = 80;  A.tohumlar = 1:10;  A.a_genlik = 0.3;  A.tol = 1.01;
A.w = sort([0.5 1:0.5:10, 1.8]);            % (rad/s); 1.8: uzun sabit gecikmede |Gamma|'nin tepesi
h_nom = 0.6;  tutma_nom = 0.5;  ort_nom = 0.100;
g_ayrinti = [0 10 25 50 90]*1e-3;           % (s)
ort_iz    = (50:25:250)*1e-3;               % (s)
g_iz      = [0 10 20 30 40 50 75 100]*1e-3; % (s)
g_egri    = [25 50 90]*1e-3;                % (s), tutma ve headway taramaları
tutma_iz  = [0.05 0.1 0.2 0.5 1 2 5];       % (s)
h_iz      = [0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0];   % (s)
g_manevra = [0 25 50 75 90]*1e-3;           % (s)

%% 2. Ayrıntılı eğriler (bütün frekanslar)
fprintf('Ayrıntı');
oran_v = zeros(numel(g_ayrinti), numel(A.w));  oran_a = oran_v;
for i = 1:numel(g_ayrinti)
    for j = 1:numel(A.w)
        [oran_v(i, j), oran_a(i, j)] = en_kotu_oran(A, h_nom, ort_nom, g_ayrinti(i), tutma_nom, A.w(j), false);
    end
    fprintf('.');
end

%% 3. Harita: ortalama gecikme ve sıçrama genişliği
fprintf('\nHarita');
w_kr = NaN(numel(g_iz), numel(ort_iz));     % NaN: alt sınır dt'nin altına iner, koşulmaz
for j = 1:numel(ort_iz)
    for i = 1:numel(g_iz)
        if ort_iz(j) - g_iz(i) < A.dt - 1e-9, continue; end
        w_kr(i, j) = kritik_frekans(A, h_nom, ort_iz(j), g_iz(i), tutma_nom);
    end
    fprintf('.');
end

%% 4. Değişim sıklığı ve headway
fprintf('\nTutma ve headway');
w_tutma = zeros(numel(g_egri), numel(tutma_iz));  w_h = zeros(numel(g_egri) + 1, numel(h_iz));
for i = 1:numel(g_egri)
    for j = 1:numel(tutma_iz), w_tutma(i, j) = kritik_frekans(A, h_nom, ort_nom, g_egri(i), tutma_iz(j)); end
    fprintf('.');
end
g_h = [0 g_egri];                           % ilk satır: sabit gecikme
for i = 1:numel(g_h)
    for j = 1:numel(h_iz), w_h(i, j) = kritik_frekans(A, h_iz(j), ort_nom, g_h(i), tutma_nom); end
    fprintf('.');
end

%% 5. Manevralar: S2 ve S4
S = konvoy_senaryolari();
manevra = table();
for ad = {'S2', 'S4'}
    s = S(strcmp({S.ad}, ad{1}));
    for g = g_manevra
        en = [];  te = [];  mind = [];
        for tohum = tohum_listesi(A, g)
            m = konvoy_metrikleri(konvoy_kostur(p, h_nom, s, gecikme(ort_nom, g, tutma_nom, tohum), A.dt), p, s);
            en(end+1) = m.enerji_oran_max;  te(end+1) = m.e_oran_max;  mind(end+1) = m.min_d; %#ok<SAGROW>
        end
        manevra = [manevra; table(ad, 1e3*g, max(en), max(te), min(mind), 'VariableNames', ...
            {'senaryo', 'g_ms', 'enerji_orani', 'tepe_orani', 'min_d_m'})]; %#ok<AGROW>
    end
end

%% 6. Ekrana yaz ve kaydet
fprintf('\n\n=== w_kr (rad/s), h = %.1f s, tutma = %.1f s; satır g (ms), sütun ortalama (ms); Inf = 10 rad/s''ye kadar yok ===\n', h_nom, tutma_nom);
harita = array2table([1e3*g_iz' w_kr], 'VariableNames', ['g_ms', compose('ort_%d', round(1e3*ort_iz))]);
disp(harita);
tutma_t = array2table([1e3*g_egri' w_tutma], 'VariableNames', ['g_ms', compose('tutma_%d_ms', round(1e3*tutma_iz))]);
disp(tutma_t);
h_t = array2table([1e3*g_h' w_h], 'VariableNames', ['g_ms', compose('h_%d_ms', round(1e3*h_iz))]);
disp(h_t);
ayrinti = array2table([A.w' oran_v' oran_a'], 'VariableNames', ['w_rad_s', compose('hiz_g%d', round(1e3*g_ayrinti)), ...
    compose('ivme_g%d', round(1e3*g_ayrinti))]);
disp(ayrinti);  disp(manevra);

hedef = fullfile(kok, 'sonuclar');
writetable(harita,  fullfile(hedef, 'degisken_sinir_harita.csv'));
writetable(tutma_t, fullfile(hedef, 'degisken_sinir_tutma.csv'));
writetable(h_t,     fullfile(hedef, 'degisken_sinir_headway.csv'));
writetable(ayrinti, fullfile(hedef, 'degisken_sinir_ayrinti.csv'));
writetable(manevra, fullfile(hedef, 'degisken_sinir_manevra.csv'));
save(fullfile(hedef, 'degisken_gecikme_siniri.mat'), 'kazanc', 'p', 'A', 'h_nom', 'tutma_nom', 'ort_nom', 'g_ayrinti', ...
    'oran_v', 'oran_a', 'ort_iz', 'g_iz', 'w_kr', 'g_egri', 'tutma_iz', 'w_tutma', 'g_h', 'h_iz', 'w_h', 'manevra');
fprintf('Sonuçlar kaydedildi: %s\n', hedef);

%% Yardımcı fonksiyonlar
function w = kritik_frekans(A, h, ort, g, tutma)
% Büyütmenin başladığı en küçük frekans; yoksa Inf
for w = A.w
    if en_kotu_oran(A, h, ort, g, tutma, w, true) > A.tol, return; end
end
w = Inf;
end

function [rv, ra] = en_kotu_oran(A, h, ort, g, tutma, w, erken_dur)
% Üç aracın ve bütün tohumların en büyük L2 hız (rv) ve ivme (ra) oranı.
% erken_dur: tolerans aşılınca kalan tohumlar koşulmaz.
s = sinus_senaryosu(w, A.T, A.dt);
s.profil(:, 2) = A.a_genlik/w*s.profil(:, 2);
rv = 0;  ra = 0;
for tohum = tohum_listesi(A, g)
    o = konvoy_kostur(A.p, h, s, gecikme(ort, g, tutma, tohum), A.dt);
    nv = sqrt(sum((o.v_log - s.v0).^2));  na = sqrt(sum(o.a_log.^2));
    rv = max([rv, nv(2:end)./nv(1:end-1)]);  ra = max([ra, na(2:end)./na(1:end-1)]);
    if erken_dur && rv > A.tol, return; end
end
end

function t = tohum_listesi(A, g)
if g == 0, t = 1; else, t = A.tohumlar; end
end

function ol = gecikme(ort, g, tutma, tohum)
if g == 0
    ol = struct('tauc', ort);
else
    ol = struct('tauc', 0, 'tauc_rastgele', ort + g*[-1 1], 'tutma', tutma, 'arac_bazli', false, ...
                'en_yeni_mesaj', true, 'tohum', tohum);
end
end
