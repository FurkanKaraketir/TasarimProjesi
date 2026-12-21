%% KONTROL SİNYALİ - u_i istenen ivme komutu sınırların ([u_min, u_max]) içinde kalıyor mu?
% Takipçilerin komutunun en küçük ve en büyük değerini S1, S2, S2 şiddetli, S3 ve S4'te yazar.
%   u     : araca giden, sınırlanmış komut
%   u_ham : sınırlayıcıdan önceki komut (ham_komut.m); sınırı aşıyorsa kontrolör fazlasını istiyordur
%   kullanim_yuzde : u_ham'ın, ilgili sınıra (fren u_min, gaz u_max) oranının en büyüğü
%   jerk_max : takipçilerin en büyük |jerk| değeri (m/s^3), ISO 15622 fren jerk'i p.j_iso ile karşılaştırılır
% Yapılar: ACC h = 0.6 ve 1.2 s; CACC h = 0.6 s, sabit tauc = 0-200 ms ve değişken gecikme
% (0.5 s tutma, 10 tohumun en kötüsü). Çıktı: sonuclar/kontrol_sinyali.csv
% Kullanım (teknik/kodlar/Gecikme içinde):  kontrol_sinyali     Süre: birkaç dakika.
clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));

p = konvoy_parametreleri();  p_acc = p;  p_acc.ka = 0;
dt = 0.005;  tohumlar = 1:10;  w_S3 = [0.2 0.5 0.8 1.2 2.0];       % (rad/s), hız genliği 1 m/s
S = konvoy_senaryolari();
sab = @(tc) {struct('tauc', tc)};
deg = @(alt, ust) arrayfun(@(k) struct('tauc', (alt + ust)/2, 'tauc_rastgele', [alt ust], 'tutma', 0.5, ...
    'arac_bazli', false, 'en_yeni_mesaj', true, 'tohum', k), tohumlar, 'UniformOutput', false);
yapilar = {'ACC',  p_acc, 0.6, '0',      sab(0)
           'ACC',  p_acc, 1.2, '0',      sab(0)
           'CACC', p,     0.6, '0',      sab(0)
           'CACC', p,     0.6, '100',    sab(0.100)
           'CACC', p,     0.6, '200',    sab(0.200)
           'CACC', p,     0.6, '50-150', deg(0.050, 0.150)
           'CACC', p,     0.6, '10-190', deg(0.010, 0.190)};

T = table();
for k = 1:size(yapilar, 1)
    [ad, pp, h, gecikme, olaylar] = yapilar{k, :};
    for s = S
        T = [T; en_kotu(pp, h, s, olaylar, dt, {ad, h, gecikme, s.ad})]; %#ok<AGROW>
    end
    satirlar = table();
    for w = w_S3
        s = sinus_senaryosu(w, 120, dt);
        satirlar = [satirlar; en_kotu(pp, h, s, olaylar, dt, {ad, h, gecikme, 'S3'})]; %#ok<AGROW>
    end
    [~, i] = max(satirlar.kullanim_yuzde);               % S3: beş frekansın en kötüsü
    r = satirlar(i, :);  r.u_min = min(satirlar.u_min);  r.u_max = max(satirlar.u_max);
    r.ham_min = min(satirlar.ham_min);  r.ham_max = max(satirlar.ham_max);
    r.sinirda_s = max(satirlar.sinirda_s);  r.kurma_farki = max(satirlar.kurma_farki);  r.jerk_max = max(satirlar.jerk_max);
    T = [T; r]; %#ok<AGROW>
end
fprintf('Sınırlar: u_min = %g, u_max = %g m/s^2\n', p.u_min, p.u_max);
disp(T);
writetable(T, fullfile(kok, 'sonuclar', 'kontrol_sinyali.csv'));

function r = en_kotu(p, h, s, olaylar, dt, kimlik)
% Üç takipçinin ve bütün tohumların uç değerleri
u1 = Inf;  u2 = -Inf;  h1 = Inf;  h2 = -Inf;  sure = 0;  fark = 0;  jerk = 0;
for ol = olaylar
    o = konvoy_kostur(p, h, s, ol{1}, dt);
    u = o.u_log(:, 2:p.N + 1);  ham = ham_komut(o, p);
    jerk = max(jerk, konvoy_metrikleri(o, p, s).max_jerk);
    u1 = min(u1, min(u, [], 'all'));      u2 = max(u2, max(u, [], 'all'));
    h1 = min(h1, min(ham, [], 'all'));    h2 = max(h2, max(ham, [], 'all'));
    sure = max(sure, max(sum(u <= p.u_min + 1e-9 | u >= p.u_max - 1e-9))*dt);
    fark = max(fark, max(abs(min(max(ham, p.u_min), p.u_max) - u), [], 'all'));
end
r = [cell2table(kimlik, 'VariableNames', {'yapi', 'h_s', 'gecikme_ms', 'senaryo'}), ...
     table(u1, u2, h1, h2, 100*max(h1/p.u_min, h2/p.u_max), sure, fark, jerk, 'VariableNames', ...
     {'u_min', 'u_max', 'ham_min', 'ham_max', 'kullanim_yuzde', 'sinirda_s', 'kurma_farki', 'jerk_max'})];
end
