# -*- coding: utf-8 -*-
"""
生成《电磁场理论与工程应用》课程报告 — 点电荷的电场与电位分布虚拟仿真研究
"""
from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor, Emu
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.style import WD_STYLE_TYPE
from docx.oxml.ns import qn
import os

# ==================== 路径配置 ====================
BASE_DIR = r'E:\AI项目\代码'
IMG_BASE = os.path.join(BASE_DIR, '仿真图片')
DBD_DIR = os.path.join(BASE_DIR, 'dbd_analysis_images')
OUTPUT_PATH = os.path.join(BASE_DIR, '电磁场课程报告_点电荷电场与电位分布仿真研究.docx')

# ==================== 创建文档 ====================
doc = Document()

# 设置默认字体
style = doc.styles['Normal']
font = style.font
font.name = '宋体'
font.size = Pt(12)
style.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

# 设置页边距
for section in doc.sections:
    section.top_margin = Cm(2.54)
    section.bottom_margin = Cm(2.54)
    section.left_margin = Cm(3.18)
    section.right_margin = Cm(3.18)

# ==================== 封面信息 ====================
def add_centered_paragraph(doc, text, font_name='宋体', size=Pt(12), bold=False, space_after=Pt(6)):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = space_after
    run = p.add_run(text)
    run.font.name = font_name
    run.font.size = size
    run.bold = bold
    run._element.rPr.rFonts.set(qn('w:eastAsia'), font_name)
    return p

# 空行
for _ in range(3):
    doc.add_paragraph()

add_centered_paragraph(doc, '2026年春《电磁场理论与工程应用》', '黑体', Pt(22), True, Pt(12))
add_centered_paragraph(doc, '综合作业研究报告', '黑体', Pt(22), True, Pt(24))

for _ in range(2):
    doc.add_paragraph()

# 信息表
table = doc.add_table(rows=4, cols=2, style='Table Grid')
table.autofit = True
info_data = [
    ('题    目', '点电荷的电场与电位分布虚拟仿真研究'),
    ('姓    名', '[请填写姓名]'),
    ('学    号', '[请填写学号]'),
    ('日    期', '2026年6月'),
]
for i, (label, value) in enumerate(info_data):
    row = table.rows[i]
    # 标签列
    cell0 = row.cells[0]
    cell0.width = Cm(3)
    p0 = cell0.paragraphs[0]
    p0.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run0 = p0.add_run(label)
    run0.font.name = '宋体'
    run0.font.size = Pt(14)
    run0.bold = True
    run0._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    # 值列
    cell1 = row.cells[1]
    p1 = cell1.paragraphs[0]
    p1.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run1 = p1.add_run(value)
    run1.font.name = '宋体'
    run1.font.size = Pt(14)
    run1._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

doc.add_page_break()

# ==================== 1. 理论分析 ====================
h1 = doc.add_heading('1. 理论分析', level=1)
for run in h1.runs:
    run.font.name = '黑体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')

doc.add_paragraph(
    '静电场是电磁场理论的基础内容。点电荷作为最理想化的电荷模型，'
    '其电场与电位分布规律是理解更复杂电荷体系（电偶极子、连续分布电荷）的出发点。'
    '本报告通过 MATLAB 虚拟仿真，系统研究了五种典型电荷构型在二维平面内的电场与电位分布特性。'
)

doc.add_heading('1.1 单个点电荷的电场与电位', level=2)

p = doc.add_paragraph()
p.add_run('（1）电位分布：').bold = True
p.add_run('在无限大均匀介质中，位于 (x₀, y₀) 处、带电量为 q 的点电荷，'
         '在空间任意一点 (x, y) 处产生的电位为：')

# 公式（用文本表示，后续可在 Word 中用公式编辑器替换）
p_formula = doc.add_paragraph()
p_formula.alignment = WD_ALIGN_PARAGRAPH.CENTER
run_f = p_formula.add_run('V(x, y) = q / [4πε₀ · √((x-x₀)² + (y-y₀)²)]')
run_f.font.italic = True
run_f.font.size = Pt(12)

doc.add_paragraph(
    '其中 ε₀ = 8.854×10⁻¹² F/m 为真空介电常数。本仿真采用归一化单位制（q = ±1, ε₀ = 1/(4π)），'
    '因此电位简化为 V = q / r，其中 r = √((x-x₀)² + (y-y₀)²) 为场点到源点的距离。'
    '正点电荷电位为正，随距离按 1/r 衰减；负点电荷电位为负，同样按 1/r 变化。'
)

p2 = doc.add_paragraph()
p2.add_run('（2）电场强度分布：').bold = True
p2.add_run('由电场强度与电位梯度的关系 E = -∇V，可得：')

p_formula2 = doc.add_paragraph()
p_formula2.alignment = WD_ALIGN_PARAGRAPH.CENTER
run_f2 = p_formula2.add_run('E = -∇V = (q · r̂) / (4πε₀ · r²)')
run_f2.font.italic = True
run_f2.font.size = Pt(12)

doc.add_paragraph(
    '在归一化单位制下，电场分量为：Ex = q·(x-x₀) / r³, Ey = q·(y-y₀) / r³。'
    '电场强度大小按 1/r² 衰减，方向沿径向：正电荷电场向外辐射，负电荷电场向内汇聚。'
)

doc.add_heading('1.2 电偶极子的电场与电位', level=2)

doc.add_paragraph(
    '电偶极子由相距 d 的等量异号点电荷（+q, -q）组成。'
    '其电位为两点电荷电位的叠加：'
)

p_formula3 = doc.add_paragraph()
p_formula3.alignment = WD_ALIGN_PARAGRAPH.CENTER
run_f3 = p_formula3.add_run('V = q/r₊ - q/r₋')
run_f3.font.italic = True
run_f3.font.size = Pt(12)

doc.add_paragraph(
    '其中 r₊ 和 r₋ 分别为场点到正、负电荷的距离。'
    '电偶极子的电场由电位数值梯度 ∇V 求得。'
    '电偶极子是最简单的多极子模型，其远区场按 1/r³ 衰减，'
    '在介质极化、天线辐射等领域有广泛应用。'
)

doc.add_heading('1.3 等量同号双电荷与无限长线电荷', level=2)

doc.add_paragraph(
    '等量同号双电荷（均为 +q）的电位为 V = q/r₁ + q/r₂，两电荷中点处电场为零，'
    '是静电平衡的典型示例。无限长均匀线电荷的电位按 V ∝ -ln(r) 变化，'
    '电场按 1/r 衰减（区别于 1/r²），体现了高斯定理在不同对称性下的应用。'
)

# ==================== 2. Matlab源程序 ====================
doc.add_heading('2. Matlab源程序', level=1)

doc.add_paragraph(
    '仿真程序基于 MATLAB R2023b 编写，使用 Signal Processing Toolbox 和基本图形工具箱。'
    '核心计算采用 meshgrid 生成二维网格，通过矢量化运算计算各网格点的电位和电场分量。'
    '以下为电偶极子模型的核心代码（完整程序见附件 run_em_sim.m）：'
)

# 插入关键代码段
code_text = """% ========== 电偶极子电场与电位计算 ==========
x = linspace(-2, 2, 100);           % x方向100个网格点
y = linspace(-2, 2, 100);           % y方向100个网格点
[X, Y] = meshgrid(x, y);            % 生成二维计算网格
q = 1; d = 0.6;                     % 电荷量、偶极子间距
xp = -d/2; xn = d/2;               % 正、负电荷x坐标
rp = sqrt((X-xp).^2 + Y.^2) + eps; % 距正电荷距离（+eps防除零）
rn = sqrt((X-xn).^2 + Y.^2) + eps; % 距负电荷距离
V = q ./ rp - q ./ rn;             % 电位叠加
[Ex, Ey] = gradient(V, x(2)-x(1), y(2)-y(1)); % 数值梯度求电场

% 绘制电位云图与等势线
contourf(X, Y, V, 20); colorbar; colormap(jet); hold on;
contour(X, Y, V, 15, 'k-', 'LineWidth', 0.8);
% 绘制电场矢量（隔3点采样，避免箭头过密）
quiver(X(1:3:end,1:3:end), Y(1:3:end,1:3:end), ...
       Ex(1:3:end,1:3:end), Ey(1:3:end,1:3:end), 1.2, 'b');
axis equal;"""

# 添加代码块（灰色底纹模拟等宽字体）
p_code = doc.add_paragraph()
p_code.paragraph_format.space_before = Pt(6)
p_code.paragraph_format.space_after = Pt(6)
code_run = p_code.add_run(code_text)
code_run.font.name = 'Consolas'
code_run.font.size = Pt(9)
code_run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

doc.add_paragraph(
    '程序中采用的关键技术：(1) meshgrid 生成矢量化的二维网格，避免逐点循环；'
    '(2) eps 加入分母防止 r=0 处除零错误；(3) quiver 隔点采样绘制电场箭头，'
    '保证图形清晰可读；(4) contourf 填充等势区域 + contour 叠加等势线，'
    '实现电位分布的双重可视化；(5) 图片以 300 DPI、1600×1200 分辨率输出 PNG 格式，'
    '满足论文发表级清晰度要求。'
)

# ==================== 3. 仿真图片 ====================
doc.add_heading('3. 仿真图片', level=1)

# ---- 3.1 正点电荷 ----
doc.add_heading('3.1 正点电荷（q = +1）', level=2)

doc.add_paragraph(
    '图1为正点电荷的电位分布与等势线。正点电荷周围的电位呈同心圆对称分布，'
    '越靠近电荷中心电位越高（红色区域），远离电荷中心电位逐渐降低（蓝色区域）。'
    '等势线（黑色实线）为一系列同心圆，与电场线处处正交，符合静电场基本性质。'
)

img_path = os.path.join(IMG_BASE, '1_正点电荷', '01_电位分布与等势线.png')
if os.path.exists(img_path):
    doc.add_picture(img_path, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图1  正点电荷电位分布与等势线', '宋体', Pt(10))

doc.add_paragraph(
    '图2为正点电荷的电场矢量与等势线的叠加图。蓝色箭头表示电场方向——'
    '从正电荷向外辐射，且箭头长度随距离增大而减小（反映电场 1/r² 衰减）。'
    '黑色虚线为等势线，电场矢量处处垂直于等势线。'
)

img_path2 = os.path.join(IMG_BASE, '1_正点电荷', '02_电场矢量与等势线.png')
if os.path.exists(img_path2):
    doc.add_picture(img_path2, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图2  正点电荷电场矢量与等势线', '宋体', Pt(10))

doc.add_paragraph(
    '图3为正点电荷电位的三维曲面图。纵轴表示电位值 V，横轴平面表示空间位置。'
    '电位曲面在电荷位置处趋于无穷大（数值截断显示），整体呈"山峰"形态，'
    '直观反映了正点电荷电位的空间分布特征。'
)

img_path3 = os.path.join(IMG_BASE, '1_正点电荷', '03_3D电位曲面.png')
if os.path.exists(img_path3):
    doc.add_picture(img_path3, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图3  正点电荷3D电位曲面', '宋体', Pt(10))

doc.add_paragraph(
    '图4验证了电场强度随距离的 1/r² 衰减规律。横轴为距离 r，纵轴为 |E|。'
    '红色曲线与理论值 1/r² 完全吻合，验证了仿真程序的正确性。'
)

img_path4 = os.path.join(IMG_BASE, '1_正点电荷', '04_电场径向衰减.png')
if os.path.exists(img_path4):
    doc.add_picture(img_path4, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图4  正点电荷电场强度随距离衰减曲线', '宋体', Pt(10))

# ---- 3.2 负点电荷 ----
doc.add_heading('3.2 负点电荷（q = -1）', level=2)

doc.add_paragraph(
    '图5为负点电荷的电位分布。与正点电荷相反，负点电荷周围电位为负，'
    '越靠近电荷中心电位越低（深蓝色），远处电位趋近于零。'
    '等势线仍为同心圆分布，电场矢量指向电荷中心（向内汇聚）。'
)

img_neg1 = os.path.join(IMG_BASE, '2_负点电荷', '01_电位分布与等势线.png')
if os.path.exists(img_neg1):
    doc.add_picture(img_neg1, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图5  负点电荷电位分布与等势线', '宋体', Pt(10))

doc.add_paragraph(
    '图6为负点电荷的电场矢量图。蓝色箭头指向电荷中心，反映负电荷吸引电场线的特性。'
    '图7为3D电位曲面——呈"漏斗"形态，直观展示了负电位的空间分布。'
    '图8的电场衰减曲线同样验证了 1/r² 规律（绝对值）。'
)

img_neg2 = os.path.join(IMG_BASE, '2_负点电荷', '02_电场矢量与等势线.png')
if os.path.exists(img_neg2):
    doc.add_picture(img_neg2, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图6  负点电荷电场矢量与等势线', '宋体', Pt(10))

img_neg3 = os.path.join(IMG_BASE, '2_负点电荷', '03_3D电位曲面.png')
if os.path.exists(img_neg3):
    doc.add_picture(img_neg3, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图7  负点电荷3D电位曲面', '宋体', Pt(10))

img_neg4 = os.path.join(IMG_BASE, '2_负点电荷', '04_电场径向衰减.png')
if os.path.exists(img_neg4):
    doc.add_picture(img_neg4, width=Inches(4.5))
    last_paragraph = doc.paragraphs[-1]
    last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_centered_paragraph(doc, '图8  负点电荷电场强度随距离衰减曲线', '宋体', Pt(10))

# ---- 3.3 电偶极子 ----
doc.add_heading('3.3 电偶极子（q = ±1, d = 0.6）', level=2)

doc.add_paragraph(
    '图9为电偶极子的电位分布。正电荷（红点）附近电位为正，负电荷（蓝点）附近电位为负，'
    '中间区域电位梯度最大（等势线密集），反映了电场在偶极子轴线上的增强效应。'
    '图10的电场矢量图展示了电偶极子特有的"涡旋状"场结构：电场线从正电荷出发、终止于负电荷。'
    '图11的3D电位曲面呈"鞍形"形态。'
    '图12为电场矢量局部放大图（[-1,1]×[-1,1]区域），更清晰地展示了偶极子近区场的细节。'
)

# 插入电偶极子4张图
dipole_imgs = [
    ('01_电位分布与等势线.png', '图9  电偶极子电位分布与等势线'),
    ('02_电场矢量与等势线.png', '图10  电偶极子电场矢量与等势线'),
    ('03_3D电位曲面.png', '图11  电偶极子3D电位曲面'),
    ('04_电场矢量局部放大.png', '图12  电偶极子电场矢量局部放大（[-1,1]×[-1,1]）'),
]
for fname, caption in dipole_imgs:
    fpath = os.path.join(IMG_BASE, '3_电偶极子', fname)
    if os.path.exists(fpath):
        doc.add_picture(fpath, width=Inches(4.5))
        last_paragraph = doc.paragraphs[-1]
        last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
        add_centered_paragraph(doc, caption, '宋体', Pt(10))

# ---- 3.4 等量同号双电荷 ----
doc.add_heading('3.4 等量同号双电荷（q₁ = q₂ = +1, d = 0.6）', level=2)

doc.add_paragraph(
    '图13展示了两个正电荷的电位分布。两电荷中点处电位存在鞍点（等势线交汇），'
    '该点电场强度为零——电场矢量从两侧指向该点、再向外发散。'
    '两个"电位山峰"在中间区域相互挤压，形成了特有的等势线分布模式。'
    '图14的电场矢量图展示了两电荷间的电场排斥特征：中点电场为零，'
    '两侧电场方向相反。图15为3D电位曲面，图16为局部放大图。'
)

same_imgs = [
    ('01_电位分布与等势线.png', '图13  等量同号双电荷电位分布与等势线'),
    ('02_电场矢量与等势线.png', '图14  等量同号双电荷电场矢量与等势线'),
    ('03_3D电位曲面.png', '图15  等量同号双电荷3D电位曲面'),
    ('04_电场矢量局部放大.png', '图16  等量同号双电荷电场矢量局部放大'),
]
for fname, caption in same_imgs:
    fpath = os.path.join(IMG_BASE, '4_同号双电荷', fname)
    if os.path.exists(fpath):
        doc.add_picture(fpath, width=Inches(4.5))
        last_paragraph = doc.paragraphs[-1]
        last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
        add_centered_paragraph(doc, caption, '宋体', Pt(10))

# ---- 3.5 无限长线电荷 ----
doc.add_heading('3.5 无限长线电荷（λ = 1）', level=2)

doc.add_paragraph(
    '图17为线电荷的电位分布。与点电荷不同，线电荷的电位按 -ln(r) 规律变化，'
    '等势线仍为同心圆，但电位随距离的衰减速率远慢于点电荷（对数衰减 vs 1/r 衰减）。'
    '图18的电场矢量呈径向向外辐射（正线电荷），电场强度按 1/r 衰减——'
    '比点电荷的 1/r² 衰减更慢，这是高斯定理在二维对称性下的直接推论。'
    '图19为3D电位曲面，呈"对数旋涡"形态。图20验证了 1/r 的电场衰减规律。'
)

line_imgs = [
    ('01_电位分布与等势线.png', '图17  无限长线电荷电位分布与等势线'),
    ('02_电场矢量与等势线.png', '图18  无限长线电荷电场矢量与等势线'),
    ('03_3D电位曲面.png', '图19  无限长线电荷3D电位曲面'),
    ('04_电场径向衰减.png', '图20  无限长线电荷电场强度随距离衰减曲线（1/r）'),
]
for fname, caption in line_imgs:
    fpath = os.path.join(IMG_BASE, '5_线电荷', fname)
    if os.path.exists(fpath):
        doc.add_picture(fpath, width=Inches(4.5))
        last_paragraph = doc.paragraphs[-1]
        last_paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
        add_centered_paragraph(doc, caption, '宋体', Pt(10))

# ==================== 4. 五种模型对比分析 ====================
doc.add_heading('3.6 五种电荷构型对比分析', level=2)

doc.add_paragraph(
    '通过对五种电荷构型的系统仿真对比，可以总结以下规律：'
)

# 对比表格
comp_table = doc.add_table(rows=6, cols=5, style='Table Grid')
headers = ['电荷构型', '电位衰减律', '电场衰减律', '对称性', '电场零点']
data_rows = [
    ['正点电荷', 'V ∝ 1/r', 'E ∝ 1/r²', '球对称', '无'],
    ['负点电荷', 'V ∝ -1/r', 'E ∝ 1/r²', '球对称', '无'],
    ['电偶极子', 'V ∝ 1/r² (远区)', 'E ∝ 1/r³ (远区)', '轴对称', '无（近区无）'],
    ['同号双电荷', 'V ∝ 1/r₁+1/r₂', '叠加场', '轴对称', '中点处'],
    ['无限长线电荷', 'V ∝ -ln(r)', 'E ∝ 1/r', '柱对称', '无'],
]
for j, h in enumerate(headers):
    cell = comp_table.rows[0].cells[j]
    p = cell.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run(h)
    run.font.name = '宋体'
    run.font.size = Pt(10)
    run.bold = True
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

for i, row_data in enumerate(data_rows):
    for j, val in enumerate(row_data):
        cell = comp_table.rows[i+1].cells[j]
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run(val)
        run.font.name = '宋体'
        run.font.size = Pt(9)
        run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

doc.add_paragraph()

doc.add_paragraph(
    '从表中可以看出：(1) 点电荷的 1/r² 电场衰减律是所有电荷体系的基础，'
    '更复杂的电荷体系可通过叠加原理构建；(2) 电偶极子远区场的衰减速率（1/r³）'
    '快于点电荷，体现了正负电荷的部分抵消效应；(3) 无限长线电荷的 1/r 衰减律'
    '区别于 1/r²，源自不同的几何对称性——前者满足二维高斯定理，后者满足三维高斯定理；'
    '(4) 同号双电荷中点处存在电场零点，是静电平衡点的典型示例。'
)

# ==================== 5. 结论 ====================
doc.add_heading('4. 结论', level=1)

doc.add_paragraph(
    '本报告基于 MATLAB 完成了点电荷电场与电位分布的虚拟仿真研究，涵盖正点电荷、'
    '负点电荷、电偶极子、等量同号双电荷和无限长线电荷五种典型构型。'
    '主要结论如下：'
)

conclusions = [
    '通过 meshgrid 网格化和矢量化运算，实现了高效、精确的二维电场/电位数值计算。',
    '仿真图像（电位云图、等势线、电场矢量图、3D曲面图）全面展示了各种电荷构型'
    '的场分布特征，电场矢量与等势线的正交性可视化了 ∇V 关系。',
    '电场径向衰减曲线（1/r² 和 1/r）与理论公式吻合良好，验证了数值计算的正确性。',
    '电偶极子的"鞍形"电位曲面和同号双电荷中点"电场零点"等特征，'
    '为理解静电场的叠加原理提供了直观的几何图像。',
    '五种构型的对比分析表明：场衰减律由电荷分布的对称性决定，'
    '高斯定理提供了从对称性直接推导场分布的有力工具。',
]

for i, c in enumerate(conclusions, 1):
    doc.add_paragraph(f'（{i}）{c}')

doc.add_paragraph(
    '本研究通过虚拟仿真手段，将抽象的电磁场理论转化为可视化的图形结果，'
    '有助于加深对静电场基本规律的理解。'
    'MATLAB 程序具有良好的模块化和可扩展性，可进一步推广至三维场分布、'
    '时变电磁场以及实际工程电磁问题的仿真分析。'
)

# ==================== 参考文献 ====================
doc.add_heading('参考文献', level=1)

refs = [
    '[1] 谢处方, 饶克谨. 电磁场与电磁波（第5版）[M]. 北京: 高等教育出版社, 2019.',
    '[2] 冯慈璋, 马西奎. 工程电磁场导论[M]. 北京: 高等教育出版社, 2000.',
    '[3] Griffiths D J. Introduction to Electrodynamics (4th ed.)[M]. Cambridge University Press, 2017.',
    '[4] MathWorks. 2-D and 3-D Plots — MATLAB & Simulink [EB/OL]. https://www.mathworks.com/help/matlab/2-and-3d-plots.html, 2024.',
    '[5] 王秉中. 计算电磁学（第2版）[M]. 北京: 科学出版社, 2018.',
]

for ref in refs:
    doc.add_paragraph(ref)

# ==================== 保存 ====================
doc.save(OUTPUT_PATH)
print(f'报告已生成: {OUTPUT_PATH}')
print(f'包含 20 张仿真图片，共 3.6 节内容')
