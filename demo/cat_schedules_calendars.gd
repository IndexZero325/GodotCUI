extends RefCounted

# 日程与日期域：15 个 C API 全部注册为规范短名，11 个独立页面（含日期工具页与网络/路径工具页）。
# 视觉组件的分类可按语义归入 "日程与日期"、"图像与媒体" 或 "表单控件"。

var _img_built := false
var _img_before: Image
var _img_after: Image
var _resets := {}
var _util_offset := 0
var _crop_aspect := 1.7777778
var _crop_round := false
var _http_method := 0
var _http_status := 200
var _probe_path := "avatar.png"

func category_name() -> String:
	return "日程与日期"

func items() -> Array:
	return [
		{"id": "week_calendar", "cat": "日程与日期", "title": "周历视图 week_calendar", "method": "week_calendar", "brief": "七天时间网格中的可拖拽日程事件", "methods": ["week_calendar"]},
		{"id": "month_calendar", "cat": "日程与日期", "title": "月历视图 month_calendar", "method": "month_calendar", "brief": "带事件条、多选日与拖拽移期的月历", "methods": ["month_calendar"]},
		{"id": "range_calendar", "cat": "日程与日期", "title": "范围日历 range_calendar", "method": "range_calendar", "brief": "单双月并排点选起止日期范围", "methods": ["range_calendar"]},
		{"id": "date_range_picker", "cat": "日程与日期", "title": "日期范围选择 date_range_picker", "method": "date_range_picker", "brief": "带预设区间与弹出双月历的范围下拉框", "methods": ["date_range_picker"]},
		{"id": "gantt", "cat": "日程与日期", "title": "甘特图 gantt", "method": "gantt", "brief": "任务排期、进度条、依赖线与里程碑", "methods": ["gantt"]},
		{"id": "timeline_item", "cat": "日程与日期", "title": "时间线节点 timeline_item", "method": "timeline_item", "brief": "带图标圆点、连线与时间戳的事件节点", "methods": ["timeline_item"]},
		{"id": "date_utils", "cat": "日程与日期", "title": "日期换算工具 date_*", "method": "date_today", "brief": "今日日期与 1970 纪元天数互转", "methods": ["date_today", "date_to_days", "date_from_days"]},
		{"id": "cropper", "cat": "图像与媒体", "title": "图像裁剪 cropper", "method": "cropper", "brief": "可拖动缩放的裁剪框与圆形头像裁切", "methods": ["cropper"]},
		{"id": "image_compare", "cat": "图像与媒体", "title": "图像对比 image_compare", "method": "image_compare", "brief": "拖动分割线比较前后两张图片效果", "methods": ["image_compare"]},
		{"id": "kv_editor", "cat": "表单控件", "title": "键值编辑器 kv_editor", "method": "kv_editor", "brief": "可增删、开关与密文切换的键值对表格", "methods": ["kv_editor"]},
		{"id": "http_path_utils", "cat": "日程与日期", "title": "HTTP 与扩展名工具 http_* / path_*", "method": "http_method_name", "brief": "HTTP 方法名、状态短语与路径扩展名过滤", "methods": ["http_method_name", "http_reason", "path_has_extension"]},
	]

func docs() -> Dictionary:
	return {
		"week_calendar": {
			"intro": "周历视图在一周的七列时间网格中排布日程事件，支持重叠事件自动分栏显示。用户可以直接拖动事件移动时间或跨天，拖动事件底部边缘调整结束时间；键盘聚焦后方向键也可微调（Shift+上下调结束时间）。拖动结果保存在 C++ 内部按 id 持久化的数据里，每帧传入初始 events 数组不会覆盖已拖动位置。",
			"code": "var monday = cui_call(\"date_from_days\", [20000])\nvar evs = [{\"title\": \"晨会\", \"day\": 0, \"start\": 9.5, \"end\": 10.5, \"tone\": \"info\"}]\nvar r = cui_call(\"week_calendar\", [\"wk1\", monday, evs, {\"start_hour\": 8, \"end_hour\": 20}])\nprint(r[\"activated\"], r[\"events\"])",
			"opts": [
				["args[0] (id)", "组件唯一 id，同时用于派生持久化键 <id>:week_cal"],
				["args[1] (week_start)", "本周起始日（通常为周一）：{year, month, day} 字典或纪元天数 int"],
				["args[2] (events)", "事件 Array：{title, detail?, day(0..6), start(小时浮点), end(小时浮点), tone?}；tone 支持 neutral/info/success/warning/danger/violet/teal/rose/accent 或 0..8"],
				["args[3] (opts)", "可选选项字典，见下"],
				["opts.start_hour / end_hour", "显示的起止小时，默认 7 / 21（end_hour 须大于 start_hour）"],
				["opts.hour_height / height", "每小时像素高度（默认 52）与滚动网格高度 cui_size（默认 460）"],
				["opts.read_only / plain", "read_only 只读（事件仍可点击激活）；plain 去掉外框背景与边框"],
				["opts.reset / opts.sync", "传 true 的当前帧从 args[2] 重新同步初始事件位置；也可在非绘制期调用 view.clear_state(\"<id>:week_cal\") 清除"],
				["返回值", "Dictionary：{activated: int(-1 无), index: int(同 activated), moved: bool(本帧有拖动修改), changed: bool, events: Array(含最新 day/start/end 的当前事件数据)}"],
			],
		},
		"month_calendar": {
			"intro": "月历视图展示整月日期网格与每天的事件条（全天事件为色条，单日定时事件在左侧显示时间）。支持左右切换月份、回到今天、点击选择日期、双击日期请求新建事件；开启 movable 后可直接把事件拖到其他日期格子（窄屏紧凑网格自动禁用拖拽）。当前显示月份、选中日期与事件列表均由 C++ 按 id 跨帧持久化。",
			"code": "var r = cui_call(\"month_calendar\", [\"mc1\", {\"year\": 2027, \"month\": 1}, [{\"title\": \"发布\", \"start\": {\"year\": 2027, \"month\": 1, \"day\": 15}, \"all_day\": true, \"tone\": \"accent\"}], {\"cell_height\": 80, \"movable\": true}])\nprint(r[\"month\"], r[\"selected\"])",
			"opts": [
				["args[0] (id)", "组件唯一 id，派生持久化键 <id>:month_cal"],
				["args[1] (month)", "初始显示月份字典 {year, month, day}（初始化后 day 按 1 处理；不传用今天）"],
				["args[2] (events)", "事件 Array：{title, start:{year,month,day}, end?（不填或更早视为单日）, time?（小时浮点如 9.5=9:30）, all_day?, tone?}；元素总数变化会自动重新同步"],
				["args[3] (opts)", "可选选项字典"],
				["opts.selected", "初始选中日期 {year, month, day}（不传为未选中）；选中结果也在返回值 selected 中"],
				["opts.first_weekday / day_names / month_names", "first_weekday 0=周一..6=周日；day_names 为 7 个短名（周一在前），month_names 为 12 个名称（一月在前）"],
				["opts.cell_height / hour12 / today", "格子高度（默认 104，窄屏 46）；hour12 用 12 小时制；today 自定义“今天”日期"],
				["opts.movable / manual_move", "movable 允许拖动事件移期（默认 true）；handler 默认自动把 moved_days 应用到持久事件日期上，若传 manual_move=true 则由调用方自行处理"],
				["opts.reset / opts.sync", "传 true 的当前帧重置月份、选中日期和事件回初始参数"],
				["返回值", "Dictionary：{event(点击的事件下标或 -1), day_clicked, day_activated, month_changed, moved(移期事件下标或 -1), moved_days, month, selected, changed}"],
			],
		},
		"range_calendar": {
			"intro": "范围日历以内联网格展示 1 或 2 个月份，用户先点起始日、再点结束日完成一次区间选择，悬停时实时预览将选中的范围。再次点击会从新的起点重新开始。范围结构保存在 C++ 中（零日期 year=0 表示尚未选择），支持用 reset 参数恢复初始范围。",
			"code": "var r = cui_call(\"range_calendar\", [\"rc1\", {\"start\": {\"year\": 2027, \"month\": 1, \"day\": 5}, \"end\": {\"year\": 2027, \"month\": 1, \"day\": 12}}, 2])\nprint(r[\"start\"], r[\"end\"], r[\"changed\"])",
			"opts": [
				["args[0] (id)", "组件唯一 id，派生持久化键 <id>:range_cal"],
				["args[1] (range)", "初始范围字典 {start: {year,month,day}, end: {year,month,day}}；year=0 或空字典表示未选"],
				["args[2] (months)", "并排显示的月数：1 或 2（默认 2，越界自动钳制）"],
				["args[3] (opts)", "可选附加字典，支持 {\"reset\": true} 或 {\"sync\": true} 当帧重置范围"],
				["返回值", "Dictionary：{changed: bool, range: {start, end}, start: {year,month,day}, end: {year,month,day}}"],
			],
		},
		"date_range_picker": {
			"intro": "日期范围选择器是一个带日历图标和范围文字的下拉输入框，点击后弹出包含快捷预设（今天、昨天、最近 7 天等）与双月/单月范围日历的浮层。选定完整区间后浮层自动关闭。与原生 date_picker（单日）不同，它管理 start/end 两个日期。",
			"code": "var r = cui_call(\"date_range_picker\", [\"drp1\", {\"start\": {\"year\": 2027, \"month\": 3, \"day\": 1}}, {\"label\": \"报表区间\", \"width\": 300, \"no_presets\": false}])\nprint(r[\"start\"], r[\"end\"])",
			"opts": [
				["args[0] (id)", "下拉框唯一 id，派生持久化键 <id>:range_picker"],
				["args[1] (range)", "初始范围 {start: {year,month,day}, end: {year,month,day}}；start 或 end 可只给一个"],
				["args[2] (opts)", "选项字典"],
				["opts.label / placeholder", "输入框上方标签（不传不显示标签）；未选范围时的占位文字（默认 Pick a date range）"],
				["opts.width / no_presets", "输入框宽度 cui_size（默认 280）；no_presets=true 隐藏左侧预设列表"],
				["opts.reset / opts.sync", "当帧把范围重置为 args[1] 初始值"],
				["返回值", "Dictionary：{changed: bool, range: {start, end}, start: {year,month,day}, end: {year,month,day}}"],
			],
		},
		"gantt": {
			"intro": "甘特图左侧为任务与负责人列表，右侧为可横向滚动的日期时间轴，绘制任务条、完成度、依赖连线、里程碑菱形与今日标记线。任务条可整体拖动改期，拖动左右两端调整起止日期；键盘聚焦后方向键移动（Shift+方向键调整时长）。C 返回被点击/键盘激活的任务下标（只读模式也会返回激活项），拖动修改后的日期保存在 C++ 持久状态中并随返回值一起给出。",
			"code": "var origin = cui_call(\"date_today\", [])\nvar tasks = [{\"name\": \"需求评审\", \"owner\": \"林\", \"start\": 0, \"end\": 5, \"progress\": 0.8, \"state\": \"active\"}]\nvar r = cui_call(\"gantt\", [\"gt1\", tasks, origin, 21, {\"day_width\": 24, \"today\": 5}])\nprint(r[\"activated\"])",
			"opts": [
				["args[0] (id)", "组件唯一 id，派生持久化键 <id>:gantt"],
				["args[1] (tasks)", "任务 Array：{name, owner?（显示首字母头像）, start(相对 origin 天数偏移), end(结束偏移，长度=end-start), progress?(0..1), tone?, depends_on?(-1 无), milestone?(bool), state?(0..3 或 auto/done/active/planned)}"],
				["args[2] (origin)", "时间轴第 0 天对应的日期 {year, month, day}（也接受纪元天数 int）"],
				["args[3] (days)", "时间轴总天数（默认 28，范围 1..3660）；若此处直接传 Dictionary 则视为 opts 并从 opts.days 读取天数"],
				["args[4] (opts)", "选项字典"],
				["opts.day_width / row_height / height", "每天像素宽度（默认 30）、每行像素高度（默认 40）、组件高度 cui_size"],
				["opts.today", "相对 origin 的今天天数偏移，画“今天”竖线与徽标；仅当值 > 0 时绘制（0 表示不画）"],
				["opts.read_only / plain", "read_only 禁止拖动和键盘改期（仍可激活任务）；plain 无外框表面"],
				["opts.reset / opts.sync", "当帧把各任务 start/end/progress 重置回 args[1] 传入值"],
				["返回值", "Dictionary：{activated(激活任务下标或 -1), index, moved(本帧是否有改期), changed, origin, days, tasks: Array(每项含最新 start, end, start_date, end_date, progress, milestone)}"],
			],
		},
		"timeline_item": {
			"intro": "时间线节点用于绘制发布记录、审批流或操作历史中的单个节点：左侧为带图标的圆形徽章与下方连接线，右侧为标题、右侧时间戳和说明文字。连续调用多个 timeline_item 即可拼成一条纵向时间线，最后一个节点传 last=true 去掉下方连接线并收紧间距。本组件无 begin/end 配对，也不是一个独立外框容器。",
			"code": "cui_call(\"timeline_item\", [\"合并到主分支\", {\"time\": \"10:30\", \"icon\": \"circle_check\", \"tone\": \"success\", \"description\": \"CI 检查通过\"}])\ncui_call(\"timeline_item\", [\"发布 v1.4\", {\"time\": \"刚刚\", \"icon\": \"zap\", \"tone\": \"accent\", \"last\": true}])",
			"opts": [
				["args[0] (title)", "节点标题字符串"],
				["args[1] (opts)", "选项字典"],
				["opts.time / description", "time 为标题右侧的弱色时间文字；description 为标题下方的说明段落"],
				["opts.icon / tone", "icon 支持图标名如 circle_check / clock / zap / calendar / star / sparkles（默认圆点）；tone 设置圆点主题色"],
				["opts.last", "最后一个节点传 true：隐藏下方连接线、去掉底部间距"],
				["返回值", "bool（正常绘制返回 true；不在 UI 构建帧内返回 nil）"],
			],
		},
		"date_utils": {
			"intro": "纯日期算法工具三件套：date_today 返回本机时区的今天日期；date_to_days 把年月日换算为自 1970-01-01 起的天数（可正可负，常用于日期加减与星期推算，周一为 0 的星期下标公式为 (days + 3) % 7）；date_from_days 做反向换算。这三个函数都不依赖 UI 上下文或绘制帧，随时可直接调用。",
			"code": "var t = cui_call(\"date_today\", [])\nvar n = cui_call(\"date_to_days\", [t])\nvar next_week = cui_call(\"date_from_days\", [n + 7])\nprint(t, next_week)",
			"opts": [
				["date_today()", "无参数，返回 {year: int, month: 1..12, day: 1..31} 本地今天日期"],
				["date_to_days(date)", "参数为 {year, month, day} 字典（year<=0 返回 0）；返回相对 1970-01-01 的整数天数"],
				["date_from_days(days)", "参数为整数天数；返回 {year, month, day} 字典"],
			],
		},
		"cropper": {
			"intro": "图像裁剪在深色画布上显示整张图片与可调裁剪框，支持拖动框体移动位置、拖动四边/四角缩放选区，或在空白处重新框选。支持锁定宽高比（aspect）和圆形头像遮罩（round，自动 1:1），键盘聚焦后方向键每次移动 1 像素（Shift 加速为 10 像素）。图片参数可直接传 Godot Image 对象、图片文件路径字符串或纹理句柄整数。",
			"code": "var r = cui_call(\"cropper\", [\"crop1\", image_or_path, {\"x\": 40, \"y\": 30, \"w\": 200, \"h\": 150}, {\"aspect\": 1.0, \"height\": 320}])\nprint(r[\"crop\"])",
			"opts": [
				["args[0] (id)", "裁剪器唯一 id，派生持久化键 <id>:crop_rect"],
				["args[1] (source)", "Godot Image 对象、图片路径字符串或原始 cui_texture int；Image/路径会被自动转纹理并按对象/路径缓存，尺寸自动取自图片"],
				["args[2] (crop)", "初始裁剪框 {x, y, w, h}（图像像素坐标，也支持 Rect2 或 [x,y,w,h]）；全 0 或空字典 {} 时 CUI 自动按 aspect 居中适配"],
				["args[3] (opts)", "选项字典"],
				["opts.width / height", "画布尺寸 cui_size（默认宽度自适应、高度 360）；注意这里 height 也是 cui_size"],
				["opts.aspect / round / min_size", "aspect 裁剪框宽高比（0 为自由比例）；round 圆形遮罩（强制 1:1）；min_size 最小边长像素（默认 16）"],
				["opts.image_w / opts.image_h", "仅当 source 传原始纹理句柄 int 时指定图片像素尺寸；传 Image/路径时自动获取"],
				["opts.reset / opts.sync", "当帧重置裁剪框为 args[2] 初始值；也可在非绘制期 view.clear_state(\"<id>:crop_rect\")"],
				["返回值", "Dictionary：{changed: bool(本帧裁剪框变化), crop: {x, y, w, h}, image_w: int, image_h: int}"],
			],
		},
		"image_compare": {
			"intro": "图像对比把修改前（before）与修改后（after）两张图片叠放在同一画框内，用一条可拖动的白色分割手柄展示前后差异。支持鼠标拖动分割线、聚焦后左右方向键以 5% 步进微调；图片按宽度/高度填充裁切而不拉伸。分割位置保存在 <id>:compare_pos 浮点状态中，每帧传初始值不会重置已拖动的位置。",
			"code": "var r = cui_call(\"image_compare\", [\"cmp1\", before_img, after_img, 0.5, {\"width\": 520, \"height\": 300, \"before_label\": \"原版\", \"after_label\": \"新版\"}])\nprint(r[\"pos\"])",
			"opts": [
				["args[0] (id)", "对比器唯一 id，位置状态键为 <id>:compare_pos"],
				["args[1] (before) / args[2] (after)", "左右/前后两张图：Godot Image、路径字符串或纹理句柄 int"],
				["args[3] (pos_init)", "初始分割线位置 0..1（默认 0.5）；也可在此位置直接传 opts 字典"],
				["args[4] (opts)", "选项字典"],
				["opts.width / height", "width 为 cui_size（默认 fill）；height 为 float 像素（默认 280）"],
				["opts.before_label / after_label", "左上角与右上角角标文字（默认 Before / After）"],
				["opts.aspect", "图片宽高比 width/height（用于填充裁切，默认 0 时按组件框）"],
				["opts.reset / opts.sync", "当帧把分割线位置重置为初始 pos_init（也可用 view.clear_state(\"<id>:compare_pos\")）"],
				["返回值", "Dictionary：{changed: bool, value: float(当前 pos), pos: float(0..1)}"],
			],
		},
		"kv_editor": {
			"intro": "键值编辑器编辑一组键值对（典型用于 HTTP 请求头、URL 查询参数、环境变量），每行带启用复选框、键输入框（自动提示空格或重复键问题）、值输入框、密文锁切换与删除按钮；底部预留一个空白新行，输入文字即自动添加一对。C 接口原地修改字符数组与 count，封装层把 pairs 缓冲区按 id 跨帧持久化在 ext_structs 中，保证连续输入与光标位置不被外部静态数组覆盖。",
			"code": "var r = cui_call(\"kv_editor\", [\"kv1\", [{\"key\": \"Accept\", \"value\": \"application/json\"}], 16, {\"width\": 540}])\nfor p in r[\"pairs\"]:\n\tprint(p[\"key\"], p[\"value\"])",
			"opts": [
				["args[0] (id)", "编辑器唯一 id，持久化键为 <id>:kv_pairs（存于 ext_structs）"],
				["args[1] (pairs)", "初始键值对 Array：{key, value, enabled?(默认 true), secret?(默认 false)}；键最长 63 字节、值最长 255 字节"],
				["args[2] (capacity)", "最大键值对容量（含新增空间，默认 max(数组长度+8, 8)，范围 1..1024）；也可直接传 opts 字典"],
				["args[3] (opts)", "选项字典"],
				["opts.key_placeholder / value_placeholder", "键/值输入框占位文字（默认 Key / Value）"],
				["opts.no_toggles / no_secrets / read_only", "no_toggles 隐藏启用复选框；no_secrets 隐藏密文锁按钮；read_only 只读"],
				["opts.width / capacity", "整体宽度 cui_size（默认 fill）；capacity 也可写在 opts 里"],
				["opts.reset / opts.sync", "当帧清空内部编辑内容并从 args[1] 重新载入；也可在非绘制期 view.clear_state(\"<id>:kv_pairs\")"],
				["返回值", "Dictionary：{changed: bool, count: int(当前有效对数), capacity: int, pairs: Array(每项 {key, value, enabled, secret})}"],
			],
		},
		"http_path_utils": {
			"intro": "本页汇集清单中的三个纯工具函数：http_method_name 把 0..6 的 CUI_HTTP_* 枚举映射为 GET/POST 等字符串；http_reason 把 HTTP 状态码（如 404）映射为标准原因短语（Not Found）；path_has_extension 检查文件路径扩展名是否命中过滤串（常用于拖放文件过滤）。它们都不需要 ui 或绘制帧，返回纯字符串或布尔值。",
			"code": "var m = cui_call(\"http_method_name\", [0])\nvar rsn = cui_call(\"http_reason\", [404])\nvar ok = cui_call(\"path_has_extension\", [\"cover.png\", \"png;jpg;pdf\"])\nprint(m, rsn, ok)",
			"opts": [
				["http_method_name(method)", "参数 int 0..6 对应 CUI_HTTP_GET/POST/PUT/PATCH/DELETE/HEAD/OPTIONS；返回大写方法名，越界返回 \"\""],
				["http_reason(status)", "参数 int HTTP 状态码（如 200、404、500）；返回英文原因短语，未知返回 \"\""],
				["path_has_extension(path, accept)", "path 完整路径或文件名；accept 为扩展名列表（支持 ';'、','、空格分隔及 '.'、'*' 前缀如 \"png;jpg\" 或 \"*.png\"）；accept 为空返回 true"],
				["返回值", "分别为 String 与 bool；均不修改 CUI 状态"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	match page_id:
		"week_calendar":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var wd = (td + 3) % 7
			var monday = view.cui_call("date_from_days", [td - wd])
			var evs := [
				{"title": "产品晨会", "detail": "A 会议室", "day": 0, "start": 9.5, "end": 10.25, "tone": "info"},
				{"title": "UI 走查", "detail": "设计系统对齐", "day": 1, "start": 11.0, "end": 12.0, "tone": "violet"},
				{"title": "版本联调", "detail": "前后端接口", "day": 2, "start": 13.0, "end": 15.5, "tone": "success"},
				{"title": "架构评审", "detail": "草稿评审", "day": 2, "start": 14.0, "end": 16.0, "tone": "warning"},
				{"title": "客户演示", "detail": "线上会议", "day": 3, "start": 10.0, "end": 11.5, "tone": "rose"},
				{"title": "发布窗口", "day": 4, "start": 16.0, "end": 17.5, "tone": "accent"},
			]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("重置事件位置###sched_wk_reset", {"variant": "outline", "size": "sm"}):
				_resets["week"] = true
			view.secondary("拖动事件条移动/跨天，拖底部边缘改时长")
			view.row_end()
			var opts := {"start_hour": 8.0, "end_hour": 19.0, "hour_height": 40.0, "height": 420, "reset": _take_reset("week")}
			var r = view.cui_call("week_calendar", ["demo_sched_week", monday, evs, opts])
			var last_info := "点击事件可激活，当前无激活项"
			if int(r["activated"]) >= 0:
				last_info = "本帧激活事件 #%d：%s" % [int(r["activated"]), str(evs[int(r["activated"])]["title"])]
			view.secondary(last_info + " · 事件数: %d" % r["events"].size())

		"month_calendar":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var month_dict = {"year": today_d["year"], "month": today_d["month"], "day": 1}
			var d_minus = view.cui_call("date_from_days", [td - 1])
			var d_plus2 = view.cui_call("date_from_days", [td + 2])
			var d_plus3 = view.cui_call("date_from_days", [td + 3])
			var evs := [
				{"title": "迭代冲刺", "start": today_d, "end": d_plus3, "all_day": true, "tone": "accent"},
				{"title": "昨日复盘", "start": d_minus, "all_day": true, "tone": "teal"},
				{"title": "设计评审", "start": today_d, "time": 10.0, "tone": "violet"},
				{"title": "版本发布", "start": d_plus2, "all_day": true, "tone": "success"},
				{"title": "社区直播", "start": d_plus3, "time": 19.5, "tone": "rose"},
			]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("重置月历###sched_mc_reset", {"variant": "outline", "size": "sm"}):
				_resets["month"] = true
			view.secondary("拖动事件可跨天移动 · 双击日期触发新建")
			view.row_end()
			var opts := {"cell_height": 66.0, "first_weekday": 0, "movable": true, "day_names": ["一", "二", "三", "四", "五", "六", "日"], "reset": _take_reset("month")}
			var r = view.cui_call("month_calendar", ["demo_sched_month", month_dict, evs, opts])
			var sel = r["selected"]
			var mon = r["month"]
			view.secondary("显示月份: %d-%02d · 选中: %d-%02d-%02d · 移期事件: %d (%d 天)" % [int(mon["year"]), int(mon["month"]), int(sel["year"]), int(sel["month"]), int(sel["day"]), int(r["moved"]), int(r["moved_days"])])

		"range_calendar":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var s = view.cui_call("date_from_days", [td])
			var e = view.cui_call("date_from_days", [td + 6])
			var ropts := {}
			if _take_reset("rcal"):
				ropts["reset"] = true
			var r = view.cui_call("range_calendar", ["demo_sched_rcal", {"start": s, "end": e}, 2, ropts])
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("重置为一周###sched_rc_reset", {"variant": "outline", "size": "sm"}):
				_resets["rcal"] = true
			view.secondary("起始 %s ～ 结束 %s" % [_fmt_d(r["start"]), _fmt_d(r["end"])])
			view.row_end()

		"date_range_picker":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var s = view.cui_call("date_from_days", [td - 7])
			var e = view.cui_call("date_from_days", [td])
			var dopts := {"label": "数据报表日期区间", "placeholder": "点击选择起止日期", "width": 320, "no_presets": false}
			dopts["reset"] = _take_reset("drp")
			var r = view.cui_call("date_range_picker", ["demo_sched_drp", {"start": s, "end": e}, dopts])
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("重置区间###sched_drp_reset", {"variant": "outline", "size": "sm"}):
				_resets["drp"] = true
			view.secondary("当前范围：%s 至 %s" % [_fmt_d(r["start"]), _fmt_d(r["end"])])
			view.row_end()
			view.secondary("提示：点击上方输入框打开弹出日历；点选预设项或两个完整日期后自动收起。")

		"gantt":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var origin = view.cui_call("date_from_days", [td - 4])
			var tasks := [
				{"name": "需求梳理", "owner": "林溪", "start": 0, "end": 5, "progress": 1.0, "state": "done"},
				{"name": "视觉与原型", "owner": "苏禾", "start": 4, "end": 11, "progress": 0.65, "state": "active", "depends_on": 0},
				{"name": "核心开发", "owner": "陈默", "start": 10, "end": 20, "progress": 0.3, "state": "active", "depends_on": 1},
				{"name": "回归测试", "owner": "周舟", "start": 20, "end": 26, "progress": 0.0, "state": "planned", "depends_on": 2},
				{"name": "正式发布", "owner": "林溪", "start": 27, "end": 28, "milestone": true, "depends_on": 3},
			]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("重置排期###sched_gantt_reset", {"variant": "outline", "size": "sm"}):
				_resets["gantt"] = true
			view.secondary("拖动任务条改期 · 拖动两端调起止")
			view.row_end()
			var opts := {"day_width": 20.0, "row_height": 38.0, "height": 280, "today": 4, "reset": _take_reset("gantt")}
			var r = view.cui_call("gantt", ["demo_sched_gantt", tasks, origin, 32, opts])
			var msg := "点击任意任务查看激活下标（当前: %d）" % int(r["activated"])
			if int(r["activated"]) >= 0 and int(r["activated"]) < r["tasks"].size():
				var t = r["tasks"][int(r["activated"])]
				msg = "任务「%s」: %s → %s" % [str(t["name"]), _fmt_d(t["start_date"]), _fmt_d(t["end_date"])]
			view.secondary(msg)

		"timeline_item":
			view.box_begin({"dir": "column", "width": 540, "gap": 2, "pad": 12, "bg": "surface", "border": 1, "border_color": "border", "radius": 12})
			view.cui_call("timeline_item", ["提交 Pull Request", {"time": "昨天 16:20", "icon": "send", "tone": "info", "description": "feat/calendar: 新增周历拖拽与月历事件条"}])
			view.cui_call("timeline_item", ["代码评审通过", {"time": "昨天 18:05", "icon": "circle_check", "tone": "success", "description": "2 位审阅者批准，CI 流水线全部绿灯"}])
			view.cui_call("timeline_item", ["合并至 main 分支", {"time": "今天 09:12", "icon": "zap", "tone": "accent", "description": "生成预发布构建包 v2.7.0-rc.3"}])
			view.cui_call("timeline_item", ["灰度发布 10%", {"time": "今天 14:00", "icon": "clock", "tone": "warning", "description": "监控错误率与崩溃指标，2 小时后全量"}])
			view.cui_call("timeline_item", ["全量发布里程碑", {"time": "计划中", "icon": "star", "tone": "violet", "last": true, "description": "完成后将在此标记最后一个节点（无连接线）"}])
			view.box_end()
			view.secondary("timeline_item 每次调用绘制一行；连续调用即组成纵向时间线，最后一个节点传 last: true。")

		"date_utils":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var target_days = td + _util_offset
			var target = view.cui_call("date_from_days", [target_days])
			var roundtrip = view.cui_call("date_to_days", [target])
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("-30 天", {"variant": "outline", "size": "sm"}):
				_util_offset -= 30
			if view.button("-1 天", {"variant": "secondary", "size": "sm"}):
				_util_offset -= 1
			if view.button("回到今天", {"variant": "primary", "size": "sm"}):
				_util_offset = 0
			if view.button("+1 天", {"variant": "secondary", "size": "sm"}):
				_util_offset += 1
			if view.button("+30 天", {"variant": "outline", "size": "sm"}):
				_util_offset += 30
			view.row_end()
			view.separator()
			view.label("今天（date_today）：%s" % _fmt_d(today_d))
			view.label("今天纪元天数（date_to_days）：%d · 本周一纪元天数：%d" % [int(td), int(td - (td + 3) % 7)])
			view.label("偏移 %d 天后（date_from_days）：%s（星期索引 Mon=0: %d）" % [_util_offset, _fmt_d(target), (roundtrip + 3) % 7])
			view.code("var t = cui_call(\"date_today\", [])\nvar n = cui_call(\"date_to_days\", [t])\nvar d = cui_call(\"date_from_days\", [n + 7])")

		"cropper":
			_ensure_images()
			var labels := [
				["16:9 横幅", 16.0 / 9.0, false],
				["1:1 方图", 1.0, false],
				["4:3 经典", 4.0 / 3.0, false],
				["圆形头像", 1.0, true],
				["自由比例", 0.0, false],
			]
			view.row_begin({"width": 560, "gap": 6, "wrap": true, "align": "center"})
			for item in labels:
				if view.button(str(item[0]), {"variant": "primary" if _crop_round == bool(item[2]) and abs(_crop_aspect - float(item[1])) < 0.01 else "secondary", "size": "sm"}):
					_crop_aspect = float(item[1])
					_crop_round = bool(item[2])
			if view.button("重置框###sched_crop_reset", {"variant": "outline", "size": "sm"}):
				_resets["crop"] = true
			view.row_end()
			var opts := {"width": 560, "height": 330, "aspect": _crop_aspect, "round": _crop_round, "reset": _take_reset("crop")}
			var r = view.cui_call("cropper", ["demo_sched_crop", _img_before, {"x": 80, "y": 50, "w": 260, "h": 190}, opts])
			var c = r["crop"]
			view.secondary("裁剪区域（像素）：x=%.1f, y=%.1f, w=%.1f, h=%.1f · 原图 %d×%d" % [float(c["x"]), float(c["y"]), float(c["w"]), float(c["h"]), int(r["image_w"]), int(r["image_h"])])

		"image_compare":
			_ensure_images()
			var r = view.cui_call("image_compare", ["demo_sched_compare", _img_before, _img_after, 0.5, {"width": 560, "height": 340, "before_label": "方案 A · 冷色调", "after_label": "方案 B · 暖色调", "aspect": 1.5, "reset": _take_reset("compare")}])
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.label("分割线位置：%d%%" % int(round(float(r["pos"]) * 100.0)))
			if view.button("移到中间###sched_cmp_mid", {"variant": "outline", "size": "sm"}):
				_resets["compare"] = true
			view.secondary("在图片上左右拖动白色手柄，或点击聚焦后按左右方向键")

		"kv_editor":
			var init_pairs := [
				{"key": "Host", "value": "api.example.com", "enabled": true},
				{"key": "Accept", "value": "application/json", "enabled": true},
				{"key": "Authorization", "value": "Bearer sk-live-123456", "enabled": true, "secret": true},
				{"key": "X-Debug", "value": "0", "enabled": false},
			]
			var opts := {"width": 560, "key_placeholder": "Header 名称", "value_placeholder": "Header 值", "reset": _take_reset("kv")}
			var r = view.cui_call("kv_editor", ["demo_sched_kv", init_pairs, 12, opts])
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.badge("共 %d 对" % int(r["count"]), {"tone": "accent"})
			if view.button("重置键值对###sched_kv_reset", {"variant": "outline", "size": "sm"}):
				_resets["kv"] = true
			view.secondary("锁图标可切换密文，复选框控制启用，底部空行可直接新增")
			view.row_end()
			var lines := PackedStringArray()
			for p in r["pairs"]:
				if bool(p["enabled"]):
					lines.append(str(p["key"]) + ": " + ("••••••" if bool(p["secret"]) else str(p["value"])))
			view.code("\n".join(lines))

		"http_path_utils":
			view.secondary("HTTP 方法与状态短语（http_method_name / http_reason）")
			view.row_begin({"width": 560, "gap": 6, "wrap": true})
			var m_names := ["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"]
			for mi in range(m_names.size()):
				if view.button(m_names[mi], {"variant": "primary" if _http_method == mi else "outline", "size": "sm"}):
					_http_method = mi
			view.row_end()
			view.row_begin({"width": 560, "gap": 6, "wrap": true})
			for code_v in [200, 201, 301, 400, 401, 404, 429, 500, 502, 999]:
				if view.button(str(code_v), {"variant": "secondary" if _http_status == code_v else "ghost", "size": "sm"}):
					_http_status = code_v
			view.row_end()
			var mname = view.cui_call("http_method_name", [_http_method])
			var reason = view.cui_call("http_reason", [_http_status])
			view.code("%s %s/1.1  →  状态码 %d %s" % [str(mname), "resource", _http_status, str(reason)])
			view.separator()
			view.secondary("扩展名过滤（path_has_extension）· accept 为 \"png;jpg;webp\"")
			view.row_begin({"width": 560, "gap": 6, "wrap": true, "align": "center"})
			for p in ["avatar.png", "banner.jpg", "photo.webp", "report.pdf", "archive.tar.gz", "README"]:
				if view.button(p, {"variant": "secondary" if _probe_path == p else "ghost", "size": "sm"}):
					_probe_path = p
			view.row_end()
			var ok = view.cui_call("path_has_extension", [_probe_path, "png;jpg;webp"])
			view.code("path_has_extension(\"%s\", \"png;jpg;webp\") = %s" % [_probe_path, str(ok)])

func _take_reset(key: String) -> bool:
	var v := bool(_resets.get(key, false))
	_resets[key] = false
	return v

func _fmt_d(d) -> String:
	if d is Dictionary:
		return "%04d-%02d-%02d" % [int(d.get("year", 0)), int(d.get("month", 0)), int(d.get("day", 0))]
	return str(d)

func _ensure_images() -> void:
	if _img_built:
		return
	_img_built = true
	var w := 480
	var h := 320
	_img_before = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_img_after = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var v := float(y) / float(h)
		for x in range(w):
			var u := float(x) / float(w)
			var dx1 := (x - 140.0) / 56.0
			var dy1 := (y - 88.0) / 56.0
			var dx2 := (x - 340.0) / 72.0
			var dy2 := (y - 100.0) / 72.0
			var c1 := Color(0.22 + 0.32 * v, 0.48 + 0.22 * (1.0 - v), 0.90 - 0.2 * v).lerp(Color(0.88, 0.93, 0.97), v * 0.7)
			if dx1 * dx1 + dy1 * dy1 < 1.0:
				c1 = Color(1.0, 0.87, 0.42)
			if v > 0.68 + 0.06 * sin(u * 12.0):
				c1 = Color(0.17, 0.43 + 0.08 * v, 0.38)
			if v > 0.80 + 0.04 * cos(u * 18.0):
				c1 = Color(0.12, 0.30, 0.28)
			_img_before.set_pixel(x, y, c1)
			var c2 := Color(0.78 + 0.16 * v, 0.34 + 0.24 * v, 0.22 + 0.22 * v).lerp(Color(1.0, 0.86, 0.68), v)
			if dx2 * dx2 + dy2 * dy2 < 1.0:
				c2 = Color(1.0, 0.96, 0.82)
			if v > 0.64 + 0.07 * cos(u * 9.0):
				c2 = Color(0.44, 0.21, 0.31)
			if v > 0.80 + 0.05 * sin(u * 15.0):
				c2 = Color(0.26, 0.12, 0.20)
			_img_after.set_pixel(x, y, c2)
