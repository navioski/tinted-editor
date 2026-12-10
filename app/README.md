# TINTED EDITOR

一个原生 macOS markdown 编辑器。AppKit + CoreText，没有 WebView，没有 Electron，没有任何前端框架。

![编辑器](refs/app-editor.png)

## 构建与运行

```bash
cd app
./build.sh                      # → build/TintedEditor.app
open build/TintedEditor.app
```

需要 Xcode 命令行工具。`build.sh` 用 `xcrun --find swiftc` 找编译器、`xcrun --sdk macosx --show-sdk-path` 找 SDK，把模块缓存放在 `build/ModuleCache`，产物是 `.app` 目录并做 ad-hoc 签名。

直接运行二进制也行：

```bash
./build/TintedEditor.app/Contents/MacOS/TintedEditor --file ../notes/writing.md
```

## 功能

- 左栏列出当前文件夹里的 `.md` / `.markdown` / `.txt`，点一下打开；`⌘O` 选文件夹
- 中间「编辑 / 预览」两个标签，`⌘P` 或 `[1]` `[2]` 切换
- 编辑区是 NSTextView，markdown 标记实时上色：标记变暗、标题变强调色、代码块有底色、链接变强调色
- 右栏：字数 / 字符 / 行 / 阅读时长、大纲（点一下跳转）、文档信息、五套配色
- 八套主题，默认**任天堂**（白底彩色文字）；状态栏最右显示当前配色
- 菜单全部走系统菜单栏（文件 / 编辑 / 格式 / 视图 / 帮助），窗口内不再画菜单条
- `⌘S` 保存，`⌘⇧S` 另存为，`⌘N` 新建，`⌘Q` 退出
- 未保存时切换文件或新建，弹出的是自绘的像素确认框，不是系统 NSAlert

![纸本主题](refs/app-paper.png)

![预览](refs/app-preview.png)

![确认框](refs/app-confirm.png)

## 界面

界面按赛博终端重写过一遍，不再只是换色：

- 窗口四周一根 `#FF2BD6` 外框，四角 7px 刻度线，只有 `glow` 主题会画；
- 标题栏：方点 logo + 洋红 `TINTED EDITOR` + `▸ 文件名`，右侧是描边小标签 `[v0.1 · 12PX]` `[主题]`；
- 每个面板标题前有一根 3×14 的强调色竖线，副标题用次要色，尾部是点线 + 右对齐数值；
- 标签页选中项整条变强调色、底部 3px 粗下划线；
- 主按钮改为实心强调色 + 反色文字，始终带辉光；
- 右栏加了 `PHistogram`：按段落长度画的霓虹柱状图，柱子下段洋红、中段青、顶段白，每 4 行抽掉 1 行做出扫描线分节；
- 状态栏用 `│` 分段，右侧是描边主题标签 + 快捷键。

## 配色

八套主题，四浅四深。浅色是主力：

| 主题 | 底 | 强调 | 次要 | 用途 |
|---|---|---|---|---|
| 任天堂 | `#FFFFFF` | `#E60012` 红 | `#0B6ED6` 蓝 | 白底 + 高饱和彩色文字 |
| 信息 | `#F2F2F7` | `#007AFF` 蓝 | `#8E44C8` 紫 | 系统灰底，接近 iMessage |
| 樱花 | `#FFFCFD` | `#E23E86` 粉 | `#8E5BC8` 薰衣草 | 粉白，爱心 motif |
| 纸本 | `#E8E3D5` | `#B8323F` 朱 | `#7D1F28` 深朱 | 档案纸 |

深色四套：霓虹、矿工、拜占庭、游戏机（非默认）。霓虹是 `Palette.glow = true` 的主题：`Draw.box` 给 1px 边框加 6px 洋红光晕，主按钮另有一层 `#FF2BD6` 辉光；取色自赛博终端界面——洋红 `#FF2BD6`、青 `#22D3EE`、酸黄 `#FFCC33`、紫罗兰 `#A78BFA`，底色 `#0B0518`。

**彩色文字系统**：`Palette.colors` 四个槽位，依次给 H1 / H2 / H3 / 行内代码；链接用第二个槽位，正文保持近黑。底色白或浅灰，颜色只出现在文字上——这是从任天堂官网和 iMessage 学到的：底色克制，饱和色交给文字承担层级。所有彩色都不做背景块，只做前景色，所以整页不会花。

## 代码结构

| 文件 | 职责 |
|---|---|
| `Sources/Theme.swift` | 五套调色板、字体注册、字号/行高工具 |
| `Sources/PixelDraw.swift` | 像素绘图：台阶角描边、1px 线、2×2 网点、点线 spine |
| `Sources/Widgets.swift` | 控件：按钮、面板、标签页、列表、进度条、确认浮层 |
| `Sources/Markdown.swift` | 标题解析、字数统计（中英文分别计数）、预览渲染 |
| `Sources/Editor.swift` | NSTextView 子类 + 高亮器 + 预览视图 |
| `Sources/MainWindow.swift` | 三栏布局、文件读写、主题切换、状态栏、快照导出 |
| `Sources/main.swift` | AppDelegate、菜单树、命令行参数 |
| `build.sh` | 编译、打包、签名 |

## 美术规则

和 web 版 (`ui/UI-SPEC.md`) 同一套规矩，落到 AppKit 上：

1. **一像素**：所有边框 1px，用 `NSBezierPath` 画台阶角（3px 台阶），不画圆角。
2. **八的网格**：面板内边距 9px（8 + 1px 线），行高 18px，间距 4/8/12/16/24。
3. **离散时间**：悬停是 2×2 网点替换，83ms 一跳；按钮按下整体下沉 1px；没有渐变过渡。
4. **字体**：Fusion Pixel 12px（SIL OFL），只在 12 / 24 两个字号上使用，避免非整数缩放发虚。
5. **标题栏**：`title + 点线 + 右侧动作`，点线由 48px 虚线段和 8×5 短块组成。
6. **键盘提示**：按钮上写 `[S]`、`[Esc]`、`[↵]`，不用图标。

## 命令行参数

```
--file PATH        启动时打开文件
--theme KEY        miner | byzantine | gameboy | spectrum | paper
--preview          启动时停在预览标签
--snapshot PATH    渲染窗口到 PNG 后退出（用于截图/回归）
--confirm-demo     显示确认浮层（截图用）
```

## 已知限制

- 预览里的任务列表 `- [ ]` 目前按项目符号渲染，还没有换成方框字符
- 粗体在像素字体里没有独立字重，用强调色区分
- 只处理 UTF-8；大文件（> 1MB）高亮会慢，尚未做增量高亮
- 文件夹选择用的是系统 NSOpenPanel（这块没有像素化）

## 许可

代码：随本工作区。字体 Fusion Pixel 为 SIL OFL 1.1，见 `Resources/OFL.txt`。
视觉语言参考自 MEK.txt 的作品，未复制其设计系统源码或字体。
