%% HABERLEŞME DENEMELERİ - gecikme sıçraması, ACC'ye düşme ve iletişim kaybı (21 Aralık 2026)
% h = 0.6 s, 3 takipçi, konvoy_parametreleri.m'deki kazançlar ve ISO ivme sınırları.
% Gecikme sıçraması: gecikme 100 ms'dir, ara ara 300 ms'ye çıkar (sicrama_tablosu.m).
% Mesaj yaşı: alıcının kullandığı en yeni mesajın gönderiminden beri geçen süre.
%
%   D1 Sınır örneği : sabit gecikmede h = 0.6 s'nin ne zaman bozulduğu (sinüs 1.7 rad/s, S2)
%   D2 Sıçrama      : 100 -> 300 ms sıçramalarında dalga büyümesi, uzun vade ve en kötü an
%   D3 ACC'ye düşme : mesaj yaşı eşiği aşınca Kf = 0 (ACC); h sabit ya da yavaşça 1.2 s'ye açılır
%   D4 Tam kesinti  : mesajlar tümden kesilir; son mesajı tutmak ve farklı zaman aşımı eşikleri
% Bozucu sinüs: lider hızı 20 + 0.3 sin(w t) m/s. Genlik oranı: 3. takipçi / lider.
%   uzun vade : t > 30 s hız sapmalarının RMS oranı
%   en kötü an: iki periyotluk kayan pencerede tepe genlik oranının en büyüğü
% Sonuçlar: sonuclar/iletisim_denemeleri.mat ve iletisim_*.csv. Şekiller: iletisim_sekilleri.m
% Not ve yorum: teknik/Iletisim_Kaybi_Denemeleri.html
% Kullanım (teknik/kodlar/Gecikme içinde):  iletisim_denemeleri     Süre: ~25 dakika.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));
p = konvoy_parametreleri();
kazanc = kazanclar();
h = 0.6;  dt = 0.005;  tut = 0.1;  tohumlar = 1:5;
Sc = konvoy_senaryolari();
S2 = Sc(strcmp({Sc.ad}, 'S2'));  S2s = Sc(strcmp({Sc.ad}, 'S2_siddetli'));  S4 = Sc(strcmp({Sc.ad}, 'S4'));
hedef = fullfile(kok, 'sonuclar');
paket = @(tb, za) struct('tauc', 0, 'tauc_tablo', tb, 'tutma', tut, 'en_yeni_mesaj', true, ...
    'arac_bazli', false, 'f_mesaj', 10, 'zaman_asimi', za);

%% D1. Sınır örneği: sabit gecikme
fprintf('D1 sınır örneği\n');
tc1 = [0.1 0.2 0.25 0.3]';
D1 = table(round(1e3*tc1), zeros(4, 1), zeros(4, 1), zeros(4, 1), zeros(4, 1), ...
    'VariableNames', {'tauc_ms', 'sup_gamma', 'w_tepe', 'sinus17_oran', 'S2_e_oran'});
for j = 1:numel(tc1)
    [D1.sup_gamma(j), D1.w_tepe(j)] = gamma_tepe(p, h, tc1(j), p.ka);
    o = konvoy_kostur(p, h, sinus(1.7, 120, dt), struct('tauc', tc1(j)), dt);
    v = o.v_log(o.tout >= 90, :);  g = (max(v) - min(v))/2;
    D1.sinus17_oran(j) = g(end)/g(1);
    m = konvoy_metrikleri(konvoy_kostur(p, h, S2, struct('tauc', tc1(j)), dt), p, S2);
    D1.S2_e_oran(j) = m.e_oran_max;
end
disp(D1)

%% D2. Gecikme sıçraması (düz CACC, mesaj sürekli)
fprintf('D2 sıçrama\n');
d2 = [0 0; 1 1; 1 0.1; 1 0.3; 1 0.5; 5 0.1; 5 0.3; 10 0.1; 10 0.3; 20 0.1];   % [D (s), zaman oranı]
D2 = table(d2(:, 1), d2(:, 2), zeros(10, 1), zeros(10, 1), zeros(10, 1), zeros(10, 1), zeros(10, 1), ...
    'VariableNames', {'sicrama_s', 'oran', 'uzun_vade', 'en_kotu_an', 'S2_RMSE', 'S4_RMSE', 'S4_min_d'});
for i = 1:size(d2, 1)
    r = zeros(numel(tohumlar), 5);
    for s = tohumlar
        ol = @(T) struct('tauc', 0, 'tauc_tablo', sicrama_tablosu(T, tut, d2(i, 2), d2(i, 1), s), ...
            'tutma', tut, 'en_yeni_mesaj', true, 'arac_bazli', false);
        [r(s, 1), r(s, 2)] = sinus_oran(p, h, 1.7, ol, dt);
        m2 = konvoy_metrikleri(konvoy_kostur(p, h, S2, ol(S2.T), dt), p, S2);
        m4 = konvoy_metrikleri(konvoy_kostur(p, h, S4, ol(S4.T), dt), p, S4);
        r(s, 3:5) = [m2.RMSE_e_top, m4.RMSE_e_top, m4.min_d];
        if d2(i, 1) == 0, r(2:end, :) = repmat(r(1, :), numel(tohumlar) - 1, 1); break; end
    end
    D2{i, 3:7} = [mean(r(:, 1)), max(r(:, 2)), mean(r(:, 3)), mean(r(:, 4)), min(r(:, 5))];
end
D2.sicrama_s(1:2) = NaN;  D2.oran(1:2) = [0; 1];     % sabit 100 ms ve sabit 300 ms
disp(D2)

%% D3. Mesaj yaşı 250 ms'yi geçince ACC'ye düşme; h sabit ya da yavaşça açılıyor
fprintf('D3 ACC''ye düşme\n');
pacc = p;  pacc.ka = 0;
[acc_tepe, acc_w] = gamma_tepe(p, h, 0, 0);
acc_sinus = [0 0];
for k = 1:2
    w = [1.2 1.7];  o = konvoy_kostur(pacc, h, sinus(w(k), 200, dt), struct('tauc', 0.1), dt);
    rr = rms(o.v_log(o.tout > 30, :) - 20);  acc_sinus(k) = rr(end)/rr(1);
end
fprintf('  saf ACC h = 0.6 s: sup|Gamma| = %.3f (w = %.2f rad/s), sinüs oranı 1.2: %.2f, 1.7: %.2f\n', ...
    acc_tepe, acc_w, acc_sinus);
yontem = {'Düz CACC', Inf, [], Inf; 'ACC, h 0.6 s', 0.25, [], Inf; 'ACC, h 1.2 s, 0.05 s/s', 0.25, 1.2, 0.05; ...
          'ACC, h 1.2 s, 0.1 s/s', 0.25, 1.2, 0.1; 'ACC, h 1.2 s, 0.2 s/s', 0.25, 1.2, 0.2; 'ACC, h 1.2 s, anında', 0.25, 1.2, Inf};
d3 = [1 0.3; 5 0.3; 10 0.1];
D3 = table();
for i = 1:size(d3, 1)
    for m = 1:size(yontem, 1)
        r = zeros(numel(tohumlar), 7);
        for s = tohumlar
            ol = @(T) setfield(setfield(setfield(paket(sicrama_tablosu(T, tut, d3(i, 2), d3(i, 1), s), yontem{m, 2}), ...
                'h_kayip', yontem{m, 3}), 'h_hiz', yontem{m, 4}), 'tohum', s);
            [~, r(s, 1)] = sinus_oran(p, h, 1.2, ol, dt);
            [~, r(s, 2), r(s, 7)] = sinus_oran(p, h, 1.7, ol, dt);
            o2 = konvoy_kostur(p, h, S2, ol(S2.T), dt);  m2 = konvoy_metrikleri(o2, p, S2);
            o4 = konvoy_kostur(p, h, S4, ol(S4.T), dt);  m4 = konvoy_metrikleri(o4, p, S4);
            r(s, 3:6) = [min(o2.d_log, [], 'all'), m2.RMSE_e_top, min(o4.d_log, [], 'all'), m4.e_oran_max];
        end
        D3 = [D3; table(d3(i, 1), d3(i, 2), string(yontem{m, 1}), max(r(:, 1)), max(r(:, 2)), ...
            min(r(:, 3)), mean(r(:, 4)), min(r(:, 5)), max(r(:, 6)), mean(r(:, 7)), ...
            'VariableNames', {'sicrama_s', 'oran', 'yontem', 'en_kotu_an_w12', 'en_kotu_an_w17', ...
            'S2_min_d', 'S2_RMSE', 'S4_min_d', 'S4_e_oran', 'ACC_payi'})]; %#ok<AGROW>
    end
end
disp(D3)

%% D4. Tam kesinti: son mesajı tut ya da zaman aşımında ACC + h 0.05 s/s ile 1.2 s
fprintf('D4 tam kesinti\n');
yontem4 = {'Son mesajı tut', Inf, []; 'Eşik 0.25 s', 0.25, 1.2; 'Eşik 0.5 s', 0.5, 1.2; ...
           'Eşik 1 s', 1, 1.2; 'Eşik 2 s', 2, 1.2; 'Eşik 1 s, h açılmaz', 1, []};
sen4 = [S2 S2s S4];
D4 = table();
for t0 = [4 6]
    for L = [2 5 20]
        for m = 1:size(yontem4, 1)
            md = zeros(1, 3);  fr = zeros(1, 3);
            for k = 1:3
                ol = struct('tauc', 0.1, 'f_mesaj', 10, 'kesinti', [t0 t0 + L], 'zaman_asimi', yontem4{m, 2}, ...
                    'h_kayip', yontem4{m, 3}, 'h_hiz', 0.05);
                o = konvoy_kostur(p, h, sen4(k), ol, dt);
                md(k) = min(o.d_log, [], 'all');  fr(k) = -min(o.a_log(:, 2:end), [], 'all');
            end
            D4 = [D4; table(t0, L, string(yontem4{m, 1}), md(1), md(2), md(3), max(fr), ...
                'VariableNames', {'baslangic_s', 'sure_s', 'yontem', 'S2_min_d', 'S2s_min_d', 'S4_min_d', 'max_fren'})]; %#ok<AGROW>
        end
    end
end
disp(D4)
% Yanlış alarm: kayıp yok, gecikme 10 s boyunca 300 ms (mesaj yaşı en çok ~400 ms); eşik kaç saniye ACC'ye düşürüyor?
tb = sicrama_tablosu(200, tut, 0, 0, 1);  tb(500:600) = 0.3;
yanlis = table([0.25; 0.5; 1], zeros(3, 1), 'VariableNames', {'esik_s', 'ACC_sure_s'});
for k = 1:3
    ol = setfield(setfield(paket(tb, yanlis.esik_s(k)), 'h_kayip', 1.2), 'h_hiz', 0.05); %#ok<SFLD>
    o = konvoy_kostur(p, h, sinus(1.2, 200, dt), ol, dt);
    yanlis.ACC_sure_s(k) = sum(o.v2v_log < 1)*dt;
end
disp(yanlis)

%% Kayıt
if ~exist(hedef, 'dir'), mkdir(hedef); end
save(fullfile(hedef, 'iletisim_denemeleri.mat'), 'kazanc', 'p', 'h', 'dt', 'tut', 'tohumlar', ...
    'D1', 'D2', 'D3', 'D4', 'yanlis', 'acc_tepe', 'acc_w', 'acc_sinus');
writetable(D1, fullfile(hedef, 'iletisim_D1_sinir_ornegi.csv'));
writetable(D2, fullfile(hedef, 'iletisim_D2_sicrama.csv'));
writetable(D3, fullfile(hedef, 'iletisim_D3_acc_dusus.csv'));
writetable(D4, fullfile(hedef, 'iletisim_D4_kesinti.csv'));
writetable(yanlis, fullfile(hedef, 'iletisim_D4_yanlis_alarm.csv'));
fprintf('Kaydedildi: %s\n', fullfile(hedef, 'iletisim_denemeleri.mat'));

%% Yardımcılar
function s = sinus(w, T, dt)
% Lider hızı 20 + 0.3 sin(w t) m/s
s = sinus_senaryosu(w, T, dt);  s.profil(:, 2) = 0.3*s.profil(:, 2);
end

function [uzun, an, acc_payi] = sinus_oran(p, h, w, ol, dt)
% 3. takipçi / lider hız genliği: uzun vade (RMS) ve en kötü an (iki periyotluk pencere)
T = 200;  o = konvoy_kostur(p, h, sinus(w, T, dt), ol(T), dt);
pen = o.tout > 30;  dv = abs(o.v_log - 20);
rr = rms(o.v_log(pen, :) - 20);  uzun = rr(end)/rr(1);
n = round(2*(2*pi/w)/dt);  e0 = movmax(dv(:, 1), n);  eN = movmax(dv(:, end), n);
an = max(eN(pen)./e0(pen));
acc_payi = 1 - mean(o.v2v_log(pen));
end

function [tepe, w_tepe] = gamma_tepe(p, h, tauc, Kf)
% Analitik sup |Gamma(jw)|, aynı kontrolcü (Kf = 0: ACC)
w = logspace(-2, 1.5, 4000);  s = 1i*w;
G = (Kf*(p.tau*s + 1).*s.^2.*exp(-tauc*s) + p.kv*s + p.Kp) ./ (p.tau*s.^3 + s.^2 + (p.kv + p.Kp*h)*s + p.Kp);
[tepe, k] = max(abs(G));  w_tepe = w(k);
end
