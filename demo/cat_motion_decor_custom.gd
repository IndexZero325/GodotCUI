extends RefCounted

# 动效、装饰与画布域：清单 25 个 C API 中 canvas/canvas_ex 由核心注册，其余 23 个全部封装为短名。
# 页面共 22 个：canvas 综合页 + 13 个独立绘制原语页 + push_clip/pop_clip 裁剪页 + 7 个文字动效/装饰页。

var _demo_image: Image = null
var _tw_restart := 0
var _reveal_idx := 0
var _spot_beam := true
var _lc_no_glide := false

const REVEAL_TEXTS := [
	"CUI 把复杂的视觉效果收敛成一行声明式调用，让桌面界面兼具性能与表现力。",
	"Every word arrives on its own beat, rising softly into place before settling down.",
	"即时模式界面也可以有细腻的节奏：首次出现或文本改变时，词语依次淡入并上浮。",
]

func category_name() -> String:
	return "动效、装饰与画布"

func items() -> Array:
	return [
		{"id": "canvas", "cat": "动效、装饰与画布", "title": "自定义画布 canvas", "method": "canvas", "brief": "承载 paint 回调并返回交互信息的画布", "methods": ["canvas", "canvas_ex"]},
		{"id": "draw_rect", "cat": "动效、装饰与画布", "title": "圆角矩形 draw_rect", "method": "draw_rect", "brief": "纯色填充与四角独立圆角矩形", "methods": ["draw_rect"]},
		{"id": "draw_rect_border", "cat": "动效、装饰与画布", "title": "描边矩形 draw_rect_border", "method": "draw_rect_border", "brief": "同时绘制填充与边框的圆角矩形", "methods": ["draw_rect_border"]},
		{"id": "draw_rect_gradient", "cat": "动效、装饰与画布", "title": "渐变矩形 draw_rect_gradient", "method": "draw_rect_gradient", "brief": "上下双色垂直渐变圆角矩形", "methods": ["draw_rect_gradient"]},
		{"id": "draw_shadow", "cat": "动效、装饰与画布", "title": "柔和阴影 draw_shadow", "method": "draw_shadow", "brief": "高斯柔化阴影与扩散偏移控制", "methods": ["draw_shadow"]},
		{"id": "draw_circle", "cat": "动效、装饰与画布", "title": "圆形 draw_circle", "method": "draw_circle", "brief": "实心圆点、圆环节点与装饰圆", "methods": ["draw_circle"]},
		{"id": "draw_arc", "cat": "动效、装饰与画布", "title": "圆弧 draw_arc", "method": "draw_arc", "brief": "指定起止弧度与线宽的圆弧", "methods": ["draw_arc"]},
		{"id": "draw_line", "cat": "动效、装饰与画布", "title": "直线 draw_line", "method": "draw_line", "brief": "两点之间的抗锯齿线段", "methods": ["draw_line"]},
		{"id": "draw_polyline", "cat": "动效、装饰与画布", "title": "折线 draw_polyline", "method": "draw_polyline", "brief": "开放或闭合的多段折线与曲线", "methods": ["draw_polyline"]},
		{"id": "draw_polygon", "cat": "动效、装饰与画布", "title": "凸多边形 draw_polygon", "method": "draw_polygon", "brief": "带抗锯齿边缘的实心凸多边形", "methods": ["draw_polygon"]},
		{"id": "draw_text", "cat": "动效、装饰与画布", "title": "画布文字 draw_text", "method": "draw_text", "brief": "在指定窗口点位置绘制单行文字", "methods": ["draw_text"]},
		{"id": "draw_icon", "cat": "动效、装饰与画布", "title": "画布图标 draw_icon", "method": "draw_icon", "brief": "在矩形内居中绘制 Lucide 图标", "methods": ["draw_icon"]},
		{"id": "draw_emoji", "cat": "动效、装饰与画布", "title": "画布表情 draw_emoji", "method": "draw_emoji", "brief": "在矩形内绘制彩色或字体 Emoji", "methods": ["draw_emoji"]},
		{"id": "draw_image", "cat": "动效、装饰与画布", "title": "画布贴图 draw_image", "method": "draw_image", "brief": "绘制纹理句柄或 Image 并支持 UV 裁剪", "methods": ["draw_image"]},
		{"id": "push_clip", "cat": "动效、装饰与画布", "title": "裁剪区域 push_clip", "method": "push_clip", "brief": "push/pop 成对限制绘制可见范围", "methods": ["push_clip", "pop_clip"]},
		{"id": "gradient_text", "cat": "动效、装饰与画布", "title": "渐变文字 gradient_text", "method": "gradient_text", "brief": "左右双色渐变并可漂移的文字", "methods": ["gradient_text"]},
		{"id": "shimmer_text", "cat": "动效、装饰与画布", "title": "微光文字 shimmer_text", "method": "shimmer_text", "brief": "高光扫过的加载与思考中文本", "methods": ["shimmer_text"]},
		{"id": "typewriter", "cat": "动效、装饰与画布", "title": "打字机 typewriter", "method": "typewriter", "brief": "流式追加友好、可带光标闪烁的打字效果", "methods": ["typewriter"]},
		{"id": "text_reveal", "cat": "动效、装饰与画布", "title": "逐词浮现 text_reveal", "method": "text_reveal", "brief": "词语依次淡入上浮的入场动效", "methods": ["text_reveal"]},
		{"id": "word_rotate", "cat": "动效、装饰与画布", "title": "单词轮换 word_rotate", "method": "word_rotate", "brief": "定时滚动切换且宽度自适应的词组", "methods": ["word_rotate"]},
		{"id": "spotlight", "cat": "动效、装饰与画布", "title": "聚光灯卡片 spotlight", "method": "spotlight_begin", "brief": "跟随指针的柔光与边缘流光容器", "methods": ["spotlight_begin", "spotlight_end"]},
		{"id": "live_cursors", "cat": "动效、装饰与画布", "title": "实时光标 live_cursors", "method": "live_cursors", "brief": "多人协作指针、名牌与气泡滑行动画", "methods": ["live_cursors"]},
	]

func docs() -> Dictionary:
	return {
		"canvas": {
			"intro": "canvas 在布局中占据指定大小的矩形区域，并在 cui_end_frame 的布局后 paint 阶段调用 GDScript 回调，让你用 draw_* 原语自由绘制。canvas 与 canvas_ex 由核心已注册（本页只在 methods 中引用，不重复注册），其中 canvas_ex 的 opts 支持 focusable 与 component_input。返回值包含画布矩形、悬停/按下/点击状态与相对画布的鼠标坐标。",
			"code": "var paint = func(info):\n    # info = {x, y, w, h, id}，为窗口逻辑点坐标\n    view.cui_call(\"draw_rect\", [[info[\"x\"] + 12, info[\"y\"] + 12, info[\"w\"] - 24, info[\"h\"] - 24], 12, \"#6366f1\"])\nvar r = view.cui_call(\"canvas\", [\"my_canvas\", 480, 180, paint, {\"focusable\": true}])\nif r[\"clicked\"]:\n    print(\"clicked at \", r[\"mouse\"])",
			"opts": [
				["args[0] (id)", "画布唯一 id 字符串；核心按它缓存 paint Callable"],
				["args[1] (width) / args[2] (height)", "cui_size：数值像素、\"fill\"、\"fit\"、\"50%\" 或 {kind, value}"],
				["args[3] (paint_callable)", "Callable，接收 1 个 Dictionary：{x, y, w, h, id}（窗口逻辑点）；在 paint 阶段执行"],
				["args[4] (opts.focusable)", "bool，是否加入 Tab 焦点链；聚焦后 Enter/Space 触发点击"],
				["args[4] (opts.component_input)", "bool，需配合 focusable，开启组件键盘路由模式"],
				["返回值", "Dictionary：{rect: {x,y,w,h}, hovered: bool, pressed: bool, clicked: bool, mouse: {x,y}}（rect 与 mouse 基于上一帧布局）"],
			],
		},
		"draw_rect": {
			"intro": "draw_rect 绘制纯色圆角矩形，是最基础的自定义绘制原语。四个圆角可统一传一个数值，也可分别指定。它使用 ready_canvas 守卫（building 或 canvas paint 回调中有效），坐标为窗口左上角逻辑点；强烈推荐放在 canvas 的 paint 回调内并基于 info.x / info.y 定位，此时 CUI 已自动把裁剪区域设为画布矩形。",
			"code": "var paint = func(info):\n    view.cui_call(\"draw_rect\", [[info[\"x\"] + 16, info[\"y\"] + 16, 140, 72], 14, \"#6366f1\"])\n    view.cui_call(\"draw_rect\", [[info[\"x\"] + 172, info[\"y\"] + 16, 140, 72], {\"tl\": 20, \"tr\": 4, \"br\": 20, \"bl\": 4}, \"accent\"])\nview.cui_call(\"canvas\", [\"rect_demo\", 360, 110, paint])",
			"opts": [
				["args[0] (r)", "cui_rect：Rect2、[x, y, w, h] 或 {x, y, w, h}（窗口逻辑点）"],
				["args[1] (radius)", "cui_corners：单个数值（默认 0）、[tl, tr, br, bl] 或 {tl, tr, br, bl}"],
				["args[2] (fill)", "cui_color：Color、\"#rrggbb\"、颜色 token（\"accent\"、\"surface\" 等）或 [r,g,b,(a)] 0..1 数组；默认 \"accent\""],
				["使用时机与返回值", "ready_canvas（building 或 canvas paint 回调）；返回 true。推荐 canvas paint 回调中使用"],
			],
		},
		"draw_rect_border": {
			"intro": "draw_rect_border 一次绘制填充、圆角与内描边，适合自绘输入框、选中框、标签底板和网格单元。border_width 小于等于 0 或边框透明时退化为纯填充 draw_rect；非整数细线会保证至少 1 物理像素宽。推荐在 canvas paint 回调内用窗口逻辑点坐标调用。",
			"code": "var paint = func(info):\n    view.cui_call(\"draw_rect_border\", [[info[\"x\"] + 20, info[\"y\"] + 20, 180, 80], 12, \"surface\", \"accent\", 2.0])\nview.cui_call(\"canvas\", [\"rect_border_demo\", 400, 120, paint])",
			"opts": [
				["args[0] (r)", "矩形区域（Rect2 / [x,y,w,h] / 字典），窗口逻辑点"],
				["args[1] (radius)", "圆角数值或四角字典/数组，默认 0"],
				["args[2] (fill)", "填充颜色，默认 \"surface\""],
				["args[3] (border)", "边框颜色，默认 \"accent\""],
				["args[4] (border_width)", "边框宽度（逻辑点），默认 1.0；<=0 时不画边框"],
				["返回值", "true（未通过 ready_canvas 守卫时返回空 Variant）"],
			],
		},
		"draw_rect_gradient": {
			"intro": "draw_rect_gradient 绘制从顶部颜色平滑过渡到底部颜色的圆角矩形（垂直方向插值），常用于按钮高光、横幅背景、进度槽与背景氛围色块。若需水平渐变或多段色标，可组合多个窄矩形或参考 draw_text/gradient_text 页的思路分层绘制。推荐在 canvas paint 回调中使用。",
			"code": "var paint = func(info):\n    view.cui_call(\"draw_rect_gradient\", [[info[\"x\"] + 20, info[\"y\"] + 16, 240, 96], 16, \"#6366f1\", \"#312e81\"])\nview.cui_call(\"canvas\", [\"rect_grad_demo\", 320, 130, paint])",
			"opts": [
				["args[0] (r)", "矩形区域（窗口逻辑点）"],
				["args[1] (radius)", "圆角参数（数值 / 数组 / 字典），默认 0"],
				["args[2] (top)", "顶部颜色，默认 \"accent\""],
				["args[3] (bottom)", "底部颜色，默认 \"accent_strong\""],
				["返回值", "true"],
			],
		},
		"draw_shadow": {
			"intro": "draw_shadow 通过 SDF 高斯近似绘制柔和外阴影，支持模糊半径 blur、向外扩张量 spread 与偏移 offset。绘制顺序很重要：先调用 draw_shadow，再在同一位置调用 draw_rect / draw_rect_gradient 填充卡片本体，阴影就会从卡片四周自然透出。推荐在 canvas paint 回调中使用。",
			"code": "var paint = func(info):\n    var r = [info[\"x\"] + 50, info[\"y\"] + 40, 220, 110]\n    view.cui_call(\"draw_shadow\", [r, 16, 22, 2, [0, 6], Color(0, 0, 0, 0.3)])\n    view.cui_call(\"draw_rect\", [r, 16, \"surface_raised\"])\nview.cui_call(\"canvas\", [\"shadow_demo\", 360, 190, paint])",
			"opts": [
				["args[0] (r)", "投影基准矩形（通常与卡片本体矩形一致），窗口逻辑点"],
				["args[1] (radius)", "阴影圆角，默认 0"],
				["args[2] (blur)", "模糊半径，默认 12（内部取 blur*0.5 作为 sigma）"],
				["args[3] (spread)", "向外扩张像素，默认 0；负值收缩阴影"],
				["args[4] (offset)", "二维偏移 [dx, dy] / Vector2，默认 [0, 4]"],
				["args[5] (color)", "阴影颜色（建议带透明度的 Color 或 [r,g,b,a] 0..1），默认 {0,0,0,64}"],
				["返回值", "true"],
			],
		},
		"draw_circle": {
			"intro": "draw_circle 在 center 处以 radius 为半径绘制实心圆（内部即圆角等于半径的 SDF 圆角矩形）。常用于状态指示灯、节点锚点、散点与粒子效果；配合 push_clip 或多个圆叠加可拼出圆环、月牙等造型。推荐在 canvas paint 回调中调用。",
			"code": "var paint = func(info):\n    var cx = info[\"x\"] + 80.0\n    var cy = info[\"y\"] + 60.0\n    view.cui_call(\"draw_circle\", [[cx, cy], 28, \"accent\"])\n    view.cui_call(\"draw_circle\", [[cx, cy], 14, \"surface\"])\nview.cui_call(\"canvas\", [\"circle_demo\", 320, 120, paint])",
			"opts": [
				["args[0] (center)", "圆心坐标：Vector2 或 [x, y]（窗口逻辑点）"],
				["args[1] (radius)", "半径（逻辑点），默认 20"],
				["args[2] (color)", "填充颜色，支持 token / 十六进制 / Color / 0..1 数组，默认 \"accent\""],
				["返回值", "true"],
			],
		},
		"draw_arc": {
			"intro": "draw_arc 以 center 为圆心、radius 为半径绘制从弧度 a0 到 a1 的圆弧，角度为弧度制（0 指向 3 点钟方向，屏幕 y 向下故正角度顺时针增长），TAU / 2*PI 表示整圆。线段数按弧长自适应（8..256），线宽由 thickness 决定。适合做仪表盘、进度环与加载指示器，推荐在 canvas paint 回调中使用。",
			"code": "var paint = func(info):\n    var c = [info[\"x\"] + 80, info[\"y\"] + 80]\n    view.cui_call(\"draw_arc\", [c, 52, 0, TAU, 10, \"border\"])\n    view.cui_call(\"draw_arc\", [c, 52, -PI * 0.5, PI * 1.1, 10, \"accent\"])\nview.cui_call(\"canvas\", [\"arc_demo\", 360, 170, paint])",
			"opts": [
				["args[0] (center)", "圆心 [x, y] 或 Vector2（窗口逻辑点）"],
				["args[1] (radius)", "半径，默认 30"],
				["args[2] (a0) / args[3] (a1)", "起始与结束弧度（默认 0 到 2π）；跨度为 0 时不绘制"],
				["args[4] (thickness)", "圆弧线条粗细，默认 4"],
				["args[5] (color)", "线条颜色，默认 \"accent\""],
				["返回值", "true"],
			],
		},
		"draw_line": {
			"intro": "draw_line 在两点 a、b 之间绘制给定厚度与颜色的抗锯齿线段（内部是 2 点非闭合 polyline）。适合坐标轴、刻度线、连接线、网格分隔线。推荐在 canvas paint 回调中配合 info.x / info.y 换算局部坐标后调用。",
			"code": "var paint = func(info):\n    var x = info[\"x\"]\n    var y = info[\"y\"]\n    for i in range(6):\n        view.cui_call(\"draw_line\", [[x + 20 + i * 40, y + 20], [x + 20 + i * 40, y + 140], 1.5, \"border\"])\nview.cui_call(\"canvas\", [\"line_demo\", 300, 170, paint])",
			"opts": [
				["args[0] (a) / args[1] (b)", "线段起点与终点，Vector2 或 [x, y]（窗口逻辑点）"],
				["args[2] (thickness)", "线宽（逻辑点），默认 1.5"],
				["args[3] (color)", "线条颜色，默认 \"accent\""],
				["返回值", "true"],
			],
		},
		"draw_polyline": {
			"intro": "draw_polyline 按顺序连接一组顶点绘制抗锯齿折线，closed 为 true 时自动把最后一个点连回第一个点。点数不足 2 或颜色全透明时不绘制。点数组用 arena 内存保存，支持普通 Array（元素为 Vector2 / [x,y]）和 PackedVector2Array。推荐在 canvas paint 回调中使用。",
			"code": "var paint = func(info):\n    var x = info[\"x\"]\n    var y = info[\"y\"]\n    var pts = [[x + 20, y + 100], [x + 70, y + 40], [x + 120, y + 90], [x + 180, y + 30], [x + 240, y + 80]]\n    view.cui_call(\"draw_polyline\", [pts, 3.0, \"#14b8a6\", false])\nview.cui_call(\"canvas\", [\"polyline_demo\", 320, 140, paint])",
			"opts": [
				["args[0] (points)", "点数组 Array 或 PackedVector2Array（合并了 C 的 points + count）"],
				["args[1] (thickness)", "线宽，默认 2.0"],
				["args[2] (color)", "颜色，默认 \"accent\""],
				["args[3] (closed)", "bool，默认 false；true 时闭合首尾"],
				["返回值", "true"],
			],
		},
		"draw_polygon": {
			"intro": "draw_polygon 填充一个凸多边形（C 注释标明 convex），顶点按顺序围成凸包形状，边缘通过扇形外扩三角形实现抗锯齿。至少需要 3 个顶点；若绘制星形等凹多边形，建议拆成多个凸多边形（如两个叠加三角形）或用 draw_polyline 描边。坐标为窗口逻辑点，推荐在 canvas paint 回调中使用。",
			"code": "var paint = func(info):\n    var cx = info[\"x\"] + 90.0\n    var cy = info[\"y\"] + 80.0\n    var hex = []\n    for i in range(6):\n        var a = i * TAU / 6.0\n        hex.append([cx + cos(a) * 55.0, cy + sin(a) * 55.0])\n    view.cui_call(\"draw_polygon\", [hex, \"#8b5cf6\"])\nview.cui_call(\"canvas\", [\"polygon_demo\", 360, 170, paint])",
			"opts": [
				["args[0] (points)", "凸多边形顶点数组（Array 或 PackedVector2Array），>=3 个点"],
				["args[1] (color)", "填充颜色，默认 \"accent\""],
				["返回值", "true"],
			],
		},
		"draw_text": {
			"intro": "draw_text 在指定位置直接绘制单行文字（不换行、不创建布局节点），pos 是文字行框的左上角而非基线。它使用窗口逻辑点坐标，推荐放在 canvas paint 回调中。font 支持字体角色字符串（\"body\"、\"medium\"、\"display\"、\"mono\"、\"icons\"）或整数 0..4；len 为 UTF-8 字节数，默认 -1 由 CUI 自动 strlen。",
			"code": "var paint = func(info):\n    var p = [info[\"x\"] + 20, info[\"y\"] + 20]\n    view.cui_call(\"draw_text\", [\"display\", 26, p, \"foreground\", \"Hello CUI 画布\"])\n    view.cui_call(\"draw_text\", [\"mono\", 14, [p[0], p[1] + 42], \"muted\", \"len = -1 -> strlen (UTF-8 bytes)\"])\nview.cui_call(\"canvas\", [\"text_draw_demo\", 420, 110, paint])",
			"opts": [
				["args[0] (font)", "cui_font：整数 0=body, 1=medium, 2=display, 3=mono, 4=icons，或字符串 \"body\"/\"medium\"/\"display\"/\"mono\"/\"icons\""],
				["args[1] (size)", "字号（逻辑点），默认 14"],
				["args[2] (pos)", "文字行框左上角位置 [x, y] / Vector2（窗口逻辑点；基线由字体 ascent 自动计算）"],
				["args[3] (color)", "文字颜色，支持 token（\"foreground\"、\"accent\"、\"muted\" 等），默认 \"foreground\""],
				["args[4] (text)", "要绘制的 UTF-8 字符串（单行）"],
				["args[5] (len)", "UTF-8 字节长度（不是码点数！）；默认 -1 自动取 strlen；注意传 0 会按空长度不绘制"],
				["返回值", "true"],
			],
		},
		"draw_icon": {
			"intro": "draw_icon 使用内置 Lucide 图标字体（CUI_FONT_ICONS）在矩形 r 内水平垂直居中绘制一个图标。参数 icon 既可直接传图标字形 UTF-8 字符串，也可传常见英文名称（如 \"star\"、\"heart\"、\"zap\"、\"sparkles\"、\"check\"，handler 会通过 icon_cstr 自动映射为字形）。推荐在 canvas paint 回调中使用。",
			"code": "var paint = func(info):\n    var names = [\"star\", \"heart\", \"zap\", \"sparkles\", \"shield\"]\n    for i in range(names.size()):\n        view.cui_call(\"draw_icon\", [names[i], [info[\"x\"] + 20 + i * 64, info[\"y\"] + 24, 44, 44], 28, \"accent\"])\nview.cui_call(\"canvas\", [\"icon_draw_demo\", 380, 96, paint])",
			"opts": [
				["args[0] (icon)", "Lucide 图标名（\"star\"/\"heart\"/\"zap\"/\"sparkles\" 等，默认 \"star\"）或原始图标字形字符串"],
				["args[1] (r)", "放置图标的矩形区域（窗口逻辑点）"],
				["args[2] (size)", "图标字号，默认 20"],
				["args[3] (color)", "图标颜色，默认 \"accent\""],
				["返回值", "true"],
			],
		},
		"draw_emoji": {
			"intro": "draw_emoji 在矩形 r 中绘制一个 UTF-8 表情符号（优先使用已加载的 Emoji 字体或平台绘制钩子），坐标为窗口逻辑点。参数 len 为 UTF-8 字节长度，默认 -1 自动取 strlen。它与布局组件 emoji 不同：不占用布局尺寸、直接写入当前 draw list，因此推荐在 canvas paint 回调中使用。",
			"code": "var paint = func(info):\n    var em = [\"😀\", \"🚀\", \"🎨\", \"⭐\"]\n    for i in range(em.size()):\n        view.cui_call(\"draw_emoji\", [em[i], -1, [info[\"x\"] + 20 + i * 70, info[\"y\"] + 16, 48, 48]])\nview.cui_call(\"canvas\", [\"emoji_draw_demo\", 360, 90, paint])",
			"opts": [
				["args[0] (utf8)", "单个表情或短文本的 UTF-8 字符串"],
				["args[1] (len)", "UTF-8 字节长度，默认 -1（自动 strlen）；与 C 签名位置一致位于第 2 个参数"],
				["args[2] (r)", "绘制目标矩形（窗口逻辑点），默认 [0,0,32,32]"],
				["返回值", "true"],
			],
		},
		"draw_image": {
			"intro": "draw_image 把纹理按目标矩形 r 与 UV 子区域绘制到画布上，支持四角圆角与颜色 tint 相乘。第 1 个参数既可传整数 cui_texture 句柄（uintptr_t），也可直接传图片文件路径字符串或 Godot Image 对象——后两者通过 CuiView 内部的 ensure_image_entry 自动创建并缓存纹理。推荐在 canvas paint 回调中调用。",
			"code": "var paint = func(info):\n    var r1 = [info[\"x\"] + 16, info[\"y\"] + 16, 150, 100]\n    view.cui_call(\"draw_image\", [_demo_image, r1, [0, 0, 1, 1], 12])\n    view.cui_call(\"draw_image\", [_demo_image, [info[\"x\"] + 182, info[\"y\"] + 16, 150, 100], [0.2, 0.15, 0.6, 0.6], 12, \"#ffd2a8\"])\nview.cui_call(\"canvas\", [\"image_draw_demo\", 380, 140, paint])",
			"opts": [
				["args[0] (tex / source)", "整数纹理句柄 cui_texture（uintptr_t），或图片路径 String，或 Godot Image 对象"],
				["args[1] (r)", "目标矩形（窗口逻辑点）"],
				["args[2] (uv)", "UV 区域 {x,y,w,h} 或 [u, v, uw, vh]（0..1 比例），默认 [0, 0, 1, 1]"],
				["args[3] (radius)", "圆角数值或四角结构，默认 0"],
				["args[4] (tint)", "叠乘颜色（默认不透明白色保持原图；也可传 \"#rrggbb\" 或 token）"],
				["args[5] (image_opts)", "可选字典：{cache_key, refresh}，仅在使用路径/Image 加载纹理时传给 ensure_image_entry"],
				["返回值", "bool：纹理有效并已提交 draw_image 返回 true，否则 false"],
			],
		},
		"push_clip": {
			"intro": "push_clip 把后续 draw_* 的可见范围裁剪到指定矩形（与当前已有裁剪矩形取交集，向外对齐到物理像素），pop_clip 弹出最近一次 push。两个 handler 都使用 ready_canvas 守卫，push 时会通过 push_scope(im, \"clip\", ...) 登记自动闭合器。注意：帧末自动闭合发生在 building 阶段结束前；若在 canvas 的 paint 回调里调用 push_clip，必须在同一回调内手动调用 pop_clip 配对，切勿遗漏。",
			"code": "var paint = func(info):\n    view.cui_call(\"push_clip\", [[info[\"x\"] + 20, info[\"y\"] + 20, 160, 90]])\n    for i in range(8):\n        view.cui_call(\"draw_rect\", [[info[\"x\"] + i * 36, info[\"y\"] + 20, 22, 90], 0, \"accent\" if i % 2 == 0 else \"#14b8a6\"])\n    view.cui_call(\"pop_clip\", [])\nview.cui_call(\"canvas\", [\"clip_demo\", 360, 130, paint])",
			"opts": [
				["push_clip args[0] (r)", "裁剪矩形（窗口逻辑点），返回 true"],
				["pop_clip 参数", "无参数（传 []），先 pop_scope(im, \"clip\")，匹配到栈顶为 clip 时才调用 cui_pop_clip 并返回 true；无匹配返回 false（避免误弹画布自身裁剪）"],
				["配对规则", "严格 LIFO；building 阶段遗漏 pop 会由 close_ext_scopes 自动闭合，paint 回调内必须手动 pop_clip"],
				["嵌套裁剪", "多次 push_clip 的裁剪区域自动与外层取交集，最大深度 64，超出后保持父裁剪"],
			],
		},
		"gradient_text": {
			"intro": "gradient_text 把一段文字绘制为从左到右的双色渐变，可选 animate 让渐变位置随时间缓慢漂移。默认起点色为主题强调色（或中性强调色下的文字色），默认终点色为 from 向文字前景色混合 60%。它在布局中创建一个文本节点（守卫为 ready），尊重 reduced motion（减弱动态效果时静止）。",
			"code": "view.cui_call(\"gradient_text\", [\"Design in motion\", {\"size\": 34, \"font\": \"display\", \"from\": \"#6366f1\", \"to\": \"#ec4899\", \"animate\": true}])",
			"opts": [
				["args[0] (text)", "要显示的文本（支持 UTF-8）"],
				["opts.font", "字体角色：\"body\"(0 默认)、\"medium\"(1)、\"display\"(2)、\"mono\"(3) 或整数"],
				["opts.size", "字号（逻辑点），0 使用主题正文字号"],
				["opts.from / opts.to", "左端与右端颜色（Color / 十六进制 / token）；from 默认主题 accent，to 默认 from 与前景色混合"],
				["opts.animate", "bool，默认 false；true 时渐变相位随时间漂移（减弱动态时关闭）"],
				["opts.width", "可选文本布局宽度（cui_size），默认 fit 宽度"],
				["返回值", "true（非 building 阶段返回空 Variant）"],
			],
		},
		"shimmer_text": {
			"intro": "shimmer_text 绘制带有周期性高光扫过的文字，典型用于 AI “Thinking...” 状态、骨架标题或加载中的步骤名。基准文字色默认取主题弱化文字色（TEXT_MUTED），可通过 opts.color 指定；speed 控制每秒扫过的次数（默认 0.6），开启系统减弱动态效果时自动退化为静态文字。",
			"code": "view.cui_call(\"shimmer_text\", [\"正在思考，正在整理上下文与工具结果…\", {\"size\": 22, \"speed\": 0.7}])",
			"opts": [
				["args[0] (text)", "要显示的文本"],
				["opts.font / opts.size / opts.color / opts.width", "字体角色（默认 body）、字号（默认主题 text_body）、颜色（默认主题弱化文字色）、布局宽度"],
				["opts.nowrap", "bool，默认 false；true 保持单行不换行"],
				["opts.speed", "每秒扫过次数，默认 0.6"],
				["opts.delay / opts.caret", "字段属于共享 cui_text_fx_opts（shimmer 不使用 delay/caret）"],
				["返回值", "true"],
			],
		},
		"typewriter": {
			"intro": "typewriter 按设定的每秒字符数逐字打出文本（按 UTF-8 码点步进，不会切断多字节字符），返回是否已打完。若新文本是在旧文本前缀基础上变长（流式 token 追加），会接着已显示的位置继续打字而不重头开始；其它文本变化则重新开始。可开启 caret 显示打字时的闪烁光标。",
			"code": "var done = view.cui_call(\"typewriter\", [\"reply_stream_1\", \"正在为你生成回答：CUI 的打字机组件原生支持流式追加文本。\", {\"size\": 18, \"speed\": 32, \"caret\": true}])\nprint(\"typewriter complete: \", done)",
			"opts": [
				["args[0] (id)", "组件唯一 id（内部动画状态按 id 保存，改变 id 可强制重播）"],
				["args[1] (text)", "完整目标文本；流式增长时直接传入累计更长的字符串即可"],
				["opts.speed", "每秒打出的字符数，默认 45；落后文本超过 120 字节时自动加速追赶"],
				["opts.delay", "开始前延迟秒数，默认 0"],
				["opts.caret", "bool，默认 false；打字未完成时在末尾绘制闪烁光标"],
				["opts.font / opts.size / opts.color / opts.width / opts.nowrap", "字体（默认 body）、字号（默认 text_body）、颜色（默认 foreground）与换行控制"],
				["返回值", "bool：true 表示文本已全部显示完毕，false 表示仍在打字或延迟中"],
			],
		},
		"text_reveal": {
			"intro": "text_reveal 让词语（以空格分隔计词）依次淡入并上浮到位：首次显示时播放一次，之后每当文本内容哈希改变时自动重新播放。stagger 间隔由 opts.speed 控制（speed 默认 0 表示每个词错开 0.045 秒，传入 speed 后间隔为 1/speed 秒），单个词动画时长 0.55 秒，delay 可整体推迟开始。",
			"code": "view.cui_call(\"text_reveal\", [\"intro_banner_1\", \"Design systems feel alive when motion has rhythm.\", {\"size\": 24, \"speed\": 14}])",
			"opts": [
				["args[0] (id)", "组件唯一 id，动画状态按 id 记录"],
				["args[1] (text)", "完整文本；改变文本内容会自动重新触发逐词浮现"],
				["opts.speed", "每秒浮现的词数比例（默认间隔 0.045s，对应约 22 词/秒；speed 越大词间间隔越短）"],
				["opts.delay", "整体延迟秒数，默认 0"],
				["opts.font / opts.size / opts.color / opts.width / opts.nowrap", "字体、字号、颜色（默认 foreground）、布局宽度与单行设置"],
				["返回值", "true"],
			],
		},
		"word_rotate": {
			"intro": "word_rotate 每次显示词组数组中的一个词条，每隔 interval 秒下一个词条向上滚入并替换当前词条，节点宽度用弹簧动画平滑跟随新词宽度变化，形成循环词轮播（如 “Build faster / smarter / together”）。默认颜色为主题强调色。",
			"code": "view.cui_call(\"word_rotate\", [\"hero_rotator\", [\"设计\", \"构建\", \"打磨\", \"交付\"], 1.6, {\"size\": 28, \"font\": \"display\", \"color\": \"accent\"}])",
			"opts": [
				["args[0] (id)", "组件唯一 id，索引与弹簧状态按 id 保存"],
				["args[1] (words)", "词条字符串数组 Array 或 PackedStringArray；空数组只保留占位高度"],
				["args[2] (interval)", "轮换间隔秒数，默认 2.4；<=0 时内部按 2.4 处理"],
				["opts.font / opts.size / opts.color", "字体（默认 body）、字号（默认 text_body）、颜色（默认主题 accent）"],
				["opts.width / opts.nowrap", "文本 fx 布局参数（词轮宽度默认自动跟随当前词宽）"],
				["返回值", "true"],
			],
		},
		"spotlight": {
			"intro": "spotlight_begin / spotlight_end 定义一张聚光灯卡片容器：指针在卡片上移动时，柔和光斑跟随指针并照亮最近的边框段；beam 为 true 时还会有一束光持续沿卡片外边框巡行。begin 返回 void 且总是打开容器，因此 handler 总是 push_scope(\"spotlight\") 自动配对；也可显式调用 spotlight_end（先 pop_scope 再 end）。",
			"code": "view.cui_call(\"spotlight_begin\", [\"sp_card\", {\"width\": 480, \"pad\": 22, \"gap\": 8, \"beam\": true}])\nview.heading(\"把鼠标移到这里\", 3)\nview.secondary(\"柔光会跟随指针，边框也会亮起。\")\nview.cui_call(\"spotlight_end\", [])",
			"opts": [
				["spotlight_begin args[0] (id)", "卡片唯一 id，悬停插值与指针位置状态按 id 保存"],
				["opts.width / opts.height", "卡片尺寸 cui_size；width 未指定时默认 fill，height 未指定时按内容自适应"],
				["opts.pad / opts.gap", "内边距（默认 20）与子项间距（默认 10），<=0 使用默认值"],
				["opts.color", "光斑与边框光颜色，默认主题强调色（emphasis）"],
				["opts.beam", "bool，默认 false；true 时边缘持续巡行光束（减弱动态效果时关闭）"],
				["spotlight_end", "无参数（传 []），正常闭合返回 true；无对应 begin 时返回 false"],
				["返回值", "spotlight_begin 返回 true；子组件在 begin 与 end 之间正常调用"],
			],
		},
		"live_cursors": {
			"intro": "live_cursors 在上一个刚提交的组件（通常是 canvas、文档或节点编辑器）上方绘制一组其他人的协作光标：彩色箭头、姓名旗标和可选聊天气泡，位置变化时按弹簧平滑滑行。它只绘制、不占用鼠标输入也不抢焦点；绘制区域裁剪在锚定组件内。x、y 默认是相对于该组件左上角的点坐标，若 opts 传入 view {x, y, zoom} 则按画布平移缩放坐标换算。",
			"code": "view.cui_call(\"canvas\", [\"board_bg\", 520, 220, paint_bg])\nvar users = [\n    {\"name\": \"Mina\", \"color\": \"#6366f1\", \"x\": 120, \"y\": 80, \"says\": \"这里再加一点圆角\"},\n    {\"name\": \"林晓\", \"tone\": \"teal\", \"x\": 340, \"y\": 120},\n]\nview.cui_call(\"live_cursors\", [\"board_cursors\", users, {\"no_glide\": false}])",
			"opts": [
				["args[0] (id)", "光标组唯一 id；内部动画状态按各用户 name + 组 id 哈希保存，name 需保持稳定"],
				["args[1] (users)", "用户字典数组（合并了 users + count；空数组直接返回）"],
				["users[i].name / color / tone", "名牌文字与稳定身份；颜色优先 color（Color/hex/token），否则按 tone（neutral/info/success/warning/danger/violet/teal/rose/accent），默认按名字哈希配色"],
				["users[i].x / users[i].y", "指针位置（相对前一个组件左上角的逻辑点；有 opts.view 时为画布坐标）"],
				["users[i].says", "可选气泡文字字符串，null/缺省表示无气泡"],
				["users[i].away / speaking / avatar", "away=true 隐藏指针；speaking 与 avatar 为共享结构体字段（光标绘制本身不画头像）"],
				["opts.no_glide", "bool，默认 false；true 时位置直接跳变不做平滑滑行"],
				["opts.view", "可选字典 {x, y, zoom}，提供后按 view.x/y 偏移与 zoom 缩放换算坐标（C 函数内部会拷贝该结构体）"],
				["返回值", "true（非 building 阶段或空数组时按守卫/内部逻辑处理）"],
			],
		},
	}

func _get_demo_image() -> Image:
	if _demo_image != null:
		return _demo_image
	_demo_image = Image.create(320, 240, false, Image.FORMAT_RGBA8)
	for y in range(240):
		var v = float(y) / 239.0
		for x in range(320):
			var u = float(x) / 319.0
			var c = Color(0.16 + 0.55 * u, 0.2 + 0.35 * (1.0 - v), 0.55 + 0.4 * v, 1.0)
			var wave = 150.0 + 32.0 * sin(u * 8.0)
			if float(y) > wave:
				c = Color(0.1 + 0.14 * u, 0.16 + 0.12 * u, 0.3 + 0.25 * v, 1.0)
			elif float(y) > wave - 3.0:
				c = Color(0.95, 0.78, 0.4, 1.0)
			_demo_image.set_pixel(x, y, c)
	return _demo_image

func _demo_canvas(view, id: String, h: float, paint: Callable, opts: Dictionary = {}) -> Dictionary:
	return view.cui_call("canvas", [id, 560, h, paint, opts])

func preview(page_id: String, view) -> void:
	match page_id:
		"canvas":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var w = float(info["w"])
				var h = float(info["h"])
				var t = Time.get_ticks_msec() / 1000.0
				view.cui_call("draw_rect_gradient", [[x, y, w, h], 12, "#1e1b4b", "#312e81"])
				for i in range(14):
					var px = x + 24.0 + i * (w - 48.0) / 13.0
					var py = y + h * 0.5 + sin(t * 1.8 + i * 0.55) * 52.0
					view.cui_call("draw_circle", [[px, py], 6.0, Color(0.55, 0.6, 1.0, 0.35)])
				var pts = []
				for i in range(40):
					var u = float(i) / 39.0
					pts.append([x + 20.0 + u * (w - 40.0), y + h * 0.55 + sin(u * 10.0 + t * 2.5) * 36.0])
				view.cui_call("draw_polyline", [pts, 3.0, "#a5b4fc", false])
				view.cui_call("draw_text", ["display", 22, [x + 22, y + 16], "#ffffff", "CUI Custom Canvas"])
			var r = _demo_canvas(view, "demo_mdc_canvas_main", 210, paint, {"focusable": true})
			view.secondary("点选画布（Tab 可聚焦） · hovered=" + str(r["hovered"]) + " clicked=" + str(r["clicked"]) + " mouse=(" + str(snappedf(float(r["mouse"]["x"]), 0.1)) + ", " + str(snappedf(float(r["mouse"]["y"]), 0.1)) + ")")
			view.column_end()

		"draw_rect":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect", [[x + 16, y + 18, 120, 84], 0, "accent"])
				view.cui_call("draw_rect", [[x + 152, y + 18, 120, 84], 18, "#8b5cf6"])
				view.cui_call("draw_rect", [[x + 288, y + 18, 120, 84], {"tl": 28, "tr": 6, "br": 28, "bl": 6}, "info"])
				view.cui_call("draw_rect", [[x + 424, y + 18, 120, 84], 42, Color(0.2, 0.83, 0.6, 0.45)])
			_demo_canvas(view, "demo_mdc_rect_main", 124, paint)
			view.muted("从左到右：直角、统一 18 圆角、四角独立 {tl,tr,br,bl}、半透明胶囊。")
			view.column_end()

		"draw_rect_border":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect_border", [[x + 20, y + 20, 160, 90], 12, "surface_raised", "border_strong", 1])
				view.cui_call("draw_rect_border", [[x + 200, y + 20, 160, 90], 12, "accent_subtle", "accent", 2.5])
				view.cui_call("draw_rect_border", [[x + 380, y + 20, 160, 90], 45, "transparent", "#f43f5e", 3])
			_demo_canvas(view, "demo_mdc_rect_border_main", 132, paint)
			view.muted("细边框输入框、强调选中框与透明填充胶囊（边框宽度 1 / 2.5 / 3）。")
			view.column_end()

		"draw_rect_gradient":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect_gradient", [[x + 16, y + 16, 256, 120], 14, "#6366f1", "#1e1b4b"])
				view.cui_call("draw_rect_gradient", [[x + 288, y + 16, 256, 120], 14, "#f59e0b", "#ef4444"])
			_demo_canvas(view, "demo_mdc_rect_grad_main", 156, paint)
			view.muted("cui_draw_rect_gradient 为垂直（上 -> 下）双色渐变。")
			view.column_end()

		"draw_shadow":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var cards = [
					{"dx": 20.0, "blur": 8.0, "spread": 0.0, "off": [0, 3], "title": "Resting"},
					{"dx": 204.0, "blur": 24.0, "spread": 2.0, "off": [0, 10], "title": "Raised"},
					{"dx": 388.0, "blur": 44.0, "spread": 6.0, "off": [0, 18], "title": "Floating"},
				]
				for c in cards:
					var r = [x + c["dx"], y + 40, 152, 96]
					view.cui_call("draw_shadow", [r, 16, c["blur"], c["spread"], c["off"], Color(0.05, 0.05, 0.2, 0.32)])
					view.cui_call("draw_rect", [r, 16, "surface_raised"])
					view.cui_call("draw_text", ["medium", 15, [x + c["dx"] + 20, y + 76], "foreground", c["title"]])
			_demo_canvas(view, "demo_mdc_shadow_main", 186, paint)
			view.muted("先画 draw_shadow 再画卡片本体填充，获得三层悬浮高度。")
			view.column_end()

		"draw_circle":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				for i in range(7):
					var rr = 30.0 - i * 3.2
					view.cui_call("draw_circle", [[x + 70 + i * 72, y + 80], rr, Color(0.39 + i * 0.07, 0.4, 0.96 - i * 0.09, 1.0)])
				view.cui_call("draw_circle", [[x + 510, y + 80], 32, "accent"])
				view.cui_call("draw_circle", [[x + 510, y + 80], 22, "surface"])
			_demo_canvas(view, "demo_mdc_circle_main", 160, paint)
			view.muted("圆点阵列与由两个同心圆叠出的圆环（donut）。")
			view.column_end()

		"draw_arc":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var p = 0.5 + 0.45 * sin(Time.get_ticks_msec() / 1100.0)
				view.cui_call("draw_arc", [[x + 90, y + 85], 58, 0, TAU, 12, "border"])
				view.cui_call("draw_arc", [[x + 90, y + 85], 58, -PI * 0.5, -PI * 0.5 + TAU * p, 12, "accent"])
				view.cui_call("draw_arc", [[x + 260, y + 85], 52, PI * 0.15, PI * 0.85, 6, "#f59e0b"])
				view.cui_call("draw_arc", [[x + 420, y + 85], 58, 0, TAU, 10, "#14b8a6"])
				view.cui_call("draw_text", ["medium", 18, [x + 62, y + 73], "foreground", str(int(p * 100)) + "%"])
			_demo_canvas(view, "demo_mdc_arc_main", 176, paint)
			view.muted("左：动态进度环；中：半圆弧；右：完整圆环（a1-a0 = TAU）。")
			view.column_end()

		"draw_line":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				for i in range(11):
					view.cui_call("draw_line", [[x + 20 + i * 26, y + 16], [x + 20 + i * 26, y + 156], 1, "border_subtle"])
				view.cui_call("draw_line", [[x + 20, y + 150], [x + 520, y + 26], 4.0, "accent"])
				view.cui_call("draw_line", [[x + 20, y + 26], [x + 520, y + 150], 1.5, "#f43f5e"])
			_demo_canvas(view, "demo_mdc_line_main", 176, paint)
			view.muted("垂直参考网格与两条不同线宽（4.0 / 1.5）的对角连线。")
			view.column_end()

		"draw_polyline":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var pts = []
				for i in range(48):
					var u = float(i) / 47.0
					pts.append([x + 20.0 + u * 340.0, y + 90.0 + sin(u * 12.0 + Time.get_ticks_msec() / 600.0) * 44.0])
				view.cui_call("draw_polyline", [pts, 3.0, "#38bdf8", false])
				var closed_pts = [[x + 420, y + 40], [x + 500, y + 60], [x + 530, y + 120], [x + 470, y + 150], [x + 410, y + 120]]
				view.cui_call("draw_polyline", [closed_pts, 2.5, "#a3e635", true])
			_demo_canvas(view, "demo_mdc_polyline_main", 190, paint)
			view.muted("左侧开放动态曲线 closed=false，右侧闭合多边形轮廓 closed=true。")
			view.column_end()

		"draw_polygon":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var hex = []
				for i in range(6):
					var a = i * TAU / 6.0 - PI * 0.5
					hex.append([x + 100.0 + cos(a) * 64.0, y + 95.0 + sin(a) * 64.0])
				view.cui_call("draw_polygon", [hex, "#7c3aed"])
				var cx = x + 300.0
				var cy = y + 95.0
				var up_tri = []
				var down_tri = []
				for i in range(3):
					var a1 = -PI * 0.5 + i * TAU / 3.0
					var a2 = PI * 0.5 + i * TAU / 3.0
					up_tri.append([cx + cos(a1) * 64.0, cy + sin(a1) * 64.0])
					down_tri.append([cx + cos(a2) * 64.0, cy + sin(a2) * 64.0])
				view.cui_call("draw_polygon", [up_tri, Color(0.2, 0.83, 0.6, 0.8)])
				view.cui_call("draw_polygon", [down_tri, Color(0.98, 0.45, 0.09, 0.8)])
			_demo_canvas(view, "demo_mdc_polygon_main", 194, paint)
			view.muted("单个凸六边形 + 两个半透明凸三角形交叠出六角星（凹形拆凸）。")
			view.column_end()

		"draw_text":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_text", ["display", 28, [x + 20, y + 16], "foreground", "Display 标题 28pt"])
				view.cui_call("draw_text", ["medium", 18, [x + 20, y + 62], "accent", "Medium 强调正文 · UTF-8 自动长度"])
				view.cui_call("draw_text", ["mono", 15, [x + 20, y + 100], "muted", "mono 14: pos=(x+20, y+100), len=-1"])
				view.cui_call("draw_text", ["body", 16, [x + 20, y + 132], "info", "body 默认角色 · 颜色 token \"info\""])
			_demo_canvas(view, "demo_mdc_draw_text_main", 172, paint)
			view.muted("pos 是行框左上角；len 参数为字节数，-1 自动 strlen。")
			view.column_end()

		"draw_icon":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var icons = ["star", "heart", "zap", "sparkles", "check", "shield"]
				for i in range(icons.size()):
					var r = [x + 16 + i * 88, y + 24, 56, 56]
					view.cui_call("draw_rect", [r, 12, "surface_muted"])
					view.cui_call("draw_icon", [icons[i], r, 28, "accent" if i % 2 == 0 else "foreground"])
			_demo_canvas(view, "demo_mdc_draw_icon_main", 108, paint)
			view.muted("内置图标名（star / heart / zap / sparkles / check / shield）自动映射为 Lucide 字形。")
			view.column_end()

		"draw_emoji":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var emojis = ["😀", "🚀", "🎨", "⭐", "🔥"]
				for i in range(emojis.size()):
					var r = [x + 24 + i * 104, y + 20, 56, 56]
					view.cui_call("draw_emoji", [emojis[i], -1, r])
					view.cui_call("draw_emoji", [emojis[i], -1, [x + 24 + i * 104, y + 86, 28, 28]])
			_demo_canvas(view, "demo_mdc_draw_emoji_main", 140, paint)
			view.muted("注意位置参数顺序为 (utf8, len, r)：第 2 个参数是字节长度（-1 自动）。")
			view.column_end()

		"draw_image":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var img = _get_demo_image()
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var r1 = [x + 16, y + 16, 256, 156]
				var r2 = [x + 292, y + 16, 256, 156]
				view.cui_call("draw_shadow", [r1, 14, 18, 0, [0, 6], Color(0, 0, 0, 0.3)])
				view.cui_call("draw_image", [img, r1, [0, 0, 1, 1], 14])
				view.cui_call("draw_image", [img, r2, [0.22, 0.12, 0.55, 0.55], 14, "#ffd8be"])
			_demo_canvas(view, "demo_mdc_draw_image_main", 192, paint)
			view.muted("左：完整 UV [0,0,1,1]；右：UV [0.22,0.12,0.55,0.55] 局部放大 + 暖色 tint。")
			view.column_end()

		"push_clip":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect", [[x + 16, y + 16, 528, 148], 12, "surface_muted"])
				var t = Time.get_ticks_msec() / 1000.0
				var clip_r = [x + 40, y + 36, 240, 108]
				view.cui_call("push_clip", [clip_r])
				view.cui_call("draw_rect_border", [clip_r, 0, "transparent", "accent", 2])
				for i in range(-2, 16):
					var bx = x + 40 + fmod(i * 28.0 + t * 60.0, 560.0) - 28.0
					view.cui_call("draw_rect", [[bx, y + 36, 14, 108], 0, Color(0.39, 0.4, 0.96, 0.55)])
				view.cui_call("pop_clip", [])
				view.cui_call("push_clip", [[x + 320, y + 56, 120, 68]])
				view.cui_call("draw_circle", [[x + 380, y + 90], 64, "#f43f5e"])
				view.cui_call("pop_clip", [])
				view.cui_call("draw_rect_border", [[x + 320, y + 56, 120, 68], 0, "transparent", "foreground", 1])
			_demo_canvas(view, "demo_mdc_clip_main", 184, paint)
			view.muted("左框内横向条纹被 push_clip 限制；右侧大圆被裁成窗口形状；回调内均已手动 pop_clip。")
			view.column_end()

		"gradient_text":
			view.column_begin({"width": 560, "gap": 14, "align": "start"})
			view.cui_call("gradient_text", ["Motion makes UI feel alive", {"size": 32, "font": "display", "from": "#6366f1", "to": "#ec4899", "animate": true}])
			view.cui_call("gradient_text", ["静态双色渐变 · Static Gradient", {"size": 24, "font": "medium", "from": "#0ea5e9", "to": "#14b8a6"}])
			view.cui_call("gradient_text", ["默认主题色渐变（不传 from / to）", {"size": 20}])
			view.muted("animate=true 时渐变相位随时间漂移；系统开启减弱动态效果时保持静止。")
			view.column_end()

		"shimmer_text":
			view.column_begin({"width": 560, "gap": 14, "align": "start"})
			view.cui_call("shimmer_text", ["Thinking… 正在分析上下文与检索结果", {"size": 22}])
			view.cui_call("shimmer_text", ["正在同步云端工作区与协作者光标位置…", {"size": 18, "speed": 0.9, "color": "#818cf8"}])
			view.cui_call("shimmer_text", ["默认弱化文字底色上的高光扫过效果", {"size": 16, "speed": 0.5}])
			view.muted("speed 表示每秒扫过次数（默认 0.6）；适合模型推理、同步与排队状态。")
			view.column_end()

		"typewriter":
			view.column_begin({"width": 560, "gap": 12, "align": "start"})
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("重新播放", {"size": "sm", "variant": "outline"}):
				_tw_restart += 1
			if view.button("切换流式追加文本", {"size": "sm", "variant": "secondary"}):
				_tw_restart += 2
			view.secondary("按钮点击会改变 id 以重播")
			view.row_end()
			var full_text = "流式 token 持续到达时，打字机会接着上一次的进度继续输出，不会闪烁重来。"
			if _tw_restart % 2 == 1:
				full_text += "（已追加后半段新内容，前缀保持不变！）"
			var d1 = view.cui_call("typewriter", ["demo_mdc_tw_stream_" + str(int(_tw_restart / 2)), full_text, {"size": 18, "speed": 36, "caret": true, "width": 540}])
			var d2 = view.cui_call("typewriter", ["demo_mdc_tw_fixed_" + str(_tw_restart), "Hello from CUI typewriter! ", {"size": 20, "speed": 24, "caret": false, "delay": 0.3}])
			view.muted("主流式行已完成=" + str(d1) + " · 第二行已完成=" + str(d2))
			view.column_end()

		"text_reveal":
			view.column_begin({"width": 560, "gap": 12, "align": "start"})
			if view.button("换一段文本触发重播", {"size": "sm", "variant": "outline"}):
				_reveal_idx = (_reveal_idx + 1) % REVEAL_TEXTS.size()
			view.cui_call("text_reveal", ["demo_mdc_reveal_main", REVEAL_TEXTS[_reveal_idx], {"size": 22, "speed": 10, "width": 540}])
			view.cui_call("text_reveal", ["demo_mdc_reveal_en", "Words rise softly into place one after another.", {"size": 19, "delay": 0.2, "color": "accent", "width": 540}])
			view.muted("词语以空格分词；中文长句内空格少时按分词段依次浮现。改变 text 会自动重播。")
			view.column_end()

		"word_rotate":
			view.column_begin({"width": 560, "gap": 14, "align": "start"})
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.heading("为团队带来", 2)
			view.cui_call("word_rotate", ["demo_mdc_wr_main", ["更敏捷的流程", "更清晰的设计", "更顺手的工具", "更快的交付"], 1.8, {"size": 28, "font": "display", "color": "accent"}])
			view.row_end()
			view.cui_call("word_rotate", ["demo_mdc_wr_en", ["Build", "Prototype", "Ship", "Iterate"], 1.5, {"size": 20, "font": "mono", "color": "#14b8a6"}])
			view.muted("词宽变化通过弹簧平滑过渡；interval 控制轮换秒数。")
			view.column_end()

		"spotlight":
			view.column_begin({"width": 560, "gap": 12, "align": "start"})
			if view.button("切换边缘巡行光 beam（当前: " + str(_spot_beam) + "）", {"size": "sm", "variant": "outline"}):
				_spot_beam = not _spot_beam
			view.cui_call("spotlight_begin", ["demo_mdc_spot_main", {"width": 560, "pad": 22, "gap": 8, "beam": _spot_beam, "color": "#818cf8"}])
			view.heading("聚光灯卡片 Spotlight", 3)
			view.secondary("把鼠标移到卡片任意位置，光斑跟随指针并点亮最近的边缘。")
			view.row_begin({"width": 520, "gap": 10})
			view.button("主要操作", {"size": "sm", "variant": "primary"})
			view.button("次要操作", {"size": "sm", "variant": "outline"})
			view.row_end()
			view.cui_call("spotlight_end", [])
			view.muted("子组件在 spotlight_begin 与 spotlight_end 之间正常提交；未手动 end 时由作用域栈自动闭合。")
			view.column_end()

		"live_cursors":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("切换平滑滑行 no_glide（当前: " + str(_lc_no_glide) + "）", {"size": "sm", "variant": "outline"}):
				_lc_no_glide = not _lc_no_glide
			view.muted("no_glide=false：目标移动时弹簧平滑滑行；no_glide=true：直接跟随目标位置无缓动（光标目标正在持续移动）")
			view.row_end()
			var paint_bg = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect", [[x, y, info["w"], info["h"]], 12, "surface_muted"])
				for i in range(1, 12):
					view.cui_call("draw_line", [[x + i * 48, y], [x + i * 48, y + info["h"]], 1, "border_subtle"])
				for j in range(1, 5):
					view.cui_call("draw_line", [[x, y + j * 48], [x + info["w"], y + j * 48], 1, "border_subtle"])
			_demo_canvas(view, "demo_mdc_lc_board", 240, paint_bg)
			var t = Time.get_ticks_msec() / 1000.0
			var users = [
				{"name": "Mina", "color": "#6366f1", "x": 160.0 + cos(t * 0.9) * 95.0, "y": 95.0 + sin(t * 1.2) * 48.0, "says": "这个交互曲线很顺滑！"},
				{"name": "林晓", "tone": "teal", "x": 360.0 + sin(t * 0.7) * 110.0, "y": 130.0 + cos(t * 1.1) * 45.0},
				{"name": "Alex", "color": "#f59e0b", "x": 260.0 + cos(t * 0.5 + 1.0) * 180.0, "y": 170.0 + sin(t * 0.8) * 30.0, "says": "我同意 ✅"},
			]
			view.cui_call("live_cursors", ["demo_mdc_lc_main", users, {"no_glide": _lc_no_glide}])
			view.column_end()
