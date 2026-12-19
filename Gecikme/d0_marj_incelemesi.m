%% S4'TE DURMA MESAFESİ (d0) MARJ İHLALİNİN İNCELENMESİ
% Sınıra yakın S5 koşularında (küçük h) dur-kalkta en küçük boşluk d0 = 2 m'nin altına
% iniyordu. Bu betik, S4'te en küçük boşluğun ne zaman, hangi takipçide, hangi hızda
% oluştuğunu ve h ile gecikmeye nasıl bağlı olduğunu çıkarır.
% Durma anında istenen boşluk d_des = d0 + h*0 = d0 olduğu için, araç dururken mesafe
% hatası negatifse (araç fazla yaklaşmışsa) boşluk d0'ın altına iner.
% Kullanım (teknik/kodlar/Gecikme içinde):  d0_marj_incelemesi

clear; clc;
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, '..'), fullfile(kok, '..', 'CACC_Coklu'));
p = konvoy_parametreleri();
S = konvoy_senaryolari();  s4 = S(strcmp({S.ad}, 'S4'));
dt = 0.01;
h_iz = [0.2 0.24 0.3 0.4 0.5 0.6 0.8];
tc_iz = [0 0.1 0.2];

tablo = table();
for tc = tc_iz
    for h = h_iz
        o = konvoy_kostur(p, h, s4, struct('tauc', tc), dt);
        [dmin_k, i_k] = min(o.d_log);                    % her takipçinin en küçük boşluğu
        [dmin, arac] = min(dmin_k);  i = i_k(arac);
        v_an = o.v_log(i, arac + 1);  e_an = o.e_log(i, arac);
        % durma anındaki (v < 0.05 m/s) en negatif mesafe hatası
        durdu = o.v_log(:, 2:end) < 0.05;
        e_dur = o.e_log;  e_dur(~durdu) = NaN;
        tablo = [tablo; table(1e3*tc, h, dmin, arac, o.tout(i), v_an, e_an, min(e_dur, [], 'all'), ...
            dmin < p.d0, 'VariableNames', {'tauc_ms', 'h_s', 'min_d', 'takipci', 't_s', 'v_takipci', ...
            'e_o_an', 'en_negatif_e_dururken', 'd0_ihlali'})]; %#ok<AGROW>
    end
end
k = kazanclar();
fprintf('=== S4, Kp = %.1f, Kd = %.1f, Kf = %.1f: en küçük boşluk ===\n', k.Kp, k.Kd, k.Kf);
disp(tablo);
h_guvenli = NaN(size(tc_iz));
for j = 1:numel(tc_iz)
    t = tablo(tablo.tauc_ms == 1e3*tc_iz(j), :);
    ok = ~t.d0_ihlali;
    % ihlalsiz en küçük h (bu ızgarada, üstündeki her h de ihlalsizse)
    for i = 1:numel(ok)
        if all(ok(i:end)), h_guvenli(j) = t.h_s(i); break; end
    end
end
fprintf('d0 ihlali olmayan en küçük h (ızgarada): %s s (tauc = %s ms)\n', mat2str(h_guvenli), mat2str(1e3*tc_iz));
writetable(tablo, fullfile(kok, 'sonuclar', 'd0_marj_incelemesi.csv'));
kazanc = k;
save(fullfile(kok, 'sonuclar', 'd0_marj_incelemesi.mat'), 'kazanc', 'tablo', 'h_guvenli', 'h_iz', 'tc_iz');
