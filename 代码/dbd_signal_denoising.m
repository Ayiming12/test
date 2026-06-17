% ============================================================
% 《电磁场理论与工程应用》课程报告 — DBD放电波形去噪与频谱分析
% 参考：MathWorks "Remove the 60 Hz Hum from a Signal" 官方教程
% 适配修改：
%   - 60 Hz → 50 Hz 陷波滤波器（中国电网工频）
%   - 支持 20/25/30 kV 三种电压下的DBD放电数据
%   - 零相位滤波 (filtfilt) + 周期图 (periodogram) 频谱对比
% 图片输出：1600×1200, 300 DPI, PNG格式
% ============================================================
clear; clc; close all;

% ==================== 全局参数 ====================
img_width = 1600;
img_height = 1200;
dpi = 300;
output_dir = 'dbd_analysis_images';
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% 保存图片辅助函数
save_png = @(fig, filename) print(fig, fullfile(output_dir, filename), ...
    '-dpng', sprintf('-r%d', dpi));

% ==================== 运行模式选择 ====================
disp('========================================');
disp('DBD放电波形去噪与频谱分析');
disp('========================================');
disp('请选择运行模式：');
disp('1 - 使用模拟DBD数据（示例验证，含50 Hz工频干扰）');
disp('2 - 从CSV文件导入实验数据');
disp('========================================');
mode = input('请输入编号(1-2): ');

if mode == 1
    run_simulation_mode(img_width, img_height, dpi, output_dir);
elseif mode == 2
    run_experiment_mode(img_width, img_height, dpi, output_dir);
else
    error('无效输入，请选择1或2');
end

fprintf('\n全部完成！图片已保存至文件夹：%s\n', output_dir);

% ============================================================
% 模式1：模拟DBD数据 —— 用于验证滤波器效果
% ============================================================
function run_simulation_mode(img_width, img_height, dpi, output_dir)
    % 重建保存图片辅助函数（函数作用域内可见）
    save_png = @(fig, fname) print(fig, fullfile(output_dir, fname), '-dpng', sprintf('-r%d', dpi));
    % 信号参数
    Fs = 10000;          % 采样率 10 kHz（DBD放电典型采样率）
    T = 0.2;             % 信号时长 0.2 秒
    t = (0:1/Fs:T)';     % 时间向量
    N = length(t);

    % 三种电压等级对应的参数（模拟不同放电强度）
    voltage_levels = [20, 25, 30];  % kV
    % 放电脉冲频率随电压升高而增大
    pulse_freqs = [200, 350, 500];  % Hz，放电主频
    % 放电脉冲幅度随电压升高而增大
    pulse_amps = [0.5, 0.8, 1.2];  % 归一化幅度

    fprintf('\n模拟DBD放电数据：\n');
    fprintf('  采样率 Fs = %d Hz\n', Fs);
    fprintf('  信号时长 = %.1f s\n', T);
    fprintf('  电压等级 = 20/25/30 kV\n\n');

    % 循环处理三种电压
    for v_idx = 1:3
        V_kv = voltage_levels(v_idx);
        f_discharge = pulse_freqs(v_idx);
        A_discharge = pulse_amps(v_idx);

        fprintf('=== 处理 %d kV 数据 ===\n', V_kv);

        % ---- 构造模拟DBD放电信号 ----
        % 成分1：工频50 Hz 背景干扰（主要噪声源）
        hum_50hz = 0.3 * sin(2 * pi * 50 * t);

        % 成分2：工频谐波（100, 150, 250 Hz）
        hum_harmonics = 0.1 * sin(2 * pi * 100 * t) ...
                      + 0.05 * sin(2 * pi * 150 * t) ...
                      + 0.03 * sin(2 * pi * 250 * t);

        % 成分3：DBD放电脉冲（微放电尖峰序列）
        % 放电脉冲由基频 + 高次谐波组成，模拟丝状放电特征
        discharge_signal = A_discharge * sin(2 * pi * f_discharge * t);
        for k = 2:8
            % 添加高次谐波（放电的非线性特征）
            harmonic_amp = A_discharge * exp(-0.5 * k);  % 指数衰减
            discharge_signal = discharge_signal ...
                + harmonic_amp * sin(2 * pi * k * f_discharge * t);
        end

        % 成分4：随机噪声（测量系统本底噪声）
        rng(42 + v_idx);  % 固定随机种子，保证可重复
        measurement_noise = 0.05 * randn(N, 1);

        % 合成原始信号
        raw_signal = hum_50hz + hum_harmonics + discharge_signal + measurement_noise;

        % ---- 步骤1：设计50 Hz IIR陷波滤波器 ----
        % 使用二阶IIR陷波器（零极点对消设计）
        f0 = 50;           % 陷波中心频率 50 Hz
        Q = 35;            % 品质因数（Q越大，陷波频带越窄，对有用信号影响越小）
        w0 = f0 / (Fs/2);  % 归一化频率
        bw = w0 / Q;       % 归一化带宽

        % 计算陷波滤波器系数
        [b_notch, a_notch] = iirnotch(w0, bw);

        % ---- 步骤2：零相位前向-反向滤波 ----
        % filtfilt 实现零相位失真滤波（比 filter 更适合波形分析）
        filtered_signal = filtfilt(b_notch, a_notch, raw_signal);

        % ---- 步骤3：频谱分析（周期图法） ----
        nfft = 4096;  % FFT点数

        % 原始信号周期图
        [Pxx_raw, f_raw] = periodogram(raw_signal, hamming(N), nfft, Fs);

        % 滤波后信号周期图
        [Pxx_filt, f_filt] = periodogram(filtered_signal, hamming(N), nfft, Fs);

        % 转换为 dB 便于观察
        Pxx_raw_dB = 10 * log10(Pxx_raw + eps);
        Pxx_filt_dB = 10 * log10(Pxx_filt + eps);

        % ---- 步骤4：绘制综合对比图 ----
        % 图A：时域波形对比（原始 vs 滤波后）
        figA = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);

        subplot(2,1,1);
        plot(t*1000, raw_signal, 'b-', 'LineWidth', 0.5);
        xlabel('时间 (ms)'); ylabel('幅值 (V)');
        title(sprintf('%d kV DBD放电 — 原始电压波形（含50 Hz工频干扰）', V_kv));
        grid on; xlim([0, 100]);  % 显示前100 ms

        subplot(2,1,2);
        plot(t*1000, filtered_signal, 'r-', 'LineWidth', 0.5);
        xlabel('时间 (ms)'); ylabel('幅值 (V)');
        title(sprintf('%d kV DBD放电 — 滤波后电压波形（50 Hz陷波 + 零相位滤波）', V_kv));
        grid on; xlim([0, 100]);

        sgtitle(sprintf('DBD放电电压波形对比 — %d kV (filtfilt零相位滤波)', V_kv));
        save_png(figA, sprintf('%dkV_01_time_domain.png', V_kv));
        close(figA);

        % 图B：频谱对比（periodogram，全频段 0~500 Hz）
        figB = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);

        plot(f_raw, Pxx_raw_dB, 'b-', 'LineWidth', 1.2); hold on;
        plot(f_filt, Pxx_filt_dB, 'r-', 'LineWidth', 1.2);
        xlabel('频率 (Hz)'); ylabel('功率/频率 (dB/Hz)');
        title(sprintf('%d kV DBD放电 — 周期图频谱对比（Hamming窗, nfft=%d）', V_kv, nfft));
        legend('原始信号', '50 Hz陷波滤波后', 'Location', 'best');
        grid on; xlim([0, 500]);

        % 标注50 Hz位置
        ylims = ylim;
        line([50, 50], ylims, 'Color', 'k', 'LineStyle', '--', 'LineWidth', 1.5);
        text(52, ylims(2)*0.9, '50 Hz', 'FontSize', 10, 'Color', 'k');

        save_png(figB, sprintf('%dkV_02_spectrum_full.png', V_kv));
        close(figB);

        % 图C：频谱局部放大（40~60 Hz，展示陷波效果）
        figC = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);

        plot(f_raw, Pxx_raw_dB, 'b-', 'LineWidth', 1.5); hold on;
        plot(f_filt, Pxx_filt_dB, 'r-', 'LineWidth', 1.5);
        xlabel('频率 (Hz)'); ylabel('功率/频率 (dB/Hz)');
        title(sprintf('%d kV DBD放电 — 50 Hz陷波局部放大（40~60 Hz）', V_kv));
        legend('原始信号', '50 Hz陷波滤波后', 'Location', 'best');
        grid on; xlim([40, 60]);

        % 标注50 Hz和滤波器凹陷
        y_zoom = ylim;
        line([50, 50], y_zoom, 'Color', 'k', 'LineStyle', '--', 'LineWidth', 1.5);

        save_png(figC, sprintf('%dkV_03_spectrum_zoom_50Hz.png', V_kv));
        close(figC);

        % ---- 步骤5：滤波效果量化评估 ----
        % 计算50 Hz处衰减量
        [~, idx_50hz] = min(abs(f_raw - 50));
        attenuation_50hz = Pxx_raw_dB(idx_50hz) - Pxx_filt_dB(idx_50hz);

        % 计算信号能量保留率（排除50±2 Hz区域）
        exclude_band = (f_raw >= 48 & f_raw <= 52);
        energy_raw = sum(Pxx_raw(~exclude_band));
        energy_filt = sum(Pxx_filt(~exclude_band));
        energy_retention = energy_filt / energy_raw * 100;

        fprintf('  → 50 Hz 衰减量: %.1f dB\n', attenuation_50hz);
        fprintf('  → 信号能量保留率（排除50±2 Hz）: %.1f%%\n\n', energy_retention);

        % 保存处理结果数据
        result_file = fullfile(output_dir, sprintf('%dkV_filtered_data.mat', V_kv));
        save(result_file, 'raw_signal', 'filtered_signal', 't', 'Fs', ...
            'f_raw', 'Pxx_raw_dB', 'f_filt', 'Pxx_filt_dB', ...
            'b_notch', 'a_notch', 'attenuation_50hz', 'energy_retention');
    end

    % ---- 步骤6：三种电压频谱汇总对比图（课程报告核心图） ----
    fig_summary = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);

    colors = {[0 0.45 0.74], [0.85 0.33 0.1], [0.93 0.69 0.13]};  % 蓝、橙、黄

    for v_idx = 1:3
        V_kv = voltage_levels(v_idx);
        % 重新加载已保存的数据
        data = load(fullfile(output_dir, sprintf('%dkV_filtered_data.mat', V_kv)));

        subplot(3,1,v_idx);
        plot(data.f_filt, data.Pxx_filt_dB, 'Color', colors{v_idx}, 'LineWidth', 1.2);
        xlabel('频率 (Hz)'); ylabel('功率/频率 (dB/Hz)');
        title(sprintf('%d kV — 滤波后频谱', V_kv));
        grid on; xlim([0, 500]);

        % 标注放电主频
        [~, idx_peak] = max(data.Pxx_filt_dB(data.f_filt > 55));  % 排除DC~55Hz
        f_peak_idx = find(data.f_filt > 55, 1) + idx_peak - 1;
        if ~isempty(f_peak_idx) && f_peak_idx <= length(data.f_filt)
            hold on;
            plot(data.f_filt(f_peak_idx), data.Pxx_filt_dB(f_peak_idx), ...
                'rv', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
            text(data.f_filt(f_peak_idx)+10, data.Pxx_filt_dB(f_peak_idx), ...
                sprintf('%.1f Hz', data.f_filt(f_peak_idx)), 'FontSize', 9);
        end
    end

    sgtitle('DBD放电滤波后频谱对比 — 20/25/30 kV（50 Hz陷波 + periodogram）');
    save_png(fig_summary, '00_summary_spectrum_comparison.png');
    close(fig_summary);

    fprintf('模拟模式完成！\n');
end

% ============================================================
% 模式2：从CSV文件导入实验数据
% ============================================================
function run_experiment_mode(img_width, img_height, dpi, output_dir)
    % 重建保存图片辅助函数
    save_png = @(fig, fname) print(fig, fullfile(output_dir, fname), '-dpng', sprintf('-r%d', dpi));
    % 提示用户选择CSV文件
    fprintf('\n请将示波器导出的CSV文件放在当前目录下。\n');
    fprintf('期望格式：第一列为时间(s)，第二列为电压(V)，第三列为电流(A)\n\n');

    voltage_levels = [20, 25, 30];
    Fs = 10000;  % 默认采样率，如果CSV中有采样率信息则覆盖

    for v_idx = 1:3
        V_kv = voltage_levels(v_idx);

        fprintf('=== 导入 %d kV 数据 ===\n', V_kv);
        filename = input(sprintf('请输入 %d kV CSV文件名（若无则按Enter跳过）: ', V_kv), 's');

        if isempty(filename)
            fprintf('  跳过 %d kV...\n\n', V_kv);
            continue;
        end

        % 读取CSV数据
        try
            data = readmatrix(filename);
            if size(data, 2) >= 2
                t = data(:, 1);        % 第一列：时间
                raw_signal = data(:, 2); % 第二列：电压
                % 如果存在电流数据（第三列），后续可扩展
                if size(data, 2) >= 3
                    current_signal = data(:, 3);
                end
            else
                warning('CSV格式不正确，至少需要时间+电压两列');
                continue;
            end

            % 估计采样率
            dt = mean(diff(t));
            Fs = 1 / dt;
            N = length(t);
            fprintf('  导入 %d 个数据点, 采样率约 %.0f Hz\n', N, Fs);

        catch ME
            warning('读取文件失败: %s', ME.message);
            continue;
        end

        % ---- 设计50 Hz陷波滤波器 ----
        f0 = 50;
        Q = 35;
        w0 = f0 / (Fs/2);
        bw = w0 / Q;
        [b_notch, a_notch] = iirnotch(w0, bw);

        % ---- 零相位滤波 ----
        filtered_signal = filtfilt(b_notch, a_notch, raw_signal);

        % ---- 周期图频谱分析 ----
        nfft = 4096;
        [Pxx_raw, f_raw] = periodogram(raw_signal, hamming(N), nfft, Fs);
        [Pxx_filt, f_filt] = periodogram(filtered_signal, hamming(N), nfft, Fs);
        Pxx_raw_dB = 10 * log10(Pxx_raw + eps);
        Pxx_filt_dB = 10 * log10(Pxx_filt + eps);

        % ---- 绘制时域波形对比 ----
        fig1 = figure('Visible', 'off', 'Position', [100, 100, 1600, 1200]);

        subplot(2,1,1);
        plot(t*1000, raw_signal, 'b-', 'LineWidth', 0.5);
        xlabel('时间 (ms)'); ylabel('电压 (V)');
        title(sprintf('%d kV — 原始信号', V_kv));
        grid on;

        subplot(2,1,2);
        plot(t*1000, filtered_signal, 'r-', 'LineWidth', 0.5);
        xlabel('时间 (ms)'); ylabel('电压 (V)');
        title(sprintf('%d kV — 50 Hz陷波滤波后', V_kv));
        grid on;

        sgtitle(sprintf('DBD放电电压波形 — %d kV（filtfilt零相位滤波）', V_kv));
        save_png(fig1, sprintf('%dkV_exp_01_time.png', V_kv));
        close(fig1);

        % ---- 绘制频谱对比 ----
        fig2 = figure('Visible', 'off', 'Position', [100, 100, 1600, 1200]);
        plot(f_raw, Pxx_raw_dB, 'b-', 'LineWidth', 1.2); hold on;
        plot(f_filt, Pxx_filt_dB, 'r-', 'LineWidth', 1.2);
        xlabel('频率 (Hz)'); ylabel('功率/频率 (dB/Hz)');
        title(sprintf('%d kV — 周期图频谱对比', V_kv));
        legend('原始', '50 Hz陷波后', 'Location', 'best');
        grid on; xlim([0, min(500, Fs/2)]);
        yl = ylim;
        line([50, 50], yl, 'Color', 'k', 'LineStyle', '--', 'LineWidth', 1.5);
        save_png(fig2, sprintf('%dkV_exp_02_spectrum.png', V_kv));
        close(fig2);

        % 保存处理后的数据
        result_file = fullfile(output_dir, sprintf('%dkV_exp_filtered.mat', V_kv));
        save(result_file, 'raw_signal', 'filtered_signal', 't', 'Fs', ...
            'f_raw', 'Pxx_raw_dB', 'f_filt', 'Pxx_filt_dB');

        fprintf('  %d kV 数据处理完成。\n\n', V_kv);
    end

    fprintf('实验数据模式完成！\n');
end
