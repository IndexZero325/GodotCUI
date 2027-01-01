extends RefCounted

func category_name() -> String:
	return "开发者工具"

func items() -> Array:
	return [
		{"id": "api_explorer", "cat": "开发者工具", "title": "API 端点浏览器 api_explorer", "method": "api_explorer", "brief": "按标签分组的 REST 接口目录与参数详情", "methods": ["api_explorer"]},
		{"id": "blame", "cat": "开发者工具", "title": "Git Blame 溯源 blame", "method": "blame", "brief": "代码行级提交归属与提交块悬停信息", "methods": ["blame"]},
		{"id": "commit_graph", "cat": "开发者工具", "title": "提交分支图 commit_graph", "method": "commit_graph", "brief": "分支泳道、合并线与提交列表", "methods": ["commit_graph"]},
		{"id": "event_track", "cat": "开发者工具", "title": "时间点轨道 event_track", "method": "event_track", "brief": "可增删拖拽的时间标记点轨道", "methods": ["event_track"]},
		{"id": "feature_flags", "cat": "开发者工具", "title": "特性开关矩阵 feature_flags", "method": "feature_flags", "brief": "多环境开关、灰度比例与过滤", "methods": ["feature_flags"]},
		{"id": "format_bar", "cat": "开发者工具", "title": "文本格式工具条 format_bar", "method": "format_bar", "brief": "颜色、粗体、样式、对齐与列表浮动条", "methods": ["format_bar"]},
		{"id": "graph_view", "cat": "开发者工具", "title": "依赖关系图 graph_view", "method": "graph_view", "brief": "自动分层节点与带标签连线", "methods": ["graph_view"]},
		{"id": "keymap", "cat": "开发者工具", "title": "键盘快捷键图 keymap", "method": "keymap", "brief": "可视化键盘按键绑定与冲突检测", "methods": ["keymap"]},
		{"id": "pipeline", "cat": "开发者工具", "title": "CI 流水线 pipeline", "method": "pipeline", "brief": "阶段与作业状态、耗时及选中联动", "methods": ["pipeline"]},
		{"id": "problems", "cat": "开发者工具", "title": "问题诊断列表 problems", "method": "problems", "brief": "编译器/静态检查诊断分组与严重级过滤", "methods": ["problems"]},
		{"id": "query_builder", "cat": "开发者工具", "title": "可视化查询构造 query_builder", "method": "query_builder", "brief": "嵌套条件组规则编辑及文本/匹配计算", "methods": ["query_builder", "query_match", "query_text", "query_op_name"]},
		{"id": "regex_tester", "cat": "开发者工具", "title": "正则测试器 regex_tester", "method": "regex_tester", "brief": "正则匹配高亮计数与纯函数 regex_search", "methods": ["regex_tester", "regex_search"]},
		{"id": "request_bar", "cat": "开发者工具", "title": "HTTP 请求栏 request_bar", "method": "request_bar", "brief": "请求方法、URL 输入与发送/取消按钮", "methods": ["request_bar"]},
		{"id": "response_status", "cat": "开发者工具", "title": "响应状态行 response_status", "method": "response_status", "brief": "状态码徽章、耗时与传输大小一行摘要", "methods": ["response_status"]},
		{"id": "response_actions", "cat": "开发者工具", "title": "回答操作条 response_actions", "method": "response_actions", "brief": "复制、重新生成、点赞点踩与分享", "methods": ["response_actions"]},
		{"id": "schedule_picker", "cat": "开发者工具", "title": "定时计划选择 schedule_picker", "method": "schedule_picker", "brief": "Cron 可视化编辑、下次执行预览", "methods": ["schedule_picker"]},
		{"id": "stack_trace", "cat": "开发者工具", "title": "堆栈跟踪 stack_trace", "method": "stack_trace", "brief": "异常堆栈帧、内嵌源码与库帧折叠", "methods": ["stack_trace"]},
		{"id": "test_explorer", "cat": "开发者工具", "title": "测试资源管理器 test_explorer", "method": "test_explorer", "brief": "测试套件树、运行结果统计与运行按钮", "methods": ["test_explorer"]},
		{"id": "trace_view", "cat": "开发者工具", "title": "性能追踪视图 trace_view", "method": "trace_view", "brief": "多泳道 span 时间轴、依赖连线与标记", "methods": ["trace_view", "trace_sort", "trace_span_rect"]},
		{"id": "cron_tools", "cat": "开发者工具", "title": "Cron 描述与下次运行 cron_describe", "method": "cron_describe", "brief": "Cron 自然语言描述与下次触发时间计算", "methods": ["cron_describe", "cron_next"]},
		{"id": "url_tools", "cat": "开发者工具", "title": "URL 参数工具 url_params", "method": "url_params", "brief": "URL 查询参数解析与重新编码拼装", "methods": ["url_params", "url_set_params"]},
	]

func docs() -> Dictionary:
	var d = _docs_part1()
	var d2 = _docs_part2()
	for k in d2.keys():
		d[k] = d2[k]
	return d

func _docs_part1() -> Dictionary:
	return {
		"api_explorer": {
			"intro": "API 浏览器 api_explorer 将 REST 接口按 tag 分组展示，提供搜索过滤、方法颜色徽章、弃用标记以及展开后的参数列表（位置、类型、必填星号与说明）。选中下标默认由组件内部维护，也可通过 opts.selected 指定初始值并由封装层持久保存。点击 Try it 按钮会在结果中返回 try_it 下标。",
			"code": """var eps = [
    {"method": "GET", "path": "/users/{id}", "summary": "获取单个用户资料", "tag": "Users", "params": [
        {"name": "id", "in": "path", "type": "string", "required": true, "description": "用户唯一 ID"}
    ]},
    {"method": "POST", "path": "/users", "summary": "创建新用户", "tag": "Users", "params": [
        {"name": "email", "in": "body", "type": "string", "required": true}
    ]},
    {"method": "GET", "path": "/health", "summary": "健康检查（旧版）", "tag": "System", "deprecated": true}
]
var r = cui_call("api_explorer", ["api1", eps, {"width": 560, "selected": 0}])
print(r.selected, r.try_it)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (endpoints)", "接口数组 [{method, path, summary?, tag?, deprecated?, params?}]；params 元素为 {name, in: \"path\"/\"query\"/\"header\"/\"body\", type, required?, description?}"],
				["opts.width", "宽度 cui_size（数值、\"fill\" 等），默认 fill"],
				["opts.height", "高度点数：0 自动适应内容（默认），负值 fill，正数固定像素"],
				["opts.selected", "初始选中接口下标（默认 -1 表示未选中），状态保存在 C++ `<id>:selected`"],
				["返回值", "Dictionary：{selected: 当前选中下标或 -1, try_it: 本帧点击 Try it 的接口下标或 -1}"],
			],
		},
		"blame": {
			"intro": "blame 为一段代码逐行绘制版本归属侧栏，相邻属于同一提交的行合并为一个块，显示作者、提交短哈希与时间年龄。支持代码语法高亮（opts.lang），悬停块显示提交摘要，点击侧栏块返回对应 commit 下标。行数组 lines 与提交下标数组 line_commit 一一对应。",
			"code": """var lines = ["int add(int a, int b) {", "    return a + b;", "}"]
var line_commit = [0, 1, 0]
var commits = [
    {"hash": "a1b2c3d4", "author": "Lin", "summary": "initial implementation", "time": 1735000000},
    {"hash": "e5f60718", "author": "Chen", "summary": "fix overflow check", "time": 1735400000}
]
var r = cui_call("blame", ["bl1", lines, line_commit, commits, {"width": 560, "lang": "c", "now": 1735689600}])
print(r.clicked, r.hovered)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (lines)", "源代码行字符串数组（也支持 PackedStringArray）"],
				["args[2] (line_commit)", "与 lines 等长的整数数组，每行对应 commits 中的下标；缺省元素补 0"],
				["args[3] (commits)", "提交数组 [{hash, author, summary, time}]，time 为 Unix 秒时间戳"],
				["opts.width / opts.height", "宽度 cui_size 与高度点数（默认 360，负值 fill）"],
				["opts.lang", "语法高亮语言，如 \"c\"、\"cpp\"、\"python\"、\"js\"，不传则纯文本"],
				["opts.now / opts.first_line", "计算年龄的基准 Unix 秒（0 用系统时钟）；首行行号（默认 1）"],
				["返回值", "Dictionary：{clicked: 本帧点击的 commit 下标或 -1, hovered: 悬停的 commit 下标或 -1}"],
			],
		},
		"commit_graph": {
			"intro": "commit_graph 绘制版本历史分支图：左侧为彩色分支泳道与连线，右侧列出提交说明、作者、时间以及 refs 标签（如 main、tag）。commits 按从新到旧的顺序传入，parent 指定父提交在该数组中的行下标（最多 2 个父行，可表现合并节点）。支持点击、双击/Enter 激活与键盘上下选择。",
			"code": """var commits = [
    {"hash": "111aaa", "message": "release: v1.3", "author": "Lin", "date": "1h ago", "refs": "main, tag: v1.3", "parent": [1]},
    {"hash": "222bbb", "message": "merge feature/login", "author": "Chen", "date": "3h ago", "refs": "", "parent": [3, 2]},
    {"hash": "333ccc", "message": "main work", "author": "Lin", "date": "4h ago", "parent": [4]},
    {"hash": "444ddd", "message": "feat: oauth login", "author": "Wang", "date": "5h ago", "parent": [4]},
    {"hash": "555eee", "message": "chore: init repo", "author": "Lin", "date": "2d ago", "parent": []}
]
var r = cui_call("commit_graph", ["cg1", commits, {"width": 560, "height": 230}])
print(r.clicked, r.activated, r.selected)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (commits)", "提交数组 [{hash, message, author?, date?, refs?, parent?: [p0, p1]}]；parent 为父提交行下标，省略或 -1 表示无"],
				["opts.width / opts.height", "宽度 cui_size 与高度点数（默认 320，负值 fill）"],
				["opts.selected", "初始选中行下标（默认 -1），封装层按 `<id>:selected` 持久保存"],
				["返回值", "Dictionary：{clicked: 单击行或 -1, activated: 双击/Enter 行或 -1, hovered: 悬停行或 -1, selected: 当前选中行}"]
			],
		},
		"event_track": {
			"intro": "event_track 在一条时间轴上绘制一组时间点圆点，适合标注事件、部署、异常发生时刻。用户可点击空白处添加点（受 no_add 控制）、拖动移动点、双击或按 Delete 移除点（受 no_remove 控制）。时间点数组由封装层按 id 在 C++ 侧跨帧持久保存，返回值 times 与 count 反映最新结果。",
			"code": """var r = cui_call("event_track", ["et1", [8, 15, 23, 41, 67, 88], 64, 0, 120, {"width": 560, "step": 1, "format": "%.0f"}])
if r.changed:
    print("times=", r.times, "added=", r.added, "removed=", r.removed)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串；时间缓冲保存在 C++ 内部，同一 id 跨帧共享"],
				["args[1] (times)", "初始时间数值数组（仅首次创建时读取，除非 opts.reset=true）"],
				["args[2] (capacity)", "最多可容纳的时间点数量（默认 64，不小于初始数量）"],
				["args[3] / args[4] (min, max)", "轨道数值范围 min 与 max"],
				["opts.width / opts.step", "宽度 cui_size 与吸附步长（0 不吸附，默认 0）"],
				["opts.units / opts.format / opts.label_step", "刻度单位 \"number\" 或 \"hours\"（0/1）、标签格式（默认 \"%.0f\"）与标签间距（0 自动）"],
				["opts.no_add / no_remove / no_axis", "禁止添加、禁止删除、隐藏底部刻度轴"],
				["opts.selected / opts.reset", "初始选中点下标（状态键 `<id>:selected`）；reset=true 时按 args[1] 重建缓冲"],
				["返回值", "Dictionary：{changed, added, removed, selected, dragging, count, times: 当前全部时间值数组}"],
			],
		},
		"feature_flags": {
			"intro": "feature_flags 以表格形式管理一组特性开关在多个部署环境（如 dev、staging、prod）中的开启状态。每个环境一列开关，开启后可通过弹出面板调整灰度发布百分比 rollout；顶部输入框按 key 或 description 过滤。开关与比例数据在封装层持久保存并原地更新。",
			"code": """var flags = [
    {"key": "new_checkout", "description": "新版结账流程", "on": [true, true, false], "rollout": [100, 50, 0]},
    {"key": "dark_mode_v2", "description": "新版深色主题", "on": true, "rollout": 25},
    {"key": "ai_autofill", "description": "AI 自动填充表单", "on": [false, true, true], "rollout": [0, 100, 100]}
]
var r = cui_call("feature_flags", ["ff1", flags, ["开发", "预发", "生产"], {"width": 560}])
print(r.flag, r.env, r.states)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (flags)", "开关数组 [{key, description, on: bool 或 bool 数组, rollout: int 或 int 数组(0..100)}]；修改在 C++ 侧持久化"],
				["args[2] (envs)", "环境名称字符串数组，顺序对应 on/rollout 下标，最多 8 个"],
				["opts.width / opts.height", "宽度 cui_size 与高度点数（0 自动适应）"],
				["opts.reset", "为 true 时用 args[1] 重置所有开关和 rollout 状态"],
				["返回值", "Dictionary：{flag: 本帧变更的开关下标或 -1, env: 变更的环境列或 -1, states: 全部开关当前 {key, on, rollout} 快照数组}"],
			],
		},
		"format_bar": {
			"intro": "format_bar 是一条富文本选区格式浮动样式工具条（悬浮药丸外观、行内布局），包含文字颜色网格、粗体、下划线、链接、文字样式菜单（Header/Title/Subtitle/Normal 或自定义 styles）、字号读数、对齐与列表弹出选择、删除确认以及更多菜单按钮。格式结构体在封装层内持久持有并被原地修改，flags 按位报告本帧动作。",
			"code": """var r = cui_call("format_bar", ["fmt1", {"style": 3, "size": 16, "footer_keys": ""}])
if r.changed:
    print("新格式: ", r.format)
if r.link_clicked:
    print("点击了链接按钮")""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (opts)", "选项 Dictionary（无单独 format 参数，格式状态内部持久持有）"],
				["opts.format / style / size / bold", "首次创建时的初始格式（{color, bold, underline, link, style, size, align, list}）或顶层 style/size/bold 快捷键；默认 style=0, size=44"],
				["opts.styles", "自定义样式数组 [{name, size, preview_size?, font?}]；不传用内置 4 种样式"],
				["opts.colors", "颜色 tone 数组（如 [\"neutral\", \"rose\", \"danger\", \"accent\"]）；不传用内置 8 色"],
				["opts.footer / footer_keys / delete_question", "样式菜单底部说明文字、右侧快捷键提示（\"\" 隐藏）、删除确认问题"],
				["opts.no_delete / opts.no_more / opts.reset_format", "隐藏删除按钮、隐藏 \"...\" 按钮；reset_format=true 用初始 opts 重建格式状态"],
				["返回值", "Dictionary：{flags: int 位掩码(CUI_FORMAT_CHANGED=1, LINK=2, DELETE=4, MORE=8), changed, link_clicked, delete_confirmed, more_clicked, format: {color, bold, underline, link, style, size, align, list}}"],
			],
		},
		"graph_view": {
			"intro": "graph_view 绘制自动分层的依赖关系图（如模块依赖、任务 DAG），节点带标题、可选副标题 detail 与主题色调 tone，连线支持箭头、中点标签、实线/虚线/点线样式及粗细倍数。默认从左向右分层，top_down=true 改为从上到下；支持拖拽平移、缩放、点击与双击选择。",
			"code": """var nodes = [
    {"label": "API Gateway", "detail": "entry", "tone": "accent"},
    {"label": "Auth Service", "detail": "go", "tone": "info"},
    {"label": "Billing Service", "detail": "rust", "tone": "warning"},
    {"label": "Postgres", "detail": "db", "tone": "success"}
]
var edges = [
    {"from": 0, "to": 1, "label": "auth"},
    {"from": 0, "to": 2, "label": "pay", "style": "dashed"},
    {"from": 1, "to": 3, "tone": "neutral"},
    {"from": 2, "to": 3, "style": "dotted", "weight": 2}
]
var r = cui_call("graph_view", ["gv1", nodes, edges, {"width": 560, "height": 280}])
print(r.clicked, r.selected)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (nodes)", "节点数组 [{label, detail?, tone?}]，tone 支持主题色调名或 0..8 整数"],
				["args[2] (edges)", "连线数组 [{from, to, weight?, label?, style?, tone?}]；weight 为线宽倍数(0 视为 1)，style 为 \"solid\"/\"dashed\"/\"dotted\""],
				["opts.width / opts.height", "宽度 cui_size 与高度点数（默认 360）"],
				["opts.top_down", "为 true 时图层从上到下堆叠，默认 false 从左到右"],
				["opts.selected / opts.plain", "初始选中节点下标（持久键 `<id>:selected`）；plain=true 去掉外框背景与边框"],
				["返回值", "Dictionary：{clicked: 单击节点或 -1, activated: 双击/Enter 节点或 -1, hovered: 悬停节点或 -1, selected: 当前选中节点}"]
			],
		},
		"keymap": {
			"intro": "keymap 绘制一块交互式键盘，将快捷键绑定显示在对应按键帽上，顶部有修饰键（Shift/Ctrl/Alt/Super）切换按钮和分类图例。点击修饰键或按下实体键盘修饰键可切换显示的修饰键组合；绑定中出现重复组合会累计到 conflicts。返回的 clicked 为按键枚举值（CUI_KEY_*）。",
			"code": """var bindings = [
    {"key": "s", "mods": "ctrl", "action": "保存文件", "category": 0},
    {"key": "k", "mods": "ctrl+shift", "action": "打开命令面板", "category": 1},
    {"key": "p", "mods": "ctrl", "action": "快速打开文件", "category": 1},
    {"key": "b", "mods": "ctrl", "action": "切换侧边栏", "category": 2}
]
var r = cui_call("keymap", ["km1", bindings, {"width": 560, "categories": ["文件", "编辑", "视图"], "mods": "ctrl"}])
print("clicked key=", r.clicked, "conflicts=", r.conflicts)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (bindings)", "绑定数组 [{combo?: {mods, key}, key, mods, action, category?}]：key 可传 CUI_KEY_* 整数或 \"s\"/\"f5\"/\"enter\"/\"tab\"/\"space\" 等名称；mods 可传位掩码整数(Shift=1,Ctrl=2,Alt=4,Super=8)或 \"ctrl+shift\" 字符串/数组"],
				["opts.width", "键盘整体宽度 cui_size，默认 fill"],
				["opts.categories", "分类名称字符串数组，对应 binding.category 下标"],
				["opts.mods", "初始修饰键位掩码或字符串（如 \"ctrl\"、\"ctrl+shift\"），后续点击状态持久保存在 `<id>:mods`"],
				["opts.no_function_row", "为 true 时隐藏顶部 F1-F12 功能键行"],
				["返回值", "Dictionary：{clicked: 本帧点击的按键 CUI_KEY_* 整数（未点击为 0 CUI_KEY_NONE）, conflicts: 重复绑定组合的数量}"],
			],
		},
		"pipeline": {
			"intro": "pipeline 展示 CI/CD 流水线各阶段（stage）与其中作业（job）的执行状态：通过、失败、运行中、跳过、取消、待运行，并显示耗时与总耗时。横向排列各阶段列，窄面板自动转为纵向。点击作业卡片会更新 selected 并返回 clicked 下标；allow_failure=true 的失败作业不会拖垮阶段状态。",
			"code": """var stages = ["构建", "测试", "部署"]
var jobs = [
    {"name": "compile-linux", "stage": 0, "status": "passed", "duration": 42.5},
    {"name": "compile-win", "stage": 0, "status": "passed", "duration": 55.1},
    {"name": "unit-test", "stage": 1, "status": "failed", "duration": 18.3},
    {"name": "lint", "stage": 1, "status": "skipped", "duration": 0, "allow_failure": true},
    {"name": "deploy-prod", "stage": 2, "status": "pending", "duration": -1}
]
var r = cui_call("pipeline", ["pl1", stages, jobs, {"width": 560}])
print(r.clicked, r.selected)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (stages)", "阶段名称字符串数组（也支持 PackedStringArray）"],
				["args[2] (jobs)", "作业数组 [{name, stage: 阶段下标, status, duration, allow_failure?}]；status 为 \"pending\"/\"running\"/\"passed\"/\"failed\"/\"skipped\"/\"canceled\" 或 0..5，duration 秒（负值表示未运行）"],
				["opts.width", "整体宽度 cui_size（默认 fill）"],
				["opts.selected", "初始选中作业下标（默认 -1），持久保存在 `<id>:selected` 并在点击时更新"],
				["返回值", "Dictionary：{clicked: 本帧点击/Enter/Space 选中的作业下标或 -1, hovered: 悬停作业下标或 -1, selected: 当前选中作业下标}"],
			],
		},
		"problems": {
			"intro": "problems 是代码编辑器风格的诊断问题面板，将编译错误或警告按文件分组并带缩进树形行，显示严重级图标、消息、行列号和规则来源代码。顶部工具栏可按 Error/Warning/Info/Hint 切换过滤并用文本搜索消息。支持虚拟列表滚动、键盘选择、Enter/双击激活。",
			"code": """var diags = [
    {"severity": "error", "message": "use of undeclared identifier 'foo'", "file": "src/main.cpp", "line": 42, "column": 11, "source": "clang", "code": "undeclared_var_use"},
    {"severity": "warning", "message": "unused variable 'count'", "file": "src/main.cpp", "line": 18, "column": 9, "source": "gcc", "code": "-Wunused-variable"},
    {"severity": "info", "message": "建议将魔法数字提取为常量", "file": "src/math.cpp", "line": 7, "column": 3, "source": "clang-tidy"},
    {"severity": "hint", "message": "可使用 nullptr 替代 0", "file": "", "line": 0}
]
var r = cui_call("problems", ["pb1", diags, {"width": 560, "height": 240}])
print(r.selected, r.activated, r.shown)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (diags)", "诊断数组 [{severity: \"error\"/\"warning\"/\"info\"/\"hint\" 或 0..3, message, file?, line?, column?, source?, code?}]；file 为空归入 \"No file\"，line/column 为 1 起（0 不显示）"],
				["opts.width / opts.height", "宽度 cui_size 与高度点数（默认 300，负值 fill）"],
				["opts.no_toolbar", "为 true 隐藏顶部的严重级开关与过滤输入框"],
				["返回值", "Dictionary：{selected: 当前选中诊断下标或 -1, activated: 本帧打开(Enter/双击)的下标或 -1, shown: 当前过滤后显示的数量}"],
			],
		},
		"query_builder": {
			"intro": "query_builder 提供可视化条件规则编辑器：顶层为条件组（全部满足 and 或任意满足 or），下面可嵌套子分组并添加字段规则（字段下拉、操作符下拉、值输入/选择）。本封装将节点数组跨帧持久保存，并在返回值里给出最新的 nodes（可直接传给纯函数 query_text 和 query_match）以及 query_op_name 操作符名称查询。",
			"code": """var fields = [
    {"name": "状态", "type": "choice", "choices": ["open", "closed", "merged"]},
    {"name": "标题", "type": "text"},
    {"name": "评论数", "type": "number"},
    {"name": "已归档", "type": "bool"}
]
var init_nodes = [
    {"depth": 0, "group": true, "any": false},
    {"depth": 1, "group": false, "field": 0, "op": 0, "value": "open"},
    {"depth": 1, "group": false, "field": 1, "op": 2, "value": "登录"}
]
var qr = cui_call("query_builder", ["qb1", fields, init_nodes, {"width": 560, "max_depth": 3}])
var text = cui_call("query_text", [fields, qr.nodes])
var hit = cui_call("query_match", [fields, qr.nodes, ["open", "修复登录失败", "3", "false"]])
print(text, hit, cui_call("query_op_name", ["text", 2]))""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (fields)", "字段定义 [{name, type: \"text\"/\"number\"/\"choice\"/\"bool\" 或 0..3, choices?: 字符串数组}]"],
				["args[2] (nodes)", "初始条件节点数组 [{depth, group: bool, any: bool, field, op, value}]，仅首次创建或 opts.reset=true 时生效"],
				["opts.width / opts.max_depth / opts.read_only", "宽度 cui_size、分组最大嵌套深度（默认 3）与只读开关"],
				["opts.capacity / opts.reset", "节点数组最大容量（默认 max(64, 初始数*2)）；reset=true 用 args[2] 重建"],
				["query_builder 返回值", "{changed: bool, count: int, nodes: 最新节点数组（可直接传给 query_text / query_match）}"],
				["query_text(fields, nodes, cap?) -> String", "将条件树格式化为可读文本表达式"],
				["query_match(fields, nodes, values) -> bool", "给定一条记录的各字段文本值 values（与 fields 顺序对应，如 \"1\"、\"true\"、\"open\"），判断是否符合条件"],
				["query_op_name(type, op) -> String/null", "返回指定字段类型（\"text\"/\"number\"/\"choice\"/\"bool\"）第 op 个操作符的英文名称（text 0..5 为 is/is not/contains/does not contain/starts with/ends with，number 0..5 为 =/!=/>/>=/</<=，choice 为 is/is not，bool 为 is true/is false）；越界返回 null"],
			],
		},
		"regex_tester": {
			"intro": "regex_tester 提供正则表达式测试界面：上方正则输入框带 icase/multiline/dotall 三个标志切换按钮，下方测试文本中实时高亮所有匹配项并列出匹配详情，支持按捕获组筛选。两个编辑缓冲与 flags 在 C++ 侧按 id 持久保存；同时封装纯函数 regex_search 供逻辑代码直接查找单次匹配。",
			"code": """var r = cui_call("regex_tester", ["rx1", "\\\\b(error|warn)\\\\b", "info: ok\\nerror: db down\\nwarn: retry\\nERROR: timeout", {"width": 560, "height": 140}])
var m = cui_call("regex_search", ["(?<code>[0-9]{3})", 0, "status=404", -1, 0])
print(r.valid, r.matches, m.found, m.start, m.end)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] / args[2] (pattern, text)", "初始正则字符串与初始测试文本（仅首次创建时写入缓冲；之后用户在界面内编辑）"],
				["opts.width / opts.height", "宽度 cui_size 与测试文本区高度（默认 180）"],
				["opts.flags", "初始正则标志：整数位掩码（icase=1, multiline=2, dotall=4）或字符串/数组如 \"icase multiline\"；后续切换持久保存在 `<id>:flags`"],
				["opts.pattern_cap / opts.text_cap", "两个编辑缓冲的字节容量（默认 1024 与 16384，tstate 键 `<id>:pattern` 与 `<id>:text`）"],
				["regex_tester 返回值", "{valid: bool, matches: int, error: String（有效时为空串）, pattern, text, flags} 反映当前缓冲内容"],
				["regex_search(pattern, flags, text, len=-1, from=0)", "纯函数：返回 {result: 1 匹配/0 无/-1 模式非法/-2 超时, found, start, end(字节偏移), groups: 捕获组数, group_starts, group_ends(10 元素数组, 0 起始字节偏移, -1 未参与), group_names(10 元素命名组名数组), error}；len<0 自动取整串长度"],
			],
		},
	}

func _docs_part2() -> Dictionary:
	return {
		"request_bar": {
			"intro": "request_bar 是 API 调试客户端风格的请求行：左侧为 HTTP 方法下拉框（GET/POST/PUT/PATCH/DELETE/HEAD/OPTIONS），中间为 URL 输入框（回车直接发送），右侧为 Send 按钮；opts.loading=true 时按钮变为 Cancel 且回车不发送。方法选择与 URL 文本在封装层按 id 持久保存，编辑结果随返回值给出。",
			"code": """var r = cui_call("request_bar", ["req1", "get", "https://api.example.com/v1/users?page=1", {"width": 560, "placeholder": "https://..."}])
if r.send:
    print("发送请求: ", r.method, r.url)
if r.cancel:
    print("取消请求")""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (method)", "初始请求方法：0..6 整数（GET=0, POST=1, PUT=2, PATCH=3, DELETE=4, HEAD=5, OPTIONS=6）或 \"get\"/\"post\" 等名称；持久状态键 `<id>:method`"],
				["args[2] (url)", "初始 URL 字符串（仅首次写入缓冲；持久 tstate 键 `<id>:url`，可用 view.get_ui_state(`<id>:url`) 读取）"],
				["opts.width / opts.loading / opts.placeholder", "宽度 cui_size、是否在途（按钮变 Cancel）、输入框占位文字"],
				["opts.cap / opts.url", "URL 缓冲字节容量（默认 2048）或 opts 方式提供的初始 URL（当 args[2] 省略时生效）"],
				["返回值", "Dictionary：{send: 本帧点击 Send 或按回车, cancel: 本帧点击 Cancel, changed: 方法或 URL 本帧被修改, method: 当前方法整数, url: 当前 URL 字符串}"],
			],
		},
		"response_status": {
			"intro": "response_status 在单独一行内紧凑展示一次 HTTP 响应的三要素：按状态码着色并带小圆点的状态徽章（含标准英文原因短语，如 404 Not Found）、请求耗时（小于 1 秒显示 ms，否则显示 s）以及格式化后的响应体大小（如 12.4 KB）。常与 request_bar 搭配组成迷你接口调试器。",
			"code": """cui_call("response_status", [200, 0.042, 15360])
cui_call("response_status", [404, 0.118, 312])
cui_call("response_status", [503, -1, -1])""",
			"opts": [
				["args[0] (status)", "HTTP 状态码整数：2xx 绿色、3xx 蓝色、4xx 琥珀色、5xx 红色；<=0 显示 \"No response\" 中性徽章"],
				["args[1] (seconds)", "耗时秒数（如 0.042 显示 \"42 ms\"）；负值隐藏耗时"],
				["args[2] (bytes)", "响应字节数（自动格式化 KB/MB）；负值隐藏大小"],
				["返回值", "bool：成功绘制返回 true（未在构建帧内调用返回 false）"],
			],
		},
		"response_actions": {
			"intro": "response_actions 是 AI 回答或长文本下方的操作按钮行：复制按钮（复制 opts.copy_text 并返回 copy 标志）、重新生成、点赞、点踩、分享。点赞与点踩互斥切换，状态由封装层 `vote` 指针（-1 踩 / 0 无 / 1 赞）按 id 持久保存。可通过选项分别隐藏复制、重新生成或分享按钮。",
			"code": """var r = cui_call("response_actions", ["ra1", {"copy_text": "这是要复制的回答正文内容"}])
if r.copy:
    print("已点击复制")
if r.vote != 0:
    print("当前投票: ", r.vote)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (opts)", "选项 Dictionary"],
				["opts.copy_text", "点击复制按钮时复制的文本；不传或为 null 则不显示复制按钮"],
				["opts.vote", "初始投票值（1 赞 / -1 踩 / 0 无，默认 0），状态持久保存在 `<id>:vote`"],
				["opts.no_regenerate / opts.no_share", "为 true 时分别隐藏 Regenerate 或 Share 图标按钮"],
				["返回值", "Dictionary：{flags: 位掩码(CUI_RESPONSE_COPY=1, REGENERATE=2, UP=4, DOWN=8, SHARE=16), copy, regenerate, up, down, share: 对应动作本帧是否触发, vote: 更新后的投票值 -1/0/1}"],
			],
		},
		"schedule_picker": {
			"intro": "schedule_picker 是 Cron 定时表达式的可视化编辑器：顶部 Minutes/Hourly/Daily/Weekly/Monthly/Custom 模式切换，下方按模式给出分钟步长、执行小时、星期勾选或自定义表达式输入框，底部列出接下来的若干次触发时间（本地时区或 UTC）。cron 字符串缓冲由封装层按 id 持久保存。",
			"code": """var r = cui_call("schedule_picker", ["sp1", "0 9 * * MON-FRI", {"width": 560, "next_count": 3}])
if r.changed:
    print("cron 改为: ", r.cron, "有效=", r.valid)
print("下次运行 Unix 秒: ", r.next)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (cron)", "初始 5 段 Cron 表达式（分 时 日 月 周），写入持久 tstate 缓冲 `<id>:cron`；也支持 args[1] 省略时从 opts.cron 读取"],
				["opts.width", "宽度 cui_size，默认 fill"],
				["opts.now", "计算下次运行的起始 Unix 秒时间戳（0 使用系统当前时间，默认 0）"],
				["opts.utc", "为 true 时按 UTC 时区展示下次运行时间，默认 false（本地时区）"],
				["opts.next_count / opts.cap", "列出未来触发的次数（默认 3，0 隐藏列表）与 cron 缓冲容量（默认 256，最小 64）"],
				["返回值", "Dictionary：{changed: 本帧 cron 是否被修改, valid: 当前表达式是否合法, next: 下次运行的 Unix 秒（无则 0）, cron: 当前缓冲中的表达式字符串}"],
			],
		},
		"stack_trace": {
			"intro": "stack_trace 展示异常或崩溃的调用栈帧列表，标题和消息以错误色显示在顶部。自有代码帧（external=false）可展开查看附近源码上下文（带行号和 opts.lang 语法高亮），连续的库/运行时帧（external=true）自动折叠成 \"N library frames\" 一行点击展开。窄面板自动简化文件路径显示。",
			"code": """var frames = [
    {"function": "handleRequest", "file": "src/server.cpp", "line": 128, "column": 9, "external": false, "source": ["void handleRequest(Req *r) {", "    auto user = loadUser(r->id);", "    user->notify();", "}"], "source_first": 126},
    {"function": "dispatch", "file": "src/router.cpp", "line": 64, "column": 5, "external": false},
    {"function": "std::thread::_State::_M_run", "file": "thread.cc", "line": 101, "external": true},
    {"function": "start_thread", "file": "pthread_create.c", "line": 442, "external": true}
]
var r = cui_call("stack_trace", ["stk1", frames, {"width": 560, "title": "NullPointerException", "message": "user is nullptr", "lang": "cpp"}])
print(r.clicked)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (frames)", "栈帧数组 [{function?, file?, line?, column?, external?, source?: 源码行字符串数组, source_first?: source[0] 的行号}]；function 为空显示 <anonymous>，line/column 为 0 不显示"],
				["opts.width", "整体宽度 cui_size（默认 fill）"],
				["opts.title / opts.message", "顶部错误标题（红色中等字重）与错误消息描述"],
				["opts.lang", "源码片段语法高亮语言（如 \"cpp\"、\"python\"、\"js\"）"],
				["返回值", "Dictionary：{clicked: 本帧点击的栈帧下标（0..count-1），未点击为 -1}"],
			],
		},
		"test_explorer": {
			"intro": "test_explorer 是 IDE 测试面板：以树形列出测试套件（depth=0）与子测试（depth=1 等），套件行自动汇总其下测试的状态统计，右侧显示耗时、失败原因图标提示以及单行运行按钮。顶部有 Run all 按钮、按 Passed/Failed/Skipped 状态过滤开关和名称搜索框。",
			"code": """var items = [
    {"name": "AuthSuite", "depth": 0},
    {"name": "test_login_success", "depth": 1, "status": "passed", "duration": 0.012},
    {"name": "test_invalid_token", "depth": 1, "status": "failed", "duration": 0.034, "message": "Expected 401, got 500"},
    {"name": "test_sso_redirect", "depth": 1, "status": "skipped", "duration": -1},
    {"name": "MathSuite", "depth": 0},
    {"name": "test_add", "depth": 1, "status": "passed", "duration": 0.002},
    {"name": "test_div_zero", "depth": 1, "status": "running", "duration": -1}
]
var r = cui_call("test_explorer", ["te1", items, {"width": 560, "height": 280}])
print("run=", r.run, "run_all=", r.run_all, "pass/fail=", r.passed, r.failed)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (items)", "条目数组 [{name, depth, status, duration?, message?}]：depth 0 为顶层套件，套件下有测试时其自身 status 被忽略；status 为 \"pending\"/\"running\"/\"passed\"/\"failed\"/\"skipped\"/\"canceled\" 或 0..5"],
				["opts.width / opts.height", "宽度 cui_size 与高度点数（默认 320，负值 fill）"],
				["返回值", "Dictionary：{selected: 选中项下标或 -1, activated: 本帧激活(Enter/双击)下标或 -1, run: 本帧按下运行按钮的项下标或 -1, run_all: 是否点击 Run all, passed, failed, skipped, total: 非套件测试的统计数}"],
			],
		},
		"trace_view": {
			"intro": "trace_view 是 Chrome Tracing / Perfetto 风格的多泳道性能时间轴：左侧为轨道名称列（点击折叠轨道只留顶行），上方时间标尺、markers 垂直标记线、跨泳道依赖曲线 links，支持拖拽平移、滚轮缩放、框选测量（Shift+拖拽）与选中 span。spans 需按 (track, depth, start) 排序，可先用纯函数 trace_sort 排序（注意链接 from/to 下标以排序后顺序为准）。",
			"code": """var raw = [
    {"name": "http", "start": 0.005, "end": 0.09, "track": 0, "depth": 0},
    {"name": "db_query", "start": 0.02, "end": 0.05, "track": 1, "depth": 0},
    {"name": "render", "start": 0.01, "end": 0.04, "track": 0, "depth": 1}
]
var spans = cui_call("trace_sort", [raw])
var r = cui_call("trace_view", ["tv1", [{"name": "主线程"}, {"name": "数据库"}], spans, {"width": 560, "height": 220, "markers": [{"name": "GC", "time": 0.06, "tone": "warning"}], "links": [{"from": 0, "to": 2, "tone": "info"}]}])
var rc = cui_call("trace_span_rect", ["tv1", spans[r.selected if r.selected >= 0 else 0]])
print(r.selected, r.hover_time, rc)""",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (tracks)", "泳道数组 [{name, collapsed?}]；collapsed 点击折叠状态由封装层按 id 持久保存"],
				["args[2] (spans)", "span 数组 [{name, start, end, track, depth?, color_key?}]；必须按 track/depth/start 排序（可用 trace_sort 或 opts.sort_spans=true）"],
				["opts.width / height / row_height", "宽度 cui_size、整体高度（默认 320）与行高（默认 20）"],
				["opts.markers / opts.links", "markers: [{name, time, tone?}]；links: [{from, to, tone?, width?, dashed?}]（from/to 为传入 spans 的下标）"],
				["opts.colors / clock_epoch / utc / gutter_width", "自定义 span 颜色数组；clock_epoch 非零时标尺按 Unix 时钟显示配合 utc；左侧轨道列宽（0 自动 150/96）"],
				["opts.selected / view / sort_spans / reset_tracks / reset_view", "初始选中 span 下标（持久 `<id>:selected`）、初始视口 `{start, end, scroll, mark_start, mark_end}`、是否调用前排序；重置持久状态开关"],
				["返回值", "Dictionary：{selection_changed, view_changed, hovered, hovered_link, hovered_track, has_hover_time, hover_time, selected, trace_id: 视图 cui_id, view: 当前视口 Dictionary}"],
				["trace_sort(spans) -> Array", "纯函数：返回按 (track, depth, start, -end) 排好序的 span Dictionary 数组"],
				["trace_span_rect(trace, span) -> Dictionary", "返回某 span 在最新布局中绘制矩形 {x, y, w, h}（不可见/折叠返回全 0）；trace 传 trace_view 的 id 字符串或返回的 trace_id 整数；仅传 1 个参数 span 时用最近组件 id"],
			],
		},
		"cron_tools": {
			"intro": "cron_describe 与 cron_next 是 Cron 表达式的纯计算辅助：前者把 5 段表达式（支持 *、列表、区间、步长和 JAN-DEC/SUN-SAT 名称）翻译成简洁英文描述（如 \"Every weekday at 09:30\"，无效表达式返回空字符串），后者计算指定时间之后下一次匹配时刻。两者都不需要绘制 UI，可随时在业务逻辑中调用。",
			"code": """var desc = cui_call("cron_describe", ["*/15 9-17 * * MON-FRI"])
var r = cui_call("cron_next", ["0 9 * * MON-FRI", 1735660800, 480])
# r.next 为下一次工作日 09:30（UTC+8，即 utc_offset=480）的 Unix 秒
print(desc, r.ok, r.next)""",
			"opts": [
				["cron_describe(cron) -> String", "参数为 Cron 字符串（需 CuiView 上下文存在）；返回英文自然语言描述，表达式非法时返回空字符串 \"\""],
				["cron_next(cron, after, utc_offset) -> Dictionary", "after 为起始 Unix 秒（省略时取当前系统时间），utc_offset 为相对 UTC 东偏分钟数（如 UTC+8 传 480，默认 0）"],
				["cron_next 返回值", "{ok: 是否在未来五年内找到下次运行时间（非法表达式或无触发也返回 false）, next: 下次运行的 Unix 秒}"],
			],
		},
		"url_tools": {
			"intro": "url_params 与 url_set_params 用于在 HTTP 请求 URL 与键值参数表之间双向同步（与 request_bar 配合尤其方便）：url_params 从 ? 到 # 之间提取查询串并做百分号解码（+ 转空格），url_set_params 将 enabled=true 且 key 非空的键值对重新编码写回 URL 并保留原路径与 # 片段。",
			"code": """var p = cui_call("url_params", ["https://api.example.com/search?q=hello+world&page=2#top", 64])
# p.pairs == [{key: "q", value: "hello world", enabled: true, ...}, ...]
var s = cui_call("url_set_params", ["https://api.example.com/search#top", [
    {"key": "q", "value": "hello world", "enabled": true},
    {"key": "debug", "value": "1", "enabled": false}
], 2048])
print(s.ok, s.url)""",
			"opts": [
				["url_params(url, cap?) -> Dictionary", "url 为完整地址字符串；cap 为最大解析对数（默认 64，也可传 {\"cap\": 64}）"],
				["url_params 返回值", "{count: 实际写入的对数, pairs: [{key, value, enabled: true, secret: false}] 数组}"],
				["url_set_params(url, pairs, cap?) -> Dictionary", "url 为原地址（base 与 fragment 保留）；pairs 为 [{key, value, enabled?}]（enabled 默认 true，仅写 enabled 且 key 非空的项）；cap 为输出缓冲字节数（默认 2048）"],
				["url_set_params 返回值", "{ok: 是否全部编码成功（缓冲不足返回 false）, url: 生成的新 URL 字符串}"],
			],
		},
	}

var _dev_cron_idx = 0
var _dev_url_extra = false
var _dev_resp_idx = 0

func preview(page_id: String, view) -> void:
	match page_id:
		"api_explorer":
			var eps = [
				{"method": "GET", "path": "/users/{id}", "summary": "获取单个用户资料与权限信息", "tag": "Users", "params": [
					{"name": "id", "in": "path", "type": "string", "required": true, "description": "用户唯一标识"},
					{"name": "expand", "in": "query", "type": "string", "required": false, "description": "额外展开的关联字段"}
				]},
				{"method": "POST", "path": "/users", "summary": "创建新用户并发送邀请邮件", "tag": "Users", "params": [
					{"name": "email", "in": "body", "type": "string", "required": true, "description": "登录邮箱"},
					{"name": "X-Request-Id", "in": "header", "type": "string", "required": false}
				]},
				{"method": "PUT", "path": "/orders/{id}", "summary": "更新订单状态", "tag": "Orders", "params": [
					{"name": "id", "in": "path", "type": "string", "required": true},
					{"name": "status", "in": "body", "type": "string", "required": true}
				]},
				{"method": "GET", "path": "/v1/legacy/list", "summary": "旧版分页列表接口", "tag": "Legacy", "deprecated": true}
			]
			var r = view.cui_call("api_explorer", ["demo_dev_api_main", eps, {"width": 560, "height": 300}])
			view.gap(8)
			view.secondary("当前选中接口下标：%s（点开接口可查看参数与 Try it 按钮）" % str(r.get("selected", -1)))

		"blame":
			var lines = [
				"static int retry_count = 3;",
				"static int timeout_ms = 500;",
				"",
				"int fetch_data(const char *url) {",
				"    int rc = http_get(url, timeout_ms);",
				"    if (rc != 0) return rc;",
				"    return parse_payload(url);",
				"}"
			]
			var line_commit = [0, 0, 1, 2, 3, 1, 2, 2]
			var commits = [
				{"hash": "9f8e7d6c5b", "author": "林晓", "summary": "chore: tune default timeout", "time": 1735100000},
				{"hash": "4a3b2c1d0e", "author": "Chen Mo", "summary": "refactor: extract retry constant", "time": 1735300000},
				{"hash": "7c6d5e4f3a", "author": "王远", "summary": "feat: add fetch_data entry", "time": 1735500000}
			]
			var r = view.cui_call("blame", ["demo_dev_blame_main", lines, line_commit, commits, {"width": 560, "height": 250, "lang": "c", "now": 1735689600}])
			view.gap(6)
			view.secondary("点击左侧色块定位提交：本帧 clicked=%s，悬停 commit=%s" % [str(r.get("clicked", -1)), str(r.get("hovered", -1))])

		"commit_graph":
			var commits = [
				{"hash": "a91f003", "message": "chore(release): bump v2.4.0", "author": "林晓", "date": "2 hours ago", "refs": "main, tag: v2.4.0", "parent": [1]},
				{"hash": "b72c881", "message": "Merge branch 'feat/metrics'", "author": "Chen", "date": "5 hours ago", "refs": "", "parent": [2, 3]},
				{"hash": "c30d412", "message": "fix: cache invalidation race", "author": "林晓", "date": "8 hours ago", "refs": "", "parent": [4]},
				{"hash": "d55e990", "message": "feat: add metrics exporter", "author": "Wang", "date": "1 day ago", "refs": "feat/metrics", "parent": [4]},
				{"hash": "e11b334", "message": "init: project scaffold", "author": "林晓", "date": "3 days ago", "refs": "", "parent": []}
			]
			var r = view.cui_call("commit_graph", ["demo_dev_cg_main", commits, {"width": 560, "height": 250}])
			view.gap(6)
			view.secondary("单击/双击行查看响应：clicked=%s activated=%s selected=%s" % [str(r.get("clicked", -1)), str(r.get("activated", -1)), str(r.get("selected", -1))])

		"event_track":
			var r = view.cui_call("event_track", ["demo_dev_ev_main", [6.0, 14.0, 27.5, 39.0, 52.0, 83.0], 64, 0.0, 100.0, {"width": 560, "step": 0.5, "format": "%.1f"}])
			view.gap(10)
			view.code("count=%d  times=%s" % [int(r.get("count", 0)), str(r.get("times", []))])
			view.secondary("点击轨道空白处新增时间点，拖动圆点移动（吸附 step=0.5），双击或选中后按 Delete 删除。")

		"feature_flags":
			var flags = [
				{"key": "checkout_redesign", "description": "新版结算页交互流程", "on": [true, true, false], "rollout": [100, 50, 0]},
				{"key": "ai_summary_card", "description": "AI 摘要卡片入口", "on": [true, true, true], "rollout": 20},
				{"key": "legacy_report_api", "description": "旧报表接口兼容开关", "on": [false, false, false], "rollout": 0},
				{"key": "realtime_collab", "description": "多人实时协同光标", "on": [true, false, false], "rollout": [100, 10, 0]}
			]
			var r = view.cui_call("feature_flags", ["demo_dev_ff_main", flags, ["Dev", "Staging", "Prod"], {"width": 560}])
			view.gap(6)
			view.secondary("点击开关立即生效；点 rollout 百分比弹窗调整灰度比例。本帧变更 flag=%s env=%s" % [str(r.get("flag", -1)), str(r.get("env", -1))])

		"format_bar":
			view.box_begin({"width": 560, "pad": 16, "bg": "surface_muted", "radius": 12, "gap": 12})
			var r = view.cui_call("format_bar", ["demo_dev_fmt_main", {"style": 3, "size": 16, "bold": false, "footer_keys": ""}])
			var f = r.get("format", {})
			view.label("选中文字实时预览：CUI Format Bar 示例文本")
			view.secondary("bold=%s underline=%s style=%s size=%s align=%s list=%s" % [str(f.get("bold", false)), str(f.get("underline", false)), str(f.get("style", 0)), str(f.get("size", 16)), str(f.get("align", 0)), str(f.get("list", 0))])
			view.box_end()

		"graph_view":
			var nodes = [
				{"label": "Web Client", "detail": "React", "tone": "accent"},
				{"label": "API Gateway", "detail": "Kong", "tone": "info"},
				{"label": "Auth", "detail": "Go service", "tone": "success"},
				{"label": "Orders", "detail": "Rust service", "tone": "warning"},
				{"label": "PostgreSQL", "detail": "Primary DB", "tone": "violet"},
				{"label": "Redis", "detail": "Cache", "tone": "rose"}
			]
			var edges = [
				{"from": 0, "to": 1, "label": "HTTPS"},
				{"from": 1, "to": 2, "label": "verify"},
				{"from": 1, "to": 3, "label": "REST", "weight": 1.5},
				{"from": 2, "to": 4, "style": "dashed"},
				{"from": 3, "to": 4},
				{"from": 3, "to": 5, "style": "dotted", "label": "cache"}
			]
			var r = view.cui_call("graph_view", ["demo_dev_gv_main", nodes, edges, {"width": 560, "height": 290}])
			view.gap(6)
			view.secondary("支持拖拽平移、滚轮缩放、点击选中节点：clicked=%s activated=%s selected=%s" % [str(r.get("clicked", -1)), str(r.get("activated", -1)), str(r.get("selected", -1))])

		"keymap":
			var bindings = [
				{"key": "s", "mods": "ctrl", "action": "保存", "category": 0},
				{"key": "s", "mods": "ctrl+shift", "action": "全部保存", "category": 0},
				{"key": "p", "mods": "ctrl", "action": "快速打开", "category": 0},
				{"key": "z", "mods": "ctrl", "action": "撤销", "category": 1},
				{"key": "z", "mods": "ctrl+shift", "action": "重做", "category": 1},
				{"key": "f", "mods": "ctrl", "action": "查找", "category": 1},
				{"key": "b", "mods": "ctrl", "action": "侧边栏", "category": 2},
				{"key": "f5", "mods": 0, "action": "运行调试", "category": 2}
			]
			var r = view.cui_call("keymap", ["demo_dev_km_main", bindings, {"width": 560, "categories": ["文件", "编辑", "运行"], "mods": "ctrl"}])
			view.gap(6)
			view.secondary("点击顶部修饰键切换组合，或点击键帽查看动作：clicked key=%s，冲突组合数=%s" % [str(r.get("clicked", 0)), str(r.get("conflicts", 0))])

		"pipeline":
			var stages = ["Build", "Test", "Package", "Deploy"]
			var jobs = [
				{"name": "linux-gcc", "stage": 0, "status": "passed", "duration": 38.2},
				{"name": "win-msvc", "stage": 0, "status": "passed", "duration": 51.7},
				{"name": "mac-clang", "stage": 0, "status": "running", "duration": 12.4},
				{"name": "unit-tests", "stage": 1, "status": "passed", "duration": 24.0},
				{"name": "integration", "stage": 1, "status": "failed", "duration": 61.3},
				{"name": "e2e-safari", "stage": 1, "status": "skipped", "duration": -1.0, "allow_failure": true},
				{"name": "docker-image", "stage": 2, "status": "pending", "duration": -1.0},
				{"name": "prod-release", "stage": 3, "status": "canceled", "duration": 3.2}
			]
			var r = view.cui_call("pipeline", ["demo_dev_pipe_main", stages, jobs, {"width": 560}])
			view.gap(8)
			view.secondary("点击作业方块可选中查看详情：clicked=%s hovered=%s selected=%s" % [str(r.get("clicked", -1)), str(r.get("hovered", -1)), str(r.get("selected", -1))])

		"problems":
			var diags = [
				{"severity": "error", "message": "use of undeclared identifier 'retry_limit'", "file": "src/net/http.cpp", "line": 128, "column": 17, "source": "clang", "code": "undeclared_var_use"},
				{"severity": "error", "message": "no matching function for call to 'encode'", "file": "src/net/http.cpp", "line": 145, "column": 8, "source": "clang", "code": "ovl_no_viable_function"},
				{"severity": "warning", "message": "unused variable 'tmp_buf'", "file": "src/net/http.cpp", "line": 31, "column": 11, "source": "gcc", "code": "-Wunused-variable"},
				{"severity": "warning", "message": "implicit conversion loses integer precision", "file": "src/core/math.cpp", "line": 64, "column": 10, "source": "clang", "code": "-Wshorten-64-to-32"},
				{"severity": "info", "message": "函数复杂度过高，建议拆分", "file": "src/core/math.cpp", "line": 12, "column": 1, "source": "lint"},
				{"severity": "hint", "message": "可替换为 std::move 避免拷贝", "file": "src/app/main.cpp", "line": 9, "column": 20}
			]
			var r = view.cui_call("problems", ["demo_dev_pb_main", diags, {"width": 560, "height": 250}])
			view.gap(6)
			view.secondary("顶部可切换严重级过滤与搜索：selected=%s activated=%s shown=%s" % [str(r.get("selected", -1)), str(r.get("activated", -1)), str(r.get("shown", 0))])

		"query_builder":
			var fields = [
				{"name": "状态", "type": "choice", "choices": ["open", "closed", "merged"]},
				{"name": "标题", "type": "text"},
				{"name": "评论数", "type": "number"},
				{"name": "已归档", "type": "bool"}
			]
			var init_nodes = [
				{"depth": 0, "group": true, "any": false},
				{"depth": 1, "group": false, "field": 0, "op": 0, "value": "open"},
				{"depth": 1, "group": false, "field": 1, "op": 2, "value": "登录"},
				{"depth": 1, "group": false, "field": 2, "op": 3, "value": "2"}
			]
			var qr = view.cui_call("query_builder", ["demo_dev_qb_main", fields, init_nodes, {"width": 560, "max_depth": 3}])
			var qnodes = qr.get("nodes", [])
			var qtext = view.cui_call("query_text", [fields, qnodes])
			var m_a = view.cui_call("query_match", [fields, qnodes, ["open", "修复登录超时问题", "5", "false"]])
			var m_b = view.cui_call("query_match", [fields, qnodes, ["closed", "修复登录超时问题", "5", "false"]])
			view.code(qtext if String(qtext).length() > 0 else "(空查询)")
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			view.badge("记录 A 匹配" if m_a else "记录 A 不匹配", {"tone": "success" if m_a else "danger", "size": "sm"})
			view.badge("记录 B 匹配" if m_b else "记录 B 不匹配", {"tone": "success" if m_b else "danger", "size": "sm"})
			view.muted("text op[2] = " + str(view.cui_call("query_op_name", ["text", 2])))
			view.row_end()

		"regex_tester":
			var r = view.cui_call("regex_tester", ["demo_dev_rx_main", "\\b(error|warn)\\b", "10:01 info  server started\n10:02 error  database unreachable\n10:03 warn   retrying (1/3)\n10:04 error  still failing", {"width": 560, "height": 130}])
			var m = view.cui_call("regex_search", ["(?<year>[0-9]{4})-(?<month>[0-9]{2})", 0, "发布日期：2027-03-15", -1, 0])
			view.gap(4)
			view.secondary("组件 valid=%s matches=%s；纯函数 regex_search 日期匹配 found=%s [%s,%s] 命名组 month 范围=[%s,%s]" % [str(r.get("valid", false)), str(r.get("matches", 0)), str(m.get("found", false)), str(m.get("start", -1)), str(m.get("end", -1)), str(m.get("group_starts", [-1])[2]), str(m.get("group_ends", [-1])[2])])

		"request_bar":
			var r1 = view.cui_call("request_bar", ["demo_dev_req_get", 0, "https://api.example.com/v1/users?page=1&limit=20", {"width": 560}])
			view.gap(10)
			var r2 = view.cui_call("request_bar", ["demo_dev_req_post", "post", "https://api.example.com/v1/orders", {"width": 560, "placeholder": "输入请求地址..."}])
			view.gap(8)
			view.cui_call("response_status", [200 if r1.get("send", false) else 204, 0.084, 1284])
			view.secondary("按回车或点击 Send 触发请求：GET send=%s method=%s，POST send=%s method=%s" % [str(r1.get("send", false)), str(r1.get("method", 0)), str(r2.get("send", false)), str(r2.get("method", 1))])

		"response_status":
			var statuses = [200, 201, 204, 301, 400, 401, 404, 429, 500, 503, 0]
			var row_status = statuses[_dev_resp_idx % statuses.size()]
			view.row_begin({"width": 560, "gap": 8, "wrap": true})
			for i in range(statuses.size()):
				if view.button(str(statuses[i]) if statuses[i] > 0 else "无响应", {"variant": "primary" if i == (_dev_resp_idx % statuses.size()) else "outline", "size": "sm"}):
					_dev_resp_idx = i
			view.row_end()
			view.gap(14)
			view.box_begin({"width": 560, "pad": 16, "bg": "surface", "border": 1, "border_color": "border", "radius": 12, "gap": 10})
			view.cui_call("response_status", [row_status, 0.128, 24576])
			view.cui_call("response_status", [200, 0.042, 1536])
			view.cui_call("response_status", [404, 0.215, 318])
			view.cui_call("response_status", [500, -1, -1])
			view.box_end()

		"response_actions":
			var r1 = view.cui_call("response_actions", ["demo_dev_ra_full", {"copy_text": "CUI 是轻量级立即模式 C UI 库，适合嵌入各类宿主程序。"}])
			view.gap(10)
			var r2 = view.cui_call("response_actions", ["demo_dev_ra_min", {"vote": 1, "no_regenerate": true, "no_share": true}])
			view.gap(10)
			view.secondary("完整操作条 vote=%s flags=%s；精简操作条（无复制/重生成/分享）vote=%s" % [str(r1.get("vote", 0)), str(r1.get("flags", 0)), str(r2.get("vote", 0))])

		"schedule_picker":
			var r = view.cui_call("schedule_picker", ["demo_dev_sched_main", "0 9 * * MON-FRI", {"width": 560, "next_count": 3}])
			view.gap(8)
			view.code("cron = " + str(r.get("cron", "")))
			view.secondary("valid=%s changed=%s 下次触发 Unix 秒=%s（下方列表已格式化展示）" % [str(r.get("valid", false)), str(r.get("changed", false)), str(r.get("next", 0))])

		"stack_trace":
			var frames = [
				{"function": "render_frame", "file": "src/render/pipeline.cpp", "line": 214, "column": 12, "external": false, "source": ["void render_frame(Scene *s) {", "    for (auto &node : s->nodes) {", "        node->draw();", "    }", "}"], "source_first": 212},
				{"function": "main_loop", "file": "src/app.cpp", "line": 88, "column": 5, "external": false},
				{"function": "std::thread::_State_ptr::_M_destroy", "file": "bits/std_thread.h", "line": 174, "column": 1, "external": true},
				{"function": "__pthread_start", "file": "nptl/pthread_create.c", "line": 442, "column": 1, "external": true},
				{"function": "clone", "file": "sysdeps/unix/sysv/linux/x86_64/clone.S", "line": 100, "column": 1, "external": true}
			]
			var r = view.cui_call("stack_trace", ["demo_dev_stk_main", frames, {"width": 560, "title": "Segmentation Fault", "message": "SIGSEGV: null pointer dereference in render_frame", "lang": "cpp"}])
			view.gap(6)
			view.secondary("点击帧行展开源码上下文，连续库帧已折叠；本帧点击栈帧下标 = %s" % str(r.get("clicked", -1)))

		"test_explorer":
			var items = [
				{"name": "AuthTests", "depth": 0},
				{"name": "test_password_login", "depth": 1, "status": "passed", "duration": 0.014},
				{"name": "test_oauth_callback", "depth": 1, "status": "failed", "duration": 0.082, "message": "Expected state=ok, actual state=expired"},
				{"name": "test_saml_legacy", "depth": 1, "status": "skipped", "duration": -1.0},
				{"name": "NetTests", "depth": 0},
				{"name": "test_reconnect_backoff", "depth": 1, "status": "passed", "duration": 0.125},
				{"name": "test_dns_timeout", "depth": 1, "status": "pending", "duration": -1.0}
			]
			var r = view.cui_call("test_explorer", ["demo_dev_te_main", items, {"width": 560, "height": 280}])
			view.gap(6)
			view.secondary("passed=%d failed=%d skipped=%d total=%d | 点击单行运行按钮 run=%s Run all=%s" % [int(r.get("passed", 0)), int(r.get("failed", 0)), int(r.get("skipped", 0)), int(r.get("total", 0)), str(r.get("run", -1)), str(r.get("run_all", false))])

		"trace_view":
			var raw = [
				{"name": "frame 16.6ms", "start": 0.0, "end": 0.0166, "track": 0, "depth": 0},
				{"name": "layout", "start": 0.001, "end": 0.005, "track": 0, "depth": 1},
				{"name": "paint", "start": 0.005, "end": 0.011, "track": 0, "depth": 1},
				{"name": "http_request", "start": 0.0015, "end": 0.014, "track": 1, "depth": 0},
				{"name": "db_query", "start": 0.003, "end": 0.008, "track": 1, "depth": 1},
				{"name": "cache_read", "start": 0.002, "end": 0.003, "track": 2, "depth": 0},
				{"name": "gc_pause", "start": 0.021, "end": 0.027, "track": 0, "depth": 0}
			]
			var ordered_spans = view.cui_call("trace_sort", [raw])
			var links = [
				{"from": _dev_span_index(ordered_spans, "layout"), "to": _dev_span_index(ordered_spans, "paint"), "tone": "accent"},
				{"from": _dev_span_index(ordered_spans, "db_query"), "to": _dev_span_index(ordered_spans, "http_request"), "tone": "info", "dashed": true}
			]
			var tracks = [{"name": "UI 主线程"}, {"name": "网络线程"}, {"name": "缓存 IO"}]
			var r = view.cui_call("trace_view", ["demo_dev_trace_main", tracks, ordered_spans, {
				"width": 560, "height": 250, "row_height": 20, "gutter_width": 105,
				"markers": [{"name": "输入事件", "time": 0.001, "tone": "accent"}, {"name": "GC", "time": 0.021, "tone": "warning"}],
				"links": links
			}])
			var sel_idx = int(r.get("selected", -1))
			if sel_idx < 0 or sel_idx >= ordered_spans.size():
				sel_idx = 0
			var sp = ordered_spans[sel_idx]
			var rect = view.cui_call("trace_span_rect", ["demo_dev_trace_main", sp])
			view.gap(6)
			view.secondary("选中 span=%s (%s)，矩形 x=%.1f y=%.1f w=%.1f h=%.1f；点击轨道名可折叠泳道" % [str(sel_idx), str(sp.get("name", "")), float(rect.get("x", 0)), float(rect.get("y", 0)), float(rect.get("w", 0)), float(rect.get("h", 0))])

		"cron_tools":
			var presets = ["*/15 * * * *", "0 9 * * MON-FRI", "0 0 1 JAN *", "30 2 1,15 * *", "bad cron"]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("上一个表达式###demo_dev_cron_prev", {"variant": "outline", "size": "sm"}):
				_dev_cron_idx = (_dev_cron_idx + presets.size() - 1) % presets.size()
			if view.button("下一个表达式###demo_dev_cron_next", {"variant": "outline", "size": "sm"}):
				_dev_cron_idx = (_dev_cron_idx + 1) % presets.size()
			view.code(presets[_dev_cron_idx % presets.size()])
			view.row_end()
			var cur = presets[_dev_cron_idx % presets.size()]
			view.gap(10)
			var desc = view.cui_call("cron_describe", [cur])
			var r = view.cui_call("cron_next", [cur, 1735660800, 480])
			view.box_begin({"width": 560, "pad": 14, "bg": "surface_muted", "radius": 10, "gap": 8})
			view.label("自然语言描述：" + (String(desc) if String(desc).length() > 0 else "（无效表达式，返回空字符串）"))
			view.secondary("自基准 1735660800（UTC+8，utc_offset=480）起下次触发：ok=%s，Unix 秒=%s" % [str(r.get("ok", false)), str(r.get("next", 0))])
			view.box_end()
			view.gap(8)
			for sample in ["0 9 * * MON-FRI", "*/10 8-20 * * *", "0 0 * * SUN"]:
				var sd = view.cui_call("cron_describe", [sample])
				view.secondary(sample + "  ->  " + str(sd))

		"url_tools":
			var base_url = "https://api.example.com/v1/items?q=cui+ui&page=2#section-a"
			var p = view.cui_call("url_params", [base_url, 64])
			view.label("url_params 解析结果（共 %s 对）：" % str(p.get("count", 0)))
			view.gap(4)
			var pairs = p.get("pairs", [])
			for pair in pairs:
				view.row_begin({"width": 560, "gap": 8, "align": "center"})
				view.code(str(pair.get("key", "")))
				view.secondary(" = " + str(pair.get("value", "")))
				view.row_end()
			view.gap(10)
			if view.button("切换写入 debug=true 参数###demo_dev_url_toggle", {"variant": "outline", "size": "sm"}):
				_dev_url_extra = not _dev_url_extra
			var write_pairs = [
				{"key": "q", "value": "CUI 中文搜索", "enabled": true},
				{"key": "debug", "value": "true", "enabled": _dev_url_extra},
				{"key": "empty_off", "value": "1", "enabled": false}
			]
			var s = view.cui_call("url_set_params", [base_url, write_pairs, 2048])
			view.gap(6)
			view.code("url_set_params -> " + str(s.get("url", "")))
			view.secondary("中文与空格会自动百分号编码并拼到 ? 后、# 片段前；debug 行 enabled=%s，未启用对不写入。" % str(_dev_url_extra))

func _dev_span_index(spans: Array, span_name: String) -> int:
	for i in range(spans.size()):
		var d = spans[i]
		if String(d.get("name", "")) == span_name:
			return i
	return 0
