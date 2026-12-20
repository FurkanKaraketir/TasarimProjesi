%% CACC RAPOR SIMULINK ŞEKLİ - araçlar yan yana alt sistem olarak
% CACC_konvoy.slx modelinin üst seviyesini rapor için çizer: lider ve üç
% takipçi soldan sağa birer alt sistemdir. Orijinal model değiştirilmez;
% geçici bir kopya açılır, blok ve port adları İngilizceye çevrilir,
% scope / mux / to-workspace kayıt blokları çıkarılır, şekil Simulink'in
% kendi çıktısı (print -s) olarak kaydedilir ve kopya silinir.
% Çıktı: ../../sekiller/rapor_simulink_konvoy.png (sekilleri_uret de çağırır).

kok_sim   = fileparts(mfilename('fullpath'));
hedef_png = fullfile(kok_sim, '..', '..', 'sekiller', 'rapor_simulink_konvoy.png');
gecici    = fullfile(tempdir, 'CACC_platoon_fig.slx');
md        = 'CACC_platoon_fig';

if bdIsLoaded(md), close_system(md, 0); end
load_system(fullfile(kok_sim, 'CACC_konvoy.slx'));
save_system('CACC_konvoy', gecici);           % bellekteki model artık kopyanın adını taşır
temizle = onCleanup(@() kopya_kapat(md, gecici));

%% Kayıt bloklarını ve tüm çizgileri kaldır
for tip = {'Scope', 'Mux', 'ToWorkspace'}
    b = find_system(md, 'SearchDepth', 1, 'BlockType', tip{1});
    for k = 1:numel(b), delete_block(b{k}); end
end
delete_line(find_system(md, 'SearchDepth', 1, 'FindAll', 'on', 'Type', 'line'));

%% Lider: aynı bloklarla bir alt sistem (çıkışlar p, v, a, u; tau*a0' + a0 = u0)
% Şekil lider gecikmeli hâli gösterir (lider_lag = 1); seçim kazançları çizilmez.
add_block('built-in/Subsystem', [md '/Leader (vehicle 0)']);
ld = [md '/Leader (vehicle 0)'];
add_block([md '/Lider ivme'], [ld '/Leader profile u0 = a0,ref(t)'], 'Position', [40 95 140 125]);
add_block([md '/Lider aktuator'], [ld '/actuator'], 'Position', [180 100 200 120]);
add_block([md '/Lider aktuator kazanci'], [ld '/1//tau'], 'Position', [225 95 255 125]);
add_block([md '/Lider a'], [ld '/a0'], 'Position', [280 95 310 125]);
add_block([md '/Lider v'], [ld '/v0'], 'Position', [340 95 370 125]);
add_block([md '/Lider p'], [ld '/p0'], 'Position', [400 95 430 125]);
cikis = {'p', 'v', 'a', 'u'};
for k = 1:4
    add_block('built-in/Outport', [ld '/' cikis{k}], 'Position', [500 30+50*k 530 44+50*k]);
end
add_line(ld, 'Leader profile u0 = a0,ref(t)/1', 'actuator/1');
add_line(ld, 'actuator/1', '1//tau/1');
add_line(ld, '1//tau/1', 'a0/1');
add_line(ld, 'a0/1', 'actuator/2', 'autorouting', 'smart');
add_line(ld, 'a0/1', 'v0/1');
add_line(ld, 'v0/1', 'p0/1');
add_line(ld, 'p0/1', 'p/1',  'autorouting', 'smart');
add_line(ld, 'v0/1', 'v/1',  'autorouting', 'smart');
add_line(ld, 'a0/1', 'a/1',  'autorouting', 'smart');
add_line(ld, 'Leader profile u0 = a0,ref(t)/1', 'u/1', 'autorouting', 'smart');
for b = {'Lider ivme', 'Lider v', 'Lider p', 'Lider aktuator', 'Lider aktuator kazanci', 'Lider a', ...
         'Lider gecikmeli secimi', 'Lider dogrudan secimi', 'Lider a0'}
    delete_block([md '/' b{1}]);
end

%% Takipçiler: İngilizce adlar ve yan yana yerleşim
giris_ad = {'p_onceki', 'p(i−1)'; 'v_onceki', 'v(i−1)'; 'a_onceki', 'a(i−1)'; ...
            'u_onceki', 'u(i−1) V2V'; 'tauc', 'τc'};
cikis_ad = {'p cikis', 'p(i)'; 'v cikis', 'v(i)'; 'a cikis', 'a(i)'; 'u cikis', 'u(i) V2V'; ...
            'd cikis', 'd(i)'; 'e cikis', 'e(i)'};
gen = 120; yuk = 190; aralik = 85; x0 = 60; y0 = 60;
set_param(ld, 'Position', [x0, y0+20, x0+gen, y0+yuk-20]);
for k = 1:3
    eski = sprintf('%s/Takipci %d', md, k);
    yeni = sprintf('Follower %d', k);
    set_param(eski, 'Name', yeni);
    ad = [md '/' yeni];
    for j = 1:size(giris_ad, 1), set_param([ad '/' giris_ad{j, 1}], 'Name', giris_ad{j, 2}); end
    for j = 1:size(cikis_ad, 1), set_param([ad '/' cikis_ad{j, 1}], 'Name', cikis_ad{j, 2}); end
    x = x0 + k*(gen + aralik);
    set_param(ad, 'Position', [x, y0, x+gen, y0+yuk]);
end
gc = [md '/V2V gecikmesi'];
set_param(gc, 'Name', 'V2V delay profile τc(t)');
gc = [md '/V2V delay profile τc(t)'];
set_param(gc, 'Position', [x0, y0+yuk+45, x0+gen, y0+yuk+75]);

% okunabilirlik: Word'de sayfa genişliğine küçültüleceği için büyük yazı
for b = [{ld}, arrayfun(@(k) sprintf('%s/Follower %d', md, k), 1:3, 'UniformOutput', false), {gc}]
    set_param(b{1}, 'FontSize', 15);
end
for b = [{ld}, arrayfun(@(k) sprintf('%s/Follower %d', md, k), 1:3, 'UniformOutput', false)]
    set_param(b{1}, 'ContentPreviewEnabled', 'off');   % iç önizleme port adlarıyla çakışıyor
end

%% Bağlantılar: araç i-1 -> araç i (p, v, a, u), gecikme profili -> her takipçi
onceki = 'Leader (vehicle 0)';
for k = 1:3
    su = sprintf('Follower %d', k);
    for j = 1:4
        add_line(md, sprintf('%s/%d', onceki, j), sprintf('%s/%d', su, j), 'autorouting', 'smart');
    end
    add_line(md, 'V2V delay profile τc(t)/1', sprintf('%s/5', su), 'autorouting', 'smart');
    onceki = su;
end

%% Kaydet
set_param(md, 'ZoomFactor', 'FitSystem');
print(['-s' md], '-dpng', '-r300', hedef_png);
clear temizle                                 % kopyayı kapat ve sil
fprintf('  rapor_simulink_konvoy.png  <- %s\n', 'CACC_konvoy.slx (üst seviye, kopya)');

function kopya_kapat(md, dosya)
if bdIsLoaded(md), close_system(md, 0); end
if isfile(dosya), delete(dosya); end
end
