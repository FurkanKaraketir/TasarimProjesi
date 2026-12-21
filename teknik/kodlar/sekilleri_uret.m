function sekilleri_uret(secim)
%SEKILLERI_URET  Notlarda ve raporda kullanılan şekilleri yeniden üretir.
% Yönetim betiklerini varsayılan parametrelerle çalıştırır ve açılan her
% şekli teknik/sekiller/ altına PNG olarak kaydeder.
% Kullanım (teknik/kodlar içinde):  sekilleri_uret
%   Yalnızca bazı betikler:  sekilleri_uret({'CACC_rapor_harita', 'rapor_diyagramlari'})
% Şekiller, bilgisayar koyu temada olsa da her zaman açık temayla üretilir.
% Gerekenler: Simulink (ACC, CACC). Çok öncül betikleri, CACC_rapor_harita ve
% rapor_diyagramlari yalnızca MATLAB ister.

kok   = fileparts(mfilename('fullpath'));
hedef = fullfile(kok, '..', 'sekiller');
if ~exist(hedef, 'dir'), mkdir(hedef); end

isler = {
    % klasör        betik                  ön komut                          şekil dosya adları (açılış sırasıyla)
    'ACC',          'ACC_yonetim',         '',                               {'acc_konvoy'}
    'CACC',         'CACC_yonetim',        '',                               {'cacc_konvoy', 'gecikme_headway_haritasi'}
    'CACC',         'CACC_rapor_sekli',    '',                               {'rapor_mesafe_hatasi'}
    'CACC_Coklu',   'CACC_coklu_yonetim',  '',                               {'coklu_oncul'}
    'CACC_Coklu',   'CACC_coklu_olay',     'senaryo = ''arac_cikisi'';',     {'olay_arac_cikisi'}
    'CACC_Coklu',   'CACC_coklu_olay',     'senaryo = ''lider_ani_fren'';',  {'olay_lider_ani_fren'}
    'CACC',         'CACC_rapor_harita',   '',                               {'rapor_gecikme_headway'}
    'CACC',         'CACC_rapor_simulink', '',                               {}   % PNG'yi kendisi yazar (Simulink print)
    '.',            'rapor_diyagramlari',  '',                               {'rapor_akis_semasi', 'rapor_blok_diyagrami', 'rapor_es_simulasyon'}
    'Gecikme',      'gecikme_sekilleri',   '',                               {'rapor_gecikme_asamaA', 'rapor_gecikme_zaman', 'rapor_gecikme_S3', 'rapor_gecikme_asamaB', 'rapor_gecikme_sinir', 'rapor_gecikme_suzgec', 'rapor_kazanc_taramasi', 'rapor_gecikme_harita_sim', 'rapor_gecikme_degisken_sinir', 'rapor_gecikme_kontrol'}
    'Gecikme',      'iletisim_sekilleri',  '',                               {'rapor_iletisim_h06_sinir', 'rapor_iletisim_sicrama', 'rapor_iletisim_acc_dusus', 'iletisim_h_rampa', 'rapor_iletisim_kesinti'}
};
if nargin > 0 && ~isempty(secim)
    isler = isler(ismember(isler(:, 2), cellstr(secim)), :);
end

tema_geri = acik_tema(); %#ok<NASGU>  % fonksiyon bitince (hata olsa da) eski tema döner
for k = 1:size(isler, 1)
    calistir(fullfile(kok, isler{k, 1}), isler{k, 2}, isler{k, 3}, isler{k, 4}, hedef);
end
fprintf('Şekiller kaydedildi: %s\n', hedef);
end

function geri = acik_tema()
% Şekil temasını yalnız bu MATLAB oturumu için açık yapar; geri silinince eski ayar döner.
tema = settings().matlab.appearance.figure.GraphicsTheme;
if hasTemporaryValue(tema)
    eski = tema.TemporaryValue;
    geri = onCleanup(@() set_tema(tema, eski));
else
    geri = onCleanup(@() clearTemporaryValue(tema));
end
set_tema(tema, "light");
end

function set_tema(tema, deger)
tema.TemporaryValue = deger;
end

function calistir(klasor, betik, on_komut, adlar, hedef)
eski = cd(klasor);
geri = onCleanup(@() cd(eski));
close all force
evalin('base', 'clear');
if ~isempty(on_komut), evalin('base', on_komut); end
evalin('base', betik);          % betikler base çalışma alanında koşar (içlerinde clear var)

sekiller = findall(groot, 'Type', 'figure');
if isempty(sekiller), return; end      % PNG'yi kendisi yazan betikler (CACC_rapor_simulink)
[~, sira] = sort([sekiller.Number]);
sekiller  = sekiller(sira);
for i = 1:numel(sekiller)
    if i <= numel(adlar)
        ad = adlar{i};
    else
        ad = sprintf('%s_%d', adlar{end}, i);
    end
    cozunurluk = 130;
    if startsWith(ad, 'rapor_'), cozunurluk = 300; end   % Word raporu için baskı kalitesi
    exportgraphics(sekiller(i), fullfile(hedef, [ad '.png']), 'Resolution', cozunurluk);
    fprintf('  %s.png  <- %s\n', ad, sekiller(i).Name);
end
close all force
end
