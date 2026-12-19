%% CACC_konvoy.slx DOĞRULAMA - İP2 ve İP4 kabul testleri (ara rapor Tablo 8 ve 10)
% 1. V2V alıcı (gecikme + en yeni mesaj kuralı) tek başına: rampa ve basamak girişi,
%    ölçülen gecikme hatası < dt, sigma(t) hiç azalmaz (rapor: hata en çok bir adım).
% 2. Lider aktüatörü: basamak komutta ivme t = tau anında son değerin %63'ü (+-%2).
% 3. Simulink modeli ile MATLAB kopyası (CACC_Coklu/coklu_olay_sim.m): sabit gecikmede
%    fark < 1e-6 m; değişken gecikmede fark raporlanır.
% 4. Model kurulum betikleri (cacc_model_olustur, acc_model_olustur): geçici klasöre kurulan
%    modeller kayıtlı .slx ile aynı sonucu verir; ACC_konvoy.slx MATLAB kopyasıyla uyumlu.
% Kazançlar ../kazanclar.m dosyasından gelir.
% Kullanım (teknik/kodlar/CACC içinde):  cacc_dogrulama
% Gerekenler: Simulink. Modeller değiştirilmez; testler geçici modellerle yapılır.

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'), fullfile(kok, '..', 'ACC'));
md = 'CACC_konvoy';
load_system(fullfile(kok, [md '.slx']));
gecti = true;

%% Ortak parametreler (CACC_yonetim.m ile aynı)
kz = kazanclar();
tau = 0.5;  Kp = kz.Kp;  Kd = kz.Kd;  h = 0.6;  Kf = kz.Kf;  ff_u = 1;
d0 = 2;  L = 5;  u_min = -4;  u_max = 3;  lider_lag = 1;  en_yeni_mesaj = 1;
v0 = 15;  T_stop = 40;  dt = 0.01;  N = 3;
p0 = -(1:N) * (d0 + h*v0 + L);
lider_profil = [5 8 1; 12 14 -2];
lider_ivme = profil(lider_profil, T_stop);
tauc_alt = 0.050;  tauc_ust = 0.150;  tutma = 0.5;  tohum = 1;
rng(tohum);
t_g = (0:tutma:T_stop)';
tauc_degisken = [t_g, tauc_alt + (tauc_ust - tauc_alt)*rand(size(t_g))];
tauc_max = tauc_ust + dt;

%% 1. V2V alıcı tek başına
tm = 'gecikme_testi';
if bdIsLoaded(tm), close_system(tm, 0); end
new_system(tm);
temizle = onCleanup(@() close_system(tm, 0));
add_block([md '/Takipci 1/V2V alici'], [tm '/alici rampa']);
add_block([md '/Takipci 1/V2V alici'], [tm '/alici basamak']);
add_block('built-in/Clock', [tm '/rampa']);
add_block('built-in/Step', [tm '/basamak'], 'Time', '1', 'Before', '0', 'After', '1', 'SampleTime', '0');
add_block('built-in/FromWorkspace', [tm '/tauc'], 'VariableName', 'tauc_profil', 'Interpolate', 'off', ...
    'OutputAfterFinalValue', 'Holding final value');
add_block('built-in/ToWorkspace', [tm '/y rampa'], 'VariableName', 'y_rampa', 'SaveFormat', 'Array', 'SampleTime', 'dt');
add_block('built-in/ToWorkspace', [tm '/y basamak'], 'VariableName', 'y_basamak', 'SaveFormat', 'Array', 'SampleTime', 'dt');
add_block('built-in/ToWorkspace', [tm '/tauc log'], 'VariableName', 'tauc_test', 'SaveFormat', 'Array', 'SampleTime', 'dt');
add_line(tm, 'rampa/1', 'alici rampa/1');      add_line(tm, 'tauc/1', 'alici rampa/2');
add_line(tm, 'basamak/1', 'alici basamak/1');  add_line(tm, 'tauc/1', 'alici basamak/2');
add_line(tm, 'alici rampa/1', 'y rampa/1');    add_line(tm, 'alici basamak/1', 'y basamak/1');
add_line(tm, 'tauc/1', 'tauc log/1');
add_block('built-in/ToWorkspace', [tm '/t log'], 'VariableName', 't_test', 'SaveFormat', 'Array', 'SampleTime', 'dt');
add_line(tm, 'rampa/1', 't log/1');
set_param(tm, 'SolverType', 'Fixed-step', 'Solver', 'ode4', 'FixedStep', 'dt', 'StopTime', '10');

fprintf('=== 1. V2V alıcı testleri (kabul: hata <= dt = %.0f ms) ===\n', 1e3*dt);
durumlar = {'sabit 100 ms', [0 0.100; 10 0.100]; 'değişken U[50,150] ms', tauc_degisken(t_g <= 10, :)};
for k = 1:size(durumlar, 1)
    tauc_profil = durumlar{k, 2};
    out = sim(tm);
    sigma = out.y_rampa;  tc = out.tauc_test;  t = out.t_test;
    % Beklenen: sigma(t) = max_{s<=t}(s - tauc(s)), tutma sınırlarında sol limit dahil
    s_ref = t - tc;
    son = (1:size(tauc_profil, 1))' * tutma - tauc_profil(:, 2);
    for i = 1:numel(t)
        j = find(tauc_profil(:, 1) <= t(i) + 1e-12, 1, 'last');
        if j > 1 && size(tauc_profil, 1) > 2, s_ref(i) = max(s_ref(i), max(son(1:j-1))); end
    end
    gecerli = t > max(tauc_profil(:, 2)) + dt;
    hata_rampa = max(abs(sigma(gecerli) - s_ref(gecerli)));
    azalmaz = all(diff(sigma(gecerli)) >= -1e-12);
    ilk = t(find(out.y_basamak > 0.5, 1));
    tc1 = tc(find(t >= 1, 1));
    hata_basamak = abs(ilk - (1 + tc1));
    ok = hata_rampa <= dt + 1e-9 && azalmaz && hata_basamak <= dt + 1e-9;
    gecti = gecti && ok;
    fprintf('%-22s rampa hatası %.4f s, sigma azalmaz: %d, basamak %.3f s (beklenen %.3f s)  -> %s\n', ...
        durumlar{k, 1}, hata_rampa, azalmaz, ilk, 1 + tc1, tamam(ok));
end
clear temizle

%% 2. Lider aktüatörü
fprintf('\n=== 2. Lider aktüatörü (kabul: a(tau) = %%63 +- %%2) ===\n');
lider_ivme = [0 0; 1 0; 1 1; T_stop 1];
tauc_profil = [0 0.1; T_stop 0.1];
Kf = kz.Kf;
out = sim(md);
a0 = out.a_log(:, 1);
oran = interp1(out.tout, a0, 1 + tau) / a0(end);
ok = abs(oran - (1 - exp(-1))) < 0.02;
gecti = gecti && ok;
fprintf('a0(1 + tau) / a0(son) = %.4f (beklenen %.4f)  -> %s\n', oran, 1 - exp(-1), tamam(ok));

%% 3. Simulink ile MATLAB kopyası
fprintf('\n=== 3. Simulink - MATLAB kopyası (kabul: sabit gecikmede < 1e-6 m) ===\n');
lider_ivme = profil(lider_profil, T_stop);
p = struct('tau', tau, 'Kp', Kp, 'kv', Kd, 'ka', Kf, 'ff_u', ff_u, 'd0', d0, 'L', L, ...
    'u_min', u_min, 'u_max', u_max, 'v0', v0, 'N', N, 'lider_lag', lider_lag);
kosular = {'CACC, sabit 100 ms', kz.Kf, [0 0.1; T_stop 0.1], struct('tauc', 0.1)
           'ACC (Kf = 0)',       0,   [0 0.1; T_stop 0.1], struct('tauc', 0.1)
           'CACC, değişken, en yeni mesaj', kz.Kf, tauc_degisken, ...
               struct('tauc', 0, 'tauc_rastgele', [tauc_alt tauc_ust], 'tutma', tutma, ...
                      'arac_bazli', false, 'en_yeni_mesaj', true, 'tohum', tohum)};
for k = 1:size(kosular, 1)
    Kf = kosular{k, 2};  tauc_profil = kosular{k, 3};
    out = sim(md);
    pk = p;  pk.ka = Kf;
    o = coklu_olay_sim(pk, h, kosular{k, 4}, lider_ivme, T_stop, dt);
    fark_e = max(abs(out.e_log - o.e_log), [], 'all');
    fark_v = max(abs(out.v_log - o.v_log), [], 'all');
    if k == 3
        fark_tauc = max(abs(out.tauc_log - o.tauc_log));
        fprintf('%-30s max|fark e| = %.2e m, max|fark v| = %.2e m/s, çekilen gecikme farkı %.1e s (bilgi)\n', ...
            kosular{k, 1}, fark_e, fark_v, fark_tauc);
    else
        ok = fark_e < 1e-6 && fark_v < 1e-6;
        gecti = gecti && ok;
        fprintf('%-30s max|fark e| = %.2e m, max|fark v| = %.2e m/s  -> %s\n', kosular{k, 1}, fark_e, fark_v, tamam(ok));
    end
end

%% 4. Model kurulum betikleri
fprintf('\n=== 4. Kurulum betikleri ve ACC modeli (kabul: < 1e-6 m) ===\n');
gk = fullfile(tempdir, 'konvoy_dogrulama');
if ~exist(gk, 'dir'), mkdir(gk); end
delete(fullfile(gk, '*.slx'));
addpath(gk);
temizle4 = onCleanup(@() rmpath(gk));
cacc_model_olustur('CACC_kurulan', gk);
acc_model_olustur('ACC_kurulan', gk);
load_system(fullfile(gk, 'CACC_kurulan.slx'));
load_system(fullfile(gk, 'ACC_kurulan.slx'));
md_acc = 'ACC_konvoy';
load_system(fullfile(kok, '..', 'ACC', [md_acc '.slx']));
Kf = kz.Kf;  tauc_profil = tauc_degisken;  lider_lag = 1;
a = sim(md);  b = sim('CACC_kurulan');
fark = max(abs(a.e_log - b.e_log), [], 'all') + max(abs(a.v_log - b.v_log), [], 'all');
ok = fark < 1e-6;  gecti = gecti && ok;
fprintf('%-50s fark = %.2e m  -> %s\n', 'cacc_model_olustur ile CACC_konvoy.slx', fark, tamam(ok));
lider_lag = 0;                                 % lider_lag = 0 eski (gecikmesiz lider) ACC modelidir
a = sim(md_acc);  b = sim('ACC_kurulan');
fark = max(abs(a.e_log - b.e_log), [], 'all') + max(abs(a.v_log - b.v_log), [], 'all');
ok = fark < 1e-6;  gecti = gecti && ok;
fprintf('%-50s fark = %.2e m  -> %s\n', 'acc_model_olustur ile ACC_konvoy.slx (lider_lag = 0)', fark, tamam(ok));
lider_lag = 1;
a = sim(md_acc);
pk = p;  pk.ka = 0;  pk.lider_lag = 1;
o = coklu_olay_sim(pk, h, struct('tauc', 0), lider_ivme, T_stop, dt);
fark = max(abs(a.e_log - o.e_log), [], 'all');
ok = fark < 1e-6;  gecti = gecti && ok;
fprintf('%-50s fark = %.2e m  -> %s\n', 'ACC_konvoy.slx (lider gecikmeli) - MATLAB kopyası', fark, tamam(ok));
close_system('CACC_kurulan', 0);  close_system('ACC_kurulan', 0);

fprintf('\nSONUÇ: %s\n', tamam(gecti));

function L = profil(prof, T)
L = [0 0];
for k = 1:size(prof, 1)
    L = [L; prof(k, 1) 0; prof(k, 1) prof(k, 3); prof(k, 2) prof(k, 3); prof(k, 2) 0]; %#ok<AGROW>
end
L = [L; T 0];
end

function s = tamam(ok)
if ok, s = 'GEÇTİ'; else, s = 'KALDI'; end
end
