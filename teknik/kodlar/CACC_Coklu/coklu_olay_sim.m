function o = coklu_olay_sim(p, h, ol, lider_ivme, T_stop, dt)
% Olay eklenebilen çok araç dinleyen CACC modeli (RK4, sabit adım).
% Olay verilmezse coklu_sim.m ile aynı sonucu verir. Parametreler p için coklu_sim.m'e bak.
% Araç numaraları: 0 = lider, 1..N = takipçiler. Bütün ol alanları isteğe bağlıdır.
%
% Haberleşme
%   ol.tauc          sabit V2V gecikmesi (s); 0 veya en az dt
%   ol.tauc_rastgele [alt ust] (s): her ol.tutma saniyede yeniden çekilen rastgele gecikme
%   ol.tauc_tablo    hazır gecikme dizisi (s): satır j, j. tutma aralığı; tek sütun ya da alıcı
%                    başına sütun. Verilirse tauc_rastgele yerine kullanılır (ör. ani yükselmeler)
%   ol.arac_bazli    true: her alıcının gecikmesi ayrı, false: hepsi aynı
%   ol.f_mesaj       mesaj hızı (Hz); 0 = sürekli sinyal, kayıp ve kesinti için 0'dan büyük olmalı
%   ol.kayip         paket kayıp olasılığı (0-1), alıcı ve gönderici çifti başına bağımsız
%   ol.kesinti       [t1 t2; ...] (s): bu aralıkta gönderilen hiçbir paket ulaşmaz
%   ol.zaman_asimi   (s): bundan eski mesaj kullanılmaz, araç o terim için ACC'ye düşer
%                    (Inf = son gelen mesaj sonsuza kadar tutulur)
%   ol.h_kayip       zaman aşımında hedef time-headway (s); öncülün mesajı geçersizken aracın h'si
%                    ol.h_hiz (s/s) hızla buna çıkar, mesaj gelince aynı hızla h'ye iner
%                    (boş = h değişmez; h_hiz = Inf anında geçiş)
%   ol.en_yeni_mesaj true: değişken gecikmede alıcı yalnızca şimdiye kadar aldığı en yeni
%                    mesajı kullanır, gönderim zamanı sigma(t) hiç geri gitmez (rapor Denk. 13)
% Konvoy
%   ol.cikis         [arac t; ...]: araç t anında bir anda çıkar, arkası yeni öncülünü izler
%   ol.giris         struct(once, t, dv, oran): V2V'siz bir araç, 'once' takipçisinin önüne
%                    girer. Hızı öncülün hızı + dv; oran = öndeki boşluğun aralığa oranı
% Araç ve algılayıcı
%   ol.gurultu       [d_std v_std] (m, m/s): radar mesafe ve hız farkı gürültüsü
%   ol.gurultu_tutma gürültü örnekleme aralığı (s)
%   ol.ariza         [arac t tau_kat; ...]: t anından sonra aracın tau'su tau_kat katına çıkar
%   ol.ani_fren      [arac t1 t2 u; ...]: bu aralıkta aracın komutu u olur (kontrolör devre dışı)
%   ol.dur_korumasi  true: araçlar geri gitmez (v >= 0); durmuş araçta frenleme komutu ivme üretmez
%   ol.tohum         rastgele sayı tohumu
%
% Feedforward süzgeci (Ploeg et al. 2011 [13] yapısı)
%   p.ff_filtre      tau_f (s) > 0 ise V2V mesajı H(s) = 1/(tau_f*s + 1) ile süzülür. Süzgeç
%                    gönderende uygulanır; sabit gecikmede alıcıda uygulamakla aynıdır.
%
% Çıktılar coklu_sim ile aynı, ek olarak x_log, u_log (istenen ivme), tauc_log (alıcı 1'in
% çekilen gecikmesi), tauc_etkin_log (alıcı 1'in kullandığı mesajın yaşı t - sigma(t)),
% v2v_log (geçerli V2V mesaj oranı), h_log (araç başına o anki time-headway).
% Devre dışı araçların x, v, a, d, e değerleri NaN'dır. Araya giren araç son sütundadır.

ol = varsayilan(ol);
if ol.tauc > 0 && ol.tauc < dt, error('tauc 0 veya en az dt olmalı.'); end
if ~isempty(ol.tauc_rastgele) && min(ol.tauc_rastgele) < dt, error('Rastgele gecikmenin alt sınırı en az dt olmalı.'); end
if ol.f_mesaj == 0 && (ol.kayip > 0 || ~isempty(ol.kesinti))
    error('Paket kaybı ve kesinti için ol.f_mesaj > 0 olmalı.');
end
if ~isempty(ol.giris) && ol.giris.oran <= 0, error('ol.giris.oran 0 ile 1 arasında olmalı.'); end

lider_lag = isfield(p, 'lider_lag') && p.lider_lag;
tau_f = 0;  if isfield(p, 'ff_filtre'), tau_f = p.ff_filtre; end
filtreli = tau_f > 0;
N = p.N;  M = numel(p.kv);
giren_var = ~isempty(ol.giris);
nv = N + 1 + giren_var;                     % toplam araç sayısı
t = (0:dt:T_stop)';  n = numel(t);
d_ss = p.d0 + h*p.v0;
h_kayip = h;  if ~isempty(ol.h_kayip), h_kayip = ol.h_kayip; end

x = zeros((3 + filtreli)*nv, 1);            % [p; v; a; (z)], 1 = lider; z = süzülmüş mesaj
x(1:N + 1) = -(0:N)' * (d_ss + p.L);
x(nv + 1:nv + N + 1) = p.v0;
i_v = nv;  i_a = 2*nv;

akis = RandStream('twister', 'Seed', ol.tohum);

% Rastgele gecikme tablosu (alıcı başına)
tab_tauc = [];
if ~isempty(ol.tauc_tablo)
    tab_tauc = ol.tauc_tablo;
    if size(tab_tauc, 2) == 1, tab_tauc = repmat(tab_tauc, 1, nv); end
    if size(tab_tauc, 1) < ceil(T_stop/ol.tutma) + 2, error('tauc_tablo koşu süresini kapsamıyor.'); end
    if min(tab_tauc, [], 'all') < dt, error('Gecikme tablosunun alt sınırı en az dt olmalı.'); end
elseif ~isempty(ol.tauc_rastgele)
    n_t = ceil(T_stop/ol.tutma) + 2;
    tab_tauc = ol.tauc_rastgele(1) + diff(ol.tauc_rastgele)*rand(akis, n_t, nv);
    if ~ol.arac_bazli, tab_tauc = repmat(tab_tauc(:, 1), 1, nv); end
end
% En yeni mesaj kuralı: j. tutma aralığından önce ulaşılmış en geç gönderim zamanı.
% Bir aralık içinde t - tauc artan olduğundan önceki aralıkların en büyüğü sonlarında oluşur.
tab_onceki = [];
if ol.en_yeni_mesaj && ~isempty(tab_tauc)
    son = (1:size(tab_tauc, 1))'*ol.tutma - tab_tauc;
    tab_onceki = [-Inf(1, nv); cummax(son(1:end - 1, :), 1)];
end

% Paket kayıp tablosu (paket, alıcı, gönderici)
paketli = ol.f_mesaj > 0;
if paketli
    n_p = ceil(T_stop*ol.f_mesaj) + 2;
    tab_kayip = rand(akis, n_p, nv, nv) < ol.kayip;
    for r = 1:size(ol.kesinti, 1)
        t_p = (0:n_p - 1)/ol.f_mesaj;
        tab_kayip(t_p >= ol.kesinti(r, 1) & t_p < ol.kesinti(r, 2), :, :) = true;
    end
end

% Radar gürültü tablosu (örnek, araç)
tab_gd = zeros(1, nv);  tab_gv = zeros(1, nv);
if any(ol.gurultu ~= 0)
    n_g = ceil(T_stop/ol.gurultu_tutma) + 2;
    tab_gd = ol.gurultu(1)*randn(akis, n_g, nv);
    tab_gv = ol.gurultu(2)*randn(akis, n_g, nv);
end

hV = zeros(n, nv);  hU = zeros(n, nv);
z_simdi = zeros(nv, 1);
o.tout = t;
o.x_log = NaN(n, nv);  o.v_log = NaN(n, nv);  o.a_log = NaN(n, nv);  o.u_log = NaN(n, nv);
o.d_log = NaN(n, nv - 1);  o.e_log = NaN(n, nv - 1);
o.tauc_log = zeros(n, 1);  o.tauc_etkin_log = zeros(n, 1);  o.v2v_log = ones(n, 1);
hv = h*ones(nv, 1);  o.h_log = NaN(n, nv);   % araç başına o anki time-headway
ta = lider_ivme(:, 1);  aa = lider_ivme(:, 2);

zincir = 1:N + 1;                           % o anda şeritte sırayla giden araçlar
v2v_var = true(1, nv);
if giren_var, v2v_var(nv) = false; end
cikis_k = [];  if ~isempty(ol.cikis), cikis_k = round(ol.cikis(:, 2)/dt) + 1; end
giris_k = [];  if giren_var, giris_k = round(ol.giris.t/dt) + 1; end

for k = 1:n
    % Konvoy değişiklikleri adım başında uygulanır
    for r = find(cikis_k == k)'
        zincir(zincir == ol.cikis(r, 1) + 1) = [];
    end
    if k == giris_k
        arka = ol.giris.once + 1;
        yer = find(zincir == arka);
        on = zincir(yer - 1);
        bosluk = x(on) - p.L - x(arka) - p.L;       % iki aracın arasında kalan boşluk
        x(nv) = x(on) - p.L - ol.giris.oran*bosluk;
        x(i_v + nv) = x(i_v + on) + ol.giris.dv;
        x(i_a + nv) = 0;
        zincir = [zincir(1:yer - 1), nv, zincir(yer:end)];
    end

    [~, u, gecerli, tauc_k, on_iyi] = turev(t(k), x, k);
    v = x(i_v + 1:i_v + nv);  a = x(i_a + 1:i_a + nv);
    if ~lider_lag, a(1) = u(1); end
    hV(k, :) = v';  hU(k, :) = u';
    if p.ff_u == 0, hU(k, :) = a'; end
    if filtreli, hU(k, :) = x(3*nv + 1:4*nv)'; end

    akt = zincir;
    o.x_log(k, akt) = x(akt)';  o.v_log(k, akt) = v(akt)';  o.a_log(k, akt) = a(akt)';
    o.u_log(k, akt) = u(akt)';
    for s = 2:numel(akt)
        d_s = x(akt(s - 1)) - x(akt(s)) - p.L;
        o.d_log(k, akt(s) - 1) = d_s;
        o.e_log(k, akt(s) - 1) = d_s - p.d0 - hv(akt(s))*v(akt(s));
    end
    o.tauc_log(k) = tauc_k;  o.v2v_log(k) = gecerli;  o.h_log(k, :) = hv';
    hedef = h + (h_kayip - h)*~on_iyi;          % öncülün mesajı yoksa h_kayip'e doğru
    hv = hv + max(min(hedef - hv, ol.h_hiz*dt), -ol.h_hiz*dt);
    if tauc_k > 0, o.tauc_etkin_log(k) = t(k) - gonderim_zamani(t(k), 2); end
    if k == n, break; end

    k1 = turev(t(k), x, k);
    k2 = turev(t(k) + dt/2, x + dt/2*k1, k);
    k3 = turev(t(k) + dt/2, x + dt/2*k2, k);
    k4 = turev(t(k) + dt, x + dt*k3, k);
    x = x + dt/6*(k1 + 2*k2 + 2*k3 + k4);
    if ol.dur_korumasi                      % RK4 adımı sıfırın altına taşımasın
        durdu = x(i_v + 1:i_v + nv) <= 0;
        x(i_v + find(durdu)) = 0;
        x(i_a + find(durdu)) = max(x(i_a + find(durdu)), 0);
    end
end

    function [dx, u, gecerli, tauc_k, on_iyi] = turev(ts, xs, ks)
        pos = xs(1:nv);  vs = xs(i_v + 1:i_v + nv);  as = xs(i_a + 1:i_a + nv);
        if filtreli, z_simdi = xs(3*nv + 1:4*nv); end
        u = zeros(nv, 1);
        u(1) = fren_uygula(lider(ts), 1, ts);
        n_top = 0;  n_iyi = 0;  tauc_k = tauc_oku(ts, 2);  on_iyi = true(nv, 1);
        for s = 2:numel(zincir)
            arac = zincir(s);
            ig = 1;
            if size(tab_gd, 1) > 1, ig = floor(ts/ol.gurultu_tutma) + 1; end
            d_i = pos(zincir(s - 1)) - pos(arac) - p.L + tab_gd(ig, arac);
            ui = p.Kp*(d_i - p.d0 - hv(arac)*vs(arac)) + p.kv(1)*(vs(zincir(s - 1)) - vs(arac) + tab_gv(ig, arac));
            if v2v_var(arac)
                for j = 1:min(s - 1, M)
                    gon = zincir(s - j);
                    if ~v2v_var(gon) || (p.ka(j) == 0 && (j == 1 || p.kv(j) == 0)), continue; end
                    [vg, ug, iyi] = mesaj(gon, arac, ts, ks, vs, u, as);
                    n_top = n_top + 1;  n_iyi = n_iyi + iyi;  if j == 1, on_iyi(arac) = iyi; end
                    if ~iyi, continue; end
                    if j >= 2, ui = ui + p.kv(j)*(vg - vs(arac)); end
                    ui = ui + p.ka(j)*ug;
                end
            end
            u(arac) = fren_uygula(min(max(ui, p.u_min), p.u_max), arac, ts);
        end
        gecerli = 1;  if n_top > 0, gecerli = n_iyi/n_top; end

        da = (u - as)./tau_oku(ts);
        dv = as;
        if ~lider_lag, da(1) = 0;  dv(1) = u(1); end
        if ol.dur_korumasi
            durdu = vs <= 0;
            dv(durdu) = max(dv(durdu), 0);
        end
        dx = [vs; dv; da];
        if filtreli                         % tau_f*z' + z = mesaj (u veya a)
            m = u;  if p.ff_u == 0, m = as; end
            if ~lider_lag, m(1) = u(1); end
            dx = [dx; (m - z_simdi)/tau_f];
        end
    end

    function tg = gonderim_zamani(ts, alici)
        % Kullanılan mesajın gönderim zamanı sigma(t)
        tg = ts - tauc_oku(ts, alici);
        if ~isempty(tab_onceki)
            tg = max(tg, tab_onceki(floor(ts/ol.tutma) + 1, alici));
        end
    end

    function ta_v = tau_oku(ts)
        ta_v = p.tau*ones(nv, 1);
        for r2 = 1:size(ol.ariza, 1)
            if ts >= ol.ariza(r2, 2), ta_v(ol.ariza(r2, 1) + 1) = p.tau*ol.ariza(r2, 3); end
        end
    end

    function ui = fren_uygula(ui, arac, ts)
        for r2 = 1:size(ol.ani_fren, 1)
            if ol.ani_fren(r2, 1) + 1 == arac && ts >= ol.ani_fren(r2, 2) && ts < ol.ani_fren(r2, 3)
                ui = ol.ani_fren(r2, 4);
            end
        end
    end

    function tc = tauc_oku(ts, alici)
        tc = ol.tauc;
        if ~isempty(tab_tauc), tc = tab_tauc(floor(ts/ol.tutma) + 1, alici); end
    end

    function [vg, ug, iyi] = mesaj(no, alici, ts, ks, vs, u, as)
        iyi = true;
        tc = tauc_oku(ts, alici);
        if paketli
            tg = gonderim_zamani(ts, alici);
            pk = floor(tg*ol.f_mesaj + 1e-9);
            if pk < 0
                vg = p.v0;  ug = 0;  return
            end
            while pk >= 0 && tab_kayip(pk + 1, alici, no), pk = pk - 1; end
            if pk < 0
                vg = p.v0;  ug = 0;  return
            end
            if ts - pk/ol.f_mesaj > ol.zaman_asimi
                vg = 0;  ug = 0;  iyi = false;  return
            end
            ik = min(round(pk/ol.f_mesaj/dt) + 1, ks);
            vg = hV(ik, no);  ug = hU(ik, no);
            return
        end
        if tc == 0
            vg = vs(no);
            if p.ff_u == 1 || no == 1, ug = u(no); else, ug = as(no); end
            if filtreli, ug = z_simdi(no); end
            return
        end
        tg = gonderim_zamani(ts, alici);
        if tg <= 0
            vg = p.v0;  ug = 0;  return       % t < 0: seyir hâli
        end
        i0 = min(floor(tg/dt + 1e-9) + 1, ks - 1);
        i0 = max(i0, 1);
        if ks == 1, vg = hV(1, no); ug = hU(1, no); return; end
        oran = (tg - t(i0))/dt;
        vg = hV(i0, no) + oran*(hV(i0 + 1, no) - hV(i0, no));
        ug = hU(i0, no) + oran*(hU(i0 + 1, no) - hU(i0, no));
    end

    function a = lider(ts)
        % ta <= ts koşulunu sağlayan son satır (ikili arama; ta artmayan değil, eşit değerler olabilir)
        if isempty(ta) || ta(1) > ts, a = 0; return; end
        lo = 1;  hi = numel(ta);
        while lo < hi
            mid = ceil((lo + hi)/2);
            if ta(mid) <= ts, lo = mid; else, hi = mid - 1; end
        end
        a = aa(lo);
    end
end

function ol = varsayilan(ol)
v = struct('tauc', 0.1, 'tauc_rastgele', [], 'tauc_tablo', [], 'tutma', 0.5, 'arac_bazli', true, 'f_mesaj', 0, ...
    'kayip', 0, 'kesinti', [], 'zaman_asimi', Inf, 'cikis', [], 'giris', [], 'gurultu', [0 0], ...
    'gurultu_tutma', 0.05, 'ariza', [], 'ani_fren', [], 'tohum', 1, ...
    'en_yeni_mesaj', false, 'dur_korumasi', false, 'h_kayip', [], 'h_hiz', Inf);
for f = fieldnames(v)'
    if ~isfield(ol, f{1}), ol.(f{1}) = v.(f{1}); end
end
end
