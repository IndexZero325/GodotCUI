extends RefCounted

var card_click_count: int = 0
var card_selected_idx: int = 0
var nav_sel: int = 0
var side_sel: int = 0
var crumb_last: int = -1
var stepper_cur: int = 1
var status_last: String = "就绪"
var sr_target: int = -1
var sr_pending: bool = false
var dt_model: Array = [
	{"title": "main.cpp", "icon": "code", "tooltip": "入口源码", "dirty": false},
	{"title": "cui.h", "icon": "file", "tooltip": "公共头文件", "dirty": true},
	{"title": "README.md", "icon": "file_text", "dirty": false},
	{"title": "demo.gd", "icon": "code", "dirty": false},
]

func category_name() -> String:
	return "导航与工具栏"

func items() -> Array:
	return [
		{"id": "card", "cat": "布局容器", "title": "卡片容器 card", "method": "card_begin", "brief": "带边框/弱色背景的内容卡片容器", "methods": ["card_begin", "card_end"]},
		{"id": "card_hover", "cat": "布局容器", "title": "可交互卡片 card_hoverable", "method": "card_begin", "brief": "悬浮抬升、点击与选中描边卡片", "methods": ["card_begin", "card_end"]},
		{"id": "accordion", "cat": "布局容器", "title": "折叠面板 accordion", "method": "accordion_begin", "brief": "带高度动画的折叠/展开面板", "methods": ["accordion_begin", "accordion_end"]},
		{"id": "split", "cat": "布局容器", "title": "水平分栏 split", "method": "split_begin", "brief": "左右双栏与可拖拽分隔条", "methods": ["split_begin", "split_next", "split_end"]},
		{"id": "split_vertical", "cat": "布局容器", "title": "垂直分栏 split_vertical", "method": "split_begin", "brief": "上下双栏与可拖拽分隔条", "methods": ["split_begin", "split_next", "split_end"]},
		{"id": "tabs", "title": "下划线标签页 tabs", "method": "tabs", "brief": "下划线样式的标签切换条", "methods": ["tabs"]},
		{"id": "tabs_pill", "title": "胶囊标签页 tabs_pill", "method": "tabs", "brief": "胶囊分段样式、图标与徽标标签", "methods": ["tabs"]},
		{"id": "doc_tabs", "title": "文档标签页 doc_tabs", "method": "doc_tabs", "brief": "编辑器式可关闭/脏点/重排标签", "methods": ["doc_tabs"]},
		{"id": "tab_bar", "title": "底部标签栏 tab_bar", "method": "tab_bar", "brief": "移动端底部导航栏（图标+数字角标）", "methods": ["tab_bar"]},
		{"id": "nav_item", "title": "侧边导航项 nav_item", "method": "nav_item", "brief": "带图标、角标与滑动高亮的侧边项", "methods": ["nav_item"]},
		{"id": "nav_section", "title": "导航分组 nav_section", "method": "nav_section", "brief": "带小标题分组的完整侧边导航", "methods": ["nav_section", "nav_item"]},
		{"id": "breadcrumb", "title": "面包屑 breadcrumb", "method": "breadcrumb", "brief": "层级路径链接，返回被点层级下标", "methods": ["breadcrumb"]},
		{"id": "pagination", "title": "分页器 pagination", "method": "pagination", "brief": "页码按钮、省略号与窄容器自适应", "methods": ["pagination"]},
		{"id": "stepper", "title": "流程步骤条 stepper", "method": "stepper", "brief": "多步骤流程进度展示与标签折叠", "methods": ["stepper"]},
		{"id": "toolbar", "title": "普通工具栏 toolbar", "method": "toolbar_begin", "brief": "plain 样式横条工具栏、分隔与弹簧", "methods": ["toolbar_begin", "toolbar_end", "toolbar_button", "toolbar_separator", "toolbar_spacer"]},
		{"id": "toolbar_grouped", "title": "分组工具栏 toolbar_grouped", "method": "toolbar_begin", "brief": "grouped 凸起分组、主按钮与窄宽溢出菜单", "methods": ["toolbar_begin", "toolbar_end", "toolbar_group_begin", "toolbar_group_end", "toolbar_button", "toolbar_primary", "toolbar_separator"]},
		{"id": "toolbar_floating", "title": "悬浮工具栏 toolbar_floating", "method": "toolbar_begin", "brief": "floating 带边框胶囊工具栏", "methods": ["toolbar_begin", "toolbar_end", "toolbar_group_begin", "toolbar_group_end", "toolbar_button", "toolbar_separator"]},
		{"id": "toolbar_toggle", "title": "开关工具按钮 toolbar_toggle", "method": "toolbar_button", "brief": "工具栏内可切换按下态与主题色的按钮", "methods": ["toolbar_button", "toolbar_begin", "toolbar_end", "toolbar_separator"]},
		{"id": "toolbar_radio", "title": "工具栏单选组 toolbar_radio", "method": "toolbar_radio", "brief": "工具栏内嵌互斥图标选择组", "methods": ["toolbar_radio", "toolbar_begin", "toolbar_end", "toolbar_group_begin", "toolbar_group_end"]},
		{"id": "toolbar_cycle", "title": "循环选择器 toolbar_cycle", "method": "toolbar_cycle", "brief": "点击在多个选项间循环的小选择器", "methods": ["toolbar_cycle", "toolbar_begin", "toolbar_end", "toolbar_spacer", "toolbar_button"]},
		{"id": "flyout_mark", "title": "子菜单角标 flyout_mark", "method": "flyout_mark", "brief": "给前一个按钮右下角添加展开小三角", "methods": ["flyout_mark", "toolbar_button", "toolbar_begin", "toolbar_end"]},
		{"id": "status_bar", "title": "状态栏 status_bar", "method": "status_bar_begin", "brief": "底部状态栏：文本、可点项、右对齐弹簧", "methods": ["status_bar_begin", "status_bar_end", "status_bar_text", "status_bar_item", "status_bar_spacer"]},
		{"id": "status_bar_progress", "title": "状态栏进度 status_progress", "method": "status_bar_progress", "brief": "状态栏内确定/不确定小型进度条", "methods": ["status_bar_progress", "status_bar_begin", "status_bar_end", "status_bar_text"]},
		{"id": "kbd", "title": "键盘键帽 kbd", "method": "kbd", "brief": "快捷键键帽组（空格分隔拆成多个键）", "methods": ["kbd"]},
		{"id": "scroll_to", "title": "滚动定位 scroll_to", "method": "scroll_to", "brief": "把指定 id 的滚动容器平滑滚到目标 y", "methods": ["scroll_to"]},
		{"id": "scroll_reveal", "title": "滚动可见 scroll_reveal", "method": "scroll_reveal", "brief": "以最小滚动量把指定行滚入可视区", "methods": ["scroll_reveal"]},
	]

func docs() -> Dictionary:
	return {
		"card": {
			"intro": "通用卡片容器（cui_card_begin / cui_card_end），自带圆角面板背景、1px 边框与内边距。注意 cui_card_begin 返回的是 clicked（仅 hoverable 时可能为 true），容器始终打开，因此无论返回值如何都必须配对 card_end（或用本封装自动帧末闭合）。适合包裹表单分组、信息块与列表项。",
			"code": "# 容器始终打开，不要写成 if begin(...):\nview.cui_call(\"card_begin\", [{\"id\": \"info_card\", \"width\": 520, \"pad\": 20, \"gap\": 10}])\nview.label(\"账户信息\")\nview.secondary(\"卡片内部可以自由组合文本、按钮与其他控件。\")\nview.cui_call(\"card_end\", [])\n# 若 opts.hoverable 为 true，可这样接收点击：\nvar clicked = view.cui_call(\"card_begin\", [{\"id\": \"click_card\", \"width\": 520, \"hoverable\": true, \"pad\": 16}])\nview.label(\"点我试试\")\nview.cui_call(\"card_end\", [])\nif clicked:\n\tprint(\"卡片被点击\")",
			"opts": [
				["args[0] (opts)", "Dictionary，字段同 cui_card_opts"],
				["opts.id", "卡片身份 id（字符串），用于 hoverable 交互与稳定定位，建议显式传入"],
				["opts.width / opts.height", "cui_size：数字固定像素、\"fill\"/\"grow\"、\"fit\" 或 \"50%\"；默认 fit"],
				["opts.min_width / opts.max_width", "最小/最大宽度（float，>0 生效），常用于 fill 限宽"],
				["opts.pad / pad_x / pad_y", "内边距；pad_x、pad_y 未设或 <=0 时回落到 pad（默认 24）"],
				["opts.gap / dir / align / wrap", "子项间距（默认 12）、布局方向（\"column\"/\"row\"/\"stack\"/\"grid\"）、交叉轴对齐与行换行"],
				["opts.muted / selected", "muted=true 使用弱色表面且无描边；selected=true 使用强调色描边"],
				["opts.hoverable", "开启悬浮抬升阴影与点击交互，begin 返回 true 表示本帧被点击"],
				["card_end()", "关闭卡片容器（内部走 pop_scope(\"card\")，与 begin 的自动闭合栈配对）"],
				["返回值", "card_begin 返回 bool（clicked）；card_end 返回是否成功关闭"],
			],
		},
		"card_hover": {
			"intro": "开启 hoverable 的卡片会获得可聚焦键盘交互、悬浮上浮与投影加深，并在点击时返回 true。配合 selected（强调色描边）、muted（弱色无描边）可以搭出选项卡式选择器或设置项卡片。选中逻辑由调用方维护：点击返回 true 后更新自己的变量再写入选中项的 selected。",
			"code": "for i in range(3):\n\tvar clicked = view.cui_call(\"card_begin\", [{\n\t\t\"id\": \"opt_card_%d\" % i, \"width\": 250, \"hoverable\": true,\n\t\t\"selected\": card_selected_idx == i, \"pad\": 14\n\t}])\n\tview.label(\"方案 %s\" % [\"A\", \"B\", \"C\"][i])\n\tview.muted(\"点击卡片切换选中状态\")\n\tview.cui_call(\"card_end\", [])\n\tif clicked:\n\t\tcard_selected_idx = i",
			"opts": [
				["args[0].id", "hoverable 时强烈建议显式给定，保证交互 id 稳定"],
				["args[0].hoverable", "true 开启点击、焦点环与悬浮位移"],
				["args[0].selected", "true 显示 accent 强调色描边"],
				["args[0].muted", "true 改为无描边的弱底色卡片"],
				["返回值", "bool：本帧卡片是否被点击（仅在 hoverable=true 时可能出现 true）"],
			],
		},
		"accordion": {
			"intro": "折叠面板/披露列表（cui_accordion_begin），标题栏点击或回车切换 open，内容区带高度与透明度动画并在折叠关闭时自动禁用内部输入。C 函数返回 true 只表示内容子容器已打开（false 时头部画完即关闭外层，未打开内容容器）。因此内容代码与 accordion_end 都应放在返回字典 body_open == true 的分支里，与 C 的 if (cui_accordion_begin(...)) { ... cui_accordion_end(); } 一致。",
			"code": "var r1 = view.cui_call(\"accordion_begin\", [\"账户设置\", true, \"acc1\"])\nif r1[\"body_open\"]:\n\tview.text(\"这里放设置项、复选框或任意控件。\")\n\tview.cui_call(\"accordion_end\", [])\n# r1 字段：open（当前展开状态）、changed（本帧是否切换）、body_open（内容容器是否打开）\n# open 状态持久保存在 int/bool state：view.get_ui_state(\"accordion:acc1\")",
			"opts": [
				["args[0] (title)", "标题文字（字符串），同时作为默认状态标识"],
				["args[1] (default_open)", "首次创建时的展开默认值（bool），之后由点击自动翻转"],
				["args[2] (state_key)", "可选状态键后缀；省略时用 title。完整状态键为 \"accordion:\" + 该值，可用 view.get_ui_state(key) 读取"],
				["返回值 (Dictionary)", "{ open: bool 最新展开状态, changed: bool 本帧是否翻转, body_open: bool 内容容器是否打开 }"],
				["配对规则", "body_open 为 true 时 handler 已 push_scope(\"accordion\")；在 if body_open 内写内容并调 accordion_end。若忘记调用 accordion_end，帧末自动闭合器也会正确闭合"],
			],
		},
		"split": {
			"intro": "可调整比例的双栏分割视图（cui_split_begin / split_next / split_end）。在两个窗格之间必须调用一次 split_next 来关闭第一窗格、绘制分隔条并打开第二窗格。ratio 表示第一栏占比（0..1），由内部 float_state 持久保存并随拖拽实时更新。默认 height 是 fill，预览或独立使用时务必显式给 height 数值。",
			"code": "var sr = view.cui_call(\"split_begin\", [\"hsplit1\", 0.4, {\"width\": 560, \"height\": 180, \"min_first\": 120, \"min_second\": 120}])\nview.column_begin({\"width\": \"fill\", \"pad\": 8, \"gap\": 6})\nview.label(\"左栏（占比 %.2f）\" % sr[\"ratio\"])\nview.muted(\"拖动中间分隔条调整比例\")\nview.column_end()\nview.cui_call(\"split_next\", [])\nview.column_begin({\"width\": \"fill\", \"pad\": 8, \"gap\": 6})\nview.label(\"右栏内容\")\nview.secondary(\"比例持久键：split:hsplit1:ratio\")\nview.column_end()\nview.cui_call(\"split_end\", [])",
			"opts": [
				["args[0] (id)", "分栏唯一 id（字符串），拖拽状态按此 id 关联"],
				["args[1] (default_ratio)", "初始第一栏比例（0..1，默认 0.5）；内部状态键为 split:<id>:ratio"],
				["args[2].width / height", "cui_size 尺寸；width 默认 fill，height 默认 fill（建议显式给像素高度）"],
				["args[2].min_first / min_second", "两栏最小尺寸（像素），未设或 <=0 时默认 120"],
				["args[2].vertical", "true 改为上下垂直分栏（默认 false 左右水平分栏）"],
				["返回值", "split_begin 返回 {\"ratio\": float, \"changed\": bool}；split_next / split_end 返回 bool"],
			],
		},
		"split_vertical": {
			"intro": "把 split_opts.vertical 设为 true 即得到上下分割的垂直分栏，常用于编辑器源码区/终端区或画布/属性区布局。分隔条悬停或拖动时手柄高亮显示 accent 色，支持键盘光标变化提示。同样需要在两栏之间调用 split_next 并以 split_end 收尾。",
			"code": "var sr = view.cui_call(\"split_begin\", [\"vsplit1\", 0.55, {\"vertical\": true, \"width\": 560, \"height\": 240, \"min_first\": 60, \"min_second\": 60}])\nview.label(\"上方区域（可拖动下方横线）\")\nview.cui_call(\"split_next\", [])\nview.label(\"下方区域\")\nview.cui_call(\"split_end\", [])",
			"opts": [
				["args[2].vertical", "设为 true 开启垂直方向"],
				["args[2].height", "垂直分栏总高度，建议固定像素如 240（避免 fill 在无界父容器中高度为 0）"],
				["args[2].min_first / min_second", "上下栏最小高度（像素），默认 120；空间不足时按比例压缩"],
				["返回值", "{\"ratio\": 第一栏比例, \"changed\": 本帧拖拽是否改变比例}"],
			],
		},
		"tabs": {
			"intro": "标准下划线标签切换条（cui_tabs_ex）。注意 tabs_ex 是单次调用组件，不是 begin/end 容器：它只画标签条本身并更新 *index，标签页下方的内容需要你自己根据返回的 index 绘制。标签过宽时自动横向滚动并在切换选中项时把新标签滚入视野。支持方向键左右切换。",
			"code": "var r = view.cui_call(\"tabs\", [\"my_tabs\", [\"概览\", \"成员\", \"活动\"], 0, {\"variant\": \"underline\"}])\nvar idx = int(r[\"index\"])\nview.box_begin({\"width\": 560, \"pad\": 14})\nview.label(\"当前标签：\" + str(idx))\nview.box_end()\n# r[\"changed\"] 表示本帧选中下标是否改变；状态键为 tabs:<id>:index",
			"opts": [
				["args[0] (id)", "标签条唯一 id（字符串）"],
				["args[1] (items)", "标签文字数组 Array 或 PackedStringArray（内部合并 C 的 items+count，上限 32 个）"],
				["args[2] (default_index)", "初始选中下标，默认 0；内部 int_state 键 tabs:<id>:index"],
				["opts.variant", "\"underline\"（默认）或 \"pill\"（胶囊样式）"],
				["opts.icons", "可选图标名数组，与 items 对应；缺项补 null"],
				["opts.badges", "可选文本徽标数组，与 items 对应；空字符串项自动省略"],
				["opts.full_width", "true 拉伸占满父容器宽度"],
				["opts.size", "\"md\"（默认）/ \"sm\" / \"lg\" 控件尺寸"],
				["返回值", "Dictionary {\"index\": 最新下标, \"changed\": 本帧是否变化}；不返回容器打开状态"],
			],
		},
		"tabs_pill": {
			"intro": "将 variant 设为 \"pill\" 后，tabs_ex 渲染成胶囊式分段选择条，常用于视图过滤或模式切换。搭配 icons（前置图标）、badges（计数小徽标）与 full_width 可以组成紧凑的工具切换控件。同样单次调用并返回 index，不管理内容区。",
			"code": "var r = view.cui_call(\"tabs\", [\"pill_tabs\", [\"全部\", \"进行中\", \"已完成\"], 0, {\n\t\"variant\": \"pill\", \"icons\": [\"inbox\", \"clock\", \"circle_check\"],\n\t\"badges\": [\"12\", \"3\", \"9\"], \"size\": \"md\"\n}])\nview.secondary(\"当前过滤：\" + str(r[\"index\"]))",
			"opts": [
				["opts.variant", "设为 \"pill\" 使用胶囊分段外观"],
				["opts.icons", "图标名字符串数组（如 \"inbox\"/\"clock\"/\"circle_check\"，或 \"bold\"/\"code\" 等图标宏名）"],
				["opts.badges", "文字徽标数组，如 [\"12\", \"3\", \"\"]，空串不画徽标"],
				["opts.full_width", "true 时 pill 样式会均匀铺满整行"],
				["返回值", "{\"index\": 选中下标, \"changed\": 是否变化}"],
			],
		},
		"doc_tabs": {
			"intro": "编辑器风格的文档标签栏（cui_doc_tabs_ex），支持点击选择、左侧关闭 x、鼠标中键关闭、脏标记圆点（悬停变回 x）、拖拽重排以及方向键/Home/End/Delete 键盘操作。组件不会自行删除或移动你的 tabs 数组：close、move_from、move_to 通过返回字典报告，由调用方应用到自己的数据模型。",
			"code": "var r = view.cui_call(\"doc_tabs\", [\"editor_tabs\", doc_tabs_array, 0, {}])\n# doc_tabs_array 元素为 {title, icon, tooltip, dirty} Dictionary（也接受纯字符串 title）\nif int(r[\"close\"]) >= 0:\n\tdoc_tabs_array.remove_at(int(r[\"close\"]))\nif int(r[\"move_from\"]) >= 0:\n\tvar m = doc_tabs_array[int(r[\"move_from\"])]\n\tdoc_tabs_array.remove_at(int(r[\"move_from\"]))\n\tdoc_tabs_array.insert(int(r[\"move_to\"]), m)\n# 当前选中下标在 r[\"selected\"]（已持久化于 int_state: doc_tabs:<id>:selected）",
			"opts": [
				["args[0] (id)", "组件唯一 id（字符串）"],
				["args[1] (tabs)", "标签数组；每项 Dictionary 支持 title（可加 ##key 区分同名）、icon、tooltip、dirty，或直接传字符串"],
				["args[2] (default_selected)", "初始选中下标，默认 0；内部状态键 doc_tabs:<id>:selected"],
				["opts.shortcuts", "true 启用全局 Ctrl+Tab / Ctrl+Shift+Tab / Ctrl+W 等快捷键（演示默认关闭）"],
				["opts.no_close", "true 隐藏关闭 x 并禁用中键/Delete/Ctrl+W 关闭"],
				["opts.no_reorder", "true 禁止拖拽和 Shift+Left/Right 重排"],
				["返回值 (Dictionary)", "{ changed: bool 选中是否变化, selected: int 当前选中, close: int 请求关闭下标(-1 无), move_from: int, move_to: int 请求移动(-1 无) }"],
			],
		},
		"tab_bar": {
			"intro": "移动端/紧凑界面底部标签栏（cui_tab_bar_ex），每项以大图标为主并带小标签和红色数字角标（badge>9 显示 9+）。选中项背后有一颗平滑滑动的胶囊底色。支持点击与左右方向键移动焦点。内容区同样由调用方根据 selected 自行切换。",
			"code": "var items = [\n\t{\"icon\": \"home\", \"label\": \"首页\"},\n\t{\"icon\": \"mail\", \"label\": \"消息\", \"badge\": 5},\n\t{\"icon\": \"user\", \"label\": \"我的\"}\n]\nvar r = view.cui_call(\"tab_bar\", [\"mobile_bar\", items, 0, {\"width\": 360}])\n# r[\"selected\"] 为当前下标；内部状态键 tab_bar:<id>:selected",
			"opts": [
				["args[0] (id)", "组件唯一 id（字符串）"],
				["args[1] (items)", "数组，元素为 {icon, label, badge} Dictionary，也可简写为 label 字符串"],
				["args[2] (default_selected)", "初始选中下标，默认 0"],
				["opts.width", "cui_size，默认 fill"],
				["opts.labels_on_selected_only", "true 时只有选中项显示文字标签，其余仅显示图标"],
				["返回值", "Dictionary {\"selected\": 最新下标, \"changed\": 本帧是否改变}"],
			],
		},
		"nav_item": {
			"intro": "侧边栏导航项（cui_nav_item_ex），点击返回 true 但不会自行修改 opts.selected——selected 由应用维护，同一 group 的 selected=true 项会共享一颗平滑滑动的圆角高亮块。配合 badge 在右端显示数量或状态文字。适合桌面应用左侧主导航。",
			"code": "# 在 GDScript 脚本成员变量中保存 sel_idx\nvar labels = [\"工作台\", \"项目列表\", \"消息中心\"]\nvar icons = [\"dashboard\", \"folder\", \"bell\"]\nfor i in range(labels.size()):\n\tvar clicked = view.cui_call(\"nav_item\", [labels[i], {\n\t\t\"icon\": icons[i], \"selected\": nav_sel == i,\n\t\t\"group\": \"main_side\", \"badge\": \"3\" if i == 2 else \"\"\n\t}])\n\tif clicked:\n\t\tnav_sel = i",
			"opts": [
				["args[0] (label)", "导航文字；同时作为交互 id 来源，同一组内应保持唯一"],
				["opts.icon", "图标名字符串，如 \"home\"、\"search\"、\"settings\""],
				["opts.badge", "右侧小字文本（如 \"12\"），不需要时可省略或传空串"],
				["opts.selected", "true 表示当前页：文字加粗，并成为同 group 滑动高亮的目标"],
				["opts.group", "分组名称；相同 group 的项共享高亮滑动，省略时归入默认公共组"],
				["返回值", "bool：本帧是否被点击（同时支持键盘聚焦回车）"],
			],
		},
		"nav_section": {
			"intro": "导航分组小标题（cui_nav_section）用于在侧边栏中插入一段弱色加粗的小标题并留出上下间距，将多个 nav_item 组织成不同功能区块。不同分组内的 nav_item 使用不同的 opts.group，即可让高亮只在各自区块内部滑动。",
			"code": "view.cui_call(\"nav_section\", [\"工作区\"])\n# 随后调用若干 nav_item（同一 group 如 \"grp_work\"）\nview.cui_call(\"nav_section\", [\"系统\"])\n# 随后调用另一组 nav_item（group 为 \"grp_sys\"）",
			"opts": [
				["args[0] (title)", "分组标题字符串"],
				["返回值", "nav_section 返回 true；子项 nav_item 返回点击 bool"],
				["搭配", "将 nav_item 的 opts.group 设为分组名，避免不同分组的选中高亮互相串位"],
			],
		},
		"breadcrumb": {
			"intro": "面包屑祖先路径（cui_breadcrumb），展示从上级到当前页的层级。前面的祖先项可点击、可键盘聚焦并显示焦点环，最后一段作为当前页标题以加粗前景色呈现、不带链接交互。返回被点击祖先的下标，无点击返回 -1。",
			"code": "var idx = view.cui_call(\"breadcrumb\", [[\"工作台\", \"项目\", \"GodotCUI\", \"设置\"]])\nif int(idx) >= 0:\n\tcrumb_last = int(idx) # 0..2 为祖先下标，末级不可点",
			"opts": [
				["args[0] (items)", "路径文字数组（Array 或 PackedStringArray），最后一段固定为当前页"],
				["返回值", "int：被点击祖先项的下标（0 起），本帧未点击为 -1"],
			],
		},
		"pagination": {
			"intro": "分页导航（cui_pagination），页码为 0 基、显示为 1 基。总页数不超过 7 时全部显示；超过 7 时根据父容器实测内宽自动选择带省略号的宽版或紧凑版（省略号、当前页与首尾页）。页码按钮支持键盘焦点。页码状态持久保存在 int_state 中。",
			"code": "var r = view.cui_call(\"pagination\", [\"pager_main\", 3, 20])\n# 参数：id, default_page(0基), page_count\nview.secondary(\"当前第 %d 页，本帧变化：%s\" % [int(r[\"page\"]) + 1, str(r[\"changed\"])])",
			"opts": [
				["args[0] (id)", "分页器唯一 id（字符串）"],
				["args[1] (default_page)", "初始页码（0 基整数），内部状态键 pagination:<id>:page"],
				["args[2] (page_count)", "总页数（<1 时按 1 处理）"],
				["返回值", "Dictionary {\"page\": 最新 0 基页码, \"changed\": 本帧页码是否改变}"],
				["紧凑模式", "page_count > 7 且父容器内宽小于约 370px 时自动减少页码按钮"],
			],
		},
		"stepper": {
			"intro": "流程步骤条（cui_stepper），展示一组有序流程步骤及当前所处位置：已完成步骤画实心圆+对勾，当前步骤画描边圆+高亮文字，未开始步骤为弱色空心圆，步骤间连线表示完成进度。整行过窄时自动折叠非当前步骤的文字标签只留圆点。",
			"code": "var steps = [\"基本信息\", \"选择套餐\", \"支付确认\", \"完成\"]\nview.cui_call(\"stepper\", [steps, stepper_cur])\n# current 为 0 基当前步骤下标（只读展示，不接收点击回调）",
			"opts": [
				["args[0] (steps)", "步骤名称数组（Array 或 PackedStringArray）"],
				["args[1] (current)", "当前步骤下标（0 基）：小于它的为已完成，等于它为当前，大于它为待进行"],
				["返回值", "true（纯展示组件，无交互返回）"],
			],
		},
		"toolbar": {
			"intro": "plain 普通工具栏（cui_toolbar_begin/end，style 默认 plain），是一整条与父容器同宽的横向条，底部带细分隔线。子项从左到右排列；toolbar_separator 插入竖分隔线，toolbar_spacer 把后续按钮推到右端。宽度放不下所有项时尾部自动收进 \"...\" 溢出菜单。",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_plain\", {\"style\": \"plain\"}])\nif view.cui_call(\"toolbar_button\", [\"undo\", {\"tooltip\": \"撤销\", \"shortcut\": \"Ctrl Z\"}]):\n\tstatus_last = \"撤销\"\nview.cui_call(\"toolbar_separator\", [])\nview.cui_call(\"toolbar_button\", [\"copy\", {\"label\": \"复制\", \"tooltip\": \"复制选中内容\"}])\nview.cui_call(\"toolbar_spacer\", [])\nview.cui_call(\"toolbar_button\", [\"settings\", {\"tooltip\": \"设置\"}])\nview.cui_call(\"toolbar_end\", [])",
			"opts": [
				["toolbar_begin args[0] (id)", "工具栏唯一 id（字符串），内部会 push_id 作用域"],
				["toolbar_begin opts.style", "\"plain\"（默认）/ \"grouped\" / \"floating\""],
				["toolbar_begin opts.no_border", "plain 样式下设为 true 去掉底部细线"],
				["toolbar_button args", "(icon, opts)：icon 为图标名（传空串 \"\" 或省略图标用纯文字 label）；返回 bool 是否点击"],
				["toolbar_button opts", "label（按钮文字，省略则画纯图标按钮）、tooltip、shortcut、toggle、disabled、tone、flyout"],
				["配对", "toolbar_begin 与 toolbar_end 必须配对（框架同时提供帧末自动闭合保护）"],
			],
		},
		"toolbar_grouped": {
			"intro": "grouped 分组工具栏将按钮放进凸起的圆角小井（group）内，整体装在一个弱色胶囊底托里，适合编辑器主工具栏或格式栏。toolbar_group_begin/end 界定每个分组；在 plain/floating 样式下 group_begin/end 自动退化为普通分隔线。toolbar_primary 是放在末尾的实心高对比主操作按钮（grouped 下自动加大一号并圆角贴合底托）。把父容器拉窄（本页提供窄容器演示）可观察溢出 \"...\" 菜单。",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_grp\", {\"style\": \"grouped\"}])\nview.cui_call(\"toolbar_group_begin\", [])\nview.cui_call(\"toolbar_button\", [\"undo\", {\"tooltip\": \"撤销\"}])\nview.cui_call(\"toolbar_button\", [\"redo\", {\"tooltip\": \"重做\"}])\nview.cui_call(\"toolbar_group_end\", [])\nview.cui_call(\"toolbar_group_begin\", [])\nview.cui_call(\"toolbar_button\", [\"search\", {\"label\": \"查找\"}])\nview.cui_call(\"toolbar_group_end\", [])\nview.cui_call(\"toolbar_primary\", [\"sparkles\", {\"label\": \"生成\"}])\nview.cui_call(\"toolbar_end\", [])",
			"opts": [
				["toolbar_group_begin / end", "开始/结束一个工具分组（void begin 已自动 push_scope）"],
				["toolbar_primary(icon, opts)", "实心主按钮，icon 默认回退 sparkles；opts 支持 label、tooltip、shortcut、disabled、flyout；返回 bool"],
				["grouped 宽度特性", "grouped/floating 工具栏宽度随内容收缩而非占满父宽，溢出测量参考上一帧宽度"],
			],
		},
		"toolbar_floating": {
			"intro": "floating 悬浮工具栏把按钮放进一个带边框、圆角的独立表面胶囊中，自身宽度贴合内容，适合浮在画布、图片或预览内容上方。未放进 group 的分隔线在 floating 样式下会贯穿胶囊上下边缘（外观更干净）。其余按钮与溢出道具用法与 grouped 一致。",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_float\", {\"style\": \"floating\"}])\nview.cui_call(\"toolbar_button\", [\"zoom_in\", {\"tooltip\": \"放大\"}])\nview.cui_call(\"toolbar_button\", [\"zoom_out\", {\"tooltip\": \"缩小\"}])\nview.cui_call(\"toolbar_separator\", [])\nview.cui_call(\"toolbar_button\", [\"sun\", {\"label\": \"适应画布\"}])\nview.cui_call(\"toolbar_end\", [])",
			"opts": [
				["style: \"floating\"", "单胶囊边框表面，宽度自适应内容"],
				["toolbar_separator()", "floating 非 group 内画全高细线，grouped 内画半高线"],
				["toolbar_spacer()", "推开后续项（floating 自适应宽度下通常用于 plain 或固定宽父级）"],
			],
		},
		"toolbar_toggle": {
			"intro": "cui_tool_opts.toggle 让工具按钮变成开关按钮：点击后翻转内部保存的布尔值并显示按下底色，tone（如 \"accent\"、\"danger\"、\"success\"）在开启时给图标和文字上色（普通按钮则常显 tone 颜色）。toggle 指针状态由本扩展的 bool_state 持有，键名为 \"toolbar_toggle:\" + (opts.toggle_id 或 label 或 tooltip)，可用 view.get_ui_state(key) 读回。",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_fmt\", {\"style\": \"floating\"}])\nview.cui_call(\"toolbar_button\", [\"bold\", {\"tooltip\": \"加粗\", \"shortcut\": \"Ctrl B\", \"toggle\": false, \"toggle_id\": \"fmt_bold\", \"tone\": \"accent\"}])\nview.cui_call(\"toolbar_button\", [\"italic\", {\"tooltip\": \"斜体\", \"toggle\": false, \"toggle_id\": \"fmt_italic\", \"tone\": \"accent\"}])\nview.cui_call(\"toolbar_separator\", [])\nview.cui_call(\"toolbar_button\", [\"trash\", {\"label\": \"删除\", \"tone\": \"danger\"}])\nview.cui_call(\"toolbar_end\", [])\n# 读取加粗开关状态：view.get_ui_state(\"toolbar_toggle:fmt_bold\", false)",
			"opts": [
				["opts.toggle", "bool 初始值；提供该键即启用开关模式（不传则不启用）"],
				["opts.toggle_id", "可选自定义状态键后缀；完整键为 \"toolbar_toggle:\" + 该值（也可直接以此前缀作键传入 view.get_ui_state）"],
				["opts.tone", "neutral(默认)/info/success/warning/danger/violet/teal/rose/accent"],
				["opts.flyout", "true 时自动在按钮角上画 flyout 小三角"],
				["返回值", "bool：本帧是否点击（开关状态在点击时由 CUI 内部翻转）"],
			],
		},
		"toolbar_radio": {
			"intro": "工具栏内嵌单选图标组（cui_toolbar_radio_ex），外观是内嵌在工具栏里的分段小按钮，多个图标中恰好一个处于选中态，支持左右方向键切换。点击任意项后内部 *index 更新并返回 changed=true。在窄宽溢出菜单里每个图标显示为一条菜单项，名称取 opts.labels 对应文字。",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_rad\", {\"style\": \"grouped\"}])\nview.cui_call(\"toolbar_group_begin\", [])\nvar rr = view.cui_call(\"toolbar_radio\", [\"align_mode\", [\"list\", \"dashboard\", \"chart_bar\"], 0, {\n\t\"labels\": [\"列表\", \"网格\", \"图表\"]\n}])\nview.cui_call(\"toolbar_group_end\", [])\nview.cui_call(\"toolbar_end\", [])\n# rr = {\"index\": 当前下标, \"changed\": 本帧是否切换}；状态键 toolbar_radio:<id>:index",
			"opts": [
				["args[0] (id)", "单选组唯一 id（字符串）"],
				["args[1] (icons)", "图标名数组（上限 32 个）"],
				["args[2] (default_index)", "初始选中下标，默认 0"],
				["opts.labels", "与 icons 对应的名称数组，供窄宽溢出菜单显示"],
				["返回值", "Dictionary {\"index\": 最新下标, \"changed\": 本帧是否改变}"],
			],
		},
		"toolbar_cycle": {
			"intro": "工具栏循环选择器（cui_toolbar_cycle_ex）把当前选项文字和小下箭头画在紧凑按钮里，每点击一次循环切到下一项（如 \"1x\" → \"2x\" → \"4x\" → \"1x\"）。控件 id 固定不变而文字变化，因此键盘焦点不会丢失。",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_cyc\", {\"style\": \"plain\"}])\nvar cr = view.cui_call(\"toolbar_cycle\", [\"speed_sel\", [\"1x\", \"2x\", \"4x\", \"8x\"], 0, {\"tooltip\": \"播放倍速\"}])\nview.cui_call(\"toolbar_spacer\", [])\nview.cui_call(\"toolbar_button\", [\"refresh\", {\"label\": \"刷新\"}])\nview.cui_call(\"toolbar_end\", [])\n# cr = {\"index\": 当前选项下标, \"changed\": 本帧是否步进}",
			"opts": [
				["args[0] (id)", "选择器 id，保持恒定以保留焦点"],
				["args[1] (items)", "选项文字数组（count<=0 时组件不绘制）"],
				["args[2] (default_index)", "初始下标，默认 0；越界时组件自动归零；内部键 toolbar_cycle:<id>:index"],
				["opts.tooltip / shortcut / tone", "提示文字（显示当前值）、快捷键提示、文字色调"],
				["返回值", "Dictionary {\"index\": 当前下标, \"changed\": 本帧索引是否变化}"],
			],
		},
		"flyout_mark": {
			"intro": "flyout_mark 在紧邻的上一个组件（按钮）的右下角、end 侧内缩处叠加一个 5px 小三角，提示点击它会展开更多选项/子菜单。任何按钮都可以调用：普通按钮后直接调用一次即可，工具按钮也可以直接传 opts.flyout=true（内部等价于随后调用一次 flyout_mark）。",
			"code": "view.row_begin({\"gap\": 12})\nview.button(\"导出\", {\"variant\": \"outline\"})\nview.cui_call(\"flyout_mark\", []) # 给前一个原生按钮加角标\nview.button(\"插入\", {\"variant\": \"secondary\"})\nview.cui_call(\"flyout_mark\", [])\nview.row_end()\n# 工具按钮可用 opts.flyout：\n# view.cui_call(\"toolbar_button\", [\"filter\", {\"label\": \"筛选\", \"flyout\": true}])",
			"opts": [
				["调用时机", "紧跟在需要加角标的按钮调用之后（CUI 记录 ui->last_node 作为锚点）"],
				["返回值", "true（纯绘制叠加装饰，不响应独立点击）"],
			],
		},
		"status_bar": {
			"intro": "底部状态栏（cui_status_bar_begin/end）是一条顶部带细线、高 22px 小行的横条，本身无背景填充（放在带背景的面板或窗口底部效果最佳）。子项从左到右排列，status_bar_spacer 把右侧内容推到右端。status_bar_text 画带 tone 色图标的静态消息，status_bar_item 画可点击小项（如 \"Ln 12, Col 4\"、\"UTF-8\"）并返回点击 bool。过窄时自动只显图标或省略尾部项。",
			"code": "view.cui_call(\"status_bar_begin\", [\"st_main\", {\"no_border\": false}])\nview.cui_call(\"status_bar_text\", [\"已保存所有更改\", {\"icon\": \"circle_check\", \"tone\": \"success\"}])\nview.cui_call(\"status_bar_item\", [\"分支: main\", {\"icon\": \"refresh\", \"tooltip\": \"当前 Git 分支\"}])\nview.cui_call(\"status_bar_spacer\", [])\nif view.cui_call(\"status_bar_item\", [\"Ln 12, Col 4\", {\"tooltip\": \"跳转到行列\"}]):\n\tprint(\"点击了行列位置\")\nview.cui_call(\"status_bar_item\", [\"UTF-8\", {}])\nview.cui_call(\"status_bar_end\", [])",
			"opts": [
				["status_bar_begin args", "(id, opts)：opts.no_border=true 去掉顶部细线"],
				["status_bar_text args", "(text, opts)：opts.icon 前置图标，opts.tone 只给图标上色（文字固定 secondary 色）"],
				["status_bar_item args", "(label, opts)：opts.icon、tone（图标色）、tooltip、disabled；返回 bool 是否点击"],
				["status_bar_spacer()", "弹簧占位，把后续项推到右边缘"],
				["status_bar_item_opts.tone", "neutral(0 默认取前景/次级色)/info/success/warning/danger/violet/teal/rose/accent"],
			],
		},
		"status_bar_progress": {
			"intro": "状态栏内的小型进度指示（cui_status_progress_opts / cui_status_bar_progress_ex），由可选文字标签和一条 4px 高圆角进度轨组成，value 范围 0..1。indeterminate=true 时画来回收缩的移动光带表示不确定进度（如正在索引文件）。同样受状态栏宽度预算约束，宽度不足时可能被省略。",
			"code": "view.cui_call(\"status_bar_begin\", [\"st_prog\", {}])\nview.cui_call(\"status_bar_text\", [\"正在构建项目…\", {\"icon\": \"refresh\"}])\nview.cui_call(\"status_bar_progress\", [0.62, {\"label\": \"编译\", \"width\": 80}])\nview.cui_call(\"status_bar_progress\", [0.0, {\"indeterminate\": true, \"width\": 64}])\nview.cui_call(\"status_bar_spacer\", [])\nview.cui_call(\"status_bar_text\", [\"62%\", {}])\nview.cui_call(\"status_bar_end\", [])",
			"opts": [
				["args[0] (value)", "进度值 0..1（超出自动截断），内部有平滑动画"],
				["opts.label", "进度条左侧的可选标签字符串"],
				["opts.indeterminate", "true 显示循环滑动的不确定进度段"],
				["opts.width", "进度轨宽度像素，默认 64（<=0 时取 64）"],
				["返回值", "true"],
			],
		},
		"kbd": {
			"intro": "键盘键帽（cui_kbd）绘制等宽加粗小键帽提示快捷键。传入字符串按空格拆分：每个空格分隔的词会被画成独立的小键帽，词与词之间留 3px 间隙。因此 \"Ctrl K\" 会画成 [Ctrl][K] 两颗相邻键帽。放在 row 容器里可与说明文字排在同一行。",
			"code": "view.row_begin({\"gap\": 8, \"align\": \"center\"})\nview.cui_call(\"kbd\", [\"Ctrl Shift P\"])\nview.secondary(\"打开命令面板\")\nview.spacer()\nview.cui_call(\"kbd\", [\"Ctrl S\"])\nview.secondary(\"保存文件\")\nview.row_end()",
			"opts": [
				["args[0] (keys)", "键名字符串，空格分隔多个键（如 \"Ctrl K\"、\"Alt Enter\"）"],
				["布局提示", "组件内部是横向 ROW 盒子（宽度 fit），在 column 中默认横向不拉伸"],
				["返回值", "true"],
			],
		},
		"scroll_to": {
			"intro": "scroll_to 把 id 为 scroll_id 的 CUI 滚动区域目标纵向偏移设为指定 y（负值截为 0），滚动区域随后平滑动画到该位置。scroll_id 必须与 scroll_begin({\"id\": ...}) 传给 cui_make_id 的字符串一致，并且最好在同一 id 作用域层级调用（不要在不同 push_id 嵌套内使用不同名字）。只在需要跳转时调用（如按钮点击帧），不要每帧无条件调用以免锁住用户滚轮。",
			"code": "if view.button(\"回到顶部\", {\"size\": \"sm\"}):\n\tview.cui_call(\"scroll_to\", [\"demo_scroll\", 0.0])\nif view.button(\"跳到 800px\", {\"size\": \"sm\"}):\n\tview.cui_call(\"scroll_to\", [\"demo_scroll\", 800.0])\nview.scroll_begin({\"id\": \"demo_scroll\", \"width\": 520, \"height\": 200})\n# ... 多行内容 ...\nview.scroll_end()",
			"opts": [
				["args[0] (scroll_id)", "目标滚动容器在 scroll_opts.id 中使用的 id 字符串"],
				["args[1] (y)", "目标纵向滚动位置（像素，>=0）"],
				["返回值", "true；只设置目标偏移，平滑滚动由 CUI 后续帧完成"],
			],
		},
		"scroll_reveal": {
			"intro": "scroll_reveal 以最小滚动量让滚动容器中的一行（或任意已知 id 的组件）完整可见：若该行已完全在可视区内则完全不动；若被上边/下边裁切则刚好滚到露出裁切边；比视口还高的行会把它的顶部对齐视口顶部。特别适合列表键盘上下选择或外部按钮定位某一行。",
			"code": "# row 参数支持三种形式：\n# 1) 整数 cui_id（uint32）\n# 2) 字符串 row key：在当前 id 作用域用 cui_make_id 计算（传 \"last\" 或空串则取 cui_last_id）\n# 本例在列表循环内紧跟目标行按钮后调用，row 传 \"last\" 精确取到该行按钮 id：\nview.scroll_begin({\"id\": \"demo_reveal_scroll\", \"width\": 520, \"height\": 200})\nfor i in range(30):\n\tview.button(\"列表第 %d 行\" % (i + 1), {\"width\": 480, \"variant\": \"ghost\"})\n\tif i == target_row:\n\t\tview.cui_call(\"scroll_reveal\", [\"demo_reveal_scroll\", \"last\"])\nview.scroll_end()",
			"opts": [
				["args[0] (scroll_id)", "目标滚动容器的 id 字符串（同 scroll_begin 的 opts.id）"],
				["args[1] (row)", "int 形式的 cui_id；或字符串（cui_make_id 哈希值，\"last\"/\"\" 取 ui->last_id）"],
				["返回值", "true（只调整目标滚动偏移 ty，最小位移）"],
				["注意事项", "只有在滚动区域与该行都已产生过上一帧布局矩形后才会生效，首帧未布局时自动跳过"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	match page_id:
		"card":
			view.row_begin({"width": "fill", "gap": 12, "align": "start"})
			view.cui_call("card_begin", [{"id": "demo_nav_chrome_card_a", "width": 260, "pad": 16, "gap": 8}])
			view.label("标准卡片")
			view.muted("默认表面色 + 1px 边框 + 24px 默认内边距，这里设置 pad=16。")
			view.button("卡片内按钮", {"size": "sm", "variant": "secondary"})
			view.cui_call("card_end", [])
			view.cui_call("card_begin", [{"id": "demo_nav_chrome_card_b", "width": 260, "pad": 16, "muted": true, "gap": 8}])
			view.label("弱色卡片 (muted)")
			view.muted("muted=true 时去掉边框，使用 SURFACE_MUTED 背景。")
			view.cui_call("card_end", [])
			view.row_end()
		"card_hover":
			view.muted("点击下面任意卡片切换 selected 选中态（累计点击 %d 次）" % card_click_count)
			view.row_begin({"width": "fill", "gap": 12, "align": "start"})
			for i in range(3):
				var clicked = view.cui_call("card_begin", [{
					"id": "demo_nav_chrome_hcard_%d" % i, "width": 165, "hoverable": true,
					"selected": card_selected_idx == i, "pad": 14, "gap": 6
				}])
				view.badge("方案 %s" % ["A", "B", "C"][i], {"tone": "accent" if card_selected_idx == i else "neutral"})
				view.muted("hoverable=true\n悬浮上浮投影")
				view.cui_call("card_end", [])
				if clicked:
					card_selected_idx = i
					card_click_count += 1
			view.row_end()
		"accordion":
			view.box_begin({"width": 560, "gap": 0})
			var r1 = view.cui_call("accordion_begin", ["什么是 CUI 立即模式？", true, "demo_nav_chrome_acc_1"])
			if r1["body_open"]:
				view.text("CUI 每帧重新构建控件树，由 id 标识控件身份并跨帧保持状态。折叠面板内部也可以嵌套任意 CUI 控件。", {"width": "fill"})
				view.row_begin({"gap": 8})
				view.button("面板内操作 A", {"size": "sm"})
				view.button("面板内操作 B", {"size": "sm", "variant": "secondary"})
				view.row_end()
				# 嵌套一个默认关闭的内层折叠面板，验证 body_open=false 时不误配对外层 end
				var inner = view.cui_call("accordion_begin", ["嵌套折叠项（点我展开）", false, "demo_nav_chrome_acc_inner"])
				if inner["body_open"]:
					view.muted("内层面板正文")
					view.cui_call("accordion_end", [])
				view.cui_call("accordion_end", [])
			var r2 = view.cui_call("accordion_begin", ["高级渲染选项（默认关闭）", false, "demo_nav_chrome_acc_2"])
			if r2["body_open"]:
				view.text("这里可以放更多高级选项设置。", {"width": "fill"})
				view.cui_call("accordion_end", [])
			var r3 = view.cui_call("accordion_begin", ["快捷键与无障碍", false, "demo_nav_chrome_acc_3"])
			if r3["body_open"]:
				view.text("支持 Tab 聚焦标题并按 Enter 或空格展开折叠。", {"width": "fill"})
				view.cui_call("accordion_end", [])
			view.box_end()
			view.muted("acc_1 open=%s · acc_2 open=%s" % [str(view.get_ui_state("accordion:demo_nav_chrome_acc_1", true)), str(view.get_ui_state("accordion:demo_nav_chrome_acc_2", false))])
		"split":
			var sr = view.cui_call("split_begin", ["demo_nav_chrome_split_h", 0.38, {"width": 560, "height": 170, "min_first": 130, "min_second": 150}])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10, "gap": 4, "bg": "surface_muted"})
			view.label("文件树（左栏）")
			view.muted("占比 %.2f · 拖动分隔线试试" % float(sr["ratio"]))
			view.cui_call("nav_item", ["导航项示例", {"icon": "folder", "selected": true}])
			view.box_end()
			view.cui_call("split_next", [])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10, "gap": 6})
			view.label("编辑区（右栏）")
			view.text("拖拽中间分隔条可以实时调整左右两栏的宽度比例，最小宽度由 min_first 与 min_second 约束。", {"width": "fill"})
			view.box_end()
			view.cui_call("split_end", [])
		"split_vertical":
			var sr = view.cui_call("split_begin", ["demo_nav_chrome_split_v", 0.5, {"vertical": true, "width": 560, "height": 240, "min_first": 60, "min_second": 50}])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10, "bg": "surface_muted"})
			view.label("上方：代码预览区（%.0f%%）" % (float(sr["ratio"]) * 100.0))
			view.code("view.cui_call(\"split_begin\", ...)")
			view.box_end()
			view.cui_call("split_next", [])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10})
			view.label("下方：输出控制台")
			view.muted("[info] 垂直分栏分隔线支持鼠标拖拽调整上下高度")
			view.box_end()
			view.cui_call("split_end", [])
		"tabs":
			var tabs_demo = view.cui_call("tabs", ["demo_nav_chrome_tabs_ul", ["概览", "代码", "问题反馈", "版本历史", "设置"], 0, {
				"variant": "underline", "icons": ["home", "code", "circle_alert", "clock", "settings"]
			}])
			var ti = int(tabs_demo["index"])
			view.box_begin({"width": 560, "pad": 14, "gap": 6, "bg": "surface"})
			view.label(["项目概览面板", "源代码浏览面板", "问题与缺陷列表面板", "历史发布记录面板", "仓库偏好设置面板"][ti])
			view.muted("当前 index = %d，changed = %s（tabs_ex 只画标签条，内容区由应用按 index 绘制）" % [ti, str(tabs_demo["changed"])])
			view.box_end()
		"tabs_pill":
			var tabs_p = view.cui_call("tabs", ["demo_nav_chrome_tabs_pill", ["全部", "进行中", "已完成"], 0, {
				"variant": "pill", "icons": ["inbox", "clock", "circle_check"], "badges": ["24", "3", "21"]
			}])
			view.cui_call("tabs", ["demo_nav_chrome_tabs_pill_fw", ["日视图", "周视图", "月视图"], 1, {
				"variant": "pill", "full_width": true
			}])
			view.gap(8)
			view.secondary("第一行当前过滤：%s（胶囊样式可带图标、数字徽标与 full_width）" % str(tabs_p["index"]))
		"doc_tabs":
			view.row_begin({"gap": 8})
			if view.button("重置标签组", {"size": "sm", "variant": "outline"}):
				dt_model = [
					{"title": "main.cpp", "icon": "code", "tooltip": "入口源码", "dirty": false},
					{"title": "cui.h", "icon": "file", "tooltip": "公共头文件", "dirty": true},
					{"title": "README.md", "icon": "file_text", "dirty": false},
					{"title": "demo.gd", "icon": "code", "dirty": false},
				]
			view.muted("点击 x 或中键关闭；拖动标签可重排（测试未开全局快捷键）")
			view.row_end()
			var r = view.cui_call("doc_tabs", ["demo_nav_chrome_dt_main", dt_model, 0, {}])
			if int(r["close"]) >= 0 and int(r["close"]) < dt_model.size() and dt_model.size() > 1:
				dt_model.remove_at(int(r["close"]))
			var mf = int(r["move_from"])
			var mt = int(r["move_to"])
			if mf >= 0 and mf < dt_model.size() and mt >= 0:
				var mv = dt_model[mf]
				dt_model.remove_at(mf)
				dt_model.insert(clampi(mt, 0, dt_model.size()), mv)
			var sel = clampi(int(r["selected"]), 0, maxi(dt_model.size() - 1, 0))
			view.box_begin({"width": 560, "pad": 12, "gap": 4, "bg": "surface"})
			if dt_model.size() > 0:
				view.label("当前文档：" + str(dt_model[sel].get("title", "")))
			view.muted("close=%d · move=(%d -> %d) · selected=%d" % [int(r["close"]), mf, mt, sel])
			view.box_end()
		"tab_bar":
			var tb_r = view.cui_call("tab_bar", ["demo_nav_chrome_tabbar_1", [
				{"icon": "home", "label": "首页"},
				{"icon": "search", "label": "发现"},
				{"icon": "inbox", "label": "通知", "badge": 12},
				{"icon": "user", "label": "我的"}
			], 0, {"width": 420}])
			view.cui_call("tab_bar", ["demo_nav_chrome_tabbar_2", [
				{"icon": "home", "label": "首页"},
				{"icon": "chart_line", "label": "行情"},
				{"icon": "bookmark", "label": "收藏", "badge": 3},
				{"icon": "settings", "label": "设置"}
			], 1, {"width": 420, "labels_on_selected_only": true}])
			view.muted("上：全部显示文字；下：labels_on_selected_only=true · 当前 selected=%d" % int(tb_r["selected"]))
		"nav_item":
			view.box_begin({"width": 260, "pad": 8, "gap": 2, "bg": "surface_muted", "radius": 12})
			var nav_labels = ["工作台", "项目文件", "团队消息", "数据报表"]
			var nav_icons = ["dashboard", "folder", "inbox", "chart_bar"]
			for i in range(nav_labels.size()):
				var nclicked = view.cui_call("nav_item", [nav_labels[i], {
					"icon": nav_icons[i], "selected": nav_sel == i, "group": "demo_nav_chrome_grp_a",
					"badge": "4" if i == 2 else ""
				}])
				if nclicked:
					nav_sel = i
			view.box_end()
			view.muted("点击左侧导航项切换选中（滑动高亮在 group=\"demo_nav_chrome_grp_a\" 内移动），当前 index=%d" % nav_sel)
		"nav_section":
			view.box_begin({"width": 260, "pad": 8, "gap": 2, "bg": "surface", "border": 1.0, "border_color": "border", "radius": 12})
			view.cui_call("nav_section", ["主要功能"])
			for i in range(2):
				var c1 = view.cui_call("nav_item", [["首页概览", "收藏夹"][i], {"icon": ["home", "star"][i], "selected": side_sel == i, "group": "demo_nav_chrome_grp_main"}])
				if c1:
					side_sel = i
			view.cui_call("nav_section", ["管理"])
			for j in range(2):
				var idx2 = j + 2
				var c2 = view.cui_call("nav_item", [["成员与权限", "系统设置"][j], {"icon": ["users", "settings"][j], "selected": side_sel == idx2, "group": "demo_nav_chrome_grp_admin"}])
				if c2:
					side_sel = idx2
			view.box_end()
			view.muted("两个分组分别使用独立 group，选中高亮不会跨区块串位")
		"breadcrumb":
			var b1 = view.cui_call("breadcrumb", [["工作台", "项目管理", "GodotCUI", "扩展设置"]])
			if int(b1) >= 0:
				crumb_last = int(b1)
			view.gap(10)
			view.box_begin({"pad": 10, "bg": "surface_muted", "radius": 8, "width": 420})
			view.cui_call("breadcrumb", [["文件系统", "用户", "IndexZero", "Documents", "Projects"]])
			view.box_end()
			view.muted("点击上方祖先链接查看返回下标：本次点击 idx = %d（-1 表示尚未点击，末级当前页不可点）" % crumb_last)
		"pagination":
			view.label("宽版分页（20 页，宽 560 容器）")
			var pg1 = view.cui_call("pagination", ["demo_nav_chrome_pg_wide", 4, 20])
			view.gap(8)
			view.label("窄容器自适应分页（父容器宽 280，5 页省略号或紧凑模式对比）")
			view.box_begin({"width": 280, "pad": 4, "bg": "surface_muted", "radius": 8})
			var pg2 = view.cui_call("pagination", ["demo_nav_chrome_pg_narrow", 6, 24])
			view.box_end()
			view.muted("分页器 1 页码：%d / 20 · 分页器 2 页码：%d / 24（均 0 基内部存储）" % [int(pg1["page"]) + 1, int(pg2["page"]) + 1])
		"stepper":
			view.cui_call("stepper", [["账户信息", "收货地址", "配送方式", "确认支付"], stepper_cur])
			view.row_begin({"gap": 8, "align": "center"})
			if view.button("上一步", {"size": "sm", "variant": "outline"}):
				stepper_cur = maxi(0, stepper_cur - 1)
			if view.button("下一步", {"size": "sm", "variant": "primary"}):
				stepper_cur = mini(3, stepper_cur + 1)
			view.secondary("current = %d" % stepper_cur)
			view.row_end()
			view.gap(6)
			view.muted("窄容器下的标签自适应折叠效果：")
			view.box_begin({"width": 290, "pad": 6, "bg": "surface_muted", "radius": 8})
			view.cui_call("stepper", [["第一步资料填写", "第二步身份核验", "第三步绑定银行卡"], 1])
			view.box_end()
		"toolbar":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_plain", {"style": "plain"}])
			if view.cui_call("toolbar_button", ["undo", {"tooltip": "撤销", "shortcut": "Ctrl Z"}]):
				status_last = "撤销"
			view.cui_call("toolbar_button", ["redo", {"tooltip": "重做", "shortcut": "Ctrl Y"}])
			view.cui_call("toolbar_separator", [])
			view.cui_call("toolbar_button", ["bold", {"label": "加粗"}])
			view.cui_call("toolbar_button", ["filter", {"label": "筛选", "icon": "filter"}])
			view.cui_call("toolbar_spacer", [])
			view.cui_call("toolbar_button", ["settings", {"tooltip": "工具栏设置"}])
			view.cui_call("toolbar_end", [])
			view.muted("plain 工具栏占满父宽（上一动作：%s）。窄容器下的溢出菜单：")
			view.box_begin({"width": 250, "clip": true})
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_over", {"style": "plain"}])
			for i in range(7):
				view.cui_call("toolbar_button", [["copy", "pencil", "trash", "download", "upload", "link", "star"][i], {"label": "工具%d" % (i + 1), "tooltip": "工具 %d" % (i + 1)}])
			view.cui_call("toolbar_end", [])
			view.box_end()
		"toolbar_grouped":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_grp1", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["undo_2", {"tooltip": "撤销"}])
			view.cui_call("toolbar_button", ["redo", {"tooltip": "重做"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["search", {"label": "查找"}])
			view.cui_call("toolbar_button", ["filter", {"label": "筛选", "flyout": true}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_primary", ["sparkles", {"label": "智能生成"}])
			view.cui_call("toolbar_end", [])
			view.gap(8)
			view.muted("窄容器下 group 自动折叠进 \"...\" 菜单：")
			view.box_begin({"width": 300, "clip": true})
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_grp2", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["bold", {"label": "粗体"}])
			view.cui_call("toolbar_button", ["italic", {"label": "斜体"}])
			view.cui_call("toolbar_button", ["underline", {"label": "下划线"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_primary", ["sparkles", {"label": "执行生成操作"}])
			view.cui_call("toolbar_end", [])
			view.box_end()
		"toolbar_floating":
			view.box_begin({"width": 560, "height": 120, "pad": 14, "bg": "surface_muted", "radius": 12, "align": "center"})
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_float", {"style": "floating"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["zoom_in", {"tooltip": "放大"}])
			view.cui_call("toolbar_button", ["zoom_out", {"tooltip": "缩小"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_separator", [])
			view.cui_call("toolbar_button", ["sun", {"label": "原尺寸"}])
			view.cui_call("toolbar_button", ["download", {"label": "导出", "flyout": true}])
			view.cui_call("toolbar_end", [])
			view.box_end()
		"toolbar_toggle":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_tog", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["bold", {"tooltip": "加粗", "shortcut": "Ctrl B", "toggle": false, "toggle_id": "demo_nc_bold", "tone": "accent"}])
			view.cui_call("toolbar_button", ["italic", {"tooltip": "斜体", "shortcut": "Ctrl I", "toggle": true, "toggle_id": "demo_nc_italic", "tone": "accent"}])
			view.cui_call("toolbar_button", ["underline", {"tooltip": "下划线", "toggle": false, "toggle_id": "demo_nc_ul", "tone": "accent"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_separator", [])
			view.cui_call("toolbar_button", ["lock", {"tooltip": "锁定编辑", "toggle": false, "toggle_id": "demo_nc_lock", "tone": "danger"}])
			view.cui_call("toolbar_end", [])
			var tb_on = str(view.get_ui_state("toolbar_toggle:demo_nc_bold", false))
			var ti_on = str(view.get_ui_state("toolbar_toggle:demo_nc_italic", true))
			var tl_on = str(view.get_ui_state("toolbar_toggle:demo_nc_lock", false))
			view.muted("持久开关状态（get_ui_state 读取）：bold=%s · italic=%s · lock=%s" % [tb_on, ti_on, tl_on])
		"toolbar_radio":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_rad1", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			var rr1 = view.cui_call("toolbar_radio", ["demo_nc_radio_view", ["list", "dashboard", "chart_bar"], 0, {"labels": ["列表视图", "网格视图", "图表视图"]}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_group_begin", [])
			var rr2 = view.cui_call("toolbar_radio", ["demo_nc_radio_align", ["arrow_left", "menu", "arrow_right"], 1, {"labels": ["左对齐", "居中", "右对齐"]}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_end", [])
			view.muted("视图模式 index=%d · 对齐 index=%d（内部状态键 toolbar_radio:<id>:index）" % [int(rr1["index"]), int(rr2["index"])])
		"toolbar_cycle":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_cyc", {"style": "plain"}])
			var cyc1 = view.cui_call("toolbar_cycle", ["demo_nc_speed", ["1x", "1.5x", "2x", "4x"], 0, {"tooltip": "播放倍速"}])
			var cyc2 = view.cui_call("toolbar_cycle", ["demo_nc_quality", ["标清", "高清", "超清"], 1, {"tooltip": "画质"}])
			view.cui_call("toolbar_spacer", [])
			view.cui_call("toolbar_button", ["refresh", {"label": "重置帧率"}])
			view.cui_call("toolbar_end", [])
			view.secondary("倍速 index=%d（changed=%s） · 画质 index=%d" % [int(cyc1["index"]), str(cyc1["changed"]), int(cyc2["index"])])
		"flyout_mark":
			view.row_begin({"gap": 14, "align": "center"})
			view.button("导出为…", {"variant": "outline"})
			view.cui_call("flyout_mark", [])
			view.button("插入元素", {"variant": "secondary"})
			view.cui_call("flyout_mark", [])
			view.button("更多选项")
			view.cui_call("flyout_mark", [])
			view.row_end()
			view.gap(8)
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_fly", {"style": "floating"}])
			view.cui_call("toolbar_button", ["filter", {"label": "筛选条件", "flyout": true}])
			view.cui_call("toolbar_button", ["sliders", {"tooltip": "更多调节参数", "flyout": true}])
			view.cui_call("toolbar_end", [])
			view.muted("小三角标记紧跟在上一个按钮的右下角，提示该按钮会弹出菜单或二级面板")
		"status_bar":
			view.box_begin({"width": 560, "bg": "surface", "pad_x": 0, "pad_y": 0, "gap": 0, "border": 1.0, "border_color": "border", "radius": 10, "clip": true})
			view.box_begin({"width": "fill", "height": 120, "pad": 14})
			view.text("这里是编辑器正文区域，底部紧贴状态栏。点击右下角状态项试试：")
			view.muted("上次状态栏点击：" + status_last)
			view.box_end()
			view.cui_call("status_bar_begin", ["demo_nav_chrome_sb_main", {}])
			view.cui_call("status_bar_text", ["准备就绪", {"icon": "circle_check", "tone": "success"}])
			view.cui_call("status_bar_item", ["main*", {"tooltip": "当前分支（有未提交修改）", "icon": "refresh"}])
			view.cui_call("status_bar_spacer", [])
			if view.cui_call("status_bar_item", ["Ln 24, Col 8", {"tooltip": "行列位置"}]):
				status_last = "点击了行列位置 Ln 24, Col 8"
			if view.cui_call("status_bar_item", ["UTF-8", {"tooltip": "文件编码"}]):
				status_last = "点击了编码 UTF-8"
			view.cui_call("status_bar_text", ["警告 0", {"icon": "alert", "tone": "warning"}])
			view.cui_call("status_bar_end", [])
			view.box_end()
		"status_bar_progress":
			view.cui_call("status_bar_begin", ["demo_nav_chrome_sb_prog", {}])
			view.cui_call("status_bar_text", ["正在索引文件…", {"icon": "search", "tone": "info"}])
			view.cui_call("status_bar_progress", [0.68, {"label": "解析", "width": 90}])
			view.cui_call("status_bar_progress", [0.0, {"indeterminate": true, "width": 70}])
			view.cui_call("status_bar_spacer", [])
			view.cui_call("status_bar_text", ["1240 / 1800", {}])
			view.cui_call("status_bar_end", [])
			view.gap(8)
			view.cui_call("status_bar_begin", ["demo_nav_chrome_sb_done", {}])
			view.cui_call("status_bar_progress", [1.0, {"label": "导出完成", "width": 100}])
			view.cui_call("status_bar_spacer", [])
			view.cui_call("status_bar_text", ["完成 100%", {"tone": "success", "icon": "check"}])
			view.cui_call("status_bar_end", [])
		"kbd":
			view.box_begin({"width": 540, "gap": 12, "pad": 14, "bg": "surface_muted", "radius": 10})
			view.row_begin({"gap": 10, "align": "center"})
			view.label("命令面板")
			view.cui_call("kbd", ["Ctrl Shift P"])
			view.spacer()
			view.muted("3 个独立键帽")
			view.row_end()
			view.separator()
			view.row_begin({"gap": 10, "align": "center"})
			view.label("保存文件")
			view.cui_call("kbd", ["Ctrl S"])
			view.spacer()
			view.label("撤销")
			view.cui_call("kbd", ["Ctrl Z"])
			view.row_end()
			view.box_end()
			view.muted("提示：空格分隔的每段文字会成为一颗独立键帽，也可以直接写成单行快捷键文本")
		"scroll_to":
			view.row_begin({"gap": 8})
			if view.button("滚到顶部 (y=0)", {"size": "sm", "variant": "outline"}):
				view.cui_call("scroll_to", ["demo_nav_chrome_st_scroll", 0.0])
			if view.button("滚到中部 (y=420)", {"size": "sm", "variant": "secondary"}):
				view.cui_call("scroll_to", ["demo_nav_chrome_st_scroll", 420.0])
			if view.button("滚到底部 (y=9999)", {"size": "sm", "variant": "primary"}):
				view.cui_call("scroll_to", ["demo_nav_chrome_st_scroll", 9999.0])
			view.row_end()
			view.scroll_begin({"id": "demo_nav_chrome_st_scroll", "width": 540, "height": 190, "pad": 6, "gap": 4, "fade_edges": true})
			for i in range(40):
				view.row_begin({"gap": 10, "width": 480})
				view.badge("%02d" % (i + 1), {"tone": "accent" if i % 5 == 0 else "neutral"})
				view.secondary("滚动内容行 %d —— 滚轮也可以自由滚动（跳转只在点击帧设置一次目标 y）" % (i + 1))
				view.row_end()
			view.scroll_end()
		"scroll_reveal":
			view.row_begin({"gap": 6})
			view.muted("滚入指定行：")
			for target_i in [0, 5, 12, 20, 29]:
				if view.button("第%d行" % (target_i + 1), {"size": "sm", "variant": "outline"}):
					sr_target = target_i
					sr_pending = true
			view.row_end()
			view.scroll_begin({"id": "demo_nav_chrome_sr_scroll", "width": 540, "height": 190, "pad": 6, "gap": 4})
			for i in range(30):
				view.button("可选列表项 第 %02d 行%s" % [i + 1, "  <-- 目标" if i == sr_target else ""], {"width": 490, "variant": "secondary" if i == sr_target else "ghost"})
				if i == sr_target and sr_pending:
					view.cui_call("scroll_reveal", ["demo_nav_chrome_sr_scroll", "last"])
			view.scroll_end()
			if sr_pending:
				sr_pending = false
			view.muted("已完整可见的行不会引起任何滚动；部分被裁切的行只滚动最小距离")
