[English](README.md) | **简体中文**

<div align="center">

<img src="docs/images/banner.png" alt="Godot CUI Banner" width="100%">

# GodotCUI

**[CUI](https://github.com/yappologistic/CUI) 立即模式 UI 库的 Godot 4.7 GDExtension 完整封装**

用 C 语言的高性能立即模式 UI 直接构建 Godot 界面 —— 完整组件生态 · 中文 CJK · 彩色 Emoji · 原生输入法 · Godot 字体互通 · 无障碍桥

![Godot](https://img.shields.io/badge/Godot-4.7%2B-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%20x86__64-0078d7?logo=windows&logoColor=white)
![C++](https://img.shields.io/badge/C%2B%2B-17-00599c?logo=cplusplus&logoColor=white)
[![CUI](https://img.shields.io/badge/CUI-master%20e81631f%20%7C%20MIT-f97316)](https://github.com/yappologistic/CUI)
![GDExtension](https://img.shields.io/badge/GDExtension-Software%20Renderer-6366f1)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Component Pages](https://img.shields.io/badge/%E7%BB%84%E4%BB%B6%E9%A1%B5-329%20%2F%2023%20%E5%A4%A7%E7%B1%BB-0ea5e9)

**[特性亮点](#特性亮点)** · **[运行截图](#运行截图)** · **[快速上手](#快速上手)** · **[组件覆盖](#组件覆盖)** · **[API 参考](#api-参考)** · **[架构设计](#架构设计)** · **[构建与测试](#构建与测试)**

</div>

---

GodotCUI 把 CUI（C 语言立即模式 UI 库）封装为标准的 Godot 节点 **`CuiView : Control`**。你既可以在 `frame_callback` 里用简洁的 GDScript 代码即时描述界面，也可以直接调用全部扩展组件方法（如 `view.line_chart(...)`、`view.table_begin(...)`）。渲染由 CUI 软件光栅器输出 RGBA 像素再贴到 `ImageTexture` 上，因此 **Forward+ / Mobile / Compatibility 三个渲染后端表现完全一致**，不依赖 Godot 2D 渲染器特性。

## 特性亮点

- **完整的 UI 组件覆盖**：CUI 的 632 个导出 C 函数中，**446 个 UI 组件函数全部可从 GDScript 调用**（40 个原生方法 + 406 个组件域函数），从基础按钮、输入框到数据网格、20+ 种图表、节点编辑器、看板、停靠工作区、代码/Markdown/富文本编辑器、AI 对话组件一应俱全。
- **329 个组件独立文档页**：内置“组件库文档”式演示应用（23 大类、329 个组件介绍页 + 1 个概览页，共 330 页），每页都有中文简介、实时可交互预览、调用示例代码与 `opts` 参数表，支持按组件名或方法名搜索过滤。
- **中文 CJK 与 Godot 字体互通**：默认加载系统 CJK 字体回退；`use_godot_fonts` 通过自定义 `cui_glyph_provider` 钩子让 Godot `TextServer`（FreeType hinting、灰度抗锯齿）提供字形位图与步进，CUI 专注布局与渲染。
- **彩色 Emoji 与区域化日期**：彩色 Emoji 直接经 Godot `TextServer`（FreeType + HarfBuzz）原生渲染系统字体（Windows `seguiemj.ttf`），支持 COLR v1 渐变与 v0 分层、复合字形与肤色/ZWJ 序列，驱动 `emoji()`、`emoji_picker` 与画布 `draw_emoji`；日历/日期选择器支持中英文 `date_locale` 与 `TranslationServer` 区域自动识别。
- **原生中文输入法（IME）**：复用 Godot IME 管线，候选窗自动跟随 CUI 光标（计入 HiDPI 拉伸缩放），预编辑文本与选区高亮叠加绘制在 CUI 画面上。
- **HiDPI 高清拉伸**：`canvas_items` + 1.25 拉伸下逻辑 1100×760 精确映射物理 1375×950，字体按物理像素栅格化，CUI 纹理像素与屏幕像素 1:1 对齐。
- **丰富的系统与编辑器能力**：文件拖放区（Windows 原生 OLE `IDropTarget` 桥自动驱动悬停高亮与精确落点）与模拟投递、系统原生文件对话框（帧内调用自动 deferred 防重入）、触控板滚动相位仲裁（区分手指滑动/惯性/鼠标滚轮以协调横向滑动行与纵向滚动）、ANSI 彩色内嵌终端、手写签名板、可缩放图像查看器/裁剪/对比、纯 CUI 自定义标题栏组件（不耦合原生窗口标志）、系统“减少动画”跟随。
- **原生无障碍桥**：可选开启 `accessibility_enabled`，把 CUI 语义快照同步到 Godot 4.7 无障碍系统（Windows AccessKit），密码字段值恒为空串保护隐私，RID 释放严格在通知外 deferred 执行。
- **健壮的即时模式生命周期与重入安全**：控件值状态按 `id` 跨帧持久并跨字体重启保留；跨 paint 数组/字符串统一进入帧寿命池（`arena_vec`/`FrameStrings`）；未闭合 begin/end 帧末自动 LIFO 补齐；回调重入移除/释放节点有 `ObjectDB` + `generation` 存活保护；在 CUI paint 回调（`cui_end_frame` 遍历中）内触发的字体重启、上下文停止、`CuiView` 同步 `free()` 或软件渲染器销毁会自动延迟到 `cui_end_frame` 返回后统一清理，杜绝遍历中 UAF。

## 运行截图

以下截图均来自仓库自带的文档式全组件演示（`godot --path .` 直接运行即可体验），物理分辨率 1375×950：

| 组件库文档概览（亮色主题） | 数据可视化：折线图、面积、标注与图例 |
| :---: | :---: |
| <img src="docs/images/overview.png" alt="组件库文档概览" width="100%"> | <img src="docs/images/line_chart.png" alt="折线图 line_chart" width="100%"> |

| 节点编辑器（暗色主题） | 虚拟化数据网格（5000 行按需构建） |
| :---: | :---: |
| <img src="docs/images/node_editor.png" alt="节点编辑器暗色模式" width="100%"> | <img src="docs/images/data_grid.png" alt="数据网格 data_grid" width="100%"> |

| AI 对话气泡（分组头像、Markdown、已读状态） | 属性检查器（两列拖拽分栏与属性控件组） |
| :---: | :---: |
| <img src="docs/images/chat_message.png" alt="AI 聊天气泡" width="100%"> | <img src="docs/images/inspector.png" alt="属性检查器 inspector" width="100%"> |

## 快速上手

### 方式一：运行仓库内置演示（推荐先看这个）

要求：Godot **4.7+**（已验证 **4.7.2**）。仓库自带已编译好的编辑器 DLL 时可直接运行：

在 **Godot Editor** 里直接打开与运行：

1. 用 Godot 4.7 项目管理器“导入 / 打开”**仓库根目录**的 `project.godot`（不要把 `demo/` 子目录作为独立项目创建或导入；`demo/` 内若出现嵌套 `project.godot`，编辑器会把整个 `demo/` 当独立子项目忽略，导致文件系统面板看不到演示文件）。
2. 左侧“文件系统”面板展开 `demo/`，双击打开 **`res://demo/main.tscn`**（根节点为 `CuiView`，脚本为 `demo/main.gd`）。
3. 按 **F5**（运行项目，主场景已配置为 `demo/main.tscn`）或 **`main.tscn` 为当前场景时按 F6** 即可运行组件文档演示（329 个组件页 + 1 个概览页）。
   - `demo/main.gd` 是运行时立即模式脚本（非 `@tool`），所以编辑器 2D 视口里预览不画 CUI 控件属于正常现象，运行游戏后正常显示。
   - 若首次打开报 `CuiView` 类不存在，先等编辑器扫描完扩展，或在编辑器里打开一次项目 / 执行一次下方的 `--import` 让 Godot 注册 `addons/cui/cui.gdextension`。

命令行方式也可直接运行：

```bash
# 首次克隆若缺少 .godot 扩展配置，先执行一次导入生成 extension_list.cfg
godot --headless --path . --import

# 启动 329 组件文档式演示窗口（等价于编辑器按 F5）
godot --path .
```

### 方式二：集成到你自己的 Godot 项目

`cui.gdextension` 通过 `res://bin/...` 引用动态库，因此请保持以下目录位置不变地复制：

1. 把本仓库的 `addons/cui/` 复制到你项目的 `addons/cui/`。
2. 把本仓库 `bin/` 下的两个 `.dll` 复制到你项目的 `res://bin/`（编辑版 `libcui_godot.windows.editor.x86_64.dll` 与发布版 `libcui_godot.windows.template_release.x86_64.dll`）。
3. 重启一次编辑器或执行 `--headless --import`，`CuiView` 会自动注册为可用节点类（也可在 GDScript 中 `ClassDB.instantiate("CuiView")` 或 `class_name` 场景节点上使用）。

### 最小可运行示例

在场景中添加一个 `CuiView` 节点并挂载脚本（或直接写脚本 `extends CuiView`），把 `frame_callback` 设为构建函数：

```gdscript
extends CuiView

var name_text := ""
var notify := true

func _ready() -> void:
	frame_callback = _build
	text_changed.connect(func(id, text): print("输入：", id, " = ", text))

func _build() -> void:
	column_begin({ "pad": 20, "gap": 12 })
	heading("你好，CUI", 1)
	secondary("这是一个 Godot Control，渲染与输入都在 CUI 中完成。")
	name_text = input("name", { "label": "姓名", "placeholder": "请输入姓名…", "text": name_text })
	notify = checkbox("notify", "启用通知", notify)
	if button("确定", { "variant": "primary", "icon": "check" }):
		print("点击了确定：", name_text)
	badge("就绪", { "tone": "success", "icon": "check" })
	progress(0.6, { "label": "进度", "show_value": true, "tone": "accent" })
	column_end()
```

> 注意：`column_begin/end` 是普通函数调用而非代码块语句，GDScript 子行不能像 Python `with` 那样额外缩进；这里按顶格顺序排列。

再试试扩展注册表里的组件（支持 `view.<短名>(...)` 直接命名调用或 `cui_call` 统一调用）：

```gdscript
func _build() -> void:
	# 直接命名方法：折线图
	line_chart("lc_demo", [
		{ "name": "营收", "values": [12, 18, 15, 24, 30, 42] },
		{ "name": "成本", "values": [8, 11, 10, 14, 16, 19] },
	], { "width": 520, "height": 200, "area": true, "smooth": true })

	# 等价写法：统一调度入口（segmented 参数为 id、选项数组、默认下标、opts）
	var seg = cui_call("segmented", ["mode_seg", ["日", "周", "月"], 0, {}])

	# begin/end 子接口同样支持（漏写 end 时帧末自动补齐，但仍建议手动成对闭合）
	var cols = [{ "title": "指标", "width": 140 }, { "title": "数值", "width": 100, "align": "right" }]
	cui_call("table_begin", ["t_demo", cols, { "striped": true }])
	for row in [["Q1", 128], ["Q2", 256]]:
		cui_call("table_row", [false])
		cui_call("table_cell_text", [str(row[0])])
		cui_call("table_cell_text", [str(row[1])])
	cui_call("table_end", [])
```

### 源码构建

要求：Windows x86_64、Godot 4.7、MinGW-w64 GCC 16.2（默认放在 `%USERPROFILE%\tools\mingw64`）、Python 3 + SCons。

```bat
build.bat                    :: 编辑器版 DLL（target=editor）
build.bat template_release   :: 发布模板版 DLL（target=template_release）
```

`build.bat` 会设置 MinGW PATH 并清理冲突的 `MINGW_PREFIX`/`MSYSTEM`，实际执行：

```
python -m SCons platform=windows target=editor arch=x86_64 use_mingw=yes
```

产物输出到 `bin/libcui_godot.windows.editor.x86_64.dll` 与 `bin/libcui_godot.windows.template_release.x86_64.dll`。首次构建会用 SCons 编译 `godot-cpp` 静态库（约几分钟），后续增量编译只重编改动的 `.cpp`。

## 组件覆盖

CUI `cui.h` 的 **632 个 `CUI_API` 函数**被严格划分为互不重叠的三部分：

| 范围 | 函数数 | 处理方式 |
| --- | ---: | --- |
| 基础组件函数 | 40 | `CuiView` 原生 ClassDB 方法封装（对应 37 个基础介绍页及签名板辅助函数，另有原生桥组件 `subviewport`） |
| UI 组件域函数 | 406 | **100% 封装**为扩展方法（405 个规范短名 + `canvas_ex` 别名，合计 410 个注册扩展方法），每个视觉组件有独立介绍页 |
| 宿主基础设施函数 | 186 | `cui_app_*` 独立窗口循环、`cui_gl_*`/`cui_gpu_*`/`cui_sw_*` 渲染后端、`cui_input_*` 输入注入、帧循环与底层缓冲加载等，由 Godot 宿主循环/输入桥/字体与图片系统替代 |

Demo 的 **23 大类 · 329 个组件页**分布如下（用左侧搜索框按中文或英文方法名过滤最方便）：

| 分类 | 页数 | 代表组件（节选） |
| --- | ---: | --- |
| 布局容器 | 12 | `column`、`row`、`box`、`scroll`、`card`、`split`、`accordion` |
| 文本排版 | 7 | `text`、`heading`、`label`、`secondary`、`muted`、`code`、`link` |
| 动作与反馈 | 4 | `button`、`icon_button`、`badge`、`progress` |
| 表单控件 | 50 | `checkbox`、`toggle`、`slider`、`select`、`input`、`color_picker`、`number`、`segmented`、`rating`、`knob`、`fader`、`otp_input`、`tag_input` |
| 图像与媒体 | 6 | `image`、`image_viewer`、`signature_pad`、`cropper`、`image_compare`、`subviewport` |
| 日期、表情与终端 | 5 | `calendar`、`date_picker`、`emoji`、`emoji_picker`、`terminal` |
| 系统集成 | 4 | `dropzone`、`file_dialog`、`title_bar`、`accessibility` |
| 菜单与弹层 | 19 | `alert`、`tooltip`、`menu`、`menu_item`、`context_menu`、`popover`、`dialog`、`sheet`、`command_palette`、`toast`、`tour` |
| 导航与工具栏 | 21 | `tabs`、`doc_tabs`、`tab_bar`、`nav_item`、`breadcrumb`、`pagination`、`stepper`、`toolbar_*`、`status_bar_*` |
| 反馈与展示 | 27 | `avatar`、`icon`、`banner`、`banner`、`empty_state`、`skeleton`、`spinner`、`metric`、`meter`、`loader`、`toc` |
| 协作与在线 | 3 | `selection_ring`、`presence`、`presence_pill` |
| 菜单与账户 | 1 | `user_menu` |
| 主题切换 | 2 | `theme_switcher`、`theme_toggle` |
| 数据列表与表格 | 26 | `table`、`data_grid`、`virtual_list`、`list_item`、`tree`、`tree_table`、`kanban`、`reorder`、`carousel`、`card_stack`、`file_browser` |
| 图表与可视化 | 28 | `line_chart`、`bar_chart`、`donut_chart`、`radar_chart`、`scatter_chart`、`candlestick`、`heatmap`、`sankey`、`funnel`、`flame_graph`、`curve_editor` |
| 文本与代码编辑 | 10 | `code_block`、`code_editor`、`markdown`、`rich_editor`、`diff_view`、`hex_view`、`json_view` |
| 开发者工具 | 21 | `api_explorer`、`blame`、`commit_graph`、`feature_flags`、`keymap`、`pipeline`、`problems`、`query_builder`、`regex_tester`、`trace_view` |
| 节点与停靠面板 | 19 | `node_editor`、`board_canvas`、`node_pins`、`node_links`、`canvas_controls`、`dock` 图标栏、`dockspace`、`dock_panel`、`dock_layout_io` |
| 属性检查与日志 | 14 | `inspector`、`inspector_group`、`prop_bool`/`int`/`float`/`color`/`text`/`enum`/`vec`、`log_view` |
| AI 与协作 | 14 | `chat_message`、`chat_composer`、`reasoning_block`、`tool_call`、`agent_plan`、`agent_status`、`model_picker`、`prompt_suggestions` |
| 语音与媒体 | 6 | `control_tile`、`now_playing`、`voice_orb`、`voice_wave`、`voice_note`、`voice_session` |
| 动效、装饰与画布 | 22 | `canvas`、`draw_*` 绘制原语、`gradient_text`、`shimmer_text`、`typewriter`、`spotlight`、`live_cursors` |
| 日程与日期 | 8 | `week_calendar`、`month_calendar`、`range_calendar`、`date_range_picker`、`gantt`、`timeline_item`、`date_utils` |

> 部分组件页的 `"cat"` 比默认域分类更细（如“主题切换”“菜单与账户”），上表按运行时实际合并后的分类如实列出。

### 扩展组件调用约定

- **两种等价调用方式**：
  - 动态命名方法：`view.line_chart("lc1", [...], {...})`。若短名与 Godot 继承方法重名（如 `draw_rect`），直接方法自动绑定为 `ui_<短名>`（如 `view.ui_draw_rect(...)`）。
  - 统一入口：`view.cui_call("line_chart", ["lc1", [...], {...}])`，兼容 `"cui_line_chart"` 前缀与 `"line_chart_ex"` 后缀别名查找。`view.get_cui_methods()` 返回全部已注册短方法名，`view.get_method_page(name)` 可反查介绍页 id。
- **命名**：`cui_foo_ex` -> `"foo"`；非 `_ex` 函数去 `cui_` 前缀；`table_begin` / `table_row` / `table_end` 等 begin/end 与行/项子接口也独立注册。
- **参数映射**：位置参数顺序对应 C 签名去掉 `cui_ctx *ui`；相邻 `(指针, count)` 合并成一个 `Array` / `Packed*Array`；末尾 `const cui_*_opts*` 统一为 `opts` Dictionary；`char *buf, size_t cap` 由内部按 `id` 持久分配的缓冲管理。
- **opts 通用类型**：颜色接受 `Color`、语义 token（`"accent"`、`"surface"` 等）或 `"#hex"`；`cui_size` 接受数字（固定点）、`"fill"`/`"grow"`、`"fit"`、`"50%"` 或 `{kind, value}`；枚举字段多数同时支持字符串名（`"top"`、`"primary"` 等）或 CUI 整数常量；图标名支持常用友好名（`"check"`、`"settings"` 等）与 CUI 图标字符串。
- **状态读写**：`float*`/`int*`/`bool*` 和文本缓冲按 `id`（或 `id + 后缀`）存于 `CuiView` 内部持久状态；状态型 handler 返回带当前值的 `Dictionary`（如 `{"value": ..., "changed": ...}`，文档页 `opts` 有精确字段说明），可用 `view.get_ui_state(key)` 读回，或用 `clear_state(id)` / `reset_states()` 重置。
- **作用域安全**：`*_begin` 会把对应 C 侧 `end` 压入 `ext_scopes`，帧末自动 LIFO 闭合漏写的作用域；`*_end` 仅在 `pop_scope` 匹配栈顶时才真正调用 C `end`。建议手动成对闭合，并避免基础容器 `box_begin` 与扩展 `begin` 交叉漏闭（两套栈分开收尾）。
- **自定义绘制画布**：`cui_call("canvas", [id, width, height, paint_callable, opts])` 的回调在 paint 阶段执行（参数 `info` 为含 `x,y,w,h,id` 的 Dictionary，窗口逻辑点坐标）。在回调里用 `view.cui_call("draw_rect", ...)`、`draw_text`、`draw_line`、`push_clip`/`pop_clip` 等绘制原语；回调内漏 `pop_clip` 会在回调返回时自动闭合。`draw_*` 的显式 `len` 一律夹到字符串真实 UTF-8 字节长度。

## 文档式演示说明

演示场景（`demo/main.tscn` + `demo/main.gd`）逻辑画布 1100×760（1.25 拉伸下物理 1375×950）：

- **目录结构**：原有 37 页定义在 `main.gd`，其余 291 个独立页来自 13 个分类脚本 `demo/cat_<domain>.gd`（通过 `EXT_CATALOG_SCRIPTS` 在 `_ready()` 的 `_load_ext_catalogs()` 中合并）。每个 `cat_*.gd` 实现 `category_name()`、`items()`、`docs()`、`preview(page_id, view)` 四个接口，用 `"cat"` 指定分组、`"methods"` 声明本页覆盖的扩展短方法名。
- **左侧导航**：宽 216 逻辑点，顶部 `search` 过滤框支持中文标题/英文方法名实时过滤，下方为按分类分组的滚动列表，当前选中项高亮。
- **顶部工具栏与状态栏**：实时切换 `dark_mode`、8 种强调色（中性/紫/蓝/绿/琥珀/橙/珊瑚/玫红）、`font_scale`（85%~130%）与 `use_godot_fonts`。底部状态栏展示最近交互事件与帧耗时等渲染指标。
- **统一文档页**：面包屑、标题、简介、实时预览卡、GDScript 代码卡、`opts` 参数双列表与底部上/下页循环跳转。右侧滚动区按页使用独立 `id`（`page_scroll_<page>`），各页独立记忆滚动位置。
- **脚本驱动**：公开 `get_page_ids()`、`go_to_page(page_id)`、`current_page`、`nav_rects`、`theme_button_rect`、`preview_rects`、`page_render_counts` 等成员，方便测试脚本直接驱动。

## 架构设计

```
Godot SceneTree / Input / IME / AccessKit / TextServer
                         |
                 CuiView : Control（src/cui_view*.cpp）
                         |  _gui_input / _notification / _process / _draw
        +----------------v--------------------------------+
        |  CuiView::Impl（PIMPL 状态栈、FrameStrings、      |
        |  arena_blocks）+ 扩展域注册表（ext_structs、       |
        |  ext_scopes、图片 / 终端 / 日志模块）             |
        +----------------+-------------------------------+
                         | C API（cui.h）
           CUI 立即模式核心（cui_begin_frame -> frame_callback -> cui_end_frame）
                         |  cui_draw_data（绘制命令列表）
           cui_sw_render 软件光栅器（多线程、增量绘制）
                         |  RGBA PackedByteArray -> Image / ImageTexture
           Control._draw() 贴图 + IME 预上屏叠加层
```

- **原生与扩展两套桥**：原生 40 个基础方法使用强类型 GDScript 签名 + 信号（`toggled`、`text_changed` 等）；扩展方法通过自定义 vararg `MethodBind`（`CuiExtMethodBind`）在 `_bind_methods` 时批量绑定到 `CuiView` 上，统一转发到 `cui_call` 查表执行 handler，既保留 `view.foo(...)` 原生手感又避免上千行重复绑定样板。
- **内存与 paint 安全**：CUI 很多组件把 opts 或数据数组指针存到 `paint_data` 直到 `cui_end_frame` 才读取绘制。扩展层所有字符串通过 `FrameStrings`（`std::deque<std::string>`）intern，所有结构体/数值数组放入 `arena_blocks`（`shared_ptr<vector<T>>`），统一在下一帧 `cui_begin_frame` 前清理，绝不在帧内 realloc，彻底避免跨 paint UAF；文本缓冲容量一律使用底层 vector 真实 `size()`。
- **源码模块化**：公开声明只在 `src/cui_view.h`（PIMPL，`struct Impl` 公开前向声明、`impl_` 私有指针），内部完整 `Impl` 在 `src/cui_view_impl.h`；原生方法按职责拆成 `cui_view_widgets_*.cpp` 等文件，扩展部分拆为 `cui_ext.h/.cpp` 核心 + 13 个 `src/cui_ext_<domain>.cpp` 领域文件（`CUI_EXT_REGISTER` 静态自注册，`get_registry()` 首用汇总）。`SConstruct` 用 `Glob("src/*.cpp")` 编译顶层所有源文件。

<details>
<summary><b>深入实现细节：Godot 字体钩子、无障碍 AccessKit 桥与 IME 坐标换算</b>（点击展开）</summary>

- **Godot 字形提供器**：`use_godot_fonts` 开启时，在 `cui_begin_frame` 前通过本地补丁 `cui_set_glyph_provider` 注册 `Impl::cb_godot_advance` / `cb_godot_bitmap` 回调 Godot 主 `TextServer`：取 `FontFile` 灰度 AA、关闭 MSDF 与 subpixel positioning、`Vector2i(px, 0)` 尺寸的位图与整数像素 advance（LA8 的 alpha 在偏移 +1），像素先存于 `Impl::glyph_scratch` 供 CUI 拷入 R8 图集；图标字体（Lucide）仍走 CUI 内置 stb_truetype。
- **无障碍桥**：开启 `accessibility_enabled` 后 `cui_semantics_enable(ui, true)`，在 `process` 完成帧后 `queue_accessibility_update()`；严格只在 `NOTIFICATION_ACCESSIBILITY_UPDATE` 内调用 `accessibility_update_*`，层级只用 `accessibility_create_sub_element` 挂在 `CuiView` 自身元素下。每批完整重推 role/name/value（密码恒空）/bounds/flags/checked 与两个动作（因为 Godot AccessKit 推送后会把 `ae->node` 置空）。所有 RID 释放统一 `DisplayServer.call_deferred("accessibility_free_element", rid)` 到通知外执行，`NOTIFICATION_ACCESSIBILITY_INVALIDATE` 时仅清本地 map。
- **IME 换算**：光标逻辑点经 `stretch_transform * global_transform_with_canvas` 转为窗口物理像素，再经窗口 `screen_transform` 转屏幕坐标调 `window_set_ime_position`；`NOTIFICATION_OS_IME_UPDATE` 读取 `DisplayServer.ime_get_text()/ime_get_selection()` 并用预编辑字体 `draw_string` 叠加绘制。
- **帧内重入保护**：`frame_callback` 后按 `ObjectDB::get_instance(vid)` 与 `generation` 检查视图/上下文未被销毁或重启。

</details>

<details>
<summary><b>补充参考：帧循环、渲染缓冲与平台桥接完整笔记</b>（点击展开）</summary>

- **源码模块化组织**：公开类声明只放在 `src/cui_view.h`（其中 `struct Impl` 仅为前向声明，`impl_` 为私有指针）。内部完整 `CuiView::Impl` 定义集中在 `src/cui_view_impl.h`（成员方法只留声明，所有方法体都在对应 `.cpp` 中以 `CuiView::Impl::方法名` 非 `inline` 形式定义一次）；通用 `Dictionary`/`Variant` 解析、枚举映射、`FrameStrings` 与颜色辅助放在 `namespace godot::cui_detail`（`cui_detail.h` 声明、`cui_detail.cpp` 定义，内部颜色 token/图标表仅留在 `cui_detail.cpp` 匿名命名空间），`cui_view_impl.h` 内用 `using namespace cui_detail` 供各拆分实现文件使用，不污染公开头。`CuiView` 自身的成员函数与 `Impl` 的函数按职责拆分在 `src/` 顶层平铺的 `cui_view*.cpp` 中（文件清单见上文目录结构）；扩展组件注册表、动态 vararg `MethodBind`（`CuiExtMethodBind`，`call` 透传参数数组到 `CuiView::cui_call`）与共享辅助放在 `src/cui_ext.h`/`cui_ext.cpp`，13 个组件域实现放在各自独立的 `src/cui_ext_<domain>.cpp` 中并通过 `CUI_EXT_REGISTER` 静态注册到全局 builder 列表（`get_registry()` 在首次使用时一次性汇总去重，无需手工维护中央方法表）。
- `CuiView::Impl`（PIMPL）持有 `cui_sw_renderer`、`cui_ctx`、RGBA 缓冲、`ImageTexture`、输入法状态、按 `id` 保存的控件状态，以及 Godot 字体桥缓存（按 CUI 字体字节指针 `font_data` 映射到 `FontFile`/`RID`，`stop()` 时清空）。
- `_enter_tree` 创建 CUI 上下文（`cui_create` + 软件渲染 iface），加载字体并注册平台回调（剪贴板、光标、文本输入矩形）；`use_godot_fonts` 开启时在首帧 `cui_begin_frame` 前通过 `cui_set_glyph_provider` 注册 Godot `TextServer` advance/bitmap 回调（`stop()`/`cui_destroy` 时随上下文销毁，位图回调返回的像素在 CUI 拷入 R8 图集前存于 `Impl::glyph_scratch`）。
- `_process`：视图可见时先调用可选的 `tick_callback.call(delta)` 并复核 `ui` 与可见性（防回调内销毁/隐藏节点重入），再按需渲染（`dirty` / `cui_needs_redraw` / `cui_next_wakeup` 定时唤醒），跳过空闲帧时累积的时间会作为下一次 `cui_begin_frame` 的 `dt`；像素尺寸与 CUI 的 `(int)(vw * scale + 0.5)` 保持一致（四舍五入后任一边小于 1 或超过 8192 时直接跳过本帧且不置 dirty，避免极端宽高比每帧无效重建）；调用 `cui_begin_frame` → `frame_callback` → 补齐未闭合容器 → `cui_end_frame`，并用 generation 计数防止回调/信号中移除节点后访问已销毁的 CUI 上下文；随后 `cui_sw_render` 直接渲染进 `PackedByteArray` 帧缓冲，只渲染脏区（增量渲染），通过 `cui_sw_last_damage` 决定是否上传纹理并 `queue_redraw()`（`Image::set_data` 仍会整帧复制到 CPU Image，再整纹理上传）。
- `_gui_input`：把 Godot 鼠标/滚轮/触摸/键盘事件映射到 `cui_input_*`；文本通过 `InputEventKey.unicode` 转 UTF-8 后调用 `cui_input_text`。
- `_notification`：处理缩放、鼠标离开、焦点、窗口焦点、可见性和 IME 更新。
- `_draw`：绘制软件渲染纹理，以及 IME 预编辑叠加层。
- 无障碍桥（可选，`accessibility_enabled`）：开启后 `cui_semantics_enable(ui, true)` 在每次 `cui_end_frame` 生成被动语义快照（字符串在下一次 `cui_end_frame` 前有效，读取时立即拷贝为 Godot `String`）。`process` 正常跑完一帧后调用 `v->queue_accessibility_update()`，Godot `SceneTree` 在无障碍启用时于 `NOTIFICATION_ACCESSIBILITY_UPDATE` 通知中回调本视图，此时才执行 `accessibility_update_*` / `accessibility_update_add_action` 并创建/更新元素。层级只用 `accessibility_create_sub_element(v->get_accessibility_element(), ...)` 挂在 `CuiView` 自身无障碍元素下（不混用 `accessibility_update_add_child`，避免 AccessKit 重建节点树时重复 push 子节点；也不直接挂窗口根，依赖 `CuiView` 原生节点本批更新推送其 `children`）。因为 AccessKit 推送完会把 `ae->node` 置空、下次 `_ensure_node` 只建空白节点并恢复 label，所以每批对全部存活子元素统一完整推送角色、名称、值（密码恒推空串）、边界、flags、checked 与两个动作。所有释放路径（消失的节点进入 `a11y_pending_free` 后由 `_process` 顶部 `flush_pending_accessibility_free()`、`stop()`、`free_all_accessibility_elements()` 即关闭开关/字体重启/析构/退出树）都不直接同步调 `accessibility_free_element`，而是对有效 RID 调 `DisplayServer.call_deferred("accessibility_free_element", rid)` 并清空 `a11y_map`/`a11y_pending_free`；长生命周期的 `DisplayServer` 在主循环稍后（`in_accessibility_update == false`）真正释放，绝不丢失句柄也不在通知内释放。若 `v->get_accessibility_element()` 无效（Dummy 后端或未初始化）或 `!accessibility_has_element(root_rid)`，通知内处理直接安全跳过。收到 `NOTIFICATION_ACCESSIBILITY_INVALIDATE` 时引擎已递归释放父元素及全部子元素，仅清空两个本地容器。字体重启 `stop()` 先 `cui_semantics_enable(ui, false)` 并 deferred 释放全部 RID，`start()` 若 `accessibility_enabled` 仍为 true 则在新 `ui` 上重新开启语义收集，后续帧重建元素。

</details>

<details>
<summary><b>项目目录结构</b>（点击展开）</summary>

```
src/                        C++ 扩展源码（扁平排布，SConstruct 按 Glob("src/*.cpp") 编译）
  cui_view.h                  公开 CuiView 类声明（唯一对外暴露头文件）
  cui_detail.h / .cpp         godot::cui_detail 通用解析/颜色/枚举/位置辅助，FrameStrings 与 opts 参数解析
  cui_view_impl.h             内部头文件：CuiView::Impl 字段与方法声明
  cui_view.cpp                生命周期/帧编排、files_dropped 桥接、_bind_methods
  cui_view_props.cpp          属性 setter/getter、状态清理、get_stats 等查询
  cui_view_lifecycle.cpp      Impl 启动/停止、上下文重启与保活、延迟销毁、平台 iface 与窗口钩子
  cui_view_fonts.cpp          字体加载（CJK/Emoji）与 Godot TextServer 字形提供器
  cui_view_render.cpp         帧调度/软件渲染/纹理上传，IME 预上屏叠加层
  cui_view_input.cpp          鼠标/触控/滚轮/键盘事件转发与通知处理
  cui_view_widgets_*.cpp      布局/表单/媒体/覆盖层原生基础封装
  cui_view_file_dialog.cpp    dropzone、文件拖放浮层、原生文件对话框封装
  cui_win_drag_drop.h/.cpp    Windows 原生 OLE IDropTarget 文件拖放悬停与精确落点（含 Win32 安全桩）
  cui_view_accessibility.cpp  CUI 语义快照到 Godot AccessKit 同步与动作回调
  cui_ext.h / .cpp            扩展注册表、动态 vararg MethodBind、cui_call、arena 池、打开作用域栈、canvas 桥
  cui_ext_<domain>.cpp        13 个领域扩展实现（forms/charts/devtools/nodes_board_dock 等）
  register_types.h/.cpp       GDExtension 入口注册
addons/cui/                 cui.gdextension（指向 res://bin/*.dll）
bin/                        预编译 DLL
demo/                       main.tscn / main.gd + 13 个领域目录脚本 cat_<domain>.gd（Demo 界面与文案为英文）
docs/images/                README banner（banner.png）与 6 张 1375×950 英文 Demo 截图
tests/                      自动化测试脚本
third_party/cui/            CUI amalgamation（cui.c / cui.h / 许可证 / VERSION / THIRD_PARTY.md）
godot-cpp/                  godot-cpp 4.7 编译期静态库
SConstruct / build.bat      构建配置与便捷脚本
```

</details>

## API 参考

`CuiView` 原生属性、方法与信号见下方折叠参考（数百个扩展组件的逐项参数与示例请直接在演示应用对应介绍页查看，最准确也最直观）。

所有原生 `opts` 均为可省略的 `Dictionary`，支持字符串枚举（`"primary"`、`"sm"`、`"center"`）或 CUI 整数枚举值。颜色可传 `Color` 或语义 token（`"accent"`、`"text_secondary"`、`"surface"`、`"border"`、`"danger"`、`"accent_foreground"` 等）。图标支持内置友好名（`"check"`、`"x"`、`"plus"`、`"search"`、`"settings"`、`"user"`、`"star"`、`"heart"`、`"arrow_right"`、`"sparkles"` 等）或 CUI 图标字符串。

<details>
<summary><b>原生属性表</b>（dark_mode、字体、IME、无障碍、标题栏兼容开关等全部属性默认值与说明）</summary>

| 属性 | 类型 | 默认 | 说明 |
| --- | --- | --- | --- |
| `frame_callback` | `Callable` | 空 | 需要构建 CUI 帧时调用（输入事件、动画、定时唤醒或 `request_frame()`）；为空时显示占位内容。回调外修改界面状态后请调用 `request_frame()` |
| `tick_callback` | `Callable` | 空 | 在 C++ `CuiView::_process(delta)` 中每帧调用（参数为引擎帧间隔 `delta`），仅在视图在场景树可见时触发；调用后若视图仍存活且可见则继续正常渲染检查。适合驱动 CUI 自身基于时间的动画/进度：在回调里对含动画组件的页面调用 `request_frame()` 即可按引擎原生 vsync/帧时钟连续推进，无需 Timer。注意不要在 GDScript 子类中覆写 `_process`（会顶掉 C++ `CuiView::_process` 导致不再渲染） |
| `dark_mode` | `bool` | `false` | 暗色/亮色主题，可运行时切换（CUI 自带过渡动画） |
| `accent` | `int` | `0` | 强调色 0..7：中性、紫、蓝、绿、琥珀、橙、珊瑚、玫红 |
| `load_system_cjk` | `bool` | `true` | 未指定字体文件时加载系统 CJK fallback |
| `load_emoji` | `bool` | `true` | 开启彩色 Emoji 渲染：默认经 CUI `platform.draw_emoji` 钩子调用 Godot `TextServer` 渲染系统彩色 Emoji 字体（Windows `seguiemj.ttf`，支持 COLR v1 渐变/COLR v0，支持复合字形序列）写入 RGBA 图集，不依赖 `font_info`；若系统 Emoji 字体加载失败才回退 CUI 内置 COLR v0 光栅器；设为 `false` 则不挂载彩色 Emoji 钩子。运行时切换会重启 CUI 上下文 |
| `date_locale` | `String` | `""` | 日历/日期选择器等 CUI 组件的日期文案区域设置。空字符串自动取 `TranslationServer` locale（为空再退 `OS` locale）；以 `"zh"` 开头（不区分大小写）时切换为中文月份/星期/“今天”文案、`day_first = true`（周数组按 CUI 约定周一在前）与中文年月日格式 `ymd`（日历标题 `YYYY年M月`、日期按钮 `YYYY年M月D日`），其他 locale 恢复 CUI 内置英文。运行时修改直接调用 `cui_set_strings` 即时生效，无需重启 CUI 上下文（指针指向 `Impl` 长期持有的稳定缓冲） |
| `use_godot_fonts` | `bool` | `true` | 使用 Godot `TextServer`（FreeType hinting、灰度 AA、整数像素步进）提供非图标文字的字形位图与 advance，CUI 仍负责布局与软件渲染；关闭后回退 CUI 内置 stb_truetype。运行时切换会重启 CUI 上下文（保留控件焦点与 `Impl` 按 `id` 保存的控件状态） |
| `cjk_font_path` | `String` | `""` | 指定常规字重字体文件（TTF/TTC/OTF），作为 BODY/MEDIUM/DISPLAY/MONO 的 fallback |
| `cjk_bold_font_path` | `String` | `""` | 指定粗体字体文件，作为 MEDIUM/DISPLAY 的 fallback（如 `msyhbd.ttc`） |
| `font_scale` | `float` | `1.0` | 全局字号缩放 0.5..3.0 |
| `reduced_motion` | `bool` | `false` | 手动模式下的“减少动画”值；仅当 `auto_reduced_motion = false` 时作为目标值生效。修改后即时应用到 CUI（`cui_set_reduced_motion`），无需重启 |
| `auto_reduced_motion` | `bool` | `true` | 跟随 Godot/系统减少动画偏好（`DisplayServer.accessibility_should_reduce_animation()`）：为 `true` 时每帧同步系统设置到 CUI 并覆盖手动 `reduced_motion` 目标；设为 `false` 时改用 `reduced_motion` 属性值 |
| `custom_title_bar` | `bool` | `false` | 已弃用的兼容属性：仅为旧脚本可读写保留，**不再修改**所属 `Window` 的 `FLAG_BORDERLESS` 或任何原生窗口状态，也不注册窗口拖动 / 双击最大化 / 系统最小化最大化关闭按钮钩子。标题栏统一用纯 CUI 的 `title_bar_begin` / `title_bar_end` |
| `accessibility_enabled` | `bool` | `false` | 接入 Godot 4.7 原生无障碍系统（Windows AccessKit）与 CUI 语义快照（`cui_semantics_enable`）。开启后在新帧完成时通过 `queue_accessibility_update()` 请求 Godot 推送更新，在 `NOTIFICATION_ACCESSIBILITY_UPDATE` 通知内以 `accessibility_create_sub_element` 挂到 `CuiView` 自身的无障碍元素（`get_accessibility_element()`）下同步子元素（Godot 原生节点处理会在该通知批次 `_ensure_node` 并推送 `CuiView` 最新 `children` 列表，动态增删子元素能随之刷新）：角色映射 `button`→`ROLE_BUTTON`、`checkbox`→`ROLE_CHECK_BOX`、`text_field`→`ROLE_TEXT_FIELD`（多行 `ROLE_MULTILINE_TEXT_FIELD`）。由于 Godot AccessKit 每批推送后会将 `accesskit_node` 置空、下一批 setter 触发 `_ensure_node` 时只重建空白节点并恢复 `label`，因此每批对每个存活语义元素统一无条件完整推送 `role`、`name`、`value`（文本角色恒推送，密码恒为空串 `""` 以清空旧明文；非文本角色若有旧值缓存则清空）、`bounds`、四个 flag、`checked` 及 `ACTION_CLICK`/`ACTION_FOCUS` 动作列表。CUI 目前只导出被动语义快照：点击动作经 `accessibility_action` 信号交给脚本触发业务（CUI 按钮内部点击逻辑不对外暴露），读屏焦点挂在 `CuiView` 节点上由 `SceneTree` 管理，尚未逐语义子节点切换原生焦点。未运行读屏器时 Godot `SceneTree` 默认不发送无障碍更新通知（未改全局 `accessibility_mode`），CUI 侧 `get_accessibility_snapshot()` 始终可用；Dummy 后端或 `CuiView` 自身无障碍元素无效时静默跳过且不报错。所有无障碍 RID 释放统一走 `DisplayServer.call_deferred("accessibility_free_element", rid)` 延迟到通知外执行并立即清空本地 map/队列（即使脚本在通知栈内开关属性、重启或析构也不会在 `in_accessibility_update == true` 下调同步 `free_element` 而泄漏）；收到 `NOTIFICATION_ACCESSIBILITY_INVALIDATE`（引擎已递归销毁 `CuiView` 元素及其全部子元素）时仅清空 `a11y_map` 与 `a11y_pending_free`，不再调用 `accessibility_free_element` |
| `ime_enabled` | `bool` | `true` | 是否启用 Godot IME 与预编辑叠加层 |
| `software_threads` | `int` | `0` | 软件渲染线程数；0 使用 CUI 默认（CPU 核数，最多 8） |

</details>

<details>
<summary><b>原生方法与信号详细表</b>（容器 / 文本 / 动作反馈 / 有状态控件 / 图片与 Emoji / 日历 / 终端 / 文件 / 信号）</summary>

所有 `opts` 均为 `Dictionary`，可省略。键名支持字符串枚举（如 `"primary"`、`"sm"`、`"center"`），也接受 CUI 的整数枚举值。颜色可传 Godot `Color`，或语义 token 字符串（如 `"accent"`、`"text_secondary"`、`"surface"`、`"border"`、`"danger"`、`"accent_foreground"` 等）。

下面各表列出直接原生绑定的方法；其余数百个组件（表格、树、数据网格、全部图表、菜单、弹层、节点编辑、看板、停靠、检查器、Markdown/代码/富文本编辑、AI 对话组件等）见上文[组件覆盖与扩展组件调用约定](#组件覆盖)，均可直接以 `view.<短名>(...)` 或 `view.cui_call(...)` 调用。

### 容器

| 方法 | 说明 |
| --- | --- |
| `column_begin(opts)` / `column_end()` | 纵向布局 |
| `row_begin(opts)` / `row_end()` | 横向布局 |
| `box_begin(opts)` / `box_end()` | 通用盒子（可设 `dir`） |
| `scroll_begin(opts)` / `scroll_end()` | 滚动区域（带平滑滚动与悬浮滚动条） |
| `title_bar_begin(id, opts)` / `title_bar_end()` | 纯 CUI 标题栏容器：绘制标题栏背景、图标、标题并容纳内部自定义 CUI 控件，**不做原生窗口无边框切换、原生窗口拖动、双击最大化或系统窗口按钮操作**（如需这些行为由用户在按钮回调中自行调用 Godot `Window`/`DisplayServer` API）。`opts`：`icon`（图标名，可选）、`title`（标题文本，可选）、`no_border`（默认 `false`）、`no_window_buttons`（默认 `false`）。支持帧末自动补齐未闭合调用 |
| `spacer()` | 弹性占位 |
| `gap(size)` | 固定间距 |
| `separator()` | 分隔线 |

容器 `opts` 常用键：`id`、`width`/`height`（数字表示固定点数，`"fill"`/`"grow"` 填充，`"fit"` 适应内容，`"50%"` 表示父容器百分比）、`min_width`/`max_width`/`min_height`/`max_height`、`pad`、`pad_x`、`pad_y`、`pad_top/right/bottom/left`、`gap`、`columns`、`min_column_width`、`wrap`、`align`（`"start"`/`"center"`/`"end"`/`"stretch"`/`"baseline"`）、`justify`（`"start"`/`"center"`/`"end"`/`"between"`/`"around"`）、`bg`、`border`、`border_color`、`radius`（及 `radius_tl/tr/br/bl`）、`elevation`（0..3）、`scroll_x`/`scroll_y`、`clip`、`opacity`。

滚动区域 `opts`：`id`、`width`、`height`、`horizontal`、`pad`、`gap`、`fade_edges`、`fade_color`。

### 文本

| 方法 | 说明 |
| --- | --- |
| `text(text, opts)` | 通用文本；`opts`：`font`（`"body"`/`"medium"`/`"display"`/`"mono"`）、`size`、`color`、`align`（`"start"`/`"center"`/`"end"`/`"left"`/`"right"`）、`nowrap`、`tabular`、`width`、`max_width`（像素上限，内部以同宽零内边距列容器约束宽度，保证折行器按最终宽度折行）、`line_height` |
| `heading(text, level = 2)` | 标题，`level` 1..4 |
| `label(text)` / `secondary(text)` / `muted(text)` | 中等字重 / 次要色 / 小号弱化文本 |
| `code(text)` | 行内代码样式 |
| `link(text) -> bool` | 链接，点击返回 `true` |

### 动作与反馈

| 方法 | 说明 |
| --- | --- |
| `button(text, opts) -> bool` | 按钮，点击返回 `true`。`opts`：`variant`（`"default"`/`"secondary"`/`"primary"`/`"outline"`/`"ghost"`/`"danger"`/`"link"`）、`size`（`"sm"`/`"md"`/`"lg"`）、`icon`、`icon_right`、`tooltip`、`shortcut`（提示文本，如 `"Ctrl S"`）、`disabled`、`loading`、`full_width`、`selected`、`width`、`color` |
| `icon_button(icon, opts) -> bool` | 方形图标按钮，`opts` 同 `button` |
| `badge(text, opts)` | 徽章。`opts`：`tone`（`"neutral"`/`"info"`/`"success"`/`"warning"`/`"danger"`/`"violet"`/`"teal"`/`"rose"`/`"accent"`）、`dot`、`solid`、`icon`、`size` |
| `progress(value, opts)` | 进度条 `0..1`。`opts`：`indeterminate`、`tone`、`height`、`label`、`show_value`、`dither`、`width` |

图标映射表内置 183 个名称，覆盖全部 `CUI_ICON_*` 图标宏名及常用别名（如 `"check"`、`"x"`、`"plus"`、`"minus"`、`"search"`、`"list"`、`"zoom_in"`/`"zoom_out"`/`"zoom"`、`"maximize_2"`、`"square"`、`"settings"`、`"user"`、`"bell"`、`"trash"`、`"pencil"`、`"copy"`、`"eye"`、`"lock"`、`"star"`、`"heart"`、`"info"`、`"warning"`、`"sun"`、`"moon"`、`"refresh"`、`"arrow_right"`、`"sparkles"`、`"play"` 等），也可直接传 CUI 图标字符串（单字符 UTF-8 图标码点）。`theme_switcher` 已按 `state_key` 包裹 `cui_push_id` 隔离内部节点 ID，同页多个切换器不会碰撞叠画；第 3 段（跟随系统，`mode=2`）会按 `DisplayServer.is_dark_mode()` 立即应用主题并同步 `dark_mode`。`code_editor` 中 CJK/全角宽字符按 2 个等宽列格计算光标、选区、查找高亮、点击命中与 `code_editor_goto` 列号（字节偏移仍为 UTF-8 字节）。

### 有状态控件

状态按 `id` 保存在 `CuiView` 中，跨帧保持；`default_value` 仅在首次创建时生效。

| 方法 | 说明 |
| --- | --- |
| `checkbox(id, label, default_value = false, opts) -> bool` | 复选框；`opts`：`description`、`disabled`、`indeterminate` |
| `toggle(id, label, default_value = false, opts) -> bool` | 开关；`opts` 同上 |
| `slider(id, label, min_value, max_value, default_value = 0.0, opts) -> float` | 滑块；非有限边界会归一，反向边界自动交换，`min=max` 时自动扩展一个最小步长，返回值始终有限且在 `[min, max]` 内；`opts`：`step`、`show_value`、`format`（只接受单个浮点转换 `%f`/`%e`/`%g`，可带符号、宽度 ≤20、精度 ≤9；`%s` 等非法格式会被拒绝并回退默认 `%.0f`）、`disabled`、`width` |
| `select(id, items: PackedStringArray, default_index = 0, opts) -> int` | 下拉选择；`opts`：`label`、`placeholder`、`searchable`、`disabled`、`width`、`icons`（与 `items` 对应的图标名数组，可选；长度不足 `items` 时不足项按无图标处理，超出部分忽略，空字符串同样表示无图标） |
| `input(id, opts) -> String` | 单行输入框；`opts`：`text`（初始文本）、`max_length`（UTF-8 字节上限，1..1048576，按 UTF-8 边界截断；仅在该控件 `id` 首次创建缓冲时生效，之后修改不会扩容/重建）、`label`、`placeholder`、`icon`、`hint`、`error`、`prefix`、`suffix`、`badge`、`badge_tone`、`password`、`disabled`、`clearable`、`read_only`、`autofocus`（延迟调用 `grab_focus()` 获取 Godot 焦点以激活 IME）、`size`、`width`、`height` |
| `textarea(id, opts) -> String` | 多行文本域；`opts` 同上（`height` 为点数，负数填充可用空间） |
| `search(id, opts) -> String` | 搜索框；`opts` 同 `input`。CUI 强制显示搜索图标与清除按钮（`icon`/`clearable` 不生效），`placeholder` 为空时显示默认 `"Search"` |

### 图片、签名板与 Emoji

| 方法 | 说明 |
| --- | --- |
| `image(source, opts)` | 绘制图片。`source` 为 Godot `Image` 对象或图片路径字符串（`user://`/`res://` 等 Godot 路径，经 `Image.load` 读取）。内部统一转为无 mipmap 的 RGBA8 并缓存纹理句柄（`cui_image_create` 后 CUI 自拷像素）：同一缓存项跨帧复用句柄，绝不每帧重建；尺寸变化才销毁旧句柄重建。改像素内容后传 `refresh: true` 走 `cui_image_update` 原位更新；字体重启时旧句柄在 `ui` 销毁前统一释放并置 0，`source_image` 与缓存项保留，重启后下一帧调用 `image()` 时在新上下文懒重建句柄（未再绘制的缓存项保持句柄为 0 不重建）。`opts`：`width`/`height`（尺寸规则同容器，未传默认 `width = 图片像素宽` 点数、`height = 图片像素高` 点数）、`radius`（圆角点数，默认 0）、`tint`（`Color` 或颜色 token，不传/非法为原图色）、`cache_key`（非空字符串作为缓存键，便于跨不同 `Image` 实例共享同一份缓存；默认 `Image` 按实例 id、路径按路径字符串作键）、`refresh`（默认 `false`）。纯叶节点不更新 `last_id` |
| `image_viewer(id, source, opts) -> bool` | 可缩放/平移图片查看器（滚轮/捏合缩放、拖动平移、双击适配/100%，`source`/`cache_key`/`refresh` 同 `image`）；视图缩放与位置按 `id` 保存在 `CuiView` 中并跨字体重启保留，返回值同 CUI（视图改变为 `true`）。`opts`：`width`（未传 CUI 默认填充宽度）、`height`（未传默认 360）、`max_zoom`（默认 16，`<=0` 回退 16）、`no_toolbar`（默认 `false`）、`checkerboard`（默认 `false`） |
| `subviewport(id, viewport: SubViewport, opts = {}) -> Dictionary` | **可交互 Godot 子视口组件**（原生桥接方法，零 CUI C 补丁）：把任意 Godot `SubViewport` 画面作为 CUI 叶子组件画进 CUI 软件绘制列表（参与 CUI 布局、滚动、裁剪、圆角与 tint），并把鼠标移动、点击、按住拖动（含拖出槽位后的持续鼠标捕获，直到松开才停止转发）、滚轮（成对转发按下与松开以保持 Godot GUI 状态一致）、触控板 Pan/捏合手势和键盘事件实时转发给 SubViewport。鼠标/滚轮/键盘事件在 Godot `gui_input` 中完成坐标换算与拦截，SubViewport 输入统一入队在 `CuiView::_process` 顶层派发给 `SubViewport.push_input`，避免嵌套 Viewport 重入导致 GUI 焦点状态异常。键盘焦点：点击槽位内部获得键盘路由并清空 CUI 内部文本焦点（自动打开 `CuiView` 的 `_input` 捕获以覆盖 SubViewport 内控件抢焦点的情况），点击外部或失焦立即归还并关闭 `_input`。纹理复用 `image_cache`（固定 `cache_key = "subviewport:<id>"`，`cui_image_update` 原位更新，字体重启自动释放与懒重建），组件持续提交期间 C++ 在 idle 跳帧判断前自动唤醒 CUI 帧（无需 Timer 或 `tick_callback`）。默认把 SubViewport `update_mode` 设为 `UPDATE_ALWAYS`（保证 CPU 回读有新帧，`set_update_always: false` 可关），视图 `stop()`/释放时自动恢复原设置。`opts`：`width`（默认 `"fill"`）/`height`（默认 SubViewport 像素高）、`fit`（`"stretch"` 默认/`"contain"` 等比留边/`"cover"` 等比裁切，鼠标坐标按同一绘制矩形与 UV 精确映射）、`interactive`（默认 `true`，`false` 时改用非交互图片叶子绘制：不注册 CUI 交互、不抢焦点、不阻挡下层控件，鼠标与滚轮穿透给下层 CUI，同时不绑定槽位鼠标转发；`contain` 信箱居中与非零 `rect`/`content_rect` 几何照常保留）、`auto_refresh`（默认 `true`）、`refresh_interval`（秒，默认 `0` 每帧回读，>0 降频）、`radius`（默认 `0`）、`tint`（默认白）、`set_update_always`（默认 `true`）、`hidpi`（默认 `true`：自动把 SubViewport 缓冲尺寸设为 CUI 槽位逻辑尺寸 × CUI 渲染缩放系数的物理像素，并关闭 `size_2d_override` 拉伸，使画面纹理与内部字体均按屏幕物理像素 1:1 原生渲染，消除高 DPI 下双线性放大导致的模糊；设为 `false` 则保持 SubViewport 原始像素尺寸，并在切换、`hidpi: false`、离页超时分离或释放视图时自动恢复原尺寸与 override 设置；重新开启 `hidpi` 或超时重挂时按当时外部尺寸重新捕获备份，不被恢复动作覆盖）；窗口或槽位尺寸变化时自动跟随调整 SubViewport 物理缓冲尺寸并在纹理尺寸同步前持续触发刷新收敛）。离开页面不再调用 `subviewport()` 的槽位按帧序号（仅最近一次构建帧内提交的槽位有效）立即失去鼠标命中与键盘/鼠标捕获，焦点归还 CUI，隐藏超过 0.5 秒后恢复原 `update_mode`。重叠槽位同时命中时按本帧最后提交顺序选取顶层槽位。所有尺寸/`update_mode` setter 均做信号重入保护：若 `size_changed` 等回调内移除、`queue_free()` 或重启宿主视图、或重入改绑槽位，按实例 ID 与帧代数校验存活并重新查表槽位，不持有跨 setter 的悬垂引用；`cui_end_frame` 绘制期停止/释放视图时上下文、字体字节、字符串表与软件后端均延迟到帧外销毁。`subviewport()` 仅在 `frame_callback` 构建期有效（含 `subviewport(id, null)` 分离）。返回 `{rect, content_rect, hovered（CUI 裁剪剔除感知）, focused, size, valid}`。注意：无头 dummy 渲染器不支持读取 `ViewportTexture`，无头下跳过像素回读但布局与输入转发照常工作；有 GPU 时每帧回读有 GPU→CPU 拷贝开销，大尺寸预览建议配合 `refresh_interval` 降频 |
| `clear_image_cache()` | 销毁当前全部非 0 图片纹理句柄（在 `ui` 存活时）并清空图片缓存 map（不清 `image_views`），同时将 `subviewport` 槽位的纹理引用归零强制重读；在 `frame_callback` 或 paint 回调内调用时自动延迟到下一帧构建前执行，避免当前绘制列表引用已销毁纹理；随后标脏，下一帧重新建立句柄 |
| `signature_pad(id, opts) -> bool` | 手写签名板，本帧笔画改变返回 `true`。`opts`：`width`（默认 `"fill"`）、`height`（点数，默认 `180`）、`placeholder`（默认 CUI 内置 `"Sign here"`）、`ink`（笔画颜色 `Color`/token，默认前景色）。笔画数据用 `get_signature_points` 读取 |
| `get_signature_points(id) -> Dictionary` | 读取签名笔画，返回 `{"points": PackedVector2Array, "stroke_ends": PackedInt32Array, "stroke_count": int}`：`points` 为全部笔画点（控件局部逻辑点），`stroke_ends` 为累计终点下标（长度等于 `stroke_count`，最后一项等于 `points.size()`），第 `k` 笔区间为 `stroke_ends[k-1]..stroke_ends[k]`（首笔从 0 起）。帧内/帧外均可调用，无数据时返回空数组和 0 |
| `clear_signature(id)` | 清空指定 `id` 签名板的全部笔画并请求重绘 |
| `emoji(text, opts)` | 绘制一个彩色 Emoji 组件（自动使用已加载的系统彩色 Emoji 字体或平台绘制）。`opts`：`size`（边长点数，默认 `26`，钳制到 `4..512`） |
| `emoji_picker(id, opts) -> String` | Emoji 选择器（分组标签、最近使用、肤色选择、搜索与预览）；本帧选中某 Emoji 时返回其 UTF-8 字符串（返回后立即拷贝为 Godot `String`），未选中返回 `""`。`opts`：`width`（未传 CUI 默认最大 360）、`height`（网格高度点数，0 用 CUI 默认 280）、`size`（网格内 Emoji 尺寸点数，0 用默认 26）、`placeholder`（默认 `"Search emoji"`）、`empty_text`（默认 `"No emoji found"`）、`hint`（默认 `"Pick an emoji"`）、`no_search`（默认 `false`）。最近使用缓冲（固定 1024 字节，初始化后不再扩容）与肤色 `tone` 按 `id` 保存在 `CuiView` 中，跨帧稳定 |

图片纹理句柄的生命周期与 `ui` 绑定：`stop()`（含字体重启与节点退出场景树）会在 `cui_destroy(ui)` 之前逐个 `cui_image_destroy` 销毁所有非 0 句柄并置 0，避免泄漏或跨上下文误用；`image_cache` 中保留的 `source_image` 引用保证重启后无需外部重新传图即可重建。动态场景若不再使用某些 `cache_key` 图片，可调用 `clear_image_cache()` 主动释放缓存项。

### 日历与日期选择器

日期值统一为 `Dictionary`：`{"year": int, "month": int, "day": int}`（`month` 1..12）。每个 `id` 的当前日期保存在 `CuiView::date_state` 中跨帧持久：首次见到 `id` 时取 `default_date`（若缺合法 `year/month/day` 如 `year<=0`、`month` 不在 1..12 或 `day` 不在 1..31，则用 `cui_date_today()`），之后忽略 `default_date`；用户在界面上改日期时先写回 `date_state` 再发射 `date_changed(id, date)` 信号并返回最新日期。`clear_state(id)` / `reset_states()` 会清除对应 `date_state`，下一帧重新用 `default_date` 初始化。本地化文案由 `date_locale` 控制（中文含 `"1月".."12月"`、周一到周日 `"周一".."周日"`、短星期、最小星期 `"一".."日"`、`today="今天"`、`day_first=true`，并通过本地补丁 `cui_strings.ymd` 使用 `YYYY年M月` / `YYYY年M月D日` 格式；其余语言为 CUI 英文默认）。

| 方法 | 说明 |
| --- | --- |
| `calendar(id, default_date = {}, opts = {}) -> Dictionary` | 内嵌月视图日历，返回当前选中日期 `{year, month, day}`；日期变化时发射 `date_changed`。`opts` 当前预留。注意 CUI `cui_calendar` 不更新 `last_id`，`get_last_rect()` 在该调用后仍是前一个控件的矩形 |
| `date_picker(id, default_date = {}, opts = {}) -> Dictionary` | 日期选择触发框（点击弹出内嵌日历选择）；返回当前日期 `{year, month, day}`，变化时发射 `date_changed`。`opts`：`label`（字段标签，不传不显示）、`placeholder`（空日期占位文本，默认 CUI `"Pick a date"`）、`width`（尺寸规则同容器，默认填充宽度） |

### 内嵌终端

`terminal` 把 CUI 终端组件桥接为带 ANSI 颜色输出缓冲、命令提示符与历史记录的终端视图。每个 `id` 对应独立的固定容量缓冲（256 KiB 文本环 + 8192 行记录，预分配后地址固定不变），存放在 `CuiView` 的 `unique_ptr` 状态中：字体重启/上下文重建后终端输出历史与输入缓冲均保留。`clear_state(id)` 与 `reset_states()` 只清空匹配终端的缓冲区内容而不销毁缓冲对象（帧内调用也安全）。

| 方法 | 说明 |
| --- | --- |
| `terminal(id, opts = {})` | 在帧回调中构建终端视图。`opts`：`width`（尺寸规则同容器，默认填充）、`height`（点数，默认 320，负数填满可用高度）、`size`（字号点数，默认 13）、`prompt`（提示符，默认 `"$ "`）、`no_input`（默认 `false`，为 `true` 时隐藏输入行仅作输出视图）。用户在输入行按 Enter 时发射 `terminal_command(id, command)`（CUI 已自动回显该行），空选区按 Ctrl+C 时发射 `terminal_interrupt(id)`（CUI 自动写入 `^C` 并清空输入行） |
| `terminal_write(id, text)` | 向终端缓冲追加输出文本（支持 `\n`、`\r`、`\t` 与 ANSI 颜色/样式转义），可在帧外或信号回调（如 `terminal_command` 处理器里回写结果）中调用，并请求重绘 |
| `terminal_clear(id)` | 清空指定终端的输出缓冲内容并请求重绘（若 `id` 尚未创建则无副作用，不提前分配缓冲） |

### 文件拖放与原生文件对话框

| 方法 | 说明 |
| --- | --- |
| `dropzone(id, opts = {}) -> PackedStringArray` | 文件投放区（也可点击浏览）。本帧有文件落入并被接受时返回接受的文件路径数组（`PackedStringArray`，已按 `accept` 过滤且不会跨帧重复返回），同时发射 `dropzone_files_dropped(id, files)`；用户点击投放区且 `got == 0` 时发射 `dropzone_clicked(id)` 并返回空数组；其余情况返回空数组。`opts`：`accept`（如 `"png;jpg;pdf"`，扩展名分号分隔，不传接收全部）、`title`（默认 CUI `"Drop files here"`）、`description`（默认 `"or click to browse"`）、`icon`（图标名，默认上传图标）、`height`（默认 168，`compact` 时 64）、`width`（尺寸规则同容器，默认填充）、`compact`（单行紧凑模式，默认 `false`）、`open_on_click`（默认 `false`；为 `true` 时点击自动经 `call_deferred` 排队调用 `open_file_dialog`，**绝不**在帧内同步弹模态框）、`dialog_opts`（自动打开对话框用的 `opts` 字典；未提供时从 `accept` 生成 `*.ext` filters、`mode` 默认 `"open_files"`、`tag` 默认 `id`） |
| `drop_files(paths, local_pos)` | 手动把一组 OS 路径投递给 CUI（`local_pos` 为视图逻辑点局部坐标，决定落入哪个投放区；`paths` 为空直接返回）。CUI 在调用内立即拷贝路径字符串。可在帧外或任意回调中调用，下一帧投放区读取并消费（`cui_end_frame` 清零） |
| `set_file_hover(hovering, local_pos)` | 向 CUI 转发文件拖拽悬停状态与位置（`local_pos` 为视图局部逻辑坐标），驱动投放区悬停高亮（`drag_hover`）。Windows 非嵌入窗口已由内置 OLE `IDropTarget` 桥在系统拖拽进入/移动/离开时自动调用；本方法保留用于脚本主动模拟或自定义平台转发 |
| `has_native_file_drag() -> bool` | 本视图所在非嵌入窗口的原生 OLE 文件拖放桥当前是否注册激活（Windows 窗口模式通常为 `true`；无头模式、嵌入式子窗口、非 Windows 平台或 OLE 注册回退时返回 `false`） |
| `is_file_drag_hovering() -> bool` | 当前是否有文件正拖拽悬停在本视图 CUI 上下文上（读取 CUI `cui_file_drag_active`），可用于自定义高亮反馈 |
| `open_file_dialog(opts = {}) -> bool` | 用 Godot `DisplayServer` 弹出系统原生文件对话框（需 `FEATURE_NATIVE_DIALOG_FILE`，不支持或调用失败时发射 `file_dialog_error(tag)` 并返回 `false`）。**异步保护**：若在 `frame_callback` 内（`building == true`）调用，强制复制参数并用 `call_deferred` 推迟到帧外真正打开，立即返回 `true`，不会阻塞重入当前 UI 帧。`opts`：`title`（默认 `""`）、`current_directory`（默认 `""`）、`filename`（默认 `""`）、`show_hidden`（默认 `false`）、`filters`（`PackedStringArray` 或普通 `Array`，如 `["*.png;*.jpg", "*.pdf"]`）、`mode`（`"open_file"`(默认)/`"open_files"`/`"open_dir"`/`"open_any"`/`"save_file"` 或整数 0..4）、`tag`（任意字符串标记，随回调原样带回）。完成后发射 `file_dialog_result(ok, files, tag)` |

系统接入：节点进入场景树时会自动连接到所属 `Window` 的 `files_dropped` 信号，离开时断开（跨窗口移动时断开旧窗口、连接新窗口，析构时也做 ObjectDB 存活检查后断开）。在 Windows 非嵌入窗口上，同一 HWND 会按需接管原生 OLE 拖放（`OleInitialize` → `RevokeDragDrop` → `RegisterDragDrop` 注册内部 `IDropTarget`）：`DragEnter`/`DragOver`/`DragLeave` 直接把 OLE 客户区物理像素坐标经 `stretch_transform * global_transform_with_canvas` 逆变换换算为每个 `CuiView` 的局部逻辑坐标并驱动悬停高亮；`Drop` 用 `DragQueryFileW`（`GlobalLock`/`ReleaseStgMedium` 配对释放，UTF-16→UTF-8 并去 `\\?\` 前缀）读取文件列表，为每个视图预置精确落点覆盖坐标后发射一次 `Window.files_dropped`，由现有信号链完成 CUI 投递与 `CuiView.files_dropped` 分发，随后安全清理覆盖状态。最后一个使用该窗口的 `CuiView` 离开树/释放时会 `RevokeDragDrop` 并 `DragAcceptFiles(hwnd, TRUE)` 还原 Godot 默认 `WM_DROPFILES` 拖放路径。若 OLE 注册失败或无原生 HWND（如无头、非 Windows），自动回退为仅 `Window.files_dropped` 桥并以 `get_local_mouse_position()` 作为回退落点。收到窗口 `files_dropped` 时先以落点局部坐标调用内部 `drop_files` 喂给 CUI，再发射 `CuiView` 自身的 `files_dropped(files)` 通知信号。`_on_native_file_dialog_result` 为原生对话框回调入口（回调签名 `(status, files, index)` 加 `.bind(tag)`），统一转发为 `file_dialog_result(ok, files, tag)`。`open_file_dialog` 数值 `mode` 统一经 `parse_enum_int(mv, FILE_DIALOG_MODE_OPEN_FILE, 0, 4)` 解析（INT64 极值安全钳制到 `[0,4]`，NaN/Inf 回默认 `open_file`）；`open_file_dialog` 在测试中不应直接调用真实模态窗口路径，避免弹出系统对话框卡住测试。

### 其他

| 方法 | 说明 |
| --- | --- |
| `clear_state(id)` | 清除某个 `id` 保存的控件状态（bool/float/int/文本缓冲、日期值、`image_viewer` 视图状态、`emoji_picker` 最近使用与肤色状态）并清空对应终端缓冲内容，下次构建重新使用 `default_value`/`text`/`default_date`；图片纹理缓存 `image_cache` 不在此清理，由 `clear_image_cache()` 独立管理 |
| `reset_states()` | 清除上述所有按 `id` 保存的控件状态并清空所有终端缓冲内容（不清 `image_cache`） |
| `request_frame()` | 请求下一帧重绘（在回调外修改状态后调用） |
| `get_trackpad_scroll_phase() -> int` | 当前触控板滚动相位：`0` = `WHEEL`（默认鼠标滚轮）、`1` = `FINGERS`（触控板手指移动/平滑小数滚轮）、`2` = `MOMENTUM`（停顿进入惯性滑动）。桥接层据此调用 `cui_input_scroll_phase` 供 CUI 仲裁横向滑动行与纵向滚动归属 |
| `get_stats() -> Dictionary` | 渲染统计：`width_px`、`height_px`、`scale`、`draw_calls`、`vertices`、`indices`、`render_ms`、`upload_ms`、`frames`、`font_info`、`ime_active`、`ime_text`、`ime_caret_valid`、`texture_valid`、`touches`、`godot_fonts`（当前上下文是否启用 Godot 字形提供器）、`image_cache_size`（图片缓存项数）、`image_handles`（当前非 0 有效纹理句柄数）、`reduced_motion`（当前已应用到 CUI 的减少动画状态） |
| `get_font_info() -> String` | 当前字体加载情况（如 `system-cjk`、`;regular:...`） |
| `get_last_rect() -> Rect2` | 最近一次构建的组件矩形（逻辑点）。仅对更新 `last_id` 的组件（按钮、输入框、复选框等）有意义；纯文本组件不会更新它 |
| `set_ime_preedit(text, cursor, selection_length = 0)` | 设置 IME 预编辑叠加层文本与光标位置（码点，`cursor`/`selection_length` 会钳制到文本有效范围内）；Godot IME 路径会自动调用，自定义输入法也可直接使用 |
| `clear_ime_preedit()` | 清除预编辑叠加层 |
| `get_accessibility_snapshot() -> Array` | 读取 CUI 最近一次已完成帧生成的语义快照（`Array[Dictionary]`，每项含 `"id": int`（CUI 上下文内 `cui_id`）、`"role": String`（`"button"`/`"checkbox"`/`"text_field"`/`"unknown"`）、`"role_id": int`（原始 `cui_role`）、`"state": int`（`CUI_STATE_*` 位掩码）、`"name": String`、`"value": String`（密码字段恒为 `""`）、`"rect": Rect2`（CUI 逻辑点，未做画布变换））。供脚本自定义无障碍、调试与自动化测试；需先开启 `accessibility_enabled` 并跑完至少一帧，否则返回空数组 |

### 信号

| 信号 | 参数 | 触发时机 |
| --- | --- | --- |
| `text_changed(id, text)` | `String`, `String` | 输入框/文本域/搜索框内容变化 |
| `text_submitted(id, text)` | `String`, `String` | 单行输入框按 Enter 提交；多行文本域按 Ctrl+Enter 提交 |
| `toggled(id, pressed)` | `String`, `bool` | 复选框/开关状态变化 |
| `slider_changed(id, value)` | `String`, `float` | 滑块值变化 |
| `selection_changed(id, index)` | `String`, `int` | 下拉选择变化 |
| `date_changed(id, date)` | `String`, `Dictionary` | 日历或日期选择器日期变化（`date` 为 `{"year","month","day"}`）；发射前已写回 `date_state` |
| `terminal_command(id, command)` | `String`, `String` | 终端输入行按 Enter 提交一行命令（CUI 已回显）；处理器中可安全调用 `terminal_write(id, ...)` 回写输出 |
| `terminal_interrupt(id)` | `String` | 终端聚焦且输入行无选中文本时按 Ctrl+C（若同一帧同时产生 `command`，在 `terminal_command` 之后发射，并做了视图存活与上下文 generation 校验） |
| `dropzone_files_dropped(id, files)` | `String`, `PackedStringArray` | 文件被拖入投放区且扩展名匹配 `accept`（仅含被接受的文件，落在区域外或被全部过滤时不发射） |
| `dropzone_clicked(id)` | `String` | 投放区被鼠标点击（无论是否设置 `open_on_click` 均发射） |
| `files_dropped(files)` | `PackedStringArray` | 所属 Godot `Window` 的 OS 文件拖放信号到达本视图（已先转发给 CUI）时发射 |
| `file_dialog_result(ok, files, tag)` | `bool`, `PackedStringArray`, `String` | 原生文件对话框关闭返回结果：`ok` 为 true 表示确认（`files` 为所选路径列表），false 表示取消/关闭；`tag` 为打开时传入的标记 |
| `file_dialog_error(tag)` | `String` | 平台不支持原生文件对话框或 `file_dialog_show` 返回非 `OK` 错误码时发射 |
| `accessibility_action(id, action, data)` | `int`, `int`, `Variant` | 原生无障碍动作回调（读屏器触发 `ACTION_CLICK`/`ACTION_FOCUS`，或脚本直接调用内部回调 `_on_cui_a11y_action(data, action, cui_id)`）。`id` 为语义节点 `cui_id`，`action` 为 `DisplayServer.ACTION_*`，`data` 为动作携带的数据。收到 `ACTION_FOCUS`/`ACTION_CLICK` 时桥接会先 `cui_focus_id` 请求 CUI 焦点并标脏，再由信号交给脚本执行业务动作；回调发出后不再访问视图成员 |

</details>

## 中文、字体与输入法

- 默认 `use_godot_fonts = true`：非图标文字字形来自 Godot `TextServer`（FreeType hinting、灰度 AA），中文自动回退系统 CJK 字体（Windows 微软雅黑），也可设 `cjk_font_path` / `cjk_bold_font_path`；`load_emoji` 开启时彩色 Emoji（`emoji()`、`emoji_picker`、画布 `draw_emoji`）统一由 Godot `TextServer` 渲染彩色 RGBA 字形（普通 `text()`/`label()` 内的内联字符仍走文字字形链）。
- 桌面端中文输入法候选窗自动定位到 CUI 光标并处理 HiDPI 缩放；`date_locale` 可切换中英文日期文案。

<details>
<summary><b>字体与排版细节</b>（点击展开）</summary>

- CUI 内置字体只有拉丁字符；中文需要 fallback。默认 `load_system_cjk = true`，通过 `cui_font_add_system_fallback` 在 Windows 上加载系统 CJK 字体（如微软雅黑）。
- 需要固定字体或粗体时设置 `cjk_font_path` / `cjk_bold_font_path`，字体文件读入内存后交给 CUI（`cui_font_load_memory`）。TTC 只使用 face 0（Godot `FontFile` 默认同样加载 face 0，两者字形索引一致）。
- 字形位图与步进宽度（`use_godot_fonts = true`，默认开启）：CUI 通过本地补丁 `cui_glyph_provider`（`cui_set_glyph_provider`）回调 Godot 主 `TextServer` 获取非图标字形的 hinting 灰度 AA 位图（`FontFile` 灰度抗锯齿、关闭 MSDF 与 subpixel positioning、`Vector2i(px, 0)` 尺寸接口）与整数像素 advance（换算回逻辑点），并缓存到 CUI 自己的 R8 字形图集中；布局、换行、光标测量与软件渲染仍由 CUI 完成。关闭后或 provider 回调返回 0 时自动回退 CUI 内置 stb_truetype 路径。图标字体（`fd->is_icon`，如 Lucide）始终走 CUI 内置 stb 路径，不经 Godot provider。
- CUI 的文本布局限制（继承自 CUI 本身）：无 CJK 禁则（行首闭合标点/行尾开启标点可能出现在不合适的位置）、中英混排可能在英文单词内断开、粗体通过 fallback 字体变通实现。Godot 字形方案只替换非图标字形的度量与光栅化来源，不改变 CUI 的断行规则（当前未定义 `CUI_TEXT_SHAPING`，不走 TextServer 文本整形）。
- 预编辑叠加层使用 Godot 的 `SystemFont`（优先微软雅黑/苹方/Noto Sans CJK）或 `cjk_font_path` 指定的字体绘制，与 `use_godot_fonts` 开关相互独立（后者只影响 CUI 软件渲染的字形位图与 advance）。

</details>

<details>
<summary><b>IME 实现与已知限制细节</b>（点击展开）</summary>

- 桌面端使用 Godot 的 IME 管线：焦点进入 CUI 文本框后，CUI 通过 `set_text_input_rect` 回调报告光标位置（逻辑点），`CuiView` 用 `stretch_transform * global_transform_with_canvas` 转换为窗口物理像素坐标（再经窗口 `screen_transform` 转到屏幕坐标）并调用 `window_set_ime_position`，同时 `window_set_ime_active(true)`。
- `NOTIFICATION_OS_IME_UPDATE` 到来时读取 `DisplayServer.ime_get_text()` / `ime_get_selection()`，在 CUI 画面上用 `draw_string` 绘制预编辑文本、选区高亮、下划线和插入光标。
- 已知限制：
  - 预编辑文本是覆盖层，不是 CUI 文本框内的内联文本；在已有文本中间输入时会遮住后续字符，且基线按字段高度垂直居中，与 CUI 字体度量可能有细微偏差。
  - 只支持桌面端 IME；Web/移动端使用 Godot 自身的文本输入事件。
  - `set_text_input_rect` 只对单行输入框、多行文本域和 CUI 代码编辑器等调用的组件生效；其他控件无 IME。

</details>

## 构建与测试

构建命令见[源码构建](#源码构建)。本仓库带有完整的自动化测试套件，支持无头与窗口两种模式（窗口模式会弹出临时 Godot 窗口进行真实输入与渲染测试）：

| 测试脚本 | 覆盖范围与实测结果 | 运行命令（仓库根目录） |
| --- | --- | --- |
| `tests/test_cui.gd` | 核心原生组件、字体、输入/IME、重入安全、拉伸缩放、图片/签名/Emoji、日历/终端、文件与纯 CUI 标题栏、无障碍桥：**无头 182/182、窗口 186/186 通过** | `godot --path . -s res://tests/test_cui.gd`（无头加 `--headless`） |
| `tests/test_subviewport.gd` | 可交互 `subviewport` 组件与重入对抗专项：`hidpi` 物理像素 1:1、鼠标/键盘/滚轮/拖出捕获、切页立即失效、尺寸缩放跟随、`null` 恢复、清缓存恢复、paint 内重启与 `free()` 安全：**无头 44/44、窗口 45/45 通过** | `godot --path . -s res://tests/test_subviewport.gd`（无头加 `--headless`） |
| `tests/demo_smoke.gd` | 文档演示真实鼠标导航与侧栏滚动、预览按钮点击、主题切换：**26/26 通过（带截图时 27/27）** | `godot --path . -s res://tests/demo_smoke.gd -- --shot=C:/tmp/overview.png` |
| `tests/test_ext_pages.gd` | 全部 405 个规范扩展短名注册与文档页映射核对 + **330 页逐页真实渲染**（交替明暗主题）：**无头/窗口 330/330 页访问通过，7 项聚合断言 0 失败** | `godot --path . -s res://tests/test_ext_pages.gd` |
| `tests/test_ext_interactions.gd` | 全部 330 页预览区真实鼠标点击、滚轮、键盘交互压力测试：**无头/窗口全过、0 SCRIPT ERROR** | `godot --path . -s res://tests/test_ext_interactions.gd`（无头加 `--headless`） |
| `tests/test_ext_security.gd` | 畸形长度/容量/深嵌套/缓冲碰撞/作用域误用等安全对抗负载回归：**无头/窗口全过，负载后正常渲染** | `godot --headless --path . -s res://tests/test_ext_security.gd` |
| `tests/test_platform_drag_trackpad.gd` | 原生 OLE 文件拖放桥注册/卸载/重建与悬停查询、触控板相位机（平滑滚轮与 Pan 手势进入 FINGERS、超时迁移 MOMENTUM、复位 WHEEL、普通鼠标滚轮不受干扰）：**无头 18/18、窗口 18/18 通过**（窗口模式 `has_native_file_drag()` 为 true） | `godot --path . -s res://tests/test_platform_drag_trackpad.gd`（无头加 `--headless`） |
| `tests/screenshot_demo.gd` | 加载演示场景并保存截图工具 | `godot --path . -s res://tests/screenshot_demo.gd -- --shot=C:/tmp/demo.png` |

> 提示：测试脚本加 `--quit-after 20000` 可作为脚本意外卡死时的帧数兜底。`test_ext_interactions.gd` 刻意跳过点击弹出 OS 原生模态文件对话框的按钮（对话框线程会阻塞引擎退出），原生对话框回调本身在 `test_cui.gd` 中有模拟与接口覆盖。上述验证未使用 ASan/UBSan，缓冲区边界问题由独立静态审计配合定向恶意输入回归测试覆盖。

<details>
<summary><b>展开查看各测试脚本的详细断言清单</b></summary>

| 文件 | 详细覆盖说明 |
| --- | --- |
| `tests/test_cui.gd` | 自动化测试：主流程固定在无拉伸（`CONTENT_SCALE_MODE_DISABLED`、factor=1.0）环境运行渲染统计、CJK 字体（系统 fallback / 显式字体路径）、鼠标/键盘输入、中文输入、AltGr、IME 激活、预编辑叠加层、复选框/开关/滑块/下拉、滚动（含横向滚轮方向）、主题属性、尺寸/125% 缩放、状态重置、autofocus、回调/信号中移除或释放节点、点击 `grab_focus()` 重入移除保护、回调内移除后立即重加、分数尺寸缩放无 resize 抖动（按帧回调计数验证）、帧内与连续立即字体重启及重启后焦点保留（含无 Godot 焦点重启后重新聚焦外层 Control 不恢复字段焦点）、max_length、select 短 icons/空图标键导航、枚举与 elevation 极端数值、progress 极值、滑块退化/反向/极值边界、极端预编辑光标、极端尺寸缓冲保护与极端宽高比（0 像素高/宽）安全跳过不空转、`text_changed` 内移除重加节点时抑制同帧旧 `text_submitted`、失焦/失窗焦/隐藏触控取消（`touches` 计数验证）、信号；末尾另设 `canvas_items` 1.25 拉伸专项（测后恢复原根视口配置），验证渲染 scale 计入 `stretch_transform`（窗口模式精确为 1.25、缓冲 1375×950，无头非均匀拉伸下按同一公式与 [0.5,4] 钳制计算）、逻辑尺寸保持 1100×760、以及拉伸下鼠标点击经 root 坐标映射命中 CUI 按钮。另含 `use_godot_fonts` 默认开启断言、`use_godot_fonts` true→false→true 切换渲染、11/12/16/24 多字号中英混排布局及 Godot 度量下中文/英文输入、Backspace、Enter 提交检查。图片/签名/Emoji 专项覆盖：图片缓存复用与句柄数多帧不增长、`refresh: true` 原位更新像素、PNG 路径加载（测后删除 `user://` 临时文件）、字体重启后活跃图片句柄懒重建（闲置缓存项不重建）、`clear_image_cache` 立即清零与下帧重建、`image_viewer` 渲染与矩形、`signature_pad` 真实鼠标拖动绘制笔画并校验 `points`/`stroke_ends`/`stroke_count` 结构及 `clear_signature` 清空、`emoji` 与 `emoji_picker` 渲染、`load_emoji` 默认开启及 `clear_state`/`reset_states` 集成。日历与本地化专项覆盖 `date_locale` 中/英/自动切换即时生效不崩、`calendar`/`date_picker` 默认值返回与渲染、`clear_state`/`reset_states` 后按新 `default_date` 重新初始化；减少动画专项覆盖手动 `reduced_motion` 覆盖与 `auto_reduced_motion` 跟随系统一致性；终端专项覆盖帧外 `terminal_write` 渲染、点击聚焦后真实键入 `hello` + Enter 触发 `terminal_command`（信号内回写 `terminal_write`）与 Ctrl+C 触发 `terminal_interrupt`、以及 `terminal_clear`/`clear_state`/`reset_states` 安全清理。拖放/标题栏专项覆盖：`dropzone` 扩展名过滤与接受数组返回、帧间不重复发射、区域外投放不触发、点击触发 `dropzone_clicked`（默认不弹对话框）、模拟窗口 `files_dropped` 信号桥接进 CUI 投放区并转发为 `CuiView.files_dropped`、原生对话框结果回调绑定与 `file_dialog_result` 信号（全程不弹真实模态对话框）、纯 CUI `title_bar_begin` 容器渲染与内部按钮点击、双击标题区不触发最大化/窗口移动/无边框切换、`custom_title_bar` 兼容开关不改动窗口 `FLAG_BORDERLESS`（含用户预设 `borderless=true/false` 窗口在多视图、字体重启、移除视图后保持原值）、未闭合 `title_bar_begin` 自动补齐、最大化/还原循环安全渲染。无障碍专项覆盖：`accessibility_enabled` 默认关闭且快照为空、开启后语义快照包含按钮/复选框/普通输入框、密码输入框键入 `secret` 后快照中密码值仍为空、`_on_cui_a11y_action` 动作分发与无效 id 过滤、按钮文字动态修改后快照名称更新、开启期间字体重启后快照仍正常、关闭/重开开关清空并重建快照、开启状态下释放视图无错误清理，以及同帧连续开关无障碍 deferred RID 释放、动态子节点移除与普通输入切密码后值为空、开启无障碍视图立即 `remove_child` + `free()` 后 flush 队列（全程日志无 AccessKit `in_accessibility_update` 报错文本）。窗口模式 186 项，`--headless` 下跳过 4 项 IME/autofocus 检查共 182 项 |
| `tests/screenshot_demo.gd` | 加载演示场景并保存截图 |
| `tests/demo_smoke.gd` | 加载文档式演示场景并检查初始 `current_page == "overview"`、逻辑尺寸 1100×760 与渲染统计；核对 `get_page_ids()` 与 `CATALOG` 覆盖完整组件目录（≥328 组件项、≥20 分类，原 37 个基础 ID 全部保留）以及 ≥405 个已注册扩展方法与抽查方法页面映射；从 `nav_rects` 取矩形中心推入真实鼠标事件点击侧栏导航切到 `button`/`input`/`line_chart`（含滚轮滚动长侧栏到深部目标），并直接切换 `line_chart`/`segmented` 验证扩展预览渲染与 `texture_valid`；在 `button` 页用真实鼠标点击 `preview_rects["demo_primary_btn"]` 断言 `primary_clicks` 增加且 `last_event` 更新；再点击 `theme_button_rect` 验证 `dark_mode` 切换并还原；最后回到 `overview` 并在传 `--shot` 时保存截图（不传 `--shot` 26 项断言，传 `--shot` 共 27 项断言，截图为 1375×950 物理像素）；断言失败时以非零退出码退出 |
| `tests/test_ext_pages.gd` | 全量覆盖与逐页渲染测试（无头与窗口模式均通过）：内置审计后确定的全部 **405 个规范扩展短名**清单，核对它们全部出现在 `get_cui_methods()`（共 410 个注册扩展方法）中且每个方法 `get_method_page(m)` 都能映射到对应介绍页；校验全部 330 个页面 ID 唯一；随后逐个 `go_to_page` 并对每页显式 `request_frame()` 渲染 2 帧（每 40 页切换一次明暗主题），验证 `page_render_counts` 真实递增、`texture_valid` 且 `draw_calls > 0`（共 7 项聚合断言 + 逐页失败即记录，实测 330/330 页通过，日志无 SCRIPT ERROR） |
| `tests/test_ext_interactions.gd` | 交互压力测试（无头与窗口模式均通过）：遍历全部 330 页，在预览区域推入 5 组真实鼠标移动+点击、滚轮事件和方向键/空格/Enter/Esc 键盘事件，让菜单、弹层、滑块、开关、Toast、确认按钮等真正执行交互代码路径；`file_dialog` 页进入并渲染但刻意不点击会弹出 OS 原生模态文件对话框的按钮（原生对话框线程会阻塞引擎退出，其回调已由 `test_cui.gd` 专项覆盖）。验证 330/330 页访问完成、收尾后概览 `texture_valid`（实测无头与窗口均退出码 0、0 SCRIPT ERROR） |
| `tests/test_subviewport.gd` | `subviewport` 可交互子视口组件专项（无头与窗口模式均 **0 失败**）：CUI 槽位布局与 SubViewport `UPDATE_ALWAYS` 切换、点击内嵌 Godot `Button` 触发原生 `pressed`、点击内嵌 `LineEdit` 获得 SubViewport GUI 焦点并经 `_input` 键路由打字（CUI 输入框同时不被串扰）、按住拖出槽位外的持续鼠标捕获与松开转发、滚轮成对转发与拦截、`contain` 信箱偏移下的精确点击坐标映射、`interactive=false` 关闭转发、字体重启/CUI 上下文 `stop/start` 后槽位仍可用且 `update_mode` 保持，释放视图后自动恢复原 `update_mode``interactive=false` 非交互叶子穿透；并覆盖 K3.1 Pro 审计加固回归：`hidpi` 物理像素尺寸匹配与开关切换、槽位宽度/窗口缩放物理尺寸收敛、无提交槽位 `submit_seq`/`painted_seq` 双重失效、`subviewport(id, null)` 立即恢复原尺寸与 `update_mode`、`clear_image_cache` 在帧外与帧内延迟安全重拉、`tick_callback` 内 `view.free()`、SubViewport 内按钮回调 `free()` 宿主视图（`push_input` flush 中）、`focus_entered` 信号内移除视图、canvas paint 回调内触发字体重启与直接 `view.free()`，以及二轮复审加固项：`interactive=false` 新槽位非零几何与 `fit` 保留、`hidpi` true→false→true 外部尺寸重捕与分离恢复、`size_changed` 信号内移除并 `queue_free()` 宿主视图、离页 >0.5s 超时自动分离恢复与重挂尺寸重捕（无头 **44/44**、窗口 **45/45**） | `godot --path . -s res://tests/test_subviewport.gd`（无头加 `--headless`） |
| `tests/test_ui_fixes.gd` | UI/演示回归专项（无头与窗口模式均 **23/23 通过**）：`list`/`zoom`/`zoom_in`/`zoom_out` 图标字形几何、`code_editor` CJK 双列宽光标与 `goto` 列号、按钮内移动光标不闪烁且移出恢复箭头、两个 `theme_switcher` 节点矩形不重叠且点击第 3 段进入 `mode=2` 跟随系统深浅色、中文 `date_locale` 日历/日期选择器渲染、`dockspace_begin` 首次 `layout` 双叶分栏保持与 `width`/`height` 尺寸生效（含 `column_begin` 内分栏与 `dock_load` 预设切分栏跨帧不塌缩）、动画演示页经 Godot `process` → `tick_callback` 驱动连续渲染且进度值递增 | `godot --path . -s res://tests/test_ui_fixes.gd`（无头加 `--headless`） |
| `tests/test_ext_security.gd` | 安全对抗回归测试（无头与窗口模式均通过）：逐条执行独立安全审计中构造的全部恶意调用负载——跨控件 `otp_input`/`code_editor` 缓冲 key 碰撞与小容量二次请求大 `cap` 的 `snprintf`/CUI 写入、超短 `counts`/`values`/`labels`/`node_colors`/`row_labels`/`values` 配超大 count、rows×cols int 溢出、显式超大字符串 `len`/`tlen`、非法 `track` 轨迹查看、超深 5 万层 query 嵌套与负 `field`、超大 `capacity`/`item_count` 内存分配、无看板作用域 `kanban_column` 误用与多余 `*_end` 调用、漏 `pop_clip` 的 canvas paint 回调，以及跨帧 `query_builder` 容量变化与 7 万项列表配 1 项 `item_icons`。验证进程存活并继续正常构建渲染后续帧 |

</details>

## 已知限制

- **组件覆盖范围**：UI 组件层的 C 公开函数（40 个基础原生封装 + 406 个扩展域函数，覆盖全部表格/树/网格/图表/菜单/弹层/节点/看板/停靠/编辑器/AI 组件等）均已封装；未单独暴露的是宿主运行时/渲染后端/底层输入注入等 186 个基础设施 C 接口（见上文覆盖口径）。扩展组件的预览与参数详情可在文档 Demo 的对应组件介绍页查看（含 GDScript 调用示例、opts 字段表与可交互实时预览）。`draw_*` 低层绘制原语推荐放在 `canvas` 的 paint 回调中使用；混用基础容器 `open_blocks` 与扩展 `ext_scopes` 时请务必手动成对闭合，避免交叉漏闭导致非全局 LIFO 收尾顺序。
- 下拉列表等弹出层由 CUI 在 CUI 画布内绘制，超出 `CuiView` 边界的部分会被 Control 的 `clip_contents` 裁剪；请给 `CuiView` 足够空间。
- OS 文件拖放：Windows 非嵌入窗口已通过原生 OLE `IDropTarget` 自动获得拖拽进入/移动/离开的悬停高亮与精确落点；无头模式、嵌入式子窗口或非 Windows 平台回退为 `Window.files_dropped` 松手桥（无拖拽悬停信号，落点取 `get_local_mouse_position()`，可手动调 `set_file_hover()`/`drop_files()` 补充）。`title_bar` 标题栏组件只作为 CUI 容器参与布局与按钮交互，不响应原生窗口拖动或双击最大化；需要原生窗口行为时可由应用自己在回调中调用 `DisplayServer` / `Window` API。
- 鼠标位于 `CuiView` 区域内时由 CUI 设置系统光标形状（`DisplayServer.cursor_set_shape`，按上次形状去重，并同步 `Control.default_cursor_shape` 防止 Godot Viewport 鼠标输入处理与帧末光标设置互相覆盖导致按钮内光标闪烁），离开后恢复箭头并重置缓存。
- 增量渲染只减少 CPU 绘制；只要产生 damage，就会把整张 RGBA 帧缓冲经 `Image::set_data` 复制并整纹理上传（逻辑 1100×760 约 3.35 MB/次，默认 125% 拉伸下物理像素 1375×950 约 5.23 MB/次，4K×2x 约 132 MB/次）；没有额外的中间上传缓冲。
- 状态按 `id` 永久保存在 `CuiView` 中；动态生成的 id 请配合 `clear_state()` / `reset_states()` 清理。
- 触控板滚动相位：Pan 手势与触控板平滑小数滚轮（`factor` 非整数或 `<1`）映射到 CUI `CUI_SCROLL_FINGERS`，停顿约 140ms 后进入 `CUI_SCROLL_MOMENTUM` 让横向滑动行（swipe 行）自行收尾，再过约 450ms 复位回 `CUI_SCROLL_WHEEL`；失焦/失窗口焦点发送 `CUI_SCROLL_CANCELLED`，整数 `factor>=1` 的普通鼠标滚轮立即切回 `WHEEL` 保持原行为。Pinch 手势仍走 `cui_input_pinch` 独立缩放通道。由于 Windows 鼠标消息不携带系统原生触控板触点相位，相位边界依赖上述平滑度启发式与时间窗口，具体手感取决于触控板驱动上报的事件粒度。
- 帧构建方法只能在 `frame_callback` 内调用；帧外调用会被安全忽略。帧内异常/重入安全：标题栏按钮与标题栏双击的窗口模式切换通过 `DisplayServer` deferred 在通知/输入回调返回后执行，单击拖动模态循环返回后先按 `ObjectDB`/`generation`/`impl_` 校验视图仍存活再访问内部状态；无障碍 RID 释放统一 deferred 到 `in_accessibility_update == false` 后由 `DisplayServer` 执行，因此脚本在无障碍更新通知内开关属性或销毁视图也不会触发同步 `free_element` 报错或泄漏。字体路径/`load_system_cjk`/`load_emoji` 在帧内修改会延迟到当前帧结束后重启 CUI 上下文。字体重启会保留控件焦点（新上下文首帧恢复）和已封装值状态（按 `id` 保存的勾选、滑块值、下拉索引、输入文本缓冲、日期值、图片视图缩放、Emoji 最近使用及终端输出缓冲等），但 CUI 内部文本光标/选区/撤销栈、日历当前浏览月份视图（回退到选中日期所在月）与滚动位置等瞬态状态会重置。
- 模板导出 DLL 可编译，但本机未安装导出模板，未验证实际导出包。

## 第三方与许可

- **[CUI](https://github.com/yappologistic/CUI)** — MIT 许可证，见 [`third_party/cui/LICENSE`](third_party/cui/LICENSE)。内嵌版本：`third_party/cui/VERSION`（master `e81631ff4980e1f9b1eca98c476f94db1a3325eb`，2026-12-29），维护说明见 [`third_party/cui/THIRD_PARTY.md`](third_party/cui/THIRD_PARTY.md)。
  - 本仓库对 `cui.h` / `cui.c` 维护三处本地补丁（源码中以 `/* GodotCUI local patch */` 标记，清单与细节见 [`third_party/cui/THIRD_PARTY.md`](third_party/cui/THIRD_PARTY.md)，未向上游提 PR）：① `cui_glyph_provider` 外部字形钩子，桥接 Godot `TextServer` 字形；② `cui_strings.ymd` 中文年月日格式（`2027年1月` / `2027年5月1日`）；③ `code_editor` 东亚宽字符按 2 列格度量光标/选区/点击/列号。不改变原 MIT 许可与版权头。
  - 本地补丁维护在 Git 分支 **`cui`** 上（基于上游提交分支并提交补丁到上游源文件，不用 `.patch` 文件）。同步上游时运行本地脚本 `tools\sync_cui.bat --dry-run` 预览、`tools\sync_cui.bat` 合并 `cui-upstream/master` 进 `cui` 分支并调用上游 `tools/amalgamate.py` 重新生成 `third_party/cui`（可加 `--ref <tag>` 指定上游版本）；该脚本在临时 worktree 中执行，合并冲突时不会改动 `cui` 分支或 `third_party/cui`。同步后需重新执行 `build.bat` 编译并跑测试（`tools/` 已被 `.gitignore` 忽略，脚本仅保留在本地）。
  - CUI 内嵌字体/数据许可：[Inter](third_party/cui/LICENSE-Inter.txt) 与 [Geist](third_party/cui/LICENSE-Geist.txt)（OFL 1.1）、[Lucide](third_party/cui/LICENSE-Lucide.txt)（ISC）、[Unicode](third_party/cui/LICENSE-Unicode.txt)（Unicode License V3）。
- **[godot-cpp](https://github.com/godotengine/godot-cpp)** — MIT 许可证，见 [`godot-cpp/LICENSE.md`](godot-cpp/LICENSE.md)。
- **本项目本体**（包括 `src/`、`addons/`、`demo/`、`tests/`）采用 **[MIT 许可证](LICENSE)** 开源 —— Copyright (c) 2027 IndexZero325。CUI、godot-cpp 及 CUI 内嵌字体/数据仍遵循上文各自许可证；再分发时请同时保留各上游版权与许可证文本。
