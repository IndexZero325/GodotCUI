extends RefCounted

const CAT_NAME := "文本与代码编辑"

const CE_SAMPLE := "int main() {\n    // CUI 代码编辑器中文光标对齐测试\n    int value = draw_scene(3); // 变量与注释混排\n    if (value > 0) {\n        draw_line(value, 12); // 绘制场景线条\n    }\n    return value; // 返回结果\n}\n"
const CB_SAMPLE := "// CUI syntax highlighted block\n#include <stdio.h>\n\nint fib(int n) {\n    if (n < 2) return n;\n    return fib(n - 1) + fib(n - 2);\n}\n"
const MD_DEFAULT := "## CUI Markdown 渲染\n\n支持 **粗体**、*斜体*、`行内代码`、[链接](https://example.com/cui) 与表格。\n\n### 发布清单（点击复选框试试）\n\n- [ ] 更新文档与截图\n- [x] 完成核心编辑器封装\n- [ ] 运行冒烟测试\n\n| 组件 | 状态 |\n| :--- | :---: |\n| Code Editor | 已封装 |\n| Diff View | 已封装 |\n\n```cpp\nauto r = cui_code_editor(ui, \"src\", buf, cap, .lang = \"cpp\");\n```\n"
const RICH_DEFAULT := "<h2>富文本文档</h2><p>这是一个 <strong>WYSIWYG</strong> 富文本编辑器，支持 <em>斜体</em>、<u>下划线</u> 与工具栏格式设置。</p><ul><li>HTML 语义字符串双向同步</li><li>可切换 HTML 源码模式</li></ul><p><a href=\"https://example.com\">示例链接</a>（Ctrl+点击打开事件）</p>"
const DIFF_OLD := "int main() {\n    int count = 10;\n    for (int i = 0; i < count; i++) {\n        printf(\"item %d\\n\", i);\n    }\n    return 0;\n}\n\nvoid unused_helper() {\n    // legacy\n}\n"
const DIFF_NEW := "int main() {\n    const int count = 20;\n    for (int i = 0; i < count; i++) {\n        printf(\"entry %d\\n\", i);\n    }\n    return 0;\n}\n\nvoid print_summary(int total) {\n    printf(\"total=%d\\n\", total);\n}\n"

const JSON_PRESETS := [
	"{\n  \"name\": \"CUI\",\n  \"version\": \"2.4.0\",\n  \"enabled\": true,\n  \"limits\": { \"max_nodes\": 4096, \"depth\": 12 },\n  \"items\": [\n    { \"id\": 1, \"label\": \"code\" },\n    { \"id\": 2, \"label\": \"markdown\" }\n  ],\n  \"note\": null\n}",
	"{\n  \"user\": { \"id\": 42, \"name\": \"Ada\", \"roles\": [\"admin\", \"author\"] },\n  \"stats\": { \"posts\": 18, \"score\": 99.5, \"active\": true },\n  \"tags\": [\"cui\", \"godot\", \"gdextension\"]\n}"
]

var _md_text: String = MD_DEFAULT
var _md_last_link: String = ""
var _rich_last_link: String = ""
var _diff_pending_jump: int = -1
var _diff_current: int = -1
var _diff_changes: int = 3
var _json_idx: int = 0
var _hex_sample: PackedByteArray = PackedByteArray()


func category_name() -> String:
	return CAT_NAME


func items() -> Array:
	return [
		{
			"id": "code_block",
			"cat": CAT_NAME,
			"title": "代码块 code_block",
			"method": "code_block",
			"brief": "带语法高亮、行号、标题栏与复制按钮的只读代码块",
			"methods": ["code_block"],
		},
		{
			"id": "code_editor",
			"cat": CAT_NAME,
			"title": "代码编辑器 code_editor",
			"method": "code_editor",
			"brief": "可编辑多行代码、查找栏、跳转/选区控制与字节标记高亮",
			"methods": ["code_editor", "code_editor_find", "code_editor_goto", "code_editor_select"],
		},
		{
			"id": "markdown",
			"cat": CAT_NAME,
			"title": "Markdown 视图 markdown",
			"method": "markdown",
			"brief": "原生渲染标题、列表、任务框、表格、代码围栏与链接",
			"methods": ["markdown", "markdown_apply_task"],
		},
		{
			"id": "rich_editor",
			"cat": CAT_NAME,
			"title": "富文本编辑器 rich_editor",
			"method": "rich_editor",
			"brief": "基于 HTML 缓冲区的所见即所得富文本与源码编辑",
			"methods": ["rich_editor"],
		},
		{
			"id": "diff_view",
			"cat": CAT_NAME,
			"title": "Diff 视图 diff_view",
			"method": "diff_view",
			"brief": "并排或内联文本差异对比、词级标记与折叠行查询",
			"methods": ["diff_view", "diff_view_rows"],
		},
		{
			"id": "diff_compute",
			"cat": CAT_NAME,
			"title": "文本差异计算 diff_compute",
			"method": "diff_compute",
			"brief": "不依赖 UI 帧的 Myers 行级差异 hunk 与统计计算",
			"methods": ["diff_compute"],
		},
		{
			"id": "diff_words",
			"cat": CAT_NAME,
			"title": "单词差异标记 diff_words",
			"method": "diff_words",
			"brief": "计算两行文本之间的词级字节差异区间",
			"methods": ["diff_words"],
		},
		{
			"id": "hex_view",
			"cat": CAT_NAME,
			"title": "十六进制查看器 hex_view",
			"method": "hex_view",
			"brief": "十六进制字节浏览、偏移跳转、区间着色与原地字节编辑",
			"methods": ["hex_view", "hex_view_goto"],
		},
		{
			"id": "json_view",
			"cat": CAT_NAME,
			"title": "JSON 查看器 json_view",
			"method": "json_view",
			"brief": "可折叠 JSON 树、类型着色及选中节点路径与值读取",
			"methods": ["json_view", "json_view_selected_path", "json_view_selected_value"],
		},
		{
			"id": "textf",
			"cat": CAT_NAME,
			"title": "格式化文本输出 textf",
			"method": "textf",
			"brief": "通过安全 %s 包装输出文本，杜绝格式化字符串注入",
			"methods": ["textf"],
		},
	]


func docs() -> Dictionary:
	return {
		"code_block": {
			"intro": "code_block(id, code, opts) 渲染只读的语法高亮代码块，内置文件标题栏、行号列、语言徽标与一键复制按钮。支持 C/C++、JS/TS、Python、Rust、Go、JSON、Shell、SQL、HTML/XML 等语言高亮，超长行横向滚动。代码文本通过帧字符串池与内部复制安全传递，适合展示脚本片段、错误上下文或配置内容。",
			"code": 'var opts = {"lang": "cpp", "title": "main.cpp", "line_numbers": true, "highlight_from": 3, "highlight_to": 4, "max_height": 220, "size": 13}\nview.cui_call("code_block", ["cb_demo", "int main() {\\n    return 0;\\n}", opts])',
			"opts": [
				["args[0] (id)", "字符串唯一标识，决定横向/纵向滚动与复制按钮状态"],
				["args[1] (code)", "要显示的代码字符串（UTF-8）"],
				["opts.lang", "语言名：c / cpp / js / ts / python / rust / go / json / shell / sql / html / xml / text；传入后默认显示顶部标题栏"],
				["opts.title", "标题栏文件名文字（不传 title 时显示 lang；两者皆空且无 header 时不画标题栏）"],
				["opts.no_header", "布尔值，为 true 时即使有 lang/title 也隐藏标题栏"],
				["opts.line_numbers", "布尔值，显示左侧行号列（默认 false）"],
				["opts.highlight_from / highlight_to", "1 基强调行范围；只给 highlight_from 时只强调该行，highlight_to 缺省取 highlight_from"],
				["opts.max_height", "最大高度点数（>0 生效），超出后内部纵向滚动"],
				["opts.size", "代码字号点数，默认 13"],
				["返回值", "bool：在构建帧内调用成功返回 true"],
			],
		},
		"code_editor": {
			"intro": "code_editor(id, opts) 是带行号槽、语法高亮、括号匹配、撤销/重做、Ctrl+F 查找与 Ctrl+G 跳行的多行代码编辑器。文本缓冲区由 C++ 端 tstate 按 id 持久持有（默认 16384 字节，opts.cap 可调至最大 1MB），opts.text 仅在首次分配缓冲时生效。东亚宽字符（中文/全角标点等）按 2 个等宽格计算列宽，光标、选区、查找高亮、点击命中与跳转列号均与文字绘制网格一致。code_editor_goto / code_editor_select / code_editor_find 为控制命令，与编辑器保持同一 id 作用域调用即可在下一帧生效。",
			"code": 'var opts = {"lang": "cpp", "text": "int main() {\\n    return 0;\\n}\\n", "height": 260, "cap": 16384}\nvar r = view.cui_call("code_editor", ["ed_demo", opts])\nif r.get("changed", false):\n    print(r["text"])\nview.cui_call("code_editor_goto", ["ed_demo", 2, 5])\nview.cui_call("code_editor_select", ["ed_demo", 0, 3])\nview.cui_call("code_editor_find", ["ed_demo", "main"])  # 传 null 关闭查找栏',
			"opts": [
				["args[0] (id)", "编辑器唯一 id；同时作为 tstate 缓冲键（get_ui_state(id) 与 clear_state(id) 直接操作该文本），不要与同 id 的 input/textarea 混用"],
				["opts.text", "首次创建缓冲时的初始代码文本（仅首次生效；后续外部改值可先 clear_state(id)）"],
				["opts.cap", "缓冲字节容量，默认 16384，范围 2..1048576（1MB）；已创建的 id 不会扩容"],
				["opts.lang", "语言名（同 code_block），\"text\" 不启用语法着色"],
				["opts.width / opts.height", "宽度规则（默认 fill）与高度点数（默认 320，负数高度填满可用空间）"],
				["opts.size / opts.tab_size / opts.use_tabs", "字号（默认 13）、Tab 宽度列数（默认 4，最大 16）、是否用制表符缩进"],
				["opts.read_only / opts.no_line_numbers / opts.autofocus / opts.placeholder", "只读（仍可复制/查找）、隐藏行号、首次自动聚焦、空文本占位提示"],
				["opts.marks", "高亮字节区间数组：Dictionary {start, end, color} 或 [start, end, color]；必须按 start 升序；color 0=accent、1..6=系列色；越界前需自行保证与文本匹配"],
				["返回值 Dictionary", "changed / refused（超出 cap 拒绝编辑）/ focused / cursor / anchor（字节偏移）/ line / column（1 基）/ line_count / length / bracket / bracket_match / find_matches / find_index / text（当前完整文本）/ cap"],
				["code_editor_find(id, query)", "query 为字符串时打开查找栏并跳到下一处匹配；传 null 关闭查找栏；返回 bool"],
				["code_editor_goto(id, line, col)", "行与列均为 1 基；下一帧移动光标、聚焦并滚动到该处；返回 true"],
				["code_editor_select(id, anchor, cursor)", "按字节偏移选中 anchor..cursor，聚焦并滚动；返回 true"],
			],
		},
		"markdown": {
			"intro": "markdown(id, text, opts) 将 Markdown 文本解析为原生 CUI 控件树渲染，不长期持有文本副本，支持标题、段落、粗斜体、删除线、行内代码、链接、嵌套列表、任务复选框、引用、围栏代码块、分隔线与管道表格。任务复选框被点击时，返回值的 task_offset >= 0，可用 markdown_apply_task 把勾选状态写回字符串副本。链接不会由 CUI 自动打开，而是由业务脚本读取 link 字段处理。",
			"code": 'var md = "# 标题\\n\\n- [ ] 待办\\n- [x] 完成"\nvar r = view.cui_call("markdown", ["md_demo", md, {"width": "fill", "compact": false}])\nif int(r.get("task_offset", -1)) >= 0:\n    var ar = view.cui_call("markdown_apply_task", [md, r])\n    if ar.get("applied", false):\n        md = ar["text"]  # 保存回你的变量',
			"opts": [
				["args[0] (id)", "Markdown 视图唯一 id，用于折叠/内部滚动与布局缓存"],
				["args[1] (text)", "Markdown 源字符串；内部 intern 到帧字符串池，绘制阶段引用安全"],
				["opts.width / opts.fit_content", "宽度规则（默认 fill）；fit_content 为 true 时按内容宽度收缩（适合聊天气泡）"],
				["opts.size / opts.color", "正文字号点数（默认主题正文字号）与正文颜色（acolor 支持 Color/token/十六进制，设置后链接也使用该色）"],
				["opts.streaming / opts.compact", "streaming 用于尚未流式输出完的文本避免样式闪烁；compact 用更小标题与更紧间距"],
				["opts.length", "要渲染的字节数；缺省或 <=0 取全文 strlen；显式给出时会被钳制到字符串实际字节长度防止越界"],
				["markdown 返回值", "Dictionary：link（本帧点击链接 URL 字符串或 null，已拷贝为 Godot String）/ hovered_link（悬停链接或 null）/ task_offset（被切换方框内字符的字节偏移，无则 -1）/ task_line（1 基行号）/ task_checked（切换后的目标勾选态）/ task_toggled / height（最近布局高度）"],
				["markdown_apply_task(text, result_dict)", "纯字符串转换：将 result_dict（markdown 返回值）里的 task_offset/task_checked 应用到 text，返回 {applied, changed, text}；不会写回原文本，需由调用方保存新 text"],
				["markdown_apply_task(text, offset, checked)", "也支持直接传字节偏移与勾选布尔值；当偏移无效、越界或目标不是 [ ]/[x] 时 applied=false 且 text 原样返回"],
			],
		},
		"rich_editor": {
			"intro": "rich_editor(id, opts) 是所见即所得 HTML 富文本编辑器，自带块样式、加粗、斜体、下划线、删除线、行内代码、颜色、链接、列表、对齐、分隔线与撤销重做工具栏，并可切换 HTML 源码视图。HTML 内容保存在按 id 分配的固定容量 tstate 缓冲中（默认 16KB），外部修改缓冲或 clear_state(id) 后会自动重新解析。",
			"code": 'var r = view.cui_call("rich_editor", ["re_demo", {"html": "<p>你好 <strong>CUI</strong></p>", "height": 320, "width": 560}])\nif r.get("changed", false):\n    save_to_disk(r["html"])\nprint("块数:", r["block_count"], "词数:", r["word_count"])',
			"opts": [
				["args[0] (id)", "编辑器唯一 id 与 tstate HTML 缓冲键（clear_state(id) 重置回 opts.html/opts.text）"],
				["opts.html / opts.text", "首次创建缓冲时的初始 HTML 字符串（html 优先于 text）"],
				["opts.cap", "HTML 字节缓冲容量，默认 16384，最大 1048576；写满后编辑被拒绝并报告 refused"],
				["opts.width / opts.height / opts.size", "宽度（默认 fill）、高度点数（正数生效，默认 360）、基础正文字号（默认 14）"],
				["opts.read_only / opts.no_toolbar", "只读模式与隐藏内置格式工具栏"],
				["opts.show_source / opts.no_source_toggle", "初始进入 HTML 源码模式 / 隐藏可视化与源码切换按钮"],
				["opts.autofocus / opts.placeholder", "首次自动聚焦与空文档占位文字"],
				["opts.font_regular / font_bold / font_italic / font_bold_italic / font_mono", "可选字体角色整数覆盖（CUI_FONT_*：body=0, medium=1, display=2, mono=3；0 表示各字段内置默认）"],
				["返回值 Dictionary", "changed / refused / focused / source_mode / has_unsupported（含不被保留的标签或属性）/ block_count / word_count / char_count / html_length / clicked_link（Ctrl+点击链接 URL 字符串或 null）/ html（最新 HTML 字符串，同 text）/ cap"],
			],
		},
		"diff_view": {
			"intro": "diff_view(id, old_text, new_text, opts) 以并排分栏（split）或单栏内联（inline）展示两段文本的 Myers 行级差异，并在修改行内标出词级变化。视图内部缓存两份文本副本，只有文本变化时才重新 diff；宽度小于 split_min_width 时自动退回 inline 模式。diff_view_rows 可查询折叠后实际构建出的行列表。",
			"code": 'var r = view.cui_call("diff_view", ["dv_demo", before_src, after_src, {"mode": "split", "language": "cpp", "height": 260, "old_title": "a.cpp", "new_title": "b.cpp"}])\nvar rows_info = view.cui_call("diff_view_rows", ["dv_demo", 0, 20])\nprint("新增:", r["added"], "删除:", r["removed"], "总行数:", rows_info["total"])',
			"opts": [
				["args[0..2]", "id（字符串）、old_text（旧文本）、new_text（新文本）"],
				["opts.mode", "\"split\"（0，默认）或 \"inline\"（1），也可直接传整数枚举"],
				["opts.language / opts.old_title / opts.new_title", "语法高亮语言名与两侧标题（提供标题时显示顶部文件栏与 +/- 统计）"],
				["opts.current", "初始选中变更块索引（0 基，-1 表示不选中），仅首次建立 istate 时生效；持久状态键为 id + \":current\""],
				["opts.goto_change", "一次性跳转指令：本帧把内部 current 指针设为该值以滚动到指定变更块（适合按钮触发，不要每帧固定传同一值）"],
				["opts.context / opts.no_fold", "每个变更块保留的上下文行数（默认 3，>0 生效）；no_fold 为 true 时不折叠未修改长段"],
				["opts.ignore_eol / opts.split_min_width", "忽略 CRLF/LF 与末尾换行差异；并排最小宽度阈值（默认 560）"],
				["opts.width / opts.height / opts.size", "宽度规则（默认 fill）、高度（正数点数或负数 fill，默认按内容最高 420）、字号（默认 12）"],
				["diff_view 返回值", "Dictionary：added / removed（行数）、changes（变更块数）、current（当前选中变更或 -1）、current_changed、mode（实际显示 0/1）与 mode_name、folds / hidden、recomputed、approximate"],
				["diff_view_rows(id, first, cap)", "须在 diff_view 相同 id 作用域调用；返回 {total, count, rows}，其中 total 为 C 接口返回的总行数，rows 为 [first, first+min(cap, total-first)) 内最多 cap 行的 Dictionary 数组"],
				["row 字段", "kind（0 same / 1 removed / 2 added / 3 changed / 4 fold）、kind_name、old_line / new_line（0 基或 -1）、change（所属变更块或 -1）、hidden（fold 行隐藏的未变更行数）"],
			],
		},
		"diff_compute": {
			"intro": "diff_compute(old_text, new_text, ...) 是不依赖 CUI 上下文或 UI 帧的纯计算函数，直接对两段文本做 Myers 行级差异计算并返回变更块（hunk）坐标与统计信息。适合代码评审后端、文件对比工具或先用算法结果驱动自定义列表 UI。所有行号坐标均为 0 基，纯插入块的 old_count 为 0 且插入位置在 old_start 行之前。",
			"code": 'var r = view.cui_call("diff_compute", ["a\\nb\\nc\\n", "a\\nB\\nc\\nd\\n", {"cap": 128, "ignore_eol": false}])\nprint("hunk 总数:", r["count"], "+", r["added"], "-", r["removed"])\nfor h in r["hunks"]:\n    print(h["old_start"], h["old_count"], h["new_start"], h["new_count"])',
			"opts": [
				["args[0] / args[1]", "old_text 与 new_text 字符串（按 UTF-8 字节计算行结束于 \\n）"],
				["args[2]（int 或 Dictionary）", "传整数表示 flags（1 = CUI_DIFF_IGNORE_EOL 忽略换行符差异），此时 args[3] 为 cap；也可传 Dictionary {flags, ignore_eol, cap, old_len, new_len}"],
				["opts.cap", "本地 hunk 输出缓冲区容量，默认 256，钳制在 1..32768；只影响返回的 hunks 数组最多装多少条"],
				["opts.old_len / opts.new_len", "可选显式字节长度（缺省取整个字符串长度，且会被钳制不超过字符串字节长度）"],
				["返回值 Dictionary", "count（C 返回的总变更块数；即使大于 cap 也是总数，分配失败为 -1）、written（本次实际填入 hunks 的条数 = min(count, cap)）、hunks（[{old_start, old_count, new_start, new_count}]）、stats（{added, removed, hunks, old_lines, new_lines, approximate}）以及顶层同名字段 added/removed/old_lines/new_lines/approximate"],
			],
		},
		"diff_words": {
			"intro": "diff_words(old_line, new_line, ...) 是纯算法函数，用于计算同一行文本两个版本之间的词级差异字节区间，正是 diff_view 在修改行内绘制高亮标记所用的核心逻辑。返回 old_ranges 与 new_ranges 两组 {start, length} 区间，坐标相对于行首字节。当两行差异过大缺乏共同点或行超过 2000 字节时返回 ok=false，表示用整行高亮即可。",
			"code": 'var r = view.cui_call("diff_words", ["return count + 1;", "return count + total;", 64])\nif r["ok"]:\n    print("旧行区间:", r["old_ranges"], "新行区间:", r["new_ranges"])',
			"opts": [
				["args[0] / args[1]", "old_line 与 new_line 单行字符串（无需包含换行符）"],
				["args[2]（int 或 Dictionary）", "整数为 cap（输出区间数组最大容量，默认 64，范围 0..1024）；或 Dictionary {cap, old_len, new_len}，长度 -1 表示到 NUL 终止符"],
				["返回值 Dictionary", "ok（false 表示两行差异过大或超 2000 字节等，不适合词级标记）、old_count / new_count（区间数）、old_ranges / new_ranges（各为 {start, length} 数组，start 为 0 基字节偏移）"],
				["区间使用建议", "用字符串 UTF-8 字节数组按 [start, start+length) 切片可精确取回对应子串（UTF-8 安全），不要在多字节字符中间按字符索引硬套字节偏移"],
			],
		},
		"hex_view": {
			"intro": "hex_view(id, bytes, opts) 以经典三栏布局显示偏移地址、十六进制字节矩阵与可打印 ASCII 列，支持鼠标拖选、Shift 扩选、键盘移动、Ctrl+C 复制与区域色调高亮。bytes 支持 PackedByteArray、整数数组或十六进制字符串（如 \"48 65 6c\" 或 \"0x48 0x65\"）；传入字节会先复制到 arena 内存保证绘制阶段安全。开启 opts.editable 后使用跨帧持久字节缓冲，可直接键入十六进制字符覆盖字节。",
			"code": 'var opts = {"width": 560, "height": 220, "base": "0x401000", "bytes_per_row": 16, "editable": true, "ranges": [{"offset": 0, "length": 4, "tone": "accent", "label": "Magic"}]}\nvar r = view.cui_call("hex_view", ["hx_demo", "43 55 49 00 01 02 ff", opts])\nif r.get("edited", false):\n    print("新字节数据:", r["bytes"])\nview.cui_call("hex_view_goto", ["hx_demo", 32])',
			"opts": [
				["args[0] (id)", "查看器唯一 id；选区状态与可编辑字节存于 ext_structs 键 id + \":hex_state\"（帧外 clear_state(id) 可一并清除）"],
				["args[1] (bytes)", "PackedByteArray、PackedInt32Array、整数 Array（每项低 8 位）或 hex 字符串（支持空格/逗号分隔及 0x 前缀）"],
				["opts.width / opts.height", "宽度（默认 fill）与高度点数（正数生效，默认按行高最多 320）"],
				["opts.base", "字节 0 对应的地址基准，支持整数或 \"0x401000\" 十六进制字符串"],
				["opts.bytes_per_row", "每行字节数：8、16（默认）或 32；容器太窄时 CUI 会自动按可容纳列数排版"],
				["opts.ranges", "背景高亮区间数组：[{offset, length, tone, label}]，tone 支持 neutral/info/success/warning/danger/violet/teal/rose/accent 或整数，label 为悬停提示（可选）"],
				["opts.no_ascii / opts.no_header / opts.size", "隐藏 ASCII 列、隐藏列头（00 01..0F）与字号（默认 12）"],
				["opts.editable / opts.edit（bool）", "为 true 时把字节复制进跨帧持久可写缓冲（opts.edit 为 true 同效），键入 0-9/A-F 覆盖选中字节；opts.reset_bytes: true 可重新从参数 bytes 同步"],
				["opts.selection / opts.internal_selection", "selection: {start, length, cursor} 仅在首次初始化选区时生效；internal_selection: true 时不传外部 sel 而由 CUI 内部自管选区"],
				["返回值 Dictionary", "selection（{start, length, cursor}）/ selection_changed / edited（本帧有字节被覆盖）/ edit_offset / edit_length / hovered（悬停字节偏移或 -1）/ copied / size；editable 时额外返回 \"bytes\"（PackedByteArray 最新副本）"],
				["hex_view_goto(id, offset)", "下一帧把光标移到 offset 字节、设为选区并滚动到可见区域（越界自动钳制），返回 true"],
			],
		},
		"json_view": {
			"intro": "json_view(id, json, opts) 把 JSON 字符串渲染为带类型着色与元素计数的可折叠树，键点击可展开/收起对象或数组节点，点击叶子或节点文字可选中该项。返回 bool 表示 JSON 是否合法（非法时组件内直接显示解析错误位置）。selected_path 与 selected_value 返回已拷贝的 Godot String，可安全保存或跨帧使用。",
			"code": 'var ok = view.cui_call("json_view", ["jv_demo", "{\\"user\\":{\\"name\\":\\"Ada\\"}}", {"expand_depth": 2, "max_height": 240}])\nvar path = view.cui_call("json_view_selected_path", ["jv_demo"])\nvar val = view.cui_call("json_view_selected_value", ["jv_demo"])\nprint(ok, path, val)',
			"opts": [
				["args[0] (id)", "JSON 查看器唯一 id；折叠状态与选中状态由 CUI 内部按 id 保存"],
				["args[1] (json)", "JSON 文本字符串（UTF-8）；每次调用解析"],
				["opts.expand_depth", "初始展开层级数（>0 生效，默认 2）；仅在查看器首次初始化折叠状态时应用"],
				["opts.max_height", "内容最大高度点数，超出滚动；0 表示全部展开显示（默认）"],
				["opts.max_nodes", "文档允许的最大 JSON 值节点数（默认 4096），超过则按文档过大拒绝解析"],
				["opts.plain", "为 true 时不画背景、边框与圆角，直接融入底层容器"],
				["json_view 返回值", "bool：true 表示 JSON 合法并成功渲染，false 表示非法或超限（组件内显示错误说明）"],
				["json_view_selected_path(id)", "返回选中节点路径字符串（如 items[2].name，特殊键用 [\"...\"]，根为 \"\"），尚未有选中时返回 \"\""],
				["json_view_selected_value(id)", "返回选中值字符串：字符串为去引号解码后的文本，数字/布尔/null 按原文，对象/数组为 JSON 文本；无选中返回 \"\""],
				["调用时机与作用域", "selected_* 与 json_view 在同一 id 作用域调用；在 json_view 之前调用返回上一帧的选中状态，之后调用反映本帧处理后的选中"],
			],
		},
		"textf": {
			"intro": "textf(text) 对应 C 库的变参格式化文本函数 cui_textf。在 GDScript 封装中我们固定以 cui_textf(ui, \"%s\", text) 的形式调用，因此文本里无论包含 %s、%d 还是大量百分号都只会按字面原样绘制，绝不会被当成格式说明符造成越界读参。它使用默认正文样式绘制，适合快速拼接状态读数或日志行。",
			"code": 'view.cui_call("textf", ["渲染耗时 2.4ms (100%) 文本含 %s %d 也安全"])\n# 若需要自定义字号、颜色或宽度，改用原生 view.text(text, opts)',
			"opts": [
				["args[0] (text)", "要输出的完整文本字符串；不支持也不接收 opts 字典"],
				["格式化安全说明", "C++ handler 内部忽略用户字符串中的格式符语义，统一使用固定 \"%s\" 模板传入 cui_textf，防止格式化注入与崩溃"],
				["样式说明", "等价于 cui_text_ex(ui, text, NULL) 的默认正文外观；需要 font/size/color/width 等参数请使用 view.text(text, opts)"],
				["返回值", "构建帧内成功调用返回 true"],
			],
		},
	}


func preview(page_id: String, view) -> void:
	match page_id:
		"code_block":
			var ln = view.checkbox("demo_te_cb_ln", "显示行号", true)
			var hl = view.checkbox("demo_te_cb_hl", "高亮 fib 递归返回行", true)
			var cb_opts = {
				"lang": "cpp", "title": "fib.cpp", "line_numbers": ln,
				"highlight_from": 6 if hl else 0, "highlight_to": 6 if hl else 0,
				"max_height": 230, "size": 13,
			}
			view.cui_call("code_block", ["demo_te_code_block", CB_SAMPLE, cb_opts])
			view.muted("右上角复制按钮可复制代码；超宽行支持横向滚动。")

		"code_editor":
			var cur_text = str(view.get_ui_state("demo_te_code_editor", CE_SAMPLE))
			view.row_begin({"width": 560, "gap": 6, "align": "center", "wrap": true})
			if view.button("跳到第 3 行###te_ce_goto", {"variant": "outline", "size": "sm"}):
				view.cui_call("code_editor_goto", ["demo_te_code_editor", 3, 5])
			if view.button("选中 draw###te_ce_sel", {"variant": "outline", "size": "sm"}):
				var idx = cur_text.find("draw")
				if idx >= 0:
					var b0 = cur_text.substr(0, idx).to_utf8_buffer().size()
					view.cui_call("code_editor_select", ["demo_te_code_editor", b0, b0 + 4])
			view.row_end()
			view.row_begin({"width": 560, "gap": 6, "align": "center"})
			var q = view.input("demo_te_ce_q", {"text": "draw", "placeholder": "查找关键词", "width": 240})
			if view.button("查找###te_ce_find", {"variant": "secondary", "size": "sm"}):
				view.cui_call("code_editor_find", ["demo_te_code_editor", q])
			if view.button("关闭查找栏###te_ce_find_close", {"variant": "ghost", "size": "sm"}):
				view.cui_call("code_editor_find", ["demo_te_code_editor", null])
			view.row_end()
			var marks: Array = []
			if q != "":
				var from_c = 0
				while from_c <= cur_text.length():
					var p = cur_text.find(q, from_c)
					if p < 0:
						break
					var b_start = cur_text.substr(0, p).to_utf8_buffer().size()
					marks.append({"start": b_start, "end": b_start + q.to_utf8_buffer().size(), "color": 1})
					from_c = p + maxi(q.length(), 1)
			var r = view.cui_call("code_editor", ["demo_te_code_editor", {
				"lang": "cpp", "text": CE_SAMPLE, "height": 220, "width": 560,
				"cap": 16384, "marks": marks, "placeholder": "输入代码…",
			}])
			view.muted("行 %d 列 %d · 共 %d 行 · 字节 %d/%d · 匹配 %d（当前第 %d）" % [
				int(r.get("line", 0)), int(r.get("column", 0)), int(r.get("line_count", 0)),
				int(r.get("length", 0)), int(r.get("cap", 0)), int(r.get("find_matches", 0)),
				int(r.get("find_index", 0)),
			])

		"markdown":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			var compact = view.checkbox("demo_te_md_compact", "紧凑模式 compact", false)
			if view.button("重置 Markdown###te_md_reset", {"variant": "outline", "size": "sm"}):
				_md_text = MD_DEFAULT
			view.row_end()
			var r = view.cui_call("markdown", ["demo_te_markdown", _md_text, {"width": "fill", "compact": compact}])
			if int(r.get("task_offset", -1)) >= 0:
				var ar = view.cui_call("markdown_apply_task", [_md_text, r])
				if bool(ar.get("applied", false)):
					_md_text = str(ar["text"])
			if r.get("link") != null:
				_md_last_link = str(r["link"])
			var link_msg = _md_last_link if _md_last_link != "" else "（点击正文中的链接或勾选任务框试试）"
			view.muted("布局高度 %.0f · 最近点击链接：%s" % [float(r.get("height", 0.0)), link_msg])

		"rich_editor":
			if view.button("重置为初始 HTML###te_re_reset", {"variant": "outline", "size": "sm"}):
				view.clear_state("demo_te_rich_editor")
			var r = view.cui_call("rich_editor", ["demo_te_rich_editor", {
				"html": RICH_DEFAULT, "height": 250, "width": 560,
				"placeholder": "请输入富文本…",
			}])
			if r.get("clicked_link") != null:
				_rich_last_link = str(r["clicked_link"])
			view.muted("块 %d · 词 %d · 字符 %d · HTML 字节 %d · 源码模式 %s · 含扩展标签 %s" % [
				int(r.get("block_count", 0)), int(r.get("word_count", 0)), int(r.get("char_count", 0)),
				int(r.get("html_length", 0)), str(r.get("source_mode", false)), str(r.get("has_unsupported", false)),
			])
			if _rich_last_link != "":
				view.muted("最近激活链接：" + _rich_last_link)

		"diff_view":
			view.row_begin({"width": 560, "gap": 10, "align": "center", "wrap": true})
			var split_on = view.checkbox("demo_te_dv_split", "并排模式", true)
			var no_fold = view.checkbox("demo_te_dv_nofold", "不折叠", false)
			if view.button("上一处###te_dv_prev", {"variant": "outline", "size": "sm"}):
				_diff_pending_jump = maxi(0, _diff_current - 1)
			if view.button("下一处###te_dv_next", {"variant": "outline", "size": "sm"}):
				_diff_pending_jump = _diff_current + 1
			view.row_end()
			var opts = {
				"mode": "split" if split_on else "inline", "language": "cpp",
				"old_title": "main_old.cpp", "new_title": "main_new.cpp",
				"height": 220, "width": 560, "context": 1, "no_fold": no_fold,
			}
			if _diff_pending_jump >= 0:
				opts["goto_change"] = _diff_pending_jump
			var r = view.cui_call("diff_view", ["demo_te_diff_view", DIFF_OLD, DIFF_NEW, opts])
			_diff_pending_jump = -1
			_diff_current = int(r.get("current", -1))
			_diff_changes = int(r.get("changes", 0))
			var ri = view.cui_call("diff_view_rows", ["demo_te_diff_view", 0, 4])
			var first_desc = "尚无行"
			var rarr: Array = ri.get("rows", [])
			if rarr.size() > 0:
				first_desc = "%s(old=%d,new=%d)" % [str(rarr[0].get("kind_name")), int(rarr[0].get("old_line")), int(rarr[0].get("new_line"))]
			view.muted("+%d -%d · 变更块 %d · 当前选中 %d · 折叠行 %d · 显示模式 %s · 总行数 %d" % [
				int(r.get("added", 0)), int(r.get("removed", 0)), _diff_changes, _diff_current,
				int(r.get("folds", 0)), str(r.get("mode_name", "")), int(ri.get("total", 0)),
			])
			view.muted("首行示例：" + first_desc)

		"diff_compute":
			view.row_begin({"width": 560, "gap": 10})
			var old_t = view.textarea("demo_te_dc_old", {"label": "旧文本", "text": "apple\nbanana\ncherry\n", "height": 84, "width": 275})
			var new_t = view.textarea("demo_te_dc_new", {"label": "新文本", "text": "apple\nblueberry\ncherry\nfig\n", "height": 84, "width": 275})
			view.row_end()
			var ig = view.checkbox("demo_te_dc_eol", "忽略换行符差异 (CUI_DIFF_IGNORE_EOL)", false)
			var r = view.cui_call("diff_compute", [old_t, new_t, {"cap": 64, "ignore_eol": ig}])
			view.secondary("hunk 总数 %d（返回数组 %d 条）· +%d -%d · 旧行数 %d 新行数 %d · 近似 %s" % [
				int(r.get("count", 0)), int(r.get("written", 0)), int(r.get("added", 0)),
				int(r.get("removed", 0)), int(r.get("old_lines", 0)), int(r.get("new_lines", 0)),
				str(r.get("approximate", false)),
			])
			var hs: Array = r.get("hunks", [])
			for h in hs:
				view.text("old[%d, +%d)  ->  new[%d, +%d)" % [int(h["old_start"]), int(h["old_count"]), int(h["new_start"]), int(h["new_count"])], {"font": "mono", "size": 12})

		"diff_words":
			var ol = view.input("demo_te_dw_old", {"label": "旧行 old_line", "text": "return result + 1;", "width": 560})
			var nl = view.input("demo_te_dw_new", {"label": "新行 new_line", "text": "return result + total;", "width": 560})
			var r = view.cui_call("diff_words", [ol, nl, {"cap": 64}])
			if bool(r.get("ok", false)):
				view.muted("词级差异计算成功：旧行区间 %d 个，新行区间 %d 个（胶囊为差异片段）" % [int(r["old_count"]), int(r["new_count"])])
				_draw_word_segments(view, "旧行：", ol, r["old_ranges"])
				_draw_word_segments(view, "新行：", nl, r["new_ranges"])
			else:
				view.muted("ok=false：两行共同点过少或超过 2000 字节，建议直接整行高亮。")

		"hex_view":
			view.row_begin({"width": 560, "gap": 8, "align": "center", "wrap": true})
			if view.button("跳到 0x00###te_hx_g0", {"variant": "outline", "size": "sm"}):
				view.cui_call("hex_view_goto", ["demo_te_hex_view", 0])
			if view.button("跳到 0x40###te_hx_g40", {"variant": "outline", "size": "sm"}):
				view.cui_call("hex_view_goto", ["demo_te_hex_view", 64])
			if view.button("跳到 0x80###te_hx_g80", {"variant": "outline", "size": "sm"}):
				view.cui_call("hex_view_goto", ["demo_te_hex_view", 128])
			view.muted("点击选中，键入 0-9/A-F 直接改字节")
			view.row_end()
			var ranges = [
				{"offset": 0, "length": 8, "tone": "accent", "label": "文件头标识区"},
				{"offset": 64, "length": 16, "tone": "warning", "label": "关键数据段"},
			]
			var r = view.cui_call("hex_view", ["demo_te_hex_view", _get_hex_sample(), {
				"width": 560, "height": 225, "base": "0x401000", "bytes_per_row": 16,
				"ranges": ranges, "editable": true,
			}])
			var sel: Dictionary = r.get("selection", {})
			var edited_bytes: PackedByteArray = r.get("bytes", PackedByteArray())
			var preview_hex = ""
			for i in mini(8, edited_bytes.size()):
				preview_hex += "%02X " % int(edited_bytes[i])
			view.muted("选中起点 0x%X · 长度 %d · 光标 0x%X · 本帧覆盖字节 %s · 前 8 字节：%s" % [
				int(sel.get("start", 0)), int(sel.get("length", 0)), int(sel.get("cursor", 0)),
				str(r.get("edited", false)), preview_hex,
			])

		"json_view":
			view.row_begin({"width": 560, "gap": 8, "align": "center", "wrap": true})
			if view.button("配置 JSON###te_jv_p0", {"variant": "secondary" if _json_idx == 0 else "outline", "size": "sm"}):
				_json_idx = 0
			if view.button("API 响应 JSON###te_jv_p1", {"variant": "secondary" if _json_idx == 1 else "outline", "size": "sm"}):
				_json_idx = 1
			var plain = view.checkbox("demo_te_jv_plain", "plain 无边框", false)
			view.row_end()
			var ok = view.cui_call("json_view", ["demo_te_json_view", JSON_PRESETS[_json_idx], {
				"expand_depth": 2, "max_height": 235, "plain": plain,
			}])
			var path_s = view.cui_call("json_view_selected_path", ["demo_te_json_view"])
			var val_s = view.cui_call("json_view_selected_value", ["demo_te_json_view"])
			view.text("valid=%s · path = %s" % [str(ok), str(path_s) if str(path_s) != "" else "(空：未选中或根节点)"], {"font": "mono", "size": 12, "width": 560})
			view.text("value = %s" % (str(val_s).substr(0, 120) if str(val_s) != "" else "(空)"), {"font": "mono", "size": 12, "width": 560})

		"textf":
			var s = view.input("demo_te_tf_in", {
				"label": "输入包含 %s / %d / 100% 的文本测试安全性",
				"text": "完成率 100% · 模板 %s 与 %d 原样显示",
				"width": 560, "clearable": true,
			})
			view.label("textf 默认样式输出：")
			view.cui_call("textf", [s])
			view.label("对比 text 组件（可加颜色字号）：")
			view.text(s, {"color": "accent", "size": 15, "width": 560})
			view.muted("内部固定调用 cui_textf(ui, \"%s\", text)，用户输入的百分号格式符绝不会被执行。")


func _draw_word_segments(view, prefix: String, line: String, ranges_v) -> void:
	var b = line.to_utf8_buffer()
	var ranges: Array = []
	if ranges_v is Array:
		ranges = (ranges_v as Array).duplicate()
	ranges.sort_custom(func(a, b2): return int(a["start"]) < int(b2["start"]))
	view.row_begin({"width": 560, "gap": 1, "align": "center", "wrap": true})
	view.label(prefix)
	var pos = 0
	for rd in ranges:
		var st = clampi(int(rd.get("start", 0)), 0, b.size())
		var en = clampi(st + maxi(int(rd.get("length", 0)), 0), st, b.size())
		if st > pos:
			view.text(b.slice(pos, st).get_string_from_utf8(), {"font": "mono", "size": 13})
		if en > st:
			view.code(b.slice(st, en).get_string_from_utf8())
		pos = maxi(pos, en)
	if pos < b.size():
		view.text(b.slice(pos, b.size()).get_string_from_utf8(), {"font": "mono", "size": 13})
	view.row_end()


func _get_hex_sample() -> PackedByteArray:
	if _hex_sample.size() == 0:
		var header := "CUI Hex View Demo! "
		for i in header.length():
			_hex_sample.append(header.unicode_at(i) & 0xFF)
		while _hex_sample.size() < 192:
			_hex_sample.append((_hex_sample.size() * 37 + 11) & 0xFF)
	return _hex_sample
