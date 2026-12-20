function ham = ham_komut(o, p)
%HAM_KOMUT  Sınırlayıcıdan önceki kontrol komutu u_ham (m/s^2), takipçi başına bir sütun.
% coklu_olay_sim yalnızca sınırlanmış komutu (u_log) kaydeder; burada kayıtlardan yeniden kurulur:
%   u_ham,i = Kp*e_i + Kd*(v_{i-1} - v_i) + Kf*u_{i-1}(sigma(t)),  sigma(t) = t - mesajın yaşı
% Yalnızca öncülü dinleyen, süzgeçsiz ve bütün alıcılarda aynı gecikmeli koşular içindir.
t = o.tout;  sigma = t - o.tauc_etkin_log;
ff = zeros(numel(t), p.N);
if p.ka(1) ~= 0
    ff = interp1(t, o.u_log(:, 1:p.N), max(sigma, 0));
    ff(sigma <= 0 & o.tauc_etkin_log > 0, :) = 0;       % henüz mesaj yok: seyir hâli
end
ham = p.Kp*o.e_log(:, 1:p.N) + p.kv(1)*(o.v_log(:, 1:p.N) - o.v_log(:, 2:p.N + 1)) + p.ka(1)*ff;
end
