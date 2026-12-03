%% V2V GECİKME DENEYİ - AŞAMA A (sabit) VE AŞAMA B (değişken) SAYISAL SONUÇLARI
% Ara rapor Bölüm 2.4-2.6 ve Tablo 4-5'teki gecikme deneyini tek komutla koşturur.
% Grafik çizmez; tabloları ekrana yazar, sonuclar/ altına CSV ve MAT olarak kaydeder.
%
%   Aşama A: tauc = 0, 25, 50, 100, 150, 200 ms; S1, S2, S2 şiddetli, S3, S4 senaryoları.
%            ACC (Kf = 0) h = 0.6 s ve h = 1.2 s'de bir kez koşar (gecikmeden bağımsız).
%   Aşama B: S5 = S2 ve S4, tauc(t) ~ U[50, 150] ms, 0.5 s tutma, 10 tohum, en yeni mesaj
%            kuralı (Denk. 13). Sabit 100 ms (ortalama) ve 150 ms (üst sınır) ile karşılaştırılır.
%            Aynı karşılaştırma kararlılık sınırına yakın iki noktada tekrarlanır: ortalama
%            gecikme string-stable, üst sınır string-unstable (h = 0.24 s, U[50, 150] ms ve
%            h = 0.6 s, U[150, 250] ms).
%   Aşama C: feedforward süzgeci H(s) = 1/(tau_f s + 1) (Ploeg et al. 2011 [13]); tepe jerk ile
%            RMSE, yerleşme ve en küçük string-stable h arasındaki ödünleşim (tauc = 100 ms).
%
% Model: CACC_Coklu/coklu_olay_sim.m (MATLAB kopyası, Simulink gerekmez), tek öncül,
% lider de aktüatör gecikmeli (homojen konvoy, rapor 2.2), v >= 0 koruması açık.
% Kullanım (teknik/kodlar/Gecikme içinde):  gecikme_deneyi
% Süre: yaklaşık birkaç dakika. hizli = true yalnızca S2 ve S5 için 3 tohumla kısa deneme yapar.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..', 'CACC_Coklu'));
hizli = false;

%% 1. Araç ve kontrol parametreleri (rapor Tablo 3, CACC_yonetim.m ile aynı)
p.tau   = 0.5;     % Aktüatör zaman sabiti (s)
p.Kp    = 0.4;     % Oransal kazanç (1/s^2)
p.kv    = 0.8;     % Kd, hız farkı kazancı (1/s)
p.ka    = 0.8;     % Kf, feedforward kazancı (-)
p.ff_u  = 1;       % V2V mesajı: öncülün istenen ivmesi u
p.d0    = 2;       % Durma mesafesi (m), Razzaghpour et al. (2023) [2]
p.L     = 5;       % Araç uzunluğu (m), [2]
p.u_min = -4;      % (m/s^2), [2]
p.u_max = 3;       % (m/s^2), [2]
p.N     = 3;       % Takipçi sayısı
p.lider_lag = 1;   % Lider de tau*a' + a = u (homojen konvoy)
p_acc = p;  p_acc.ka = 0;

h_cacc = 0.6;            % CACC çalışma noktası (s)
h_acc  = [0.6 1.2];      % ACC: aynı h (RQ1) ve kendi sınırının üstü
dt     = 0.01;           % Sabit adım (s)

%% 2. Gecikme ayarları
tauc_A   = [0 0.025 0.050 0.100 0.150 0.200];   % Aşama A (s)
tauc_B   = [0.050 0.150];                       % Aşama B aralığı (s)
tutma    = 0.5;                                 % Aşama B tutma süresi (s)
% Aşama B durumları: ad, h (s), gecikme aralığı (s). Sabit karşılaştırma: ortalama ve üst sınır.
B_durum = struct('ad',     {'nominal', 'sinir_h', 'sinir_tauc'}, ...
                 'h',      {0.6,       0.24,      0.6}, ...
                 'aralik', {tauc_B,    tauc_B,    [0.150 0.250]});
tohumlar = 1:10;
esik_B   = 0.10;                                % RQ3: RMSE farkı eşiği (%10)
S3_w     = [0.2 0.5 0.8 1.2 2.0];               % S3 frekansları (rad/s)
S3_T     = 120;                                 % S3 süresi (s)
tau_f_C  = [0 0.1 0.2 0.3 0.5 0.6];             % Aşama C süzgeç zaman sabitleri (s); 0.6 = h
tauc_C   = 0.100;                               % Aşama C gecikmesi (s)

S = senaryolar();
if hizli
    S = S(strcmp({S.ad}, 'S2'));  S3_w = [];  tohumlar = 1:3;
end
if exist('tinv', 'file')
    t_975 = tinv(0.975, numel(tohumlar) - 1);
else
    tt = [12.706 4.303 3.182 2.776 2.571 2.447 2.365 2.306 2.262];   % 1-9 serbestlik derecesi
    t_975 = tt(numel(tohumlar) - 1);
end

%% 3. Analitik: sup|Gamma|, en küçük string-stable h
h_iz = 0.05:0.005:2.5;
analitik = table();
for tc = tauc_A
    g_iz = arrayfun(@(hh) sup_gamma(p, hh, tc), h_iz);
    kararli = g_iz <= 1 + 1e-3;
    hmin = NaN;  hmax = NaN;
    if any(kararli)
        hmin = h_iz(find(kararli, 1));
        if ~kararli(end), hmax = h_iz(find(kararli, 1, 'last')); end
    end
    analitik = [analitik; table(1e3*tc, sup_gamma(p, h_cacc, tc), ...
        sup_gamma(p, h_cacc, tc) <= 1 + 1e-3, hmin, hmax, ...
        'VariableNames', {'tauc_ms', 'supGamma_h06', 'kararli_h06', 'hmin_s', 'hmax_s'})]; %#ok<AGROW>
end
sup_acc = arrayfun(@(hh) sup_gamma(p_acc, hh, 0), h_acc);

%% 4. Aşama A: S1, S2, S2 şiddetli, S4
satirlar = {};
fprintf('Aşama A koşuluyor');
for s = S
    for hh = h_acc
        o = kostur(p_acc, hh, s, struct('tauc', 0), dt);
        satirlar{end+1} = satir(s, 'ACC', hh, 0, 'sabit', NaN, metrikler(o, p, s), sup_gamma(p_acc, hh, 0)); %#ok<SAGROW>
    end
    for tc = tauc_A
        o = kostur(p, h_cacc, s, struct('tauc', tc), dt);
        satirlar{end+1} = satir(s, 'CACC', h_cacc, tc, 'sabit', NaN, metrikler(o, p, s), sup_gamma(p, h_cacc, tc)); %#ok<SAGROW>
    end
    fprintf('.');
end
fprintf('\n');
asamaA = struct2table([satirlar{:}]);

%% 5. Aşama A: S3 sinüzoidal hız bozucusu, ölçülen genlik oranı ile |Gamma(jw)|
S3 = table();
if ~isempty(S3_w), fprintf('S3 koşuluyor'); end
for w = S3_w
    s = sinus_senaryosu(w, S3_T, dt);
    kosular = [arrayfun(@(hh) {'ACC', hh, 0}, h_acc, 'UniformOutput', false), ...
               arrayfun(@(tc) {'CACC', h_cacc, tc}, tauc_A, 'UniformOutput', false)];
    for k = 1:numel(kosular)
        [yapi, hh, tc] = kosular{k}{:};
        pp = p;  if strcmp(yapi, 'ACC'), pp = p_acc; end
        o = kostur(pp, hh, s, struct('tauc', tc), dt);
        oran = genlik_orani(o, w, S3_T);
        g = abs(gamma_w(pp, hh, tc, w));
        S3 = [S3; table({yapi}, hh, 1e3*tc, w, oran(1), oran(2), oran(3), g, ...
            max(abs(oran - g)), ...
            'VariableNames', {'yapi', 'h_s', 'tauc_ms', 'w_rad_s', 'oran_1', 'oran_2', 'oran_3', ...
                              'Gamma_analitik', 'max_fark'})]; %#ok<AGROW>
    end
    fprintf('.');
end
if ~isempty(S3_w), fprintf('\n'); end

%% 6. Aşama B: S5 = S2 ve S4, değişken gecikme, en yeni mesaj kuralı
% Her durumda: 10 tohum değişken gecikme + sabit ortalama + sabit üst sınır, aynı h ile.
satirlar = {};
kontrol  = table();
S5_ad = intersect({'S2', 'S4'}, {S.ad}, 'stable');
olcutler = {'RMSE_e_top', 'max_e', 'RMSE_dv_top', 'max_jerk', 'min_d', 'e_oran_max', 'a_oran_max', 't_yerlesme'};
ozetB = table();
fprintf('Aşama B koşuluyor');
for d = B_durum
    tc_ort = mean(d.aralik);  tc_ust = d.aralik(2);
    for ad = S5_ad
        s = S(strcmp({S.ad}, ad{1}));
        for tohum = tohumlar
            ol = struct('tauc', 0, 'tauc_rastgele', d.aralik, 'tutma', tutma, 'arac_bazli', false, ...
                        'en_yeni_mesaj', true, 'tohum', tohum);
            o = kostur(p, d.h, s, ol, dt);
            r = satir(s, 'CACC', d.h, mean(o.tauc_etkin_log(o.tout > tc_ust)), 'degisken', tohum, ...
                metrikler(o, p, s), NaN);
            r.durum = d.ad;
            satirlar{end+1} = r; %#ok<SAGROW>
            % Gecikme bloğu kontrolleri (rapor 2.4): sigma(t) azalmaz, etkin gecikme sınırı aşmaz
            sigma = o.tout - o.tauc_etkin_log;
            gecerli = o.tout > tc_ust;
            kontrol = [kontrol; table({d.ad}, ad, tohum, all(diff(sigma(gecerli)) >= -1e-9), ...
                1e3*max(o.tauc_etkin_log), 1e3*mean(o.tauc_log(gecerli)), 1e3*mean(o.tauc_etkin_log(gecerli)), ...
                'VariableNames', {'durum', 'senaryo', 'tohum', 'sigma_azalmaz', 'etkin_max_ms', ...
                                  'cekilen_ort_ms', 'etkin_ort_ms'})]; %#ok<AGROW>
        end
        m_ort = metrikler(kostur(p, d.h, s, struct('tauc', tc_ort), dt), p, s);
        m_ust = metrikler(kostur(p, d.h, s, struct('tauc', tc_ust), dt), p, s);
        b = struct2table([satirlar{cellfun(@(x) strcmp(x.durum, d.ad) && strcmp(x.senaryo, ad{1}), satirlar)}]);
        for k = 1:numel(olcutler)
            x = b.(olcutler{k});
            ort = mean(x);  yari = t_975*std(x)/sqrt(numel(x));
            c_ort = m_ort.(olcutler{k});  c_ust = m_ust.(olcutler{k});
            fark = (ort - c_ort)/abs(c_ort);
            anlamli = (c_ort < ort - yari || c_ort > ort + yari) && abs(fark) > esik_B;
            % Rapor 2.4: S5 ortalama ile üst sınır arasındaysa ortalama iyimser, üst sınır güvenli
            if ort >= min(c_ort, c_ust) && ort <= max(c_ort, c_ust), konum = 'arada';
            elseif abs(ort - c_ort) < abs(ort - c_ust), konum = 'ortalama tarafinda disarida';
            else, konum = 'ust sinir tarafinda disarida';
            end
            ozetB = [ozetB; table({d.ad}, d.h, 1e3*d.aralik(1), 1e3*d.aralik(2), sup_gamma(p, d.h, tc_ort), ...
                sup_gamma(p, d.h, tc_ust), ad, olcutler(k), ort, ort - yari, ort + yari, c_ort, c_ust, ...
                100*fark, 100*(ort - c_ust)/abs(c_ust), anlamli, {konum}, ...
                'VariableNames', {'durum', 'h_s', 'tauc_alt_ms', 'tauc_ust_ms', 'supGamma_ort', 'supGamma_ust', ...
                                  'senaryo', 'olcut', 'ortalama', 'GA95_alt', 'GA95_ust', 'sabit_ort', ...
                                  'sabit_ust', 'fark_ort_yuzde', 'fark_ust_yuzde', 'anlamli', 'konum'})]; %#ok<AGROW>
        end
        fprintf('.');
    end
end
fprintf('\n');
asamaB = struct2table([satirlar{:}]);

%% 6b. Aşama C: feedforward süzgeci
analitikC = table();  ozetC = table();
fprintf('Aşama C koşuluyor');
S_C = S(ismember({S.ad}, {'S2', 'S2_siddetli', 'S4'}));
for tf = tau_f_C
    pf = p;  pf.ff_filtre = tf;
    hmin = NaN(1, numel(tauc_A));
    for j = 1:numel(tauc_A)
        g_iz = arrayfun(@(hh) sup_gamma(pf, hh, tauc_A(j)), h_iz);
        if any(g_iz <= 1 + 1e-3), hmin(j) = h_iz(find(g_iz <= 1 + 1e-3, 1)); end
    end
    analitikC = [analitikC; table(tf, sup_gamma(pf, h_cacc, tauc_C), hmin(1), hmin(tauc_A == 0.1), ...
        hmin(tauc_A == 0.2), 'VariableNames', {'tau_f_s', 'supGamma_h06_100ms', 'hmin_0ms', ...
        'hmin_100ms', 'hmin_200ms'})]; %#ok<AGROW>
    for s = S_C
        m = metrikler(kostur(pf, h_cacc, s, struct('tauc', tauc_C), dt), p, s);
        ozetC = [ozetC; table({s.ad}, tf, m.RMSE_e_top, m.max_e, m.max_jerk, m.max_a, m.t_yerlesme, ...
            m.min_d, m.e_oran_max, m.doyma, 'VariableNames', {'senaryo', 'tau_f_s', 'RMSE_e_top', 'max_e', ...
            'max_jerk', 'max_a', 't_yerlesme', 'min_d', 'e_oran_max', 'doyma'})]; %#ok<AGROW>
    end
    fprintf('.');
end
fprintf('\n');

%% 7. Ekrana yaz
fprintf('\n=== Parametreler: tau=%.2f s, Kp=%.2f, Kd=%.2f, Kf=%.2f, h_CACC=%.2f s, lider gecikmeli ===\n', ...
    p.tau, p.Kp, p.kv, p.ka, h_cacc);
fprintf('ACC sup|Gamma|: h=%.1f s -> %.3f, h=%.1f s -> %.3f\n', h_acc(1), sup_acc(1), h_acc(2), sup_acc(2));
fprintf('\n--- Analitik (Denk. 9): CACC, homojen konvoy ---\n');
disp(analitik);

goster = {'yapi', 'h_s', 'tauc_ms', 'supGamma', 'RMSE_e_top', 'max_e', 'RMSE_dv_top', 'max_a', ...
          'max_jerk', 't_yerlesme', 'min_d', 'a_oran_max', 'e_oran_max', 'enerji_oran_max', 'doyma'};
for s = S
    fprintf('--- Aşama A, %s (%s) ---\n', s.ad, s.aciklama);
    disp(asamaA(strcmp(asamaA.senaryo, s.ad), goster));
end
if ~isempty(S3)
    fprintf('--- Aşama A, S3: ölçülen |V_i|/|V_i-1| ile analitik |Gamma(jw)| ---\n');
    disp(S3);
    fprintf('S3 en büyük fark: %.4f\n\n', max(S3.max_fark));
end
fprintf('--- Aşama B, gecikme bloğu kontrolleri ---\n');
disp(kontrol);
fprintf('--- Aşama B (S5), %d tohum: ortalama ve %%95 GA, sabit ortalama ve üst sınır ile ---\n', numel(tohumlar));
for d = B_durum
    z = ozetB(strcmp(ozetB.durum, d.ad), :);
    fprintf('%s: h = %.2f s, tauc(t) ~ U[%.0f, %.0f] ms, sup|Gamma| ortalama = %.4f, üst sınır = %.4f\n', ...
        d.ad, d.h, 1e3*d.aralik(1), 1e3*d.aralik(2), z.supGamma_ort(1), z.supGamma_ust(1));
    disp(z(:, {'senaryo', 'olcut', 'ortalama', 'GA95_alt', 'GA95_ust', 'sabit_ort', 'sabit_ust', ...
               'fark_ort_yuzde', 'fark_ust_yuzde', 'anlamli', 'konum'}));
end

fprintf('--- Aşama C: feedforward süzgeci, h = %.1f s, tauc = %.0f ms ---\n', h_cacc, 1e3*tauc_C);
disp(analitikC);
disp(ozetC);

uyari = asamaA.carpisma | asamaA.doyma;
if any(asamaA.carpisma), warning('Çarpışma olan koşu var (min_d <= 0).'); end
if any(asamaA.doyma)
    fprintf('Not: ivme sınırına ulaşan koşular (lineer analiz geçerli değil): %s\n', ...
        strjoin(unique(strcat(asamaA.senaryo(uyari), '/', asamaA.yapi(uyari))), ', '));
end

%% 8. Kaydet
hedef = fullfile(kok, 'sonuclar');
if ~exist(hedef, 'dir'), mkdir(hedef); end
writetable(analitik, fullfile(hedef, 'asamaA_analitik.csv'));
writetable(asamaA,   fullfile(hedef, 'asamaA_senaryolar.csv'));
if ~isempty(S3), writetable(S3, fullfile(hedef, 'asamaA_S3_frekans.csv')); end
writetable(asamaB,   fullfile(hedef, 'asamaB_S5_kosular.csv'));
writetable(ozetB,    fullfile(hedef, 'asamaB_S5_ozet.csv'));
writetable(kontrol,  fullfile(hedef, 'asamaB_gecikme_kontrol.csv'));
writetable(analitikC, fullfile(hedef, 'asamaC_suzgec_analitik.csv'));
writetable(ozetC,    fullfile(hedef, 'asamaC_suzgec_senaryolar.csv'));
save(fullfile(hedef, 'gecikme_sonuclari.mat'), 'p', 'p_acc', 'h_cacc', 'h_acc', 'dt', 'S', ...
    'tauc_A', 'tauc_B', 'B_durum', 'tutma', 'tohumlar', 'analitik', 'asamaA', 'S3', 'asamaB', 'ozetB', 'kontrol', ...
    'tau_f_C', 'tauc_C', 'analitikC', 'ozetC');
fprintf('Sonuçlar kaydedildi: %s\n', hedef);

%% Yerel fonksiyonlar
function S = senaryolar()
% Rapor Tablo 4. Profil satırı: [başlangıç(s) bitiş(s) ivme(m/s^2)]
S(1) = senaryo('S1', 'sabit hız 25 m/s, t=10 s''de +-0.2 m/s^2 darbe', 25, 60, [10 11 0.2; 11 12 -0.2]);
S(2) = senaryo('S2', '25 m/s''den -3 m/s^2, 3 s', 25, 40, [5 8 -3]);
S(3) = senaryo('S2_siddetli', '25 m/s''den -4 m/s^2 (sınırda), 2.25 s', 25, 40, [5 7.25 -4]);
S(4) = senaryo('S4', 'iki dur-kalk: 15->0 (-2), 5 s dur, 0->15 (+1.5), 10 s seyir', 15, 70, ...
               [5 12.5 -2; 17.5 27.5 1.5; 37.5 45 -2; 50 60 1.5]);
end

function s = senaryo(ad, aciklama, v0, T, prof)
s.ad = ad;  s.aciklama = aciklama;  s.v0 = v0;  s.T = T;
s.t_son = max(prof(:, 2));
L = [0 0];
for k = 1:size(prof, 1)
    L = [L; prof(k, 1) 0; prof(k, 1) prof(k, 3); prof(k, 2) prof(k, 3); prof(k, 2) 0]; %#ok<AGROW>
end
s.profil = [L; T 0];
end

function s = sinus_senaryosu(w, T, dt)
% Lider hızı v0(t) = 20 + sin(w t)  ->  istenen ivme w cos(w t)
t = (0:dt:T)';
s.ad = sprintf('S3_w%.1f', w);  s.aciklama = '';  s.v0 = 20;  s.T = T;  s.t_son = T;
s.profil = [t, w*cos(w*t)];
end

function o = kostur(p, h, s, ol, dt)
p.v0 = s.v0;
ol.dur_korumasi = true;
o = coklu_olay_sim(p, h, ol, s.profil, s.T, dt);
end

function m = metrikler(o, p, s)
% Rapor Tablo 5. Sütun 1 = lider, 2..N+1 = takipçiler.
t = o.tout;  v = o.v_log;  a = o.a_log;  u = o.u_log;  e = o.e_log;  d = o.d_log;
dv = v(:, 1:end-1) - v(:, 2:end);
af = a(:, 2:end);  uf = u(:, 2:end);
j = (uf - af)/p.tau;                                   % Denk. 15
j(v(:, 2:end) <= 1e-6 & uf <= 0) = 0;                  % durmuş araç
pay = @(x) x(2:end) ./ max(x(1:end-1), 1e-6);
m.RMSE_e_top  = sum(sqrt(mean(e.^2)));
m.max_e       = max(abs(e), [], 'all');
m.RMSE_dv_top = sum(sqrt(mean(dv.^2)));
m.max_dv      = max(abs(dv), [], 'all');
m.max_a       = max(abs(af), [], 'all');
m.max_jerk    = max(abs(j), [], 'all');
son = t >= t(end) - 5;
m.ss_e        = max(abs(mean(e(son, :))));
i_son = find(any(abs(e) >= 0.1, 2), 1, 'last');
if isempty(i_son), m.t_yerlesme = 0;
elseif i_son == numel(t), m.t_yerlesme = NaN;          % yerleşmedi
else, m.t_yerlesme = max(t(i_son + 1) - s.t_son, 0);
end
m.min_d       = min(d, [], 'all');
m.carpisma    = m.min_d <= 0;
m.marj_ihlali = m.min_d < p.d0;
m.a_oran_max  = max(pay(max(abs(a))));
m.e_oran_max  = max(pay(max(abs(e))));
m.enerji_oran_max = max(pay(sqrt(sum(e.^2))));
m.doyma = any(uf >= p.u_max - 1e-9 | uf <= p.u_min + 1e-9, 'all');
end

function r = satir(s, yapi, h, tc, tur, tohum, m, g)
r.senaryo = s.ad;  r.yapi = yapi;  r.h_s = h;  r.tauc_ms = 1e3*tc;
r.gecikme = tur;   r.tohum = tohum;  r.supGamma = g;
for f = fieldnames(m)'
    r.(f{1}) = m.(f{1});
end
end

function oran = genlik_orani(o, w, T)
% Son tam periyot(lar)da hız genlikleri; |V_i|/|V_{i-1}|, i = 1..3
Tp = 2*pi/w;
pencere = o.tout >= T - Tp*ceil(30/Tp);
v = o.v_log(pencere, :);
gen = (max(v) - min(v))/2;
oran = gen(2:end) ./ gen(1:end-1);
end

function G = gamma_w(p, h, tauc, w)
% Homojen konvoy, u mesajı: Gamma(s) = V_i/V_{i-1} (rapor Denk. 7)
s = 1j*w;
ff = p.ka*(p.tau*s + 1).*s.^2.*exp(-tauc*s);
if isfield(p, 'ff_filtre') && p.ff_filtre > 0, ff = ff ./ (p.ff_filtre*s + 1); end   % Aşama C
G = (ff + p.kv*s + p.Kp) ./ (p.tau*s.^3 + s.^2 + (p.kv + p.Kp*h)*s + p.Kp);
end

function g = sup_gamma(p, h, tauc)
g = max(abs(gamma_w(p, h, tauc, logspace(-3, 2, 5000))));
end
