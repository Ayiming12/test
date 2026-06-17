% ============================================================
% 《电磁场理论与工程应用》综合作业
% 题目1：点电荷的电场与电位分布虚拟仿真研究
% 包含：正点电荷、负点电荷、电偶极子、等量同号双电荷、无限长线电荷
% 图片输出文件夹：simulation_images（英文，避免编码问题）
% 图片分辨率：1600x1200，300 DPI（PNG格式）
% ============================================================

clear; clc; close all;

% 全局图片输出参数（使用英文文件夹名）
img_width = 1600;
img_height = 1200;
dpi = 300;
output_dir = 'simulation_images';   % 英文名，避免中文路径错误
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
    fprintf('已创建文件夹：%s\n', output_dir);
end% ============================================================
% 《电磁场理论与工程应用》综合作业
% 题目1：点电荷的电场与电位分布虚拟仿真研究
% 包含：正点电荷、负点电荷、电偶极子、等量同号双电荷、无限长线电荷
% 每个任务单独生成一个文件夹，图片分辨率：1600x1200，300 DPI（PNG格式）
% ============================================================

clear; clc; close all;

% 全局图片输出参数
img_width = 1600;
img_height = 1200;
dpi = 300;

% 交互菜单
disp('========================================');
disp('请选择要仿真的任务：');
disp('1 - 单个正点电荷');
disp('2 - 单个负点电荷');
disp('3 - 电偶极子');
disp('4 - 等量同号单位点电荷');
disp('5 - 无限长线电荷');
disp('0 - 运行全部任务并保存所有图片');
disp('========================================');
choice = input('请输入编号(0-5): ');

if choice == 0
    for t = 1:5
        fprintf('\n正在运行任务 %d ...\n', t);
        run_task(t, img_width, img_height, dpi);
    end
    fprintf('\n全部任务完成！图片已分别保存至对应文件夹。\n');
elseif ismember(choice, 1:5)
    run_task(choice, img_width, img_height, dpi);
    fprintf('\n任务 %d 完成！图片已保存至对应文件夹。\n', choice);
else
    error('无效输入，请重新运行并选择0-5之间的数字');
end

% ================== 子函数定义 ==================
function run_task(task_id, w, h, dpi)
    % 根据任务ID设置参数并生成图片
    switch task_id
        case 1
            out_dir = 'positive_charge_images';
            display_name = '正点电荷';
            q = 1; x0 = 0; y0 = 0;
            [X, Y, V, Ex, Ey] = compute_point_charge(q, x0, y0);
            charge_x = x0; charge_y = y0; charge_type = 'single';
            charge_sign = 1;
        case 2
            out_dir = 'negative_charge_images';
            display_name = '负点电荷';
            q = -1; x0 = 0; y0 = 0;
            [X, Y, V, Ex, Ey] = compute_point_charge(q, x0, y0);
            charge_x = x0; charge_y = y0; charge_type = 'single';
            charge_sign = -1;
        case 3
            out_dir = 'dipole_images';
            display_name = '电偶极子';
            q = 1; d = 0.6;
            [X, Y, V, Ex, Ey] = compute_dipole(q, d);
            charge_x = [-d/2, d/2]; charge_y = [0, 0]; charge_type = 'two';
            charge_sign = [1, -1];
        case 4
            out_dir = 'two_same_charges_images';
            display_name = '等量同号双电荷';
            q = 1; d = 0.6;
            [X, Y, V, Ex, Ey] = compute_two_same(q, d);
            charge_x = [-d/2, d/2]; charge_y = [0, 0]; charge_type = 'two';
            charge_sign = [1, 1];
        case 5
            out_dir = 'line_charge_images';
            display_name = '无限长线电荷';
            lambda = 1; x0 = 0; y0 = 0;
            [X, Y, V, Ex, Ey] = compute_line_charge(lambda, x0, y0);
            charge_type = 'none';
        otherwise
            error('无效任务编号');
    end
    
    % 创建输出文件夹
    if ~exist(out_dir, 'dir')
        mkdir(out_dir);
    end
    
    % 辅助保存函数（使用print，稳定可靠）
    save_png = @(fig, filename) print(fig, fullfile(out_dir, filename), '-dpng', sprintf('-r%d', dpi));
    
    % 图片1：电位云图 + 等势线
    f1 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    contourf(X, Y, V, 20);
    colorbar; colormap(jet); hold on;
    contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
    if strcmp(charge_type, 'single')
        if charge_sign > 0
            plot(charge_x, charge_y, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        else
            plot(charge_x, charge_y, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
        end
    elseif strcmp(charge_type, 'two')
        for i = 1:2
            if charge_sign(i) > 0
                plot(charge_x(i), charge_y(i), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
            else
                plot(charge_x(i), charge_y(i), 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
            end
        end
    end
    title([display_name, ' - 电位分布与等势线']);
    xlabel('x'); ylabel('y'); axis equal;
    save_png(f1, '01_potential_contour.png');
    close(f1);
    
    % 图片2：电场矢量 + 等势线
    f2 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    skip = 3;
    quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'b');
    hold on;
    contour(X, Y, V, 15, 'k--', 'LineWidth', 0.8);
    if strcmp(charge_type, 'single')
        if charge_sign > 0
            plot(charge_x, charge_y, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        else
            plot(charge_x, charge_y, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
        end
    elseif strcmp(charge_type, 'two')
        for i = 1:2
            if charge_sign(i) > 0
                plot(charge_x(i), charge_y(i), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
            else
                plot(charge_x(i), charge_y(i), 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
            end
        end
    end
    title([display_name, ' - 电场矢量与等势线']);
    xlabel('x'); ylabel('y'); axis equal;
    save_png(f2, '02_Efield_contour.png');
    close(f2);
    
    % 图片3：3D电位曲面
    f3 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    surf(X, Y, V, 'EdgeColor', 'none');
    colormap(jet); colorbar; hold on;
    contour3(X, Y, V, 10, 'k', 'LineWidth', 0.5);
    title([display_name, ' - 3D电位分布']);
    xlabel('x'); ylabel('y'); zlabel('电位 V');
    view(45, 30);
    save_png(f3, '03_3D_potential.png');
    close(f3);
    
    % 图片4：根据任务类型选择不同内容
    if ismember(task_id, [1,2,5])
        f4 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
        r_vals = linspace(0.1, 2, 100);
        if task_id == 5
            E_radial = 1 ./ r_vals;
            ylabel_str = '电场强度 |E| (1/r)';
        else
            E_radial = 1 ./ r_vals.^2;
            ylabel_str = '电场强度 |E| (1/r^2)';
        end
        plot(r_vals, E_radial, 'r-', 'LineWidth', 2);
        xlabel('距离 r'); ylabel(ylabel_str);
        title([display_name, ' - 电场强度随距离变化']);
        grid on;
        save_png(f4, '04_E_decay.png');
        close(f4);
    else
        % 电偶极子和同号双电荷：电场矢量局部放大
        f4 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
        % 放大区域 [-1,1]×[-1,1]
        idx = X(1,:) >= -1 & X(1,:) <= 1;
        if ~any(idx)
            idx = 1:size(X,2);
        end
        X_zoom = X(:, idx); Y_zoom = Y(:, idx);
        Ex_zoom = Ex(:, idx); Ey_zoom = Ey(:, idx);
        skip2 = 2;
        quiver(X_zoom(1:skip2:end,1:skip2:end), Y_zoom(1:skip2:end,1:skip2:end), ...
               Ex_zoom(1:skip2:end,1:skip2:end), Ey_zoom(1:skip2:end,1:skip2:end), 1, 'b');
        hold on;
        if strcmp(charge_type, 'two')
            for i = 1:2
                if charge_sign(i) > 0
                    plot(charge_x(i), charge_y(i), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
                else
                    plot(charge_x(i), charge_y(i), 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
                end
            end
        end
        title([display_name, ' - 电场矢量局部放大']);
        xlabel('x'); ylabel('y'); axis equal; xlim([-1,1]); ylim([-1,1]);
        save_png(f4, '04_E_zoom.png');
        close(f4);
    end
    
    fprintf('任务 "%s" 完成，图片已保存至文件夹：%s\n', display_name, out_dir);
end

% ================== 物理模型计算函数 ==================
function [X, Y, V, Ex, Ey] = compute_point_charge(q, x0, y0)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    r = sqrt((X-x0).^2 + (Y-y0).^2) + eps;
    V = q ./ r;
    Ex = q * (X-x0) ./ r.^3;
    Ey = q * (Y-y0) ./ r.^3;
end

function [X, Y, V, Ex, Ey] = compute_dipole(q, d)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    x_pos = -d/2; y_pos = 0;
    x_neg =  d/2; y_neg = 0;
    r_pos = sqrt((X-x_pos).^2 + (Y-y_pos).^2) + eps;
    r_neg = sqrt((X-x_neg).^2 + (Y-y_neg).^2) + eps;
    V = q ./ r_pos - q ./ r_neg;
    [Ex, Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
end

function [X, Y, V, Ex, Ey] = compute_two_same(q, d)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    x1 = -d/2; y1 = 0;
    x2 =  d/2; y2 = 0;
    r1 = sqrt((X-x1).^2 + (Y-y1).^2) + eps;
    r2 = sqrt((X-x2).^2 + (Y-y2).^2) + eps;
    V = q ./ r1 + q ./ r2;
    [Ex, Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
end

function [X, Y, V, Ex, Ey] = compute_line_charge(lambda, x0, y0)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    r = sqrt((X-x0).^2 + (Y-y0).^2) + eps;
    V = -lambda/(2*pi) * log(r);
    V(V > 5) = 5; V(V < -5) = -5;   % 截断便于显示
    Ex = lambda/(2*pi) * (X-x0) ./ r.^2;
    Ey = lambda/(2*pi) * (Y-y0) ./ r.^2;
end

% 交互菜单
disp('========================================');
disp('请选择要仿真的任务：');
disp('1 - 单个正点电荷');
disp('2 - 单个负点电荷');
disp('3 - 电偶极子');
disp('4 - 等量同号单位点电荷');
disp('5 - 无限长线电荷');
disp('0 - 运行全部任务并保存所有图片');
disp('========================================');
choice = input('请输入编号(0-5): ');

if choice == 0
    for t = 1:5
        fprintf('\n正在运行任务 %d ...\n', t);
        run_task(t, output_dir, img_width, img_height, dpi);
    end
    fprintf('全部任务完成！图片已保存至文件夹：%s\n', output_dir);
elseif ismember(choice, 1:5)
    run_task(choice, output_dir, img_width, img_height, dpi);
    fprintf('任务 %d 完成！图片已保存至文件夹：%s\n', choice, output_dir);
else
    error('无效输入，请重新运行并选择0-5之间的数字');
end

% ================== 子函数定义 ==================
function run_task(task_id, out_dir, w, h, dpi)
    switch task_id
        case 1
            title_str = 'positive_charge';
            [X, Y, V, Ex, Ey, xc, yc] = point_charge(1, 0, 0);
            charge_marker = {'ro', 'r'};
            display_name = '正点电荷';
        case 2
            title_str = 'negative_charge';
            [X, Y, V, Ex, Ey, xc, yc] = point_charge(-1, 0, 0);
            charge_marker = {'bo', 'b'};
            display_name = '负点电荷';
        case 3
            title_str = 'dipole';
            [X, Y, V, Ex, Ey, xc, yc] = electric_dipole(1, 0.6);
            charge_marker = {'ro', 'bo'};
            display_name = '电偶极子';
        case 4
            title_str = 'two_same_charges';
            [X, Y, V, Ex, Ey, xc, yc] = two_same_charges(1, 0.6);
            charge_marker = {'ro', 'ro'};
            display_name = '等量同号双电荷';
        case 5
            title_str = 'line_charge';
            [X, Y, V, Ex, Ey, xc, yc] = line_charge(1, 0, 0);
            charge_marker = {'none', 'none'};
            display_name = '无限长线电荷';
        otherwise
            error('无效任务编号');
    end
    
    % 确保输出目录存在（再次确认）
    if ~exist(out_dir, 'dir')
        mkdir(out_dir);
    end
    
    % 图片1: 电位云图 + 等势线
    f1 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    contourf(X, Y, V, 20);
    colorbar;
    colormap(jet);
    hold on;
    contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
    plot_charges(xc, yc, charge_marker);
    title([display_name, ' - 电位分布与等势线']);
    xlabel('x'); ylabel('y'); axis equal;
    save_figure(f1, out_dir, ['01_', title_str, '_potential_contour.png'], dpi);
    
    % 图片2: 电场矢量 + 等势线
    f2 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    skip = 3;
    quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'b');
    hold on;
    contour(X, Y, V, 15, 'k--', 'LineWidth', 0.8);
    plot_charges(xc, yc, charge_marker);
    title([display_name, ' - 电场矢量与等势线']);
    xlabel('x'); ylabel('y'); axis equal;
    save_figure(f2, out_dir, ['02_', title_str, '_Efield_contour.png'], dpi);
    
    % 图片3: 3D电位曲面
    f3 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    surf(X, Y, V, 'EdgeColor', 'none');
    colormap(jet);
    colorbar;
    hold on;
    contour3(X, Y, V, 10, 'k', 'LineWidth', 0.5);
    title([display_name, ' - 3D电位分布']);
    xlabel('x'); ylabel('y'); zlabel('电位 V');
    view(45, 30);
    save_figure(f3, out_dir, ['03_', title_str, '_3D_potential.png'], dpi);
    
    % 图片4: 根据任务类型选择不同内容
    if ismember(task_id, [1,2,5])
        f4 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
        r_vals = linspace(0.1, 2, 100);
        if task_id == 5
            E_radial = 1 ./ r_vals;
        else
            E_radial = 1 ./ r_vals.^2;
        end
        plot(r_vals, E_radial, 'r-', 'LineWidth', 2);
        xlabel('距离 r'); ylabel('电场强度 |E|');
        title([display_name, ' - 电场强度随距离变化']);
        grid on;
        save_figure(f4, out_dir, ['04_', title_str, '_E_decay.png'], dpi);
    else
        f4 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
        % 放大区域 [-1,1]x[-1,1]
        idx = X(1,:) >= -1 & X(1,:) <= 1;
        if ~any(idx)
            idx = 1:size(X,2);
        end
        Y_sub = Y(:, idx); X_sub = X(:, idx);
        Ex_sub = Ex(:, idx); Ey_sub = Ey(:, idx);
        skip2 = 2;
        quiver(X_sub(1:skip2:end,1:skip2:end), Y_sub(1:skip2:end,1:skip2:end), ...
               Ex_sub(1:skip2:end,1:skip2:end), Ey_sub(1:skip2:end,1:skip2:end), 1, 'b');
        hold on;
        plot_charges(xc, yc, charge_marker);
        title([display_name, ' - 电场矢量局部放大']);
        xlabel('x'); ylabel('y'); axis equal; xlim([-1,1]); ylim([-1,1]);
        save_figure(f4, out_dir, ['04_', title_str, '_E_zoom.png'], dpi);
    end
    
    close all;
end

% ================== 物理模型子函数 ==================
function [X, Y, V, Ex, Ey, xc, yc] = point_charge(q, x0, y0)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    r = sqrt((X-x0).^2 + (Y-y0).^2) + eps;
    V = q ./ r;
    Ex = q * (X-x0) ./ r.^3;
    Ey = q * (Y-y0) ./ r.^3;
    xc = x0; yc = y0;
end

function [X, Y, V, Ex, Ey, xc, yc] = electric_dipole(q, d)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    x_pos = -d/2; y_pos = 0;
    x_neg =  d/2; y_neg = 0;
    r_pos = sqrt((X-x_pos).^2 + (Y-y_pos).^2) + eps;
    r_neg = sqrt((X-x_neg).^2 + (Y-y_neg).^2) + eps;
    V = q ./ r_pos - q ./ r_neg;
    [Ex, Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
    xc = [x_pos, x_neg]; yc = [y_pos, y_neg];
end

function [X, Y, V, Ex, Ey, xc, yc] = two_same_charges(q, d)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    x1 = -d/2; y1 = 0;
    x2 =  d/2; y2 = 0;
    r1 = sqrt((X-x1).^2 + (Y-y1).^2) + eps;
    r2 = sqrt((X-x2).^2 + (Y-y2).^2) + eps;
    V = q ./ r1 + q ./ r2;
    [Ex, Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
    xc = [x1, x2]; yc = [y1, y2];
end

function [X, Y, V, Ex, Ey, xc, yc] = line_charge(lambda, x0, y0)
    x = linspace(-2, 2, 100);
    y = linspace(-2, 2, 100);
    [X, Y] = meshgrid(x, y);
    r = sqrt((X-x0).^2 + (Y-y0).^2) + eps;
    V = -lambda/(2*pi) * log(r);
    V(V > 5) = 5; V(V < -5) = -5;
    Ex = lambda/(2*pi) * (X-x0) ./ r.^2;
    Ey = lambda/(2*pi) * (Y-y0) ./ r.^2;
    xc = []; yc = [];
end

function plot_charges(xc, yc, marker)
    if length(xc) == 1
        plot(xc, yc, marker{1}, 'MarkerSize', 8, 'MarkerFaceColor', marker{2});
    elseif length(xc) == 2
        plot(xc(1), yc(1), marker{1}, 'MarkerSize', 8, 'MarkerFaceColor', marker{1}(1));
        plot(xc(2), yc(2), marker{2}, 'MarkerSize', 8, 'MarkerFaceColor', marker{2}(1));
    end
end

function save_figure(fig, folder, filename, dpi)
    fullpath = fullfile(folder, filename);
    try
        exportgraphics(fig, fullpath, 'Resolution', dpi);
        fprintf('已保存: %s\n', fullpath);
    catch ME
        % 备用方法：使用 print
        warning('exportgraphics 失败，尝试使用 print: %s', ME.message);
        set(fig, 'PaperUnits', 'inches', 'PaperPosition', [0 0 1600/300 1200/300]);
        print(fig, fullpath, '-dpng', ['-r', num2str(dpi)]);
        fprintf('已保存 (print): %s\n', fullpath);
    end
end