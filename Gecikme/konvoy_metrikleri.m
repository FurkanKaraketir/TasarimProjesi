function m = konvoy_metrikleri(o, p, s)
%KONVOY_METRIKLERI  Rapor Tablo 5 ölçütleri. Sütun 1 = lider, 2..N+1 = takipçiler.
t = o.tout;  v = o.v_log;  a = o.a_log;  u = o.u_log;  e = o.e_log;  d = o.d_log;
dv = v(:, 1:end-1) - v(:, 2:end);
af = a(:, 2:end);  uf = u(:, 2:end);
j = (uf - af)/p.tau;                                   % Denk. 15
j(v(:, 2:end) <= 1e-6 & uf <= 0) = 0;                  % durmuş araç
pay = @(x) x(2:end) ./ max(x(1:end-1), 1e-6);
m.RMSE_e_top  = sum(sqrt(mean(e.^2)));
m.max_e       = max(abs(e), [], 'all');
m.RMSE_dv_top = sum(sqrt(mean(dv.^2)));
m.max_dv      = max(abs(dv), [], 'all');
m.max_a       = max(abs(af), [], 'all');
m.max_jerk    = max(abs(j), [], 'all');
son = t >= t(end) - 5;
m.ss_e        = max(abs(mean(e(son, :))));
i_son = find(any(abs(e) >= 0.1, 2), 1, 'last');
if isempty(i_son), m.t_yerlesme = 0;
elseif i_son == numel(t), m.t_yerlesme = NaN;          % yerleşmedi
else, m.t_yerlesme = max(t(i_son + 1) - s.t_son, 0);
end
m.min_d       = min(d, [], 'all');
m.carpisma    = m.min_d <= 0;
m.marj_ihlali = m.min_d < p.d0;
m.a_oran_max  = max(pay(max(abs(a))));
m.e_oran_max  = max(pay(max(abs(e))));
m.enerji_oran_max = max(pay(sqrt(sum(e.^2))));
m.doyma = any(uf >= p.u_max - 1e-9 | uf <= p.u_min + 1e-9, 'all');
end
