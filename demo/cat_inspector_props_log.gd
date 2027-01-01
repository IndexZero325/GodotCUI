extends RefCounted

# 属性检查与日志域：17 个 C API 全部注册为规范短名，14 个独立组件页面。
# 属性行数值状态保存在 bool/float/int/text_state（键后缀 :value 或 :text），颜色与向量存于 ext_structs。

const CAT := "属性检查与日志"
const LEVEL_NAMES := ["TRACE", "DEBUG", "INFO", "WARN", "ERROR"]
const LOG_MAIN := "demo_ip_log_main"

var _seeded := {}
var _insp_snapshot := {}
var _append_serial := 0

func category_name() -> String:
	return CAT

func items() -> Array:
	return [
		{"id": "inspector", "cat": CAT, "title": "属性检查面板 inspector", "method": "inspector_begin", "brief": "双列可拖拽分隔的属性检查容器", "methods": ["inspector_begin", "inspector_end"]},
		{"id": "inspector_group", "cat": CAT, "title": "折叠分组 inspector_group", "method": "inspector_group", "brief": "带弹簧动画的属性折叠分组标题", "methods": ["inspector_group"]},
		{"id": "prop_bool", "cat": CAT, "title": "布尔属性行 prop_bool", "method": "prop_bool", "brief": "开关或复选框形态的布尔属性", "methods": ["prop_bool"]},
		{"id": "prop_float", "cat": CAT, "title": "浮点属性行 prop_float", "method": "prop_float", "brief": "可拖拽 scrub 的浮点数属性行", "methods": ["prop_float"]},
		{"id": "prop_int", "cat": CAT, "title": "整数属性行 prop_int", "method": "prop_int", "brief": "整数步进与范围约束属性行", "methods": ["prop_int"]},
		{"id": "prop_enum", "cat": CAT, "title": "枚举属性行 prop_enum", "method": "prop_enum", "brief": "下拉选项式的枚举属性行", "methods": ["prop_enum"]},
		{"id": "prop_color", "cat": CAT, "title": "颜色属性行 prop_color", "method": "prop_color", "brief": "色板预览加十六进制取色器属性行", "methods": ["prop_color"]},
		{"id": "prop_text", "cat": CAT, "title": "文本属性行 prop_text", "method": "prop_text", "brief": "单行文本输入属性行", "methods": ["prop_text"]},
		{"id": "prop_vec", "cat": CAT, "title": "向量属性行 prop_vec", "method": "prop_vec", "brief": "XYZW 分量并排拖拽的向量属性", "methods": ["prop_vec"]},
		{"id": "log_view", "cat": CAT, "title": "日志控制台 log_view", "method": "log_view", "brief": "级别过滤、搜索高亮、跟随与复制的日志视图", "methods": ["log_view", "log_init"]},
		{"id": "log_append", "cat": CAT, "title": "追加日志 log_append", "method": "log_append", "brief": "按级别安全追加纯文本日志（含 appendv）", "methods": ["log_append", "log_appendv"]},
		{"id": "log_append_text", "cat": CAT, "title": "带时间戳追加 log_append_text", "method": "log_append_text", "brief": "指定秒级时间戳与字节长度追加日志", "methods": ["log_append_text"]},
		{"id": "log_get", "cat": CAT, "title": "读取日志行 log_get", "method": "log_get", "brief": "按索引读取环形缓冲行并安全拷贝字段", "methods": ["log_get"]},
		{"id": "log_clear", "cat": CAT, "title": "清空日志缓冲 log_clear", "method": "log_clear", "brief": "清空环形索引而保留外部存储与累计计数", "methods": ["log_clear"]},
	]

func docs() -> Dictionary:
	return {
		"inspector": {
			"intro": "属性检查器把界面组织为左侧标签列、右侧编辑器列的两列布局，两列之间的竖线可拖拽调整宽度比例（窄容器自动堆叠为上下两行）。inspector_begin 内部恒返回 true 并打开容器；inspector_end 关闭当前未收尾的分组并闭合外容器。分组 inspector_group 会在下一个分组或 inspector_end 时自动关闭。",
			"code": 'var ok = cui_call("inspector_begin", ["props", {"width": 560, "label_width": 150}])\nif ok:\n    if cui_call("inspector_group", ["Transform", true, {"key": "grp_t"}]):\n        var p = cui_call("prop_vec", ["Position", [0, 1, 0], 3, {"key": "pos"}])\n        var s = cui_call("prop_float", ["Scale", 1.0, {"key": "scale", "min": 0.01, "max": 10.0, "step": 0.05}])\n        print(p["value"], s["value"])\n    cui_call("inspector_end", [])',
			"opts": [
				["inspector_begin args[0] (id)", "检查器唯一 id 字符串"],
				["opts.width / opts.label_width", "width 为 cui_size（默认 fill）；label_width 初始标签列宽点数（默认容器宽的 38%）"],
				["inspector_begin 返回值", "bool，恒为 true（在 ready 帧内）；已压入 push_scope 自动闭合栈"],
				["inspector_end 参数与返回", "无参数；弹出配对的 inspector 栈并调用 cui_inspector_end，返回 bool 表示是否成功配对；漏写 end 时帧末自动闭合"],
				["行 id 规则", "每行在 label 作用域内创建编辑器，同一父容器下 label（含 ## 后缀）应唯一"],
			],
		},
		"inspector_group": {
			"intro": "inspector_group 绘制一个 40px 高的折叠分组标题（chevron 图标加标题文字），点击表头或聚焦后按左右方向键可展开/收起。返回值表示“是否应当构建组内行”：收起弹簧动画尚未结束期间仍返回 true，完全收起后返回 false。open 指针为 NULL 时是非折叠的普通分节标题。组内容器由下一个分组或 inspector_end 自动关闭，切勿为它单独调用 inspector_end。",
			"code": 'cui_call("inspector_begin", ["ig_demo", {"width": 540}])\nvar show_a = cui_call("inspector_group", ["基础属性", true, {"key": "grp_a"}])\nif show_a:\n    cui_call("prop_bool", ["可见", true, {"key": "vis"}])\n# 纯分节（不可折叠）：opts.foldable = false\ncui_call("inspector_group", ["只读信息", {"foldable": false}])\ncui_call("inspector_end", [])',
			"opts": [
				["args[0] (title)", "分组标题字符串；同时作为内部 id 来源"],
				["args[1] (open)", "初始是否展开布尔值（默认 true）；若 args[1] 直接传 Dictionary 则视为 opts"],
				["opts.key", "覆盖默认状态键前缀，防止不同面板同名分组串状态"],
				["opts.foldable", "默认 true 绑定持久 open 状态；传 false 时向 C 传 NULL 指针，标题不可折叠且始终返回 true"],
				["状态键", "<opts.key 或 title>:open（bstate，点击时由 CUI 直接翻转）"],
				["返回值", "bool：true 时构建组内行；false 时跳过组内行（注意不需要配对 end）"],
			],
		},
		"prop_bool": {
			"intro": "布尔属性行在标签右侧放置开关（默认）或复选框（opts.checkbox=true），点击翻转持久布尔值并返回 changed。标签列宽来自当前 inspector（不在 inspector 内时默认 120pt）。持久状态由扩展按 key 管理，跨帧重复传入初始值不会覆盖用户已修改的结果。",
			"code": 'var r = cui_call("prop_bool", ["启用垂直同步", true, {"key": "vsync"}])\nif r["changed"]:\n    print("开关变为: ", r["value"])\ncui_call("prop_bool", ["多选框样式", false, {"key": "cb_style", "checkbox": true}])',
			"opts": [
				["args[0] (label)", "左侧标签文本（支持 ## 后缀区分同名行）"],
				["args[1] (value)", "初始布尔值，仅首次创建持久状态时生效"],
				["opts.checkbox", "true 用复选框，false/缺省用开关"],
				["opts.disabled / opts.tooltip", "禁用整行 / 悬停标签显示提示"],
				["opts.key 与状态键", "默认键为 <label>:value（bstate），可用 opts.key 覆盖前缀，用 view.get_ui_state(键) 读取"],
				["返回值", "Dictionary：{changed: bool, value: bool}（value 为调用后的最新值）"],
			],
		},
		"prop_float": {
			"intro": "浮点属性行提供可左右拖拽的 scrub 数值框：拖动数值框或左侧标签即可调整数值（按住 Shift 精细步进），点击后可直接键盘输入，方向键按 step 步进。opts.min < opts.max 时启用范围钳制并显示范围轨道线；两者不形成有效区间时视为无界。",
			"code": 'var r = cui_call("prop_float", ["粗糙度", 0.5, {"key": "roughness", "min": 0.0, "max": 1.0, "step": 0.01, "format": "%.2f"}])\nprint("粗糙度=", r["value"], " 本帧改变=", r["changed"])',
			"opts": [
				["args[0] (label) / args[1] (value)", "标签文本 / 初始浮点值（首次创建持久 fstate 后由内部维护）"],
				["opts.min / opts.max", "数值范围；仅当 max > min 时有界，否则无界"],
				["opts.step", "拖拽与方向键步长，<=0 时自动取范围 1/100（无界时 0.1）"],
				["opts.format / opts.suffix", "printf 格式串（如 \"%.2f\"，缺省按 step 推断小数位）/ 数值后的单位后缀（如 \"px\"、\"deg\"）"],
				["opts.tooltip / opts.disabled", "标签悬停提示 / 禁用行"],
				["状态键与返回值", "状态键 <opts.key 或 label>:value（fstate）；返回 {changed: bool, value: float}"],
			],
		},
		"prop_int": {
			"intro": "整数属性行基于步进拖拽框实现整数编辑，拖拽标签或数值框调整整数，内部自动把浮点 scrub 结果四舍五入并钳制到整数范围。min > max 不成立时范围退化为可精确表示的浮点整数上下限。",
			"code": 'var r = cui_call("prop_int", ["最大粒子数", 500, {"key": "max_particles", "min": 0, "max": 10000, "step": 10, "suffix": " 个"}])\nprint(r["value"])',
			"opts": [
				["args[0] (label) / args[1] (value)", "标签文本 / 初始整数值"],
				["opts.min / opts.max / opts.step", "整数范围与步长（step 会向上取整且至少为 1）"],
				["opts.format / opts.suffix", "格式串（默认 \"%.0f\"）与单位后缀"],
				["opts.tooltip / opts.disabled", "标签提示 / 禁用"],
				["状态键与返回值", "状态键 <opts.key 或 label>:value（istate）；返回 {changed: bool, value: int}"],
			],
		},
		"prop_enum": {
			"intro": "枚举属性行在右侧放置一个填满编辑器列宽的下拉选择框，items 数组中的字符串作为选项。点击展开弹出列表选择后 index 更新并返回 changed。items 支持普通 Array 或 PackedStringArray，字符串已按帧生命周期驻留，弹窗绘制期间指针安全。",
			"code": 'var modes = ["正常", "叠加", "正片叠底", "滤色"]\nvar r = cui_call("prop_enum", ["混合模式", modes, 1, {"key": "blend_mode"}])\nprint("当前选项: ", modes[r["index"]], " index=", r["index"])',
			"opts": [
				["args[0] (label) / args[1] (items)", "标签文本 / 选项字符串数组（Array 或 PackedStringArray，count 自动取数组长度）"],
				["args[2] (index)", "初始选中索引整数（若传 Dictionary 则视为 opts 且 index 默认 0）"],
				["args[3] (opts)", "选项字典：placeholder（未选时占位文字）、tooltip、disabled 等 cui_prop_opts 字段"],
				["状态键", "<opts.key 或 label>:value（istate）"],
				["返回值", "Dictionary：{changed: bool, value: int, index: int}，value 与 index 相同"],
			],
		},
		"prop_color": {
			"intro": "颜色属性行显示与上下输入框等宽的色块加 #RRGGBB 文本按钮，点击弹出完整取色器（HSV 面板与色板）。颜色值以 cui_color 保存在扩展 ext_structs 的持久对象中（地址固定），返回时转换为 Godot Color。注意该持久对象不走 get_ui_state，请从返回的 value 字段读取。",
			"code": 'var r = cui_call("prop_color", ["基础颜色", Color(0.3, 0.55, 0.95, 1.0), {"key": "base_col"}])\nif r["changed"]:\n    print("新颜色 hex: ", r["value"].to_html(false))',
			"opts": [
				["args[0] (label) / args[1] (value)", "标签文本 / 初始颜色（支持 Godot Color、#rrggbb 字符串、颜色 token 或 [r,g,b,(a)] 0..1 数组，默认白色）"],
				["opts.key / opts.disabled / opts.tooltip", "状态键前缀 / 禁用整行 / 标签提示"],
				["持久存储键", "ext_structs 中的 <opts.key 或 label>:value（cui_color）"],
				["返回值", "Dictionary：{changed: bool, value: Color, color: Color}（value 与 color 相同）"],
			],
		},
		"prop_text": {
			"intro": "文本属性行在右侧嵌入一行可编辑输入框，内部绑定扩展 tstate 分配的固定容量字符缓冲（地址永不改变）。支持占位提示 placeholder、右侧后缀 suffix 与禁用状态，返回最新 UTF-8 字符串供外部保存。",
			"code": 'var r = cui_call("prop_text", ["对象名称", "DirectionalLight3D", {"key": "obj_name", "cap": 256, "placeholder": "输入名称"}])\nif r["changed"]:\n    print("文本更新: ", r["text"])',
			"opts": [
				["args[0] (label) / args[1] (text)", "标签文本 / 初始文本（首次创建缓冲时写入）"],
				["opts.text / opts.cap", "opts.text 存在时优先作为初始文本；cap 为缓冲容量字节数（默认 4096，上限 4MB），仅首次分配生效"],
				["opts.placeholder / opts.suffix", "输入框空文本占位提示 / 输入框尾部单位或提示"],
				["opts.disabled / opts.tooltip / opts.key", "禁用 / 标签提示 / 状态键前缀覆盖"],
				["状态键与返回值", "tstate 键为 <opts.key 或 label>:text；返回 {changed: bool, text: String, value: String}（text 与 value 相同）"],
			],
		},
		"prop_vec": {
			"intro": "向量属性行把 2、3 或 4 个浮点 scrub 框紧凑并排在一行里，轴前缀 X/Y/Z/W 分别着玫瑰、绿、天蓝、紫色调色板色。底层浮点数组由 ext_make 在首次创建时按定长分配（之后绝不 resize），因此 C 指针跨帧绝对稳定。",
			"code": 'var r = cui_call("prop_vec", ["Position", [0.0, 1.5, -2.0], 3, {"key": "position", "step": 0.1}])\nprint("x=", r["value"][0], " y=", r["value"][1], " z=", r["value"][2])',
			"opts": [
				["args[0] (label) / args[1] (value)", "标签文本 / 初始分量数组（支持 Array、PackedFloat32Array/64Array、Vector2/3/4）"],
				["args[2] (components)", "分量数 1..4（缺省或传 opts 字典时按初始数组长度推断，空则默认 3）；首次创建后固定不变"],
				["args[3] (opts)", "cui_prop_opts：min、max、step、format、suffix、disabled、tooltip、key"],
				["持久存储", "ext_make 创建的定长 std::vector<float>，键 <opts.key 或 label>:value；返回最新 Array"],
				["返回值", "Dictionary：{changed: bool, value: Array, values: Array, components: int}，value 为浮点数组"],
			],
		},
		"log_view": {
			"intro": "日志视图是带完整工具栏的控制台：工具栏含 5 个级别过滤开关、搜索框（过滤并高亮匹配文本）、Follow 自动跟随最新行、Copy 复制（选中行或全部可见行）和 Clear 清空按钮。支持点击选中、Shift 范围选择以及 Ctrl+A/Ctrl+C/Esc/End 键盘操作。底层 cui_log_buffer 采用外部存储模型：扩展为每个日志 id 持有固定的行数组与字符环形缓冲，追加不 malloc，满了自动丢弃最旧行。",
			"code": 'cui_call("log_init", ["app_log", {"line_cap": 512, "text_cap": 131072}])\ncui_call("log_append", ["app_log", "info", "服务器启动完成"])\ncui_call("log_view", ["lv", "app_log", {"height": 300, "timestamps": true, "width": 540}])',
			"opts": [
				["log_init (id, opts)", "为日志 id 分配持久 LogHolder（lines + text + cui_log_buffer），在 make_shared 后调用 cui_log_init 绑定；默认 512 行 / 128KB 文本"],
				["opts.line_cap / opts.text_cap / opts.now", "首次创建的行容量与文本字节容量；now 可选初始时间戳秒数（一旦显式设置 now 即切换为手动时钟）"],
				["log_init 返回", "Dictionary：{count, first, line_cap, text_cap, total, now, created, level_count}；重复调用不重置已有缓冲（created=false）"],
				["log_view args[0] / args[1]", "视图 id / 日志缓冲 id（省略或 args[1] 传 opts 字典时日志 id 默认等于视图 id；未 init 时自动按默认容量创建）"],
				["opts.width / opts.height", "width 默认 fill；height 默认 320，负数填满父容器剩余高度"],
				["opts.timestamps / no_toolbar / size", "是否显示 HH:MM:SS.mmm 时间列（默认 false）/ 隐藏工具栏（默认 false）/ 字号（默认 12）"],
				["log_view 返回值", "bool true（C 函数返回 void）"],
			],
		},
		"log_append": {
			"intro": "向指定日志缓冲追加一行日志。level 支持整数 0..4（TRACE/DEBUG/INFO/WARN/ERROR）或字符串 \"trace\"/\"debug\"/\"info\"/\"warn\"/\"warning\"/\"error\"。封装固定使用 cui_log_append(buf, level, \"%s\", text) 写入纯文本，绝不把用户文本当格式化串展开，因此消息里的 %s、%d 等字符安全原样显示。log_appendv 因 GDScript 无法构造 C va_list 而实现为同一安全薄别名。",
			"code": 'cui_call("log_append", ["app_log", "warn", "Shader 编译耗时 %d ms"]) # %d 原样显示\nvar st = cui_call("log_appendv", ["app_log", 4, "纯文本错误 %s"])\nprint("当前行数: ", st["count"], " 累计追加: ", st["total"])',
			"opts": [
				["args[0] (id) / args[1] (level)", "日志缓冲 id / 日志级别（整数 0..4 或级别名称字符串，越界钳制到合法范围）"],
				["args[2] (text)", "日志正文纯文本；尾部换行会被去掉，其他控制字符替换为空格"],
				["args[3] (opts.now)", "可选：本条使用的 buf.now 时间戳（秒）；未传时若未进入手动时钟则自动更新为 holder 创建以来的秒数"],
				["log_appendv 说明", "签名与 log_append 完全相同，不执行可变参数 printf 格式化，仅作薄别名调用 %s 安全包装"],
				["返回值", "Dictionary 日志状态：{count, first, line_cap, text_cap, total, now, level_count, ...}（无需 ready 帧守卫，帧外也可调用）"],
			],
		},
		"log_append_text": {
			"intro": "cui_log_append_text 直接指定时间戳（单位：秒，double）与字节长度追加日志，时间列据此格式化为 HH:MM:SS.mmm。time 参数也可传 null 使用缓冲当前的 now；len 传 -1 表示到字符串终止符为止，正数则按指定字节数截断（扩展会自动钳制不超过实际 UTF-8 字节长度，防止越界读取）。",
			"code": 'cui_call("log_append_text", ["app_log", "error", 3661.25, "带指定时间戳的错误行", -1])\n# time=3661.25 秒 -> 显示 01:01:01.250；len=6 时只取前 6 字节（注意按字节截断 UTF-8 需对齐字符边界）',
			"opts": [
				["args[0] (id) / args[1] (level)", "日志缓冲 id / 日志级别（0..4 或字符串）"],
				["args[2] (time)", "时间戳秒数（double）；传 null 使用缓冲 now（并自动刷新自动时钟）；若该位置直接传字符串则视为 text 简写"],
				["args[3] (text) / args[4] (len)", "正文文本 / 追加字节数（默认 -1 表示整串，自动钳制到字符串实际字节长度）"],
				["args[5] (opts)", "可选 Dictionary，支持 now 字段在 time 为 null 时指定回退时间"],
				["返回值", "Dictionary 日志状态（count、total、level_count 等）；安全拷贝时机由 CUI 同步完成"],
			],
		},
		"log_get": {
			"intro": "log_get 按行序号 i 读取日志：0 表示当前缓冲中最旧的一行，count-1 表示最新一行（底层按环形位置换算）。C 返回的 cui_log_line* 与 text 指针只在缓冲内有效，本封装在返回前立即把 level、time、len、text 等拷贝成独立的 GDScript Dictionary 与 String，可长期持有。",
			"code": 'var st = cui_call("log_init", ["app_log"])\nfor i in range(st["count"]):\n    var line = cui_call("log_get", ["app_log", i])\n    print(line["index"], " [", line["level_name"], "] ", line["text"])',
			"opts": [
				["args[0] (id) / args[1] (index)", "日志缓冲 id / 行索引（0 为最旧行，有效区间 0 <= i < buf->count）"],
				["返回值（命中）", "Dictionary：{index, seq（全局行号）, level（0..4）, level_name（小写标签）, time（秒）, len, text（String 拷贝）, count, total}"],
				["返回值（越界）", "C 返回 NULL 时映射为 null（Variant NIL）"],
				["count 来源", "直接读取 cui_log_buffer.count 字段（无需遍历 lines）"],
			],
		},
		"log_clear": {
			"intro": "cui_log_clear 将环形缓冲的 first、count、text_end 与各 level_count 归零，但不释放或重新分配外部 lines/text 内存，也不清零累计追加行数 total。清空后原有存储立即可以复用，适合“清空控制台”按钮或新一轮编译开始前重置日志。",
			"code": 'cui_call("log_append", ["app_log", "info", "将要被清除的一行"])\nvar st = cui_call("log_clear", ["app_log"])\nprint("清空后 count=", st["count"], " total(历史累计)=", st["total"])',
			"opts": [
				["args[0] (id)", "要清空的日志缓冲 id（不存在时按默认容量自动创建空缓冲）"],
				["清空范围", "重置 first/count/text_end/level_count；保留 lines/text 容量与指针，保留 total 与 now"],
				["与 log_view 工具栏 Clear", "log_view 工具栏上的 Clear 按钮在 C 内部同样调用 cui_log_clear"],
				["返回值", "Dictionary 日志状态（清空后 count=0，total 保持历史累计值）"],
			],
		},
	}

func _ensure_seeded(view, log_id: String, n: int) -> void:
	var st = view.cui_call("log_init", [log_id, {"line_cap": 512, "text_cap": 131072}])
	var need = bool(st.get("created", false)) or (int(st["count"]) == 0 and not bool(_seeded.get(log_id, false)))
	if need:
		_seed_lines(view, log_id, n)

func _seed_lines(view, log_id: String, n: int) -> void:
	var samples := [
		[2, "Application initialized · 渲染后端 Vulkan 就绪"],
		[0, "Trace: entered main loop iteration, dt=%.4f"],
		[1, "Debug: 资源缓存命中率 cache_hit_rate=98.4%"],
		[2, "Loaded 42 textures in 18.6 ms · 纹理图集打包完成"],
		[3, "Warning: 阴影贴图分辨率超过推荐值 2048"],
		[1, "Debug: net packet seq=1042 rtt=12ms"],
		[2, "Scene `Level_01` instantiated · 场景节点数 318"],
		[4, "Error: failed to open optional config (fallback used)"],
		[0, "Trace: pool alloc bytes=4096 slot=7"],
		[2, "Audio mixer ready: 48kHz stereo · 音频驱动正常"],
		[3, "Warn: 纹理 `ui/hero_bg` 未开启 mipmap"],
		[2, "Worker pool resized to 8 threads · 线程池已扩展"],
		[1, "Debug: GC stats live=1024 freed=128"],
		[2, "Window resized to 1280x720 · 逻辑尺寸更新"],
		[4, "Error: 脚本异常已捕获 NullInstance @ player.gd:42"],
		[0, "Trace: input event key=SPACE pressed"],
		[2, "Autosave completed in 12 ms · 自动保存成功"],
		[3, "Deprecated API `get_fps` used in plugin_x"],
		[1, "Debug: 内存占用 RSS=184MB, VRAM=312MB"],
		[2, "Physics tick stable at 60Hz · 物理步长 16.67ms"],
		[3, "Warning: particle emitter count > budget (1050/1024)"],
		[2, "Nav mesh baked: 128 polygons · 导航网格烘焙完成"],
		[0, "Trace: draw calls=214, triangles=48210"],
		[1, "Debug: HTTP 200 /api/v1/status in 34ms"],
		[2, "Localization loaded `zh_CN` · 已加载 1420 条词条"],
		[4, "Error: audio stream decode failed (corrupt header)"],
		[3, "Warn: shader variant compilation took 240 ms"],
		[2, "Physics body sleeping · 刚体进入休眠"],
		[1, "Debug: joystick 0 connected (XInput)"],
		[2, "Shader cache flushed · 着色器缓存已刷新"],
		[3, "Warning: 动画混合树节点 `BlendSpace2D` 权重未归一"],
		[2, "Connection established to lobby.example.com:7777"],
		[0, "Trace: mutex lock/unlock ok id=net_send"],
		[2, "Inventory synced · 背包物品数量 57"],
		[1, "Debug: GC pause 0.42 ms"],
		[3, "Warn: audio bus `Music` 峰值接近削波 (-0.4dB)"],
		[2, "Plugin `cui_godot` initialized · 扩展插件就绪"],
		[0, "Trace: profiler begin frame scope=ui"],
		[4, "Error: texture upload failed for slot 13 (retrying)"],
		[2, "Retry succeeded · 第 2 次重试成功"],
		[1, "Debug: frame time avg=4.2ms p99=7.8ms"],
		[2, "Ready for input · 就绪，等待玩家操作"],
		[3, "Warn: 格式化字符串 %s %d 在纯文本模式下原样保留"],
		[2, "Demo log seed complete · 示例日志初始化完毕"],
		[2, "Tip: 点击工具栏 trace/debug/warn 胶囊可按级别过滤"],
		[1, "Tip: 在搜索框输入 `纹理` 或 `Error` 测试过滤与高亮"],
		[3, "Tip: 向上滚动会关闭 Follow，滚回底部或按 End 恢复"],
		[2, "Tip: 点击日志行选中，Shift+点击连选，Ctrl+C 复制"],
	]
	var base_t = float(Time.get_ticks_msec()) / 1000.0 - float(n) * 0.23
	for i in range(n):
		var s = samples[i % samples.size()]
		view.cui_call("log_append_text", [log_id, s[0], base_t + float(i) * 0.23, s[1], -1])
	_seeded[log_id] = true

func _prop_row_opts() -> Dictionary:
	return {"key": "demo_ip_tmp", "min": -100.0, "max": 100.0, "step": 0.1}

func preview(page_id: String, view) -> void:
	view.column_begin({"width": 560, "gap": 10})
	match page_id:
		"inspector":
			var b_ok = view.cui_call("inspector_begin", ["demo_ip_insp", {"width": 560, "label_width": 150}])
			var e_ok = false
			if b_ok:
				var g1 = view.cui_call("inspector_group", ["变换 Transform", true, {"key": "demo_ip_grp_t"}])
				if g1:
					var r_pos = view.cui_call("prop_vec", ["位置 Position", [0.0, 1.5, -2.0], 3, {"key": "demo_ip_pos"}])
					var r_rot = view.cui_call("prop_float", ["旋转 Yaw", 45.0, {"key": "demo_ip_yaw", "min": -180.0, "max": 180.0, "step": 1.0, "suffix": " deg"}])
					var r_vis = view.cui_call("prop_bool", ["可见 Visible", true, {"key": "demo_ip_vis"}])
					_insp_snapshot["位置"] = r_pos["value"]
					_insp_snapshot["旋转"] = "%.1f" % float(r_rot["value"])
					_insp_snapshot["可见"] = r_vis["value"]
				var g2 = view.cui_call("inspector_group", ["外观 Material", true, {"key": "demo_ip_grp_m"}])
				if g2:
					var r_col = view.cui_call("prop_color", ["基础色 Albedo", Color(0.36, 0.56, 0.95, 1.0), {"key": "demo_ip_albedo"}])
					var r_shade = view.cui_call("prop_enum", ["着色模式", ["Standard", "Unshaded", "Wireframe"], 0, {"key": "demo_ip_shade"}])
					var r_name = view.cui_call("prop_text", ["材质名称", "Mat_Floor_01", {"key": "demo_ip_matname", "cap": 128}])
					_insp_snapshot["基础色"] = "#" + (r_col["value"] as Color).to_html(false).to_upper()
					_insp_snapshot["着色"] = r_shade["index"]
					_insp_snapshot["名称"] = r_name["text"]
				e_ok = view.cui_call("inspector_end", [])
			view.muted("面板 open/end 配对完成: " + str(e_ok) + "（begin 恒开容器，end 关闭当前分组并闭合检查器）")
			view.label("实时属性快照（修改上方任意属性后此处同步更新）：")
			var lines := ""
			for k in _insp_snapshot.keys():
				lines += str(k) + " = " + str(_insp_snapshot[k]) + "\n"
			view.code(lines)
			var sk = view.get_ui_state("demo_ip_yaw:value", 0.0)
			view.secondary("get_ui_state(\"demo_ip_yaw:value\") = " + str(sk) + "（颜色与向量请读取返回 Dictionary）")
		"inspector_group":
			view.cui_call("inspector_begin", ["demo_ip_grp_insp", {"width": 560, "label_width": 140}])
			var ga = view.cui_call("inspector_group", ["默认展开的分组", true, {"key": "demo_ip_ga"}])
			if ga:
				view.cui_call("prop_float", ["组内数值 A", 10.0, {"key": "demo_ip_ga_v", "min": 0.0, "max": 50.0}])
			var gb = view.cui_call("inspector_group", ["默认收起的分组（点击标题展开）", false, {"key": "demo_ip_gb"}])
			if gb:
				view.cui_call("prop_bool", ["组内开关 B", true, {"key": "demo_ip_gb_v"}])
			var gc = view.cui_call("inspector_group", ["纯分节标题（foldable=false）", true, {"key": "demo_ip_gc", "foldable": false}])
			if gc:
				view.muted("此分组传 NULL open 指针：无 chevron，标题始终展开且返回 true。")
			view.cui_call("inspector_end", [])
			view.secondary("分组 A 展开状态 = " + str(view.get_ui_state("demo_ip_ga:open", true)) +
				" · 分组 B 展开状态 = " + str(view.get_ui_state("demo_ip_gb:open", true)))
		"prop_bool":
			view.label("布尔属性行（不在 inspector 内也可直接使用，标签列默认 120pt）：")
			var r1 = view.cui_call("prop_bool", ["启用抗锯齿 MSAA##demo_ip_pb1", true, {"key": "demo_ip_pb1"}])
			var r2 = view.cui_call("prop_bool", ["软阴影（checkbox 模式）##demo_ip_pb2", false, {"key": "demo_ip_pb2", "checkbox": true}])
			var r3 = view.cui_call("prop_bool", ["锁定变换（禁用态）##demo_ip_pb3", true, {"key": "demo_ip_pb3", "disabled": true, "tooltip": "禁用状态下不可点击"}])
			view.code("MSAA = " + str(r1["value"]) + " (changed=" + str(r1["changed"]) + ")\n" +
				"软阴影 = " + str(r2["value"]) + "\n" +
				"锁定变换 = " + str(r3["value"]) + "\n" +
				"get_ui_state(\"demo_ip_pb2:value\") = " + str(view.get_ui_state("demo_ip_pb2:value", false)))
		"prop_float":
			view.label("浮点 scrub 属性行：拖拽数值或标签左右滑动，Shift 微调，点击输入数字。")
			var a = view.cui_call("prop_float", ["粗糙度 Roughness##demo_ip_pf1", 0.42, {"key": "demo_ip_pf1", "min": 0.0, "max": 1.0, "step": 0.01, "format": "%.2f"}])
			var b = view.cui_call("prop_float", ["曝光 Exposure##demo_ip_pf2", 0.0, {"key": "demo_ip_pf2", "min": -5.0, "max": 5.0, "step": 0.1, "suffix": " EV"}])
			var c = view.cui_call("prop_float", ["无界偏移 Offset##demo_ip_pf3", 12.5, {"key": "demo_ip_pf3", "tooltip": "未设置 min/max，数值无界"}])
			var d = view.cui_call("prop_float", ["只读百分比##demo_ip_pf4", 66.6, {"key": "demo_ip_pf4", "min": 0.0, "max": 100.0, "suffix": "%", "disabled": true}])
			view.secondary("Roughness = " + ("%.2f" % float(a["value"])) + " · Exposure = " + ("%.1f" % float(b["value"])) +
				" EV · Offset = " + ("%.2f" % float(c["value"])) + " · 禁用值 = " + ("%.1f" % float(d["value"])))
		"prop_int":
			view.label("整数属性行：自动四舍五入与整数边界钳制。")
			var r1 = view.cui_call("prop_int", ["渲染采样数##demo_ip_pi1", 32, {"key": "demo_ip_pi1", "min": 1, "max": 256, "step": 1}])
			var r2 = view.cui_call("prop_int", ["最大生命值##demo_ip_pi2", 150, {"key": "demo_ip_pi2", "min": 0, "max": 999, "step": 5, "suffix": " HP"}])
			var r3 = view.cui_call("prop_int", ["无界计数##demo_ip_pi3", -7, {"key": "demo_ip_pi3", "disabled": false}])
			view.code("采样数 = %d (changed=%s)\n生命值 = %d HP\n无界整数 = %d" % [int(r1["value"]), str(r1["changed"]), int(r2["value"]), int(r3["value"])])
		"prop_enum":
			view.label("枚举下拉属性行（items 自动合并数组长度）：")
			var modes := ["正常 Normal", "叠加 Overlay", "正片叠底 Multiply", "滤色 Screen", "颜色减淡 Color Dodge"]
			var r1 = view.cui_call("prop_enum", ["混合模式##demo_ip_pe1", modes, 1, {"key": "demo_ip_pe1"}])
			var filters := ["Nearest", "Linear", "Anisotropic", "Cubic"]
			var r2 = view.cui_call("prop_enum", ["纹理过滤##demo_ip_pe2", PackedStringArray(filters), 1, {"key": "demo_ip_pe2", "placeholder": "选择过滤方式"}])
			var r3 = view.cui_call("prop_enum", ["禁用枚举##demo_ip_pe3", ["A", "B", "C"], 2, {"key": "demo_ip_pe3", "disabled": true}])
			view.code("混合模式 = [%d] %s (changed=%s)\n纹理过滤 = %s\n禁用枚举索引 = %d" % [
				int(r1["index"]), modes[int(r1["index"])], str(r1["changed"]), filters[int(r2["index"])], int(r3["index"])])
		"prop_color":
			view.label("颜色属性行：点击色块按钮展开取色器。")
			var c1 = view.cui_call("prop_color", ["主题强调色##demo_ip_pc1", Color(0.45, 0.3, 0.95, 1.0), {"key": "demo_ip_pc1"}])
			var c2 = view.cui_call("prop_color", ["警示高光色##demo_ip_pc2", "#ff7a45", {"key": "demo_ip_pc2"}])
			var c3 = view.cui_call("prop_color", ["禁用颜色##demo_ip_pc3", [0.2, 0.8, 0.5, 1.0], {"key": "demo_ip_pc3", "disabled": true}])
			var col1: Color = c1["value"]
			var col2: Color = c2["value"]
			view.row_begin({"width": 540, "gap": 12, "align": "center"})
			view.badge("#" + col1.to_html(false).to_upper(), {"tone": "accent"})
			view.badge("#" + col2.to_html(false).to_upper(), {"tone": "warning"})
			view.secondary("changed: " + str(c1["changed"]) + " / " + str(c2["changed"]))
			view.row_end()
		"prop_text":
			view.label("文本属性行：tstate 固定容量缓冲，编辑结果实时回传。")
			var t1 = view.cui_call("prop_text", ["节点名称##demo_ip_pt1", "PlayerCharacter", {"key": "demo_ip_pt1", "cap": 256, "placeholder": "输入节点名称"}])
			var t2 = view.cui_call("prop_text", ["自定义标签##demo_ip_pt2", "hero", {"key": "demo_ip_pt2", "suffix": "tag", "placeholder": "tag", "cap": 64}])
			var t3 = view.cui_call("prop_text", ["只读路径##demo_ip_pt3", "res://scenes/player.tscn", {"key": "demo_ip_pt3", "disabled": true}])
			view.code("name = \"" + str(t1["text"]) + "\" (changed=" + str(t1["changed"]) + ")\n" +
				"tag = \"" + str(t2["value"]) + "\"\npath = \"" + str(t3["text"]) + "\"")
		"prop_vec":
			view.label("向量属性行：X/Y/Z/W 轴字母自带主题色调。")
			var v3 = view.cui_call("prop_vec", ["世界坐标 Position##demo_ip_pv3", [0.0, 1.25, -3.5], 3, {"key": "demo_ip_pv3", "step": 0.05, "min": -50.0, "max": 50.0}])
			var v2 = view.cui_call("prop_vec", ["UV 偏移##demo_ip_pv2", [0.0, 0.0], 2, {"key": "demo_ip_pv2", "format": "%.2f"}])
			var v4 = view.cui_call("prop_vec", ["裁剪矩形##demo_ip_pv4", [0.0, 0.0, 320.0, 180.0], 4, {"key": "demo_ip_pv4", "step": 1.0, "min": 0.0, "max": 1920.0}])
			var a: Array = v3["value"]
			var b: Array = v2["value"]
			var c: Array = v4["value"]
			view.code("Position = [%.2f, %.2f, %.2f] (components=%d)\nUV = [%.2f, %.2f]\nRect = [%.1f, %.1f, %.1f, %.1f]" % [
				float(a[0]), float(a[1]), float(a[2]), int(v3["components"]),
				float(b[0]), float(b[1]), float(c[0]), float(c[1]), float(c[2]), float(c[3])])
		"log_view":
			_ensure_seeded(view, LOG_MAIN, 48)
			view.row_begin({"width": 540, "gap": 8, "align": "center"})
			if view.button("追加一条日志###demo_ip_lv_add", {"variant": "secondary"}):
				_append_serial += 1
				var lv = _append_serial % 5
				var now_s = float(Time.get_ticks_msec()) / 1000.0
				view.cui_call("log_append", [LOG_MAIN, lv, "手动追加日志 #" + str(_append_serial) + " · 点击时刻测试（含 %s 字面量）", {"now": now_s}])
			if view.button("追加 5 条###demo_ip_lv_add5", {"variant": "outline"}):
				for i in range(5):
					_append_serial += 1
					view.cui_call("log_append_text", [LOG_MAIN, _append_serial % 5, float(Time.get_ticks_msec()) / 1000.0, "批量日志 #%d" % _append_serial, -1])
			if view.button("清空日志###demo_ip_lv_clr", {"variant": "danger"}):
				view.cui_call("log_clear", [LOG_MAIN])
			if view.button("恢复示例日志###demo_ip_lv_reset", {"variant": "ghost"}):
				view.cui_call("log_clear", [LOG_MAIN])
				_seed_lines(view, LOG_MAIN, 48)
			view.row_end()
			view.cui_call("log_view", ["demo_ip_logv_main", LOG_MAIN, {"width": 540, "height": 290, "timestamps": true}])
			var st = view.cui_call("log_init", [LOG_MAIN])
			view.muted("count=" + str(st["count"]) + " / line_cap=" + str(st["line_cap"]) +
				" · total(累计追加)=" + str(st["total"]) + " · 各级计数 " + str(st["level_count"]))
		"log_append":
			var aid = "demo_ip_log_append"
			_ensure_seeded(view, aid, 12)
			view.label("点击下方按钮按级别追加纯文本；消息里的 %s 不会被格式化：")
			view.row_begin({"width": 540, "gap": 6, "wrap": true})
			var levels := ["trace", "debug", "info", "warn", "error"]
			for i in range(5):
				if view.button("+" + levels[i].to_upper() + "###demo_ip_la_btn_" + str(i), {"variant": "secondary", "size": "sm"}):
					_append_serial += 1
					var now_s = float(Time.get_ticks_msec()) / 1000.0
					view.cui_call("log_append", [aid, levels[i], "Level " + levels[i] + " 测试消息 #" + str(_append_serial) + " · 100% 完成", {"now": now_s}])
			if view.button("log_appendv 别名###demo_ip_lav_btn", {"variant": "outline", "size": "sm"}):
				view.cui_call("log_appendv", [aid, "info", "来自 log_appendv：%d 与 %s 原样输出"])
			view.row_end()
			view.cui_call("log_view", ["demo_ip_logv_append", aid, {"width": 540, "height": 220, "timestamps": true}])
			var last_idx = int(view.cui_call("log_init", [aid])["count"]) - 1
			if last_idx >= 0:
				var line = view.cui_call("log_get", [aid, last_idx])
				view.secondary("最新一行 level=" + str(line["level_name"]) + " 内容: " + str(line["text"]))
		"log_append_text":
			var tid = "demo_ip_log_atext"
			_ensure_seeded(view, tid, 10)
			var t_r = view.cui_call("prop_float", ["自定义时间戳(秒)", 65.5, {"key": "demo_ip_lat_t", "min": 0.0, "max": 3600.0, "step": 0.25, "format": "%.2f"}])
			var m_r = view.cui_call("prop_text", ["消息文本", "来自 log_append_text 的自定义时间消息", {"key": "demo_ip_lat_msg", "cap": 256}])
			var l_r = view.cui_call("prop_int", ["截取字节数 len(-1整串)", -1, {"key": "demo_ip_lat_len", "min": -1, "max": 128, "step": 1}])
			view.row_begin({"width": 540, "gap": 8, "align": "center"})
			if view.button("按指定 time 追加###demo_ip_lat_btn", {"variant": "primary"}):
				var r = view.cui_call("log_append_text", [tid, "info", float(t_r["value"]), str(m_r["text"]), int(l_r["value"])])
				_append_serial = int(r["count"])
			var ts = float(t_r["value"])
			var hh = int(ts / 3600.0) % 24
			var mm = int(ts / 60.0) % 60
			var ss = ts - float(int(ts / 60.0)) * 60.0
			view.muted("time=%.2fs -> %02d:%02d:%05.2f 时间格式" % [ts, hh, mm, ss])
			view.row_end()
			view.cui_call("log_view", ["demo_ip_logv_atext", tid, {"width": 540, "height": 210, "timestamps": true, "no_toolbar": true}])
			view.muted("已开启 timestamps=true 与 no_toolbar=true，可对比上方指定秒数的 HH:MM:SS.mmm 显示。")
		"log_get":
			var gid = "demo_ip_log_get"
			_ensure_seeded(view, gid, 18)
			view.row_begin({"width": 540, "gap": 10, "align": "center"})
			if view.button("再追加 3 条###demo_ip_lg_add", {"variant": "secondary"}):
				for i in range(3):
					_append_serial += 1
					view.cui_call("log_append", [gid, _append_serial % 5, "log_get 演示追加 #%d" % _append_serial, {"now": float(Time.get_ticks_msec()) / 1000.0}])
			view.row_end()
			var i_r = view.cui_call("prop_int", ["读取行索引 i（0=最旧）", 0, {"key": "demo_ip_lg_idx", "min": -1, "max": 30, "step": 1}])
			var item = view.cui_call("log_get", [gid, int(i_r["value"])])
			if item == null:
				view.badge("越界：log_get 返回 null（C 侧为 NULL）", {"tone": "danger"})
			else:
				view.code("index=%d  seq=%d  level=%s(%d)  time=%.3f  len=%d\ntext: %s\ncount=%d  total=%d" % [
					int(item["index"]), int(item["seq"]), str(item["level_name"]), int(item["level"]), float(item["time"]), int(item["len"]), str(item["text"]), int(item["count"]), int(item["total"])])
			var st = view.cui_call("log_init", [gid])
			var dump := "当前缓冲全部行（i = 0 .. count-1）：\n"
			for i in range(mini(int(st["count"]), 24)):
				var ln = view.cui_call("log_get", [gid, i])
				dump += "%02d [%-5s] %s\n" % [i, str(ln["level_name"]).to_upper(), str(ln["text"])]
			view.code(dump)
		"log_clear":
			var cid = "demo_ip_log_clear"
			_ensure_seeded(view, cid, 20)
			view.row_begin({"width": 540, "gap": 10, "align": "center"})
			if view.button("追加 5 条日志###demo_ip_lc_add", {"variant": "secondary"}):
				for i in range(5):
					_append_serial += 1
					view.cui_call("log_append", [cid, _append_serial % 5, "清空前新增日志 #%d" % _append_serial, {"now": float(Time.get_ticks_msec()) / 1000.0}])
			if view.button("cui_log_clear 清空###demo_ip_lc_clr", {"variant": "danger"}):
				view.cui_call("log_clear", [cid])
			view.row_end()
			var st = view.cui_call("log_init", [cid])
			view.badge("count = " + str(st["count"]), {"tone": "accent"})
			view.badge("total（历史累计追加，不清零） = " + str(st["total"]), {"tone": "neutral"})
			view.cui_call("log_view", ["demo_ip_logv_clear", cid, {"width": 540, "height": 220, "timestamps": true}])
	view.column_end()
