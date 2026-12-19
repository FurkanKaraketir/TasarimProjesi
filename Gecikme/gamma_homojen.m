function G = gamma_homojen(p, h, tauc, w)
%GAMMA_HOMOJEN  Homojen konvoyda Gamma(jw) = V_i/V_{i-1} (rapor Denk. 7), u mesajı.
% p: tau, Kp, kv (= Kd), ka (= Kf); isteğe bağlı ff_filtre (tau_f, s) Aşama C süzgeci.
s = 1j*w;
ff = p.ka*(p.tau*s + 1).*s.^2.*exp(-tauc*s);
if isfield(p, 'ff_filtre') && p.ff_filtre > 0, ff = ff ./ (p.ff_filtre*s + 1); end
G = (ff + p.kv*s + p.Kp) ./ (p.tau*s.^3 + s.^2 + (p.kv + p.Kp*h)*s + p.Kp);
end
