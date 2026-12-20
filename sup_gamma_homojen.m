function g = sup_gamma_homojen(p, h, tauc)
%SUP_GAMMA_HOMOJEN  sup_w |Gamma(jw)|, 1e-3..1e2 rad/s arasında 5000 logaritmik nokta (rapor 2.3).
% h veya tauc vektör olabilir (aynı boyutta ya da biri skaler); g aynı boyutta döner.
w = logspace(-3, 2, 5000);
[H, TC] = deal(h, tauc);
if isscalar(H), H = H*ones(size(TC)); end
if isscalar(TC), TC = TC*ones(size(H)); end
g = zeros(size(H));
for k = 1:numel(H)
    g(k) = max(abs(gamma_homojen(p, H(k), TC(k), w)));
end
end
