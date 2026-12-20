function G = gamma_homojen(p, h, tauc, w)
%GAMMA_HOMOJEN  Homojen konvoyda Gamma(jw) = V_i/V_{i-1} (rapor Denk. 7).
% p: tau, Kp, kv (= Kd), ka (= Kf); ka = 0 ACC'dir.
% İsteğe bağlı: ff_u (1 = u mesajı, varsayılan; 0 = ölçülen a mesajı),
% ff_filtre (tau_f, s) Aşama C süzgeci.
% V2V terimi: u mesajı -> Kf*(tau*s + 1)*s^2,  a mesajı -> Kf*s^2  (u = (tau*s + 1)*a)
s = 1j*w;
if isfield(p, 'ff_u') && p.ff_u == 0
    ff = p.ka*s.^2.*exp(-tauc*s);
else
    ff = p.ka*(p.tau*s + 1).*s.^2.*exp(-tauc*s);
end
if isfield(p, 'ff_filtre') && p.ff_filtre > 0, ff = ff ./ (p.ff_filtre*s + 1); end
G = (ff + p.kv*s + p.Kp) ./ (p.tau*s.^3 + s.^2 + (p.kv + p.Kp*h)*s + p.Kp);
end
