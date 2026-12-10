# TINTED EDITOR

一个原生 macOS markdown 编辑器：文字按语义着色，界面是 1px 像素网格做的。起点是对 MEK.txt（Michael Alexander / [mektxt.com](https://mektxt.com)）视觉语言的研究，现在长成了能用的软件。

- `app/` — **TINTED EDITOR**：原生 macOS markdown 编辑器（AppKit，无 WebView / Electron）
- `STYLE.md` — 他的画（像素画、红蓝圣像、档案图版、textmode）的风格拆解
- `ui/` — 网页版像素 UI kit（同一套语言的 CSS 实现，可做参考）
- `refs/` — 研究用的参考图与截图

## 原生应用

![编辑器](refs/app-editor.png)

```bash
cd app && ./build.sh && open build/TintedEditor.app
```

细节见 [`app/README.md`](app/README.md)。

## 快速开始

```bash
cd ui
python3 -m http.server 8765
# 打开 http://127.0.0.1:8765/index.html
```

| 文件 | 说明 |
|---|---|
| `ui/index.html` | 完整示例：**PIXEL DESK · 像素档案台**（三栏应用 + 菜单 + 标签页 + 对话框 + 通知） |
| `ui/starter.html` | 最小骨架，复制它开始写自己的软件 |
| `ui/mek-ui.css` | 全部样式：token、五套主题、px-box、所有组件 |
| `ui/mek-ui.js` | 示例交互（主题 / 菜单 / 标签页 / 对话框 / 通知 / 快捷键），约 150 行 |
| `ui/UI-SPEC.md` | 规范：三条公理、颜色、几何、动效、组件尺寸、布局、禁忌、自检表 |

## 五分钟上手

```html
<html data-theme="miner">
<link rel="stylesheet" href="mek-ui.css">

<section class="px panel">
  <div class="inner">
    <div class="bar"><span>标题</span><i class="spine"></i><span class="end">[R]</span></div>

    <label class="px field dx">
      <span class="flabel">名称</span>
      <input value="未命名">
    </label>

    <div class="flex mt3">
      <button class="btn px dx">取消</button>
      <button class="btn px dx primary">确定</button>
    </div>
  </div>
</section>
```

切换主题只需改 `<html data-theme="…">`：`miner` / `byzantine` / `gameboy` / `spectrum` / `paper`。

## 这套语言的三条规矩

1. **一像素**：只有 1px 的线，台阶角，没有圆角和模糊阴影。
2. **八的网格**：间距 4/8/12/16/24/32，布局落在 8 的倍数上。
3. **离散时间**：动效只有 `steps()`，83 / 167 / 333ms；悬停是网点替换，不是变色。

## 字体

`ui/fonts/fusion-pixel-12-zh_hans.woff2` — [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font)，SIL OFL 1.1，覆盖中英文，12px em（所以字号只用 12 / 24 / 36）。许可见 `ui/fonts/OFL.txt`。

## 版权边界

MEK.txt 的设计系统源码带有 “not licensed for reuse” 声明，因此本仓库**没有**复制它的任何 CSS、字体或图片：

- 所有样式为重新实现；
- 字体换成 OFL 授权的 Fusion Pixel；
- `refs/` 里的图仅作研究记录，不用于再分发。

研究与重建：见 `ui/UI-SPEC.md` 第 9 节「与原创的差异」。

## 许可

- 本项目代码与文档：MIT（见 `LICENSE`）
- 字体：Fusion Pixel，SIL OFL 1.1（见 `app/Resources/OFL.txt`）
- `refs/` 中来自 MEK.txt 的原作与站点截图不在仓库内，也不随本项目分发
