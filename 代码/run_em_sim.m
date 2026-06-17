% 非交互式启动器：生成全部五种点电荷/电场仿真图片
% 运行：matlab -batch "run('E:\AI项目\代码\run_em_sim.m')"

img_width = 1600;
img_height = 1200;
dpi = 300;

base_dir = 'E:\AI项目\代码';
output_base = fullfile(base_dir, '仿真图片');
if ~exist(output_base, 'dir'), mkdir(output_base); end

fprintf('=== 点电荷电场与电位分布仿真（全部5个模型）===\n\n');

% ---- 公共参数 ----
x = linspace(-2, 2, 100);
y = linspace(-2, 2, 100);
[X, Y] = meshgrid(x, y);

% ---- 任务1：正点电荷 ----
fprintf('>>> 任务1/5: 正点电荷...\n');
q = 1; x0 = 0; y0 = 0;
r = sqrt((X-x0).^2 + (Y-y0).^2) + eps;
V = q ./ r;
Ex = q * (X-x0) ./ r.^3;
Ey = q * (Y-y0) ./ r.^3;
out = fullfile(output_base, '1_正点电荷');
if ~exist(out, 'dir'), mkdir(out); end
save_figs(X, Y, V, Ex, Ey, x0, y0, 'single', '正点电荷', out, img_width, img_height, dpi);

% ---- 任务2：负点电荷 ----
fprintf('>>> 任务2/5: 负点电荷...\n');
q = -1; x0 = 0; y0 = 0;
r = sqrt((X-x0).^2 + (Y-y0).^2) + eps;
V = q ./ r;
Ex = q * (X-x0) ./ r.^3;
Ey = q * (Y-y0) ./ r.^3;
out = fullfile(output_base, '2_负点电荷');
if ~exist(out, 'dir'), mkdir(out); end
save_figs(X, Y, V, Ex, Ey, x0, y0, 'single_neg', '负点电荷', out, img_width, img_height, dpi);

% ---- 任务3：电偶极子 ----
fprintf('>>> 任务3/5: 电偶极子...\n');
q_d = 1; d = 0.6;
xp = -d/2; xn = d/2;
rp = sqrt((X-xp).^2 + (Y-0).^2) + eps;
rn = sqrt((X-xn).^2 + (Y-0).^2) + eps;
V = q_d./rp - q_d./rn;
[Ex, Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
out = fullfile(output_base, '3_电偶极子');
if ~exist(out, 'dir'), mkdir(out); end
save_figs(X, Y, V, Ex, Ey, [xp, xn], [0, 0], 'dipole', '电偶极子', out, img_width, img_height, dpi);

% ---- 任务4：等量同号双电荷 ----
fprintf('>>> 任务4/5: 等量同号双电荷...\n');
q_s = 1; d_s = 0.6;
x1 = -d_s/2; x2 = d_s/2;
r1 = sqrt((X-x1).^2 + (Y-0).^2) + eps;
r2 = sqrt((X-x2).^2 + (Y-0).^2) + eps;
V = q_s./r1 + q_s./r2;
[Ex, Ey] = gradient(V, x(2)-x(1), y(2)-y(1));
out = fullfile(output_base, '4_同号双电荷');
if ~exist(out, 'dir'), mkdir(out); end
save_figs(X, Y, V, Ex, Ey, [x1, x2], [0, 0], 'same', '等量同号双电荷', out, img_width, img_height, dpi);

% ---- 任务5：无限长线电荷 ----
fprintf('>>> 任务5/5: 无限长线电荷...\n');
lambda = 1;
r = sqrt((X-0).^2 + (Y-0).^2) + eps;
V = -lambda/(2*pi) * log(r);
V(V>5)=5; V(V<-5)=-5;
Ex = lambda/(2*pi) * (X-0) ./ r.^2;
Ey = lambda/(2*pi) * (Y-0) ./ r.^2;
out = fullfile(output_base, '5_线电荷');
if ~exist(out, 'dir'), mkdir(out); end
save_figs_line(X, Y, V, Ex, Ey, out, img_width, img_height, dpi);

fprintf('\n=== 全部仿真完成！图片已保存至: %s ===\n', output_base);

% ==================== 辅助函数 ====================
function save_figs(X, Y, V, Ex, Ey, cx, cy, ctype, name, out_dir, w, h, dpi)
    sp = @(f, fn) print(f, fullfile(out_dir, fn), '-dpng', sprintf('-r%d', dpi));

    % 图1: 电位云图 + 等势线
    f1 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    contourf(X, Y, V, 20); colorbar; colormap(jet); hold on;
    contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
    if strcmp(ctype, 'single')
        plot(cx, cy, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    elseif strcmp(ctype, 'single_neg')
        plot(cx, cy, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    elseif strcmp(ctype, 'dipole')
        plot(cx(1), cy(1), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        plot(cx(2), cy(2), 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    elseif strcmp(ctype, 'same')
        plot(cx(1), cy(1), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        plot(cx(2), cy(2), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    end
    title([name, ' - 电位分布与等势线']);
    xlabel('x'); ylabel('y'); axis equal;
    sp(f1, '01_电位分布与等势线.png'); close(f1);

    % 图2: 电场矢量 + 等势线
    f2 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    skip = 3;
    quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'b');
    hold on;
    contour(X, Y, V, 15, 'k--', 'LineWidth', 0.8);
    if strcmp(ctype, 'single')
        plot(cx, cy, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    elseif strcmp(ctype, 'single_neg')
        plot(cx, cy, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    elseif strcmp(ctype, 'dipole')
        plot(cx(1), cy(1), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        plot(cx(2), cy(2), 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
    elseif strcmp(ctype, 'same')
        plot(cx(1), cy(1), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        plot(cx(2), cy(2), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    end
    title([name, ' - 电场矢量与等势线']);
    xlabel('x'); ylabel('y'); axis equal;
    sp(f2, '02_电场矢量与等势线.png'); close(f2);

    % 图3: 3D电位曲面
    f3 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    surf(X, Y, V, 'EdgeColor', 'none'); colormap(jet); colorbar; hold on;
    contour3(X, Y, V, 10, 'k', 'LineWidth', 0.5);
    title([name, ' - 3D电位分布']);
    xlabel('x'); ylabel('y'); zlabel('电位 V');
    view(45, 30);
    sp(f3, '03_3D电位曲面.png'); close(f3);

    % 图4: 电场径向衰减 (点电荷) 或 局部放大 (偶极子/双电荷)
    f4 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    if strcmp(ctype, 'single') || strcmp(ctype, 'single_neg')
        rv = linspace(0.1, 2, 100);
        E_r = 1 ./ rv.^2;
        plot(rv, E_r, 'r-', 'LineWidth', 2);
        xlabel('距离 r'); ylabel('|E| (1/r^2)');
        title([name, ' - 电场强度随距离衰减']);
        grid on;
        sp(f4, '04_电场径向衰减.png');
    else
        idx = X(1,:) >= -1 & X(1,:) <= 1;
        if ~any(idx), idx = 1:size(X,2); end
        Xz = X(:,idx); Yz = Y(:,idx); Exz = Ex(:,idx); Eyz = Ey(:,idx);
        skip2 = 2;
        quiver(Xz(1:skip2:end,1:skip2:end), Yz(1:skip2:end,1:skip2:end), ...
               Exz(1:skip2:end,1:skip2:end), Eyz(1:skip2:end,1:skip2:end), 1, 'b');
        hold on;
        if strcmp(ctype, 'dipole')
            plot(cx(1), cy(1), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
            plot(cx(2), cy(2), 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b');
        elseif strcmp(ctype, 'same')
            plot(cx(1), cy(1), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
            plot(cx(2), cy(2), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        end
        title([name, ' - 电场矢量局部放大([-1,1]×[-1,1])']);
        xlabel('x'); ylabel('y'); axis equal; xlim([-1,1]); ylim([-1,1]);
        sp(f4, '04_电场矢量局部放大.png');
    end
    close(f4);
end

function save_figs_line(X, Y, V, Ex, Ey, out_dir, w, h, dpi)
    sp = @(f, fn) print(f, fullfile(out_dir, fn), '-dpng', sprintf('-r%d', dpi));

    f1 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    contourf(X, Y, V, 20); colorbar; colormap(jet); hold on;
    contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
    title('无限长线电荷 - 电位分布与等势线');
    xlabel('x'); ylabel('y'); axis equal;
    sp(f1, '01_电位分布与等势线.png'); close(f1);

    f2 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    skip = 3;
    quiver(X(1:skip:end,1:skip:end), Y(1:skip:end,1:skip:end), ...
           Ex(1:skip:end,1:skip:end), Ey(1:skip:end,1:skip:end), 1.2, 'b');
    hold on;
    contour(X, Y, V, 15, 'k--', 'LineWidth', 0.8);
    title('无限长线电荷 - 电场矢量与等势线');
    xlabel('x'); ylabel('y'); axis equal;
    sp(f2, '02_电场矢量与等势线.png'); close(f2);

    f3 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    surf(X, Y, V, 'EdgeColor', 'none'); colormap(jet); colorbar; hold on;
    contour3(X, Y, V, 10, 'k', 'LineWidth', 0.5);
    title('无限长线电荷 - 3D电位分布');
    xlabel('x'); ylabel('y'); zlabel('电位 V');
    view(45, 30);
    sp(f3, '03_3D电位曲面.png'); close(f3);

    f4 = figure('Visible', 'off', 'Position', [100, 100, w, h]);
    rv = linspace(0.1, 2, 100);
    E_r = 1 ./ rv;
    plot(rv, E_r, 'r-', 'LineWidth', 2);
    xlabel('距离 r'); ylabel('|E| (1/r)');
    title('无限长线电荷 - 电场强度随距离衰减');
    grid on;
    sp(f4, '04_电场径向衰减.png'); close(f4);
end
