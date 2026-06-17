% ============================================================
% 《电磁场理论与工程应用》综合作业
% 题目1：点电荷的电场与电位分布虚拟仿真研究
% 功能：
%   1. 显示综合模型图（电位云图+等势线+电场矢量）
%   2. 自动保存4张高清图片（1600x1200, 300DPI）到对应文件夹
%   3. 保存模型数据（.mat）到对应文件夹
% 可选择单个任务或全部五个任务
% ============================================================

clear; clc; close all;

% 保存选项
save_images = true;   % 是否保存图片
save_data = true;     % 是否保存 .mat 模型数据

% 图片参数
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
disp('0 - 运行全部任务（依次显示并保存）');
disp('========================================');
choice = input('请输入编号(0-5): ');

if choice == 0
    for t = 1:5
        fprintf('\n=== 正在处理任务 %d/5 ===\n', t);
        process_task(t, img_width, img_height, dpi, save_images, save_data);
        if t < 5
            input('按 Enter 键继续下一个任务...');
        end
    end
    fprintf('\n全部任务完成！图片和模型数据已保存。\n');
elseif ismember(choice, 1:5)
    process_task(choice, img_width, img_height, dpi, save_images, save_data);
    fprintf('\n任务 %d 完成！\n', choice);
else
    error('无效输入');
end

% ---------------------------------------------------------------------
% 主处理函数：显示模型 + 保存图片和数据
function process_task(task_id, w, h, dpi, save_img, save_data)
    switch task_id
        case 1
            out_dir = 'positive_charge';
            title_name = '正点电荷';
            [X, Y, V, Ex, Ey, params] = model_positive_charge();
        case 2
            out_dir = 'negative_charge';
            title_name = '负点电荷';
            [X, Y, V, Ex, Ey, params] = model_negative_charge();
        case 3
            out_dir = 'dipole';
            title_name = '电偶极子';
            [X, Y, V, Ex, Ey, params] = model_dipole(1, 0.6);
        case 4
            out_dir = 'two_same_charges';
            title_name = '等量同号双电荷';
            [X, Y, V, Ex, Ey, params] = model_two_same(1, 0.6);
        case 5
            out_dir = 'line_charge';
            title_name = '无限长线电荷';
            [X, Y, V, Ex, Ey, params] = model_line_charge(1, 0, 0);
    end
    
    % 创建文件夹
    if (save_img || save_data) && ~exist(out_dir, 'dir')
        mkdir(out_dir);
    end
    
    % ========== 1. 保存模型数据 ==========
    if save_data
        mat_file = fullfile(out_dir, 'field_data.mat');
        save(mat_file, 'X', 'Y', 'V', 'Ex', 'Ey', 'params');
        fprintf('模型数据已保存: %s\n', mat_file);
    end
    
    % ========== 2. 保存图片（静默，不弹出图形窗口） ==========
    if save_img
        % 图1：电位云图+等势线
        f1 = figure('Visible', 'off', 'Position', [100,100,w,h]);
        contourf(X,Y,V,20); colorbar; colormap(jet); hold on;
        contour(X,Y,V,15,'k-','LineWidth',0.8);
        if isfield(params,'charge_x')
            for i=1:length(params.charge_x)
                if params.charge_q(i)>0
                    plot(params.charge_x(i),params.charge_y(i),'ro','MarkerSize',8,'MarkerFaceColor','r');
                else
                    plot(params.charge_x(i),params.charge_y(i),'bo','MarkerSize',8,'MarkerFaceColor','b');
                end
            end
        end
        title([title_name,' - 电位分布与等势线']);
        xlabel('x'); ylabel('y'); axis equal;
        print(f1, fullfile(out_dir,'01_potential_contour.png'), '-dpng', sprintf('-r%d',dpi));
        close(f1);
        
        % 图2：电场矢量+等势线
        f2 = figure('Visible','off','Position',[100,100,w,h]);
        skip=3;
        quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
               Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'b');
        hold on;
        contour(X,Y,V,15,'k--','LineWidth',0.8);
        if isfield(params,'charge_x')
            for i=1:length(params.charge_x)
                if params.charge_q(i)>0
                    plot(params.charge_x(i),params.charge_y(i),'ro','MarkerSize',8,'MarkerFaceColor','r');
                else
                    plot(params.charge_x(i),params.charge_y(i),'bo','MarkerSize',8,'MarkerFaceColor','b');
                end
            end
        end
        title([title_name,' - 电场矢量与等势线']);
        xlabel('x'); ylabel('y'); axis equal;
        print(f2, fullfile(out_dir,'02_Efield_contour.png'), '-dpng', sprintf('-r%d',dpi));
        close(f2);
        
        % 图3：3D电位曲面
        f3 = figure('Visible','off','Position',[100,100,w,h]);
        surf(X,Y,V,'EdgeColor','none'); colormap(jet); colorbar; hold on;
        contour3(X,Y,V,10,'k','LineWidth',0.5);
        title([title_name,' - 3D电位分布']);
        xlabel('x'); ylabel('y'); zlabel('电位 V');
        view(45,30);
        print(f3, fullfile(out_dir,'03_3D_potential.png'), '-dpng', sprintf('-r%d',dpi));
        close(f3);
        
        % 图4：根据任务类型
        if ismember(task_id, [1,2])      % 点电荷
            f4 = figure('Visible','off','Position',[100,100,w,h]);
            r_vals = linspace(0.1,2,100);
            E_radial = 1./r_vals.^2;
            plot(r_vals, E_radial, 'r-', 'LineWidth',2);
            xlabel('距离 r'); ylabel('|E| (1/r^2)');
            title([title_name,' - 电场径向衰减']);
            grid on;
            print(f4, fullfile(out_dir,'04_E_decay.png'), '-dpng', sprintf('-r%d',dpi));
            close(f4);
        elseif task_id == 5               % 线电荷
            f4 = figure('Visible','off','Position',[100,100,w,h]);
            r_vals = linspace(0.1,2,100);
            E_radial = 1./r_vals;
            plot(r_vals, E_radial, 'r-', 'LineWidth',2);
            xlabel('距离 r'); ylabel('|E| (1/r)');
            title([title_name,' - 电场径向衰减']);
            grid on;
            print(f4, fullfile(out_dir,'04_E_decay.png'), '-dpng', sprintf('-r%d',dpi));
            close(f4);
        else                              % 偶极子 / 同号双电荷
            f4 = figure('Visible','off','Position',[100,100,w,h]);
            idx = X(1,:) >= -1 & X(1,:) <= 1;
            if ~any(idx), idx = 1:size(X,2); end
            Xz = X(:,idx); Yz = Y(:,idx);
            Exz = Ex(:,idx); Eyz = Ey(:,idx);
            skip2 = 2;
            quiver(Xz(1:skip2:end,1:skip2:end), Yz(1:skip2:end,1:skip2:end), ...
                   Exz(1:skip2:end,1:skip2:end), Eyz(1:skip2:end,1:skip2:end), 1, 'b');
            hold on;
            if isfield(params,'charge_x')
                for i=1:length(params.charge_x)
                    if params.charge_q(i)>0
                        plot(params.charge_x(i), params.charge_y(i), 'ro', 'MarkerSize',8,'MarkerFaceColor','r');
                    else
                        plot(params.charge_x(i), params.charge_y(i), 'bo', 'MarkerSize',8,'MarkerFaceColor','b');
                    end
                end
            end
            title([title_name,' - 电场矢量局部放大']);
            xlabel('x'); ylabel('y'); axis equal; xlim([-1,1]); ylim([-1,1]);
            print(f4, fullfile(out_dir,'04_E_zoom.png'), '-dpng', sprintf('-r%d',dpi));
            close(f4);
        end
        fprintf('图片已保存至文件夹: %s\n', out_dir);
    end
    
    % ========== 3. 显示综合模型图（弹出窗口） ==========
    figure('Name', [title_name,' - 电磁场模型'], 'NumberTitle', 'off', ...
           'Position', [200, 200, 1200, 900]);
    contourf(X, Y, V, 20);
    colorbar; colormap(jet); hold on;
    contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
    skip = 3;
    quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'w');
    if isfield(params, 'charge_x')
        for i = 1:length(params.charge_x)
            if params.charge_q(i) > 0
                plot(params.charge_x(i), params.charge_y(i), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
            else
                plot(params.charge_x(i), params.charge_y(i), 'bo', 'MarkerSize', 10, 'MarkerFaceColor', 'b');
            end
        end
    end
    title([title_name, ' - 电位分布（彩色）、等势线（黑色）、电场（白色箭头）']);
    xlabel('x'); ylabel('y'); axis equal;
    grid on;
    fprintf('综合模型图已显示在屏幕上。\n');
end

% ================== 模型定义（局部函数）==================
function [X, Y, V, Ex, Ey, params] = model_positive_charge()
    q = 1; x0 = 0; y0 = 0;
    x = linspace(-2,2,100); y = linspace(-2,2,100);
    [X,Y] = meshgrid(x,y);
    r = sqrt((X-x0).^2+(Y-y0).^2)+eps;
    V = q./r;
    Ex = q*(X-x0)./r.^3;
    Ey = q*(Y-y0)./r.^3;
    params.charge_x = x0; params.charge_y = y0; params.charge_q = q;
end

function [X, Y, V, Ex, Ey, params] = model_negative_charge()
    q = -1; x0 = 0; y0 = 0;
    x = linspace(-2,2,100); y = linspace(-2,2,100);
    [X,Y] = meshgrid(x,y);
    r = sqrt((X-x0).^2+(Y-y0).^2)+eps;
    V = q./r;
    Ex = q*(X-x0)./r.^3;
    Ey = q*(Y-y0)./r.^3;
    params.charge_x = x0; params.charge_y = y0; params.charge_q = q;
end

function [X, Y, V, Ex, Ey, params] = model_dipole(q, d)
    x = linspace(-2,2,100); y = linspace(-2,2,100);
    [X,Y] = meshgrid(x,y);
    x_pos = -d/2; y_pos = 0;
    x_neg =  d/2; y_neg = 0;
    r_pos = sqrt((X-x_pos).^2+(Y-y_pos).^2)+eps;
    r_neg = sqrt((X-x_neg).^2+(Y-y_neg).^2)+eps;
    V = q./r_pos - q./r_neg;
    [Ex,Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
    params.charge_x = [x_pos, x_neg]; params.charge_y = [y_pos, y_neg]; params.charge_q = [q, -q];
end

function [X, Y, V, Ex, Ey, params] = model_two_same(q, d)
    x = linspace(-2,2,100); y = linspace(-2,2,100);
    [X,Y] = meshgrid(x,y);
    x1 = -d/2; y1 = 0;
    x2 =  d/2; y2 = 0;
    r1 = sqrt((X-x1).^2+(Y-y1).^2)+eps;
    r2 = sqrt((X-x2).^2+(Y-y2).^2)+eps;
    V = q./r1 + q./r2;
    [Ex,Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
    params.charge_x = [x1, x2]; params.charge_y = [y1, y2]; params.charge_q = [q, q];
end

function [X, Y, V, Ex, Ey, params] = model_line_charge(lambda, x0, y0)
    x = linspace(-2,2,100); y = linspace(-2,2,100);
    [X,Y] = meshgrid(x,y);
    r = sqrt((X-x0).^2+(Y-y0).^2)+eps;
    V = -lambda/(2*pi) * log(r);
    V(V>5)=5; V(V<-5)=-5;
    Ex = lambda/(2*pi)*(X-x0)./r.^2;
    Ey = lambda/(2*pi)*(Y-y0)./r.^2;
    params = [];
end