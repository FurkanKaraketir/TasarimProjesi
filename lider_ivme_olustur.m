function lider_ivme = lider_ivme_olustur(profil, T_stop)
%LIDER_IVME_OLUSTUR  Lider ivme profilini [t a] tablosuna çevirir (From Workspace ve MATLAB kopyası için).
% profil: her satır [başlangıç(s) bitiş(s) ivme(m/s^2)]; aralık dışında ivme 0'dır.
% Her basamak aynı anda iki noktayla yazılır, böylece enterpolasyonlu okumada da basamak kalır.
% Örnek: lider_ivme_olustur([5 8 1; 12 14 -2], 40)
lider_ivme = [0 0];
for k = 1:size(profil, 1)
    t1 = profil(k, 1);  t2 = profil(k, 2);  a = profil(k, 3);
    lider_ivme = [lider_ivme; t1 0; t1 a; t2 a; t2 0]; %#ok<AGROW>
end
lider_ivme = [lider_ivme; T_stop 0];
end
