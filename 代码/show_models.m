% 极简模型显示（无保存，窗口大小自适应）
clear; clc; close all;

% 模型列表
models = {
    @() point_charge(1, 0, 0), '正点电荷';
    @() point_charge(-1, 0, 0), '负点电荷';
    @() dipole(1, 0.6), '电偶极子';
    @() two_same(1, 0.6), '等量同号双电荷';
    @() line_charge(1, 0, 0), '无限长线电荷'
};

% 交互菜单
fprintf('选择模型:\n');
for i = 1:5
    fprintf('%d - %s\n', i, models{i,2});
end
fprintf('0 - 显示全部\n');
choice = input('请输入编号(0-5): ');

if choice == 0
    for i = 1:5
        show_model(models{i,1}, models{i,2});
        if i < 5, input('按 Enter 继续...'); end
    end
elseif ismember(choice, 1:5)
    show_model(models{choice,1}, models{choice,2});
end

function show_model(model_func, title_name)
    [X,Y,V,Ex,Ey,charges] = model_func();
    figure('Name', title_name, 'NumberTitle','off', 'Position', [100,100,1000,800]);
    contourf(X,Y,V,25); colorbar; colormap(jet); hold on;
    contour(X,Y,V,15,'k-','LineWidth',0.8);
    skip = 3;
    quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'w');
    for i = 1:length(charges.x)
        if charges.q(i) > 0
            plot(charges.x(i), charges.y(i), 'ro', 'MarkerSize',10, 'MarkerFaceColor','r');
        elseif charges.q(i) < 0
            plot(charges.x(i), charges.y(i), 'bo', 'MarkerSize',10, 'MarkerFaceColor','b');
        else
            plot(charges.x(i), charges.y(i), 'ko', 'MarkerSize',8, 'MarkerFaceColor','k');
        end
    end
    title([title_name ' - 电位(彩色) + 等势线(黑) + 电场(白)']);
    xlabel('x'); ylabel('y'); axis equal; grid on;
    drawnow;
end

function [X,Y,V,Ex,Ey,charges] = point_charge(q,x0,y0)
    x=linspace(-2,2,100); y=linspace(-2,2,100);
    [X,Y]=meshgrid(x,y); r=hypot(X-x0,Y-y0)+eps;
    V = q./r; Ex = q*(X-x0)./r.^3; Ey = q*(Y-y0)./r.^3;
    charges = struct('x',x0,'y',y0,'q',q);
end

function [X,Y,V,Ex,Ey,charges] = dipole(q,d)
    x=linspace(-2,2,100); y=linspace(-2,2,100); [X,Y]=meshgrid(x,y);
    xp=-d/2; yp=0; xn=d/2; yn=0;
    rp=hypot(X-xp,Y-yp)+eps; rn=hypot(X-xn,Y-yn)+eps;
    V = q./rp - q./rn;
    Ex = q*(X-xp)./rp.^3 - q*(X-xn)./rn.^3;
    Ey = q*(Y-yp)./rp.^3 - q*(Y-yn)./rn.^3;
    charges = struct('x',[xp,xn],'y',[yp,yn],'q',[q,-q]);
end

function [X,Y,V,Ex,Ey,charges] = two_same(q,d)
    x=linspace(-2,2,100); y=linspace(-2,2,100); [X,Y]=meshgrid(x,y);
    x1=-d/2; y1=0; x2=d/2; y2=0;
    r1=hypot(X-x1,Y-y1)+eps; r2=hypot(X-x2,Y-y2)+eps;
    V = q./r1 + q./r2;
    Ex = q*(X-x1)./r1.^3 + q*(X-x2)./r2.^3;
    Ey = q*(Y-y1)./r1.^3 + q*(Y-y2)./r2.^3;
    charges = struct('x',[x1,x2],'y',[y1,y2],'q',[q,q]);
end

function [X,Y,V,Ex,Ey,charges] = line_charge(lambda,x0,y0)
    x=linspace(-2,2,100); y=linspace(-2,2,100); [X,Y]=meshgrid(x,y);
    r=hypot(X-x0,Y-y0)+eps;
    V = lambda/(2*pi)*log(1./r);
    Ex = lambda/(2*pi)*(X-x0)./r.^2;
    Ey = lambda/(2*pi)*(Y-y0)./r.^2;
    charges = struct('x',x0,'y',y0,'q',0);
end