function wp5_gorseller(videoKlasoru, sonucKlasoru, videoEki)
%WP5_GORSELLER  Rapor ve poster için WP5 karşılaştırma görsellerini üretir.
%   wp5_gorseller
%   wp5_gorseller(videoKlasoru, sonucKlasoru, videoEki)
% ACC ve CACC kayıtlarından aynı andaki kareyi alır, konvoya göre döndürüp
% kırpar ve alt alta koyar. Zaman ve mesafe değerleri görüntüden ölçülmez,
% RoadRunner kaydından okunan CSV dosyalarından gelir. Sahneye nesne eklenmez.
% Dolu sahnenin kaydı gelince (üst görünüm):
%   wp5_gorseller('../WP5_Dolu_Sahne/scenes/WP5/Exports', ...
%                 '../WP5_Dolu_Sahne/results', '_ust')
% Gerekenler: Image Processing Toolbox ve yerel videolar (Git'te yok).
kok = fileparts(mfilename('fullpath'));
wp5 = fullfile(kok, '..', 'WP5_RoadRunner');
if nargin < 1, videoKlasoru = fullfile(wp5, 'videos');  end
if nargin < 2, sonucKlasoru = fullfile(wp5, 'results'); end
if nargin < 3, videoEki = ''; end
hedef = fullfile(kok, '..', 'sekiller');

% S2: ACC'de son aralığın en küçük olduğu an (7,24 m).
% S4: ilk duruşun sonu; kalkış komutu 17,5 s'de gelir, lider 0,01 m/s ile
% kalkmaya yeni başlamıştır, en hızlı araç 0,13 m/s'dedir.
S2 = oku('S2', 11.52, videoKlasoru, sonucKlasoru, videoEki);
S4 = oku('S4', 17.60, videoKlasoru, sonucKlasoru, videoEki);
rapor(S2, 'S2: leader brakes from 25 to 16 m/s', fullfile(hedef, 'rapor_wp5_S2.png'));
rapor(S4, 'S4: end of the first stop', fullfile(hedef, 'rapor_wp5_S4.png'));
poster(S2, fullfile(hedef, 'poster_wp5_S2.png'));
end

%% ------------------------------------------------------------------------
function k = oku(senaryo, t, videolar, sonuclar, ek)
adlar = {'ACC', 'CACC'};
for i = 1:2
    d = dir(fullfile(videolar, [senaryo '_' adlar{i} ek '.*']));
    assert(isscalar(d), 'Video bulunamadı: %s_%s%s', senaryo, adlar{i}, ek);
    v = VideoReader(fullfile(d.folder, d.name));
    kare = read(v, round(t*v.FrameRate) + 1);
    kare = kare(1:round(size(kare, 2)*9/16), :, :);   % alttaki bilgi şeridi atılır
    for j = 0:3
        T = readtable(fullfile(sonuclar, sprintf('%s_%s_Vehicle_%d.csv', senaryo, adlar{i}, j)));
        [fark, q] = min(abs(T.RR_s - t));
        assert(fark < 1e-6, 'Bu an sonuçlarda yok');
        x(j+1) = T.RR_center_m(q); hiz(j+1) = T.RR_mps(q); %#ok<AGROW>
    end
    k(i).ad = adlar{i}; k(i).t = t; k(i).im = im2double(kare); %#ok<AGROW>
    k(i).d = -diff(x) - 5;                            % L = 5 m, tampondan tampona
    [k(i).c, k(i).u, k(i).uc] = araclar(k(i).im);
    fprintf('%s %-4s t = %.2f s  d = %s m  v = %s m/s\n', senaryo, adlar{i}, t, ...
        mat2str(round(k(i).d, 2)), mat2str(round(hiz, 2)));
end
end

%% ------------------------------------------------------------------------
function [c, u, uc] = araclar(im)
% Kırmızı lider ve mavi takipçiler renkle bulunur. u sürüş yönüdür; uc(j,:)
% j. aracın u boyunca arka ve ön ucudur, başlangıç noktası Follower 2'dir.
h = rgb2hsv(im); H = h(:,:,1); D = h(:,:,2) > 0.4 & h(:,:,3) > 0.35;
kir = parcalar(D & (H < 0.05 | H > 0.95), 1, 7);   % ön cam kaputu ayırabildiği için geniş kapama
mav = parcalar(D & H > 0.55 & H < 0.72, 3, 3);
m = [mean(kir{1}); cell2mat(cellfun(@mean, mav(:), 'UniformOutput', false))];
[~, sira] = sort(vecnorm(m(2:4,:) - m(1,:), 2, 2));
p = [kir(1), mav(sira)]; m = [m(1,:); m(1+sira,:)];
c = m(3,:); [~, ~, V] = svd(m - mean(m), 'econ'); u = V(:,1)';
if (m(1,:) - m(4,:))*u' < 0, u = -u; end
uc = zeros(4, 2);
for j = 1:4, a = (p{j} - c)*u'; uc(j,:) = [min(a) max(a)]; end
boy = diff(uc, 1, 2);                % uzaktaki araç daha kısa görünür
assert(all(diff(boy) > -2) && max(boy) < 2.5*min(boy), 'Araç sınırları hatalı bulundu');
end

function p = parcalar(maske, n, kapama)
B = regionprops(imclose(maske, strel('disk', kapama)), 'Area', 'PixelList');
[~, s] = sort([B.Area], 'descend');
assert(numel(s) >= n, 'Araçlar görüntüde bulunamadı');
p = {B(s(1:n)).PixelList};
end

%% ------------------------------------------------------------------------
function s = serit(k, a, b, nx)
% Sürüş yönü sağa bakacak şekilde döndürülmüş kesit (a boyunca, b enine).
ny = round(nx*diff(b)/diff(a));
[A, B] = meshgrid(linspace(a(1), a(2), nx), linspace(b(1), b(2), ny));
w = [-k.u(2) k.u(1)];
X = k.c(1) + A*k.u(1) + B*w(1); Y = k.c(2) + A*k.u(2) + B*w(2);
s = zeros(ny, nx, 3);
for i = 1:3, s(:,:,i) = interp2(k.im(:,:,i), X, Y, 'cubic', 0); end
s = min(max(s, 0), 1);
end

%% ------------------------------------------------------------------------
function rapor(k, baslik, dosya)
G = 15.5; ust = 0.75; bant = 0.95; ad = 0.55; ara = 0.15;     % cm
[a, olcek] = aralik(k, 0.10); b = [-1 1]*0.5*2.0*diff(a)/G;   % şerit 2,0 cm
Y = ust + 2*(bant + 2.0 + ad) + ara;
[f, ax] = sayfa(G, Y);
text(ax, 0.05, 0.36, sprintf('%s,  t = %.2f s,  h = 0.6 s', baslik, k(1).t), yazi(10, 'bold', [0 0 0], 'left'));
text(ax, G-0.05, 0.36, 'travel \rightarrow', yazi(9, 'normal', [.25 .25 .25], 'right'));
ek = {'ACC (radar only)', 'CACC (V2V, 100 ms)'};
for i = 1:2
    y0 = ust + (i-1)*(bant + 2.0 + ad + ara) + bant;
    image(ax, [0 G], [y0 y0+2.0], serit(k(i), a, b, 1900));
    cm = @(p) (p - a(1))*olcek(G);
    text(ax, 0.05, y0-0.68, ek{i}, yazi(10, 'bold', renk(i), 'left'));
    for j = 1:3
        x = [cm(k(i).uc(j+1,2)) cm(k(i).uc(j,1))];
        [r, kalin] = vurgu(i, j);
        plot(ax, [x; x], [y0-0.24; y0+0.62]*[1 1], '-', 'Color', r, 'LineWidth', 0.6);
        ok(ax, x, y0-0.14, r, 0.13);
        text(ax, mean(x), y0-0.42, sprintf('%.2f m', k(i).d(j)), yazi(10, kalin, r, 'center'));
    end
    adlar = {'Leader', 'Follower 1', 'Follower 2', 'Follower 3'};
    for j = 1:4
        text(ax, cm(mean(k(i).uc(j,:))), y0+2.0+0.27, adlar{j}, yazi(9, 'normal', [0 0 0], 'center'));
    end
end
yaz(f, dosya, G, Y);
end

%% ------------------------------------------------------------------------
function poster(k, dosya)
G = 25.6; sol = 3.3; h = 1.8; ad = 0.55; ara = 0.1; Y = 2*(h + ad) + ara;   % cm
[a, ~] = aralik(k, 0.03); a(2) = a(2) + 0.09*diff(a);   % sağda "Leader" yazısına yer
olcek = @(g) g/diff(a); b = [-1 1]*0.5*h*diff(a)/(G-sol);
[f, ax] = sayfa(G, Y);
for i = 1:2
    y0 = (i-1)*(h + ad + ara);
    image(ax, [sol G], [y0 y0+h], serit(k(i), a, b, 2700));
    text(ax, 0, y0+0.55, k(i).ad, yazi(24, 'bold', renk(i), 'left'));
    text(ax, 0, y0+1.33, sprintf('t = %.1f s', k(i).t), yazi(17, 'normal', [0 0 0], 'left'));
    cm = @(p) sol + (p - a(1))*olcek(G-sol);
    for j = 1:3
        x = [cm(k(i).uc(j+1,2)) cm(k(i).uc(j,1))] + [0.12 -0.12];
        [~, kalin] = vurgu(i, j);
        ok(ax, x, y0+h/2+0.42, [1 1 1], 0.2);
        text(ax, mean(x), y0+h/2-0.12, sprintf('%.1f m', k(i).d(j)), yazi(19, kalin, [1 1 1], 'center'));
    end
    text(ax, cm(k(i).uc(1,2))+0.28, y0+h/2, 'Leader', yazi(17, 'normal', [1 1 1], 'left'));
    for j = 1:3
        text(ax, cm(mean(k(i).uc(j+1,:))), y0+h+0.27, sprintf('Follower %d', j), yazi(16, 'normal', [0 0 0], 'center'));
    end
end
yaz(f, dosya, G, Y);
end

%% ------------------------------------------------------------------------
function [a, olcek] = aralik(k, pay)
uc = [k(1).uc; k(2).uc]; a = [min(uc(:)) max(uc(:))];
a = a + [-1 1]*pay*diff(a); olcek = @(G) G/diff(a);
end
function r = renk(i)
R = [0.72 0.11 0.11; 0.05 0.42 0.22]; r = R(i,:);
end
function [r, kalin] = vurgu(i, j)      % karşılaştırılan son aralık renkli
if j == 3, r = renk(i); kalin = 'bold'; else, r = [.2 .2 .2]; kalin = 'normal'; end
end
function s = yazi(boy, kalin, r, yatay)
s = struct('FontName', 'Times New Roman', 'FontSize', boy, 'FontWeight', kalin, ...
    'Color', r, 'HorizontalAlignment', yatay, 'VerticalAlignment', 'middle');
end
function ok(ax, x, y, r, boy)
boy = min(boy, 0.4*diff(x));
plot(ax, x + [boy -boy]*0.8, [y y], '-', 'Color', r, 'LineWidth', 1);
patch(ax, x(1) + [0 boy boy], y + [0 -.45 .45]*boy, r, 'EdgeColor', 'none');
patch(ax, x(2) - [0 boy boy], y + [0 -.45 .45]*boy, r, 'EdgeColor', 'none');
end
function [f, ax] = sayfa(G, Y)
f = figure('Visible', 'off', 'Color', 'w', 'Units', 'centimeters', 'Position', [1 1 G Y], ...
    'PaperUnits', 'centimeters', 'PaperPosition', [0 0 G Y], 'PaperSize', [G Y], 'InvertHardcopy', 'off');
try theme(f, 'light'); catch, end
ax = axes(f, 'Position', [0 0 1 1], 'YDir', 'reverse'); hold(ax, 'on');
axis(ax, [0 G 0 Y]); axis(ax, 'off');
end
function yaz(f, dosya, G, Y)
print(f, dosya, '-dpng', '-r300'); close(f);
fprintf('%s (%.1f x %.1f cm)\n', dosya, G, Y);
end
