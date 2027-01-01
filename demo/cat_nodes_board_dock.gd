extends RefCounted

# 节点与停靠面板域：37 个 C API 全部注册为规范短名，19 个独立页面。
# 视口 pan/zoom 与画板卡片 rect 由 C++ handler 通过 ext_make 按 id 跨帧持久保存；
# 节点位置 float* 通过 fstate 持久化（键前缀 nbd_node_pos:<editor_id>:<node_id>）；
# 面板开关通过 bstate 持久化（键 dock_open:<open_key 或 title>）；
# 连线 label_edit 缓冲通过 tstate 持久化（键 nbd_lbl:<board_id>:<link_id>）。

var _graphs := {}
var _boards := {}
var _dock_clicks := ""
var _dock_panel_force_open := false
var _dock_saved_text := ""
var _dock_io_msg := "尚未执行保存/加载操作"
var _ds_main_force_open := false
var _ds_main_shortcuts := true

func category_name() -> String:
	return "节点与停靠面板"

func items() -> Array:
	return [
		{"id": "node_editor", "cat": "节点与停靠面板", "title": "节点编辑器 node_editor", "method": "node_editor_begin", "brief": "带网格、平移缩放与小地图的节点图容器", "methods": ["node_editor_begin", "node_editor_end"]},
		{"id": "node_card", "cat": "节点与停靠面板", "title": "节点卡片 node_begin", "method": "node_begin", "brief": "可拖拽选中节点卡片，坐标跨帧持久更新", "methods": ["node_begin", "node_end"]},
		{"id": "node_pins", "cat": "节点与停靠面板", "title": "输入输出引脚 node_input / node_output", "method": "node_input", "brief": "带类型颜色与连线约束的左右引脚行", "methods": ["node_input", "node_output"]},
		{"id": "node_content", "cat": "节点与停靠面板", "title": "节点内嵌内容 node_content_begin", "method": "node_content_begin", "brief": "节点内放置滑块等普通组件并随视图缩放", "methods": ["node_content_begin", "node_content_end"]},
		{"id": "node_links", "cat": "节点与停靠面板", "title": "节点连线 node_link", "method": "node_link", "brief": "连接输出引脚到输入引脚的贝塞尔连线", "methods": ["node_link"]},
		{"id": "node_events", "cat": "节点与停靠面板", "title": "节点图事件 node_link_created", "method": "node_link_created", "brief": "轮询连线新建、断开与节点删除事件并更新图数据", "methods": ["node_link_created", "node_link_removed", "node_deleted"]},
		{"id": "board_canvas", "cat": "节点与停靠面板", "title": "自由画板 board_begin", "method": "board_begin", "brief": "无限平移缩放的卡片白板与小地图、网格吸附", "methods": ["board_begin", "board_end", "board_selected"]},
		{"id": "board_item", "cat": "节点与停靠面板", "title": "画板卡片 board_item_begin", "method": "board_item_begin", "brief": "可移动缩放的自由卡片、色调、圆角与锁定", "methods": ["board_item_begin", "board_item_end"]},
		{"id": "board_link", "cat": "节点与停靠面板", "title": "画板连线样式 board_link", "method": "board_link", "brief": "曲线/直线/折线、虚线、箭头端点与标签胶囊", "methods": ["board_link"]},
		{"id": "board_events", "cat": "节点与停靠面板", "title": "画板创建删除事件 board_link_created", "method": "board_link_created", "brief": "处理卡片连线创建、连线移除与卡片删除事件", "methods": ["board_link_created", "board_link_removed", "board_item_deleted"]},
		{"id": "board_drop_activate", "cat": "节点与停靠面板", "title": "拖线落点与双击激活 board_link_dropped", "method": "board_link_dropped", "brief": "拖手柄到空白处新建卡片、双击空白/卡片交互", "methods": ["board_link_dropped", "board_activated"]},
		{"id": "board_label_edit", "cat": "节点与停靠面板", "title": "连线标签编辑 board_label_changed", "method": "board_label_changed", "brief": "连线标签原地编辑与提交事件回调", "methods": ["board_label_changed"]},
		{"id": "board_context_menu", "cat": "节点与停靠面板", "title": "画板右键菜单 board_menu_begin", "method": "board_menu_begin", "brief": "在卡片、连线或空白画布上弹出上下文菜单", "methods": ["board_menu_begin", "board_menu_end"]},
		{"id": "canvas_controls", "cat": "节点与停靠面板", "title": "画布缩放控制条 canvas_controls", "method": "canvas_controls", "brief": "悬浮在编辑器/画板上的缩放、适应与自定义开关轨", "methods": ["canvas_controls"]},
		{"id": "dock_icon_bar", "cat": "节点与停靠面板", "title": "底部图标栏 dock_begin", "method": "dock_begin", "brief": "macOS 风格放大图标 Dock（区别于停靠布局）", "methods": ["dock_begin", "dock_end", "dock_separator"]},
		{"id": "dock_item", "cat": "节点与停靠面板", "title": "图标栏条目 dock_item", "method": "dock_item", "brief": "彩色图标、运行小圆点与数字角标", "methods": ["dock_item"]},
		{"id": "dockspace", "cat": "节点与停靠面板", "title": "停靠布局工作区 dockspace_begin", "method": "dockspace_begin", "brief": "IDE 风格可拖拽分栏与标签停靠工作区", "methods": ["dockspace_begin", "dockspace_end"]},
		{"id": "dock_panel", "cat": "节点与停靠面板", "title": "停靠面板 dock_panel_begin", "method": "dock_panel_begin", "brief": "带图标、脏标记、关闭按钮与重开控制的面板页", "methods": ["dock_panel_begin", "dock_panel_end"]},
		{"id": "dock_layout_io", "cat": "节点与停靠面板", "title": "布局保存与加载 dock_save", "method": "dock_save", "brief": "序列化停靠布局文本并一键恢复预设布局", "methods": ["dock_save", "dock_load"]},
	]

func docs() -> Dictionary:
	return {
		"node_editor": {
			"intro": "node_editor 是节点图的无限画布容器，支持滚轮缩放、中键或空格加左键平移、空白处框选、Delete 删除与 F 键适应全部节点。视口平移缩放保存在 C++ 侧按编辑器 id 创建的 cui_node_view 中，跨帧持续有效。只有 begin 返回 open 为 true 时才构建内部节点，并配对 node_editor_end。",
			"code": 'var r = cui_call("node_editor_begin", ["graph", {"zoom": 1.0}, {"width": 560, "height": 380, "minimap": true}])\nif r["open"]:\n\t# 在这里构建 node_begin / node_link ...\n\tcui_call("node_editor_end", [])\nprint(r["view"])',
			"opts": [
				["args[0] (id)", "编辑器唯一字符串 id；同时作为持久化 cui_node_view 的键"],
				["args[1] (view)", "可选 Dictionary {x, y, zoom} 或 [x, y, zoom]，仅在首次创建时作为初始视口（zoom 默认 1.0）"],
				["opts.width / opts.height", "画布尺寸 cui_size：数值像素或 \"fill\"；默认 fill 宽、440 高"],
				["opts.min_zoom / opts.max_zoom", "缩放范围，默认 0.25 .. 2.0"],
				["opts.no_grid / opts.minimap / opts.plain", "no_grid 关闭背景网格；minimap 在右下角显示小地图；plain 去掉背景与边框"],
				["opts.zoom / opts.view_id", "zoom 指定首次创建时的初始缩放；view_id 让多个组件共享同一个持久 cui_node_view"],
				["返回值", "Dictionary：{open: bool, view: {x, y, zoom}}；open 为 true 时已自动压入自动闭合栈"],
			],
		},
		"node_card": {
			"intro": "node_begin 在编辑器内创建一个节点卡片，位置 *x,*y 会在拖拽时原地更新。与直觉相反的是，它的 bool 返回值表示“是否被选中”，而卡片容器（即使未选中、甚至在编辑器外退化出的占位盒）始终已打开，因此无论返回值真假都必须调用 node_end。本封装用 fstate 持久保存 x/y，并返回 {selected, x, y}。",
			"code": 'var ed = cui_call("node_editor_begin", ["g1", {}, {"width": 560, "height": 380}])\nif ed["open"]:\n\tvar n = cui_call("node_begin", [1, 40, 40, "材质节点", {"width": 200, "icon": "sparkles"}])\n\tcui_call("node_output", [11, "颜色", {"type": 1}])\n\tcui_call("node_end", [])\n\tcui_call("node_editor_end", [])\nprint(n["selected"], n["x"], n["y"])',
			"opts": [
				["args[0] (node_id)", "整数节点 id，在编辑器内唯一"],
				["args[1] / args[2] (x, y)", "初始画布坐标（首次创建写入 fstate，之后跨帧保留拖动结果）"],
				["args[3] (title)", "卡片标题字符串"],
				["opts.width / opts.icon", "卡片宽度（默认 184）；标题左侧图标名（如 \"sparkles\"、\"settings\"）"],
				["状态键", "nbd_node_pos:<editor_id>:<node_id>:x 与 :y（float_state，可用 clear_state 重置）"],
				["返回值", "Dictionary：{selected: bool, x: float, y: float}；begin 始终需要配对 node_end"],
			],
		},
		"node_pins": {
			"intro": "node_input 与 node_output 分别在当前节点卡片内添加一行左侧输入引脚或右侧输出引脚。type 为 0 时可以连接任意引脚；非 0 时从系列色板取色且只允许与同类型引脚连线。返回值为 bool，表示该引脚当前是否已有连线。",
			"code": 'var linked_in = cui_call("node_input", [1001, "纹理颜色", {"type": 1}])\nvar linked_out = cui_call("node_output", [1002, "输出结果", {"type": 1}])\nprint(linked_in, linked_out)',
			"opts": [
				["args[0] (pin_id)", "整数引脚 id，整个编辑器内唯一"],
				["args[1] (label)", "引脚旁边的说明文字"],
				["opts.type", "引脚类型整数，0 为通配可连任意引脚；非 0 决定颜色并限制同类相连"],
				["返回值", "bool：该引脚当前是否已有连线（连接状态据此高亮）"],
			],
		},
		"node_content": {
			"intro": "node_content_begin / node_content_end 在节点卡片中开辟一块普通组件区域，可以放入滑块、开关、按钮或标签。内部组件按 100% 布局再随视图整体缩放，在 100% 及以下缩放时文字最清晰。必须放在 node_begin 与 node_end 之间调用。",
			"code": 'var nc = cui_call("node_content_begin", [])\ncui_call("slider", ["factor", "系数", 0, 1, 0.5, {}])\ncui_call("node_content_end", [])',
			"opts": [
				["args", "无参数（在 node_begin 与 node_end 之间调用）"],
				["配对规则", "begin 恒返回 true 并压入作用域，必须配对 node_content_end"],
				["返回值", "bool：node_content_begin 成功打开返回 true；end 在成功配对闭合时返回 true"],
			],
		},
		"node_links": {
			"intro": "node_link 绘制一条从输出引脚连到输入引脚的曲线，from_pin 必须是输出引脚 id，to_pin 必须是输入引脚 id。返回值为 true 表示该连线当前处于选中状态。连线数组由调用方持有，配合 node_link_created / node_link_removed 事件增删。",
			"code": 'for l in links:\n\tvar selected = cui_call("node_link", [l["id"], l["from"], l["to"]])\n\tif selected:\n\t\tprint("选中连线 ", l["id"])',
			"opts": [
				["args[0] (link_id)", "整数连线 id，在编辑器内唯一"],
				["args[1] (from_pin)", "起点：输出引脚的 pin_id"],
				["args[2] (to_pin)", "终点：输入引脚的 pin_id"],
				["返回值", "bool：连线本帧是否被选中"],
			],
		},
		"node_events": {
			"intro": "节点编辑器是“你拥有数据模型，CUI 报告意图”的模式：拖出连线、从输入端拉断连线、按 Delete 删除时，CUI 不会直接改你的数组，而是把事件放进队列。三个查询函数每次消费一条事件并返回 {found, ...}，本帧事件应在 node_editor_begin 之后用有界循环 for i in range(16) 排空。本页预览维护真实节点与连线数组，删节点会连同其连线一起移除。",
			"code": 'if cui_call("node_editor_begin", ["g", {}, {}])["open"]:\n\tfor i in range(16):\n\t\tvar e = cui_call("node_link_created", [])\n\t\tif not e["found"]: break\n\t\tprint("新连线: ", e["from"], " -> ", e["to"])\n\tprint(cui_call("node_link_removed", []), cui_call("node_deleted", []))\n\tcui_call("node_editor_end", [])',
			"opts": [
				["args", "三个事件函数均不传额外参数（省略 out 指针）"],
				["调用时机", "node_editor_begin 之后至 node_editor_end 之后同一帧内均可（须在 building 中）；单条 poll，需循环排空"],
				["node_link_created 返回值", "Dictionary {found: bool, from: int, to: int}（from 为输出引脚，to 为输入引脚）"],
				["node_link_removed 返回值", "Dictionary {found: bool, id: int, link_id: int}"],
				["node_deleted 返回值", "Dictionary {found: bool, id: int, node_id: int}"],
			],
		},
		"board_canvas": {
			"intro": "board 是自由卡片白板画布，适合思维导图、概念图与白板应用。与 node_editor 不同，board 的事件（删除、连线等）必须在 board_begin 与 board_end 之间轮询，画板不嵌套画板。board_selected 在画板内查询指定 item_id 是否被选中。",
			"code": 'var b = cui_call("board_begin", ["map", {"zoom": 1.0}, {"width": 560, "height": 420, "minimap": true, "snap": 20}])\nif b["open"]:\n\t# 先在这里轮询 board_item_deleted 等事件，再画卡片和连线\n\tvar sel = cui_call("board_selected", [1])\n\tcui_call("board_end", [])\nprint(b["view"])',
			"opts": [
				["args[0] (id)", "画板唯一字符串 id（与右键菜单 board_menu_begin 共用此 id）"],
				["args[1] (view)", "可选初始 {x, y, zoom}；内部按画板 id 用 ext_make 持久保存跨帧读写"],
				["opts.width / opts.height", "画布尺寸 cui_size，默认 fill 宽、480 高"],
				["opts.min_zoom / opts.max_zoom / opts.snap", "缩放范围默认 0.1..4；snap 为放下卡片时的网格吸附步长（0 关闭）"],
				["opts.no_grid / minimap / drag_selects", "网格开关、右下角小地图、drag_selects 为 true 时空白拖拽变为框选（Shift 拖拽平移）"],
				["opts.read_only / opts.no_connect", "read_only 仅平移缩放选择；no_connect 隐藏连线手柄禁止从画板拉线"],
				["board_selected 返回值", "board_selected(args[0]=item_id) 返回 bool：该卡片是否被选中"],
			],
		},
		"board_item": {
			"intro": "board_item_begin 在画布坐标 rect 处放一个可移动、可调整大小的自由卡片。rect 指针在 CUI 内部会被拖动和缩放直接改写，因此本封装用 ext_make 按（当前画板 id + item_id）持久保存该矩形，并把最新矩形通过返回值的 rect 字段交回 GDScript。只有返回 in_view 为 true（卡片与当前视口相交）时才需要构建内容并调用 board_item_end。",
			"code": 'var it = cui_call("board_item_begin", [10, {"x": 40, "y": 30, "w": 160, "h": 0}, {"tone": "info", "radius": 10}])\nif it["in_view"]:\n\tcui_call("label", ["可拖动卡片"])\n\tcui_call("board_item_end", [])\n# it["rect"] 为 {x, y, w, h} 最新矩形',
			"opts": [
				["args[0] (item_id)", "整数卡片 id（画板内唯一）"],
				["args[1] (rect)", "初始矩形：Dictionary {x,y,w,h}、数组 [x,y,w,h] 或 Rect2；仅首次创建持久对象时读取，之后跨帧持久（宽 0 默认 160，高 0 自适应内容）"],
				["opts.fill / opts.tone / opts.border", "fill 自定义背景色；未设 fill 时用 tone 色调浅染色（默认 neutral 表面色）；border 自定义边框色"],
				["opts.border_width / radius / pad", "边框宽默认 1（负值无边框）、圆角默认主题半径（负值为胶囊圆角）、内边距默认 12"],
				["opts.min_width / min_height", "缩放下限，默认 64 x 32"],
				["opts.fixed_size / locked", "fixed_size 禁止调整大小；locked 完全锁定位置与尺寸且不可删除（仍可选中）"],
				["返回值", "Dictionary {in_view: bool, rect: {x, y, w, h}}；仅 in_view 为 true 时配 board_item_end"],
			],
		},
		"board_link": {
			"intro": "board_link 在两个画板卡片之间绘制一条连线（画在卡片下方），返回该线当前是否被选中。支持曲线、直线、正交折线三种路径，实线/虚线/点线三种线型，起止箭头或圆点端点，以及静态 label 胶囊或可原地点击编辑的 label_edit 标签。",
			"code": 'var l = cui_call("board_link", [1, 10, 20, {"path": "curve", "end_cap": "arrow", "label_edit": "依赖", "tone": "accent"}])\nprint(l["selected"], l["label"])',
			"opts": [
				["args[0..2]", "link_id（整数）、from_item（起点卡片 id）、to_item（终点卡片 id）"],
				["opts.path", "路径：\"curve\"（默认，柔和曲线）、\"straight\"（直线）、\"elbow\"（圆角直角折线）"],
				["opts.dash", "线型：\"solid\"（默认）、\"dashed\"、\"dotted\""],
				["opts.start_cap / end_cap", "端点样式：\"none\"（默认）、\"arrow\"（实心箭头）、\"dot\"（圆点）；start_cap 在 from 端"],
				["opts.label / label_edit / label_cap", "label 为静态文字；label_edit 为原地可编辑标签初始文本（内部用 tstate 键 nbd_lbl:<board>:<link> 持久缓冲，默认容量 label_cap=256），提供 label_edit 时覆盖 label"],
				["opts.width / color / tone", "线宽默认 1.5（100% 下点数）；color 自定义颜色，否则非 neutral 的 tone 决定颜色"],
				["返回值", "Dictionary {selected: bool, label: String}，label 为当前标签文本（含编辑后的最新文本）"],
			],
		},
		"board_events": {
			"intro": "画板把用户的编辑意图通过事件队列交给应用：从手柄拖出连线放到另一卡片产生 board_link_created（同一对卡片不会重复报告），拉断连线或按 Delete 删除连线产生 board_link_removed，删除卡片产生 board_item_deleted（删除卡片会自动删掉其连线，锁定的卡片不会被删）。这些事件函数内部读取当前画板，所以必须在 board_begin 之后、board_end 之前轮询。",
			"code": 'if cui_call("board_begin", ["map", {}, {}])["open"]:\n\tfor i in range(16):\n\t\tvar e = cui_call("board_link_created", [])\n\t\tif not e["found"]: break\n\t\t# e["from"], e["to"] 是两张卡片的 item_id\n\tcui_call("board_end", [])',
			"opts": [
				["args", "均无需传参数"],
				["board_link_created 返回", "{found: bool, from: int, to: int}，from/to 为 item_id"],
				["board_link_removed 返回", "{found: bool, id: int, link_id: int}，link_id 为被移除连线 id"],
				["board_item_deleted 返回", "{found: bool, id: int, item_id: int}，item_id 为被删除卡片 id"],
				["注意", "必须在 board_begin..board_end 之间排空，收到删除后本帧不要再为该已删卡片调用 board_item_begin"],
			],
		},
		"board_drop_activate": {
			"intro": "board_link_dropped 在用户从卡片手柄拉线并松手到空白画布时触发，给出起点 item_id 与画布坐标 (x, y)，典型用法是在落点创建一张新卡片并自动连上线。board_activated 在卡片被双击或按 Enter 时触发（item_id 为卡片 id，x/y 为中心点），在空白画布双击时 item_id 为 -1 且 (x,y) 为双击点画布坐标。两者均为下一帧报告，需在画板内循环消费。",
			"code": 'for i in range(16):\n\tvar d = cui_call("board_link_dropped", [])\n\tif not d["found"]: break\n\tprint("落点: ", d["x"], d["y"], " 起点卡片: ", d["from"])\nfor i in range(16):\n\tvar a = cui_call("board_activated", [])\n\tif not a["found"]: break\n\tprint(a["item_id"], a["x"], a["y"])',
			"opts": [
				["board_link_dropped 返回", "{found: bool, from: int, from_item: int, x: float, y: float}（x,y 为画布坐标点）"],
				["board_activated 返回", "{found: bool, item_id: int, id: int, x: float, y: float}；item_id=-1 表示双击空白画布"],
				["预览交互", "本页预览已实现：拖手柄到空白生成新卡片并连线、双击空白生成新卡片、双击已有卡片计数"],
			],
		},
		"board_label_edit": {
			"intro": "当 board_link 的 opts 传入 label_edit 时，连线中点会渲染一个可编辑的标签胶囊：单击进入编辑，Enter 或点击别处保留修改，Esc 放弃修改。被保留的修改会在下一帧通过 board_label_changed 报告（每次一条），本封装直接一并返回编辑后的文本 label，方便立即同步到你的数据模型。",
			"code": 'if cui_call("board_begin", ["map", {}, {}])["open"]:\n\tfor i in range(16):\n\t\tvar e = cui_call("board_label_changed", [])\n\t\tif not e["found"]: break\n\t\tprint(e["link_id"], e["label"])\n\tcui_call("board_link", [1, 1, 2, {"label_edit": "点击编辑标签"}])\ncui_call("board_end", [])',
			"opts": [
				["前置条件", "board_link 的 opts 须设置 label_edit（C++ 使用 tstate 持久缓冲 nbd_lbl:<board_id>:<link_id>）"],
				["args", "无参数，在 board_begin 之后轮询"],
				["返回值", "Dictionary {found: bool, id: int, link_id: int, label: String}；label 为提交后的最新文本"],
			],
		},
		"board_context_menu": {
			"intro": "board_menu_begin 在 board_end 之后调用，查询画板 id 对应的上下文菜单（右键点击卡片、连线或空白画布，或对选中目标按 Shift+F10 打开）。返回 open 为 true 表示菜单已打开，同时给出目标 item（无则 -1）、link（无则 -1）与画布坐标 (x, y)。菜单内可自由使用 menu_item、menu_separator 等组件，并必须配对 board_menu_end。若你的画板从不调用 board_menu_begin，它就不会打开右键菜单。",
			"code": 'cui_call("board_end", [])\nvar m = cui_call("board_menu_begin", ["map"])\nif m["open"]:\n\tif cui_call("menu_item", ["删除", {"icon": "trash", "danger": true}]):\n\t\tprint("删除 item=", m["item"], " link=", m["link"])\n\tcui_call("board_menu_end", [])',
			"opts": [
				["args[0] (id)", "画板 id，与 board_begin 的 id 一致；必须在 board_end 之后调用"],
				["返回值", "Dictionary {open: bool, item: int, link: int, x: float, y: float}；item/link 均为 -1 表示目标在空白画布"],
				["board_menu_end", "无参数；仅在 board_menu_begin 返回 open=true 时调用（手动调用或帧末自动闭合）"],
			],
		},
		"canvas_controls": {
			"intro": "canvas_controls 是一条悬浮在“上一个组件”（例如刚结束的节点编辑器或画板）边缘的缩放控制轨，提供放大、百分比读数（点击复位 100%）、缩小、适应视图以及自定义开关按钮。它直接驱动同一个 cui_node_view（本封装默认共享最近一个 node_editor / board 的 view，也可用 opts.view_id 指定）。必须在 node_editor_end / board_end 之后紧接着调用。",
			"code": 'var ed = cui_call("node_editor_begin", ["g", {}, {"width": 560, "height": 380}])\nif ed["open"]:\n\tcui_call("node_editor_end", [])\nvar cc = cui_call("canvas_controls", ["zoom_rail", {}, {"content": {"x": 0, "y": 0, "w": 500, "h": 300}}])\nprint(cc["flags"], cc["view"]["zoom"])',
			"opts": [
				["args[0] (id) / args[1] (view)", "控制轨自身 id；args[1] 传 {} 即可（共享最近画布视口），也可传 {id: 编辑器id} 指定共享目标"],
				["opts.view_id", "显式指定要驱动的持久 view 键名（默认取最近 node_editor_begin / board_begin 的 id）"],
				["opts.steps", "自定义升序缩放预设数组（Array 或 PackedFloat32Array），空数组或不传用内置 0.25..4 预设"],
				["opts.content", "内容在画布坐标中的包围盒 {x,y,w,h}，供“适应”按钮计算缩放居中"],
				["opts.toggles", "自定义开关数组，每项 {icon, label, on, key}；内部用 bstate 键 nbd_tgl:<id>:<key> 持久保存 on"],
				["opts.no_fit / opts.start_side", "no_fit 隐藏适应按钮；start_side 把控制轨放在左侧（起始边）而不是右侧"],
				["返回值", "Dictionary {flags: int, zoomed: bool, fit: bool, toggled: bool, toggles: Array, view: {x,y,zoom}}；flags 对应 CUI_CANVAS_ZOOMED=1 / FIT=2 / TOGGLED=4"],
			],
		},
		"dock_icon_bar": {
			"intro": "这里的 dock 是屏幕底部常见的 macOS 风格放大图标栏（一排随指针靠近而放大的圆角图标），与 dockspace 那种带分割线的 IDE 停靠布局完全不同。图标可分组并用 dock_separator 加分隔线。",
			"code": 'cui_call("dock_begin", ["dock1", {"size": 48, "magnify": 1.6}])\nif cui_call("dock_item", ["home", "主页", {}]):\n\tprint("点击了主页")\ncui_call("dock_separator", [])\ncui_call("dock_item", ["settings", "设置", {"running": true}])\ncui_call("dock_end", [])',
			"opts": [
				["args[0] (id) / opts.size", "dock_begin：id 字符串；opts.size 为图标基础边长，默认 46（窄屏自动缩小）"],
				["opts.magnify", "指针正下方图标的最大放大倍数，默认 1.55"],
				["dock_end / dock_separator", "均无需参数；dock_begin 恒打开容器，必须配对 dock_end"],
			],
		},
		"dock_item": {
			"intro": "dock_item 在 dock_begin..dock_end 之间添加一个图标项，图标下悬停时弹出文字提示 label。支持 color 自定义底色、running 在图标下画一个小圆点表示正在运行、badge 在右上角画数字角标（超过 99 显示 99+）。点击图标本帧返回 true。",
			"code": 'var hit = cui_call("dock_item", ["message", "消息", {"color": "#3b82f6", "running": true, "badge": 108}])\nif hit:\n\tprint("消息图标被点击")',
			"opts": [
				["args[0] (icon)", "图标名（如 \"house\"、\"folder\"、\"settings\"、\"message\"）"],
				["args[1] (label)", "悬停提示文字"],
				["opts.color", "图标底色（Color、#rrggbb、token 字符串或 [r,g,b,a]）"],
				["opts.running / opts.badge", "running=true 显示底部运行圆点；badge 整数角标，0 不显示"],
				["返回值", "bool：图标被点击时本帧返回 true"],
			],
		},
		"dockspace": {
			"intro": "dockspace 是 IDE 风格的工作区容器：把每帧提交的 dock_panel 面板排进一棵可拖拽调节比例的分栏树，叶子节点以文档标签页容纳多个面板。支持把标签拖到目标面板左/右/上/下四边分栏、拖到标签栏合并成同组标签、拖到工作区最外缘整体停靠，拖动分隔条调比例、Ctrl+Tab/Ctrl+Shift+Tab 切标签与 Ctrl+W 关闭（shortcuts 开启时）、关闭后重开及 dock_save/dock_load 布局快照恢复。layout 只在首次运行时生效，后续改布局请用 dock_load。面板必须在 dockspace_begin 与 dockspace_end 之间提交，只有当前显示的标签页才会构建内容。",
			"code": 'cui_call("dockspace_begin", ["main_ds", {"layout": "dock1 h0.25([Scene],[Viewport])", "width": 600, "height": 380}])\nvar p = cui_call("dock_panel_begin", ["场景", true, {}])\nif p["build"]:\n\t# 面板内容...\n\tcui_call("dock_panel_end", [])\ncui_call("dockspace_end", [])',
			"opts": [
				["args[0] (id)", "工作区 id（全局 id，不受 push_id 影响）"],
				["opts.layout", "首次运行布局字符串（dock_save 格式），例如 \"dock1 h0.3([Scene],[*Viewport])\""],
				["opts.width / opts.height", "工作区尺寸 cui_size，默认 fill"],
				["opts.min_panel_width / min_panel_height", "分栏最小宽高，默认 120 / 96"],
				["opts.shortcuts", "为 true 时 Ctrl+Tab / Ctrl+Shift+Tab / Ctrl+W 作用于当前聚焦的叶子"],
				["返回值", "dockspace_begin 返回 bool true 并压入作用域，配对 dockspace_end"],
			],
		},
		"dock_panel": {
			"intro": "dock_panel_begin 提交一个停靠面板页。title 即面板身份（支持 \"显示名###标识\" 形式，面板名取 ### 后部分，最长 63 字节，同一工作区内唯一），标签上的 x 会把 open 写为 false。返回值 build 为 true 表示当前标签正在显示且需要构建内容，此时才配对 dock_panel_end。本封装用 bstate 键 dock_open:<open_key> 保存 open，关闭后可通过 opts.set_open=true 重新打开。",
			"code": 'var p = cui_call("dock_panel_begin", ["控制台###Console", true, {"icon": "terminal", "open_key": "Console"}])\nif p["build"]:\n\t# 构建控制台内容\n\tcui_call("dock_panel_end", [])\n# p["open"] 反映用户点击 x 后的最新开关状态',
			"opts": [
				["args[0] (title) / args[1] (open)", "面板标题字符串；初始 open 布尔值（仅首次写入 bstate，之后内部持久维护）"],
				["opts.icon / opts.dirty", "标签页图标名；dirty=true 时标签上显示未保存圆点代替关闭 x"],
				["opts.open_key", "可选，覆盖 bstate 键名后缀（默认使用完整 title）"],
				["opts.set_open", "可选布尔值：本帧调用前强制写入内部 open 状态（用于“视图”菜单重新打开已关闭面板）"],
				["opts.closable", "默认 true；设为 false 时不传 open 指针给 CUI，该面板不显示关闭按钮"],
				["返回值", "Dictionary {build: bool, open: bool}；仅 build 为 true 时调用 dock_panel_end"],
			],
		},
		"dock_layout_io": {
			"intro": "cui_dock_save 把指定 dockspace 的当前停靠布局导出成一行紧凑文本：h 表示左右分栏、v 表示上下堆叠，其后数字是第一个子项的占比，[..] 为标签列表，* 表示选中标签，- 表示已关闭面板。dock_load 用文本替换布局并在下一帧更新各面板的 open 状态；格式非法时返回 false 且不改动现有布局。dock_save 返回 {ok, text, length}。",
			"code": 'var s = cui_call("dock_save", ["main_ds"])\nprint(s["ok"], s["text"], s["length"])\nvar ok = cui_call("dock_load", ["main_ds", "dock1 h0.3([Scene],[*Viewport,-Console])"])',
			"opts": [
				["dock_save args[0] (id)", "目标 dockspace 的 id；返回 {ok: bool, text: String, length: int}（内部自动分配 65536 字节缓冲并按返回长度截取）"],
				["dock_load args", "args[0] 为 dockspace id，args[1] 为布局文本（内部用 im->strings.intern 保证生命周期）"],
				["dock_load 返回值", "bool：解析并替换成功返回 true，文本格式非法返回 false 且不修改布局"],
			],
		},
	}

# ---------------- 预览数据与辅助绘制 ----------------

func _remove_link_by_id(links: Array, lid: int) -> void:
	for i in range(links.size() - 1, -1, -1):
		if int(links[i]["id"]) == lid:
			links.remove_at(i)

func _remove_node_by_id(nodes: Array, links: Array, nid: int) -> void:
	var in_pin := -1
	var out_pin := -1
	for i in range(nodes.size() - 1, -1, -1):
		if int(nodes[i]["id"]) == nid:
			in_pin = int(nodes[i]["in"])
			out_pin = int(nodes[i]["out"])
			nodes.remove_at(i)
	for i in range(links.size() - 1, -1, -1):
		var fp = int(links[i]["from"])
		var tp = int(links[i]["to"])
		if fp == in_pin or tp == in_pin or fp == out_pin or tp == out_pin:
			links.remove_at(i)

func _remove_board_item(items: Array, links: Array, item_id: int) -> void:
	for i in range(items.size() - 1, -1, -1):
		if int(items[i]["id"]) == item_id:
			items.remove_at(i)
	for i in range(links.size() - 1, -1, -1):
		if int(links[i]["from"]) == item_id or int(links[i]["to"]) == item_id:
			links.remove_at(i)

func _add_board_item(st: Dictionary, x: float, y: float, title: String = "") -> int:
	var nid = int(st["next_item"])
	st["next_item"] = nid + 1
	var tones = ["info", "violet", "success", "warning", "teal", "rose"]
	var tone = tones[nid % tones.size()]
	st["items"].append({
		"id": nid, "rect": {"x": x, "y": y, "w": 144.0, "h": 0.0},
		"title": title if not title.is_empty() else ("新卡片 %d" % nid),
		"opts": {"tone": tone}, "extra": "",
	})
	return nid

func _add_board_link(st: Dictionary, from_id: int, to_id: int) -> void:
	if from_id == to_id:
		return
	for l in st["links"]:
		if int(l["from"]) == from_id and int(l["to"]) == to_id:
			return
	var lid = int(st["next_link"])
	st["next_link"] = lid + 1
	st["links"].append({"id": lid, "from": from_id, "to": to_id, "opts": {}})

func _get_graph(tag: String, preset: String) -> Dictionary:
	if _graphs.has(tag):
		return _graphs[tag]
	var nodes = []
	var links = []
	if preset == "typed":
		nodes = [
			{"id": 1, "x": 26.0, "y": 36.0, "title": "颜色纹理", "icon": "image", "in": 11, "out": 12, "tin": 0, "tout": 1, "w": 184.0, "in_l": "输入", "out_l": "颜色(1)"},
			{"id": 2, "x": 26.0, "y": 210.0, "title": "数值源", "icon": "sliders", "in": 21, "out": 22, "tin": 0, "tout": 2, "w": 184.0, "in_l": "输入", "out_l": "数值(2)"},
			{"id": 3, "x": 290.0, "y": 36.0, "title": "着色器", "icon": "sparkles", "in": 31, "out": 32, "tin": 1, "tout": 3, "w": 184.0, "in_l": "颜色(1)", "out_l": "材质(3)"},
			{"id": 4, "x": 290.0, "y": 210.0, "title": "数学节点", "icon": "zap", "in": 41, "out": 42, "tin": 2, "tout": 2, "w": 184.0, "in_l": "数值(2)", "out_l": "数值(2)"},
		]
		links = [{"id": 1, "from": 12, "to": 31}, {"id": 2, "from": 22, "to": 41}]
	elif preset == "wide":
		nodes = [
			{"id": 1, "x": 24.0, "y": 36.0, "title": "宽输入节点", "icon": "dashboard", "in": 11, "out": 12, "tin": 1, "tout": 1, "w": 214.0, "in_l": "纹理", "out_l": "信号"},
			{"id": 2, "x": 290.0, "y": 60.0, "title": "主处理节点", "icon": "settings", "in": 21, "out": 22, "tin": 1, "tout": 2, "w": 214.0, "in_l": "输入信号", "out_l": "处理结果"},
			{"id": 3, "x": 290.0, "y": 220.0, "title": "紧凑节点", "icon": "star", "in": 31, "out": 32, "tin": 2, "tout": 0, "w": 160.0, "in_l": "输入", "out_l": "输出"},
		]
		links = [{"id": 1, "from": 12, "to": 21}, {"id": 2, "from": 12, "to": 31}, {"id": 3, "from": 22, "to": 41}]
	else:
		nodes = [
			{"id": 1, "x": 28.0, "y": 36.0, "title": "输入源", "icon": "image", "in": 11, "out": 12, "tin": 0, "tout": 1, "w": 180.0, "in_l": "输入", "out_l": "颜色"},
			{"id": 2, "x": 278.0, "y": 36.0, "title": "滤镜处理", "icon": "filter", "in": 21, "out": 22, "tin": 1, "tout": 1, "w": 180.0, "in_l": "颜色", "out_l": "结果"},
			{"id": 3, "x": 278.0, "y": 200.0, "title": "输出预览", "icon": "monitor", "in": 31, "out": 32, "tin": 1, "tout": 0, "w": 180.0, "in_l": "颜色", "out_l": "直通"},
		]
		links = [{"id": 1, "from": 12, "to": 21}, {"id": 2, "from": 22, "to": 31}]
	# 修正宽卡片预设的初始连线：输出引脚从 12/22 连到输入 21/31（31 为第二张卡的输入）
	if preset == "wide":
		links = [{"id": 1, "from": 12, "to": 21}, {"id": 2, "from": 22, "to": 31}]
	var st = {"nodes": nodes, "links": links, "next_link": 100, "next_node": 10, "log": "尚未产生事件"}
	_graphs[tag] = st
	return st

func _reset_graph_full(view, tag: String) -> void:
	_graphs.erase(tag)
	var prefix = "nbd_node_pos:demo_nbd_ne_" + tag + ":"
	for nid in range(1, 24):
		view.clear_state(prefix + str(nid) + ":x")
		view.clear_state(prefix + str(nid) + ":y")

func _graph_frame(view, tag: String, preset: String, mode: String, ed_opts: Dictionary, use_cc: bool = false, cc_opts: Dictionary = {}) -> Dictionary:
	var st = _get_graph(tag, preset)
	var eo = {"width": 580, "height": 360}
	for k in ed_opts:
		eo[k] = ed_opts[k]
	if use_cc and st.has("cc_grid_on"):
		eo["no_grid"] = not bool(st["cc_grid_on"])
	var eb = view.cui_call("node_editor_begin", ["demo_nbd_ne_" + tag, {}, eo])
	var connected_pins := 0
	var sel_nodes = []
	var sel_links = []
	var last_view = eb["view"]
	if eb["open"]:
		for i in range(16):
			var e = view.cui_call("node_link_created", [])
			if not e["found"]:
				break
			var dup = false
			for l in st["links"]:
				if int(l["from"]) == int(e["from"]) and int(l["to"]) == int(e["to"]):
					dup = true
			if not dup:
				st["links"].append({"id": st["next_link"], "from": e["from"], "to": e["to"]})
				st["next_link"] = int(st["next_link"]) + 1
				st["log"] = "连线创建: %d -> %d" % [e["from"], e["to"]]
		for i in range(16):
			var e = view.cui_call("node_link_removed", [])
			if not e["found"]:
				break
			_remove_link_by_id(st["links"], int(e["id"]))
			st["log"] = "连线移除 #%d" % int(e["id"])
		for i in range(16):
			var e = view.cui_call("node_deleted", [])
			if not e["found"]:
				break
			_remove_node_by_id(st["nodes"], st["links"], int(e["id"]))
			st["log"] = "节点删除 #%d（连同其连线）" % int(e["id"])

		for n in st["nodes"]:
			var nb = view.cui_call("node_begin", [n["id"], n["x"], n["y"], n["title"], {"width": n["w"], "icon": n["icon"]}])
			n["x"] = nb["x"]
			n["y"] = nb["y"]
			if nb["selected"]:
				sel_nodes.append(n["id"])
			if view.cui_call("node_input", [n["in"], n["in_l"], {"type": n["tin"]}]):
				connected_pins += 1
			if mode == "content":
				var cb = view.cui_call("node_content_begin", [])
				if cb:
					view.slider("demo_nbd_cs_" + tag + "_" + str(n["id"]), "系数", 0.0, 1.0, 0.5 + 0.1 * float(int(n["id"]) % 3), {"width": 148})
					view.checkbox("demo_nbd_cck_" + tag + "_" + str(n["id"]), "启用", true)
					view.cui_call("node_content_end", [])
			if view.cui_call("node_output", [n["out"], n["out_l"], {"type": n["tout"]}]):
				connected_pins += 1
			# 关键：node_begin 返回的是 selected 而不是容器打开状态，因此无论 selected 真假都必须 node_end
			view.cui_call("node_end", [])

		for l in st["links"]:
			var lsel = view.cui_call("node_link", [l["id"], l["from"], l["to"]])
			if lsel:
				sel_links.append(l["id"])
		view.cui_call("node_editor_end", [])

	if use_cc:
		var minx := 100000.0
		var miny := 100000.0
		var maxx := -100000.0
		var maxy := -100000.0
		for n in st["nodes"]:
			minx = minf(minx, float(n["x"]))
			miny = minf(miny, float(n["y"]))
			maxx = maxf(maxx, float(n["x"]) + float(n["w"]))
			maxy = maxf(maxy, float(n["y"]) + 140.0)
		if st["nodes"].is_empty():
			minx = 0.0
			miny = 0.0
			maxx = 400.0
			maxy = 260.0
		var cco = {"content": {"x": minx, "y": miny, "w": maxx - minx, "h": maxy - miny}}
		for k in cc_opts:
			cco[k] = cc_opts[k]
		var cc = view.cui_call("canvas_controls", ["demo_nbd_cc_" + tag, {}, cco])
		if cc["toggles"].size() > 0:
			st["cc_grid_on"] = cc["toggles"][0]
		last_view = cc["view"]
		return {"nodes": st["nodes"].size(), "links": st["links"].size(), "sel_nodes": sel_nodes, "sel_links": sel_links, "connected": connected_pins, "view": last_view, "log": st["log"], "cc": cc}

	return {"nodes": st["nodes"].size(), "links": st["links"].size(), "sel_nodes": sel_nodes, "sel_links": sel_links, "connected": connected_pins, "view": last_view, "log": st["log"]}

func _get_board(tag: String, preset: String) -> Dictionary:
	if _boards.has(tag):
		return _boards[tag]
	var items = [
		{"id": 1, "rect": {"x": 28.0, "y": 30.0, "w": 156.0, "h": 0.0}, "title": "创意便签 A", "opts": {"tone": "info"}, "extra": "拖动我或边缘调整大小"},
		{"id": 2, "rect": {"x": 250.0, "y": 110.0, "w": 156.0, "h": 0.0}, "title": "关联便签 B", "opts": {"tone": "violet"}, "extra": "双击或右键试试"},
		{"id": 3, "rect": {"x": 430.0, "y": 34.0, "w": 136.0, "h": 0.0}, "title": "目标便签", "opts": {"tone": "success"}, "extra": ""},
	]
	var links = [
		{"id": 1, "from": 1, "to": 2, "label": "启发", "opts": {}},
		{"id": 2, "from": 2, "to": 3, "label": "达成", "opts": {}},
	]
	if preset == "links":
		links = [
			{"id": 1, "from": 1, "to": 2, "label": "曲线箭头", "opts": {"path": "curve", "dash": "solid", "end_cap": "arrow", "tone": "accent", "width": 2.0}},
			{"id": 2, "from": 2, "to": 3, "label": "正交虚线", "opts": {"path": "elbow", "dash": "dashed", "start_cap": "dot", "end_cap": "arrow", "tone": "success"}},
		]
		var l3 = {"id": 3, "from": 1, "to": 3, "label": "点线直连", "opts": {"path": "straight", "dash": "dotted", "end_cap": "dot", "tone": "warning"}}
		# 调整第三张卡片位置让三种线型都能看清
		links.append(l3)
	if preset == "items":
		items[0]["opts"] = {"tone": "violet", "radius": -1.0, "pad": 16.0}
		items[0]["title"] = "胶囊圆角卡片"
		items[1]["opts"] = {"tone": "warning", "fixed_size": true, "border_width": 2.0}
		items[1]["title"] = "固定大小卡片"
		items[1]["extra"] = "只能移动，不能缩放"
		items[2]["opts"] = {"tone": "neutral", "locked": true}
		items[2]["title"] = "已锁定卡片"
		items[2]["extra"] = "位置与尺寸均已锁定"
	if preset == "label":
		links = [
			{"id": 1, "from": 1, "to": 2, "label": "单击编辑我", "opts": {"end_cap": "arrow", "tone": "accent"}},
			{"id": 2, "from": 2, "to": 3, "label": "双击文本也可", "opts": {"end_cap": "arrow", "tone": "violet"}},
		]
	var st = {"items": items, "links": links, "next_item": 20, "next_link": 20, "log": "交互提示：拖手柄连线、Delete 删除、右键空白", "act_count": {}}
	_boards[tag] = st
	return st

func _board_frame(view, tag: String, preset: String, mode: String, board_opts: Dictionary, link_over: Dictionary = {}, use_menu: bool = false) -> Dictionary:
	var st = _get_board(tag, preset)
	var bo = {"width": 580, "height": 340}
	for k in board_opts:
		bo[k] = board_opts[k]
	var bb = view.cui_call("board_begin", ["demo_nbd_bd_" + tag, {}, bo])
	var sel_items = []
	var sel_links = []
	var label_texts = []
	var rects = []
	if bb["open"]:
		# 画板事件必须在 board_begin 与 board_end 之间排空
		for i in range(16):
			var e = view.cui_call("board_item_deleted", [])
			if not e["found"]:
				break
			_remove_board_item(st["items"], st["links"], int(e["item_id"]))
			st["log"] = "事件: 删除卡片 #%d" % int(e["item_id"])
		for i in range(16):
			var e = view.cui_call("board_link_removed", [])
			if not e["found"]:
				break
			_remove_link_by_id(st["links"], int(e["id"]))
			st["log"] = "事件: 移除连线 #%d" % int(e["id"])
		for i in range(16):
			var e = view.cui_call("board_link_created", [])
			if not e["found"]:
				break
			_add_board_link(st, int(e["from"]), int(e["to"]))
			st["log"] = "事件: 新建连线 %d -> %d" % [int(e["from"]), int(e["to"])]
		if mode == "drop":
			for i in range(16):
				var d = view.cui_call("board_link_dropped", [])
				if not d["found"]:
					break
				var nid = _add_board_item(st, float(d["x"]) - 70.0, float(d["y"]) - 24.0)
				_add_board_link(st, int(d["from"]), nid)
				st["log"] = "拖线落点 (%.0f, %.0f) -> 新卡片 #%d" % [d["x"], d["y"], nid]
			for i in range(16):
				var a = view.cui_call("board_activated", [])
				if not a["found"]:
					break
				if int(a["item_id"]) < 0:
					var nid2 = _add_board_item(st, float(a["x"]) - 70.0, float(a["y"]) - 24.0, "双击新建 %d" % int(st["next_item"]))
					st["log"] = "双击空白 (%.0f, %.0f) -> 新建卡片 #%d" % [a["x"], a["y"], nid2]
				else:
					var cnt = int(st["act_count"].get(str(a["item_id"]), 0)) + 1
					st["act_count"][str(a["item_id"])] = cnt
					st["log"] = "激活卡片 #%d（第 %d 次）" % [int(a["item_id"]), cnt]
		if mode == "label":
			for i in range(16):
				var lc = view.cui_call("board_label_changed", [])
				if not lc["found"]:
					break
				for l in st["links"]:
					if int(l["id"]) == int(lc["link_id"]):
						l["label"] = lc["label"]
				st["log"] = "标签已修改: 连线 #%d -> \"%s\"" % [int(lc["link_id"]), str(lc["label"])]

		for it in st["items"]:
			var io = {}
			for k in it["opts"]:
				io[k] = it["opts"][k]
			var ib = view.cui_call("board_item_begin", [it["id"], it["rect"], io])
			it["rect"] = ib["rect"]
			if view.cui_call("board_selected", [it["id"]]):
				sel_items.append(it["id"])
			if ib["in_view"]:
				view.label(it["title"])
				if not String(it["extra"]).is_empty():
					view.muted(it["extra"])
				rects.append("#%d (%.0f,%.0f)" % [int(it["id"]), float(it["rect"]["x"]), float(it["rect"]["y"])])
				view.cui_call("board_item_end", [])

		for l in st["links"]:
			var lo = {"end_cap": "arrow", "tone": "neutral"}
			for k in l.get("opts", {}):
				lo[k] = l["opts"][k]
			for k in link_over:
				lo[k] = link_over[k]
			if mode == "label":
				lo["label_edit"] = l["label"]
			elif not String(l.get("label", "")).is_empty():
				lo["label"] = l["label"]
			var lr = view.cui_call("board_link", [l["id"], l["from"], l["to"], lo])
			if lr["selected"]:
				sel_links.append(l["id"])
			if not String(lr["label"]).is_empty():
				label_texts.append("#%d: %s" % [int(l["id"]), str(lr["label"])])
		view.cui_call("board_end", [])

	if use_menu:
		var m = view.cui_call("board_menu_begin", ["demo_nbd_bd_" + tag])
		if m["open"]:
			st["last_target"] = "item=%d link=%d (%.0f,%.0f)" % [m["item"], m["link"], m["x"], m["y"]]
			if int(m["item"]) >= 0:
				if view.cui_call("menu_item", ["删除此卡片 (id=%d)" % m["item"], {"icon": "trash", "danger": true}]):
					_remove_board_item(st["items"], st["links"], int(m["item"]))
			if int(m["link"]) >= 0:
				if view.cui_call("menu_item", ["删除此连线 (id=%d)" % m["link"], {"icon": "x", "danger": true}]):
					_remove_link_by_id(st["links"], int(m["link"]))
			if int(m["item"]) < 0 and int(m["link"]) < 0:
				if view.cui_call("menu_item", ["在此处新建卡片", {"icon": "plus"}]):
					_add_board_item(st, float(m["x"]), float(m["y"]))
			view.cui_call("menu_separator", [])
			if view.cui_call("menu_item", ["查看目标信息", {"icon": "info"}]):
				st["log"] = "菜单目标: item=%d link=%d 坐标(%.0f, %.0f)" % [int(m["item"]), int(m["link"]), m["x"], m["y"]]
			view.cui_call("board_menu_end", [])

	return {"items": st["items"].size(), "links": st["links"].size(), "sel_items": sel_items, "sel_links": sel_links, "label_texts": label_texts, "rects": rects, "log": st["log"], "view": bb["view"]}

func _ds_panel_defs() -> Array:
	return [
		{"title": "场景树###Scene", "key": "Scene", "icon": "folder"},
		{"title": "视口###Viewport", "key": "Viewport", "icon": "monitor"},
		{"title": "资源###Assets", "key": "Assets", "icon": "image"},
		{"title": "控制台###Console", "key": "Console", "icon": "terminal"},
		{"title": "检查器###Inspector", "key": "Inspector", "icon": "sliders"},
	]

func _draw_ds_panels(view, ds_tag: String, force_open: bool = false, dirty_demo: bool = false, closable_all: bool = true) -> void:
	for p in _ds_panel_defs():
		var popts = {"icon": p["icon"], "open_key": ds_tag + ":" + str(p["key"])}
		if not closable_all and p["key"] == "Viewport":
			popts["closable"] = false
		if dirty_demo and p["key"] == "Inspector":
			popts["dirty"] = true
		if force_open:
			popts["set_open"] = true
		var pr = view.cui_call("dock_panel_begin", [p["title"], true, popts])
		if pr["build"]:
			view.label(str(p["title"]).split("###")[0])
			var tag: String = ds_tag + ":" + str(p["key"])
			if p["key"] == "Scene":
				view.muted("场景层级")
				for node_line in ["▼ 主场景", "   ▸ 摄像机", "   ▸ 方向光", "   ▸ 玩家角色"]:
					view.text(str(node_line), {"size": 13, "width": "fill", "color": "text_secondary"})
			elif p["key"] == "Viewport":
				view.box_begin({"dir": "column", "width": "fill", "height": 120, "bg": "surface_muted", "pad": 10, "gap": 6, "radius": 6})
				view.secondary("3D 主视口预览区")
				view.muted("拖拽其它面板标签到此区四边或窗口外缘，可触发边缘分栏/合并停靠；也可拖动分隔条调比例。")
				view.box_end()
			elif p["key"] == "Assets":
				view.muted("资源目录（点击筛选类型）")
				view.row_begin({"width": "fill", "gap": 4, "wrap": true})
				for folder in ["models/", "textures/", "audio/", "shaders/"]:
					view.badge(str(folder), {"tone": "info", "size": "sm"})
				view.row_end()
				view.text("models/hero.glb\ntextures/albedo_01.png\naudio/theme_loop.ogg", {"size": 12, "font": "mono", "width": "fill"})
			elif p["key"] == "Console":
				view.text("[INFO] 编辑器就绪\n[INFO] 场景加载完成\n[LOG] 渲染帧率 60 FPS\n[WARN] 未使用资源 2 个\n[INFO] 编译通过", {"size": 12, "font": "mono", "width": "fill"})
			elif p["key"] == "Inspector":
				view.slider("demo_nbd_insp_s_" + ds_tag, "曝光", -2.0, 2.0, 0.0, {"size": "sm"})
				view.slider("demo_nbd_insp_e_" + ds_tag, "金属度", 0.0, 1.0, 0.35, {"size": "sm"})
				view.checkbox("demo_nbd_insp_c_" + ds_tag, "投射阴影", true, {"size": "sm"})
			view.cui_call("dock_panel_end", [])

func preview(page_id: String, view) -> void:
	view.column_begin({"width": 620, "gap": 10, "align": "start"})
	match page_id:
		"node_editor":
			var r = _graph_frame(view, "main", "default", "basic", {"width": 580, "height": 360, "minimap": true})
			view.row_begin({"width": 580, "gap": 12, "align": "center"})
			view.badge("节点 %d" % int(r["nodes"]), {"tone": "accent"})
			view.badge("连线 %d" % int(r["links"]), {"tone": "success"})
			view.muted("缩放 %.2f · 选中节点 %s" % [float(r["view"]["zoom"]), str(r["sel_nodes"])])
			view.row_end()
			view.muted("滚轮缩放，中键或空格+拖拽平移，拖引脚连线，选中后按 Delete 删除，F 适应视图。")
		"node_card":
			var r = _graph_frame(view, "card", "wide", "card", {"width": 580, "height": 350, "plain": false})
			view.secondary("拖动任意卡片查看坐标变化（selected 与 x/y 实时回传）：")
			for n in _get_graph("card", "wide")["nodes"]:
				view.muted("#%d %s: (%.1f, %.1f) 宽=%.0f" % [int(n["id"]), str(n["title"]), float(n["x"]), float(n["y"]), float(n["w"])])
			view.muted("提示：node_begin 返回的是选中状态而非容器开关，所以上面无论是否选中都已配对 node_end。")
		"node_pins":
			var r = _graph_frame(view, "pins", "typed", "pins", {"width": 580, "height": 360, "minimap": true})
			view.label("同色引脚才能互连（颜色(1) 配 颜色(1)，数值(2) 配 数值(2)）")
			view.muted("当前已有连线的引脚数：%d / 8 · 连线数：%d" % [int(r["connected"]), int(r["links"])])
		"node_content":
			var r = _graph_frame(view, "content", "default", "content", {"width": 580, "height": 380, "minimap": true})
			view.muted("每张节点卡片内嵌了滑块与复选框，随视图缩放；连线数 " + str(r["links"]))
		"node_links":
			var r = _graph_frame(view, "links", "wide", "links", {"width": 580, "height": 350, "minimap": false})
			view.secondary("点击连线可选中（选中态变亮并显示在线条上方），当前选中连线 id: " + str(r["sel_links"]))
			view.muted("连线总数：" + str(r["links"]) + "；node_link 每次返回该线是否选中。")
		"node_events":
			var r = _graph_frame(view, "events", "default", "events", {"width": 580, "height": 330, "minimap": true})
			if view.button("恢复默认节点与连线", {"variant": "secondary", "size": "sm"}):
				_reset_graph_full(view, "events")
			view.label("最近事件：" + str(r["log"]))
			view.muted("用 for i in range(16) 有界循环本帧排空事件后，下方数据即真实模型：节点 " + str(r["nodes"]) + " 个，连线 " + str(r["links"]) + " 条。")
		"board_canvas":
			var r = _board_frame(view, "canvas", "default", "plain", {"width": 580, "height": 340, "minimap": true, "snap": 16})
			view.label("选中卡片 id：" + str(r["sel_items"]) + "（board_selected 实时查询）")
			view.muted("网格吸附 snap=16 已开启；空白处拖拽平移，Shift+拖拽框选，滚轮缩放，F 适应全部。")
		"board_item":
			var r = _board_frame(view, "items", "items", "items", {"width": 580, "height": 330, "snap": 10})
			view.secondary("卡片实时位置（来自 board_item_begin 返回的持久 rect）：")
			view.muted("  ·  ".join(PackedStringArray(r["rects"])))
			view.muted("三张卡片分别为胶囊圆角、固定大小（fixed_size）与完全锁定（locked）。")
		"board_link":
			var r = _board_frame(view, "links", "links", "links", {"width": 580, "height": 340}, {"end_cap": "arrow"})
			view.label("样式演示：曲线箭头（实线）/ 正交虚线（圆点起点）/ 点线直连")
			view.muted("点击线可查看 selected；选中连线：" + str(r["sel_links"]) + " · 标签：" + str(r["label_texts"]))
		"board_events":
			var r = _board_frame(view, "events", "default", "events", {"width": 580, "height": 330, "minimap": false})
			view.label("最近事件：" + str(r["log"]))
			view.muted("真实模型规模：卡片 %d 张，连线 %d 条（拖卡片边缘手柄连线、选中后按 Delete 删除）" % [int(r["items"]), int(r["links"])])
		"board_drop_activate":
			var r = _board_frame(view, "drop", "default", "drop", {"width": 580, "height": 350, "minimap": true})
			view.secondary("玩法：1) 从卡片悬停手柄拖到空白处松手自动建新卡；2) 双击空白建新卡；3) 双击已有卡片计数。")
			view.label("最近动态：" + str(r["log"]))
			view.muted("当前卡片数 " + str(r["items"]) + " · 连线数 " + str(r["links"]))
		"board_label_edit":
			var r = _board_frame(view, "label", "label", "label", {"width": 580, "height": 300}, {})
			view.label("点击连线中点的胶囊即可原地输入，Enter 提交 / Esc 取消")
			view.label("最近标签事件：" + str(r["log"]))
			view.muted("当前标签文本：" + "  |  ".join(PackedStringArray(r["label_texts"])))
		"board_context_menu":
			var r = _board_frame(view, "ctxmenu", "default", "plain", {"width": 580, "height": 330}, {}, true)
			view.secondary("在卡片、连线或空白画布上点右键（或选中后按 Shift+F10）打开上下文菜单")
			view.muted("当前卡片 " + str(r["items"]) + " 张 · 连线 " + str(r["links"]) + " 条 · " + str(r["log"]))
		"canvas_controls":
			var r = _graph_frame(view, "cc", "default", "basic", {"width": 580, "height": 340, "minimap": false}, true, {
				"steps": [0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0],
				"toggles": [{"icon": "grip", "label": "显示背景网格", "on": true, "key": "grid"}],
			})
			var cc = r["cc"]
			view.secondary("控制轨已悬浮在编辑器右边缘：使用自定义缩放预设，自定义开关实时控制网格显隐。")
			view.muted("flags=" + str(cc["flags"]) + " · zoomed=" + str(cc["zoomed"]) + " · 当前 zoom=%.3f" % float(cc["view"]["zoom"]))
		"dock_icon_bar":
			view.label("应用底部图标 Dock（指针悬停图标体验放大效果）：")
			view.gap(28)
			view.cui_call("dock_begin", ["demo_nbd_dock_main", {"size": 50, "magnify": 1.65}])
			for item in [["house", "主页"], ["folder", "文件"], ["search", "搜索"], ["star", "收藏"]]:
				if view.cui_call("dock_item", [item[0], item[1], {}]):
					_dock_clicks = "点击了：" + str(item[1])
			view.cui_call("dock_separator", [])
			for item in [["image", "相册"], ["mail", "邮件"], ["settings", "设置"]]:
				if view.cui_call("dock_item", [item[0], item[1], {}]):
					_dock_clicks = "点击了：" + str(item[1])
			view.cui_call("dock_end", [])
			view.gap(8)
			view.secondary(_dock_clicks if not _dock_clicks.is_empty() else "尚未点击图标（点击任意图标试试）")
			view.muted("dock 是底部放大图标栏；dockspace 才是 IDE 分栏停靠工作区，两者不要混淆。")
		"dock_item":
			view.label("带颜色、运行圆点与角标的图标项：")
			view.gap(28)
			view.cui_call("dock_begin", ["demo_nbd_dock_badges", {"size": 46, "magnify": 1.5}])
			var specs = [
				{"icon": "message", "label": "消息(108 显示 99+)", "opts": {"color": "#3b82f6", "running": true, "badge": 108}},
				{"icon": "mail", "label": "邮件(5)", "opts": {"color": "#22c55e", "badge": 5}},
				{"icon": "bell", "label": "通知(12)", "opts": {"color": "#f59e0b", "running": true, "badge": 12}},
				{"icon": "house", "label": "主页(运行中)", "opts": {"color": "#8b5cf6", "running": true}},
				{"icon": "trash", "label": "废纸篓", "opts": {}},
			]
			var hit_idx := -1
			for i in specs.size():
				if view.cui_call("dock_item", [specs[i]["icon"], specs[i]["label"], specs[i]["opts"]]):
					hit_idx = i
			view.cui_call("dock_end", [])
			if hit_idx >= 0:
				_dock_clicks = "刚点击了：" + str(specs[hit_idx]["label"])
			view.gap(8)
			view.secondary(_dock_clicks if not _dock_clicks.is_empty() else "点击上方彩色图标查看返回值（bool）")
		"dockspace":
			view.column_begin({"width": 620, "gap": 10, "align": "start"})
			view.text("工作区（IDE）：把标签拖到其它面板左/右/上/下四边分栏、拖到标签栏合并成组、拖到最外缘停靠整窗，或拖分隔条调宽。", {"width": "fill", "size": 13, "color": "text_secondary"})
			view.row_begin({"width": "fill", "gap": 8, "wrap": true})
			if view.button("三栏经典布局", {"variant": "primary", "size": "sm"}):
				view.cui_call("dock_load", ["demo_nbd_ds_main", "dock1 h0.22([*Scene],h0.68([*Viewport,Assets],[*Inspector,Console]))"])
			if view.button("左右双栏布局", {"variant": "outline", "size": "sm"}):
				view.cui_call("dock_load", ["demo_nbd_ds_main", "dock1 h0.45([*Scene,*Viewport,Inspector],[*Assets,Console])"])
			if view.button("上下主视口布局", {"variant": "outline", "size": "sm"}):
				view.cui_call("dock_load", ["demo_nbd_ds_main", "dock1 v0.72([*Viewport,Scene],h0.5([*Console],[*Inspector,Assets]))"])
			if view.button("重开已关闭面板", {"variant": "outline", "size": "sm"}):
				_ds_main_force_open = true
			if view.checkbox("demo_ds_shortcuts_cb", "快捷键 Ctrl+Tab / Ctrl+W", _ds_main_shortcuts):
				_ds_main_shortcuts = not _ds_main_shortcuts
			view.row_end()
			view.cui_call("dockspace_begin", ["demo_nbd_ds_main", {
				"layout": "dock1 h0.22([*Scene],h0.68([*Viewport,Assets],[*Inspector,Console]))",
				"width": 620, "height": 380, "min_panel_width": 90, "min_panel_height": 90, "shortcuts": _ds_main_shortcuts,
			}])
			_draw_ds_panels(view, "main_ds", _ds_main_force_open)
			view.cui_call("dockspace_end", [])
			_ds_main_force_open = false
			var live_ds = view.cui_call("dock_save", ["demo_nbd_ds_main"])
			view.muted("实时序列化布局（拖动标签/分隔条后此串实时变化，dock_load 可恢复）：")
			view.code(str(live_ds["text"]))
			view.muted("面板以 ### 后的名字（Scene / Viewport / Assets / Inspector / Console）作为停靠身份，标签上显示中文名。快捷键需开启后在工作区内生效。")
			view.column_end()
		"dock_panel":
			view.row_begin({"width": 600, "gap": 10, "align": "center"})
			if view.button("重新打开所有面板", {"variant": "secondary", "size": "sm"}):
				_dock_panel_force_open = true
			view.muted("Inspector 带 dirty 圆点；Viewport 设为 closable=false 不可关闭。")
			view.row_end()
			view.cui_call("dockspace_begin", ["demo_nbd_ds_panel", {
				"layout": "dock1 h0.5([*Scene,Assets,Inspector],[*Viewport,Console])", "width": 600, "height": 320,
			}])
			_draw_ds_panels(view, "pnl_ds", _dock_panel_force_open, true, false)
			view.cui_call("dockspace_end", [])
			_dock_panel_force_open = false
			view.muted("关闭按钮写入的 open=false 保存在 C++ bstate（dock_open:<open_key>）中，点上方按钮通过 opts.set_open 恢复。")
		"dock_layout_io":
			var ds_id = "demo_nbd_ds_io"
			view.row_begin({"width": 600, "gap": 8, "wrap": true})
			if view.button("保存布局快照", {"variant": "primary", "size": "sm"}):
				_dock_saved_text = str(view.cui_call("dock_save", [ds_id])["text"])
				_dock_io_msg = "已保存布局快照"
			if view.button("恢复保存的快照", {"variant": "secondary", "size": "sm"}):
				if not _dock_saved_text.is_empty():
					var ok = view.cui_call("dock_load", [ds_id, _dock_saved_text])
					_dock_io_msg = "恢复布局返回: " + str(ok)
			if view.button("左右双栏预设", {"variant": "secondary", "size": "sm"}):
				var ok1 = view.cui_call("dock_load", [ds_id, "dock1 h0.28([*Scene,Assets],[*Viewport,Console,Inspector])"])
				_dock_io_msg = "加载左右双栏返回: " + str(ok1)
			if view.button("上下分栏预设", {"variant": "secondary", "size": "sm"}):
				var ok2 = view.cui_call("dock_load", [ds_id, "dock1 v0.62([*Viewport,Scene],[*Console,Assets,Inspector])"])
				_dock_io_msg = "加载上下分栏返回: " + str(ok2)
			if view.button("测试非法文本", {"variant": "outline", "size": "sm"}):
				var ok3 = view.cui_call("dock_load", [ds_id, "this is not a dock layout"])
				_dock_io_msg = "非法文本返回（应为 false 且布局不变）: " + str(ok3)
			view.row_end()
			view.cui_call("dockspace_begin", [ds_id, {
				"layout": "dock1 h0.5([*Scene,Assets],[*Viewport,Console,Inspector])", "width": 600, "height": 280,
			}])
			_draw_ds_panels(view, "io_ds")
			view.cui_call("dockspace_end", [])
			var live = view.cui_call("dock_save", [ds_id])
			view.secondary(_dock_io_msg)
			view.muted("当前实时布局（dock_save 返回 length=" + str(live["length"]) + "）：")
			view.code(str(live["text"]))
	view.column_end()
