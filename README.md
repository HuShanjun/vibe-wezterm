# WezTerm 配置说明

放置路径（三平台统一，`~` 代表用户主目录）：

| 系统 | 路径 |
| --- | --- |
| Windows | `C:\Users\<用户名>\.config\wezterm\` |
| macOS | `~/.config/wezterm/` |
| Linux | `~/.config/wezterm/` |

模块化配置，改哪个功能就打开哪个文件。保存后自动生效（自动重载已开启），也可在任何窗口按 `Ctrl+Shift+R` 手动重载。

## 新机器部署

```bash
git clone https://github.com/HuShanjun/vibe-wezterm.git ~/.config/wezterm
```

Windows PowerShell 下等价写法：

```powershell
git clone https://github.com/HuShanjun/vibe-wezterm.git "$env:USERPROFILE\.config\wezterm"
```

然后装好 WezTerm 直接启动即可，字体已随仓库带过去（`font_dirs` 指向配置目录下的 `fonts/`，无需安装到系统）。首次 clone 约 83 MB，主要是 4 个 Maple Mono NF CN 字重（80 MB）。

配置本身不含任何机器相关硬编码：入口文件按 `wezterm.config_file 所在目录 → config_dir → ~/.config/wezterm` 依次探测，取第一个含 `config/constants.lua` 的目录作为根，所以 clone 到哪个用户名下都能正确找到模块、字体和背景图。

需要版本 ≥ 20220905（用到了 `cell_width` 等选项）；更老的版本会报无效字段。

## 目录结构

```
.config/wezterm/
├── wezterm.lua           # 入口，加载下面所有模块
├── README.md
├── fonts/                # 内嵌字体，无需系统安装
│   ├── MapleMono-NF-CN-Regular.ttf
│   ├── MapleMono-NF-CN-Bold.ttf
│   ├── MapleMono-NF-CN-Italic.ttf
│   └── MapleMono-NF-CN-BoldItalic.ttf
├── images/               # 背景图 01.jpg ~ 09.jpg
└── config/
    ├── constants.lua     # 常量：配色列表、字体名、字号、回滚行数
    ├── fonts.lua         # 字体
    ├── appearance.lua    # 渲染后端 / 帧率 / 配色 / 透明度 / 内边距
    ├── window.lua        # 窗口尺寸与边框
    ├── tab_bar.lua       # 标签栏样式
    ├── cursor.lua        # 光标
    ├── shell.lua         # 默认 Shell（跨平台自动选择）
    ├── launch_menu.lua   # 启动菜单（按已安装程序自动生成）
    ├── ssh_domains.lua   # SSH 域
    ├── background.lua    # 背景图片（固定 / 随机）
    ├── hyperlink.lua     # 超链接规则
    ├── keybindings.lua   # 快捷键（Leader = Ctrl+a）
    ├── mouse.lua         # 鼠标
    ├── events.lua        # 自动重载、窗口标题
    ├── advanced.lua      # 滚动缓冲、OSC52、输入法等
    └── utils.lua         # 工具函数
```

## 快捷键（Leader = `Ctrl+a`，按完松开再按第二个键）

| 快捷键 | 功能 |
| --- | --- |
| `F11` | 全屏切换 |
| `Leader` `m` | 隐藏窗口 |
| `Leader` `n` / `w` | 新建 / 关闭标签页 |
| `Leader` `Tab` | 下一个标签页 |
| `Leader` `t` | 显示 / 隐藏标签栏 |
| `Leader` `\` / `-` | 左右分屏 / 上下分屏 |
| `Leader` + 方向键 | 切换窗格焦点 |
| `Ctrl+Shift` + 方向键 | 调整窗格大小 |
| `Ctrl+Shift` `w` | 关闭当前窗格 |
| `Leader` `/` | 搜索 |
| `Leader` `p` | 启动菜单 |
| `Leader` `Space` | 命令面板 |
| `Leader` `k` | 清除滚动缓冲区 |
| `Leader` `Home` / `End` | 跳到回滚顶部 / 底部 |
| `Leader` `c` | 复制模式（h/j/k/l 移动，y 复制） |
| `Leader` `s` | 切换配色方案 |
| `Leader` `o` | SSH 域选择 |
| `Leader` `v` | 粘贴剪贴板 |
| `Ctrl+Shift` `v` | 直接把剪贴板文本发送到终端（远程 Vim 用） |
| `Ctrl+Shift` `r` | 重载配置 |
| `Ctrl` `+` / `-` / `0` | 字号放大 / 缩小 / 复位 |

## 鼠标

- 左键选择：松开即复制到剪贴板（`Ctrl+点击` 打开链接）
- 右键：粘贴
- `Ctrl+Alt` + 左键拖动：移动窗口

## 常见修改

- **配色**：改 `config/constants.lua` 里的 `DEFAULT_COLOR_SCHEME`，或运行时按 `Leader s` 选。列表里不存在的配色名会被自动跳过并写日志，不会让配置报错。
- **字号 / 字体**：`config/constants.lua` 的 `FONT_SIZE`、`FONT_FAMILY`；换字体把 ttf 丢进 `fonts/`，再改 `FONT_FAMILY` 为字体族名。
- **透明度**：`config/appearance.lua` 的 `window_background_opacity`。
- **标题栏 / 关闭按钮**：`config/window.lua` 的 `window_decorations`。`"TITLE | RESIZE"` 保留系统标题栏（有关闭按钮）；改成 `"RESIZE"` 就是无边框，但也就没有关闭按钮了，那时要按 `Alt+F4` 或 `Leader w` 关闭。
- **背景图**：`config/background.lua` 顶部的 `options`，`enabled = false` 关掉，`random = true` 定时切换（`interval_minutes`）。
- **启动菜单**：`config/launch_menu.lua`，用 `add(menu, "名称", "可执行文件")` 追加；不存在于本机的程序会自动跳过。
- **SSH**：`config/ssh_domains.lua` 里加 `{ name = ..., remote_address = ..., username = ... }`，按 `Leader o` 连接。

## 与文章配置的差异（受本机环境与版本限制）
- **默认 Shell**：优先 nushell（`nu -l`）；找不到时 Windows 回退 `pwsh` → `powershell.exe`，Unix 回退 `zsh` → `bash`。全部用 `where` / `command -v` 探测出绝对路径再启动，不依赖 PATH 继承。
- **WSL 分发版**：本机没有安装任何 WSL 发行版，启动菜单会跳过 WSL 项；以后装了会自动出现。
- **OSC 52**：当前 WezTerm 版本（20240203）默认开启且没有 `osc52` / `allow_osc52` 配置字段，所以 `advanced.lua` 里没有设置该项，远程 Vim/Helix 直接可用。
- **渲染后端**：`appearance.lua` 使用 `WebGpu`，本机为 RTX 5070，正常。若出现黑屏/花屏，把它改成 `"OpenGL"` 即可。

## 排错

- **输入时屏幕自动向上滚一行**：不是 WezTerm 的问题，是 nushell 的 OSC 133/633 语义标记触发老版本 WezTerm 重绘缺陷。在 `config.nu` 里加：
  ```nu
  $env.config = ($env.config | upsert shell_integration.osc133 false | upsert shell_integration.osc633 false)
  ```
- **窗口没有最小化/最大化/关闭按钮**：`window_decorations` 被设成了 `"RESIZE"`，改成 `"TITLE | RESIZE"`。
- **报错 `Error opening <某个路径>.lua: os error 2`**：那个路径的配置文件被删/改名了，但已运行的窗口还在自动重载它。关掉所有 WezTerm 窗口（含托盘常驻）重开，或把该路径恢复。
- **配置文件路径的解析**：入口文件会依次探测 `wezterm.config_file` 所在目录 → `wezterm.config_dir` → `~/.config/wezterm`，取第一个包含 `config/constants.lua` 的目录作为配置根，所以从哪个入口加载都能正确找到模块、字体和背景图。
