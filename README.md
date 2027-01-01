**English** | [简体中文](README.zh-CN.md)

<div align="center">

<img src="docs/images/banner.png" alt="Godot CUI banner" width="100%">

# GodotCUI

**A Complete Godot 4.7 GDExtension Wrapper for the [CUI](https://github.com/yappologistic/CUI) Immediate-Mode UI Library**

Build Godot UIs directly with high-performance C immediate-mode UI — full widget ecosystem · Chinese CJK · color emoji · native IME · Godot font interop · accessibility bridge

![Godot](https://img.shields.io/badge/Godot-4.7%2B-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%20x86__64-0078d7?logo=windows&logoColor=white)
![C++](https://img.shields.io/badge/C%2B%2B-17-00599c?logo=cplusplus&logoColor=white)
[![CUI](https://img.shields.io/badge/CUI-master%20e81631f%20%7C%20MIT-f97316)](https://github.com/yappologistic/CUI)
![GDExtension](https://img.shields.io/badge/GDExtension-Software%20Renderer-6366f1)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Component Pages](https://img.shields.io/badge/%E7%BB%84%E4%BB%B6%E9%A1%B5-329%20%2F%2023%20%E5%A4%A7%E7%B1%BB-0ea5e9)

**[Features](#features)** · **[Screenshots](#screenshots)** · **[Quick Start](#quick-start)** · **[Component Coverage](#component-coverage)** · **[API Reference](#api-reference)** · **[Architecture](#architecture)** · **[Build and Test](#build-and-test)**

</div>

---

GodotCUI wraps CUI (a C immediate-mode UI library) as a standard Godot node, **`CuiView : Control`**. You can describe the interface on the fly in concise GDScript inside `frame_callback`, or call the full set of extension component methods directly (such as `view.line_chart(...)` and `view.table_begin(...)`). Rendering is performed by CUI's software rasterizer into RGBA pixels that are then applied to an `ImageTexture`, so **the Forward+, Mobile, and Compatibility rendering backends all behave identically**, with no reliance on Godot 2D renderer features.

## Features

- **Complete UI component coverage**: Out of CUI's 632 exported C functions, **all 446 UI component functions are callable from GDScript** (40 native methods + 406 component-domain functions), covering everything from basic buttons and input boxes to data grids, 20+ chart types, node editors, kanban boards, dockable workspaces, code/Markdown/rich-text editors, and AI chat components.
- **329 dedicated component documentation pages**: A built-in "component library docs" style demo app (23 categories, 329 component intro pages + 1 overview page, 330 pages in total). Each page is presented in English with an intro, a live interactive preview, sample call code, and an `opts` parameter table, with keyword filtering in the left sidebar.
- **Chinese CJK and Godot font interoperability**: System CJK font fallback is loaded by default; `use_godot_fonts` uses a custom `cui_glyph_provider` hook so Godot's `TextServer` (FreeType hinting, grayscale antialiasing) supplies glyph bitmaps and advances, leaving CUI focused on layout and rendering.
- **Color emoji and localized dates**: Color emoji are rendered natively through Godot's `TextServer` (FreeType + HarfBuzz) from the system font (Windows `seguiemj.ttf`), supporting COLR v1 gradients and v0 layering, composite glyphs, and skin-tone/ZWJ sequences, powering `emoji()`, `emoji_picker`, and canvas `draw_emoji`; calendars/date pickers support Chinese and English via `date_locale` and automatic locale detection through `TranslationServer`.
- **Native Chinese input method (IME)**: Reuses Godot's IME pipeline; the candidate window automatically follows the CUI caret (accounting for HiDPI stretch scaling), and preedit text with selection highlight is drawn as an overlay on the CUI canvas.
- **Crisp HiDPI stretching**: With `canvas_items` and 1.25 stretch, logical 1100×760 maps precisely to physical 1375×950. Fonts are rasterized at physical pixel resolution, aligning CUI texture pixels 1:1 with screen pixels.
- **Rich system and editor capabilities**: File drop zones (Windows native OLE `IDropTarget` bridge automatically drives hover highlighting and exact drop positions) with simulated drops, native OS file dialogs (automatic deferred invocation within a frame to prevent reentrancy), trackpad scroll phase arbitration (distinguishing finger scroll, momentum, and mouse wheel to coordinate horizontal swipe rows with vertical scrolling), an ANSI color embedded terminal, a handwritten signature pad, a zoomable image viewer/cropper/comparison tool, a pure-CUI custom title bar component (decoupled from native window flags), and following the OS "reduce motion" setting.
- **Native accessibility bridge**: Opt-in via `accessibility_enabled`, synchronizing CUI semantic snapshots into Godot 4.7's accessibility system (Windows AccessKit). Password field values are always empty strings to protect privacy, and RID releases are strictly deferred outside notifications.
- **Robust immediate-mode lifecycle and reentrancy safety**: Control value state persists across frames by `id` and survives font restarts; cross-paint arrays/strings go into frame-lifetime pools (`arena_vec`/`FrameStrings`); unclosed begin/end pairs are automatically closed in LIFO order at end of frame; removing/freeing nodes during callback reentry is guarded by `ObjectDB` + `generation` liveness checks; font restarts, context stops, synchronous `CuiView` `free()`, or software renderer destruction triggered inside a CUI paint callback (during `cui_end_frame` traversal) are automatically deferred until `cui_end_frame` returns for unified cleanup, eliminating use-after-free during traversal.

## Screenshots

All screenshots below come from the repository's built-in documentation-style all-components demo (run `godot --path .` directly to try it), at a physical resolution of 1375×950:

| Component Library Docs Overview (Light Theme) | Data Visualization: Line Chart, Area, Annotations, and Legend |
| :---: | :---: |
| <img src="docs/images/overview.png" alt="Component library docs overview" width="100%"> | <img src="docs/images/line_chart.png" alt="Line chart line_chart" width="100%"> |

| Node Editor (Dark Theme) | Virtualized Data Grid (5000 rows built on demand) |
| :---: | :---: |
| <img src="docs/images/node_editor.png" alt="Node editor dark mode" width="100%"> | <img src="docs/images/data_grid.png" alt="Data grid data_grid" width="100%"> |

| AI Chat Bubbles (Grouped avatars, Markdown, read receipts) | Property Inspector (Two-column draggable split and property control groups) |
| :---: | :---: |
| <img src="docs/images/chat_message.png" alt="AI chat bubbles" width="100%"> | <img src="docs/images/inspector.png" alt="Property inspector inspector" width="100%"> |

## Quick Start

### Option 1: Run the Built-in Demo (Recommended First)

Requirements: Godot **4.7+** (verified on **4.7.2**). If the repository already includes prebuilt editor DLLs, you can run it directly:

Open and run directly in the **Godot Editor**:

1. In the Godot 4.7 Project Manager, use "Import / Open" on `project.godot` in the **repository root** (do not create or import the `demo/` subdirectory as a standalone project; if a nested `project.godot` appears inside `demo/`, the editor treats all of `demo/` as an independent subproject and ignores it, hiding demo files from the FileSystem panel).
2. In the left "FileSystem" panel, expand `demo/` and double-click **`res://demo/main.tscn`** (root node is `CuiView`, script is `demo/main.gd`).
3. Press **F5** (Run Project; the main scene is already set to `demo/main.tscn`) or press **F6 when `main.tscn` is the current scene** to run the component docs demo (329 component pages + 1 overview page).
   - `demo/main.gd` is a runtime immediate-mode script (not `@tool`), so not seeing CUI controls drawn in the editor's 2D viewport preview is normal; they display normally once you run the game.
   - If the first open reports that the `CuiView` class does not exist, wait for the editor to finish scanning extensions, or open the project once in the editor / run `--import` below once so Godot registers `addons/cui/cui.gdextension`.

You can also run it directly from the command line:

```bash
# On a fresh clone, run once to generate .godot extension configuration (extension_list.cfg)
godot --headless --path . --import

# Launch the 329-page component docs demo (equivalent to pressing F5 in the editor)
godot --path .
```

### Option 2: Integrate into Your Own Godot Project

`cui.gdextension` references dynamic libraries via `res://bin/...`, so copy the following directories keeping their exact locations unchanged:

1. Copy `addons/cui/` from this repository to `addons/cui/` in your project.
2. Copy the two `.dll` files under this repository's `bin/` into your project's `res://bin/` (editor build `libcui_godot.windows.editor.x86_64.dll` and release build `libcui_godot.windows.template_release.x86_64.dll`).
3. Restart the editor once or run `--headless --import`; `CuiView` is automatically registered as an available node class (it can also be used in GDScript via `ClassDB.instantiate("CuiView")` or on scene nodes with `class_name`).

### Minimal Runnable Example

Add a `CuiView` node to your scene and attach a script (or write a script with `extends CuiView` directly), and set `frame_callback` to your build function:

```gdscript
extends CuiView

var name_text := ""
var notify := true

func _ready() -> void:
	frame_callback = _build
	text_changed.connect(func(id, text): print("Input: ", id, " = ", text))

func _build() -> void:
	column_begin({ "pad": 20, "gap": 12 })
	heading("Hello, CUI", 1)
	secondary("This is a Godot Control; rendering and input run inside CUI.")
	name_text = input("name", { "label": "Name", "placeholder": "Enter your name...", "text": name_text })
	notify = checkbox("notify", "Enable notifications", notify)
	if button("OK", { "variant": "primary", "icon": "check" }):
		print("Confirmed: ", name_text)
	badge("Ready", { "tone": "success", "icon": "check" })
	progress(0.6, { "label": "Progress", "show_value": true, "tone": "accent" })
	column_end()
```

> Note: `column_begin/end` are plain function calls rather than block statements, so child lines in GDScript cannot be indented further like Python `with` blocks; here they are listed flush at the same indentation level in sequence.

Try components from the extension registry next (supports direct named calls `view.<short_name>(...)` or unified dispatch via `cui_call`):

```gdscript
func _build() -> void:
	# Direct named method call: line chart
	line_chart("lc_demo", [
		{ "name": "Revenue", "values": [12, 18, 15, 24, 30, 42] },
		{ "name": "Cost", "values": [8, 11, 10, 14, 16, 19] },
	], { "width": 520, "height": 200, "area": true, "smooth": true })

	# Equivalent form: unified dispatch (segmented args: id, options, default index, opts)
	var seg = cui_call("segmented", ["mode_seg", ["Day", "Week", "Month"], 0, {}])

	# begin/end sub-interfaces also work (missing end is closed at end of frame, but pair them manually)
	var cols = [{ "title": "Metric", "width": 140 }, { "title": "Value", "width": 100, "align": "right" }]
	cui_call("table_begin", ["t_demo", cols, { "striped": true }])
	for row in [["Q1", 128], ["Q2", 256]]:
		cui_call("table_row", [false])
		cui_call("table_cell_text", [str(row[0])])
		cui_call("table_cell_text", [str(row[1])])
	cui_call("table_end", [])
```

### Building from Source

Requirements: Windows x86_64, Godot 4.7, MinGW-w64 GCC 16.2 (default location `%USERPROFILE%\tools\mingw64`), Python 3 + SCons.

```bat
build.bat                    :: Editor DLL (target=editor)
build.bat template_release   :: Release template DLL (target=template_release)
```

`build.bat` sets up the MinGW PATH and clears conflicting `MINGW_PREFIX`/`MSYSTEM` variables, then actually runs:

```
python -m SCons platform=windows target=editor arch=x86_64 use_mingw=yes
```

Build artifacts are output to `bin/libcui_godot.windows.editor.x86_64.dll` and `bin/libcui_godot.windows.template_release.x86_64.dll`. The first build compiles the `godot-cpp` static library with SCons (takes a few minutes); subsequent incremental builds only recompile changed `.cpp` files.

## Component Coverage

CUI `cui.h`'s **632 `CUI_API` functions** are strictly divided into three non-overlapping parts:

| Scope | Function Count | Handling |
| --- | ---: | --- |
| Base component functions | 40 | Wrapped as `CuiView` native ClassDB methods (corresponding to the 37 base intro pages plus signature pad helper functions, plus the native bridge component `subviewport`) |
| UI component-domain functions | 406 | **100% wrapped** as extension methods (405 canonical short names + `canvas_ex` alias, totaling 410 registered extension methods); every visual component has its own intro page |
| Host infrastructure functions | 186 | `cui_app_*` standalone window loops, `cui_gl_*`/`cui_gpu_*`/`cui_sw_*` render backends, `cui_input_*` input injection, frame loops, and low-level buffer loading, etc., replaced by Godot's host loop, input bridge, and font/image systems |

The demo's **23 categories · 329 component pages** are distributed as follows (filtering by component title or method name in the left search box is most convenient):

| Category | Pages | Representative Components (Selection) |
| --- | ---: | --- |
| Layout containers | 12 | `column`, `row`, `box`, `scroll`, `card`, `split`, `accordion` |
| Text typography | 7 | `text`, `heading`, `label`, `secondary`, `muted`, `code`, `link` |
| Actions and feedback | 4 | `button`, `icon_button`, `badge`, `progress` |
| Form controls | 50 | `checkbox`, `toggle`, `slider`, `select`, `input`, `color_picker`, `number`, `segmented`, `rating`, `knob`, `fader`, `otp_input`, `tag_input` |
| Images and media | 6 | `image`, `image_viewer`, `signature_pad`, `cropper`, `image_compare`, `subviewport` |
| Dates, emoji, and terminal | 5 | `calendar`, `date_picker`, `emoji`, `emoji_picker`, `terminal` |
| System integration | 4 | `dropzone`, `file_dialog`, `title_bar`, `accessibility` |
| Menus and popovers | 19 | `alert`, `tooltip`, `menu`, `menu_item`, `context_menu`, `popover`, `dialog`, `sheet`, `command_palette`, `toast`, `tour` |
| Navigation and toolbars | 21 | `tabs`, `doc_tabs`, `tab_bar`, `nav_item`, `breadcrumb`, `pagination`, `stepper`, `toolbar_*`, `status_bar_*` |
| Feedback and display | 27 | `avatar`, `icon`, `banner`, `banner`, `empty_state`, `skeleton`, `spinner`, `metric`, `meter`, `loader`, `toc` |
| Collaboration and online | 3 | `selection_ring`, `presence`, `presence_pill` |
| Menus and accounts | 1 | `user_menu` |
| Theme switching | 2 | `theme_switcher`, `theme_toggle` |
| Data lists and tables | 26 | `table`, `data_grid`, `virtual_list`, `list_item`, `tree`, `tree_table`, `kanban`, `reorder`, `carousel`, `card_stack`, `file_browser` |
| Charts and visualization | 28 | `line_chart`, `bar_chart`, `donut_chart`, `radar_chart`, `scatter_chart`, `candlestick`, `heatmap`, `sankey`, `funnel`, `flame_graph`, `curve_editor` |
| Text and code editing | 10 | `code_block`, `code_editor`, `markdown`, `rich_editor`, `diff_view`, `hex_view`, `json_view` |
| Developer tools | 21 | `api_explorer`, `blame`, `commit_graph`, `feature_flags`, `keymap`, `pipeline`, `problems`, `query_builder`, `regex_tester`, `trace_view` |
| Nodes and dock panels | 19 | `node_editor`, `board_canvas`, `node_pins`, `node_links`, `canvas_controls`, `dock` icon bar, `dockspace`, `dock_panel`, `dock_layout_io` |
| Inspector and logs | 14 | `inspector`, `inspector_group`, `prop_bool`/`int`/`float`/`color`/`text`/`enum`/`vec`, `log_view` |
| AI and collaboration | 14 | `chat_message`, `chat_composer`, `reasoning_block`, `tool_call`, `agent_plan`, `agent_status`, `model_picker`, `prompt_suggestions` |
| Voice and media | 6 | `control_tile`, `now_playing`, `voice_orb`, `voice_wave`, `voice_note`, `voice_session` |
| Motion, decoration, and canvas | 22 | `canvas`, `draw_*` drawing primitives, `gradient_text`, `shimmer_text`, `typewriter`, `spotlight`, `live_cursors` |
| Schedule and dates | 8 | `week_calendar`, `month_calendar`, `range_calendar`, `date_range_picker`, `gantt`, `timeline_item`, `date_utils` |

> Some component pages have a `"cat"` that is finer-grained than the default domain category (such as "Theme switching" and "Menus and accounts"); the table above faithfully lists the categories as actually merged at runtime.

### Extension Component Calling Conventions

- **Two equivalent calling styles**:
  - Dynamic named methods: `view.line_chart("lc1", [...], {...})`. If a short name collides with an inherited Godot method (such as `draw_rect`), the direct method is automatically bound as `ui_<short_name>` (e.g. `view.ui_draw_rect(...)`).
  - Unified entry point: `view.cui_call("line_chart", ["lc1", [...], {...}])`, compatible with `"cui_line_chart"` prefix and `"line_chart_ex"` suffix alias lookup. `view.get_cui_methods()` returns all registered short method names, and `view.get_method_page(name)` looks up the corresponding intro page id.
- **Naming**: `cui_foo_ex` -> `"foo"`; non-`_ex` functions drop the `cui_` prefix; begin/end and row/item sub-interfaces such as `table_begin` / `table_row` / `table_end` are also registered independently.
- **Parameter mapping**: Positional argument order matches the C signature minus `cui_ctx *ui`; adjacent `(pointer, count)` pairs merge into a single `Array` / `Packed*Array`; trailing `const cui_*_opts*` become a single `opts` Dictionary; `char *buf, size_t cap` is managed via an internal buffer persistently allocated by `id`.
- **Common `opts` types**: Colors accept `Color`, semantic tokens (`"accent"`, `"surface"`, etc.), or `"#hex"`; `cui_size` accepts numbers (fixed points), `"fill"`/`"grow"`, `"fit"`, `"50%"`, or `{kind, value}`; enum fields mostly support either string names (`"top"`, `"primary"`, etc.) or CUI integer constants; icon names support common friendly names (`"check"`, `"settings"`, etc.) as well as CUI icon strings.
- **State read/write**: `float*`/`int*`/`bool*` and text buffers are stored in `CuiView`'s internal persistent state by `id` (or `id + suffix`); stateful handlers return a `Dictionary` carrying the current value (such as `{"value": ..., "changed": ...}`, with exact field descriptions in the doc page `opts`), which can be read back with `view.get_ui_state(key)` or reset with `clear_state(id)` / `reset_states()`.
- **Scope safety**: `*_begin` pushes the corresponding C-side `end` onto `ext_scopes`, and unclosed scopes are automatically closed in LIFO order at end of frame; `*_end` only actually calls the C `end` when `pop_scope` matches the top of the stack. Manual paired closing is recommended, and avoid cross-leaving `box_begin` from base containers interleaved with unclosed extension `begin` calls (the two stacks are finalized separately).
- **Custom drawing canvas**: The callback of `cui_call("canvas", [id, width, height, paint_callable, opts])` runs during the paint phase (`info` is a Dictionary containing `x,y,w,h,id` in window logical point coordinates). Inside the callback, use drawing primitives such as `view.cui_call("draw_rect", ...)`, `draw_text`, `draw_line`, and `push_clip`/`pop_clip`; a missing `pop_clip` inside the callback is automatically closed when the callback returns. Explicit `len` values for `draw_*` are always clamped to the string's actual UTF-8 byte length.

## Documentation Demo Notes

The demo scene (`demo/main.tscn` + `demo/main.gd`) has a logical canvas of 1100×760 (physical 1375×950 at 1.25 stretch):

- **Directory structure**: The original 37 pages are defined in `main.gd`, and the remaining 291 standalone pages come from 13 category scripts `demo/cat_<domain>.gd` (merged via `EXT_CATALOG_SCRIPTS` in `_load_ext_catalogs()` inside `_ready()`). Each `cat_*.gd` implements four interfaces — `category_name()`, `items()`, `docs()`, and `preview(page_id, view)` — using `"cat"` to specify the group and `"methods"` to declare the extension short method names covered by that page.
- **Left navigation**: 216 logical points wide, with a `search` filter box at the top supporting real-time filtering by component title or English method name, and a category-grouped scrolling list below with the currently selected item highlighted.
- **Top toolbar and status bar**: Switch `dark_mode`, 8 accent colors (neutral/purple/blue/green/amber/orange/coral/rose), `font_scale` (85%–130%), and `use_godot_fonts` in real time. The bottom status bar shows the latest interaction events, frame time, and other rendering metrics.
- **Unified doc pages**: Breadcrumbs, title, intro, live preview card, GDScript code card, two-column `opts` parameter table, and cyclic previous/next page navigation at the bottom. The right-hand scroll area uses a separate `id` per page (`page_scroll_<page>`), so each page remembers its own scroll position independently.
- **Script-driven**: Exposes members such as `get_page_ids()`, `go_to_page(page_id)`, `current_page`, `nav_rects`, `theme_button_rect`, `preview_rects`, and `page_render_counts` so test scripts can drive it directly.

## Architecture

```
Godot SceneTree / Input / IME / AccessKit / TextServer
                         |
                 CuiView : Control (src/cui_view*.cpp)
                         |  _gui_input / _notification / _process / _draw
        +----------------v--------------------------------+
        |  CuiView::Impl (PIMPL state, FrameStrings,       |
        |  arena_blocks) + extension registry (ext_structs |
        |  ext_scopes, image / terminal / log modules)     |
        +----------------+-------------------------------+
                         | C API (cui.h)
           CUI immediate-mode core (cui_begin_frame -> frame_callback -> cui_end_frame)
                         |  cui_draw_data (draw command list)
           cui_sw_render software rasterizer (multithreaded, incremental)
                         |  RGBA PackedByteArray -> Image / ImageTexture
           Control._draw() texture + IME preedit overlay
```

- **Two separate bridges, native and extension**: The 40 native base methods use strongly typed GDScript signatures + signals (`toggled`, `text_changed`, etc.); extension methods are batch-bound to `CuiView` in `_bind_methods` via a custom vararg `MethodBind` (`CuiExtMethodBind`), all forwarding uniformly to `cui_call` to look up and execute the handler. This keeps the native feel of `view.foo(...)` while avoiding thousands of lines of repetitive binding boilerplate.
- **Memory and paint safety**: Many CUI components store pointers to `opts` or data arrays in `paint_data` and only read them when drawing at `cui_end_frame`. In the extension layer, all strings are interned through `FrameStrings` (`std::deque<std::string>`) and all structs/numeric arrays go into `arena_blocks` (`shared_ptr<vector<T>>`), all cleaned uniformly before the next frame's `cui_begin_frame` and never reallocating mid-frame, completely avoiding cross-paint UAF; text buffer capacities always use the underlying vector's real `size()`.
- **Modular source layout**: Public declarations live only in `src/cui_view.h` (PIMPL, with `struct Impl` forward-declared publicly and a private `impl_` pointer), while the full internal `Impl` is in `src/cui_view_impl.h`; native methods are split by responsibility into files like `cui_view_widgets_*.cpp`, and the extension part is split into `cui_ext.h/.cpp` core + 13 `src/cui_ext_<domain>.cpp` domain files (`CUI_EXT_REGISTER` static self-registration, aggregated on first use of `get_registry()`). `SConstruct` compiles all top-level source files using `Glob("src/*.cpp")`.

<details>
<summary><b>Deep Dive: Godot Font Hooks, AccessKit Accessibility Bridge, and IME Coordinate Mapping</b> (click to expand)</summary>

- **Godot glyph provider**: When `use_godot_fonts` is enabled, `Impl::cb_godot_advance` / `cb_godot_bitmap` callbacks are registered via the local patch `cui_set_glyph_provider` before `cui_begin_frame` to call back into Godot's main `TextServer`: fetching `FontFile` grayscale AA bitmaps with MSDF and subpixel positioning disabled, `Vector2i(px, 0)` size bitmaps, and integer pixel advances (alpha of LA8 at offset +1); pixels are first stored in `Impl::glyph_scratch` for CUI to copy into its R8 atlas. The icon font (Lucide) still uses CUI's built-in stb_truetype.
- **Accessibility bridge**: After enabling `accessibility_enabled`, call `cui_semantics_enable(ui, true)` and call `queue_accessibility_update()` after `process` completes a frame; strictly call `accessibility_update_*` only inside `NOTIFICATION_ACCESSIBILITY_UPDATE`, and attach the hierarchy solely via `accessibility_create_sub_element` under `CuiView`'s own element. Each batch fully re-pushes role/name/value (always empty for passwords)/bounds/flags/checked and two actions (because Godot AccessKit sets `ae->node` to null after pushing). All RID releases uniformly use `DisplayServer.call_deferred("accessibility_free_element", rid)` to run outside notifications; on `NOTIFICATION_ACCESSIBILITY_INVALIDATE`, only the local map is cleared.
- **IME coordinate conversion**: Logical caret points are converted to window physical pixels via `stretch_transform * global_transform_with_canvas`, then to screen coordinates via the window's `screen_transform` before calling `window_set_ime_position`; `NOTIFICATION_OS_IME_UPDATE` reads `DisplayServer.ime_get_text()/ime_get_selection()` and draws them as an overlay with `draw_string` using the preedit font.
- **In-frame reentrancy protection**: After `frame_callback`, checks `ObjectDB::get_instance(vid)` and `generation` to ensure the view/context has not been destroyed or restarted.

</details>

<details>
<summary><b>Supplementary Reference: Complete Notes on the Frame Loop, Render Buffers, and Platform Bridging</b> (click to expand)</summary>

- **Modular source organization**: Public class declarations live only in `src/cui_view.h` (where `struct Impl` is merely forward-declared and `impl_` is a private pointer). The full internal `CuiView::Impl` definition is centralized in `src/cui_view_impl.h` (member methods are declared only, and every method body is defined exactly once in non-`inline` form as `CuiView::Impl::method_name` in the corresponding `.cpp`); generic `Dictionary`/`Variant` parsing, enum mapping, `FrameStrings`, and color helpers live in `namespace godot::cui_detail` (declared in `cui_detail.h`, defined in `cui_detail.cpp`, with internal color token/icon tables kept only in an anonymous namespace in `cui_detail.cpp`), and `cui_view_impl.h` uses `using namespace cui_detail` for the split implementation files without polluting the public header. `CuiView`'s own member functions and `Impl` functions are split by responsibility across flat `cui_view*.cpp` files at the top level of `src/` (see the directory structure above for the file list); the extension component registry, dynamic vararg `MethodBind` (`CuiExtMethodBind`, whose `call` passes the argument array through to `CuiView::cui_call`), and shared helpers live in `src/cui_ext.h`/`cui_ext.cpp`, and the 13 component domain implementations live in their respective `src/cui_ext_<domain>.cpp` files and statically register into a global builder list via `CUI_EXT_REGISTER` (`get_registry()` aggregates and deduplicates once on first use, so no central method table needs manual maintenance).
- `CuiView::Impl` (PIMPL) holds `cui_sw_renderer`, `cui_ctx`, the RGBA buffer, `ImageTexture`, input method state, widget state saved by `id`, and the Godot font bridge cache (mapping CUI font byte pointers `font_data` to `FontFile`/`RID`, cleared on `stop()`).
- `_enter_tree` creates the CUI context (`cui_create` + software render iface), loads fonts, and registers platform callbacks (clipboard, cursor, text input rect); when `use_godot_fonts` is enabled, Godot `TextServer` advance/bitmap callbacks are registered via `cui_set_glyph_provider` before the first frame's `cui_begin_frame` (destroyed with the context on `stop()`/`cui_destroy`, and pixels returned by the bitmap callback are kept in `Impl::glyph_scratch` until CUI copies them into the R8 atlas).
- `_process`: When the view is visible, first calls the optional `tick_callback.call(delta)` and re-checks `ui` and visibility (guarding against reentrant destruction/hiding inside the callback), then renders as needed (`dirty` / `cui_needs_redraw` / timed wakeup via `cui_next_wakeup`); accumulated time from skipped idle frames is passed as `dt` to the next `cui_begin_frame`; pixel dimensions stay consistent with CUI's `(int)(vw * scale + 0.5)` (if either side after rounding is less than 1 or exceeds 8192, the frame is skipped immediately without marking dirty, avoiding useless per-frame rebuilds at extreme aspect ratios); calls `cui_begin_frame` → `frame_callback` → closes unclosed containers → `cui_end_frame`, using a generation counter to prevent accessing an already-destroyed CUI context after removing the node inside a callback/signal; `cui_sw_render` then renders directly into a `PackedByteArray` frame buffer, rendering only dirty regions (incremental rendering), and decides whether to upload the texture and call `queue_redraw()` via `cui_sw_last_damage` (`Image::set_data` still copies the full frame to the CPU Image and uploads the whole texture).
- `_gui_input`: Maps Godot mouse/wheel/touch/keyboard events to `cui_input_*`; text is converted from `InputEventKey.unicode` to UTF-8 and passed to `cui_input_text`.
- `_notification`: Handles scaling, mouse exit, focus, window focus, visibility, and IME updates.
- `_draw`: Draws the software-rendered texture plus the IME preedit overlay.
- Accessibility bridge (optional, `accessibility_enabled`): Once enabled, `cui_semantics_enable(ui, true)` produces a passive semantic snapshot on every `cui_end_frame` (strings remain valid until the next `cui_end_frame` and are copied immediately into Godot `String`s when read). After `process` finishes a frame normally, it calls `v->queue_accessibility_update()`, and Godot's `SceneTree` (when accessibility is enabled) invokes this view in the `NOTIFICATION_ACCESSIBILITY_UPDATE` notification — only then are `accessibility_update_*` / `accessibility_update_add_action` executed and elements created/updated. The hierarchy is attached solely under `CuiView`'s own accessibility element via `accessibility_create_sub_element(v->get_accessibility_element(), ...)` (not mixing in `accessibility_update_add_child`, avoiding duplicate child pushes when AccessKit rebuilds the node tree; and not attaching directly to the window root, relying on `CuiView`'s native node update pushing its `children` in that batch). Because AccessKit sets `ae->node` to null after pushing and the next `_ensure_node` only creates a blank node and restores the label, every batch unconditionally and fully pushes role, name, value (always empty string for passwords), bounds, flags, checked, and the two actions for all surviving child elements. All release paths (disappeared nodes entering `a11y_pending_free` and flushed by `flush_pending_accessibility_free()` at the top of `_process`, `stop()`, and `free_all_accessibility_elements()` i.e. toggling off / font restart / destructor / exiting the tree) never call `accessibility_free_element` synchronously, but instead call `DisplayServer.call_deferred("accessibility_free_element", rid)` on valid RIDs and clear `a11y_map`/`a11y_pending_free`; the long-lived `DisplayServer` actually frees them later in the main loop (`in_accessibility_update == false`), never losing handles or freeing inside a notification. If `v->get_accessibility_element()` is invalid (Dummy backend or uninitialized) or `!accessibility_has_element(root_rid)`, handling inside the notification is skipped safely. On `NOTIFICATION_ACCESSIBILITY_INVALIDATE`, the engine has already recursively freed the parent element and all child elements, so only the two local containers are cleared. For font restarts, `stop()` first calls `cui_semantics_enable(ui, false)` and deferred-frees all RIDs, and `start()` re-enables semantic collection on the new `ui` if `accessibility_enabled` is still true, rebuilding elements on subsequent frames.

</details>

<details>
<summary><b>Project Directory Structure</b> (click to expand)</summary>

```
src/                        C++ extension source (flat layout; SConstruct compiles Glob("src/*.cpp"))
  cui_view.h                  Public CuiView class declaration (only externally exposed header)
  cui_detail.h / .cpp         godot::cui_detail helpers for parsing/color/enum/position, FrameStrings & opts parsing
  cui_view_impl.h             Internal header: CuiView::Impl fields and method declarations
  cui_view.cpp                Lifecycle/frame orchestration, files_dropped bridge, _bind_methods
  cui_view_props.cpp          Property setters/getters, state cleanup, get_stats and other queries
  cui_view_lifecycle.cpp      Impl start/stop, context restart/keepalive, delayed teardown, platform iface & window hooks
  cui_view_fonts.cpp          Font loading (CJK/Emoji) and Godot TextServer glyph provider
  cui_view_render.cpp         Frame scheduling / software render / texture upload, IME preedit overlay
  cui_view_input.cpp          Mouse / touch / wheel / key event forwarding and notification handling
  cui_view_widgets_*.cpp      Layout / form / media / overlay native base wrappers
  cui_view_file_dialog.cpp    dropzone, file drop overlay, native file dialog wrapper
  cui_win_drag_drop.h/.cpp    Windows native OLE IDropTarget file drop hover & exact drop pos (Win32 safety stubs)
  cui_view_accessibility.cpp  CUI semantic snapshots to Godot AccessKit sync and action callbacks
  cui_ext.h / .cpp            Extension registry, dynamic vararg MethodBind, cui_call, arena pool, open scopes, canvas bridge
  cui_ext_<domain>.cpp        13 domain extension implementations (forms/charts/devtools/nodes_board_dock, etc.)
  register_types.h/.cpp       GDExtension entry registration
addons/cui/                   cui.gdextension (points to res://bin/*.dll)
bin/                          Prebuilt DLLs
demo/                         main.tscn / main.gd + 13 domain catalog scripts cat_<domain>.gd (all in English)
docs/images/                  README banner (banner.png) and 6 demo screenshots (1375x950 PNG)
tests/                        Automated test scripts
third_party/cui/              CUI amalgamation (cui.c / cui.h / licenses / VERSION / THIRD_PARTY.md)
godot-cpp/                    godot-cpp 4.7 compile-time static library
SConstruct / build.bat        Build configuration and convenience script
```

</details>

## API Reference

For `CuiView` native properties, methods, and signals, see the collapsible references below (for item-by-item parameters and examples of the hundreds of extension components, view the corresponding intro page directly in the demo app — the most accurate and intuitive source).

All native `opts` are optional `Dictionary` values and support string enums (`"primary"`, `"sm"`, `"center"`) or CUI integer enum values. Colors can be passed as `Color` or semantic tokens (`"accent"`, `"text_secondary"`, `"surface"`, `"border"`, `"danger"`, `"accent_foreground"`, etc.). Icons support built-in friendly names (`"check"`, `"x"`, `"plus"`, `"search"`, `"settings"`, `"user"`, `"star"`, `"heart"`, `"arrow_right"`, `"sparkles"`, etc.) or CUI icon strings.

<details>
<summary><b>Native Properties Table</b> (all property defaults and descriptions: dark_mode, fonts, IME, accessibility, title bar compatibility toggles, etc.)</summary>

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `frame_callback` | `Callable` | Empty | Called when a CUI frame needs to be built (input events, animation, timed wakeup, or `request_frame()`); when empty, placeholder content is shown. Call `request_frame()` after modifying UI state outside the callback |
| `tick_callback` | `Callable` | Empty | Called every frame in C++ `CuiView::_process(delta)` (argument is engine frame delta `delta`), triggered only while the view is visible in the scene tree; if the view is still alive and visible after the call, normal render checks continue. Suitable for driving CUI's own time-based animations/progress: calling `request_frame()` in the callback for pages containing animated components advances continuously on the engine's native vsync/frame clock without needing a Timer. Do not override `_process` in a GDScript subclass (it replaces C++ `CuiView::_process` and stops rendering) |
| `dark_mode` | `bool` | `false` | Dark/light theme, switchable at runtime (CUI includes transition animations) |
| `accent` | `int` | `0` | Accent color 0..7: neutral, purple, blue, green, amber, orange, coral, rose |
| `load_system_cjk` | `bool` | `true` | Load system CJK fallback when no font file is specified |
| `load_emoji` | `bool` | `true` | Enable color emoji rendering: by default calls Godot `TextServer` via CUI's `platform.draw_emoji` hook to render the system color emoji font (Windows `seguiemj.ttf`, supporting COLR v1 gradients / COLR v0 and composite glyph sequences) into the RGBA atlas, independent of `font_info`; falls back to CUI's built-in COLR v0 rasterizer only if loading the system emoji font fails; setting `false` does not attach the color emoji hook. Toggling at runtime restarts the CUI context |
| `date_locale` | `String` | `""` | Date text locale setting for CUI components such as calendars/date pickers. An empty string automatically uses the `TranslationServer` locale (falling back to `OS` locale if empty); starting with `"zh"` (case-insensitive) switches to Chinese month/weekday/"Today" labels, `day_first = true` (weekday array Monday-first per CUI convention), and the Chinese year/month/day format `ymd` (calendar title with 4-digit year and month number followed by Chinese year/month units; date button adding day number and Chinese day unit). Other locales restore CUI's built-in English. Modifying at runtime calls `cui_set_strings` directly and takes effect immediately without restarting the CUI context (pointers point to stable buffers held long-term by `Impl`) |
| `use_godot_fonts` | `bool` | `true` | Use Godot `TextServer` (FreeType hinting, grayscale AA, integer pixel advance) to provide glyph bitmaps and advances for non-icon text, while CUI still handles layout and software rendering; when off, falls back to CUI's built-in stb_truetype. Toggling at runtime restarts the CUI context (preserving control focus and widget state saved by `id` in `Impl`) |
| `cjk_font_path` | `String` | `""` | Specify a regular-weight font file (TTF/TTC/OTF) as fallback for BODY/MEDIUM/DISPLAY/MONO |
| `cjk_bold_font_path` | `String` | `""` | Specify a bold font file as fallback for MEDIUM/DISPLAY (e.g. `msyhbd.ttc`) |
| `font_scale` | `float` | `1.0` | Global font size scale 0.5..3.0 |
| `reduced_motion` | `bool` | `false` | The "reduce motion" value in manual mode; takes effect as the target value only when `auto_reduced_motion = false`. Applied immediately to CUI on change (`cui_set_reduced_motion`) without restart |
| `auto_reduced_motion` | `bool` | `true` | Follow Godot/OS reduce-motion preference (`DisplayServer.accessibility_should_reduce_animation()`): when `true`, syncs the system setting to CUI every frame and overrides the manual `reduced_motion` target; when `false`, uses the `reduced_motion` property value |
| `custom_title_bar` | `bool` | `false` | Deprecated compatibility property: kept read/write only for legacy scripts; **no longer modifies** the owning `Window`'s `FLAG_BORDERLESS` or any native window state, nor registers window drag / double-click maximize / system minimize-maximize-close button hooks. Use pure-CUI `title_bar_begin` / `title_bar_end` for title bars uniformly |
| `accessibility_enabled` | `bool` | `false` | Integrates Godot 4.7's native accessibility system (Windows AccessKit) with CUI semantic snapshots (`cui_semantics_enable`). When enabled, requests Godot to push updates via `queue_accessibility_update()` upon completing new frames, and inside `NOTIFICATION_ACCESSIBILITY_UPDATE` synchronizes sub-elements using `accessibility_create_sub_element` attached under `CuiView`'s own accessibility element (`get_accessibility_element()`) (Godot's native node handling `_ensure_node`s and pushes `CuiView`'s latest `children` list within that notification batch, so dynamically added/removed sub-elements refresh along with it): role mapping `button`→`ROLE_BUTTON`, `checkbox`→`ROLE_CHECK_BOX`, `text_field`→`ROLE_TEXT_FIELD` (multiline `ROLE_MULTILINE_TEXT_FIELD`). Because Godot AccessKit nulls `accesskit_node` after each pushed batch and the next batch's setter triggering `_ensure_node` only rebuilds a blank node and restores `label`, each batch unconditionally and fully pushes `role`, `name`, `value` (always pushed for text roles, always empty string `""` for passwords to clear old plaintext; cleared for non-text roles if an old value is cached), `bounds`, four flags, `checked`, and `ACTION_CLICK`/`ACTION_FOCUS` action lists. CUI currently exports only passive semantic snapshots: click actions are handed to scripts via the `accessibility_action` signal to trigger business logic (CUI button internal click logic is not exposed externally), and screen reader focus stays on the `CuiView` node managed by `SceneTree`, not yet switching native focus per semantic child node. When no screen reader is running, Godot's `SceneTree` does not send accessibility update notifications by default (global `accessibility_mode` unchanged), while `get_accessibility_snapshot()` on the CUI side is always available; on the Dummy backend or when `CuiView`'s own accessibility element is invalid, it skips silently without error. All accessibility RID releases uniformly go through `DisplayServer.call_deferred("accessibility_free_element", rid)` deferred outside notifications while immediately clearing local maps/queues (so even if a script toggles the property, restarts, or destructs inside the notification stack, synchronous `free_element` is never called under `in_accessibility_update == true` causing leaks); on `NOTIFICATION_ACCESSIBILITY_INVALIDATE` (the engine has already recursively destroyed the `CuiView` element and all its children), only `a11y_map` and `a11y_pending_free` are cleared without calling `accessibility_free_element` |
| `ime_enabled` | `bool` | `true` | Whether Godot IME and the preedit overlay are enabled |
| `software_threads` | `int` | `0` | Software render thread count; 0 uses CUI's default (CPU core count, max 8) |

</details>

<details>
<summary><b>Detailed Native Methods and Signals Table</b> (containers / text / action feedback / stateful controls / images & Emoji / calendar / terminal / files / signals)</summary>

All `opts` are optional `Dictionary` values. Keys accept string enums (such as `"primary"`, `"sm"`, `"center"`) and also CUI integer enum values. Colors can be passed as Godot `Color` or semantic token strings (such as `"accent"`, `"text_secondary"`, `"surface"`, `"border"`, `"danger"`, `"accent_foreground"`, etc.).

The tables below list directly native-bound methods; the remaining hundreds of components (tables, trees, data grids, all charts, menus, popovers, node editing, kanban, docking, inspector, Markdown/code/rich-text editing, AI chat components, etc.) are covered above in [Component Coverage and Extension Calling Conventions](#component-coverage) and can all be called directly via `view.<short_name>(...)` or `view.cui_call(...)`.

### Containers

| Method | Description |
| --- | --- |
| `column_begin(opts)` / `column_end()` | Vertical layout |
| `row_begin(opts)` / `row_end()` | Horizontal layout |
| `box_begin(opts)` / `box_end()` | Generic box (`dir` configurable) |
| `scroll_begin(opts)` / `scroll_end()` | Scroll region (with smooth scrolling and floating scrollbar) |
| `title_bar_begin(id, opts)` / `title_bar_end()` | Pure-CUI title bar container: draws the title bar background, icon, and title, and hosts custom CUI controls inside; **does not perform native borderless window switching, native window dragging, double-click maximize, or system window button actions** (if needed, users call Godot `Window`/`DisplayServer` APIs themselves in button callbacks). `opts`: `icon` (icon name, optional), `title` (title text, optional), `no_border` (default `false`), `no_window_buttons` (default `false`). Supports automatic closure of unclosed calls at end of frame |
| `spacer()` | Flexible spacer |
| `gap(size)` | Fixed gap |
| `separator()` | Separator line |

Common container `opts` keys: `id`, `width`/`height` (number = fixed points, `"fill"`/`"grow"` fill, `"fit"` fits content, `"50%"` is percentage of parent container), `min_width`/`max_width`/`min_height`/`max_height`, `pad`, `pad_x`, `pad_y`, `pad_top/right/bottom/left`, `gap`, `columns`, `min_column_width`, `wrap`, `align` (`"start"`/`"center"`/`"end"`/`"stretch"`/`"baseline"`), `justify` (`"start"`/`"center"`/`"end"`/`"between"`/`"around"`), `bg`, `border`, `border_color`, `radius` (and `radius_tl/tr/br/bl`), `elevation` (0..3), `scroll_x`/`scroll_y`, `clip`, `opacity`.

Scroll region `opts`: `id`, `width`, `height`, `horizontal`, `pad`, `gap`, `fade_edges`, `fade_color`.

### Text

| Method | Description |
| --- | --- |
| `text(text, opts)` | General text; `opts`: `font` (`"body"`/`"medium"`/`"display"`/`"mono"`), `size`, `color`, `align` (`"start"`/`"center"`/`"end"`/`"left"`/`"right"`), `nowrap`, `tabular`, `width`, `max_width` (pixel cap; internally constrains width with a zero-padding column container of the same width to ensure the line wrapper wraps at the final width), `line_height` |
| `heading(text, level = 2)` | Heading, `level` 1..4 |
| `label(text)` / `secondary(text)` / `muted(text)` | Medium weight / secondary color / small muted text |
| `code(text)` | Inline code style |
| `link(text) -> bool` | Link, returns `true` when clicked |

### Actions and Feedback

| Method | Description |
| --- | --- |
| `button(text, opts) -> bool` | Button, returns `true` when clicked. `opts`: `variant` (`"default"`/`"secondary"`/`"primary"`/`"outline"`/`"ghost"`/`"danger"`/`"link"`), `size` (`"sm"`/`"md"`/`"lg"`), `icon`, `icon_right`, `tooltip`, `shortcut` (hint text, e.g. `"Ctrl S"`), `disabled`, `loading`, `full_width`, `selected`, `width`, `color` |
| `icon_button(icon, opts) -> bool` | Square icon button; `opts` same as `button` |
| `badge(text, opts)` | Badge. `opts`: `tone` (`"neutral"`/`"info"`/`"success"`/`"warning"`/`"danger"`/`"violet"`/`"teal"`/`"rose"`/`"accent"`), `dot`, `solid`, `icon`, `size` |
| `progress(value, opts)` | Progress bar `0..1`. `opts`: `indeterminate`, `tone`, `height`, `label`, `show_value`, `dither`, `width` |

The icon mapping table has 183 built-in names covering all `CUI_ICON_*` icon macro names and common aliases (such as `"check"`, `"x"`, `"plus"`, `"minus"`, `"search"`, `"list"`, `"zoom_in"`/`"zoom_out"`/`"zoom"`, `"maximize_2"`, `"square"`, `"settings"`, `"user"`, `"bell"`, `"trash"`, `"pencil"`, `"copy"`, `"eye"`, `"lock"`, `"star"`, `"heart"`, `"info"`, `"warning"`, `"sun"`, `"moon"`, `"refresh"`, `"arrow_right"`, `"sparkles"`, `"play"`, etc.), and you can also pass CUI icon strings directly (single-character UTF-8 icon code points). `theme_switcher` already wraps internal node IDs with `cui_push_id` keyed by `state_key` so multiple switchers on the same page do not collide or overdraw; the 3rd segment (follow system, `mode=2`) immediately applies the theme per `DisplayServer.is_dark_mode()` and syncs `dark_mode`. In `code_editor`, CJK/full-width characters are counted as 2 monospace columns for caret, selection, find highlighting, click hit-testing, and `code_editor_goto` column numbers (byte offsets remain UTF-8 bytes).

### Stateful Controls

State is stored in `CuiView` by `id` and persists across frames; `default_value` takes effect only when first created.

| Method | Description |
| --- | --- |
| `checkbox(id, label, default_value = false, opts) -> bool` | Checkbox; `opts`: `description`, `disabled`, `indeterminate` |
| `toggle(id, label, default_value = false, opts) -> bool` | Toggle switch; `opts` same as above |
| `slider(id, label, min_value, max_value, default_value = 0.0, opts) -> float` | Slider; non-finite bounds are normalized, reversed bounds are swapped automatically, `min=max` auto-expands by one minimum step, and the return value is always finite and within `[min, max]`; `opts`: `step`, `show_value`, `format` (only accepts a single float conversion `%f`/`%e`/`%g`, optionally with flags, width ≤20, precision ≤9; invalid formats like `%s` are rejected and fall back to default `%.0f`), `disabled`, `width` |
| `select(id, items: PackedStringArray, default_index = 0, opts) -> int` | Dropdown select; `opts`: `label`, `placeholder`, `searchable`, `disabled`, `width`, `icons` (optional array of icon names corresponding to `items`; entries missing when shorter than `items` are treated as iconless, extras are ignored, and empty strings likewise mean no icon) |
| `input(id, opts) -> String` | Single-line input box; `opts`: `text` (initial text), `max_length` (UTF-8 byte limit, 1..1048576, truncated at UTF-8 boundaries; only takes effect when the buffer for this widget `id` is first created, later changes do not resize/rebuild it), `label`, `placeholder`, `icon`, `hint`, `error`, `prefix`, `suffix`, `badge`, `badge_tone`, `password`, `disabled`, `clearable`, `read_only`, `autofocus` (deferred `grab_focus()` call to acquire Godot focus and activate IME), `size`, `width`, `height` |
| `textarea(id, opts) -> String` | Multi-line text area; `opts` same as above (`height` is in points, negative fills available space) |
| `search(id, opts) -> String` | Search box; `opts` same as `input`. CUI forces a search icon and clear button to show (`icon`/`clearable` have no effect), and shows default `"Search"` when `placeholder` is empty |

### Images, Signature Pad, and Emoji

| Method | Description |
| --- | --- |
| `image(source, opts)` | Draws an image. `source` is a Godot `Image` object or an image path string (Godot paths like `user://`/`res://`, loaded via `Image.load`). Internally converted to mipmap-free RGBA8 and texture handles are cached (after `cui_image_create`, CUI copies pixels itself): the same cache entry reuses its handle across frames and is never rebuilt every frame; the old handle is destroyed and rebuilt only when dimensions change. After changing pixel contents, pass `refresh: true` to update in place via `cui_image_update`; on font restart old handles are uniformly released and zeroed before `ui` is destroyed, while `source_image` and cache entries are kept, and after restart the next `image()` call lazily rebuilds handles in the new context (undrawn cache entries keep handle 0 and are not rebuilt). `opts`: `width`/`height` (sizing rules same as containers; defaults when omitted are `width = image pixel width` points and `height = image pixel height` points), `radius` (corner radius in points, default 0), `tint` (`Color` or color token; omitted/invalid keeps original colors), `cache_key` (non-empty string used as cache key, making it easy to share the same cache across different `Image` instances; by default `Image` keys by instance id and paths key by path string), `refresh` (default `false`). Pure leaf node does not update `last_id` |
| `image_viewer(id, source, opts) -> bool` | Zoomable/pannable image viewer (wheel/pinch zoom, drag pan, double-click fit/100%, `source`/`cache_key`/`refresh` same as `image`); view zoom and position are saved in `CuiView` by `id` and survive font restarts; return value same as CUI (`true` when view changes). `opts`: `width` (defaults to CUI fill width when omitted), `height` (default 360 when omitted), `max_zoom` (default 16, `<=0` falls back to 16), `no_toolbar` (default `false`), `checkerboard` (default `false`) |
| `subviewport(id, viewport: SubViewport, opts = {}) -> Dictionary` | **Interactive Godot subviewport component** (native bridge method, zero CUI C patches): draws any Godot `SubViewport` screen into CUI's software draw list as a CUI leaf component (participating in CUI layout, scrolling, clipping, corner radius, and tint), and forwards mouse motion, clicks, press-and-drag (including continuous mouse capture after dragging outside the slot until release), wheel events (forwarding press and release in pairs to keep Godot GUI state consistent), trackpad Pan/pinch gestures, and keyboard events to the SubViewport in real time. Mouse/wheel/keyboard events have coordinates converted and intercepted in Godot `gui_input`, and SubViewport input is uniformly queued and dispatched at the top of `CuiView::_process` to `SubViewport.push_input`, avoiding GUI focus state anomalies from nested Viewport reentry. Keyboard focus: clicking inside the slot obtains keyboard routing and clears CUI's internal text focus (automatically enabling `CuiView`'s `_input` capture to cover cases where controls inside the SubViewport steal focus), while clicking outside or losing focus returns it immediately and disables `_input`. Texture reuses `image_cache` (fixed `cache_key = "subviewport:<id>"`, updated in place with `cui_image_update`, automatically released and lazily rebuilt on font restart); while the component keeps submitting, C++ automatically wakes CUI frames before idle frame-skipping checks (no Timer or `tick_callback` needed). By default sets the SubViewport `update_mode` to `UPDATE_ALWAYS` (ensuring fresh frames for CPU readback; can be disabled with `set_update_always: false`), and automatically restores the original setting when the view is `stop()`ped/released. `opts`: `width` (default `"fill"`) / `height` (default SubViewport pixel height), `fit` (`"stretch"` default / `"contain"` aspect-preserving letterbox / `"cover"` aspect-preserving crop; mouse coordinates map precisely via the same draw rect and UV), `interactive` (default `true`; when `false`, draws using non-interactive image leaf rendering: no CUI interaction registered, no focus stealing, no blocking lower controls, mouse and wheel pass through to underlying CUI, and slot mouse forwarding is not bound; `contain` letterbox centering and non-zero `rect`/`content_rect` geometry are still preserved normally), `auto_refresh` (default `true`), `refresh_interval` (seconds, default `0` readback every frame, >0 lowers frequency), `radius` (default `0`), `tint` (default white), `set_update_always` (default `true`), `hidpi` (default `true`: automatically sets the SubViewport buffer size to physical pixels of CUI slot logical size × CUI render scale factor and disables `size_2d_override` stretching, so both the image texture and internal fonts render natively 1:1 at screen physical pixels, eliminating blurriness from bilinear upscaling on high-DPI displays; setting `false` keeps the SubViewport's original pixel size and automatically restores original size and override settings on switching, on `hidpi: false`, on off-page timeout detach, or when releasing the view; when re-enabling `hidpi` or re-attaching after timeout, backups are re-captured from the external size at that time and are not overwritten by the restore action); automatically tracks window or slot size changes to adjust the SubViewport physical buffer size and keeps triggering refresh until texture size converges). Slots that leave the page and stop calling `subviewport()` immediately lose mouse hit-testing and keyboard/mouse capture by frame sequence number (only slots submitted within the most recent build frame remain valid), focus returns to CUI, and original `update_mode` is restored after being hidden for more than 0.5 seconds. When overlapping slots are hit simultaneously, the topmost slot is chosen by last submission order in the current frame. All size/`update_mode` setters perform signal-reentrancy protection: if a callback such as `size_changed` removes, `queue_free()`s, or restarts the host view, or reentrantly rebinds the slot, liveness is verified by instance ID and frame generation and the slot is looked up again, holding no dangling references across setters; when a view is stopped/freed during `cui_end_frame` painting, the context, font bytes, string table, and software backend are all deferred to outside the frame for destruction. `subviewport()` is only valid during the `frame_callback` build phase (including `subviewport(id, null)` detach). Returns `{rect, content_rect, hovered (CUI clip-culling aware), focused, size, valid}`. Note: the headless dummy renderer does not support reading `ViewportTexture`, so pixel readback is skipped under headless while layout and input forwarding still work normally; with a GPU, per-frame readback incurs GPU→CPU copy overhead, so large previews are advised to pair with `refresh_interval` to lower frequency |
| `clear_image_cache()` | Destroys all current non-zero image texture handles (while `ui` is alive) and clears the image cache map (does not clear `image_views`), while also zeroing texture references of `subviewport` slots to force re-reading; when called inside `frame_callback` or a paint callback, automatically deferred to execute before the next frame build to avoid the current draw list referencing destroyed textures; then marks dirty so handles are re-established on the next frame |
| `signature_pad(id, opts) -> bool` | Handwritten signature pad, returns `true` if strokes changed this frame. `opts`: `width` (default `"fill"`), `height` (points, default `180`), `placeholder` (default CUI built-in `"Sign here"`), `ink` (stroke color `Color`/token, default foreground color). Read stroke data with `get_signature_points` |
| `get_signature_points(id) -> Dictionary` | Reads signature strokes, returning `{"points": PackedVector2Array, "stroke_ends": PackedInt32Array, "stroke_count": int}`: `points` are all stroke points (control-local logical points), `stroke_ends` are cumulative end indices (length equals `stroke_count`, last item equals `points.size()`), and stroke `k` spans `stroke_ends[k-1]..stroke_ends[k]` (first stroke starts at 0). Callable both inside and outside frames; returns empty arrays and 0 when there is no data |
| `clear_signature(id)` | Clears all strokes of the signature pad with the given `id` and requests a redraw |
| `emoji(text, opts)` | Draws a color emoji component (automatically uses the loaded system color emoji font or platform drawing). `opts`: `size` (side length in points, default `26`, clamped to `4..512`) |
| `emoji_picker(id, opts) -> String` | Emoji picker (category tabs, recently used, skin tone selector, search, and preview); returns the UTF-8 string of the chosen emoji when one is picked this frame (copied immediately into a Godot `String` upon return), or `""` when none is picked. `opts`: `width` (CUI default max 360 when omitted), `height` (grid height in points, 0 uses CUI default 280), `size` (emoji size inside grid in points, 0 uses default 26), `placeholder` (default `"Search emoji"`), `empty_text` (default `"No emoji found"`), `hint` (default `"Pick an emoji"`), `no_search` (default `false`). Recently-used buffer (fixed 1024 bytes, never resized after init) and skin tone `tone` are saved in `CuiView` by `id`, stable across frames |

Image texture handle lifetimes are tied to `ui`: `stop()` (including font restart and node exiting the scene tree) destroys all non-zero handles one by one with `cui_image_destroy` and zeroes them before `cui_destroy(ui)`, preventing leaks or cross-context misuse; `source_image` references kept in `image_cache` ensure handles can be rebuilt after restart without the caller passing images again. If dynamic scenes stop using certain `cache_key` images, call `clear_image_cache()` to actively release cache entries.

### Calendar and Date Picker

Date values are uniformly `Dictionary`: `{"year": int, "month": int, "day": int}` (`month` 1..12). The current date for each `id` is persisted across frames in `CuiView::date_state`: on first seeing an `id`, it takes `default_date` (if missing valid `year/month/day` such as `year<=0`, `month` not in 1..12, or `day` not in 1..31, uses `cui_date_today()`), and afterwards ignores `default_date`; when the user changes the date in the UI, it writes back to `date_state` first, then emits the `date_changed(id, date)` signal and returns the latest date. `clear_state(id)` / `reset_states()` clear the corresponding `date_state`, re-initializing with `default_date` on the next frame. Localized labels are controlled by `date_locale` (Chinese includes month labels `1`–`12` with Chinese month suffix, Monday-to-Sunday weekday names in Chinese, short weekday labels, minimal single-character weekday labels, `today` set to the Chinese word for "today", and `day_first=true`, and via the local patch `cui_strings.ymd` uses Chinese year-month and year-month-day unit formats; other languages use CUI's English defaults).

| Method | Description |
| --- | --- |
| `calendar(id, default_date = {}, opts = {}) -> Dictionary` | Embedded month-view calendar, returns the currently selected date `{year, month, day}`; emits `date_changed` when the date changes. `opts` is currently reserved. Note CUI `cui_calendar` does not update `last_id`, so after this call `get_last_rect()` still returns the previous widget's rectangle |
| `date_picker(id, default_date = {}, opts = {}) -> Dictionary` | Date picker trigger field (click to pop up embedded calendar selection); returns current date `{year, month, day}` and emits `date_changed` on change. `opts`: `label` (field label, not shown if omitted), `placeholder` (placeholder text for empty date, default CUI `"Pick a date"`), `width` (sizing rules same as containers, default fills width) |

### Embedded Terminal

`terminal` bridges the CUI terminal component as a terminal view with ANSI color output buffer, command prompt, and history. Each `id` maps to an independent fixed-capacity buffer (256 KiB text ring + 8192 line records, with fixed addresses after preallocation), stored in `CuiView`'s `unique_ptr` state: terminal output history and input buffers are both preserved across font restarts/context rebuilds. `clear_state(id)` and `reset_states()` only clear the matching terminal's buffer contents without destroying the buffer object (safe to call mid-frame as well).

| Method | Description |
| --- | --- |
| `terminal(id, opts = {})` | Builds the terminal view in the frame callback. `opts`: `width` (sizing rules same as containers, default fill), `height` (points, default 320, negative fills available height), `size` (font size in points, default 13), `prompt` (prompt string, default `"$ "`), `no_input` (default `false`; when `true`, hides the input line to act as an output-only view). Emits `terminal_command(id, command)` when the user presses Enter on the input line (CUI has already echoed the line), and emits `terminal_interrupt(id)` on Ctrl+C with an empty selection (CUI automatically writes `^C` and clears the input line) |
| `terminal_write(id, text)` | Appends output text to the terminal buffer (supports `\n`, `\r`, `\t`, and ANSI color/style escapes); can be called outside frames or in signal callbacks (such as writing results back inside a `terminal_command` handler), and requests a redraw |
| `terminal_clear(id)` | Clears the output buffer contents of the specified terminal and requests a redraw (no side effects if `id` has not been created yet; does not preallocate a buffer) |

### File Drag-and-Drop and Native File Dialogs

| Method | Description |
| --- | --- |
| `dropzone(id, opts = {}) -> PackedStringArray` | File drop zone (also clickable to browse). When files land and are accepted this frame, returns the array of accepted file paths (`PackedStringArray`, already filtered by `accept` and never returned repeatedly across frames) and emits `dropzone_files_dropped(id, files)`; when the user clicks the drop zone and `got == 0`, emits `dropzone_clicked(id)` and returns an empty array; otherwise returns an empty array. `opts`: `accept` (e.g. `"png;jpg;pdf"`, semicolon-separated extensions; accepts all if omitted), `title` (default CUI `"Drop files here"`), `description` (default `"or click to browse"`), `icon` (icon name, default upload icon), `height` (default 168, or 64 when `compact`), `width` (sizing rules same as containers, default fill), `compact` (single-line compact mode, default `false`), `open_on_click` (default `false`; when `true`, clicking automatically queues `open_file_dialog` via `call_deferred` — **never** synchronously pops a modal dialog mid-frame), `dialog_opts` (`opts` dictionary for auto-opening the dialog; when not provided, generates `*.ext` filters from `accept`, `mode` defaults to `"open_files"`, and `tag` defaults to `id`) |
| `drop_files(paths, local_pos)` | Manually delivers a set of OS paths to CUI (`local_pos` is local coordinates in view logical points determining which drop zone receives them; returns immediately if `paths` is empty). CUI copies the path strings immediately within the call. Can be called outside frames or in any callback; consumed by the drop zone on the next frame (`cui_end_frame` resets it) |
| `set_file_hover(hovering, local_pos)` | Forwards file drag hover state and position to CUI (`local_pos` in view-local logical coordinates), driving drop zone hover highlight (`drag_hover`). Non-embedded Windows windows already have this called automatically by the built-in OLE `IDropTarget` bridge on system drag enter/move/leave; this method is kept for active script simulation or custom platform forwarding |
| `has_native_file_drag() -> bool` | Whether the native OLE file drag-and-drop bridge for the non-embedded window of this view is currently registered and active (usually `true` in Windows windowed mode; `false` in headless mode, embedded subwindows, non-Windows platforms, or when OLE registration fell back) |
| `is_file_drag_hovering() -> bool` | Whether a file is currently being dragged over this view's CUI context (reads CUI `cui_file_drag_active`); useful for custom highlight feedback |
| `open_file_dialog(opts = {}) -> bool` | Pops up a system native file dialog using Godot `DisplayServer` (requires `FEATURE_NATIVE_DIALOG_FILE`; emits `file_dialog_error(tag)` and returns `false` if unsupported or the call fails). **Async guard**: if called inside `frame_callback` (`building == true`), force-copies arguments and defers the actual opening to outside the frame with `call_deferred`, returning `true` immediately without blocking or reentering the current UI frame. `opts`: `title` (default `""`), `current_directory` (default `""`), `filename` (default `""`), `show_hidden` (default `false`), `filters` (`PackedStringArray` or plain `Array`, e.g. `["*.png;*.jpg", "*.pdf"]`), `mode` (`"open_file"` (default) / `"open_files"` / `"open_dir"` / `"open_any"` / `"save_file"`, or integer 0..4), `tag` (any string tag, carried back unchanged in the callback). Emits `file_dialog_result(ok, files, tag)` on completion |

System integration: when entering the scene tree, the node automatically connects to the owning `Window`'s `files_dropped` signal and disconnects on exit (disconnecting the old window and connecting the new one when moving across windows, with an `ObjectDB` liveness check before disconnecting on destruction too). On non-embedded Windows windows, the same HWND takes over native OLE drag-and-drop on demand (`OleInitialize` → `RevokeDragDrop` → `RegisterDragDrop` registering an internal `IDropTarget`): `DragEnter`/`DragOver`/`DragLeave` directly convert OLE client-area physical pixel coordinates via inverse `stretch_transform * global_transform_with_canvas` into each `CuiView`'s local logical coordinates and drive hover highlighting; `Drop` uses `DragQueryFileW` (paired `GlobalLock`/`ReleaseStgMedium`, UTF-16→UTF-8 with `\\?\` prefix stripped) to read the file list, presets exact drop-position override coordinates for each view, then emits `Window.files_dropped` once, letting the existing signal chain complete CUI delivery and `CuiView.files_dropped` dispatch before safely cleaning up override state. When the last `CuiView` using that window exits the tree/is released, it calls `RevokeDragDrop` and `DragAcceptFiles(hwnd, TRUE)` to restore Godot's default `WM_DROPFILES` drag-and-drop path. If OLE registration fails or there is no native HWND (such as headless or non-Windows), it automatically falls back to only the `Window.files_dropped` bridge with `get_local_mouse_position()` as the fallback drop point. On receiving window `files_dropped`, it first calls internal `drop_files` with local drop coordinates to feed CUI, then emits `CuiView`'s own `files_dropped(files)` notification signal. `_on_native_file_dialog_result` is the native dialog callback entry point (callback signature `(status, files, index)` plus `.bind(tag)`), uniformly forwarding to `file_dialog_result(ok, files, tag)`. Numeric `mode` for `open_file_dialog` is uniformly parsed via `parse_enum_int(mv, FILE_DIALOG_MODE_OPEN_FILE, 0, 4)` (INT64 extremes safely clamped to `[0,4]`, NaN/Inf fall back to `open_file`); `open_file_dialog` should not call the real modal window path directly in tests, to avoid popping a system dialog that hangs the test.

### Miscellaneous

| Method | Description |
| --- | --- |
| `clear_state(id)` | Clears widget state saved for an `id` (bool/float/int/text buffers, date value, `image_viewer` view state, `emoji_picker` recent and skin tone state) and clears matching terminal buffer contents, using `default_value`/`text`/`default_date` again on next build; image texture cache `image_cache` is not cleared here, being managed independently by `clear_image_cache()` |
| `reset_states()` | Clears all of the above per-`id` saved widget states and clears all terminal buffer contents (does not clear `image_cache`) |
| `request_frame()` | Requests a redraw on the next frame (call after modifying state outside callbacks) |
| `get_trackpad_scroll_phase() -> int` | Current trackpad scroll phase: `0` = `WHEEL` (default mouse wheel), `1` = `FINGERS` (trackpad finger movement / smooth fractional wheel), `2` = `MOMENTUM` (paused into inertial scrolling). The bridge calls `cui_input_scroll_phase` accordingly so CUI can arbitrate between horizontal swipe rows and vertical scrolling |
| `get_stats() -> Dictionary` | Render statistics: `width_px`, `height_px`, `scale`, `draw_calls`, `vertices`, `indices`, `render_ms`, `upload_ms`, `frames`, `font_info`, `ime_active`, `ime_text`, `ime_caret_valid`, `texture_valid`, `touches`, `godot_fonts` (whether Godot glyph provider is enabled on the current context), `image_cache_size` (number of image cache entries), `image_handles` (number of currently valid non-zero texture handles), `reduced_motion` (reduce-motion state currently applied to CUI) |
| `get_font_info() -> String` | Current font loading info (e.g. `system-cjk`, `;regular:...`) |
| `get_last_rect() -> Rect2` | Rectangle (logical points) of the most recently built component. Meaningful only for components that update `last_id` (buttons, input boxes, checkboxes, etc.); pure text components do not update it |
| `set_ime_preedit(text, cursor, selection_length = 0)` | Sets IME preedit overlay text and cursor position (code points; `cursor`/`selection_length` are clamped to the valid text range); automatically called on Godot's IME path, and custom input methods can call it directly |
| `clear_ime_preedit()` | Clears the preedit overlay |
| `get_accessibility_snapshot() -> Array` | Reads CUI's semantic snapshot generated by the most recent completed frame (`Array[Dictionary]`, each item containing `"id": int` (`cui_id` within CUI context), `"role": String` (`"button"`/`"checkbox"`/`"text_field"`/`"unknown"`), `"role_id": int` (raw `cui_role`), `"state": int` (`CUI_STATE_*` bitmask), `"name": String`, `"value": String` (always `""` for password fields), `"rect": Rect2` (CUI logical points, without canvas transform)). For custom script accessibility, debugging, and automated tests; requires `accessibility_enabled` enabled and at least one frame completed, otherwise returns an empty array |

### Signals

| Signal | Parameters | Emitted When |
| --- | --- | --- |
| `text_changed(id, text)` | `String`, `String` | Input box / text area / search box content changes |
| `text_submitted(id, text)` | `String`, `String` | Single-line input submitted with Enter; multi-line text area submitted with Ctrl+Enter |
| `toggled(id, pressed)` | `String`, `bool` | Checkbox / toggle switch state changes |
| `slider_changed(id, value)` | `String`, `float` | Slider value changes |
| `selection_changed(id, index)` | `String`, `int` | Dropdown selection changes |
| `date_changed(id, date)` | `String`, `Dictionary` | Calendar or date picker date changes (`date` is `{"year","month","day"}`); `date_state` is already written back before emission |
| `terminal_command(id, command)` | `String`, `String` | A line of command is submitted with Enter on the terminal input line (already echoed by CUI); handlers can safely call `terminal_write(id, ...)` to write output back |
| `terminal_interrupt(id)` | `String` | Ctrl+C pressed when the terminal is focused and the input line has no selected text (if `command` is produced in the same frame, emitted after `terminal_command`, with view liveness and context generation checks performed) |
| `dropzone_files_dropped(id, files)` | `String`, `PackedStringArray` | Files are dragged into a drop zone and extensions match `accept` (contains only accepted files; not emitted if dropped outside the region or all files filtered out) |
| `dropzone_clicked(id)` | `String` | Drop zone is clicked with the mouse (emitted regardless of whether `open_on_click` is set) |
| `files_dropped(files)` | `PackedStringArray` | Emitted when an OS file drop signal from the owning Godot `Window` arrives at this view (already forwarded to CUI first) |
| `file_dialog_result(ok, files, tag)` | `bool`, `PackedStringArray`, `String` | Native file dialog closed and returned a result: `ok` is true for confirm (`files` is the list of selected paths), false for cancel/close; `tag` is the tag passed when opening |
| `file_dialog_error(tag)` | `String` | Emitted when the platform does not support native file dialogs or `file_dialog_show` returns an error code other than `OK` |
| `accessibility_action(id, action, data)` | `int`, `int`, `Variant` | Native accessibility action callback (screen reader triggers `ACTION_CLICK`/`ACTION_FOCUS`, or a script directly calls internal callback `_on_cui_a11y_action(data, action, cui_id)`). `id` is the semantic node's `cui_id`, `action` is `DisplayServer.ACTION_*`, and `data` is data carried by the action. On `ACTION_FOCUS`/`ACTION_CLICK`, the bridge first calls `cui_focus_id` to request CUI focus and marks dirty, then the signal hands off to a script for business actions; view members are not accessed again after the callback is emitted |

</details>

## Chinese, Fonts, and Input Method

- By default `use_godot_fonts = true`: non-icon glyph bitmaps come from Godot `TextServer` (FreeType hinting, grayscale AA), Chinese automatically falls back to a system CJK font (Microsoft YaHei on Windows), and `cjk_font_path` / `cjk_bold_font_path` can also be set; when `load_emoji` is enabled, color emoji (`emoji()`, `emoji_picker`, canvas `draw_emoji`) are uniformly rendered by Godot `TextServer` into color RGBA glyphs (inline characters inside ordinary `text()`/`label()` still go through the text glyph chain).
- On desktop, the Chinese input method candidate window automatically positions itself at the CUI caret and handles HiDPI scaling; `date_locale` switches date labels between Chinese and English.

<details>
<summary><b>Font and Typography Details</b> (click to expand)</summary>

- CUI's built-in font only has Latin characters; Chinese requires a fallback. By default `load_system_cjk = true`, loading a system CJK font on Windows via `cui_font_add_system_fallback` (such as Microsoft YaHei).
- Set `cjk_font_path` / `cjk_bold_font_path` when a fixed font or bold font is needed; font files are read into memory and handed to CUI (`cui_font_load_memory`). TTC files only use face 0 (Godot `FontFile` likewise loads face 0 by default, so glyph indices match between the two).
- Glyph bitmaps and advance widths (`use_godot_fonts = true`, enabled by default): CUI calls Godot's main `TextServer` through the local patch `cui_glyph_provider` (`cui_set_glyph_provider`) to obtain hinted grayscale AA bitmaps for non-icon glyphs (`FontFile` grayscale antialiasing, MSDF and subpixel positioning disabled, `Vector2i(px, 0)` size API) and integer pixel advances (converted back to logical points), caching them in CUI's own R8 glyph atlas; layout, line wrapping, caret measurement, and software rendering are still done by CUI. When disabled or when the provider callback returns 0, it automatically falls back to CUI's built-in stb_truetype path. Icon fonts (`fd->is_icon`, such as Lucide) always go through CUI's built-in stb path, not the Godot provider.
- CUI's text layout limitations (inherited from CUI itself): no CJK line-breaking prohibition rules (closing punctuation at line start / opening punctuation at line end can appear in awkward positions), mixed Chinese-English text may break inside an English word, and bold is worked around via fallback fonts. The Godot glyph solution only replaces the metrics and rasterization source for non-icon glyphs and does not change CUI's line-breaking rules (`CUI_TEXT_SHAPING` is currently not defined, so TextServer text shaping is not used).
- The preedit overlay is drawn using Godot's `SystemFont` (preferring Microsoft YaHei / PingFang / Noto Sans CJK) or the font specified by `cjk_font_path`, independent of the `use_godot_fonts` toggle (the latter only affects glyph bitmaps and advances in CUI software rendering).

</details>

<details>
<summary><b>IME Implementation and Known Limitations Details</b> (click to expand)</summary>

- Desktop uses Godot's IME pipeline: after focus enters a CUI text box, CUI reports the caret position (logical points) through the `set_text_input_rect` callback, and `CuiView` converts it to window physical pixel coordinates via `stretch_transform * global_transform_with_canvas` (then to screen coordinates via the window's `screen_transform`) and calls `window_set_ime_position`, along with `window_set_ime_active(true)`.
- On `NOTIFICATION_OS_IME_UPDATE`, reads `DisplayServer.ime_get_text()` / `ime_get_selection()` and draws preedit text, selection highlight, underline, and insertion caret with `draw_string` on top of the CUI canvas.
- Known limitations:
  - Preedit text is an overlay, not inline text inside the CUI text box; typing in the middle of existing text covers subsequent characters, and its baseline is vertically centered by field height, which may deviate slightly from CUI font metrics.
  - Only desktop IME is supported; Web/mobile use Godot's own text input events.
  - `set_text_input_rect` only takes effect for components that call it, such as single-line inputs, multi-line text areas, and the CUI code editor; other controls have no IME.

</details>

## Build and Test

Build commands are in [Building from Source](#building-from-source). This repository comes with a complete automated test suite supporting both headless and windowed modes (windowed mode pops up temporary Godot windows for real input and rendering tests):

| Test Script | Coverage and Measured Results | Run Command (repository root) |
| --- | --- | --- |
| `tests/test_cui.gd` | Core native components, fonts, input/IME, reentrancy safety, stretch scaling, image/signature/Emoji, calendar/terminal, files and pure CUI title bar, accessibility bridge: **headless 182/182, windowed 186/186 passed** | `godot --path . -s res://tests/test_cui.gd` (add `--headless` for headless) |
| `tests/test_subviewport.gd` | Interactive `subviewport` component and reentrancy stress tests: `hidpi` physical pixels 1:1, mouse/keyboard/wheel/drag-out capture, immediate invalidation on page switch, size/scale tracking, `null` restore, cache-clear recovery, restart inside paint and `free()` safety: **headless 44/44, windowed 45/45 passed** | `godot --path . -s res://tests/test_subviewport.gd` (add `--headless` for headless) |
| `tests/demo_smoke.gd` | Real mouse navigation in the docs demo and sidebar scrolling, preview button clicks, theme switching: **26/26 passed (27/27 with screenshot)** | `godot --path . -s res://tests/demo_smoke.gd -- --shot=C:/tmp/overview.png` |
| `tests/test_ext_pages.gd` | Verification of registration and doc-page mapping of all 405 canonical extension short names + **330 pages rendered one by one for real** (alternating light/dark themes): **headless/windowed 330/330 page visits passed, 7 aggregate assertions 0 failures** | `godot --path . -s res://tests/test_ext_pages.gd` |
| `tests/test_ext_interactions.gd` | Stress test of real mouse clicks, wheel, and keyboard interactions in preview regions across all 330 pages: **all passed headless/windowed, 0 SCRIPT ERROR** | `godot --path . -s res://tests/test_ext_interactions.gd` (add `--headless` for headless) |
| `tests/test_ext_security.gd` | Regression tests for adversarial payloads such as malformed lengths/capacities/deep nesting/buffer collisions/scope misuse: **all passed headless/windowed, normal rendering after payloads** | `godot --headless --path . -s res://tests/test_ext_security.gd` |
| `tests/test_platform_drag_trackpad.gd` | Native OLE file drag-and-drop bridge registration/unregistration/rebuild and hover queries, trackpad phase machine (smooth wheel and Pan gestures enter FINGERS, timeout transitions to MOMENTUM, reset to WHEEL, normal mouse wheel undisturbed): **headless 18/18, windowed 18/18 passed** (`has_native_file_drag()` is true in windowed mode) | `godot --path . -s res://tests/test_platform_drag_trackpad.gd` (add `--headless` for headless) |
| `tests/screenshot_demo.gd` | Loads the demo scene and saves screenshots utility | `godot --path . -s res://tests/screenshot_demo.gd -- --shot=C:/tmp/demo.png` |

> Tip: Adding `--quit-after 20000` to test scripts serves as a frame-count fallback if a script hangs unexpectedly. `test_ext_interactions.gd` deliberately skips clicking buttons that pop up OS native modal file dialogs (the dialog thread blocks engine exit); the native dialog callbacks themselves are covered with mocks and interface tests in `test_cui.gd`. The verification above did not use ASan/UBSan; buffer boundary issues are covered by an independent static audit combined with targeted malicious-input regression tests.

<details>
<summary><b>Expand to View Detailed Assertion Lists per Test Script</b></summary>

| File | Detailed Coverage |
| --- | --- |
| `tests/test_cui.gd` | Automated tests: main flow runs in a fixed unstretched environment (`CONTENT_SCALE_MODE_DISABLED`, factor=1.0) covering render statistics, CJK fonts (system fallback / explicit font path), mouse/keyboard input, Chinese input, AltGr, IME activation, preedit overlay, checkbox/toggle/slider/dropdown, scrolling (including horizontal wheel direction), theme properties, size/125% scaling, state reset, autofocus, removing or freeing nodes inside callbacks/signals, click `grab_focus()` reentrant-removal protection, removing inside a callback then immediately re-adding, fractional size scaling without resize jitter (verified via frame callback counts), in-frame and consecutive immediate font restarts and post-restart focus retention (including refocusing outer Control after restart without Godot focus not restoring field focus), max_length, select short icons/empty icon key navigation, extreme enum and elevation values, progress extremes, degenerate/reversed/extreme slider bounds, extreme preedit cursor positions, extreme size buffer protection and safe skipping without busy-looping at extreme aspect ratios (0 pixel height/width), suppressing stale `text_submitted` in the same frame when removing and re-adding a node inside `text_changed`, focus-loss/window-focus-loss/hide touch cancellation (verified via `touches` count), and signals; a dedicated `canvas_items` 1.25 stretch section at the end (restoring original root viewport settings afterwards) verifies that render scale factors into `stretch_transform` (exactly 1.25 in windowed mode with 1375×950 buffer; computed with the same formula and [0.5,4] clamp under non-uniform stretch in headless), logical size stays 1100×760, and mouse clicks under stretch map via root coordinates to hit CUI buttons. Also includes default-on `use_godot_fonts` assertion, `use_godot_fonts` true→false→true toggle rendering, 11/12/16/24 multi-size mixed Chinese-English layout and Chinese/English input, Backspace, and Enter submission checks under Godot metrics. Image/signature/Emoji section covers: image cache reuse and handle count not growing over multiple frames, `refresh: true` updating pixels in place, PNG path loading (deleting `user://` temp file afterwards), lazy rebuild of active image handles after font restart (idle cache entries not rebuilt), `clear_image_cache` immediate zeroing and next-frame rebuild, `image_viewer` rendering and rect, `signature_pad` real mouse-drag stroke drawing with `points`/`stroke_ends`/`stroke_count` structure validation and `clear_signature` clearing, `emoji` and `emoji_picker` rendering, default-on `load_emoji`, and `clear_state`/`reset_states` integration. Calendar and localization section covers `date_locale` Chinese/English/auto switching taking effect immediately without crashing, `calendar`/`date_picker` default value returns and rendering, re-initialization from a new `default_date` after `clear_state`/`reset_states`; reduce-motion section covers manual `reduced_motion` override and `auto_reduced_motion` consistency with system settings; terminal section covers outside-frame `terminal_write` rendering, real typing of `hello` + Enter after click-to-focus triggering `terminal_command` (writing back with `terminal_write` inside the signal) and Ctrl+C triggering `terminal_interrupt`, plus safe cleanup via `terminal_clear`/`clear_state`/`reset_states`. Drag-drop/title bar section covers: `dropzone` extension filtering and accepted-array return, no duplicate emission between frames, drops outside region not triggering, click triggering `dropzone_clicked` (no dialog by default), simulated window `files_dropped` signal bridged into CUI drop zone and forwarded as `CuiView.files_dropped`, native dialog result callback binding and `file_dialog_result` signal (never popping a real modal dialog throughout), pure-CUI `title_bar_begin` container rendering and internal button clicks, double-clicking the title area not triggering maximize/window move/borderless switch, `custom_title_bar` compatibility toggle not changing window `FLAG_BORDERLESS` (including user-preset `borderless=true/false` windows keeping their value across multi-view, font restart, and view removal), unclosed `title_bar_begin` auto-closure, and maximize/restore cycle safe rendering. Accessibility section covers: `accessibility_enabled` off by default with empty snapshot, snapshot containing button/checkbox/normal input after enabling, password input still having empty password value in snapshot after typing `secret`, `_on_cui_a11y_action` action dispatch and invalid id filtering, snapshot name updating after dynamically changing button text, snapshot still working after font restart while enabled, toggling off/on clearing and rebuilding snapshot, error-free cleanup when releasing view while enabled, consecutive same-frame toggling of accessibility with deferred RID release, dynamic child removal and normal-to-password input switching clearing value, and flushing the queue after immediately `remove_child` + `free()` on an accessibility-enabled view (no AccessKit `in_accessibility_update` error text in logs throughout). 186 checks in windowed mode, 182 in `--headless` skipping 4 IME/autofocus checks |
| `tests/screenshot_demo.gd` | Loads the demo scene and saves a screenshot |
| `tests/demo_smoke.gd` | Loads the documentation-style demo scene and checks initial `current_page == "overview"`, logical size 1100×760, and render statistics; verifies `get_page_ids()` and `CATALOG` cover the complete component catalog (≥328 component items, ≥20 categories, all original 37 base IDs retained) plus ≥405 registered extension methods and spot-checked method-to-page mappings; pushes real mouse events at centers of rects from `nav_rects` to click sidebar navigation to switch to `button`/`input`/`line_chart` (including wheel-scrolling the long sidebar to deep targets), and directly switches to `line_chart`/`segmented` to verify extension preview rendering and `texture_valid`; on the `button` page clicks `preview_rects["demo_primary_btn"]` with a real mouse and asserts `primary_clicks` increases and `last_event` updates; then clicks `theme_button_rect` to verify `dark_mode` toggles and restores; finally returns to `overview` and saves a screenshot when `--shot` is passed (26 assertions without `--shot`, 27 assertions with `--shot`, screenshot is 1375×950 physical pixels); exits with a non-zero exit code on assertion failure |
| `tests/test_ext_pages.gd` | Full-coverage and per-page rendering test (passes in both headless and windowed modes): built-in audited list of all **405 canonical extension short names**, checking that they all appear in `get_cui_methods()` (410 registered extension methods in total) and that each method's `get_method_page(m)` maps to the corresponding intro page; validates all 330 page IDs are unique; then calls `go_to_page` one by one and explicitly renders 2 frames per page via `request_frame()` (switching light/dark theme every 40 pages), verifying `page_render_counts` really increments, `texture_valid`, and `draw_calls > 0` (7 aggregate assertions total + per-page failures logged, measured 330/330 pages passed, no SCRIPT ERROR in logs) |
| `tests/test_ext_interactions.gd` | Interaction stress test (passes in both headless and windowed modes): iterates all 330 pages and pushes 5 groups of real mouse move+click, wheel events, and arrow/Space/Enter/Esc key events into the preview region, making menus, popovers, sliders, toggles, Toasts, confirm buttons, etc. genuinely execute their interactive code paths; the `file_dialog` page is entered and rendered but deliberately avoids clicking buttons that pop up an OS native modal file dialog (native dialog thread blocks engine exit; its callbacks are covered by dedicated tests in `test_cui.gd`). Verifies 330/330 page visits completed and overview `texture_valid` after teardown (measured exit code 0 and 0 SCRIPT ERROR in both headless and windowed) |
| `tests/test_subviewport.gd` | Dedicated tests for the interactive `subviewport` component (**0 failures** in both headless and windowed modes): CUI slot layout and SubViewport `UPDATE_ALWAYS` toggling, clicking an embedded Godot `Button` firing native `pressed`, clicking an embedded `LineEdit` gaining SubViewport GUI focus and typing via `_input` key routing (without cross-talk into the CUI input box), continuous mouse capture after pressing and dragging outside the slot and forwarding on release, paired wheel forwarding and interception, precise click coordinate mapping under `contain` letterbox offsets, `interactive=false` disabling forwarding, slot remaining usable and `update_mode` preserved after font restart / CUI context `stop/start`, original `update_mode` automatically restored after releasing the view, and `interactive=false` non-interactive leaf pass-through; also covers K3.1 Pro audit hardening regressions: `hidpi` physical pixel size matching and toggling, slot width/window resize physical size convergence, double invalidation via `submit_seq`/`painted_seq` for non-submitted slots, `subviewport(id, null)` immediately restoring original size and `update_mode`, `clear_image_cache` safe re-pull outside frames and deferred inside frames, `view.free()` inside `tick_callback`, calling `free()` on the host view from a button callback in SubViewport (during `push_input` flush), removing the view inside `focus_entered` signal, canvas paint callback with font restart triggered and directly calling `view.free()`, plus second-round review hardening items: non-zero geometry and `fit` preservation for new `interactive=false` slots, `hidpi` true→false→true external size re-capture and detach restore, removing and `queue_free()`ing the host view inside a `size_changed` signal, and off-page >0.5s timeout auto-detach restore with size re-capture on re-attach (headless **44/44**, windowed **45/45**) | `godot --path . -s res://tests/test_subviewport.gd` (add `--headless` for headless) |
| `tests/test_ui_fixes.gd` | UI/demo regression tests (**23/23 passed** in both headless and windowed modes): `list`/`zoom`/`zoom_in`/`zoom_out` icon glyph geometry, `code_editor` CJK double-column caret and `goto` column number, cursor inside button not blinking and restoring arrow on exit, two `theme_switcher` node rects not overlapping and clicking the 3rd segment entering `mode=2` to follow system light/dark, Chinese `date_locale` calendar/date picker rendering, `dockspace_begin` preserving two-leaf split on first `layout` and `width`/`height` sizing taking effect (including splits inside `column_begin` and `dock_load` presets switching splits without collapsing across frames), and animation demo page driven continuously via Godot `process` → `tick_callback` with progress value increasing | `godot --path . -s res://tests/test_ui_fixes.gd` (add `--headless` for headless) |
| `tests/test_ext_security.gd` | Adversarial security regression tests (pass in both headless and windowed modes): executes every malicious call payload constructed in an independent security audit one by one — cross-widget `otp_input`/`code_editor` buffer key collisions and small-capacity followed by large `cap` `snprintf`/CUI writes, ultra-short `counts`/`values`/`labels`/`node_colors`/`row_labels`/`values` paired with huge count, rows×cols int overflow, explicit huge string `len`/`tlen`, invalid `track` trace view, 50000-level ultra-deep query nesting with negative `field`, huge `capacity`/`item_count` memory allocation, `kanban_column` misuse without kanban scope and extra `*_end` calls, canvas paint callbacks missing `pop_clip`, plus cross-frame `query_builder` capacity changes and a 70000-item list with a 1-item `item_icons`. Verifies the process survives and continues building and rendering subsequent frames normally |

</details>

## Known Limitations

- **Component coverage scope**: C public functions in the UI component layer (40 base native wrappers + 406 extension-domain functions, covering all table/tree/grid/chart/menu/popover/node/kanban/docking/editor/AI components, etc.) are all wrapped; the 186 infrastructure C interfaces not exposed individually are host runtime / render backend / low-level input injection interfaces (see the coverage breakdown above). Previews and parameter details of extension components can be viewed on their component intro pages in the docs Demo (including GDScript call examples, `opts` field tables, and interactive live previews). `draw_*` low-level drawing primitives are recommended for use inside `canvas` paint callbacks; when mixing base container `open_blocks` with extension `ext_scopes`, be sure to close them manually in pairs to avoid interleaved unclosed scopes causing non-global LIFO finalization order.
- Popups such as dropdown lists are drawn by CUI inside the CUI canvas, and any parts extending beyond `CuiView` bounds are clipped by the Control's `clip_contents`; give `CuiView` enough space.
- OS file drag-and-drop: non-embedded Windows windows automatically get drag enter/move/leave hover highlighting and exact drop points via the native OLE `IDropTarget`; headless mode, embedded subwindows, or non-Windows platforms fall back to the `Window.files_dropped` drop-on-release bridge (no drag hover signal, drop position from `get_local_mouse_position()`, which can be supplemented by manually calling `set_file_hover()`/`drop_files()`). The `title_bar` title bar component only participates in layout and button interaction as a CUI container and does not respond to native window dragging or double-click maximize; when native window behavior is needed, the app itself can call `DisplayServer` / `Window` APIs in callbacks.
- While the mouse is inside the `CuiView` area, CUI sets the system cursor shape (`DisplayServer.cursor_set_shape`, deduplicated by last shape, and syncs `Control.default_cursor_shape` to prevent Godot Viewport mouse input handling and end-of-frame cursor setting from overwriting each other and causing cursor flickering inside buttons), and restores the arrow and resets the cache on exit.
- Incremental rendering only reduces CPU drawing; whenever damage is produced, the entire RGBA frame buffer is copied via `Image::set_data` and uploaded as a whole texture (~3.35 MB each at logical 1100×760, ~5.23 MB each at physical 1375×950 under default 125% stretch, ~132 MB each at 4K×2x); there is no extra intermediate upload buffer.
- State is stored permanently in `CuiView` by `id`; pair dynamically generated ids with `clear_state()` / `reset_states()` for cleanup.
- Trackpad scroll phases: Pan gestures and trackpad smooth fractional wheel events (non-integer `factor` or `<1`) map to CUI `CUI_SCROLL_FINGERS`, entering `CUI_SCROLL_MOMENTUM` after a pause of about 140ms so horizontal swipe rows (swipe rows) finish on their own, and resetting to `CUI_SCROLL_WHEEL` after another ~450ms; losing focus or window focus sends `CUI_SCROLL_CANCELLED`, and a normal mouse wheel with integer `factor>=1` immediately switches back to `WHEEL` keeping original behavior. Pinch gestures still go through the separate `cui_input_pinch` zoom channel. Because Windows mouse messages do not carry native touchpad contact phases, phase boundaries rely on the smoothness heuristics and time windows above, and the exact feel depends on the event granularity reported by the trackpad driver.
- Frame build methods can only be called inside `frame_callback`; calls outside frames are safely ignored. In-frame exception/reentrancy safety: window mode changes from title bar buttons and title bar double-click execute via `DisplayServer` deferred after notifications/input callbacks return; after the click-drag modal loop returns, `ObjectDB`/`generation`/`impl_` are checked first to confirm the view is still alive before touching internal state; accessibility RID releases are uniformly deferred until `in_accessibility_update == false` to be executed by `DisplayServer`, so scripts toggling properties or destroying views inside an accessibility update notification will not trigger synchronous `free_element` errors or leaks. Modifying font paths/`load_system_cjk`/`load_emoji` inside a frame defers the CUI context restart until the current frame ends. Font restarts preserve widget focus (restored on the first frame of the new context) and wrapped value state (checked states by `id`, slider values, dropdown indices, input text buffers, date values, image view zoom, emoji recents, terminal output buffers, etc.), but CUI's internal transient states such as text caret/selection/undo stack, currently browsed calendar month view (falls back to the month of the selected date), and scroll positions are reset.
- The template export DLL compiles, but export templates are not installed on this machine, so actual exported packages were not verified.

## Third-Party and Licensing

- **[CUI](https://github.com/yappologistic/CUI)** — MIT license, see [`third_party/cui/LICENSE`](third_party/cui/LICENSE). The vendored version is recorded in `third_party/cui/VERSION` as master commit `e81631ff4980e1f9b1eca98c476f94db1a3325eb` dated 2026-12-29; maintenance notes are in [`third_party/cui/THIRD_PARTY.md`](third_party/cui/THIRD_PARTY.md).
  - This repository maintains three local patches on `cui.h` / `cui.c` (marked in source with `/* GodotCUI local patch */`; for the list and details see [`third_party/cui/THIRD_PARTY.md`](third_party/cui/THIRD_PARTY.md), not PR'd upstream): 1) `cui_glyph_provider` external glyph hook bridging Godot `TextServer` glyphs; 2) `cui_strings.ymd` Chinese year/month/day format (numbers followed by Chinese year, month, and day unit characters, e.g. year 2027 month 1 and year 2027 month 5 day 1 formatted with those Chinese units); 3) `code_editor` East Asian wide characters measured as 2 columns for caret/selection/click/column numbers. Does not change the original MIT license and copyright header.
  - Local patches are maintained on the Git branch **`cui`** (branched from upstream commit branch with patches committed directly to upstream source files, not using `.patch` files). When syncing upstream, run local script `tools\sync_cui.bat --dry-run` to preview and `tools\sync_cui.bat` to merge `cui-upstream/master` into branch `cui` and invoke upstream `tools/amalgamate.py` to regenerate `third_party/cui` (you can add `--ref <tag>` to specify an upstream version); the script runs in a temporary worktree and does not modify branch `cui` or `third_party/cui` on merge conflicts. After syncing, rerun `build.bat` to compile and run the tests (`tools/` is ignored by `.gitignore`, and the script is kept locally only).
  - CUI embedded font/data licenses: [Inter](third_party/cui/LICENSE-Inter.txt) and [Geist](third_party/cui/LICENSE-Geist.txt) (OFL 1.1), [Lucide](third_party/cui/LICENSE-Lucide.txt) (ISC), [Unicode](third_party/cui/LICENSE-Unicode.txt) (Unicode License V3).
- **[godot-cpp](https://github.com/godotengine/godot-cpp)** — MIT license, see [`godot-cpp/LICENSE.md`](godot-cpp/LICENSE.md).
- **This project** (including `src/`, `addons/`, `demo/`, and `tests/`) is open-sourced under the **[MIT License](LICENSE)** — Copyright (c) 2027 IndexZero325. CUI, godot-cpp, and CUI's embedded fonts/data remain under their respective licenses listed above; please retain all upstream copyright and license notices when redistributing.
