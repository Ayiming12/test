%% 点电荷的电场与电位分布虚拟仿真研究
% 2026年《电磁场理论与工程应用》课程作业专用
% 固定图号+一键保存版：编号永久正确，不受操作顺序影响
% 文件名：point_charge_simulation.m
clear; clc; close all;
clear functions;

% 强制软件渲染器，解决R2023b空白窗口
set(groot, 'DefaultFigureRenderer', 'painters');
set(groot, 'DefaultFigureRendererMode', 'manual');
set(groot, 'DefaultAxesFontName', 'SimHei');
set(groot, 'DefaultTextFontName', 'SimHei');
set(groot, 'DefaultTextInterpreter', 'none');
warning('off', 'all');

%% ========== 全局统一参数 ==========
global DPI IMG_WIDTH_PX IMG_HEIGHT_PX SAVE_PATH FONT_SIZE_TITLE FONT_SIZE_LABEL LINE_WIDTH
DPI = 300;
IMG_WIDTH_PX = 1600;
IMG_HEIGHT_PX = 1200;
SAVE_PATH = './仿真图片/';
FONT_SIZE_TITLE = 14;
FONT_SIZE_LABEL = 12;
LINE_WIDTH = 1.0;

if ~exist(SAVE_PATH, 'dir')
    mkdir(SAVE_PATH);
    fprintf('✅ 已自动创建保存文件夹：%s\n', SAVE_PATH);
end

%% ========== 主菜单 ==========
fprintf('========================================\n');
fprintf('点电荷系列仿真程序（固定图号版）\n');
fprintf('========================================\n');
fprintf('【单个模型显示】\n');
fprintf('1 - 单个正点电荷\n');
fprintf('2 - 单个负点电荷\n');
fprintf('3 - 电偶极子\n');
fprintf('4 - 等量同号双电荷\n');
fprintf('5 - 无限长线电荷\n');
fprintf('----------------------------------------\n');
fprintf('【批量操作】\n');
fprintf('6 - 依次显示全部5个模型(2D+3D)\n');
fprintf('7 - 一键生成并保存所有作业图片\n');
fprintf('----------------------------------------\n');
fprintf('0 - 退出程序\n');
fprintf('========================================\n');

while true
    choice = input('请输入操作编号: ');
    if isnumeric(choice) && isscalar(choice) && choice >= 0 && choice <= 7
        break;
    end
    fprintf('❌ 无效输入！请输入0-7之间的整数。\n');
end

%% ========== 主逻辑 ==========
switch choice
    case 0
        fprintf('👋 程序已退出。\n');
        warning('on', 'all');
        return;
        
    case 1:5
        fprintf('✅ 正在显示：%s (2D)\n', get_model_name(choice));
        plot_2d_distribution(choice, false);
        input('按 Enter 显示3D模型...');
        fprintf('✅ 正在显示：%s (3D)\n', get_model_name(choice));
        plot_3d_distribution(choice, false);
        
    case 6
        for t = 1:5
            fprintf('\n✅ 正在显示模型 %d/5：%s (2D)\n', t, get_model_name(t));
            plot_2d_distribution(t, false);
            input('按 Enter 显示3D模型...');
            fprintf('✅ 正在显示模型 %d/5：%s (3D)\n', t, get_model_name(t));
            plot_3d_distribution(t, false);
            if t < 5
                input('按 Enter 继续下一个模型...');
            end
        end
        fprintf('\n🎉 全部模型显示完成。\n');
        
    case 7
        save_all_images();
        fprintf('\n🎉 所有11张期刊级图片生成完成！\n');
        fprintf('📍 保存位置：%s\n', SAVE_PATH);
        fprintf('✅ 图号永久正确，可直接插入论文\n');
end

warning('on', 'all');

%% ========== 1. 2D平面分布图（固定图号） ==========
function plot_2d_distribution(model_id, save_flag)
    global DPI IMG_WIDTH_PX IMG_HEIGHT_PX SAVE_PATH FONT_SIZE_TITLE FONT_SIZE_LABEL LINE_WIDTH
    model_name = get_model_name(model_id);
    
    % ✅ 固定2D图号：模型1=1, 模型2=3, 模型3=5, 模型4=7, 模型5=9
    fig_num_2d = 2 * (model_id - 1) + 1;
    
    x = linspace(-2, 2, 120);
    y = linspace(-2, 2, 120);
    [X, Y] = meshgrid(x, y);
    
    [V, Ex, Ey, charges, caxis_range] = calc_2d_data(model_id, X, Y);
    
    fig = figure('Visible', ~save_flag, 'Position',[100 100 IMG_WIDTH_PX IMG_HEIGHT_PX], 'Color','w');
    ax = axes('Parent', fig);
    
    contourf(ax, X, Y, V, 30, 'EdgeColor','none');
    cb = colorbar(ax);
    ylabel(cb, '电位 (V)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    
    colormap(ax, parula);
    
    if ~isempty(caxis_range)
        clim(ax, caxis_range);
    end
    
    hold(ax, 'on');
    contour(ax, X, Y, V, 20, 'k-', 'LineWidth', LINE_WIDTH);
    
    skip = 5;
    quiver(ax, X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), ...
           0.7, 'k', 'LineWidth', LINE_WIDTH);
    
    % 电荷标注
    for i = 1:length(charges.x)
        if charges.q(i) > 0
            plot(ax, charges.x(i), charges.y(i), 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
            text(ax, charges.x(i)+0.25, charges.y(i)+0.15, '+q', 'Color', 'r', ...
                 'FontSize', FONT_SIZE_LABEL, 'FontWeight', 'bold');
        elseif charges.q(i) < 0
            plot(ax, charges.x(i), charges.y(i), 'bo', 'MarkerSize', 12, 'MarkerFaceColor', 'b');
            text(ax, charges.x(i)+0.25, charges.y(i)+0.15, '-q', 'Color', 'b', ...
                 'FontSize', FONT_SIZE_LABEL, 'FontWeight', 'bold');
        else
            plot(ax, charges.x(i), charges.y(i), 'ko', 'MarkerSize', 12, 'MarkerFaceColor', 'k');
            text(ax, charges.x(i)+0.25, charges.y(i)+0.15, '$\lambda$', 'Color', 'k', ...
                 'FontSize', FONT_SIZE_LABEL, 'FontWeight', 'bold', 'Interpreter','latex');
        end
    end
    
    title(ax, sprintf('图%d %s - 2D电位云图与电场分布', fig_num_2d, model_name), ...
          'FontSize', FONT_SIZE_TITLE, 'FontWeight', 'bold', 'FontName','SimHei');
    xlabel(ax, 'x (m)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    ylabel(ax, 'y (m)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    axis(ax, 'equal');
    axis(ax, [-2 2 -2 2]);
    grid(ax, 'on');
    grid(ax, 'minor');
    
    drawnow;
    pause(0.2);
    
    if save_flag
        exportgraphics(fig, fullfile(SAVE_PATH, [model_name '_2D.png']), 'Resolution', DPI);
        close(fig);
    end
end

%% ========== 2. 3D空间分布图（固定图号） ==========
function plot_3d_distribution(model_id, save_flag)
    global DPI IMG_WIDTH_PX IMG_HEIGHT_PX SAVE_PATH FONT_SIZE_TITLE FONT_SIZE_LABEL LINE_WIDTH
    model_name = get_model_name(model_id);
    
    % ✅ 固定3D图号：模型1=2, 模型2=4, 模型3=6, 模型4=8, 模型5=10
    fig_num_3d = 2 * (model_id - 1) + 2;
    
    GRID_SIZE = 40;
    
    x = linspace(-2, 2, GRID_SIZE);
    y = linspace(-2, 2, GRID_SIZE);
    z = linspace(-2, 2, GRID_SIZE);
    [X, Y, Z] = meshgrid(x, y, z);
    
    [V, Ex, Ey, Ez, charges, iso_levels, caxis_range] = calc_3d_data(model_id, X, Y, Z);
    
    fig = figure('Visible', ~save_flag, 'Position',[200 200 IMG_WIDTH_PX IMG_HEIGHT_PX], 'Color','w');
    ax = axes('Parent', fig);
    
    hold(ax, 'on');
    axis(ax, 'equal');
    box(ax, 'on');
    colormap(ax, parula);
    clim(ax, caxis_range);
    
    % 等势面渲染
    alpha_vals = linspace(0.7, 0.2, length(iso_levels));
    color_map = parula(length(iso_levels));
    for i = 1:length(iso_levels)
        p = isosurface(X, Y, Z, V, iso_levels(i));
        if ~isempty(p.vertices) && size(p.vertices,1) > 10
            patch(ax, 'Vertices', p.vertices, 'Faces', p.faces, ...
                  'FaceColor', color_map(i,:), 'EdgeColor', 'none', ...
                  'FaceAlpha', alpha_vals(i), 'SpecularStrength', 0.1);
        end
    end
    
    % 3D电场矢量
    skip = 10;
    quiver3(ax, X(1:skip:end,1:skip:end,1:skip:end), ...
            Y(1:skip:end,1:skip:end,1:skip:end), ...
            Z(1:skip:end,1:skip:end,1:skip:end), ...
            Ex(1:skip:end,1:skip:end,1:skip:end), ...
            Ey(1:skip:end,1:skip:end,1:skip:end), ...
            Ez(1:skip:end,1:skip:end,1:skip:end), ...
            0.5, 'k', 'LineWidth', LINE_WIDTH);
    
    % 电荷标记
    for i = 1:length(charges.x)
        if charges.q(i) > 0
            plot3(ax, charges.x(i), charges.y(i), charges.z(i), 'ro', ...
                  'MarkerSize', 14, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
        elseif charges.q(i) < 0
            plot3(ax, charges.x(i), charges.y(i), charges.z(i), 'bo', ...
                  'MarkerSize', 14, 'MarkerFaceColor', 'b', 'MarkerEdgeColor', 'k');
        else
            plot3(ax, [0 0], [0 0], [-2 2], 'k-', 'LineWidth', 4);
        end
    end
    
    title(ax, sprintf('图%d %s - 3D等势面与电场分布', fig_num_3d, model_name), ...
          'FontSize', FONT_SIZE_TITLE, 'FontWeight', 'bold', 'FontName','SimHei');
    xlabel(ax, 'x (m)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    ylabel(ax, 'y (m)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    zlabel(ax, 'z (m)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    
    % 统一3D坐标轴刻度
    set(ax, 'XTick', -2:1:2, 'YTick', -2:1:2, 'ZTick', -2:1:2);
    axis(ax, [-2 2 -2 2 -2 2]);
    
    view(ax, 135, 30); 
    camlight(ax, 'headlight');
    camlight(ax, 'right');
    lighting(ax, 'gouraud');
    
    cb = colorbar(ax);
    ylabel(cb, '电位 (V)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    
    drawnow;
    pause(0.2);
    
    if save_flag
        exportgraphics(fig, fullfile(SAVE_PATH, [model_name '_3D.png']), 'Resolution', DPI);
        close(fig);
    end
end

%% ========== 3. 电位对比图（固定图号11） ==========
function plot_comparison_chart(save_flag)
    global DPI IMG_WIDTH_PX IMG_HEIGHT_PX SAVE_PATH FONT_SIZE_TITLE FONT_SIZE_LABEL
    
    x_line = linspace(0.1, 2, 1000);
    V_point = 1./x_line;
    V_line = 1/(2*pi)*log(1./x_line);
    
    fig = figure('Visible', ~save_flag, 'Position',[300 300 IMG_WIDTH_PX IMG_HEIGHT_PX], 'Color','w');
    ax = axes('Parent', fig);
    
    plot(ax, x_line, V_point, 'r-', 'LineWidth', 2.5, 'DisplayName', '点电荷 (1/r衰减)');
    hold(ax, 'on');
    plot(ax, x_line, V_line, 'b--', 'LineWidth', 2.5, 'DisplayName', '无限长线电荷 (对数衰减)');
    
    xlabel(ax, '距离 r (m)', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    ylabel(ax, '电位 V', 'FontSize', FONT_SIZE_LABEL, 'FontName','SimHei');
    title(ax, '图11 点电荷与无限长线电荷电位衰减对比', ...
          'FontSize', FONT_SIZE_TITLE, 'FontWeight', 'bold', 'FontName','SimHei');
    legend(ax, 'Location','best', 'FontSize', FONT_SIZE_LABEL, 'Box','on', 'FontName','SimHei');
    grid(ax, 'on');
    grid(ax, 'minor');
    
    drawnow;
    pause(0.2);
    
    if save_flag
        exportgraphics(fig, fullfile(SAVE_PATH, '点电荷与线电荷电位对比图.png'), 'Resolution', DPI);
        close(fig);
    end
end

%% ========== 4. 2D数据计算 ==========
function [V, Ex, Ey, charges, caxis_range] = calc_2d_data(model_id, X, Y)
    switch model_id
        case 1
            q = 1; x0 = 0; y0 = 0;
            r = hypot(X-x0, Y-y0) + eps;
            V = q ./ r;
            Ex = q*(X-x0)./r.^3;
            Ey = q*(Y-y0)./r.^3;
            charges = struct('x', x0, 'y', y0, 'q', q);
            caxis_range = [0, 35];
            
        case 2
            q = -1; x0 = 0; y0 = 0;
            r = hypot(X-x0, Y-y0) + eps;
            V = q ./ r;
            Ex = q*(X-x0)./r.^3;
            Ey = q*(Y-y0)./r.^3;
            charges = struct('x', x0, 'y', y0, 'q', q);
            caxis_range = [-35, 0];
            
        case 3
            q = 1; d = 0.6;
            xp = -d/2; yp = 0; xn = d/2; yn = 0;
            rp = hypot(X-xp, Y-yp) + eps;
            rn = hypot(X-xn, Y-yn) + eps;
            V = q./rp - q./rn;
            Ex = q*(X-xp)./rp.^3 - q*(X-xn)./rn.^3;
            Ey = q*(Y-yp)./rp.^3 - q*(Y-yn)./rn.^3;
            charges = struct('x', [xp, xn], 'y', [yp, yn], 'q', [q, -q]);
            caxis_range = [-35, 35];
            
        case 4
            q = 1; d = 0.6;
            x1 = -d/2; y1 = 0; x2 = d/2; y2 = 0;
            r1 = hypot(X-x1, Y-y1) + eps;
            r2 = hypot(X-x2, Y-y2) + eps;
            V = q./r1 + q./r2;
            Ex = q*(X-x1)./r1.^3 + q*(X-x2)./r2.^3;
            Ey = q*(Y-y1)./r1.^3 + q*(Y-y2)./r2.^3;
            charges = struct('x', [x1, x2], 'y', [y1, y2], 'q', [q, q]);
            caxis_range = [0, 35];
            
        case 5
            lambda = 1; x0 = 0; y0 = 0;
            r = hypot(X-x0, Y-y0) + eps;
            V = lambda/(2*pi) * log(1./r);
            Ex = lambda/(2*pi) * (X-x0)./r.^2;
            Ey = lambda/(2*pi) * (Y-y0)./r.^2;
            charges = struct('x', x0, 'y', y0, 'q', 0);
            caxis_range = [-0.5, 0.5];
    end
end

%% ========== 5. 3D数据计算 ==========
function [V, Ex, Ey, Ez, charges, iso_levels, caxis_range] = calc_3d_data(model_id, X, Y, Z)
    switch model_id
        case 1
            q = 1; x0 = 0; y0 = 0; z0 = 0;
            r = sqrt((X-x0).^2 + (Y-y0).^2 + (Z-z0).^2) + eps;
            V = q ./ r;
            Ex = q*(X-x0)./r.^3;
            Ey = q*(Y-y0)./r.^3;
            Ez = q*(Z-z0)./r.^3;
            charges = struct('x', x0, 'y', y0, 'z', z0, 'q', q);
            iso_levels = [1, 3, 6, 10, 15, 20, 25];
            caxis_range = [0, 35];
            
        case 2
            q = -1; x0 = 0; y0 = 0; z0 = 0;
            r = sqrt((X-x0).^2 + (Y-y0).^2 + (Z-z0).^2) + eps;
            V = q ./ r;
            Ex = q*(X-x0)./r.^3;
            Ey = q*(Y-y0)./r.^3;
            Ez = q*(Z-z0)./r.^3;
            charges = struct('x', x0, 'y', y0, 'z', z0, 'q', q);
            iso_levels = [-25, -20, -15, -10, -6, -3, -1];
            caxis_range = [-35, 0];
            
        case 3
            q = 1; d = 0.6;
            xp = -d/2; yp = 0; zp = 0;
            xn = d/2; yn = 0; zn = 0;
            rp = sqrt((X-xp).^2 + (Y-yp).^2 + (Z-zp).^2) + eps;
            rn = sqrt((X-xn).^2 + (Y-yn).^2 + (Z-zn).^2) + eps;
            V = q./rp - q./rn;
            Ex = q*(X-xp)./rp.^3 - q*(X-xn)./rn.^3;
            Ey = q*(Y-yp)./rp.^3 - q*(Y-yn)./rn.^3;
            Ez = q*(Z-zp)./rp.^3 - q*(Z-zn)./rn.^3;
            charges = struct('x', [xp, xn], 'y', [yp, yn], 'z', [zp, zn], 'q', [q, -q]);
            iso_levels = [-20, -15, -10, 10, 15, 20];
            caxis_range = [-35, 35];
            
        case 4
            q = 1; d = 0.6;
            x1 = -d/2; y1 = 0; z1 = 0;
            x2 = d/2; y2 = 0; z2 = 0;
            r1 = sqrt((X-x1).^2 + (Y-y1).^2 + (Z-z1).^2) + eps;
            r2 = sqrt((X-x2).^2 + (Y-y2).^2 + (Z-z2).^2) + eps;
            V = q./r1 + q./r2;
            Ex = q*(X-x1)./r1.^3 + q*(X-x2)./r2.^3;
            Ey = q*(Y-y1)./r1.^3 + q*(Y-y2)./r2.^3;
            Ez = q*(Z-z1)./r1.^3 + q*(Z-z2)./r2.^3;
            charges = struct('x', [x1, x2], 'y', [y1, y2], 'z', [z1, z2], 'q', [q, q]);
            iso_levels = [2, 5, 8, 12, 16, 20];
            caxis_range = [0, 35];
            
        case 5
            lambda = 1; x0 = 0; y0 = 0;
            r = sqrt((X-x0).^2 + (Y-y0).^2) + eps;
            V = lambda/(2*pi) * log(1./r);
            Ex = lambda/(2*pi) * (X-x0)./r.^2;
            Ey = lambda/(2*pi) * (Y-y0)./r.^2;
            Ez = zeros(size(V));
            charges = struct('x', x0, 'y', y0, 'z', 0, 'q', 0);
            iso_levels = [-0.4, -0.25, -0.1, 0.1, 0.25, 0.4];
            caxis_range = [-0.5, 0.5];
    end
end

%% ========== 6. 一键保存所有图片 ==========
function save_all_images()
    fprintf('\n🚀 开始生成期刊级作业图片...\n');
    
    for i = 1:5
        name = get_model_name(i);
        fprintf('进度：%d/11 - 保存 %s_2D.png\n', 2*i-1, name);
        plot_2d_distribution(i, true);
        
        fprintf('进度：%d/11 - 保存 %s_3D.png\n', 2*i, name);
        plot_3d_distribution(i, true);
    end
    
    fprintf('进度：11/11 - 保存 点电荷与线电荷电位对比图.png\n');
    plot_comparison_chart(true);
end

%% ========== 7. 模型名称 ==========
function name = get_model_name(id)
    names = {'单个正点电荷', '单个负点电荷', '电偶极子', '等量同号双电荷', '无限长线电荷'};
    name = names{id};
end