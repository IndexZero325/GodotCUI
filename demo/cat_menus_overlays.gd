extends RefCounted

# 菜单与弹层预览辅助状态（脚本实例由主控长期持有）
var _alert_gen = 0
var _menu_checks = {"粗体": true, "斜体": false, "下划线": false}
var _mi_checks = {"正文": false, "中等强调": true, "等宽代码": false}
var _menu_msg = "点击上方菜单按钮展开菜单，选择项目后会自动关闭菜单"
var _ctx_msg = "在上方任意文件按钮上点击鼠标右键"
var _mbar_msg = "点击菜单栏标题（或按 Alt / F10）打开下拉菜单"
var _pop_msg = "在浮层内点击按钮或输入内容试试"
var _pop_auto = false
var _pop_pl_auto = false
var _pop_nest_auto = false
var _confirm_msg = "点击触发按钮，或直接确认当前已展示的确认气泡"
var _confirm_auto = false
var _cp_last_title = "尚未执行命令"
var _sheet_side = "right"
var _sheet_pending_open = null
var _dlg_pending_open = null
var _dlg_mode_pending_open = null
var _dlg_save_msg = "尚未保存"
var _tour_last_ev = "尚未触发导览事件"
var _toast_handles = []
var _toast_msg = "点击按钮发送 Toast；点击带操作按钮的 Toast 上的按钮可触发回调提示"
var _tour_force_step = -2


func category_name() -> String:
	return "菜单与弹层"


func items() -> Array:
	return [
		{
			"id": "alert",
			"cat": "菜单与弹层",
			"title": "行内警告 alert",
			"method": "alert",
			"brief": "带色调图标与关闭按钮的行内提示条",
			"methods": ["alert"],
		},
		{
			"id": "tooltip",
			"cat": "菜单与弹层",
			"title": "工具提示 tooltip",
			"method": "tooltip",
			"brief": "悬停在上一个组件约 0.55 秒后浮出的说明文字",
			"methods": ["tooltip"],
		},
		{
			"id": "menu",
			"cat": "菜单与弹层",
			"title": "下拉菜单 menu_begin",
			"method": "menu_begin",
			"brief": "自带触发按钮的下拉菜单，支持快捷键与图标",
			"methods": ["menu_begin", "menu_end", "menu_item", "menu_label", "menu_separator"],
		},
		{
			"id": "menu_item",
			"cat": "菜单与弹层",
			"title": "菜单项 menu_item",
			"method": "menu_item",
			"brief": "图标、快捷键、勾选态、危险项与字体样式菜单项",
			"methods": ["menu_item", "menu_label", "menu_separator", "menu_begin", "menu_end"],
		},
		{
			"id": "context_menu",
			"cat": "菜单与弹层",
			"title": "右键菜单 context_menu",
			"method": "context_menu_begin",
			"brief": "在上一个组件上点击鼠标右键弹出的上下文菜单",
			"methods": ["context_menu_begin", "context_menu_end", "menu_item", "menu_label", "menu_separator"],
		},
		{
			"id": "menu_bar",
			"cat": "菜单与弹层",
			"title": "菜单栏 menu_bar",
			"method": "menu_bar_begin",
			"brief": "桌面应用式顶部菜单栏，支持 Alt 助记键与方向键导航",
			"methods": ["menu_bar_begin", "menu_bar_end", "menu_bar_menu_begin", "menu_bar_menu_end", "menu_item", "menu_label", "menu_separator"],
		},
		{
			"id": "popover",
			"cat": "菜单与弹层",
			"title": "气泡浮层 popover",
			"method": "popover_begin",
			"brief": "锚定上一个组件的通用浮层及打开/关闭/切换控制",
			"methods": ["popover_begin", "popover_end", "popover_open", "popover_close", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "popover_placements",
			"cat": "菜单与弹层",
			"title": "浮层定位 popover placements",
			"method": "popover_begin",
			"brief": "10 种 cui_placement 方位对浮层定位的影响",
			"methods": ["popover_begin", "popover_end", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "popover_nested",
			"cat": "菜单与弹层",
			"title": "嵌套浮层 popover nested",
			"method": "popover_begin",
			"brief": "浮层内部再打开二级浮层及跨层关闭控制",
			"methods": ["popover_begin", "popover_end", "popover_close", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "confirm_popover",
			"cat": "菜单与弹层",
			"title": "确认气泡 confirm_popover",
			"method": "confirm_popover",
			"brief": "轻量级就地确认询问框，确认后返回 true",
			"methods": ["confirm_popover", "popover_open", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "hover_card",
			"cat": "菜单与弹层",
			"title": "悬停卡片 hover_card",
			"method": "hover_card_begin",
			"brief": "悬停组件一段时间后展开的富信息卡片",
			"methods": ["hover_card_begin", "hover_card_end"],
		},
		{
			"id": "dialog",
			"cat": "菜单与弹层",
			"title": "模态对话框 dialog",
			"method": "dialog_begin",
			"brief": "带遮罩的居中模态窗口与底部操作栏",
			"methods": ["dialog_begin", "dialog_end", "dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "dialog_modes",
			"cat": "菜单与弹层",
			"title": "对话框模式 dialog modes",
			"method": "dialog_begin",
			"brief": "可拖拽、可缩放、持久模态与隐藏关闭按钮",
			"methods": ["dialog_begin", "dialog_end", "dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "dialog_footer",
			"cat": "菜单与弹层",
			"title": "对话框底栏 dialog_footer",
			"method": "dialog_footer_begin",
			"brief": "右对齐的对话框按钮行与多按钮布局示例",
			"methods": ["dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "sheet",
			"cat": "菜单与弹层",
			"title": "侧边抽屉 sheet",
			"method": "sheet_begin",
			"brief": "从屏幕上下左右边缘滑入的模态抽屉面板",
			"methods": ["sheet_begin", "sheet_end", "dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "command_palette",
			"cat": "菜单与弹层",
			"title": "命令面板 command_palette",
			"method": "command_palette",
			"brief": "Spotlight 风格模糊搜索命令面板与实时查询词",
			"methods": ["command_palette", "command_palette_query"],
		},
		{
			"id": "toast",
			"cat": "菜单与弹层",
			"title": "轻提示 Toast",
			"method": "toast",
			"brief": "入队右下角浮动通知、操作按钮回调与手动关闭",
			"methods": ["toast", "toast_action_clicked", "toast_dismiss"],
		},
		{
			"id": "tour",
			"cat": "菜单与弹层",
			"title": "新手导览 tour",
			"method": "tour",
			"brief": "高亮特定控件的聚光灯分步引导卡片",
			"methods": ["tour"],
		},
		{
			"id": "veil",
			"cat": "菜单与弹层",
			"title": "隐私遮罩 veil",
			"method": "veil_begin",
			"brief": "遮盖敏感内容、点击揭示并可再次遮盖的遮罩容器",
			"methods": ["veil_begin", "veil_end"],
		},
	]


func docs() -> Dictionary:
	return {
		"alert": {
			"intro": "alert(title, opts) 是内嵌在行内布局中的警告提示条，按 tone 自动配色并给出默认图标（也可自定义 icon）。返回 true 表示提示条仍然显示；设置 dismissible=true 后右上角出现关闭按钮，用户点击关闭后 CUI 内部会记住已关闭状态并持续返回 false（可用 title 加 \"###后缀\" 更换内部 id 来重新展示）。",
			"code": "var keep = cui_call(\"alert\", [\"构建失败###a1\", {\n    \"description\": \"3 个编译错误，请查看输出面板。\",\n    \"tone\": \"danger\", \"dismissible\": true\n}])\nif not keep:\n    print(\"用户已关闭该警告\")",
			"opts": [
				["args[0] (title)", "标题字符串；CUI 内部以 title 的哈希作为 id，### 后缀只改 id 不改显示文字"],
				["opts.description", "可选正文说明（字符串，不传则只显示标题）"],
				["opts.tone", "色调：\"neutral\"/\"info\"/\"success\"/\"warning\"/\"danger\"/\"violet\"/\"teal\"/\"rose\"/\"accent\" 或 CUI_TONE_* 整数"],
				["opts.icon", "可选图标名（如 \"alert\"、\"circle_check\"、\"bell\"），不传按 tone 自动选择"],
				["opts.dismissible", "布尔值，默认 false；为 true 时右上角显示关闭按钮"],
				["返回值", "bool：提示条仍可见返回 true，已关闭（或 dismissible 被点关闭）返回 false"],
			],
		},
		"tooltip": {
			"intro": "tooltip(text) 为紧邻其上方构建的组件附加纯文字工具提示。第一次悬停需等待约 0.55 秒（刚显示过 tooltip 后 0.4 秒内的再次悬停会立即显示），文字最多复制 255 字节并按 UTF-8 字符边界截断。必须在每个组件构建之后立即调用。",
			"code": "view.button(\"保存草稿###tt_btn\")\ncui_call(\"tooltip\", [\"将当前文档保存为草稿，快捷键 Ctrl+S\"])",
			"opts": [
				["args[0] (text)", "提示文字字符串；紧跟在目标组件之后调用，目标组件需是可交互控件"],
				["返回值", "无（返回 null）"],
			],
		},
		"menu": {
			"intro": "menu_begin(label, opts) 会自己画出一个带下拉箭头的触发按钮并管理弹出菜单，仅在菜单展开（或退场动画中）返回 true。返回 true 时必须用 menu_end 配平（也可用自动闭合栈省略手动 end）；未返回 true 时不要调用 C 的 menu_end，本扩展的 menu_end 做了安全配对检查。菜单内用 menu_item 放选项，menu_label 加分组标题，menu_separator 加分隔线，选中任意 menu_item 会自动关闭所有弹层并返回 true。",
			"code": "if cui_call(\"menu_begin\", [\"文件\", {\"width\": 220, \"variant\": \"secondary\"}]):\n    if cui_call(\"menu_item\", [\"新建\", {\"icon\": \"plus\", \"shortcut\": \"Ctrl+N\"}]):\n        print(\"新建\")\n    cui_call(\"menu_separator\")\n    cui_call(\"menu_label\", [\"危险操作\"])\n    if cui_call(\"menu_item\", [\"删除全部\", {\"icon\": \"trash\", \"danger\": true}]):\n        print(\"删除\")\ncui_call(\"menu_end\")",
			"opts": [
				["menu_begin args[0] (label)", "触发按钮文字；同时用于生成菜单内部 id"],
				["menu_begin opts.icon / variant", "按钮图标名与样式（\"default\"/\"secondary\"/\"primary\"/\"outline\"/\"ghost\"/\"danger\"/\"link\"）"],
				["menu_begin opts.placement / width", "弹出方位 placement（默认 bottom_start）与面板宽度像素（0 表示至少与按钮同宽）"],
				["menu_begin opts.icon_only", "为 true 时只画图标按钮（默认省略号，可由 icon 指定），label 作为提示"],
				["menu_end", "无参数；安全闭合栈顶 menu 作用域，返回是否确实闭合"],
				["menu_label(text)", "灰色小字分组标题；menu_separator() 画横向分隔线（均无返回值）"],
				["返回值", "menu_begin 返回 bool（true 表示菜单内容已打开）；menu_item 返回 bool（本帧被点选/回车选中）"],
			],
		},
		"menu_item": {
			"intro": "menu_item(label, opts) 是菜单中的一行可点击项，除了放在 menu/popover/context_menu/menu_bar_menu 弹层里，也可以直接放进普通容器渲染静态菜单列表。支持前置 icon、右侧 shortcut 文字、checked 勾选标记、danger 红色危险样式、disabled 禁用，以及 font / text_size 字体预览样式。返回 true 表示本帧被选中。",
			"code": "# 在弹层或普通容器中：\nif cui_call(\"menu_item\", [\"开启粗体\", {\"checked\": bold_on, \"icon\": \"pencil\", \"shortcut\": \"Ctrl+B\"}]):\n    bold_on = not bold_on\ncui_call(\"menu_item\", [\"删除文件\", {\"danger\": true, \"icon\": \"trash\"}])\ncui_call(\"menu_item\", [\"无权限操作\", {\"disabled\": true, \"icon\": \"lock\"}])",
			"opts": [
				["args[0] (label)", "菜单项文字；用于生成该项的内部 id"],
				["opts.icon / shortcut", "左侧图标名、右侧快捷键提示文字（如 \"Ctrl+S\"）"],
				["opts.checked", "布尔值，true 时在右边缘画一个对勾"],
				["opts.danger / disabled", "布尔值：danger 用红色文字与红色高亮；disabled 禁用并降低透明度"],
				["opts.font / text_size", "字体角色：\"body\"/\"medium\"/\"display\"/\"mono\"（或 0..4）；text_size 为字号点数（>0 时行高自动增高）"],
				["返回值", "bool：本帧是否被点击或键盘高亮后按回车选中（disabled 时恒为 false）"],
			],
		},
		"context_menu": {
			"intro": "context_menu_begin(id) 在上一个组件上检测鼠标右键点击，在鼠标位置弹出浮动上下文菜单。它必须紧跟目标组件之后调用（中间不要插入其他控件），只在菜单打开时返回 true，返回 true 时配平 context_menu_end。菜单内同样使用 menu_item / menu_label / menu_separator。",
			"code": "view.button(\"报表.pdf（右键我）\", {\"width\": 220})\nif cui_call(\"context_menu_begin\", [\"file_ctx\"]):\n    cui_call(\"menu_item\", [\"打开\", {\"icon\": \"folder\"}])\n    cui_call(\"menu_item\", [\"复制路径\", {\"icon\": \"copy\", \"shortcut\": \"Ctrl+C\"}])\n    cui_call(\"menu_separator\")\n    cui_call(\"menu_item\", [\"删除\", {\"icon\": \"trash\", \"danger\": true}])\ncui_call(\"context_menu_end\")",
			"opts": [
				["args[0] (id)", "右键菜单唯一 id（内部 popup id 由该 id 加固定盐哈希，不能用普通 popover_open 打开）"],
				["锚点要求", "紧跟目标可交互组件调用；在目标上右键打开，按 Esc 或点击外部关闭"],
				["context_menu_end", "无参数；安全闭合当前 context_menu 作用域，返回 bool"],
				["返回值", "context_menu_begin 返回 bool：菜单内容已打开为 true，此时才需要 context_menu_end"],
			],
		},
		"menu_bar": {
			"intro": "menu_bar_begin(id, opts) 开启一条横向菜单栏，内部依次放 menu_bar_menu_begin(label, opts) 定义的下拉菜单，最后用 menu_bar_end 结束。支持点击标题切换、打开后悬停切换相邻菜单、Alt+字母助记键（mnemonic）、F10 激活与方向键/回车/ Esc 键盘操作。menu_bar_menu_begin 仅在对应菜单展开时返回 true，返回 true 时配平 menu_bar_menu_end。",
			"code": "cui_call(\"menu_bar_begin\", [\"main_bar\", {\"no_border\": false}])\nif cui_call(\"menu_bar_menu_begin\", [\"文件\", {\"mnemonic\": \"F\", \"width\": 200}]):\n    if cui_call(\"menu_item\", [\"新建文件\", {\"shortcut\": \"Ctrl+N\", \"icon\": \"file\"}]):\n        print(\"new\")\ncui_call(\"menu_bar_menu_end\")\nif cui_call(\"menu_bar_menu_begin\", [\"视图\"]):\n    cui_call(\"menu_item\", [\"显示行号\", {\"checked\": true}])\ncui_call(\"menu_bar_menu_end\")\ncui_call(\"menu_bar_end\")",
			"opts": [
				["menu_bar_begin args[0] (id)", "菜单栏 id 字符串（内部会 push_id 作为各菜单的 id 作用域）"],
				["menu_bar opts.no_border", "布尔值，为 true 时去掉菜单栏底部边线"],
				["menu_bar_menu_begin args[0] (label)", "菜单栏上的标题文字，如 \"文件\""],
				["menu_bar_menu opts.mnemonic", "Alt 助记字母（单字符字符串如 \"F\" 或 ASCII 码整数），默认取标题第一个可按键字符"],
				["menu_bar_menu opts.width / disabled", "弹出面板宽度像素（默认至少 180）与是否禁用该菜单"],
				["返回值与配对", "menu_bar_begin 返回 true（始终配对 menu_bar_end）；menu_bar_menu_begin 返回 bool，true 时配对 menu_bar_menu_end"],
			],
		},
		"popover": {
			"intro": "popover_begin(id, opts) 是锚定在上一个组件旁的通用浮层，不自带触发按钮。它必须紧跟锚点组件调用，且通过 popover_open / popover_toggle（或首次 popover_close）先创建并打开对应 popup 后才会显示。返回 true 时内容区可构建并配平 popover_end；点击浮层外部、按 Esc 或调用 popover_close 会关闭浮层。注意 open/toggle/close/is_open 需在相同 id 作用域（同一层级）调用。",
			"code": "if view.button(\"打开浮层\"):\n    cui_call(\"popover_toggle\", [\"demo_pop\"])\nif cui_call(\"popover_begin\", [\"demo_pop\", {\"placement\": \"bottom_start\", \"width\": 280}]):\n    view.label(\"浮层内容\")\n    if view.button(\"内部关闭\"):\n        cui_call(\"popover_close\", [\"demo_pop\"])\ncui_call(\"popover_end\")\nprint(\"当前是否打开：\", cui_call(\"popover_is_open\", [\"demo_pop\"]))",
			"opts": [
				["popover_begin args[0] (id)", "浮层名称 id；在同一 id 作用域下与 open/close/toggle/is_open 共用"],
				["opts.placement / width", "placement 方位字符串（默认 \"bottom_start\"）与宽度像素（0 表示自适应，至少与锚点同宽）"],
				["opts.pad / gap", "内边距（<=0 时默认 16）与子组件间距（<=0 时默认 10）"],
				["popover_open / popover_close / popover_toggle", "各接收 1 个 id 字符串参数，用于打开/关闭/切换，返回 null；open 也可在未打开过的同作用域创建浮层"],
				["popover_is_open(id)", "返回 bool：该 id 对应的浮层当前是否处于 open 状态（退场动画中但已置关闭时返回 false）"],
				["返回值与配对", "popover_begin 返回 bool，仅 true 时已打开内部作用域并需配 popover_end（可显式调 popover_end 或依赖自动闭合）"],
			],
		},
		"popover_placements": {
			"intro": "cui_placement 枚举共 10 个方位：bottom_start、bottom、bottom_end（默认下侧三个）、top_start、top、top_end（上侧三个）、right_start、left_start、right、left（左右两侧及起止对齐）。每个方位按钮后面紧跟对应的 popover_begin，即可对比不同方位相对锚点按钮的落点。",
			"code": "if view.button(\"右侧起对齐\"):\n    cui_call(\"popover_toggle\", [\"p_right_start\"])\nif cui_call(\"popover_begin\", [\"p_right_start\", {\"placement\": \"right_start\", \"width\": 240}]):\n    view.label(\"right_start 方位内容\")\ncui_call(\"popover_end\")",
			"opts": [
				["placement 全部可选值", "\"bottom_start\"(0), \"bottom\"(1), \"bottom_end\"(2), \"top_start\"(3), \"top\"(4), \"top_end\"(5), \"right_start\"(6), \"left_start\"(7), \"right\"(8), \"left\"(9)，也可直接传整数"],
				["预览说明", "点击任意方位按钮切换对应浮层；同时只建议保留少量浮层展开以便对比"],
			],
		},
		"popover_nested": {
			"intro": "popover 支持在一个浮层块内部声明并打开另一个浮层，形成级联选择或多级说明。外层 popover_begin 会压入自己的 id 作用域，内层 popover_begin / popover_toggle 在同一嵌套层级调用即可匹配。CUI 的 popover_close / popover_is_open / popover_toggle 还支持通过 id 名向上查找当前正在构建的浮层，因此在二级浮层内部可以直接关闭外层浮层。",
			"code": "# 外层 popover_begin 块内：\nif view.button(\"打开二级浮层\"):\n    cui_call(\"popover_toggle\", [\"inner_pop\"])\nif cui_call(\"popover_begin\", [\"inner_pop\", {\"placement\": \"right_start\"}]):\n    if view.button(\"关闭两层\"):\n        cui_call(\"popover_close\", [\"inner_pop\"])\n        cui_call(\"popover_close\", [\"outer_pop\"])\ncui_call(\"popover_end\")",
			"opts": [
				["内外层 id", "内层 id 在同一外层块内一致即可；关闭外部同名浮层用外层声明时的 id 字符串"],
				["placement 建议", "二级浮层常用 \"right_start\" 或 \"left_start\" 避免遮挡一级内容"],
			],
		},
		"confirm_popover": {
			"intro": "confirm_popover(id, opts) 是一个自包含（内部自行 begin/end）的确认气泡：标题 + 可选说明 + 取消/确认两个按钮。它本身不画触发按钮，需先用按钮调用 popover_toggle(id)（或 popover_open(id)）打开同 id 的浮层，再紧跟触发按钮调用 confirm_popover。返回 true 表示用户本帧点了确认按钮或按了回车，此时组件会自动关闭气泡。",
			"code": "if view.button(\"删除项目\", {\"variant\": \"danger\"}):\n    cui_call(\"popover_toggle\", [\"del_confirm\"])\nif cui_call(\"confirm_popover\", [\"del_confirm\", {\n    \"title\": \"确认删除该项目？\", \"description\": \"删除后无法恢复。\",\n    \"confirm_label\": \"删除\", \"cancel_label\": \"取消\", \"danger\": true\n}]):\n    print(\"执行删除\")",
			"opts": [
				["args[0] (id)", "确认气泡的 popover id；用相同 id 调用 popover_toggle / popover_open 打开"],
				["opts.title / description", "顶部问题标题（中等字重）与下方说明文字"],
				["opts.confirm_label / cancel_label", "按钮文字，默认分别为 \"Confirm\"、\"Cancel\""],
				["opts.danger", "为 true 时确认按钮使用 danger 红色样式"],
				["opts.placement", "相对触发按钮的弹出方位，默认 bottom_start"],
				["返回值", "bool：本帧确认返回 true；取消、点击外部、Esc 或确认后都会关闭气泡"],
			],
		},
		"hover_card": {
			"intro": "hover_card_begin(id, opts) 为上一个组件提供富内容悬停卡片：鼠标在锚点控件上停留 delay 秒（默认 0.45 秒）后自动弹出，指针移到卡片上也会保持打开，离开两者约 0.2 秒后关闭。点击锚点按钮或离开锚点后手动关闭都会暂时抑制再次弹出，直到鼠标离开锚点。仅返回 true 时构建内容并配平 hover_card_end。",
			"code": "view.link(\"查看作者资料\")\nif cui_call(\"hover_card_begin\", [\"author_card\", {\"delay\": 0.4, \"width\": 280}]):\n    view.label(\"林晓 @linxiao\")\n    view.secondary(\"负责设计系统与前端基础设施\")\ncui_call(\"hover_card_end\")",
			"opts": [
				["args[0] (id)", "悬停卡片唯一 id 字符串"],
				["opts.delay", "悬停触发延迟秒数（<=0 时使用默认 0.45）"],
				["opts.width / placement", "卡片宽度像素（<=0 默认 300）与方位（默认 bottom_start）"],
				["返回值", "bool：卡片内容当前已构建（含退场过渡）为 true，此时内部已压入 scope，可安全调 hover_card_end"],
			],
		},
		"dialog": {
			"intro": "dialog_begin(title, open_default, opts) 是带全屏遮罩的居中模态对话框。open 布尔指针由扩展内部的持久 bstate 持有：args[1] 只在首次创建该状态时作为初值，之后由 CUI 根据用户关闭操作（Esc、右上角 x、点击遮罩）自动写回。标题也是 CUI 内部 id 来源，需要多个相同标题对话框时可用 title 加 \"###key\"。返回 true 时内容区已打开并压入自动闭合作用域，配平 dialog_end。",
			"code": "var opts = {\"width\": 440, \"description\": \"修改项目的名称与描述。\", \"key\": \"settings_dialog_open\"}\n# 外部按钮点击时一次性打开：if open_clicked: opts[\"set_open\"] = true\nif cui_call(\"dialog_begin\", [\"项目设置\", true, opts]):\n    view.label(\"对话框正文\")\n    if cui_call(\"dialog_footer_begin\"):\n        if view.button(\"关闭\"):\n            # 下一帧通过 opts[\"set_open\"] = false 关闭\n            pass\n    cui_call(\"dialog_footer_end\")\ncui_call(\"dialog_end\")\nvar is_open = view.get_ui_state(\"settings_dialog_open\", true)",
			"opts": [
				["args[0] (title)", "对话框标题（顶部同时画标题与右上角关闭按钮）"],
				["args[1] (open_default)", "持久 open 状态的初始布尔值（默认 false）"],
				["opts.description / width", "标题下的说明文字与面板宽度（<=0 默认 440）"],
				["opts.no_close_button", "隐藏右上角 x 关闭按钮（Esc 和外部点击在非 persistent 下仍有效）"],
				["opts.persistent", "为 true 时 Esc 和点击外部遮罩都不关闭对话框"],
				["opts.draggable / resizable", "允许拖动标题栏移动位置 / 从边缘和角落调整大小"],
				["状态 key 与 opts.key / set_open", "默认 bstate key 为 \"dialog_open:\" + title（可用 opts.key 覆盖）；opts.set_open 传 true/false 可在当帧强制写入 open 状态；get_ui_state(key) 可读回"],
				["返回值与配对", "返回 bool：true 表示对话框内容区已打开并 push_scope；false 时不 push 也不要手动调 C end（扩展的 dialog_end 已做 pop_scope 检查）"],
			],
		},
		"dialog_modes": {
			"intro": "通过 opts 的组合可以把同一个 dialog_begin 变成可移动窗口、可缩放面板或强制处理的模态框。draggable 让标题栏变成拖拽把手（对话框保持在窗口范围内），resizable 允许从边缘调整大小且内容超出时裁剪，persistent 阻止 Esc 与遮罩点击关闭。",
			"code": "var opts = {\n    \"draggable\": true, \"resizable\": true,\n    \"persistent\": true, \"no_close_button\": false,\n    \"width\": 480, \"key\": \"mode_dlg_open\"\n}\nif cui_call(\"dialog_begin\", [\"可拖拽缩放面板\", true, opts]):\n    view.text(\"拖动标题栏移动我，拖动边缘缩放我。\")\ncui_call(\"dialog_end\")",
			"opts": [
				["opts.draggable", "默认 false；true 时鼠标按住标题栏可拖动对话框"],
				["opts.resizable", "默认 false；true 时显示边缘调整手柄，内容区随尺寸裁剪"],
				["opts.persistent / no_close_button", "两者配合可做出必须点击指定业务按钮才能退出的流程对话框"],
			],
		},
		"dialog_footer": {
			"intro": "dialog_footer_begin / dialog_footer_end 生成一行右对齐（justify=end）的操作按钮行，间距 8、上边距 8。在 dialog 内若对话框被拉高，会自动在其上方插入弹性填充把底栏推到底部。它也可在非模态容器中单独使用（此时不插入弹性填充），方便制作卡片底部操作条。",
			"code": "if cui_call(\"dialog_footer_begin\"):\n    view.button(\"取消\", {\"variant\": \"ghost\"})\n    view.button(\"仅保存\", {\"variant\": \"secondary\"})\n    view.button(\"发布\", {\"variant\": \"primary\"})\ncui_call(\"dialog_footer_end\")",
			"opts": [
				["参数", "begin 与 end 均不接受参数"],
				["配对规则", "begin 返回 void（扩展 handler 返回 true 表示已进入作用域），总是 push_scope 配对 end"],
				["返回值", "dialog_footer_begin 返回 true；dialog_footer_end 返回是否成功从闭合栈弹出并调用 C end"],
			],
		},
		"sheet": {
			"intro": "sheet_begin(title, open_default, opts) 是从屏幕某条边缘滑入的模态抽屉，结构与 dialog 类似但内容区自带滚动容器。通过 opts.side 指定方向（right 默认、left、bottom、top），左右方向时 size 为面板宽度，上下方向时 size 为面板高度（默认 400）。open 状态管理与 dialog_begin 相同。",
			"code": "var opts = {\"side\": \"right\", \"size\": 380, \"description\": \"筛选条件\", \"key\": \"filter_sheet_open\"}\nif cui_call(\"sheet_begin\", [\"筛选\", true, opts]):\n    view.label(\"抽屉内容自动滚动\")\ncui_call(\"sheet_end\")",
			"opts": [
				["args[0] (title) / args[1] (open_default)", "标题与 open 初始布尔值（首次创建 bstate 时生效）"],
				["opts.side", "\"right\"(默认, 0) / \"left\"(1) / \"bottom\"(2) / \"top\"(3)，也接受整数"],
				["opts.size / description", "面板尺寸像素（默认 400）与标题下的说明文字"],
				["状态 key 与 set_open", "默认 bstate key 为 \"sheet_open:\" + title（可用 opts.key 覆盖）；opts.set_open 可强制开关；view.get_ui_state(key) 可读回当前 open"],
				["返回值与配对", "bool，仅 true 时打开内容并 push_scope，配平 sheet_end（内部自动滚动容器由 C 的 sheet_end 一并闭合）"],
			],
		},
		"command_palette": {
			"intro": "command_palette(open_default, commands, ext_opts) 是 Spotlight 风格的命令面板：顶部搜索框自动获得焦点、按输入模糊过滤并排序命令，支持 ↑/↓ 高亮、Enter 执行、Esc 或点击遮罩关闭。它不需要 begin/end，返回字典包含被选中的原始命令索引 index（未选中为 -1）及当前 open 状态。command_palette_query() 返回当前输入的搜索文本（关闭时为 \"\"），需与 command_palette 在同一 id 作用域调用。",
			"code": "var cmds = [\n    {\"title\": \"新建文件 New File\", \"icon\": \"plus\", \"group\": \"文件\", \"shortcut\": \"Ctrl+N\"},\n    {\"title\": \"切换主题 Toggle Theme\", \"icon\": \"moon\", \"group\": \"视图\", \"shortcut\": \"Ctrl+T\"}\n]\nvar res = cui_call(\"command_palette\", [false, cmds, {\"key\": \"app_cp_open\"}])\n# 用外部按钮打开时：把 {\"set_open\": true} 临时放进第三个参数\nif res[\"index\"] >= 0:\n    print(\"执行命令索引：\", res[\"index\"], res[\"chosen_title\"])\nvar q = cui_call(\"command_palette_query\")",
			"opts": [
				["args[0] (open_default)", "布尔值，bstate 首次创建时的 open 初值"],
				["args[1] (commands)", "命令数组：元素为 Dictionary {title, icon, group, shortcut}（也可直接传字符串作为 title）；count 自动取数组长度"],
				["args[2] (ext_opts) 扩展参数", "C 函数无 opts 参数，这里额外传字典：\"key\" 指定 open 的 bstate 键名（默认 \"command_palette_open\"），\"set_open\" 当帧强制设置开关"],
				["命令元素字段", "title（必填，参与搜索）、icon（图标名）、group（空搜索时的分组标题，同组需相邻）、shortcut（右侧按键提示文字）"],
				["command_palette_query()", "无参数，返回字符串（打开时为当前搜索文本，关闭时为 \"\"）；也可直接从 command_palette 返回值的 query 字段读取"],
				["返回值", "command_palette 返回 Dictionary：{index, changed, open, query, chosen_title, state_key}；index 是传入 commands 数组的原始下标"],
			],
		},
		"toast": {
			"intro": "toast(title, opts) 不是每帧重复调用的静态组件，而是“入队一条通知”：每次调用都会把一条新 toast 加入队列并返回 int 类型的 handle，CUI 会在每帧结束（cui_end_frame）自动渲染右下角通知堆叠、倒计时与淡出动画，鼠标悬停在通知上可暂停计时。带 action 按钮的通知被点击操作后，调用 toast_action_clicked(handle) 返回一次 true（读取后自动清零）。",
			"code": "# 在按钮点击回调或 frame 内触发处调用一次（不要无条件下每帧调用！）\nvar handle = cui_call(\"toast\", [\"已保存更改\", {\n    \"description\": \"文档已同步到云端\", \"tone\": \"success\",\n    \"duration\": 5.0, \"action\": \"撤销\", \"show_timer\": true\n}])\n# 每帧查询该 handle 的操作按钮是否被点过：\nif cui_call(\"toast_action_clicked\", [handle]):\n    print(\"用户点了撤销\")\n# 手动提前关闭：cui_call(\"toast_dismiss\", [handle])",
			"opts": [
				["args[0] (title)", "通知标题字符串（内部固定缓冲拷贝）"],
				["opts.description", "正文说明字符串"],
				["opts.tone", "色调：neutral / info / success / warning / danger / violet / teal / rose / accent"],
				["opts.duration", "显示秒数：0（默认）为 4 秒（若 show_timer=true 则为 6 秒）；负数表示一直停留直到手动 dismiss"],
				["opts.action / show_timer", "可选操作按钮文字；show_timer 为 true 时在底部画一条随剩余时间消退的进度线"],
				["返回值", "toast 返回 int handle（>=0）；toast_action_clicked(handle) 返回 bool（消费型，读到一次 true 后复位）；toast_dismiss(handle) 立即标记关闭，返回 null"],
			],
		},
		"tour": {
			"intro": "tour(id, steps, step_default, opts) 绘制聚光灯挖孔遮罩与分步讲解卡片，z 层级高于普通对话框和弹层。step 由扩展内部 istate 持有：小于 0 时不显示，0..count-1 为当前步。用户点下一步/上一步/完成/Esc 时 C 会自动增减或把 step 设为 -1（结束）。调用位置应在所有目标控件之后（每帧调用一次），通过 steps[i].target 指向目标控件 id 或传 0 让卡片居中。",
			"code": "view.button(\"导出报表###tour_export\")\n# steps 里的 target 可直接写控件的完整 label 字符串（扩展内部按当前 id 作用域求 cui_make_id）：\nvar steps = [\n    {\"target\": \"导出报表###tour_export\", \"title\": \"导出\", \"body\": \"一键导出为 PDF。\", \"placement\": \"bottom\"},\n    {\"target\": 0, \"title\": \"欢迎使用\", \"body\": \"target 为 0 时卡片显示在屏幕中央。\"}\n]\nvar topts = {\"next_label\": \"下一步\", \"back_label\": \"上一步\", \"done_label\": \"完成\"}\n# 外部“开始导览”按钮点击的那一帧加 topts[\"set_step\"] = 0\nvar ev = cui_call(\"tour\", [\"intro_tour\", steps, -1, topts])",
			"opts": [
				["args[0] (id) / args[1] (steps)", "tour id 字符串与步骤字典数组（count 自动取数组长度）"],
				["args[2] (step_default)", "istate 首次创建时的步数初值：默认 -1（关闭），传 0 则初始直接打开第一步"],
				["step 元素 target", "支持整数 cui_id、字符串（以当前 id 作用域经 cui_make_id 哈希，可直接传按钮完整 label 含 ###id 部分），或 target_last=true 取调用前最近一个控件 id；0 表示居中卡片"],
				["step 元素 title / body / placement", "卡片标题、正文说明、卡片相对目标方位（placement 默认 bottom_start）"],
				["opts.width / padding / block_target", "卡片宽度（默认 300）、挖孔外扩留白（默认 6）、block_target=true 时禁止鼠标点击高亮区内的控件"],
				["opts.next_label / back_label / done_label / count_format", "按钮文字（默认 Next/Back/Done）与步数格式串（默认 \"%d of %d\"，第一参为 step+1 第二参为总数）"],
				["opts.key / set_step 与返回值", "bstate/istate 键默认 \"tour:\" + id + \":step\"（opts.key 覆盖），opts.set_step 当帧强制设步；返回值 int 为本帧事件 CUI_TOUR_*：0=无, 1=下一步, 2=上一步, 3=完成, 4=跳过；当前步数用 view.get_ui_state(key) 读取"],
			],
		},
		"veil": {
			"intro": "veil_begin(id, revealed_default, opts) 是一个容器遮罩：内容始终正常构建，遮罩未揭开时盖在内容上方并拦截点击/键盘，点击遮罩即可揭开（带过渡动画）。注意 C 函数返回值是 changed（本帧揭示状态是否被点击翻转）而不是“是否打开”，且容器始终打开，因此本扩展 handler 无论返回值如何都会压入 veil 作用域并返回 {\"changed\": ..., \"revealed\": ...}。",
			"code": "var res = cui_call(\"veil_begin\", [\"salary_veil\", false, {\n    \"label\": \"薪资信息已隐藏\", \"hint\": \"点击显示\", \"toggle\": true, \"radius\": 8\n}])\nview.label(\"本月实发：¥28,500.00\")\ncui_call(\"veil_end\")\nif res[\"revealed\"]:\n    print(\"当前处于揭开状态\")",
			"opts": [
				["args[0] (id) / args[1] (revealed_default)", "veil id 与 revealed 初始布尔值（默认 false 即遮盖）"],
				["opts.label / hint", "遮盖时中央的提示主文字与下方较小提示文字（如 \"Click to show\"）"],
				["opts.toggle", "为 true 时内容揭开后再点击内容区域也会重新盖上（遮罩键盘激活同样可切换）"],
				["opts.radius / color / width", "圆角像素（默认 0）、遮罩底色（颜色值或 token 字符串，默认 muted surface）、宽度 cui_size（数值/\"fill\"/\"50%\" 等）"],
				["状态 key 与 set_revealed", "revealed 存于 bstate：默认 key 为 \"veil:\" + id + \":revealed\"（opts.key 覆盖），可用 opts.set_revealed 当帧强制设置"],
				["返回值与配对", "返回 Dictionary {changed, revealed, state_key}；begin 总是配对 veil_end（C 返回值 bool 是 changed 而非开关状态，切勿因此跳过 end）"],
			],
		},
	}


func _palette_commands() -> Array:
	return [
		{"title": "新建文件 New File", "icon": "plus", "group": "文件", "shortcut": "Ctrl+N"},
		{"title": "打开项目 Open Project", "icon": "folder", "group": "文件", "shortcut": "Ctrl+O"},
		{"title": "保存 Save", "icon": "check", "group": "文件", "shortcut": "Ctrl+S"},
		{"title": "导出 PDF Export PDF", "icon": "download", "group": "文件", "shortcut": "Ctrl+E"},
		{"title": "切换主题 Toggle Theme", "icon": "moon", "group": "视图", "shortcut": "Ctrl+T"},
		{"title": "全局搜索 Search Files", "icon": "search", "group": "视图", "shortcut": "Ctrl+Shift+F"},
		{"title": "缩放重置 Reset Zoom", "icon": "refresh", "group": "视图", "shortcut": "Ctrl+0"},
		{"title": "邀请成员 Invite Member", "icon": "users", "group": "协作", "shortcut": "Ctrl+I"},
		{"title": "偏好设置 Settings", "icon": "settings", "group": "系统", "shortcut": "Ctrl+,"},
	]


func preview(page_id: String, view) -> void:
	match page_id:
		"alert":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("重置可关闭提示", {"variant": "outline", "size": "sm", "icon": "refresh"}):
				_alert_gen += 1
			view.secondary("含关闭按钮的危险提示点击右上角 x 后不会再次出现，除非点重置换 id")
			view.row_end()
			view.box_begin({"dir": "column", "width": 560, "gap": 10, "pad_top": 6})
			view.cui_call("alert", ["常规提示", {"tone": "neutral", "description": "工作区将在今晚 23:00 进行例行维护。"}])
			view.cui_call("alert", ["新版本可用", {"tone": "info", "icon": "info", "description": "v2.4.0 已发布，包含性能优化与问题修复。"}])
			view.cui_call("alert", ["保存成功", {"tone": "success", "description": "全部更改已同步到服务器。"}])
			view.cui_call("alert", ["配额即将用尽", {"tone": "warning", "description": "本月 API 调用额度已使用 92%。"}])
			view.cui_call("alert", ["磁盘空间不足###demo_mo_alert_dismiss_" + str(_alert_gen), {"tone": "danger", "description": "剩余空间不足 2 GB，点击右侧 x 可关闭本条提示。", "dismissible": true}])
			view.box_end()

		"tooltip":
			view.secondary("把鼠标停留在下方任意按钮或链接上保持不动，首次约 0.55 秒后弹出提示。")
			view.gap(6)
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.button("保存草稿###demo_mo_tt_b1", {"variant": "outline"})
			view.cui_call("tooltip", ["保存为草稿（快捷键 Ctrl+S），不会触发发布流程"])
			view.button("图标提示###demo_mo_tt_b2", {"variant": "primary", "icon": "sparkles"})
			view.cui_call("tooltip", ["这是带主题配色的主按钮，提示文字上限 255 字节"])
			view.button("危险操作###demo_mo_tt_b3", {"variant": "danger"})
			view.cui_call("tooltip", ["危险按钮：点击后请谨慎确认"])
			view.link("查看帮助链接")
			view.cui_call("tooltip", ["tooltip 也可紧跟在 link 之后使用"])
			view.row_end()

		"menu":
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			if view.cui_call("menu_begin", ["文件", {"width": 220}]):
				if view.cui_call("menu_item", ["新建文件", {"icon": "plus", "shortcut": "Ctrl+N"}]):
					_menu_msg = "已选择：新建文件"
				if view.cui_call("menu_item", ["打开…", {"icon": "folder", "shortcut": "Ctrl+O"}]):
					_menu_msg = "已选择：打开文件"
				view.cui_call("menu_separator")
				view.cui_call("menu_label", ["导出格式"])
				if view.cui_call("menu_item", ["导出为 PDF", {"icon": "download", "shortcut": "Ctrl+E"}]):
					_menu_msg = "已选择：导出为 PDF"
				if view.cui_call("menu_item", ["导出为图片", {"icon": "image"}]):
					_menu_msg = "已选择：导出为图片"
			view.cui_call("menu_end")
			if view.cui_call("menu_begin", ["编辑", {"width": 210, "variant": "outline"}]):
				for key in _menu_checks.keys():
					var on = bool(_menu_checks[key])
					var mopts = {"checked": on, "shortcut": "Alt+" + key.left(1)}
					if view.cui_call("menu_item", [key + "###demo_mo_mchk_" + key, mopts]):
						_menu_checks[key] = not on
						_menu_msg = "切换勾选：" + key
			view.cui_call("menu_end")
			if view.cui_call("menu_begin", ["操作", {"width": 200, "variant": "primary", "placement": "bottom_end"}]):
				if view.cui_call("menu_item", ["收藏项目", {"icon": "star"}]):
					_menu_msg = "已收藏当前项目"
				if view.cui_call("menu_item", ["暂不可用", {"icon": "lock", "disabled": true}]):
					_menu_msg = "不应出现"
				view.cui_call("menu_separator")
				if view.cui_call("menu_item", ["删除项目", {"icon": "trash", "danger": true, "shortcut": "Del"}]):
					_menu_msg = "已选择：删除项目（danger 样式）"
			view.cui_call("menu_end")
			if view.cui_call("menu_begin", ["更多", {"icon": "ellipsis", "icon_only": true, "width": 200, "placement": "bottom_end"}]):
				if view.cui_call("menu_item", ["复制链接", {"icon": "copy"}]):
					_menu_msg = "已复制链接"
				if view.cui_call("menu_item", ["分享", {"icon": "external_link"}]):
					_menu_msg = "已点击分享"
			view.cui_call("menu_end")
			view.row_end()
			view.secondary(_menu_msg)

		"menu_item":
			view.row_begin({"width": 580, "gap": 24, "align": "start"})
			view.box_begin({"dir": "column", "width": 310, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 8, "gap": 2})
			view.cui_call("menu_label", ["文字样式（直接点击切换勾选）"])
			for item_pair in [["正文 Regular", "body", 14.0], ["中等强调 Medium", "medium", 15.0], ["等宽代码 Mono", "mono", 14.0]]:
				var label_s = str(item_pair[0])
				var checked_v = bool(_mi_checks.get(label_s, false))
				var iopts = {"checked": checked_v, "font": str(item_pair[1]), "text_size": float(item_pair[2]), "icon": "file"}
				if view.cui_call("menu_item", [label_s, iopts]):
					_mi_checks[label_s] = not checked_v
			view.cui_call("menu_separator")
			view.cui_call("menu_label", ["状态与快捷键"])
			view.cui_call("menu_item", ["普通菜单项", {"icon": "file", "shortcut": "Ctrl+P"}])
			view.cui_call("menu_item", ["无权限锁定项", {"icon": "lock", "disabled": true, "shortcut": "Ctrl+L"}])
			view.cui_call("menu_item", ["永久删除", {"icon": "trash", "danger": true, "shortcut": "Shift+Del"}])
			view.box_end()
			view.column_begin({"width": 230, "gap": 8})
			view.label("menu_item 特性")
			view.muted("左侧列表直接渲染在普通卡片内，不需要菜单弹层。")
			view.muted("支持 icon、shortcut、checked、danger、disabled、font、text_size。")
			view.muted("点选中的项目不会自动带弹层关闭，外部调用方自行处理状态翻转。")
			view.column_end()
			view.row_end()

		"context_menu":
			view.secondary("在下方任意一个文件按钮上点击鼠标右键，菜单会在鼠标位置弹出。")
			view.gap(8)
			var files = [["报告.pdf", "file"], ["设计稿.png", "image"], ["资料夹", "folder"]]
			view.row_begin({"width": 560, "gap": 14})
			for f in files:
				var fname = str(f[0])
				view.button(fname + "###demo_mo_ctx_" + fname, {"icon": str(f[1]), "width": 165, "variant": "outline"})
				if view.cui_call("context_menu_begin", ["demo_mo_ctx_menu_" + fname]):
					view.cui_call("menu_label", [fname])
					if view.cui_call("menu_item", ["打开", {"icon": "folder_open", "shortcut": "Enter"}]):
						_ctx_msg = "右键菜单选择：打开 " + fname
					if view.cui_call("menu_item", ["复制路径", {"icon": "copy", "shortcut": "Ctrl+C"}]):
						_ctx_msg = "右键菜单选择：复制 " + fname + " 路径"
					if view.cui_call("menu_item", ["重命名", {"icon": "pencil", "shortcut": "F2"}]):
						_ctx_msg = "右键菜单选择：重命名 " + fname
					view.cui_call("menu_separator")
					if view.cui_call("menu_item", ["移到回收站", {"icon": "trash", "danger": true}]):
						_ctx_msg = "右键菜单选择：删除 " + fname
				view.cui_call("context_menu_end")
			view.row_end()
			view.gap(6)
			view.secondary(_ctx_msg)

		"menu_bar":
			view.box_begin({"dir": "column", "width": 580, "gap": 10})
			view.cui_call("menu_bar_begin", ["demo_mo_mbar_main", {"no_border": false}])
			if view.cui_call("menu_bar_menu_begin", ["文件", {"mnemonic": "F", "width": 210}]):
				if view.cui_call("menu_item", ["新建", {"icon": "plus", "shortcut": "Ctrl+N"}]):
					_mbar_msg = "菜单栏：文件 -> 新建"
				if view.cui_call("menu_item", ["打开", {"icon": "folder", "shortcut": "Ctrl+O"}]):
					_mbar_msg = "菜单栏：文件 -> 打开"
				view.cui_call("menu_separator")
				if view.cui_call("menu_item", ["退出", {"icon": "log_out", "shortcut": "Alt+F4"}]):
					_mbar_msg = "菜单栏：文件 -> 退出"
			view.cui_call("menu_bar_menu_end")
			if view.cui_call("menu_bar_menu_begin", ["编辑", {"mnemonic": "E", "width": 200}]):
				if view.cui_call("menu_item", ["撤销", {"shortcut": "Ctrl+Z"}]):
					_mbar_msg = "菜单栏：编辑 -> 撤销"
				if view.cui_call("menu_item", ["重做", {"shortcut": "Ctrl+Y", "disabled": true}]):
					pass
				view.cui_call("menu_label", ["编辑辅助"])
				if view.cui_call("menu_item", ["自动换行", {"checked": true}]):
					_mbar_msg = "菜单栏：编辑 -> 自动换行"
			view.cui_call("menu_bar_menu_end")
			if view.cui_call("menu_bar_menu_begin", ["视图", {"width": 200}]):
				if view.cui_call("menu_item", ["深色模式", {"icon": "moon"}]):
					_mbar_msg = "菜单栏：视图 -> 深色模式"
				if view.cui_call("menu_item", ["全屏显示", {"shortcut": "F11"}]):
					_mbar_msg = "菜单栏：视图 -> 全屏"
			view.cui_call("menu_bar_menu_end")
			if view.cui_call("menu_bar_menu_begin", ["帮助", {"disabled": false, "width": 180}]):
				if view.cui_call("menu_item", ["文档", {"icon": "file"}]):
					_mbar_msg = "菜单栏：帮助 -> 文档"
				if view.cui_call("menu_item", ["关于", {"icon": "info"}]):
					_mbar_msg = "菜单栏：帮助 -> 关于"
			view.cui_call("menu_bar_menu_end")
			view.cui_call("menu_bar_end")
			view.secondary(_mbar_msg)
			view.muted("支持点击、Alt+字母助记键、F10 及方向键左右切换；打开一个菜单后鼠标滑过其它标题自动切换。")
			view.box_end()

		"popover":
			var pop_id = "demo_mo_pop_basic"
			if view.button("点击切换浮层", {"icon": "sparkles", "variant": "primary"}):
				view.cui_call("popover_toggle", [pop_id])
			if not _pop_auto:
				view.cui_call("popover_open", [pop_id])
				_pop_auto = true
			if view.cui_call("popover_begin", [pop_id, {"placement": "bottom_start", "width": 320, "pad": 16, "gap": 10}]):
				view.label("编辑快捷信息")
				view.muted("这是一个浮在界面之上的 popover，不会把后面的控件挤开。")
				view.input("demo_mo_pop_input", {"label": "备注名称", "placeholder": "输入任意内容…", "width": 270})
				view.row_begin({"gap": 8})
				if view.button("应用###demo_mo_pop_apply", {"size": "sm", "variant": "primary"}):
					_pop_msg = "已点击浮层内的“应用”按钮"
				if view.button("关闭(popover_close)###demo_mo_pop_cls", {"size": "sm", "variant": "outline"}):
					view.cui_call("popover_close", [pop_id])
				view.row_end()
			view.cui_call("popover_end")
			view.gap(10)
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("popover_open", {"variant": "outline", "size": "sm"}):
				view.cui_call("popover_open", [pop_id])
			if view.button("popover_close", {"variant": "outline", "size": "sm"}):
				view.cui_call("popover_close", [pop_id])
			if view.button("popover_toggle", {"variant": "outline", "size": "sm"}):
				view.cui_call("popover_toggle", [pop_id])
			view.row_end()
			var open_now = view.cui_call("popover_is_open", [pop_id])
			view.secondary("popover_is_open = " + str(open_now) + " ｜ " + _pop_msg)

		"popover_placements":
			view.secondary("点击下方任意 placement 按钮，对应浮层会从按钮的相应方位弹出（默认已打开 bottom_start 示例）。")
			var placements = ["bottom_start", "bottom", "bottom_end", "top_start", "top", "top_end", "right_start", "right", "left_start", "left"]
			for row_i in range(2):
				view.row_begin({"width": 600, "gap": 8})
				for col_i in range(5):
					var pl = str(placements[row_i * 5 + col_i])
					var pid = "demo_mo_pl_" + pl
					view.button(pl, {"width": 110, "size": "sm", "variant": "outline" if pl != "bottom_start" else "secondary"})
					if not _pop_pl_auto and pl == "bottom_start":
						view.cui_call("popover_open", [pid])
					if view.cui_call("popover_begin", [pid, {"placement": pl, "width": 230}]):
						view.label("placement: " + pl)
						view.muted("锚定在触发按钮旁，按 Esc 或点外部关闭")
					view.cui_call("popover_end")
				view.row_end()
			_pop_pl_auto = true

		"popover_nested":
			var outer_id = "demo_mo_pop_outer"
			var inner_id = "demo_mo_pop_inner"
			if view.button("打开外层浮层", {"variant": "primary", "icon": "folder"}):
				view.cui_call("popover_toggle", [outer_id])
			if not _pop_nest_auto:
				view.cui_call("popover_open", [outer_id])
				_pop_nest_auto = true
			if view.cui_call("popover_begin", [outer_id, {"placement": "bottom_start", "width": 310}]):
				view.label("一级浮层")
				view.muted("内层浮层声明在这一块内部，id 作用域位于外层浮层内。")
				if view.button("打开二级浮层###demo_mo_pop_nest_btn", {"variant": "secondary", "size": "sm"}):
					view.cui_call("popover_toggle", [inner_id])
				if view.cui_call("popover_begin", [inner_id, {"placement": "right_start", "width": 230}]):
					view.label("二级浮层")
					if view.button("关闭两层浮层", {"variant": "danger", "size": "sm"}):
						view.cui_call("popover_close", [inner_id])
						view.cui_call("popover_close", [outer_id])
				view.cui_call("popover_end")
			view.cui_call("popover_end")
			view.gap(8)
			var o_open = view.cui_call("popover_is_open", [outer_id])
			var i_open = view.cui_call("popover_is_open", [inner_id])
			view.secondary("外层 is_open = %s，内层 is_open = %s" % [str(o_open), str(i_open)])

		"confirm_popover":
			view.box_begin({"dir": "column", "width": 560, "gap": 14, "align": "start"})
			if view.button("删除项目（danger）###demo_mo_cpop_btn1", {"variant": "danger", "icon": "trash"}):
				view.cui_call("popover_toggle", ["demo_mo_cpop_del"])
			if not _confirm_auto:
				view.cui_call("popover_open", ["demo_mo_cpop_del"])
				_confirm_auto = true
			if view.cui_call("confirm_popover", ["demo_mo_cpop_del", {"title": "删除这个项目？", "description": "删除后项目内的 12 个文件也会一并移除，且无法恢复。", "confirm_label": "确认删除", "cancel_label": "保留", "danger": true, "placement": "bottom_start"}]):
				_confirm_msg = "结果：用户点击了确认删除（已执行）"
			if view.button("重置筛选条件###demo_mo_cpop_btn2", {"variant": "outline", "icon": "filter"}):
				view.cui_call("popover_toggle", ["demo_mo_cpop_reset"])
			if view.cui_call("confirm_popover", ["demo_mo_cpop_reset", {"title": "重置全部筛选条件？", "confirm_label": "重置", "cancel_label": "取消", "placement": "bottom_start"}]):
				_confirm_msg = "结果：筛选条件已重置"
			view.box_end()
			view.secondary(_confirm_msg)

		"hover_card":
			view.secondary("将鼠标悬停在下方按钮上片刻，卡片会自动展开；指针移到卡片内部不会立刻关闭。")
			view.gap(8)
			view.row_begin({"width": 580, "gap": 16, "align": "start"})
			view.button("成员：林晓", {"variant": "outline", "icon": "user"})
			if view.cui_call("hover_card_begin", ["demo_mo_hc_user", {"placement": "bottom_start", "width": 280, "delay": 0.35}]):
				view.label("林晓 @linxiao")
				view.muted("高级产品设计师 · 上海")
				view.text("负责设计系统、组件规范与品牌视觉。", {"size": 12, "width": "fill", "color": "text_secondary"})
				view.badge("在线协作中", {"tone": "success", "size": "sm"})
			view.cui_call("hover_card_end")
			view.button("接口文档 v2.4", {"variant": "outline", "icon": "file"})
			if view.cui_call("hover_card_begin", ["demo_mo_hc_doc", {"placement": "bottom", "width": 270, "delay": 0.15}]):
				view.label("API 参考 v2.4")
				view.muted("默认延迟调低为 0.15s，悬停更快看到卡片。")
				view.code("GET /api/v2/projects")
			view.cui_call("hover_card_end")
			view.button("慢速预览 (0.9s)", {"variant": "ghost"})
			if view.cui_call("hover_card_begin", ["demo_mo_hc_slow", {"placement": "top_start", "width": 250, "delay": 0.9}]):
				view.label("慢速触发的卡片")
				view.muted("delay 设为 0.9 秒，需要多停一会儿。")
			view.cui_call("hover_card_end")
			view.row_end()

		"dialog":
			view.row_begin({"width": 560, "gap": 10})
			if view.button("打开/重置演示###demo_mo_dlg_open", {"variant": "primary", "icon": "folder"}):
				_dlg_pending_open = true
			if view.button("程序化关闭###demo_mo_dlg_close", {"variant": "outline"}):
				_dlg_pending_open = false
			view.row_end()
			view.gap(8)
			var d_opts = {"description": "修改项目的基本信息。按 Esc、点击外部遮罩或右上角 x 均可关闭。", "width": 460, "key": "demo_mo_dialog:open"}
			if _dlg_pending_open != null:
				d_opts["set_open"] = _dlg_pending_open
				_dlg_pending_open = null
			if view.cui_call("dialog_begin", ["项目设置###demo_mo_dlg_main", true, d_opts]):
				view.input("demo_mo_dlg_name", {"label": "项目名称", "placeholder": "例如：官网重构", "width": 380})
				view.text(_dlg_save_msg, {"size": 12, "color": "text_secondary"})
				if view.cui_call("dialog_footer_begin"):
					if view.button("取消###demo_mo_dlg_cancel", {"variant": "ghost"}):
						_dlg_pending_open = false
					if view.button("保存###demo_mo_dlg_ok", {"variant": "primary"}):
						_dlg_save_msg = "已保存项目设置！"
						_dlg_pending_open = false
				view.cui_call("dialog_footer_end")
			view.cui_call("dialog_end")
			view.gap(6)
			var cur_open = view.get_ui_state("demo_mo_dialog:open", true)
			view.secondary("当前持久 open 状态（bstate 键 demo_mo_dialog:open）：%s" % str(cur_open))

		"dialog_modes":
			view.row_begin({"width": 560, "gap": 10})
			if view.button("打开/重置演示###demo_mo_dm_open", {"variant": "primary"}):
				_dlg_mode_pending_open = true
			view.secondary("关闭弹窗后也可在此重新打开；下方开关建议打开弹窗后在弹窗内部切换")
			view.row_end()
			var dm_drag = view.get_ui_state("demo_mo_dm_drag", true)
			var dm_resz = view.get_ui_state("demo_mo_dm_resz", true)
			var dm_pers = view.get_ui_state("demo_mo_dm_pers", false)
			var dm_noc = view.get_ui_state("demo_mo_dm_noclose", false)
			var d_opts = {
				"description": "在弹窗内部勾选选项，实时体验拖拽、缩放与 persistent 行为。",
				"width": 500,
				"key": "demo_mo_dialog_modes:open",
				"draggable": dm_drag,
				"resizable": dm_resz,
				"persistent": dm_pers,
				"no_close_button": dm_noc,
			}
			if _dlg_mode_pending_open != null:
				d_opts["set_open"] = _dlg_mode_pending_open
				_dlg_mode_pending_open = null
			if view.cui_call("dialog_begin", ["行为模式实验对话框###demo_mo_dm_main", true, d_opts]):
				dm_drag = view.checkbox("demo_mo_dm_drag", "draggable：按住标题栏拖动位置", true)
				dm_resz = view.checkbox("demo_mo_dm_resz", "resizable：从边缘或角落调整大小", true)
				dm_pers = view.checkbox("demo_mo_dm_pers", "persistent：禁止 Esc 与点击外部关闭", false)
				dm_noc = view.checkbox("demo_mo_dm_noclose", "no_close_button：隐藏右上角 x 按钮", false)
				view.secondary("若 persistent 开启且隐藏了 x，请通过底部“强制关闭”按钮退出。")
				if view.cui_call("dialog_footer_begin"):
					if view.button("强制关闭###demo_mo_dm_force", {"variant": "primary"}):
						_dlg_mode_pending_open = false
				view.cui_call("dialog_footer_end")
			view.cui_call("dialog_end")

		"dialog_footer":
			view.secondary("以下卡片直接在页面内使用 dialog_footer_begin/end 渲染右对齐按钮行，点击按钮可测试回调。")
			view.box_begin({"dir": "column", "width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 14, "gap": 10})
			view.label("示例 1：标准确认 / 取消")
			view.muted("最常见的双按钮底栏，次要的取消放左，主要的确认放右。")
			if view.cui_call("dialog_footer_begin"):
				if view.button("取消###demo_mo_ft1_c", {"variant": "outline"}):
					_dlg_save_msg = "点击了示例 1：取消"
				if view.button("确定###demo_mo_ft1_o", {"variant": "primary"}):
					_dlg_save_msg = "点击了示例 1：确定"
			view.cui_call("dialog_footer_end")
			view.box_end()
			view.gap(10)
			view.box_begin({"dir": "column", "width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 14, "gap": 10})
			view.label("示例 2：多步操作（三按钮）")
			if view.cui_call("dialog_footer_begin"):
				if view.button("放弃更改###demo_mo_ft2_d", {"variant": "ghost"}):
					_dlg_save_msg = "点击了示例 2：放弃更改"
				if view.button("保存草稿###demo_mo_ft2_s", {"variant": "secondary"}):
					_dlg_save_msg = "点击了示例 2：保存草稿"
				if view.button("立即发布###demo_mo_ft2_p", {"variant": "primary", "icon": "arrow_right"}):
					_dlg_save_msg = "点击了示例 2：立即发布"
			view.cui_call("dialog_footer_end")
			view.box_end()
			view.gap(10)
			view.box_begin({"dir": "column", "width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 14, "gap": 10})
			view.label("示例 3：危险确认")
			if view.cui_call("dialog_footer_begin"):
				if view.button("保留文件###demo_mo_ft3_c", {"variant": "outline"}):
					_dlg_save_msg = "已保留文件"
				if view.button("永久删除###demo_mo_ft3_d", {"variant": "danger", "icon": "trash"}):
					_dlg_save_msg = "点击了永久删除（danger 按钮）"
			view.cui_call("dialog_footer_end")
			view.box_end()
			view.secondary("最近操作：" + _dlg_save_msg)

		"sheet":
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			for pair in [["right", "右侧"], ["left", "左侧"], ["bottom", "底部"], ["top", "顶部"]]:
				var side_key = str(pair[0])
				if view.button(str(pair[1]), {"size": "sm", "variant": "secondary" if _sheet_side == side_key else "outline"}):
					_sheet_side = side_key
					_sheet_pending_open = true
			if view.button("打开/重置演示###demo_mo_sh_open", {"size": "sm", "variant": "primary"}):
				_sheet_pending_open = true
			view.row_end()
			view.gap(8)
			var s_opts = {"side": _sheet_side, "size": 340, "description": "点击内部方向按钮可实时切换滑入边缘。", "key": "demo_mo_sheet:open"}
			if _sheet_pending_open != null:
				s_opts["set_open"] = _sheet_pending_open
				_sheet_pending_open = null
			if view.cui_call("sheet_begin", ["筛选与详情抽屉###demo_mo_sh_main", true, s_opts]):
				view.label("当前方向：" + _sheet_side)
				view.row_begin({"width": 280, "gap": 6, "wrap": true})
				for pair2 in [["right", "右"], ["left", "左"], ["bottom", "下"], ["top", "上"]]:
					var sk = str(pair2[0])
					if view.button(str(pair2[1]) + "###demo_mo_sh_in_" + sk, {"size": "sm", "variant": "outline"}):
						_sheet_side = sk
				view.row_end()
				view.input("demo_mo_sh_in1", {"label": "关键字筛选", "placeholder": "输入筛选条件", "width": 260})
				view.checkbox("demo_mo_sh_cb1", "仅显示未读", true)
				view.checkbox("demo_mo_sh_cb2", "包含归档项目", false)
				if view.cui_call("dialog_footer_begin"):
					if view.button("取消###demo_mo_sh_cancel", {"variant": "outline"}):
						_sheet_pending_open = false
					if view.button("应用筛选###demo_mo_sh_ok", {"variant": "primary"}):
						_sheet_pending_open = false
				view.cui_call("dialog_footer_end")
			view.cui_call("sheet_end")
			view.secondary("抽屉外部点击遮罩或按 Esc 也会关闭；关闭后点上方任意方向按钮即可重新打开。")

		"command_palette":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			var cp_opts = {"key": "demo_mo_cp_open"}
			if view.button("打开/重置命令面板###demo_mo_cp_open_btn", {"variant": "primary", "icon": "search"}):
				cp_opts["set_open"] = true
			if view.button("关闭面板###demo_mo_cp_close_btn", {"variant": "outline"}):
				cp_opts["set_open"] = false
			view.row_end()
			var cp_res = view.cui_call("command_palette", [true, _palette_commands(), cp_opts])
			var query_now = str(view.cui_call("command_palette_query"))
			if typeof(cp_res) == TYPE_DICTIONARY:
				var ct = str(cp_res.get("chosen_title", ""))
				if ct != "":
					_cp_last_title = ct
				query_now = str(cp_res.get("query", query_now))
			view.secondary("当前搜索词（command_palette_query）：\"" + query_now + "\"")
			view.secondary("最近执行的命令：" + _cp_last_title + " ｜ 支持 ↑↓ 选择、Enter 执行、Esc 关闭；打开时点外部按钮请先点空白关闭遮罩")

		"toast":
			view.row_begin({"width": 580, "gap": 8, "wrap": true})
			if view.button("普通###demo_mo_ts_1", {"variant": "outline", "size": "sm"}):
				var h1 = view.cui_call("toast", ["已复制到剪贴板", {"description": "链接已准备好，可直接粘贴分享。", "tone": "neutral"}])
				_toast_handles.append(h1)
			if view.button("成功###demo_mo_ts_2", {"variant": "outline", "size": "sm"}):
				var h2 = view.cui_call("toast", ["保存成功", {"description": "全部更改已同步到云端。", "tone": "success"}])
				_toast_handles.append(h2)
			if view.button("警告 + 计时线###demo_mo_ts_3", {"variant": "outline", "size": "sm"}):
				var h3 = view.cui_call("toast", ["证书即将过期", {"description": "还有 7 天到期，请及时续期。", "tone": "warning", "duration": 6.0, "show_timer": true}])
				_toast_handles.append(h3)
			if view.button("常驻 + 撤销操作###demo_mo_ts_4", {"variant": "primary", "size": "sm"}):
				var h4 = view.cui_call("toast", ["文件已移至回收站", {"description": "此通知不会自动消失，直到点击撤销或关闭。", "tone": "danger", "duration": -1.0, "action": "撤销", "show_timer": false}])
				_toast_handles.append(h4)
			if view.button("带操作按钮 8s###demo_mo_ts_5", {"variant": "secondary", "size": "sm"}):
				var h5 = view.cui_call("toast", ["收到新评论", {"description": "林晓 回复了你的设计稿。", "tone": "info", "duration": 8.0, "action": "查看", "show_timer": true}])
				_toast_handles.append(h5)
			if view.button("关闭最近一条(dismiss)", {"variant": "ghost", "size": "sm"}):
				if not _toast_handles.empty():
					view.cui_call("toast_dismiss", [_toast_handles.back()])
					_toast_msg = "已调用 toast_dismiss 关闭 handle=" + str(_toast_handles.back())
			view.row_end()
			if _toast_handles.size() > 24:
				_toast_handles = _toast_handles.slice(_toast_handles.size() - 24)
			for h in _toast_handles:
				if bool(view.cui_call("toast_action_clicked", [h])):
					_toast_msg = "toast_action_clicked 命中！handle=" + str(h) + " 的操作按钮被点击（此处可执行撤销/查看逻辑）"
			view.gap(6)
			view.box_begin({"dir": "column", "width": 560, "bg": "surface_muted", "radius": 8, "pad": 12, "gap": 4})
			view.label("Toast 事件反馈")
			view.muted("通知显示在 CuiView 视图右下角（鼠标悬停通知可暂停倒计时）。")
			view.text(_toast_msg, {"size": 12, "width": "fill"})
			view.box_end()

		"tour":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("开始/重置导览###demo_mo_tour_start", {"variant": "primary", "icon": "play"}):
				_tour_force_step = 0
			if view.button("结束导览###demo_mo_tour_stop", {"variant": "outline"}):
				_tour_force_step = -1
			view.row_end()
			view.gap(14)
			view.label("下面三个按钮是导览要讲解的目标控件：")
			view.gap(8)
			view.row_begin({"width": 560, "gap": 12})
			view.button("创建项目###demo_mo_tour_t1", {"icon": "plus", "variant": "primary"})
			view.button("邀请成员###demo_mo_tour_t2", {"icon": "users", "variant": "secondary"})
			view.button("导出报表###demo_mo_tour_t3", {"icon": "download", "variant": "outline"})
			view.row_end()
			var topts = {"width": 300, "padding": 8, "next_label": "下一步", "back_label": "上一步", "done_label": "完成", "count_format": "第 %d 步 / 共 %d 步"}
			if _tour_force_step != -2:
				topts["set_step"] = _tour_force_step
				_tour_force_step = -2
			var steps = [
				{"target": "创建项目###demo_mo_tour_t1", "title": "1. 创建项目", "body": "从这里新建一个项目空间，聚光灯高亮的就是对应按钮。", "placement": "bottom"},
				{"target": "邀请成员###demo_mo_tour_t2", "title": "2. 邀请成员", "body": "把团队成员邀请进来一起协作。点击高亮区域外或按 Esc 可退出导览。", "placement": "bottom"},
				{"target": 0, "title": "3. 居中说明卡片", "body": "当 step 的 target 为 0 时，不高亮特定控件，卡片直接居中展示。", "placement": "bottom"},
				{"target": "导出报表###demo_mo_tour_t3", "title": "4. 导出报表", "body": "最后在这里把数据导出为报表文件。", "placement": "top"},
			]
			var ev = int(view.cui_call("tour", ["demo_mo_tour_main", steps, -1, topts]))
			if ev != 0:
				var names = {1: "NEXT 下一步", 2: "BACK 上一步", 3: "DONE 完成", 4: "SKIPPED 跳过"}
				_tour_last_ev = str(names.get(ev, str(ev)))
			var cur_step = view.get_ui_state("tour:demo_mo_tour_main:step", -1)
			view.gap(12)
			view.secondary("当前 step（istate，-1 表示导览已关闭）：%s ｜ 最近事件：%s" % [str(cur_step), _tour_last_ev])

		"veil":
			view.secondary("点击点阵遮罩揭开下方敏感内容；第二块开启了 toggle，揭开后点击内容区域可再次盖上。")
			view.gap(8)
			var v1 = view.cui_call("veil_begin", ["demo_mo_veil_a", false, {"label": "薪资明细已加密", "hint": "点击揭开查看", "radius": 10, "width": 480}])
			view.box_begin({"dir": "column", "width": 480, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 16, "gap": 6})
			view.label("2026 年 12 月薪酬单")
			view.secondary("基本工资：¥24,000.00 ｜ 绩效奖金：¥6,500.00")
			view.secondary("实发合计：¥28,420.00")
			view.box_end()
			view.cui_call("veil_end")
			view.gap(12)
			var v2 = view.cui_call("veil_begin", ["demo_mo_veil_b", false, {"label": "API 密钥保护中", "hint": "点击显示密钥（再次点击内容可重新遮盖）", "toggle": true, "radius": 10, "width": 480}])
			view.box_begin({"dir": "column", "width": 480, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 16, "gap": 6})
			view.label("生产环境 Secret Key")
			view.code("sk-live-9f8e7d6c5b4a3210abcd")
			if view.button("复制密钥###demo_mo_veil_copy", {"size": "sm", "variant": "outline"}):
				pass
			view.box_end()
			view.cui_call("veil_end")
			view.gap(8)
			var r1 = v1.get("revealed", false) if typeof(v1) == TYPE_DICTIONARY else false
			var r2 = v2.get("revealed", false) if typeof(v2) == TYPE_DICTIONARY else false
			view.secondary("veil A revealed = %s ｜ veil B revealed = %s（veil_begin 返回值中的 changed 表示本帧点击翻转）" % [str(r1), str(r2)])

		_:
			pass
