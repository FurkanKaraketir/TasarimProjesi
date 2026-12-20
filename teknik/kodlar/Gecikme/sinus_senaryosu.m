function s = sinus_senaryosu(w, T, dt)
%SINUS_SENARYOSU  S3: lider hızı v0(t) = 20 + sin(w t), istenen ivme w cos(w t).
t = (0:dt:T)';
s.ad = sprintf('S3_w%.1f', w);  s.aciklama = '';  s.v0 = 20;  s.T = T;  s.t_son = T;
s.profil = [t, w*cos(w*t)];
end
