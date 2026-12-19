function oran = s3_genlik_orani(o, w, T)
%S3_GENLIK_ORANI  S3'te son tam periyot(lar)daki hız genlik oranları |V_i|/|V_{i-1}|, i = 1..N.
Tp = 2*pi/w;
pencere = o.tout >= T - Tp*ceil(30/Tp);
v = o.v_log(pencere, :);
gen = (max(v) - min(v))/2;
oran = gen(2:end) ./ gen(1:end-1);
end
