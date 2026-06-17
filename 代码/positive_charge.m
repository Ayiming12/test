% ============================================================
% 单个正点电荷 - 电场与电位分布仿真
% 生成图片：电位云图+等势线、电场矢量+等势线、3D电位曲面、电场径向衰减曲线
% 图片分辨率：1600x1200，300 DPI，保存为PNG
% ============================================================
clear; clc; close all;

% 参数设置
q = 1;                      % 电荷量
x0 = 0; y0 = 0;             % 电荷位置
x = linspace(-2, 2, 100);
y = linspace(-2, 2, 100);
[X, Y] = meshgrid(x, y);

% 计算电位和电场
r = sqrt((X - x0).^2 + (Y - y0).^2) + eps;
V = q ./ r;
Ex = q * (X - x0) ./ r.^3;
Ey = q * (Y - y0) ./ r.^3;

% 创建输出文件夹（英文）
out_dir = 'positive_charge_images';
if ~exist(out_dir, 'dir'), mkdir(out_dir); end

% 图片尺寸和DPI
width = 1600; height = 1200; dpi = 300;

% 辅助保存函数（使用print，更稳定）
save_png = @(fig, filename) print(fig, fullfile(out_dir, filename), '-dpng', sprintf('-r%d', dpi));

% 图1：电位云图 + 等势线
f1 = figure('Visible', 'off', 'Position', [100, 100, width, height]);
contourf(X, Y, V, 20);
colorbar; colormap(jet); hold on;
contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
plot(x0, y0, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
title('正点电荷 - 电位分布与等势线');
xlabel('x'); ylabel('y'); axis equal;
save_png(f1, '01_potential_contour.png');
close(f1);

% 图2：电场矢量 + 等势线
f2 = figure('Visible', 'off', 'Position', [100, 100, width, height]);
skip = 3;
quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
       Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'b');
hold on;
contour(X, Y, V, 15, 'k--', 'LineWidth', 0.8);
plot(x0, y0, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
title('正点电荷 - 电场矢量与等势线');
xlabel('x'); ylabel('y'); axis equal;
save_png(f2, '02_Efield_contour.png');
close(f2);

% 图3：3D电位曲面
f3 = figure('Visible', 'off', 'Position', [100, 100, width, height]);
surf(X, Y, V, 'EdgeColor', 'none');
colormap(jet); colorbar; hold on;
contour3(X, Y, V, 10, 'k', 'LineWidth', 0.5);
title('正点电荷 - 3D电位分布');
xlabel('x'); ylabel('y'); zlabel('电位 V');
view(45, 30);
save_png(f3, '03_3D_potential.png');
close(f3);

% 图4：电场强度径向衰减曲线
f4 = figure('Visible', 'off', 'Position', [100, 100, width, height]);
r_vals = linspace(0.1, 2, 100);
E_radial = 1 ./ r_vals.^2;
plot(r_vals, E_radial, 'r-', 'LineWidth', 2);
xlabel('距离 r'); ylabel('电场强度 |E|');
title('正点电荷 - 电场强度随距离变化 (1/r^2)');
grid on;
save_png(f4, '04_E_decay.png');
close(f4);

fprintf('所有图片已保存至文件夹：%s\n', out_dir);