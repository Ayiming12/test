% 非交互式启动器：直接运行模拟模式
% 供命令行调用：matlab -batch "run('E:\AI项目\代码\run_dbd_auto.m')"

% 手动设置参数，跳过交互菜单
img_width = 1600;
img_height = 1200;
dpi = 300;
output_dir = fullfile('E:\AI项目', '代码', 'dbd_analysis_images');
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% 直接调用模拟模式的核心逻辑
% （从 dbd_signal_denoising.m 中提取的 run_simulation_mode 内容）

Fs = 10000;          % 采样率 10 kHz
T = 0.2;             % 信号时长 0.2 秒
t = (0:1/Fs:T)';
N = length(t);

voltage_levels = [20, 25, 30];
pulse_freqs = [200, 350, 500];
pulse_amps = [0.5, 0.8, 1.2];

fprintf('=== DBD放电波形去噪与频谱分析（自动模式）===\n');
fprintf('采样率 Fs = %d Hz, 时长 = %.1f s\n', Fs, T);
fprintf('电压等级 = 20/25/30 kV\n\n');

for v_idx = 1:3
    V_kv = voltage_levels(v_idx);
    f_discharge = pulse_freqs(v_idx);
    A_discharge = pulse_amps(v_idx);

    fprintf('>>> 处理 %d kV 数据...\n', V_kv);

    % 构造模拟DBD放电信号
    hum_50hz = 0.3 * sin(2 * pi * 50 * t);
    hum_harmonics = 0.1 * sin(2 * pi * 100 * t) ...
                  + 0.05 * sin(2 * pi * 150 * t) ...
                  + 0.03 * sin(2 * pi * 250 * t);

    discharge_signal = A_discharge * sin(2 * pi * f_discharge * t);
    for k = 2:8
        harmonic_amp = A_discharge * exp(-0.5 * k);
        discharge_signal = discharge_signal ...
            + harmonic_amp * sin(2 * pi * k * f_discharge * t);
    end

    rng(42 + v_idx);
    measurement_noise = 0.05 * randn(N, 1);
    raw_signal = hum_50hz + hum_harmonics + discharge_signal + measurement_noise;

    % 50 Hz 陷波滤波器
    f0 = 50; Q = 35;
    w0 = f0 / (Fs/2);
    bw = w0 / Q;
    [b_notch, a_notch] = iirnotch(w0, bw);

    % 零相位滤波
    filtered_signal = filtfilt(b_notch, a_notch, raw_signal);

    % 周期图频谱分析
    nfft = 4096;
    [Pxx_raw, f_raw] = periodogram(raw_signal, hamming(N), nfft, Fs);
    [Pxx_filt, f_filt] = periodogram(filtered_signal, hamming(N), nfft, Fs);
    Pxx_raw_dB = 10 * log10(Pxx_raw + eps);
    Pxx_filt_dB = 10 * log10(Pxx_filt + eps);

    % ---- 图A：时域波形对比 ----
    f1 = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);
    subplot(2,1,1);
    plot(t*1000, raw_signal, 'b-', 'LineWidth', 0.5);
    xlabel('时间 (ms)'); ylabel('幅值 (V)');
    title(sprintf('%d kV — 原始波形（含50 Hz工频干扰）', V_kv));
    grid on; xlim([0, 100]);
    subplot(2,1,2);
    plot(t*1000, filtered_signal, 'r-', 'LineWidth', 0.5);
    xlabel('时间 (ms)'); ylabel('幅值 (V)');
    title(sprintf('%d kV — 滤波后（50 Hz陷波+filtfilt）', V_kv));
    grid on; xlim([0, 100]);
    sgtitle(sprintf('DBD电压波形 — %d kV', V_kv));
    print(f1, fullfile(output_dir, sprintf('%dkV_01_time_domain.png', V_kv)), '-dpng', sprintf('-r%d', dpi));
    close(f1);

    % ---- 图B：频谱对比 ----
    f2 = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);
    plot(f_raw, Pxx_raw_dB, 'b-', 'LineWidth', 1.2); hold on;
    plot(f_filt, Pxx_filt_dB, 'r-', 'LineWidth', 1.2);
    xlabel('频率 (Hz)'); ylabel('功率/频率 (dB/Hz)');
    title(sprintf('%d kV — 周期图频谱对比（Hamming窗, nfft=%d）', V_kv, nfft));
    legend('原始信号', '50 Hz陷波后', 'Location', 'best');
    grid on; xlim([0, 500]);
    yl = ylim;
    line([50, 50], yl, 'Color', 'k', 'LineStyle', '--', 'LineWidth', 1.5);
    text(52, yl(2)*0.9, '50 Hz', 'FontSize', 10);
    print(f2, fullfile(output_dir, sprintf('%dkV_02_spectrum_full.png', V_kv)), '-dpng', sprintf('-r%d', dpi));
    close(f2);

    % ---- 图C：50 Hz 局部放大 ----
    f3 = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);
    plot(f_raw, Pxx_raw_dB, 'b-', 'LineWidth', 1.5); hold on;
    plot(f_filt, Pxx_filt_dB, 'r-', 'LineWidth', 1.5);
    xlabel('频率 (Hz)'); ylabel('功率/频率 (dB/Hz)');
    title(sprintf('%d kV — 50 Hz陷波局部（40~60 Hz）', V_kv));
    legend('原始', '滤波后', 'Location', 'best');
    grid on; xlim([40, 60]);
    yz = ylim;
    line([50, 50], yz, 'Color', 'k', 'LineStyle', '--', 'LineWidth', 1.5);
    print(f3, fullfile(output_dir, sprintf('%dkV_03_spectrum_zoom.png', V_kv)), '-dpng', sprintf('-r%d', dpi));
    close(f3);

    % 量化评估
    [~, idx_50hz] = min(abs(f_raw - 50));
    att_50hz = Pxx_raw_dB(idx_50hz) - Pxx_filt_dB(idx_50hz);
    exclude_band = (f_raw >= 48 & f_raw <= 52);
    energy_raw = sum(Pxx_raw(~exclude_band));
    energy_filt = sum(Pxx_filt(~exclude_band));
    energy_ret = energy_filt / energy_raw * 100;

    fprintf('  → 50 Hz 衰减量: %.1f dB\n', att_50hz);
    fprintf('  → 信号能量保留率（排除50±2 Hz）: %.1f%%\n\n', energy_ret);

    % 保存数据供汇总图使用
    save(fullfile(output_dir, sprintf('%dkV_filtered_data.mat', V_kv)), ...
        'raw_signal', 'filtered_signal', 't', 'Fs', ...
        'f_raw', 'Pxx_raw_dB', 'f_filt', 'Pxx_filt_dB');
end

% ---- 汇总对比图 ----
fprintf('>>> 生成三电压汇总对比图...\n');
f_sum = figure('Visible', 'off', 'Position', [100, 100, img_width, img_height]);
colors = {[0 0.45 0.74], [0.85 0.33 0.1], [0.93 0.69 0.13]};

for v_idx = 1:3
    V_kv = voltage_levels(v_idx);
    data = load(fullfile(output_dir, sprintf('%dkV_filtered_data.mat', V_kv)));
    subplot(3,1,v_idx);
    plot(data.f_filt, data.Pxx_filt_dB, 'Color', colors{v_idx}, 'LineWidth', 1.2);
    xlabel('频率 (Hz)'); ylabel('功率/频率 (dB/Hz)');
    title(sprintf('%d kV — 滤波后频谱', V_kv));
    grid on; xlim([0, 500]);
    hold on;
    [~, idx_peak] = max(data.Pxx_filt_dB(data.f_filt > 55));
    f_peak_idx = find(data.f_filt > 55, 1) + idx_peak - 1;
    if ~isempty(f_peak_idx) && f_peak_idx <= length(data.f_filt)
        plot(data.f_filt(f_peak_idx), data.Pxx_filt_dB(f_peak_idx), ...
            'rv', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        text(data.f_filt(f_peak_idx)+10, data.Pxx_filt_dB(f_peak_idx), ...
            sprintf('%.1f Hz', data.f_filt(f_peak_idx)), 'FontSize', 9);
    end
end
sgtitle('DBD放电滤波后频谱对比 — 20/25/30 kV（50 Hz陷波 + periodogram）');
print(f_sum, fullfile(output_dir, '00_summary_spectrum_comparison.png'), '-dpng', sprintf('-r%d', dpi));
close(f_sum);

fprintf('\n=== 全部完成！图片已保存至: %s ===\n', output_dir);
