function ok = sonuc_guncel(dosya_adi, gerekli_degisken, kazanca_bagli)
%SONUC_GUNCEL  sonuclar/ altındaki MAT dosyası var, beklenen değişkeni içeriyor ve
% ../kazanclar.m'deki kazançlarla ve konvoy_parametreleri.m'deki ivme sınırlarıyla üretilmiş mi. Kazanç kaydı (değişken 'kazanc') olmayan
% kazanca bağlı dosya eski sayılır. kazanca_bagli = false ise (kazanç taraması) aranmaz.
if nargin < 3, kazanca_bagli = true; end
dosya = fullfile(fileparts(mfilename('fullpath')), 'sonuclar', dosya_adi);
ok = isfile(dosya) && ~isempty(whos('-file', dosya, gerekli_degisken));
if ok && kazanca_bagli
    if isempty(whos('-file', dosya, 'kazanc'))
        ok = false;
    else
        R = load(dosya, 'kazanc');  k = kazanclar();
        ok = abs(R.kazanc.Kp - k.Kp) + abs(R.kazanc.Kd - k.Kd) + abs(R.kazanc.Kf - k.Kf) < 1e-9;
    end
    if ok && ~isempty(whos('-file', dosya, 'p'))          % ivme sınırları değişti mi
        R = load(dosya, 'p');  q = konvoy_parametreleri();
        ok = R.p.u_min == q.u_min && R.p.u_max == q.u_max;
    end
    if ~ok, fprintf('%s güncel kazanç ve sınırlarla üretilmemiş; yeniden koşuluyor.\n', dosya_adi); end
end
end
