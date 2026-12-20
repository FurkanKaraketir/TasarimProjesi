function konvoy_model_olustur(model, klasor, cacc)
%KONVOY_MODEL_OLUSTUR  ACC_konvoy.slx veya CACC_konvoy.slx modelini sıfırdan kurar ve kaydeder.
% konvoy_model_olustur(model, klasor, cacc)
%   model : model adı ('ACC_konvoy' veya 'CACC_konvoy')
%   klasor: .slx dosyasının yazılacağı klasör
%   cacc  : true = V2V feedforward ve gecikme yolu (CACC), false = yalnız radar (ACC)
% Yapı (1 lider + 3 takipçi, Fixed-step ode4, adım dt, süre T_stop):
%   Lider: lider_ivme (From Workspace) = u0; tau*a0' + a0 = u0 (lider_lag = 1) veya a0 = u0.
%   Takipçi i: d = p_{i-1} - p_i - L, e = d - d0 - h*v_i, u = sat(Kp*e + Kd*(v_{i-1} - v_i)
%   [+ Kf*mesaj(t - tauc)]), tau*a' + a = u. CACC'de mesaj = ff_u*u_{i-1} + (1 - ff_u)*a_{i-1};
%   V2V alici alt sistemi en yeni mesaj kuralını uygular (en_yeni_mesaj, rapor Denk. 13).
% Çalışma alanından okunan değişkenler: tau, Kp, Kd, h, d0, L, u_min, u_max, lider_lag, v0,
% p0, lider_ivme, dt, T_stop; CACC için ayrıca Kf, ff_u, en_yeni_mesaj, tauc_profil, tauc_max.
% Çağıranlar: ACC/acc_model_olustur.m, CACC/cacc_model_olustur.m (yönetim dosyaları .slx
% yoksa bunları çağırır). Doğrulama: CACC/cacc_dogrulama.m bölüm 4.

if bdIsLoaded(model), close_system(model, 0); end
new_system(model);
kapat = onCleanup(@() kapat_model(model));
set_param(model, 'SolverType', 'Fixed-step', 'Solver', 'ode4', 'FixedStep', 'dt', 'StopTime', 'T_stop', ...
    'ReturnWorkspaceOutputs', 'on', 'SaveTime', 'on', 'SaveOutput', 'on', 'SaveState', 'off', ...
    'SignalLogging', 'on', 'LimitDataPoints', 'off');
N = 3;

%% Lider
blk(model, 'built-in/FromWorkspace', 'Lider ivme', [30 100 110 130], 'VariableName', 'lider_ivme', ...
    'Interpolate', 'on', 'OutputAfterFinalValue', 'Holding final value');
blk(model, 'built-in/Sum',        'Lider aktuator',         [150 160 170 180], 'Inputs', '+-');
blk(model, 'built-in/Gain',       'Lider aktuator kazanci', [190 155 220 185], 'Gain', '1/tau');
blk(model, 'built-in/Integrator', 'Lider a',                [240 155 270 185], 'InitialCondition', '0');
blk(model, 'built-in/Gain',       'Lider gecikmeli secimi', [300 155 340 185], 'Gain', 'lider_lag');
blk(model, 'built-in/Gain',       'Lider dogrudan secimi',  [300 95 340 125],  'Gain', '1 - lider_lag');
blk(model, 'built-in/Sum',        'Lider a0',               [370 120 390 150], 'Inputs', '++');
blk(model, 'built-in/Integrator', 'Lider v',                [420 120 450 150], 'InitialCondition', 'v0');
blk(model, 'built-in/Integrator', 'Lider p',                [480 120 510 150], 'InitialCondition', '0');
cizgi(model, 'Lider ivme/1', 'Lider aktuator/1');
cizgi(model, 'Lider a/1', 'Lider aktuator/2');
cizgi(model, 'Lider aktuator/1', 'Lider aktuator kazanci/1');
cizgi(model, 'Lider aktuator kazanci/1', 'Lider a/1');
cizgi(model, 'Lider a/1', 'Lider gecikmeli secimi/1');
cizgi(model, 'Lider ivme/1', 'Lider dogrudan secimi/1');
cizgi(model, 'Lider dogrudan secimi/1', 'Lider a0/1');
cizgi(model, 'Lider gecikmeli secimi/1', 'Lider a0/2');
cizgi(model, 'Lider a0/1', 'Lider v/1');
cizgi(model, 'Lider v/1', 'Lider p/1');
if cacc
    blk(model, 'built-in/FromWorkspace', 'V2V gecikmesi', [30 330 110 360], 'VariableName', 'tauc_profil', ...
        'Interpolate', 'off', 'OutputAfterFinalValue', 'Holding final value');
end

%% Takipçiler
for k = 1:N
    takipci_olustur(sprintf('%s/Takipci %d', model, k), k, cacc, [560 + 220*(k-1), 60, 700 + 220*(k-1), 260]);
end
for k = 1:N
    su = sprintf('Takipci %d', k);
    if k == 1
        cizgi(model, 'Lider p/1', [su '/1']);  cizgi(model, 'Lider v/1', [su '/2']);
        if cacc, cizgi(model, 'Lider a0/1', [su '/3']);  cizgi(model, 'Lider ivme/1', [su '/4']); end
    else
        on = sprintf('Takipci %d', k - 1);
        cizgi(model, [on '/1'], [su '/1']);  cizgi(model, [on '/2'], [su '/2']);
        if cacc, cizgi(model, [on '/3'], [su '/3']);  cizgi(model, [on '/4'], [su '/4']); end
    end
    if cacc, cizgi(model, 'V2V gecikmesi/1', [su '/5']); end
end

%% Kayıt (Mux, Scope, To Workspace)
% Takipçi çıkışları: 1 p, 2 v, 3 a, [4 u], d, e
jd = 4 + cacc;  je = 5 + cacc;
kayit = {'Mux v', 4, 'v_log', 'Hizlar',          60
         'Mux a', 4, 'a_log', 'Ivmeler',         180
         'Mux d', 3, 'd_log', 'Mesafeler',       300
         'Mux e', 3, 'e_log', 'Mesafe hatalari', 420};
for r = 1:size(kayit, 1)
    [mx, n, de, sc, y] = kayit{r, :};
    blk(model, 'built-in/Mux', mx, [1300 y 1305 y+80], 'Inputs', num2str(n));
    blk(model, 'built-in/ToWorkspace', de, [1360 y 1420 y+30], ...
        'VariableName', de, 'SaveFormat', 'Array', 'SampleTime', '-1', 'MaxDataPoints', 'inf');
    blk(model, 'built-in/Scope', sc, [1360 y+45 1390 y+75]);
    cizgi(model, [mx '/1'], [de '/1']);
    cizgi(model, [mx '/1'], [sc '/1']);
end
cizgi(model, 'Lider v/1', 'Mux v/1');
cizgi(model, 'Lider a0/1', 'Mux a/1');
for k = 1:N
    su = sprintf('Takipci %d', k);
    cizgi(model, [su '/2'], sprintf('Mux v/%d', k + 1));
    cizgi(model, [su '/3'], sprintf('Mux a/%d', k + 1));
    cizgi(model, sprintf('%s/%d', su, jd), sprintf('Mux d/%d', k));
    cizgi(model, sprintf('%s/%d', su, je), sprintf('Mux e/%d', k));
end
if cacc
    blk(model, 'built-in/ToWorkspace', 'tauc_log', [200 380 260 410], 'VariableName', 'tauc_log', ...
        'SaveFormat', 'Array', 'SampleTime', '-1', 'MaxDataPoints', 'inf');
    cizgi(model, 'V2V gecikmesi/1', 'tauc_log/1');
end

save_system(model, fullfile(klasor, [model '.slx']));
fprintf('%s kuruldu: %s\n', model, fullfile(klasor, [model '.slx']));
end

function takipci_olustur(ts, k, cacc, konum)
add_block('built-in/Subsystem', ts, 'Position', konum);
girisler = {'p_onceki', 'v_onceki'};
if cacc, girisler = [girisler, {'a_onceki', 'u_onceki', 'tauc'}]; end
for j = 1:numel(girisler)
    blk(ts, 'built-in/Inport', girisler{j}, [20 30+60*(j-1) 50 44+60*(j-1)], 'Port', num2str(j));
end
blk(ts, 'built-in/Sum',        'd hesabi',  [120 20 140 80],   'Inputs', '+--');
blk(ts, 'built-in/Constant',   'L',         [60 400 90 420],   'Value', 'L');
blk(ts, 'built-in/Constant',   'd0',        [60 440 90 460],   'Value', 'd0');
blk(ts, 'built-in/Gain',       'h',         [120 480 150 500], 'Gain', 'h');
blk(ts, 'built-in/Sum',        'e hesabi',  [190 20 210 80],   'Inputs', '+--');
blk(ts, 'built-in/Gain',       'Kp',        [240 35 270 65],   'Gain', 'Kp');
blk(ts, 'built-in/Sum',        'dv hesabi', [190 100 210 140], 'Inputs', '+-');
blk(ts, 'built-in/Gain',       'Kd',        [240 105 270 135], 'Gain', 'Kd');
if cacc
    blk(ts, 'built-in/Gain', 'a secimi',   [120 160 160 190], 'Gain', '1 - ff_u');
    blk(ts, 'built-in/Gain', 'u secimi',   [120 220 160 250], 'Gain', 'ff_u');
    blk(ts, 'built-in/Sum',  'V2V mesaji', [190 180 210 240], 'Inputs', '++');
    alici_olustur([ts '/V2V alici'], [230 190 290 250]);
    blk(ts, 'built-in/Gain', 'Kf',         [310 205 340 235], 'Gain', 'Kf');
    blk(ts, 'built-in/Sum',  'u hesabi',   [370 60 390 140],  'Inputs', '+++');
else
    blk(ts, 'built-in/Sum',  'u hesabi',   [370 60 390 140],  'Inputs', '++');
end
blk(ts, 'built-in/Saturate',   'Ivme siniri',      [420 85 450 115],  'LowerLimit', 'u_min', 'UpperLimit', 'u_max');
blk(ts, 'built-in/Sum',        'aktuator',         [480 90 500 110],  'Inputs', '+-');
blk(ts, 'built-in/Gain',       'Aktuator kazanci', [520 85 550 115],  'Gain', '1/tau');
blk(ts, 'built-in/Integrator', 'a',                [570 85 600 115],  'InitialCondition', '0');
blk(ts, 'built-in/Integrator', 'v',                [630 85 660 115],  'InitialCondition', 'v0');
blk(ts, 'built-in/Integrator', 'p',                [690 85 720 115],  'InitialCondition', sprintf('p0(%d)', k));
cikislar = {'p cikis', 'v cikis', 'a cikis'};
if cacc, cikislar{end+1} = 'u cikis'; end
cikislar = [cikislar, {'d cikis', 'e cikis'}];
for j = 1:numel(cikislar)
    blk(ts, 'built-in/Outport', cikislar{j}, [780 30+50*(j-1) 810 44+50*(j-1)], 'Port', num2str(j));
end
cizgi(ts, 'p_onceki/1', 'd hesabi/1');  cizgi(ts, 'p/1', 'd hesabi/2');  cizgi(ts, 'L/1', 'd hesabi/3');
cizgi(ts, 'd hesabi/1', 'e hesabi/1');  cizgi(ts, 'd0/1', 'e hesabi/2');  cizgi(ts, 'h/1', 'e hesabi/3');
cizgi(ts, 'v/1', 'h/1');
cizgi(ts, 'e hesabi/1', 'Kp/1');
cizgi(ts, 'v_onceki/1', 'dv hesabi/1');  cizgi(ts, 'v/1', 'dv hesabi/2');
cizgi(ts, 'dv hesabi/1', 'Kd/1');
cizgi(ts, 'Kp/1', 'u hesabi/1');  cizgi(ts, 'Kd/1', 'u hesabi/2');
if cacc
    cizgi(ts, 'a_onceki/1', 'a secimi/1');  cizgi(ts, 'u_onceki/1', 'u secimi/1');
    cizgi(ts, 'a secimi/1', 'V2V mesaji/1');  cizgi(ts, 'u secimi/1', 'V2V mesaji/2');
    cizgi(ts, 'V2V mesaji/1', 'V2V alici/1');  cizgi(ts, 'tauc/1', 'V2V alici/2');
    cizgi(ts, 'V2V alici/1', 'Kf/1');  cizgi(ts, 'Kf/1', 'u hesabi/3');
end
cizgi(ts, 'u hesabi/1', 'Ivme siniri/1');
cizgi(ts, 'Ivme siniri/1', 'aktuator/1');  cizgi(ts, 'a/1', 'aktuator/2');
cizgi(ts, 'aktuator/1', 'Aktuator kazanci/1');  cizgi(ts, 'Aktuator kazanci/1', 'a/1');
cizgi(ts, 'a/1', 'v/1');  cizgi(ts, 'v/1', 'p/1');
cizgi(ts, 'p/1', 'p cikis/1');  cizgi(ts, 'v/1', 'v cikis/1');  cizgi(ts, 'a/1', 'a cikis/1');
if cacc, cizgi(ts, 'Ivme siniri/1', 'u cikis/1'); end
cizgi(ts, 'd hesabi/1', 'd cikis/1');  cizgi(ts, 'e hesabi/1', 'e cikis/1');
end

function alici_olustur(al, konum)
% V2V alıcı: sigma(t) = max(t - tauc(t), sigma_önceki), etkin gecikme t - sigma(t)
add_block('built-in/Subsystem', al, 'Position', konum);
blk(al, 'built-in/Inport',  'mesaj', [20 40 50 54]);
blk(al, 'built-in/Inport',  'tauc',  [20 120 50 134], 'Port', '2');
blk(al, 'built-in/Clock',   't',     [20 190 50 210]);
blk(al, 'built-in/Sum',     'gonderim zamani', [100 160 120 200], 'Inputs', '+-');
blk(al, 'built-in/MinMax',  'sigma', [160 170 190 210], 'Function', 'max', 'Inputs', '2');
blk(al, 'built-in/Memory',  'sigma bellek', [160 240 190 270], 'InitialCondition', '-Inf', 'Orientation', 'left');
blk(al, 'built-in/Sum',     'mesaj yasi', [240 180 260 220], 'Inputs', '+-');
blk(al, 'built-in/Gain',    'kural secimi', [290 180 330 210], 'Gain', 'en_yeni_mesaj');
blk(al, 'built-in/Gain',    'kuralsiz secimi', [290 110 330 140], 'Gain', '1 - en_yeni_mesaj');
blk(al, 'built-in/Sum',     'etkin gecikme', [360 140 380 180], 'Inputs', '++');
blk(al, 'simulink/Continuous/Variable Time Delay', 'V2V gecikme', [420 40 480 100], ...
    'MaximumDelay', 'tauc_max', 'MaximumPoints', 'ceil(2*tauc_max/dt) + 100', 'InitialOutput', '0');
blk(al, 'built-in/Outport', 'gecikmeli mesaj', [530 63 560 77]);
cizgi(al, 'mesaj/1', 'V2V gecikme/1');
cizgi(al, 't/1', 'gonderim zamani/1');  cizgi(al, 'tauc/1', 'gonderim zamani/2');
cizgi(al, 'gonderim zamani/1', 'sigma/1');  cizgi(al, 'sigma bellek/1', 'sigma/2');
cizgi(al, 'sigma/1', 'sigma bellek/1');
cizgi(al, 't/1', 'mesaj yasi/1');  cizgi(al, 'sigma/1', 'mesaj yasi/2');
cizgi(al, 'mesaj yasi/1', 'kural secimi/1');  cizgi(al, 'tauc/1', 'kuralsiz secimi/1');
cizgi(al, 'kural secimi/1', 'etkin gecikme/1');  cizgi(al, 'kuralsiz secimi/1', 'etkin gecikme/2');
cizgi(al, 'etkin gecikme/1', 'V2V gecikme/2');
cizgi(al, 'V2V gecikme/1', 'gecikmeli mesaj/1');
end

function blk(sys, kaynak, ad, konum, varargin)
add_block(kaynak, [sys '/' ad], 'Position', konum, varargin{:});
end

function cizgi(sys, a, b)
add_line(sys, a, b, 'autorouting', 'smart');
end

function kapat_model(model)
if bdIsLoaded(model), close_system(model, 0); end
end
