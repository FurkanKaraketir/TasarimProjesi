%% CACC RAPOR ŞEKLİ - İngilizce mesafe hatası grafiği
% CACC_yonetim.m'yi varsayılan parametrelerle çalıştırır, açtığı şekilleri
% kapatır ve rapor için tek panelli, İngilizce etiketli bir şekil çizer:
% ACC (kesikli) ve CACC (düz) mesafe hataları, aynı h ve tauc altında.
% Başlık yoktur; açıklama Word'deki şekil altyazısındadır.
% Kullanım: sekilleri_uret içinden (rapor_mesafe_hatasi.png).

CACC_yonetim;
close all force

figure('Name', 'Report: spacing error', 'Color', 'w', ...
    'Units', 'centimeters', 'Position', [2 2 16 9]);
hold on; grid on; box on;
for k = 1:N
    plot(t, out_acc.e_log(:, k), '--', 'Color', renk(k, :), 'LineWidth', 1.2);
    plot(t, out_cacc.e_log(:, k), '-', 'Color', renk(k, :), 'LineWidth', 1.6);
end
xlabel('Time (s)'); ylabel('Spacing error e = d - d_{des} (m)');
legend({'Follower 1, ACC', 'Follower 1, CACC', 'Follower 2, ACC', 'Follower 2, CACC', ...
        'Follower 3, ACC', 'Follower 3, CACC'}, 'Location', 'southoutside', 'NumColumns', 3);
xlim([0 30]);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 10);
