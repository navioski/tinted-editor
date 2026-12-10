# PIXEL DESK — 像素软件界面规范

> 从 MEK.txt（mektxt.com）的界面语言里提炼出的一套**可复用、可运行**的软件 UI 规范。
> 代码与 token 均为本工作区原创：没有复制 mektxt.com 的任何 CSS、字体或素材。
> 原作的设计系统文件头写明 “not licensed for reuse”，所以这里只做**语言层面**的研究与重建。

---

## 0. 一句话

**把屏幕当成一台 1990 年的机器：1px 的线、12px 的字、2px 的抖动、按帧跳动的动画。**

三条公理，违反任何一条都会立刻“不像”：

| 公理 | 含义 | 反例 |
|---|---|---|
| **一像素** | 所有线都是 1px，所有描边都是整数像素，没有 1.5px、没有 box-shadow 模糊 | 圆角卡片、柔光阴影、渐变按钮 |
| **八的网格** | 间距只用 4/8/12/16/24/32，布局落在 8 的倍数上 | 13px 的 gap、17px 的 padding |
| **离散时间** | 动效只有 `steps()`，没有 ease；时长是帧的倍数 | `ease-in-out 250ms` 的丝滑过渡 |

---

## 1. 单位与节拍

```css
--u: 1px;      /* 一个设计像素：所有边框、角、抖动格都用它 */
--fz: 12px;    /* 字号基元 */
--lh: 18px;    /* 行高 */
```

- 间距阶梯：`4 / 8 / 12 / 16 / 24 / 32`（kit 里记作 `--s1..--s8`）。
- 抖动格：**2×2 像素**。任何网点、棋盘、半调都在 2px 的格子上。
- 帧率：把 12fps 当成基准，一帧 ≈ **83ms**。

| token | 值 | 用途 |
|---|---|---|
| `--dur-tick` | 83ms | 一个控件状态的瞬间反馈 |
| `--dur-beat` | 167ms | 菜单/对话框弹出（2 帧） |
| `--dur-bar` | 333ms | 悬停溶解、面板转场（4 帧） |
| `--ease-frames` | `steps(4, jump-start)` | 唯一的缓动函数 |

> 原则：动画不是“过渡”，是**换帧**。看起来应该像程序在逐帧重绘，而不是 CSS 在插值。

---

## 2. 颜色

颜色是**角色**，不是色号。主题只换角色值，组件不写死颜色。

```
--bg        屏幕底色          --ink        正文
--surface   抬起的表面        --ink-soft   次要文字
--line      默认的线          --ink-muted  注记 / 键帽
--line-hi   悬停的线          --ink-strong 强调文字
--accent    强调（选中、焦点）
--accent-2  强调的暗部
--good / --warn / --bad  状态
```

五套内置主题（`html[data-theme="…"]`）：

| 主题 | 底色 | 线 | 文字 | 强调 |
|---|---|---|---|---|
| `miner` 矿工（默认） | `#000000` | `#383432` | `#d3c8b9` | `#ffc982` |
| `byzantine` 拜占庭 | `#170612` | `#4c2144` | `#e6d8b8` | `#f2c75c` |
| `gameboy` 游戏机 | `#181818` | `#4a5138` | `#c5caa4` | `#dcff7d` |
| `spectrum` 光谱 | `#000000` | `#0000d7` | `#d7d7d7` | `#ffff00` |
| `paper` 纸本 | `#e8e3d5` | `#b9b19c` | `#2b2721` | `#b8323f` |

**红蓝**是这套语言的圣物，但不要滥用：`#FF0000` 前景 + `#0000FF` 背景 + 1px 黑轮廓，只留给“圣像/图版”类内容（见 `refs/red-blue-icon.webp`）。软件界面里它可以作为强调色的备选，但不要同时出现第三种饱和色。

---

## 3. 容器：px-box

一个盒子只有两层，没有 border、没有 box-shadow：

```
::before  →  1px 的线（用 mask 抠成环）
::after   →  填充（内缩 1u）
两者都被 clip-path 切成 3 级台阶的像素角
```

关键实现（`mek-ui.css` 第 4 节）：

```css
.px::before {
  inset: 0; padding: var(--u);
  mask: linear-gradient(#000 0 0) content-box, linear-gradient(#000 0 0);
  mask-composite: exclude;          /* 只留 1px 的环 */
  background-image: conic-gradient(...);  /* 4 段：线的溶解 */
  clip-path: polygon(...);          /* 台阶角，外圈 3u */
}
.px::after {
  inset: var(--u);
  background-image: conic-gradient(...);  /* 填充的溶解 */
  clip-path: polygon(...);          /* 台阶角，内圈 4u */
}
```

用法：

```html
<section class="px panel">…</section>
<button class="btn px dx primary">保存</button>
<label class="px field dx"><span class="flabel">标题</span><input></label>
```

- `.px` 只画壳；`.dx` 才有悬停溶解；`.on` / `.accent` / `.solid` 改状态。
- 按钮额外有一条 **2px 的脚**（`::after` 底部内缩 2u）：按下去时面下沉 1px，框不动。
- 角永远是台阶，不是圆角。`border-radius` 在这套语言里不存在。

---

## 4. 溶解（`--dz`）

悬停不是变色，是**线色和填充色同时被 2×2 网点替换**，分 4 帧完成：

```
dz 0    → 纯 --edge / --fill
dz .25  → 1/4 的格子换成 --edge-to
dz .5   → 一半
dz .75  → 3/4
dz 1    → 全换
```

实现是一个 4 段 `conic-gradient` + `color-mix` 的阈值，注册为 `@property --dz` 才能被 transition：

```css
--m1: clamp(0%, calc(var(--dz) * 100%), 100%);
--m2: clamp(0%, calc((var(--dz) - .25) * 100%), 100%);
…
transition: --dz 333ms steps(4, jump-start);
```

> 这套阈值来自对原作交互的观察（悬停时边框以网点方式“烧”成高亮色），代码是重新写的。

---

## 5. 字体与排版

- 字体：**Fusion Pixel 12px**（SIL OFL，`ui/fonts/`），12px 的 em 上作画。
- 因此**只使用 12 / 24 / 36 三种字号**；11px、18px 会让字形发虚。信息层级靠颜色和字距，不靠半档字号。
- 中文与英文混排：英文全大写做标签（`ENTRY 001`），中文做主体；数字用等宽（`font-variant-numeric: tabular-nums`）。
- 键帽写作 `[S]`、`[Esc]`，颜色 `--ink-muted`，属于标签的一部分。
- 小注记（`fig. 1–5`、`AD 174`、`62%`）一律 12px + muted，**不要斜体、不要下划线**。

---

## 6. 组件

| 类 | 尺寸 | 说明 |
|---|---|---|
| `.panel` > `.inner` | 内边距 8 | 页面单元；标题 `.bar` + 点线 `.spine` |
| `.bar` | 高 18 | `标题 + 副标 + 点线 + 右侧动作` |
| `.spine` | 高 6 | 48px 虚线段 + 8×5 实心 tick，循环 56px |
| `.btn` | 28 + 2 脚 | `primary` / `danger` / `ghost` / `icon` |
| `.field` | 30 | 浮动标签（`top:-7px`，背景挖出缺口） |
| `.check` / `.check.radio` | 11 盒 | 勾是 7×7 的像素 mask，不是 SVG 勾号 |
| `.switch` | 26×12 | 8×6 的方块滑块 |
| `.range` | 轨 1px | 6×10 的滑块 |
| `.row` | 24 | 选中时 `>` + `--accent-10` 底 |
| `.tab` | 18 + 2 | 1px 底线，选中 2px 强调色 |
| `.data` | 行 24 | 1px 行线，数字右对齐 |
| `.tag` | 18 | 1px 内描边 |
| `.meter` | 6 | 1px 外框，填充内缩 1px |
| `.rule` | 1 | 实线 / `.dashed` |
| `dialog.px` | 380 | 弹出 167ms，遮罩是网点 |
| `.toast` | — | 右下 40px，167ms 滑入 |
| `.tip[data-tip]` | — | 只读文本，不承载交互 |
| `.menu` | 168+ | 行前 `>` 只在悬停出现 |

代码骨架：

```html
<div class="bar"><span>档案库</span><span class="sub">ARCHIVE</span><i class="spine"></i><a class="end">[R]</a></div>
```

---

## 7. 布局语法（应用外壳）

```
┌ titlebar  28 ─────────────────────────────┐
├ menubar   26 ─────────────────────────────┤
│ ┌ 216 ┐ ┌──── 1fr ────┐ ┌ 272 ┐          │
│ │ 导航 │ │   主编辑区   │ │ 检视 │          │
│ └─────┘ └─────────────┘ └─────┘          │
├ statusbar 24 ─────────────────────────────┤
```

- 外边距 8，栏间距 8；面板内边距 8（标题占 18 + 8）。
- 三栏宽度 `216 / 1fr / 272`，在 980px 以下折叠为单栏并隐藏右栏。
- 表单的按钮行用 `.footbar` 吸底（`margin-top:auto`），永远贴在面板底部。
- 状态栏放“就绪 / 计数 / 键位提示 / 主题 / 帧率 / 时间”，右对齐用 `margin-left:auto`。

---

## 8. 四步搭一个新页面

```html
<link rel="stylesheet" href="mek-ui.css">
<html data-theme="miner">
```

1. 用 `.app` 包住 `titlebar / menubar / workspace / statusbar`。
2. 每个区块用 `.px.panel` + `.inner` + `.bar`。
3. 内容只用本规范里的组件；需要新组件时，先问“它能不能由 1px 线 + 像素角 + 网点组成”。
4. 用 `data-theme` 切主题，用 `.dx` 加交互，用 `83/167/333ms` 调节奏。

最小可运行示例：`ui/starter.html`；完整示例：`ui/index.html`。

---

## 9. 与原创的差异（诚实边界）

| 项 | 原作 | 本 kit |
|---|---|---|
| 源码 | 31 个组件 CSS，文件头声明不可复用 | 全部重写，一个 CSS 文件 |
| 字体 | Dosage Humanist / MEKZANTINE（自制，不可再分发） | Fusion Pixel 12（OFL，可商用） |
| 边框 | 静息时是点线（checkerboard edge-gap），激活才实心 | 统一 1px 实线，悬停用网点溶解到高亮 |
| 尺寸 | 站点导航按钮 35px、正文 14–16px | 桌面应用 28px 按钮、12px 正文 |
| 主题 | light/miner/gameboy/zx/pico8/byzantine/amber… | miner/byzantine/gameboy/spectrum/paper |

保留了语言里最重要的四件事：**1px 的线、台阶角、网点溶解、点线标题栏**。

---

## 10. 禁忌

- ❌ `border-radius`、模糊阴影、玻璃拟态
- ❌ 平滑缓动（`ease`、`cubic-bezier`）——只允许 `steps()`
- ❌ 11/13/18px 这类半档字号（会把像素字糊掉）
- ❌ 非整数缩放（`transform: scale(1.15)`）
- ❌ 照片、平滑渐变、抗锯齿图标
- ❌ 一个界面里出现三种以上饱和色
- ✅ 用颜色 + 字距 + 1px 线做层级
- ✅ 用网点做“灰度”
- ✅ 用键盘提示替代图标

---

## 11. 自检清单

- [ ] 每个盒子都是 1px 线 + 台阶角？
- [ ] 所有间距是 4 的倍数？
- [ ] 字号只有 12 / 24（/36）？
- [ ] 动效都是 steps、时长是 83 的倍数？
- [ ] 悬停时是网点替换，不是纯色过渡？
- [ ] 换主题后没有任何写死的颜色？
- [ ] 关掉图片，界面仍然完整可读？
