% ============================================================
% 《电磁场理论与工程应用》综合作业
% 题目1：点电荷的电场与电位分布虚拟仿真研究（仅显示模型）
% 运行后选择0，会依次显示五个模型的综合图形（电位+电场）
% 不保存任何图片或数据文件
% ============================================================

clear; clc; close all;

% 交互菜单
disp('========================================');
disp('请选择要显示的模型：');
disp('1 - 单个正点电荷');
disp('2 - 单个负点电荷');
disp('3 - 电偶极子');
disp('4 - 等量同号单位点电荷');
disp('5 - 无限长线电荷');
disp('0 - 显示全部五个模型（依次显示）');
disp('========================================');
choice = input('请输入编号(0-5): ');

if choice == 0
    for t = 1:5
        fprintf('\n=== 显示模型 %d/5 ===\n', t);
        show_model(t);
        if t < 5
            input('按 Enter 键显示下一个模型...');
        end
    end
    fprintf('\n全部五个模型已显示完毕，图形窗口保持打开。\n');
elseif ismember(choice, 1:5)
    show_model(choice);
else
    error('无效输入');
end

% ------------------------------------------------------------
% 子函数：显示单个任务的综合图形（电位云图+等势线+电场矢量）
function show_model(task_id)
    switch task_id
        case 1
            title_name = '正点电荷';
            [X, Y, V, Ex, Ey, params] = model_positive_charge();
        case 2
            title_name = '负点电荷';
            [X, Y, V, Ex, Ey, params] = model_negative_charge();
        case 3
            title_name = '电偶极子';
            [X, Y, V, Ex, Ey, params] = model_dipole(1, 0.6);
        case 4
            title_name = '等量同号双电荷';
            [X, Y, V, Ex, Ey, params] = model_two_same(1, 0.6);
        case 5
            title_name = '无限长线电荷';
            [X, Y, V, Ex, Ey, params] = model_line_charge(1, 0, 0);
    end
    
    % 创建一个图形窗口
    figure('Name', [title_name, ' - 电磁场模型'], 'NumberTitle', 'off', ...
           'Position', [100, 100, 1200, 900]);
    
    % 电位云图 + 等势线 + 电场矢量（合并显示）
    contourf(X, Y, V, 20);
    colorbar; colormap(jet); hold on;
    contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
    % 绘制电场矢量（隔点采样）
    skip = 3;
    quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'w');
    % 绘制电荷位置（如果有）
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
    fprintf('模型 "%s" 已显示在图形窗口中。\n', title_name);
end

% ================== 模型定义（与之前相同）==================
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