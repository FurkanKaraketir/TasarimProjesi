function [hmin, hmax] = h_sinirlari(p, tauc, h_iz)
%H_SINIRLARI  Analitik string-stable headway aralığı (Denk. 9, sup|Gamma| <= 1 + 1e-6).
% hmin: h_iz içinde string-stable en küçük h; hmax: bir üst sınır varsa en büyük
% stable h, yoksa NaN. Hiç stable h yoksa ikisi de NaN.
if nargin < 3, h_iz = 0.05:0.005:2.5; end
kararli = sup_gamma_homojen(p, h_iz, tauc) <= 1 + 1e-6;
hmin = NaN;  hmax = NaN;
if any(kararli)
    hmin = h_iz(find(kararli, 1));
    if ~kararli(end), hmax = h_iz(find(kararli, 1, 'last')); end
end
end
