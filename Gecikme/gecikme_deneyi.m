%% V2V GECİKME DENEYİ - AŞAMA A (sabit) VE AŞAMA B (değişken) SAYISAL SONUÇLARI
% Ara rapor Bölüm 2.4-2.6 ve Tablo 4-5'teki gecikme deneyini tek komutla koşturur.
% Grafik çizmez; tabloları ekrana yazar, sonuclar/ altına CSV ve MAT olarak kaydeder.
%
%   Aşama A: tauc = 0, 25, 50, 100, 150, 200 ms; S1, S2, S2 şiddetli, S3, S4 senaryoları.
%            ACC (Kf = 0) h = 0.6 s ve h = 1.2 s'de bir kez koşar (gecikmeden bağımsız).
%   Aşama B: S5 = S2 ve S4, tauc(t) ~ U[50, 150] ms, 0.5 s tutma, 10 tohum, en yeni mesaj
%            kuralı (Denk. 13). Sabit 100 ms (ortalama) ve 150 ms (üst sınır) ile karşılaştırılır.
%            Aynı karşılaştırma kararlılık sınırına yakın iki noktada tekrarlanır: ortalama
%            gecikme string-stable, üst sınır string-unstable. Noktalar kazançlara göre
%            analitik sınırlardan otomatik seçilir (sinir_h: aynı aralık, sınırlar arasında h;
%            sinir_tauc: h = 0.6 s, en büyük stable gecikmenin çevresinde 100 ms'lik aralık).
%   Aşama C: feedforward süzgeci H(s) = 1/(tau_f s + 1) (Ploeg et al. 2011 [13]); tepe jerk ile
%            RMSE, yerleşme ve en küçük string-stable h arasındaki ödünleşim (tauc = 100 ms).
%
% Kazançlar ../kazanclar.m (İP3 taraması), ortak fonksiyonlar bu klasörde (konvoy_*.m).
% Model: CACC_Coklu/coklu_olay_sim.m (MATLAB kopyası, Simulink gerekmez), tek öncül,
% lider de aktüatör gecikmeli (homojen konvoy, rapor 2.2), v >= 0 koruması açık.
% Kullanım (teknik/kodlar/Gecikme içinde):  gecikme_deneyi
% Süre: yaklaşık birkaç dakika. hizli = true yalnızca S2 ve S5 için 3 tohumla kısa deneme yapar.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));
hizli = false;

%% 1. Araç ve kontrol parametreleri (rapor Tablo 3; kazançlar ../kazanclar.m)
p = konvoy_parametreleri();
p_acc = p;  p_acc.ka = 0;

h_cacc = 0.6;            % CACC çalışma noktası (s)
h_acc  = [0.6 1.2];      % ACC: aynı h (RQ1) ve kendi sınırının üstü (aşağıda kontrol edilir)
dt     = 0.01;           % Sabit adım (s)

%% 2. Gecikme ayarları
tauc_A   = [0 0.025 0.050 0.100 0.150 0.200];   % Aşama A (s)
tauc_B   = [0.050 0.150];                       % Aşama B aralığı (s)
tutma    = 0.5;                                 % Aşama B tutma süresi (s)
% Aşama B durumları (ad, h, gecikme aralığı) aşağıda, analitik sınırlardan sonra kurulur.
tohumlar = 1:10;
esik_B   = 0.10;                                % RQ3: RMSE farkı eşiği (%10)
S3_w     = [0.2 0.5 0.8 1.2 2.0];               % S3 frekansları (rad/s)
S3_T     = 120;                                 % S3 süresi (s)
tau_f_C  = [0 0.1 0.2 0.3 0.5 0.6];             % Aşama C süzgeç zaman sabitleri (s); 0.6 = h
tauc_C   = 0.100;                               % Aşama C gecikmesi (s)

S = konvoy_senaryolari();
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
    [hmin, hmax] = h_sinirlari(p, tc, h_iz);
    g06 = sup_gamma_homojen(p, h_cacc, tc);
    analitik = [analitik; table(1e3*tc, g06, g06 <= 1 + 1e-6, hmin, hmax, ...
        'VariableNames', {'tauc_ms', 'supGamma_h06', 'kararli_h06', 'hmin_s', 'hmax_s'})]; %#ok<AGROW>
end
% ACC sınırı (Kf = 0, gecikmeden bağımsız); ikinci ACC noktası sınırın en az 0.1 s üstünde olmalı
h_acc_sinir = h_sinirlari(p_acc, 0, h_iz);
if h_acc(2) < h_acc_sinir + 0.1
    h_acc(2) = ceil(10*(h_acc_sinir + 0.1))/10;
    fprintf('Not: ACC sınırı %.2f s; ikinci ACC noktası h = %.1f s alındı.\n', h_acc_sinir, h_acc(2));
end
sup_acc = sup_gamma_homojen(p_acc, h_acc, 0);

% Aşama B durumları: nominal + kararlılık sınırına yakın iki nokta. Sınıra yakın noktalarda
% ortalama gecikme string-stable, üst sınır string-unstable olacak biçimde seçilir.
B_durum = struct('ad', {'nominal'}, 'h', {h_cacc}, 'aralik', {tauc_B});
yari_B = diff(tauc_B)/2;
hm_ort = h_sinirlari(p, mean(tauc_B), h_iz);  hm_ust = h_sinirlari(p, tauc_B(2), h_iz);
if hm_ust > hm_ort                       % (a) h, iki sınırın arasında
    B_durum(end+1) = struct('ad', 'sinir_h', 'h', round(200*(hm_ort + hm_ust)/2)/200, 'aralik', tauc_B);
end
tc_iz = 0:0.005:0.400;                   % (b) h = h_cacc'de en büyük stable gecikme
kr = sup_gamma_homojen(p, h_cacc, tc_iz) <= 1 + 1e-6;
i_kr = find(~kr, 1);
if ~isempty(i_kr) && i_kr > 1
    tc_ort = max(floor(tc_iz(i_kr - 1)/0.025)*0.025, yari_B);   % en büyük stable gecikme, 25 ms'ye aşağı
    if sup_gamma_homojen(p, h_cacc, tc_ort + yari_B) > 1 + 1e-6    % üst sınır gerçekten kararsız mı
        B_durum(end+1) = struct('ad', 'sinir_tauc', 'h', h_cacc, 'aralik', tc_ort + yari_B*[-1 1]);
    end
end

%% 4. Aşama A: S1, S2, S2 şiddetli, S4
satirlar = {};
fprintf('Aşama A koşuluyor');
for s = S
    for hh = h_acc
        o = konvoy_kostur(p_acc, hh, s, struct('tauc', 0), dt);
        satirlar{end+1} = satir(s, 'ACC', hh, 0, 'sabit', NaN, konvoy_metrikleri(o, p, s), sup_gamma_homojen(p_acc, hh, 0)); %#ok<SAGROW>
    end
    for tc = tauc_A
        o = konvoy_kostur(p, h_cacc, s, struct('tauc', tc), dt);
        satirlar{end+1} = satir(s, 'CACC', h_cacc, tc, 'sabit', NaN, konvoy_metrikleri(o, p, s), sup_gamma_homojen(p, h_cacc, tc)); %#ok<SAGROW>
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
        o = konvoy_kostur(pp, hh, s, struct('tauc', tc), dt);
        oran = s3_genlik_orani(o, w, S3_T);
        g = abs(gamma_homojen(pp, hh, tc, w));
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
            o = konvoy_kostur(p, d.h, s, ol, dt);
            r = satir(s, 'CACC', d.h, mean(o.tauc_etkin_log(o.tout > tc_ust)), 'degisken', tohum, ...
                konvoy_metrikleri(o, p, s), NaN);
            r.durum = d.ad;
            satirlar{end+1} = r; %#ok<SAGROW>
            kontrol = [kontrol; kontrol_satiri(d.ad, ad, tohum, o, tc_ust)]; %#ok<AGROW>
        end
        m_ort = konvoy_metrikleri(konvoy_kostur(p, d.h, s, struct('tauc', tc_ort), dt), p, s);
        m_ust = konvoy_metrikleri(konvoy_kostur(p, d.h, s, struct('tauc', tc_ust), dt), p, s);
        b = struct2table([satirlar{cellfun(@(x) strcmp(x.durum, d.ad) && strcmp(x.senaryo, ad{1}), satirlar)}]);
        g_ort = sup_gamma_homojen(p, d.h, tc_ort);  g_ust = sup_gamma_homojen(p, d.h, tc_ust);
        for k = 1:numel(olcutler)
            ozetB = [ozetB; ozet_satiri(d, ad, olcutler{k}, b.(olcutler{k}), ...
                m_ort.(olcutler{k}), m_ust.(olcutler{k}), g_ort, g_ust, t_975, esik_B)]; %#ok<AGROW>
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
    hmin = arrayfun(@(tc) h_sinirlari(pf, tc, h_iz), tauc_A);
    analitikC = [analitikC; table(tf, sup_gamma_homojen(pf, h_cacc, tauc_C), hmin(1), hmin(tauc_A == 0.1), ...
        hmin(tauc_A == 0.2), 'VariableNames', {'tau_f_s', 'supGamma_h06_100ms', 'hmin_0ms', ...
        'hmin_100ms', 'hmin_200ms'})]; %#ok<AGROW>
    for s = S_C
        m = konvoy_metrikleri(konvoy_kostur(pf, h_cacc, s, struct('tauc', tauc_C), dt), p, s);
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
kazanc = kazanclar();
save(fullfile(hedef, 'gecikme_sonuclari.mat'), 'kazanc', 'p', 'p_acc', 'h_cacc', 'h_acc', 'h_acc_sinir', 'dt', 'S', ...
    'tauc_A', 'tauc_B', 'B_durum', 'tutma', 'tohumlar', 'analitik', 'asamaA', 'S3', 'asamaB', 'ozetB', 'kontrol', ...
    'tau_f_C', 'tauc_C', 'analitikC', 'ozetC');
fprintf('Sonuçlar kaydedildi: %s\n', hedef);

%% Yerel fonksiyonlar
function z = ozet_satiri(d, senaryo, olcut, x, c_ort, c_ust, g_ort, g_ust, t_975, esik_B)
% Aşama B özet satırı: bir ölçütün tohumlar üzerindeki ortalaması ve %95 GA, sabit ortalama
% (c_ort) ve sabit üst sınır (c_ust) gecikmeyle karşılaştırma. g_ort, g_ust: sup|Gamma|.
ort = mean(x);  yari = t_975*std(x)/sqrt(numel(x));
fark = (ort - c_ort)/abs(c_ort);
anlamli = (c_ort < ort - yari || c_ort > ort + yari) && abs(fark) > esik_B;
z = table({d.ad}, d.h, 1e3*d.aralik(1), 1e3*d.aralik(2), g_ort, g_ust, senaryo, {olcut}, ...
    ort, ort - yari, ort + yari, c_ort, c_ust, 100*fark, 100*(ort - c_ust)/abs(c_ust), anlamli, ...
    {konum_bul(ort, c_ort, c_ust)}, ...
    'VariableNames', {'durum', 'h_s', 'tauc_alt_ms', 'tauc_ust_ms', 'supGamma_ort', 'supGamma_ust', ...
                      'senaryo', 'olcut', 'ortalama', 'GA95_alt', 'GA95_ust', 'sabit_ort', ...
                      'sabit_ust', 'fark_ort_yuzde', 'fark_ust_yuzde', 'anlamli', 'konum'});
end

function konum = konum_bul(ort, c_ort, c_ust)
% Rapor 2.4: S5 ortalama ile üst sınır arasındaysa ortalama iyimser, üst sınır güvenli
if ort >= min(c_ort, c_ust) && ort <= max(c_ort, c_ust), konum = 'arada';
elseif abs(ort - c_ort) < abs(ort - c_ust), konum = 'ortalama tarafinda disarida';
else, konum = 'ust sinir tarafinda disarida';
end
end

function k = kontrol_satiri(durum, senaryo, tohum, o, tc_ust)
% Gecikme bloğu kontrolleri (rapor 2.4): sigma(t) azalmaz, etkin gecikme sınırı aşmaz
sigma = o.tout - o.tauc_etkin_log;
gecerli = o.tout > tc_ust;
k = table({durum}, senaryo, tohum, all(diff(sigma(gecerli)) >= -1e-9), ...
    1e3*max(o.tauc_etkin_log), 1e3*mean(o.tauc_log(gecerli)), 1e3*mean(o.tauc_etkin_log(gecerli)), ...
    'VariableNames', {'durum', 'senaryo', 'tohum', 'sigma_azalmaz', 'etkin_max_ms', ...
                      'cekilen_ort_ms', 'etkin_ort_ms'});
end

function r = satir(s, yapi, h, tc, tur, tohum, m, g)
r.senaryo = s.ad;  r.yapi = yapi;  r.h_s = h;  r.tauc_ms = 1e3*tc;
r.gecikme = tur;   r.tohum = tohum;  r.supGamma = g;
for f = fieldnames(m)'
    r.(f{1}) = m.(f{1});
end
end
