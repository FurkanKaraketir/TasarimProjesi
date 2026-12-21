function tb = sicrama_tablosu(T, tutma, oran, D, tohum, taban, tepe)
%SICRAMA_TABLOSU  Ara ara yükselen V2V gecikmesi: coklu_olay_sim için ol.tauc_tablo.
% Gecikme 'taban' (s) değerindedir; ara ara D saniye boyunca 'tepe' değerine sıçrar.
% Sıçramalar arasındaki süre üsteldir; uzun vadede zamanın 'oran' kadarı tepede geçer.
% oran = 0 sabit taban, oran = 1 sabit tepe verir. Satır j, j. tutma aralığıdır.
% Kullanım: tb = sicrama_tablosu(200, 0.1, 0.3, 5, 1);   % 100 ms, %30 zaman 5 s'lik 300 ms
if nargin < 6, taban = 0.1; end
if nargin < 7, tepe = 0.3; end
n = ceil(T/tutma) + 2;
if oran <= 0, tb = taban*ones(n, 1); return; end
if oran >= 1, tb = tepe*ones(n, 1); return; end
akis = RandStream('twister', 'Seed', tohum);
tb = taban*ones(n, 1);
bosluk = D*(1 - oran)/oran;                 % iki sıçrama arasındaki ortalama süre (s)
L = round(D/tutma);  j = 1;
while j <= n
    j = j + max(1, round(-bosluk*log(rand(akis))/tutma));
    tb(j:min(n, j + L - 1)) = tepe;
    j = j + L;
end
end
