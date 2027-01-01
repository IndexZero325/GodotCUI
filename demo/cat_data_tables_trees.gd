extends RefCounted

var tb_selected = 0
var ts_sort_col = -1
var ts_sort_desc = false
var ts_sel = 1
var ts_reveal = -1

var fs_path_text = "."
var fs_cached_path = ""
var fs_result = {"count": 0, "entries": []}

var li_selected = 1
var demo_tree_selected = "src"
var tt_event_msg = "右键、双击、方向键或拖拽行试试"
var ttm_action = "尚未通过右键菜单执行操作"

var tm_root = 0
var tm_nodes = [
	{"parent": -1, "first_child": 1, "next_sibling": 3, "open": true},
	{"parent": 0, "first_child": -1, "next_sibling": 2},
	{"parent": 0, "first_child": -1, "next_sibling": -1},
	{"parent": -1, "first_child": 4, "next_sibling": -1, "open": true},
	{"parent": 3, "first_child": -1, "next_sibling": 5},
	{"parent": 3, "first_child": -1, "next_sibling": -1},
]
var tm_labels = ["目录 A", "文件 A1", "文件 A2", "目录 B", "文件 B1", "文件 B2"]

var ts_tree_root = 0
var ts_tree_nodes = [
	{"parent": -1, "first_child": 1, "next_sibling": -1, "open": true},
	{"parent": 0, "first_child": -1, "next_sibling": 2},
	{"parent": 0, "first_child": -1, "next_sibling": 3},
	{"parent": 0, "first_child": -1, "next_sibling": 4},
	{"parent": 0, "first_child": -1, "next_sibling": 5},
	{"parent": 0, "first_child": -1, "next_sibling": -1},
]
var ts_fruits = ["（根）", "Banana", "Apple", "Cherry", "Date", "Fig"]
var ts_fruit_keys = [0.0, 2.0, 1.0, 5.0, 3.0, 4.0]

var kb_cols = [
	{"title": "待办", "dot": "#8b93ff", "limit": 0, "cards": [
		{"id": 101, "title": "梳理表格键盘导航", "tag": "交互"},
		{"id": 102, "title": "设计树表拖拽指示线", "tag": "视觉"},
	]},
	{"title": "进行中", "dot": "#f0b44c", "limit": 3, "cards": [
		{"id": 103, "title": "接入虚拟列表百万行测试", "tag": "性能"},
	]},
	{"title": "已完成", "dot": "#46c98b", "limit": 0, "cards": [
		{"id": 104, "title": "基础 Table 封装", "tag": "里程碑"},
	]},
]
var kb_next_id = 200
var kb_info = "拖动卡片跨列移动，或点击列右上角 + 添加卡片"

var reorder_items = ["数据网格单元格内联编辑", "树形表格懒加载与排序", "看板跨列拖拽动画", "路径面包屑下拉菜单", "文件浏览器虚拟滚动"]
var reorder_order = [0, 1, 2, 3, 4]

var cs_cards = [
	{"title": "极光主题设计稿", "desc": "深色玻璃拟态与柔和强调色"},
	{"title": "移动端自适应布局", "desc": "窄屏下列优先级自动折叠"},
	{"title": "百万行虚拟滚动", "desc": "只构建可视窗口内的行"},
	{"title": "键盘无障碍焦点环", "desc": "完整的方向键与快捷键支持"},
]
var cs_info = "按住顶卡左右甩出，甩出方向会影响下一张晋升动画"

var pb_main_segs = ["Users", "indexzero", "Projects", "GodotCUI", "src"]
var pb_info = "点击中间段跳转，点击空白处或按 Ctrl+L 输入路径"
var pb_menu_segs = ["工作区", "Godot 项目", "addons", "cui"]
var pb_menu_info = "点击段之间的 chevron 箭头打开同级目录菜单"

var fp_save_mode = false
var fp_info = "点击上方按钮弹出 CUI 内嵌文件对话框（支持真实磁盘导航）"
var fb_info = "双击文件夹进入，选中文件后下方显示完整路径"

const TREE_COLS = [
	{"title": "名称", "width": 220},
	{"title": "大小", "width": 100, "align": "right"},
	{"title": "类型", "width": 130},
	{"title": "修改日期", "width": 130},
]
const TT_NAMES = ["我的项目", "scenes", "scripts", "player.gd", "enemy.gd", "assets", "icon.svg", "main.tscn"]
const TT_ICONS = ["folder", "folder", "folder", "file", "file", "folder", "image", "file"]
const TT_SIZES = ["—", "—", "—", "4.2 KB", "6.8 KB", "—", "1.3 KB", "2.1 KB"]
const TT_TYPES = ["文件夹", "文件夹", "文件夹", "GDScript", "GDScript", "文件夹", "SVG 矢量", "场景文件"]
const TT_DATES = ["今天 10:20", "今天 09:15", "昨天 18:42", "今天 10:11", "今天 09:58", "周一 14:00", "上周三", "今天 08:30"]


func category_name() -> String:
	return "数据列表与表格"


func items() -> Array:
	return [
		{"id": "table", "title": "基础表格 table", "method": "table_begin", "brief": "斑马纹、紧凑行与对齐表格", "methods": ["table_begin", "table_end", "table_row", "table_cell_text", "table_cell_textf"]},
		{"id": "table_sort", "title": "排序表格 table_sort", "method": "table_begin", "brief": "可点击排序表头与滚动行定位", "methods": ["table_reveal_row", "table_row", "table_cell_text", "table_begin", "table_end"]},
		{"id": "table_group_row", "title": "分组表格行 table_group_row", "method": "table_group_row", "brief": "带折叠箭头的表格分组标题行", "methods": ["table_group_row"]},
		{"id": "table_cell_custom", "title": "自定义表格单元格 table_cell", "method": "table_cell", "brief": "单元格内嵌进度条、徽章与按钮", "methods": ["table_cell"]},
		{"id": "data_grid", "title": "数据网格 data_grid", "method": "data_grid_begin", "brief": "大数据量虚拟滚动网格与复选选择", "methods": ["data_grid_begin", "data_grid_row", "data_grid_cell_text", "data_grid_end"]},
		{"id": "data_grid_cell_custom", "title": "自定义网格单元格 data_grid_cell", "method": "data_grid_cell", "brief": "网格单元格内自由组合子组件", "methods": ["data_grid_cell", "data_grid_row", "data_grid_begin", "data_grid_end"]},
		{"id": "data_grid_cell_edit", "title": "可编辑网格单元格 data_grid_cell_edit", "method": "data_grid_cell_edit", "brief": "双击或 Enter 编辑并提交文本", "methods": ["data_grid_cell_edit", "data_grid_edit"]},
		{"id": "virtual_list", "title": "虚拟列表 virtual_list", "method": "virtual_list_begin", "brief": "十万行级定高列表按可视区间构建", "methods": ["virtual_list_begin", "virtual_list_end"]},
		{"id": "list_item", "title": "列表项 list_item", "method": "list_item", "brief": "图标、副标题、尾部计数与头像行", "methods": ["list_item"]},
		{"id": "tree", "title": "树形视图 tree", "method": "tree_begin", "brief": "递归展开的文件夹树与点击查询", "methods": ["tree_begin", "tree_end", "tree_clicked"]},
		{"id": "tree_cell", "title": "树形单元格 tree_cell", "method": "tree_cell", "brief": "表格单元格内的缩进折叠树单元", "methods": ["tree_cell"]},
		{"id": "tree_table", "title": "树形表格 tree_table", "method": "tree_table_begin", "brief": "多列树表、展开选择与拖拽移动节点", "methods": ["tree_table_begin", "tree_table_row", "tree_table_name", "tree_table_depth", "tree_table_end"]},
		{"id": "tree_table_menu", "title": "树表右键菜单 tree_table_menu", "method": "tree_table_menu_begin", "brief": "树表节点上下文弹出菜单", "methods": ["tree_table_menu_begin", "tree_table_menu_end"]},
		{"id": "tree_move", "title": "树节点移动 tree_move", "method": "tree_move", "brief": "带子树移动的兄弟链重链接算法", "methods": ["tree_move"]},
		{"id": "tree_sort", "title": "树兄弟排序 tree_sort", "method": "tree_sort", "brief": "稳定归并排序各层兄弟节点链", "methods": ["tree_sort"]},
		{"id": "kanban", "title": "看板 kanban", "method": "kanban_begin", "brief": "跨列拖拽卡片与 WIP 上限计数", "methods": ["kanban_begin", "kanban_end", "kanban_column_begin", "kanban_column_end", "kanban_card_begin", "kanban_card_end"]},
		{"id": "reorder", "title": "拖拽重排 reorder", "method": "reorder_begin", "brief": "拖动行平滑交换顺序并改写索引数组", "methods": ["reorder_begin", "reorder_end", "reorder_item_begin", "reorder_item_end"]},
		{"id": "carousel", "title": "轮播 carousel", "method": "carousel_begin", "brief": "滑动、箭头与圆点分页轮播", "methods": ["carousel_begin", "carousel_end", "carousel_slide_begin", "carousel_slide_end"]},
		{"id": "card_stack", "title": "卡片堆叠 card_stack", "method": "card_stack_begin", "brief": "顶卡左右甩出并自动晋升下一张", "methods": ["card_stack_begin", "card_stack_end", "card_stack_item_begin", "card_stack_item_end"]},
		{"id": "filter_bar", "title": "筛选条件栏 filter_bar", "method": "filter_bar", "brief": "搜索框加多字段位掩码筛选胶囊", "methods": ["filter_bar"]},
		{"id": "path_bar", "title": "路径面包屑 path_bar", "method": "path_bar", "brief": "可点击、可输入与 Ctrl+L 编辑的路径栏", "methods": ["path_bar"]},
		{"id": "path_bar_menu", "title": "路径下拉菜单 path_bar_menu", "method": "path_bar_menu_begin", "brief": "面包屑分隔符旁的同级目录下拉菜单", "methods": ["path_bar_menu_begin", "path_bar_menu_end"]},
		{"id": "file_browser", "title": "内嵌文件浏览器 file_browser", "method": "file_browser", "brief": "带位置栏、排序与前进后退的文件浏览器", "methods": ["file_browser"]},
		{"id": "file_picker", "title": "文件选择对话框 file_picker", "method": "file_picker", "brief": "CUI 内嵌打开、另存与选目录对话框", "methods": ["file_picker"]},
		{"id": "fs_list", "title": "目录列举 fs_list", "method": "fs_list", "brief": "读取本地目录条目名称、类型与大小", "methods": ["fs_list"]},
		{"id": "treemap", "title": "矩形树图 treemap", "method": "treemap", "brief": "按数值面积占比布局的矩形树图", "methods": ["treemap"]},
	]


func docs() -> Dictionary:
	return {
		"table": {
			"intro": "table_begin / table_end 构建轻量数据表格，支持固定或 fill 列宽、左中右对齐、斑马纹、紧凑行、行选中与滚动定位。单元格可用 table_cell_text 快速填文本，或在 table_cell 后放置任意子组件。sort 字典启用可点击排序表头，点击列头后 CUI 更新持久 sort 状态并在 table_end 返回。",
			"code": "var cols = [{\"title\": \"名称\", \"width\": 160}, {\"title\": \"耗时\", \"width\": 100, \"align\": \"right\"}]\nview.cui_call(\"table_begin\", [\"people_tbl\", cols, {\"striped\": true, \"compact\": true}])\nfor r in range(3):\n    view.cui_call(\"table_row\", [false])\n    view.cui_call(\"table_cell_text\", [\"项目 \" + str(r)])\n    view.cui_call(\"table_cell_textf\", [\"%.1f ms\" % (r * 1.5)])\nview.cui_call(\"table_end\", [])",
			"opts": [
				["args[0] (id)", "表格唯一字符串 id，跨帧保持排序、滚动和焦点状态"],
				["args[1] (columns)", "Dictionary 数组：title、width（数字或 \"fill\"，默认 fill）、align（start/center/right）、sortable、descending_first"],
				["opts.height", "cui_size：设置固定高度后表格主体纵向滚动，否则随内容伸展"],
				["opts.striped / compact", "striped 斑马纹交替底色；compact 行最小高 36（默认 44）"],
				["opts.selectable / plain", "selectable 行可键盘聚焦并显示手型光标；plain 去掉外框背景与圆角"],
				["opts.sort", "Dictionary 或 true 开启排序状态：{column: -1, descending: false, clearable: false}；状态键 id+\":sort\""],
				["table_row(selected)", "开始下一行，返回本帧是否被点击的 bool；下一行或 table_end 自动关闭上一行"],
				["table_cell / table_cell_text / table_cell_textf", "table_cell() 开启一个单元格容器供放入子组件；table_cell_text(text) 直接填文本；table_cell_textf(text) 安全封装为 \"%s\" 格式填入预拼好的字符串"],
				["table_begin / table_end 返回值", "table_begin 返回 bool；table_end 返回 {column, descending, clearable} 排序状态字典"],
			],
		},
		"table_sort": {
			"intro": "在 table_begin 的 opts 传入 sort 字典并给列设置 sortable: true 即可启用表头点击排序，再次点击切换升降序，clearable: true 时第三次点击清除排序。表格高度固定后可用 table_reveal_row(row) 以最小滚动把指定数据行滚入视野，行号只数 table_row 调用顺序、不计分组行。",
			"code": "view.cui_call(\"table_begin\", [\"sort_tbl\", cols, {\"height\": 200, \"sort\": {\"column\": -1, \"clearable\": true}}])\nview.cui_call(\"table_reveal_row\", [5])\nfor r in range(rows.size()):\n    if view.cui_call(\"table_row\", [r == sel]):\n        sel = r\n    view.cui_call(\"table_cell_text\", [str(rows[r][0])])\nvar sort = view.cui_call(\"table_end\", [])",
			"opts": [
				["opts.sort.column", "当前排序列索引（-1 不排序），点击表头后自动更新；返回的 table_end 字典同步给出"],
				["opts.sort.descending", "当前是否降序；列定义 descending_first: true 可让首次点击直接降序"],
				["opts.sort.clearable", "为 true 时排序循环为 升序 → 降序 → 取消排序（column=-1）"],
				["table_reveal_row(row)", "在 table_begin/table_end 之间调用；仅当表格设置了 opts.height 时生效"],
				["table_row 返回值", "bool：该行本帧是否被点击（可与 selected 参数配合绘制高亮）"],
			],
		},
		"table_group_row": {
			"intro": "table_group_row(open_init, opts) 在当前表格里插入一条可折叠的分组标题行，首格自动带展开箭头，随后照常调用 table_cell_text 或 table_cell 填充分组标题与汇总值。点击、Enter、Space、左右方向键都会切换 *open。只有组 open 为 true 时才绘制该组的明细 table_row。",
			"code": "var g = view.cui_call(\"table_group_row\", [true, {\"id\": \"east\"}])\nview.cui_call(\"table_cell_text\", [\"华东区（共 3 项）\"])\nview.cui_call(\"table_cell_text\", [\"汇总\"])\nif bool(g[\"open\"]):\n    view.cui_call(\"table_row\", [false])\n    view.cui_call(\"table_cell_text\", [\"上海\"])\n    view.cui_call(\"table_cell_text\", [\"明细\"])",
			"opts": [
				["args[0] (open_init)", "首次见到该分组时的展开布尔初值（默认 true）"],
				["opts.id", "分组状态标识字符串，对应 bool_state 键 \"table_group:\" + opts.id；建议每组传不同值"],
				["opts.disabled", "禁用切换与聚焦，箭头变灰"],
				["opts.set_open", "一次性强制写入 open 状态（用于外部按钮展开/收起）"],
				["返回值", "Dictionary：{open: 当前是否展开, changed: 本帧 open 是否改变}（C 函数本身返回 changed）"],
			],
		},
		"table_cell_custom": {
			"intro": "table_cell() 只开启当前行的下一个单元格容器（内部为横向居中对齐行），不自带文本，紧接着可以放入 badge、progress、button、input 等任意组件，直到下一次 table_cell 或 table_end 自动闭合上一个单元格。适合操作列、进度列与状态标签列。",
			"code": "view.cui_call(\"table_row\", [false])\nview.cui_call(\"table_cell_text\", [\"服务 A\"])\nview.cui_call(\"table_cell\", [])\nview.progress(0.72, {\"width\": 130})\nview.cui_call(\"table_cell\", [])\nif view.button(\"重启###svc_a\", {\"size\": \"sm\"}):\n    print(\"重启服务 A\")",
			"opts": [
				["table_cell()", "无参数，开启下一个表格单元格；不要为同一个单元格重复调用两次"],
				["单元格子组件", "调用 table_cell 后直接调用 view.progress / view.badge / view.button 等原生方法或扩展方法"],
				["列宽限制", "单元格宽度由列定义 width 决定并裁剪溢出内容，内部组件建议给固定合理宽度"],
			],
		},
		"data_grid": {
			"intro": "data_grid_begin 是面向海量数据的虚拟化数据网格：固定吸顶表头、列宽拖拽调整、窄屏按列 priority 自动隐藏低优先级列、复选框行选择（Ctrl/Shift/Ctrl+A/Esc）、键盘游标导航以及表头排序。必须只为 [first, last) 可视区间调用 data_grid_row 并填充单元格，data_grid_end 关闭。",
			"code": "var g = view.cui_call(\"data_grid_begin\", [\"big_grid\", cols, 100000, {\"width\": 580, \"height\": 260, \"selected\": true, \"striped\": true}])\nfor r in range(int(g[\"first\"]), int(g[\"last\"])):\n    view.cui_call(\"data_grid_row\", [r])\n    view.cui_call(\"data_grid_cell_text\", [\"第 \" + str(r) + \" 行\"])\n    view.cui_call(\"data_grid_cell_text\", [str(r * 3)])\nvar info = view.cui_call(\"data_grid_end\", [])\nprint(info[\"selected\"]) # 每行勾选 bool 数组",
			"opts": [
				["args", "[id, columns数组, row_count, opts]；columns 字段为 title/width(默认150)/align/sortable/fixed/priority/descending_first"],
				["opts.width / opts.height / row_height", "网格宽高（cui_size，默认 fill）与行高（默认 40）"],
				["opts.selected", "传 true 开启复选框列并内部分配持久 bool 数组；也可传 bool 初始数组；状态键 id+\":dg_selected\""],
				["opts.hide_checkboxes", "有 selected 时隐藏左侧复选框列，但仍保留点击/快捷键选择"],
				["opts.sort / cursor / anchor", "sort 同 table；cursor/anchor 为键盘游标与 Shift 锚点行（内部按 id+\":cursor\"/\":anchor\" 持久化）"],
				["opts.set_cursor / set_selected", "set_cursor 可编程滚动到指定行；选择状态可读取 data_grid_end 返回的 selected 数组"],
				["返回值", "data_grid_begin 返回 {open, first, last, cursor, anchor}；data_grid_end 返回 {selected(Array或null), cursor, anchor, sort}；data_grid_row 返回本行是否被点击"],
			],
		},
		"data_grid_cell_custom": {
			"intro": "在可视行内调用 data_grid_cell() 开启下一个网格单元格容器，随后可在同一单元格内放入徽章、标签、进度条、按钮等组件，再次调用 data_grid_cell() 进入下一列。隐藏列（priority 触发）也会收到对应次数的 cell 调用，因此列循环次数始终与列定义一致。",
			"code": "for r in range(int(g[\"first\"]), int(g[\"last\"])):\n    view.cui_call(\"data_grid_row\", [r])\n    view.cui_call(\"data_grid_cell\", [])\n    view.badge(\"高优先级\", {\"tone\": \"warning\"})\n    view.label(\"任务 \" + str(r))\n    view.cui_call(\"data_grid_cell_text\", [\"数值列\"])",
			"opts": [
				["data_grid_cell()", "开启当前行下一格并立即返回；后续子组件都渲染在该格内，直到下一次 cell/row/end"],
				["data_grid_cell_text(text)", "内部先调用一次 data_grid_cell 再放入单行省略号文本（右对齐列自动启用等宽数字）"],
			],
		},
		"data_grid_cell_edit": {
			"intro": "data_grid_cell_edit(buf_id, opts) 是一个完整的可编辑文本单元格：双击单元格或键盘游标所在行按 Enter 进入编辑，Enter 或点击别处提交，Esc 还原。data_grid_edit(buf_id, opts) 不新建单元格，而是把同款编辑器放进当前已打开的 data_grid_cell 内（适合头像或前缀徽章之后）。",
			"code": "view.cui_call(\"data_grid_row\", [r])\nview.cui_call(\"data_grid_cell_text\", [\"只读列\"])\nvar e = view.cui_call(\"data_grid_cell_edit\", [\"cell_name_\" + str(r), {\"text\": \"初始姓名\"}])\nview.cui_call(\"data_grid_cell\", [])\nview.badge(\"标签\", {\"size\": \"sm\"})\nvar e2 = view.cui_call(\"data_grid_edit\", [\"cell_note_\" + str(r), {\"text\": \"备注\"}])",
			"opts": [
				["args[0] (buf_id)", "文本缓冲的唯一标识字符串，tstate 缓冲键即 buf_id（同时是 get_ui_state 可读键）"],
				["opts.text / opts.cap", "首次创建缓冲时的初始文本 text 与字节容量 cap（默认 1024）"],
				["返回值", "Dictionary：{committed / changed: 本次提交完成且变化(或按Enter提交)为 true, text: 当前文本}；Esc 还原不置 committed"],
			],
		},
		"virtual_list": {
			"intro": "virtual_list_begin 为定高行虚拟列表打开滚动视口并返回 {first, last} 可视区间（已含上下少量缓冲行）。只需为该区间的每一行构建高度严格等于 row_height 的内容，首尾占位由 CUI 自动生成，因此十万到百万行也只需几十个节点。",
			"code": "var v = view.cui_call(\"virtual_list_begin\", [\"vlist_main\", 100000, 36.0, 260])\nfor i in range(int(v[\"first\"]), int(v[\"last\"])):\n    view.box_begin({\"dir\": \"row\", \"height\": 36, \"width\": \"fill\", \"align\": \"center\", \"pad_x\": 12})\n    view.label(\"第 %d 行\" % i)\n    view.box_end()\nview.cui_call(\"virtual_list_end\", [])",
			"opts": [
				["args[0..3]", "依次为 id 字符串、总行数 count、行高 row_height（默认 36）、可视高度 height（cui_size，如 260 数字点数）"],
				["返回值 / 配对", "virtual_list_begin 返回 {first, last}；virtual_list_end 关闭列表（也可漏掉由帧末自动闭合）"],
				["行内容高度", "每行内容高度应与 row_height 一致（推荐用固定 height 的 box_begin 包裹），否则固定占位会产生偏移"],
			],
		},
		"list_item": {
			"intro": "list_item(title, opts) 绘制一条可点击的紧凑列表行，支持前导图标或头像（avatar 传姓名显示首字母圆形头像）、主标题下副标题 subtitle、右端弱化尾部文字 trailing 和选中底色 selected。本帧被点击返回 true。",
			"code": "if view.cui_call(\"list_item\", [\"设计文档.pdf\", {\"icon\": \"file\", \"subtitle\": \"2.4 MB · 昨天修改\", \"trailing\": \"PDF\", \"selected\": sel == 0}]):\n    sel = 0\nview.cui_call(\"list_item\", [\"林晓\", {\"avatar\": \"林晓\", \"subtitle\": \"产品设计师\", \"trailing\": \"在线\"}])",
			"opts": [
				["args[0] (title)", "列表项主标题（同时用于生成内部 id，同一父容器内不要重复）"],
				["opts.icon / avatar", "前导图标名（如 file、folder、user）或头像姓名（avatar 非空时替代 icon）"],
				["opts.subtitle / trailing", "第二行副标题（开启后行高 52）与右端对齐的弱化小字"],
				["opts.selected", "选中态高亮背景"],
				["返回值", "bool：本帧是否被点击"],
			],
		},
		"tree": {
			"intro": "tree_begin(label, open_init, opts) 是经典缩进树节点：左侧 chevron、文件夹/文件图标与文字。它在 is_open 为 true 时才打开子容器并返回 true，只有返回 true 时才应在子节点渲染完后调用 tree_end；false 时切勿调用 tree_end。tree_clicked() 紧跟 tree_begin 返回该行是否被点击。",
			"code": "if view.cui_call(\"tree_begin\", [\"src\", true, {}]):\n    # leaf:true 的叶子返回 false，不开子容器，绝不调用 tree_end\n    view.cui_call(\"tree_begin\", [\"main.cpp\", true, {\"leaf\": true}])\n    if view.cui_call(\"tree_begin\", [\"sub\", false, {}]):\n        view.cui_call(\"tree_end\", [])\n    view.cui_call(\"tree_end\", [])",
			"opts": [
				["args[0..2]", "label 显示文字、open_init 初始展开布尔（默认 true）、opts 字典"],
				["opts.icon / leaf / selected", "自定义前导图标（默认按展开状态自动选文件夹/文件图标）；leaf 叶子节点无箭头且 open 不变；selected 高亮"],
				["open 状态存储", "默认 bool_state 键 \"tree_open:\" + label，可用 opts.state_key 覆盖；opts.set_open 可强制改写"],
				["返回值与配对规则", "返回当前 is_open（即子容器是否打开）。仅当返回 true 时调用一次 tree_end；leaf 或未展开返回 false 时不调用 tree_end"],
				["tree_clicked()", "紧跟 tree_begin 调用，返回该节点本帧是否被点击（子节点 tree_begin 会覆盖该标志）"],
			],
		},
		"tree_cell": {
			"intro": "tree_cell(label, depth, has_children, open_init, icon, opts) 在表格或网格单元格内绘制带缩进、折叠箭头和图标的树单元。点击箭头会翻转内部持久 open 并返回 changed。它自身是完整闭合的组件，不需要配对 end；建议放在 table_cell() 或 data_grid_cell() 之后使用。",
			"code": "view.cui_call(\"table_row\", [false])\nview.cui_call(\"table_cell\", [])\nvar r = view.cui_call(\"tree_cell\", [\"src\", 0, true, true, \"folder\", {\"state_key\": \"tc_src\"}])\nview.cui_call(\"table_cell_text\", [\"—\"])\nvar is_open = bool(view.get_ui_state(\"tc_src\", true))",
			"opts": [
				["args[0..4]", "label 文本、depth 缩进层级（每级 18 点）、has_children 是否显示 chevron、open_init 初始展开 bool、icon 图标名（空串为无图标）"],
				["opts.state_key / set_open", "open 持久化键（默认 \"tree_cell:\" + label）与一次性强制 open 值"],
				["返回值", "Dictionary：{changed: 本帧点击箭头是否翻转, open: 当前 open 值}；也可以用 get_ui_state(state_key, 初值) 读取"],
			],
		},
		"tree_table": {
			"intro": "tree_table_begin 在数据网格上构建多列树表，节点由索引互连（parent / first_child / next_sibling / flags），C++ 内部为每个表格 id 持久保存节点数组，因此展开 CUI_TREE_OPEN 与选中 CUI_TREE_SELECTED 标志跨帧保留。循环调用 tree_table_row 直到返回 -1，每行首格用 tree_table_name，其余列用 data_grid_cell_text。支持键盘展开/导航、拖放（draggable）并可通过 tree_table_menu_begin 提供右键菜单。",
			"code": "var nodes = [{\"parent\": -1, \"first_child\": 1, \"next_sibling\": -1, \"open\": true},\n             {\"parent\": 0, \"first_child\": -1, \"next_sibling\": -1}]\nview.cui_call(\"tree_table_begin\", [\"files_tt\", cols, nodes, {\"width\": 580, \"height\": 240, \"guides\": true}])\nvar n = view.cui_call(\"tree_table_row\", [])\nwhile int(n) >= 0:\n    view.cui_call(\"tree_table_name\", [names[int(n)], icons[int(n)]])\n    view.cui_call(\"data_grid_cell_text\", [\"1 KB\"])\n    n = view.cui_call(\"tree_table_row\", [])\nvar ev = view.cui_call(\"tree_table_end\", [])",
			"opts": [
				["args", "[id, columns(同 data_grid 的 grid_column), nodes数组, opts]；node 字段 parent/first_child/next_sibling/flags 或便捷布尔 open/selected/has_children/loading"],
				["opts.width / height / row_height", "树表宽高与行高（行高默认 32）"],
				["opts.root", "顶层兄弟链表头节点索引（默认 0）；opts.set_root 可修改内部持久 root"],
				["opts.guides / draggable", "guides 绘制缩进层级细竖线；draggable 允许拖拽行并在 end 返回 dropped/drop_target/drop_where"],
				["opts.sort / cursor", "sort 启用表头排序状态；cursor 为键盘焦点节点索引"],
				["CUI_TREE_* 常量", "HAS_CHILDREN=1(1<<0)、OPEN=2(1<<1)、SELECTED=4(1<<2)、LOADING=8(1<<3)；LAZY 加载可在 ev.load 非空时读取这些节点并补上子节点（节点数组大小变化或 reset_nodes:true 会重新导入传入数组）"],
				["tree_table_row / depth / name", "tree_table_row 返回下一个可视行对应的节点索引或 -1；tree_table_name(label, icon) 渲染首格（内部已含 cell）；tree_table_depth() 返回当前行深度（顶层 0）"],
				["tree_table_end 返回值", "Dictionary：activated、expanded、collapsed、load/load_count(Array/int)、selection_changed、sort_changed、dropped/drop_count(Array/int)、drop_target、drop_where，以及附加 root、cursor、sort"],
			],
		},
		"tree_table_menu": {
			"intro": "tree_table_menu_begin(id, ...) 必须在对应 tree_table_end 之后每帧调用。返回 true 时右键菜单弹出层已经打开，在内部放置菜单项按钮，最后调用 tree_table_menu_end。被右键节点索引存放在 int_state 键 id+\":menu_node\"，用 view.get_ui_state 读取。",
			"code": "view.cui_call(\"tree_table_begin\", [\"menu_tt\", cols, nodes, {\"width\": 580, \"height\": 220}])\n# ... 行与单元格循环 ...\nview.cui_call(\"tree_table_end\", [])\nif view.cui_call(\"tree_table_menu_begin\", [\"menu_tt\"]):\n    var node = int(view.get_ui_state(\"menu_tt:menu_node\", -1))\n    if view.button(\"重命名###tt_rename\", {\"variant\": \"ghost\"}):\n        print(\"重命名节点 \", node)\n    view.cui_call(\"tree_table_menu_end\", [])",
			"opts": [
				["args[0] (id)", "必须与前面 tree_table_begin 的表格 id 完全一致"],
				["菜单目标读取", "节点索引存于 istate 键 \"<id>:menu_node\"，通过 view.get_ui_state(\"<id>:menu_node\", -1) 获取"],
				["配对规则", "仅当 begin 返回 true 时调用 tree_table_menu_end；返回 false 时未打开容器，不能调用 end"],
			],
		},
		"tree_move": {
			"intro": "tree_move 把若干节点连同各自子树移动到 target 之前、内部（最后一个子节点）或之后，保持传入顺序并重链接 parent/first_child/next_sibling。纯函数模式传节点 Dictionary 数组，返回新顶层头节点 root 与新节点数组。还支持首参传 tree_table id 字符串的持久模式，直接改写该树表的内部节点（适合处理拖拽 drop 事件）。",
			"code": "# 纯数组模式：把索引 [1, 2] 移到节点 3 之前（where: \"before\" / \"inside\" / \"after\" 或 0/1/2）\nvar r = view.cui_call(\"tree_move\", [nodes, root_idx, [1, 2], 3, \"before\"])\nnodes = r[\"nodes\"]\nroot_idx = int(r[\"root\"])\n# 持久模式（配合 tree_table 拖拽事件）：\n# view.cui_call(\"tree_move\", [\"my_tt_id\", root_idx, ev[\"dropped\"], ev[\"drop_target\"], ev[\"drop_where\"]])",
			"opts": [
				["args 位置参数", "[nodes数组 或 树表id字符串, root, move索引数组, target目标节点, where位置]"],
				["where", "0 / \"before\"（在 target 前）、1 / \"inside\"（成为 target 最后一个子节点，默认）、2 / \"after\"（在 target 后）"],
				["返回值", "Dictionary：{root: 新顶层首节点索引, nodes: 移动后的节点 Dictionary 数组}；持久模式同时更新树表内部 holder 的 root 与节点"],
				["安全约束", "target 属于被移动节点或其子树内、move 含重复/越界索引或 target 越界时不做任何移动，原样返回"],
			],
		},
		"tree_sort": {
			"intro": "tree_sort 对树的每一个兄弟链表做稳定归并排序并重链接 next_sibling。由于 C 回调无法直接绑定 GDScript Callable，本封装采用静态比较器：可传与节点索引对应的数字 key 数组、字符串 key 数组，或 \"index\" / \"flags\" 模式，并可指定升降序。",
			"code": "# 按每个节点索引对应的名称字符串排序（keys[0] 对应节点 0）\nvar r = view.cui_call(\"tree_sort\", [nodes, root_idx, keys_array, false])\nnodes = r[\"nodes\"]\nroot_idx = int(r[\"root\"])\n# 内置模式：\"index\" 按节点下标、\"flags\" 按标志位；也可用树表 id 字符串直接排内部节点",
			"opts": [
				["args[0..3]", "[nodes数组或树表id, root顶层头索引, keys或模式, descending布尔]；root 传 null/省略时持久模式用内部 root"],
				["keys_or_mode (arg2)", "数字数组（按数值比较）、字符串数组（按字典序比较）、\"index\"（默认按索引）或 \"flags\"（按 flags 整数）"],
				["descending (arg3)", "true 降序，false 升序（默认 false）；同值保持原相对顺序（稳定排序）"],
				["返回值", "Dictionary：{root: 新顶层首节点索引, nodes: 排序后的节点 Dictionary 数组}"],
			],
		},
		"kanban": {
			"intro": "kanban 看板由列（column）和可拖拽卡片（card）组成。C 端只报告拖拽落点，不直接改你的数据结构：kanban_end 返回 dropped 为 true 时按 card/from_column/to_column/to_index 把卡片移入自己的数组即可。kanban_column_begin 的 bool 返回值是右上角 \"+\" 按钮是否被点击（列容器本身始终打开，必须配 column_end）；kanban_card_begin 返回值是卡片是否被点击（同样始终配 card_end）。",
			"code": "view.cui_call(\"kanban_begin\", [\"board\"])\nfor c in range(cols.size()):\n    var add = view.cui_call(\"kanban_column_begin\", [cols[c][\"title\"], cols[c][\"cards\"].size(), {\"width\": 220}])\n    if add:\n        add_new_card(c)\n    for card in cols[c][\"cards\"]:\n        if view.cui_call(\"kanban_card_begin\", [card[\"id\"]]):\n            print(\"点击卡片 \", card[\"id\"])\n        view.label(card[\"title\"])\n        view.cui_call(\"kanban_card_end\", [])\n    view.cui_call(\"kanban_column_end\", [])\nvar ev = view.cui_call(\"kanban_end\", [])\nif ev[\"dropped\"]:\n    # 先从 from_column 取出并移除该 card，再 insert 到 to_column 的 to_index 处\n    pass",
			"opts": [
				["kanban_begin(id) / kanban_end", "开始/结束看板；end 返回 {dropped, card, from_column, to_column, to_index}（未拖拽放下时 dropped=false）"],
				["kanban_column_begin(title, card_count, opts)", "opts: dot 圆点颜色（如 \"#f0b44c\" 或 token）、limit WIP 上限（超限计数变红，0 不限）、width 列宽（默认 280）；返回 \"+\" 是否点击"],
				["kanban_card_begin(card_id)", "card_id 为唯一整数卡片 id；返回本帧是否点击（拖拽后松手不算点击）；也支持键盘 Space 拾起、方向键移动、Enter 放下、Esc 取消"],
				["to_index 语义", "目标列中不含被拖拽卡片本身的位置索引；先从原列移除卡片再 insert 到目标列 to_index 即可"],
			],
		},
		"reorder": {
			"intro": "reorder 列表按住任意行拖动即可重排，行在拖动时平滑让位。order 数组保存你的业务条目索引的显示顺序，由 C++ 按 id 持久保存并在 drop 提交时原地改写。reorder_begin 直接返回当前最新 order 数组，GDScript 按位置 pos 调 reorder_item_begin(pos)，行内绘制业务条目 order[pos]。",
			"code": "order = view.cui_call(\"reorder_begin\", [\"my_reorder\", order])\nfor pos in range(order.size()):\n    view.cui_call(\"reorder_item_begin\", [pos])\n    view.label(items[int(order[pos])])\n    view.cui_call(\"reorder_item_end\", [])\nvar changed = view.cui_call(\"reorder_end\", [])",
			"opts": [
				["reorder_begin(id, order_array)", "返回当前（drop 提交后最新）的整数索引顺序 Array；order 持久保存在内部，长度变化时从传入数组重新初始化"],
				["reorder_item_begin(position)", "position 为显示位置 0..count-1（C 内部据此读取 order[position] 作为行 id）"],
				["reorder_end()", "返回 bool：本帧 order 是否因拖拽放下而改变（C 限制最多 256 项）"],
			],
		},
		"carousel": {
			"intro": "carousel 是支持拖拽滑动、触控板横向滚动、左右箭头、底部分页圆点与键盘左右键的轮播组件。在 carousel_begin 与 carousel_end 之间为每一页调用 carousel_slide_begin / carousel_slide_end（每页都构建，内部按偏移排列到裁剪视口）。",
			"code": "view.cui_call(\"carousel_begin\", [\"tour_car\", 4, 0, {\"height\": 200, \"loop\": true}])\nfor k in range(4):\n    view.cui_call(\"carousel_slide_begin\", [])\n    view.heading(\"第 %d 页\" % (k + 1), 2)\n    view.label(\"拖拽或点击两侧箭头切换\")\n    view.cui_call(\"carousel_slide_end\", [])\nview.cui_call(\"carousel_end\", [])",
			"opts": [
				["args", "[id, count 页数, index_init 初始页索引, opts]；当前页索引持久存于 int_state 键 id+\":index\""],
				["opts.height", "轮播视口高度点数（默认 220）"],
				["opts.auto_advance", "自动轮播秒数（0 关闭，悬停时暂停计时）"],
				["opts.gap / no_arrows / no_dots / loop", "页间距（默认 12）、隐藏悬停箭头、隐藏底部圆点、首尾循环"],
				["opts.set_index", "一次性设置当前页索引（例如外部按钮跳转指定页）"],
			],
		},
		"card_stack": {
			"intro": "card_stack 是一摞可交互的卡片堆，最顶卡可按住向左右甩出（或键盘左右方向键），其余卡片按 depth 缩放与下移叠在后面。CUI 在每帧 end 时把顶层卡排到最后绘制。end 返回非 0 表示顶卡甩出方向（-1 左 / +1 右），此时调用者应移除或轮换自己的顶卡数据。",
			"code": "view.cui_call(\"card_stack_begin\", [\"deck\", cards.size(), {\"width\": 320, \"height\": 220, \"visible\": 3}])\nfor depth in range(cards.size()):\n    view.cui_call(\"card_stack_item_begin\", [depth]) # 0 为顶卡\n    view.heading(cards[depth], 3)\n    view.cui_call(\"card_stack_item_end\", [])\nvar dir = view.cui_call(\"card_stack_end\", [])\nif int(dir) != 0:\n    cards.pop_front() # 或轮换到队尾实现循环卡组",
			"opts": [
				["args", "[id, count 卡片数, opts]；构建时按 depth 0..count-1 依次调用 item_begin/end"],
				["opts.width / height / visible", "牌堆宽度（默认软 320）、单卡高度（默认 320）与同时显示的层数（默认 3，超出的自动隐藏且禁用交互）"],
				["card_stack_end 返回值", "int：顶卡离开方向 -1（向左）/ +1（向右）/ 0（本帧无甩出）"],
			],
		},
		"filter_bar": {
			"intro": "filter_bar 渲染一个搜索输入框、若干可点击展开选项多选的筛选胶囊以及 \"+ Filter\" 添加菜单。selected[i] 是第 i 个字段被勾选选项的 uint32 位掩码（最多 32 个选项，每个选项占一位），由 C++ 按 id 持久保存，业务侧按掩码过滤自己的列表。",
			"code": "var fields = [{\"name\": \"状态\", \"icon\": \"circle_check\", \"options\": [\"进行中\", \"已完成\"]},\n              {\"name\": \"负责人\", \"icon\": \"user\", \"options\": [\"小林\", \"Mina\"]}]\nvar r = view.cui_call(\"filter_bar\", [\"task_filter\", fields, [0, 0], \"\"])\nprint(r[\"selected\"], r[\"search\"], r[\"changed\"])",
			"opts": [
				["args", "[id, fields数组, selected初始掩码数组, search初始文本]"],
				["fields[i] 字段", "name 字段名、icon 图标名、options 选项字符串数组（最多 32 项）"],
				["状态持久键", "掩码数组存于内部 holder（键 id+\":filter_sel\"，初始数组长度/字段数变化时重置），搜索文本键为 id+\":filter_search\"（tstate，可用 get_ui_state 读取）"],
				["返回值", "Dictionary：{changed: 本帧筛选或搜索是否变化, selected: 各字段当前 uint32 掩码 int 数组, search: 当前搜索文本}；search 框清空与 Clear all 按钮自动生效"],
			],
		},
		"path_bar": {
			"intro": "path_bar 是文件或场景路径面包屑，中间段在宽度不足时自动折叠进 \"...\" 菜单。点击段返回 clicked 索引（最后一段默认进入文本输入模式）；点击空白处或按 Ctrl+L 切换为路径输入框，Enter 提交 submitted 字符串，Esc 或点击外部取消。设置 menus: true 时配合 path_bar_menu_begin 支持分隔符下拉菜单。",
			"code": "var r = view.cui_call(\"path_bar\", [\"crumb\", [\"Users\", \"dev\", \"Projects\", \"app\"], {\"icon\": \"folder\", \"width\": 560}])\nif int(r[\"clicked\"]) >= 0:\n    print(\"点击第 \", r[\"clicked\"], \" 段\")\nif r[\"submitted\"] != null:\n    print(\"输入提交路径: \", r[\"submitted\"])",
			"opts": [
				["args", "[id, segments字符串数组, opts]"],
				["opts.icon", "首段前的小图标名（如 folder、folder_open）"],
				["opts.text / placeholder", "进入编辑时输入框初始文本（默认用 \"/\" 拼接各段）与占位提示"],
				["opts.size / width", "控件尺寸档位 \"sm\"/\"md\"/\"lg\"（默认 md）与宽度（默认 fill）"],
				["opts.menus / no_edit", "menus: true 在分隔符位置渲染可点击下拉箭头（需配 path_bar_menu_begin）；no_edit 禁用文本编辑模式"],
				["返回值", "Dictionary：{clicked: 点击的非末尾段索引(或 \"...\" 菜单内选中的段索引)，否则 -1, submitted: Enter 提交的路径字符串或 null, editing: 是否正处于文本输入状态}"],
			],
		},
		"path_bar_menu": {
			"intro": "当 path_bar 开启 opts.menus 后，点击段之间的 chevron 会请求显示该分隔符所属前一段的下级目录菜单。在 path_bar 调用之后每帧调用 path_bar_menu_begin(id)，返回 true 时填充菜单项并在末尾调用 path_bar_menu_end。前一段的段索引存放在 id+\":menu_segment\"。",
			"code": "var r = view.cui_call(\"path_bar\", [\"crumb_m\", segs, {\"menus\": true, \"width\": 560}])\nif view.cui_call(\"path_bar_menu_begin\", [\"crumb_m\"]):\n    var seg = int(view.get_ui_state(\"crumb_m:menu_segment\", 0))\n    if view.button(\"下级目录 A###pbm_0\", {\"variant\": \"ghost\"}):\n        # 跳转到 segs[0..seg] 再追加所选子目录\n        pass\n    view.cui_call(\"path_bar_menu_end\", [])",
			"opts": [
				["args[0] (id)", "必须与前面 path_bar 的 id 相同（C 内部通过 id 找到 path_bar 状态）"],
				["分隔符索引读取", "键 id+\":menu_segment\"（通过 view.get_ui_state 读取），含义是菜单列出的是第 segment 段的子项"],
				["path_bar_menu_end", "仅在 path_bar_menu_begin 返回 true 时调用"],
			],
		},
		"file_browser": {
			"intro": "file_browser 是完整的内嵌本地文件浏览器：后退/前进/向上工具栏、可输入的 path_bar、位置侧边栏、按名称/修改日期/大小排序的文件列表（只构建可视行），双击或 Enter 进入文件夹或选中文件。path 由 C++ tstate 缓冲持久保存并随导航自动更新。",
			"code": "var r = view.cui_call(\"file_browser\", [\"fb_main\", \".\", {\"width\": 600, \"height\": 320}])\nif r[\"picked\"] != null:\n    print(\"双击选定文件: \", r[\"picked\"])\nview.label(\"当前目录: \" + str(r[\"path\"]))",
			"opts": [
				["args", "[id, initial_path 初始目录字符串(默认 \".\"), opts]"],
				["路径状态与容量", "path 缓冲 tstate 键为 id+\":path\"（cap 由 opts.path_cap 指定，默认 1024）；opts.set_path 可主动跳转目录"],
				["opts.width / height", "浏览器宽高（默认宽 fill、高 380）"],
				["opts.filter / folders_only / hidden", "文件名匹配模式如 \"*.png;*.jpg\"、仅显示文件夹、显示隐藏文件"],
				["opts.no_places / places / max_entries", "隐藏左侧位置栏；自定义 places 路径数组；最大条目数（默认 20000）"],
				["返回值", "Dictionary：{path: 当前目录路径字符串, picked: 双击/Enter选中的文件完整路径或 null, selected: 当前选中项完整路径或 null, navigated: 本帧目录是否变化, error: 目录读取失败}；C 结果中的 picked/selected 指针已立即复制为 GDScript String"],
			],
		},
		"file_picker": {
			"intro": "file_picker 是 CUI 画布内绘制的打开/另存/选目录模态对话框（非操作系统原生对话框）。open 指针由 C++ bstate 持久维护：确认选择或取消/Esc 时 *open 自动变为 false，仅在确认的那一帧返回 confirmed=true 并把所选完整路径写入 out 缓冲。",
			"code": "# 按钮点击帧传 opts[\"set_open\"] = true 打开对话框\nvar opts = {\"title\": \"选择图片\", \"filter\": \"*.png;*.jpg\", \"filter_label\": \"Images\"}\nif view.button(\"打开文件选择…###fp_btn\"):\n    opts[\"set_open\"] = true\nvar r = view.cui_call(\"file_picker\", [\"my_picker\", false, \"\", opts])\nif bool(r[\"confirmed\"]):\n    print(\"已选路径: \", r[\"path\"])",
			"opts": [
				["args", "[id, open_init 初始打开布尔, out_init 结果路径初始文本, opts]"],
				["opts.set_open", "传 {\"set_open\": true} 的一帧强制把对话框 open 状态置 true（不传的帧保持 CUI 自己维护的开闭状态）"],
				["opts.title / save / folders", "对话框标题；save: true 显示文件名输入框与 Save 按钮；folders: true 仅选择目录"],
				["opts.start / name", "初始打开的目录与 save 模式初始文件名"],
				["opts.filter / filter_label", "文件过滤模式（如 \"*.png;*.jpg\"）与底部过滤说明文字"],
				["状态键与返回值", "open 键 id+\":picker_open\"，out 缓冲键 id+\":picker_out\"（cap 由 opts.out_cap 指定，默认 1024）；返回 {confirmed/changed: 确认选择的那一帧为 true, open: 当前开关, path: 最新输出路径文本}"],
			],
		},
		"fs_list": {
			"intro": "fs_list 是对 CUI 本地目录列举函数 cui_fs_list 的直接工具封装，读取指定目录（不含 . 和 ..），返回条目名称、是否目录、字节大小和 Unix 修改时间。C 结构体中的 name 指针指向临时缓冲区，封装内已立即转成 GDScript String，返回数据可安全跨帧保存。",
			"code": "var r = view.cui_call(\"fs_list\", [\".\", 512, false, 65536])\n# r.count >= 0 表示成功（-1 表示目录不存在或不可读）；r.entries 为条目数组\nfor e in r[\"entries\"]:\n    print(e[\"name\"], \" dir=\", e[\"dir\"], \" size=\", e[\"size\"])",
			"opts": [
				["args", "[path 目录路径, cap 最大读取条数(默认512), hidden 是否含隐藏文件(默认false), names_cap 名称缓冲字节数(默认65536)]；C 的 user/out/names 指针由封装内部管理"],
				["返回值", "Dictionary：{count: 读取条数（失败为 -1）, entries: Array of {name: String, dir: bool, size: int, modified: int}}"],
				["频率建议", "磁盘读取有 IO 成本，建议在路径变化或点击刷新按钮时调用并缓存结果，而非每帧无条件列举"],
			],
		},
		"treemap": {
			"intro": "treemap 按各项 value 占总量的比例计算嵌套面积并绘制矩形树图，色块从大到小排列，悬停显示数值与占比提示，点击色块可选中/取消选中（再次点击同一色块清除）。颜色缺省使用主题系列色板，也可逐项指定 color。",
			"code": "var items = [{\"label\": \"引擎核心\", \"value\": 42}, {\"label\": \"渲染器\", \"value\": 28}, {\"label\": \"编辑器\", \"value\": 18}]\nvar r = view.cui_call(\"treemap\", [\"disk_tm\", items, {\"width\": 560, \"height\": 260, \"format\": \"%.0f GB\", \"selectable\": true}])\nprint(\"本帧点击色块: \", r[\"clicked\"], \" 当前选中: \", r[\"selected\"])",
			"opts": [
				["args", "[id, items数组, opts]；items 元素字段 label 标签、value 数值大小、color 可选颜色（\"#rrggbb\"、Color 或主题 token）"],
				["opts.width / height / format", "宽度（默认 fill）、高度点数（默认 300）与数值 printf 格式（如 \"%.0f GB\"，默认紧凑数值）"],
				["opts.selectable / selected", "selectable: true 或传 selected 初始索引时启用点选持久状态（键 id+\":tm_selected\"，默认 -1）；opts.set_selected 可外部改写"],
				["返回值", "Dictionary：{clicked: 本帧鼠标按下的色块原始索引(未点在色块上或无点击为 -1), selected: 当前选中的原始索引(未启用选择或无选中为 -1)}。注意面积布局内部按 value 从大到小排列，但返回的是传入 items 的原始下标"],
			],
		},
	}


func _render_tree_node(view, label: String, open_def: bool, opts: Dictionary, kids: Array) -> void:
	var is_open = view.cui_call("tree_begin", [label, open_def, opts])
	if view.cui_call("tree_clicked", []):
		demo_tree_selected = label
	if bool(is_open):
		for k in kids:
			var kd: Dictionary = k
			_render_tree_node(view, str(kd["label"]), bool(kd.get("open", true)), kd.get("opts", {}), kd.get("kids", []))
		view.cui_call("tree_end", [])


func preview(page_id: String, view) -> void:
	match page_id:
		"table":
			var cols = [
				{"title": "成员", "width": 140},
				{"title": "角色", "width": 130},
				{"title": "状态", "width": 120},
				{"title": "响应耗时", "width": 120, "align": "right"},
			]
			var data = [
				["林晓", "产品负责人", "在线", 12.4],
				["Mina Chen", "前端工程师", "在线", 8.9],
				["周杰", "后端工程师", "会议中", 24.1],
				["Alex Wu", "测试工程师", "离线", 31.5],
				["陈默", "交互设计师", "在线", 10.2],
			]
			view.cui_call("table_begin", ["demo_dtt_table_main", cols, {"striped": true, "compact": true, "selectable": true}])
			for r in range(data.size()):
				if view.cui_call("table_row", [r == tb_selected]):
					tb_selected = r
				view.cui_call("table_cell_text", [str(data[r][0])])
				view.cui_call("table_cell_text", [str(data[r][1])])
				view.cui_call("table_cell_text", [str(data[r][2])])
				view.cui_call("table_cell_textf", ["%.1f ms" % data[r][3]])
			view.cui_call("table_end", [])
			view.secondary("点击任意行切换选中态 · 当前选中行索引：%d（右列为 table_cell_textf 格式化文本）" % tb_selected)

		"table_sort":
			var base_rows = [
				["Alpha 构建", 96, 128],
				["Beta 构建", 82, 256],
				["Gamma 构建", 99, 64],
				["Delta 构建", 71, 512],
				["Sigma 构建", 88, 192],
				["Omega 构建", 64, 1024],
				["Kappa 构建", 91, 384],
				["Theta 构建", 77, 768],
				["Zeta 构建", 85, 96],
				["Eta 构建", 93, 48],
				["Iota 构建", 69, 640],
				["Rho 构建", 80, 320],
			]
			view.row_begin({"width": "fill", "gap": 8, "align": "center"})
			if view.button("滚动定位到第 10 行###dtt_ts_reveal", {"size": "sm", "variant": "outline"}):
				ts_reveal = 9
			if view.button("取消排序###dtt_ts_clear", {"size": "sm", "variant": "ghost"}):
				ts_sort_col = -1
			view.row_end()
			var rows_sorted = base_rows.duplicate(true)
			if ts_sort_col >= 0:
				rows_sorted.sort_custom(func(a, b):
					var va = float(a[ts_sort_col])
					var vb = float(b[ts_sort_col])
					if ts_sort_desc:
						return va > vb
					return va < vb
				)
			var cols = [
				{"title": "构建名称", "width": 200, "sortable": true},
				{"title": "得分", "width": 140, "align": "right", "sortable": true, "descending_first": true},
				{"title": "产物大小 (KB)", "width": 170, "align": "right", "sortable": true, "descending_first": true},
			]
			view.cui_call("table_begin", ["demo_dtt_table_sort", cols, {
				"height": 210, "striped": true, "selectable": true,
				"sort": {"column": ts_sort_col, "descending": ts_sort_desc, "clearable": true},
			}])
			if ts_reveal >= 0:
				view.cui_call("table_reveal_row", [ts_reveal])
				ts_reveal = -1
			for r in range(rows_sorted.size()):
				if view.cui_call("table_row", [r == ts_sel]):
					ts_sel = r
				view.cui_call("table_cell_text", [str(rows_sorted[r][0])])
				view.cui_call("table_cell_text", [str(rows_sorted[r][1])])
				view.cui_call("table_cell_text", [str(rows_sorted[r][2])])
			var ts_end = view.cui_call("table_end", [])
			if not ts_end.is_empty():
				ts_sort_col = int(ts_end["column"])
				ts_sort_desc = bool(ts_end["descending"])
			view.secondary("点击列头循环 升/降/取消 排序 · 当前排序列 %d，降序 %s，选中行 %d" % [ts_sort_col, str(ts_sort_desc), ts_sel])

		"table_group_row":
			var gcols = [
				{"title": "区域 / 节点", "width": 240},
				{"title": "实例数", "width": 140, "align": "right"},
				{"title": "平均负载", "width": 160, "align": "right"},
			]
			view.cui_call("table_begin", ["demo_dtt_table_grp", gcols, {"striped": true, "selectable": true}])
			var ga = view.cui_call("table_group_row", [true, {"id": "demo_dtt_east"}])
			view.cui_call("table_cell_text", ["华东大区（点击箭头或本行折叠）"])
			view.cui_call("table_cell_text", ["12"])
			view.cui_call("table_cell_text", ["42%"])
			if bool(ga["open"]):
				for n in ["上海-01", "上海-02", "杭州-01"]:
					view.cui_call("table_row", [false])
					view.cui_call("table_cell_text", [n])
					view.cui_call("table_cell_text", ["4"])
					view.cui_call("table_cell_text", ["38%"])
			var gb = view.cui_call("table_group_row", [false, {"id": "demo_dtt_west"}])
			view.cui_call("table_cell_text", ["西部大区（默认收起）"])
			view.cui_call("table_cell_text", ["8"])
			view.cui_call("table_cell_text", ["27%"])
			if bool(gb["open"]):
				for n in ["成都-01", "西安-02"]:
					view.cui_call("table_row", [false])
					view.cui_call("table_cell_text", [n])
					view.cui_call("table_cell_text", ["4"])
					view.cui_call("table_cell_text", ["25%"])
			view.cui_call("table_end", [])
			view.secondary("华东组 changed=%s · 西部组 changed=%s（open 由 bstate 跨帧持久保存）" % [str(ga["changed"]), str(gb["changed"])])

		"table_cell_custom":
			var ccols = [
				{"title": "服务", "width": 130},
				{"title": "可用性", "width": 170},
				{"title": "状态", "width": 120},
				{"title": "操作", "width": 140},
			]
			var sdata = [
				["网关服务", 0.99, "运行中", "success", "success"],
				["鉴权中心", 0.86, "高负载", "warning", "warning"],
				["搜索集群", 0.62, "告警", "danger", "danger"],
			]
			view.cui_call("table_begin", ["demo_dtt_table_cc", ccols, {}])
			for r in range(sdata.size()):
				view.cui_call("table_row", [false])
				view.cui_call("table_cell_text", [str(sdata[r][0])])
				view.cui_call("table_cell", [])
				view.progress(sdata[r][1], {"width": 140, "height": 6.0})
				view.cui_call("table_cell", [])
				view.badge(sdata[r][2], {"tone": sdata[r][3], "dot": true, "size": "sm"})
				view.cui_call("table_cell", [])
				if view.button("重启###dtt_cc_restart_%d" % r, {"size": "sm", "variant": "outline"}):
					tb_selected = r
			view.cui_call("table_end", [])
			view.secondary("每行第二至第四列均由 table_cell 开启后放入原生组件（最近点击重启第 %d 行）" % tb_selected)

		"data_grid":
			var gcols = [
				{"title": "姓名", "width": 150, "sortable": true},
				{"title": "部门", "width": 120},
				{"title": "绩效分", "width": 100, "align": "right", "sortable": true, "descending_first": true},
				{"title": "邮箱备注（窄屏 priority 隐藏）", "width": 190, "priority": 1},
			]
			var names = ["林晓", "Mina Chen", "周杰", "Alex Wu", "陈默", "Sara Li", "赵一鸣", "王可"]
			var depts = ["产品", "研发", "设计", "测试"]
			var g = view.cui_call("data_grid_begin", ["demo_dtt_dg_main", gcols, 5000, {
				"width": 600, "height": 250, "row_height": 36, "striped": true, "selected": true,
				"sort": {"column": -1, "clearable": true},
			}])
			for r in range(int(g["first"]), int(g["last"])):
				view.cui_call("data_grid_row", [r])
				view.cui_call("data_grid_cell_text", ["%s #%d" % [names[r % names.size()], r]])
				view.cui_call("data_grid_cell_text", [str(depts[r % depts.size()])])
				view.cui_call("data_grid_cell_text", [str(60 + (r * 7) % 40)])
				view.cui_call("data_grid_cell_text", ["user%d@example.com" % r])
			var gend = view.cui_call("data_grid_end", [])
			var sel_arr = gend.get("selected", [])
			var n_sel = 0
			if sel_arr is Array:
				for v in sel_arr:
					if bool(v):
						n_sel += 1
			view.secondary("总 5,000 行仅构建可视 [%d, %d) 行 · 勾选 %d 行 · 键盘游标行 %d（支持列宽拖拽与复选框）" % [int(g["first"]), int(g["last"]), n_sel, int(gend.get("cursor", -1))])

		"data_grid_cell_custom":
			var ccols = [
				{"title": "任务", "width": 220},
				{"title": "进度", "width": 160},
				{"title": "负责人与操作", "width": 200},
			]
			var tags = ["紧急修复", "功能迭代", "性能优化", "文档补全"]
			var tones = ["danger", "accent", "success", "info"]
			var g = view.cui_call("data_grid_begin", ["demo_dtt_dg_custom", ccols, 200, {
				"width": 600, "height": 250, "row_height": 40, "striped": true,
			}])
			for r in range(int(g["first"]), int(g["last"])):
				view.cui_call("data_grid_row", [r])
				view.cui_call("data_grid_cell", [])
				view.badge(tags[r % 4], {"tone": tones[r % 4], "size": "sm"})
				view.label("事项 %d" % (r + 1))
				view.cui_call("data_grid_cell", [])
				view.progress(float((r * 17) % 100) / 100.0, {"width": 130})
				view.cui_call("data_grid_cell", [])
				view.label("成员%d" % (r % 6))
				if view.button("查看###dtt_dgc_%d" % r, {"size": "sm", "variant": "ghost"}):
					li_selected = r
			view.cui_call("data_grid_end", [])
			view.secondary("每行第 1、3 格由 data_grid_cell 开启后放入徽章+文本、头像文本+按钮组合（最近查看 #%d）" % li_selected)

		"data_grid_cell_edit":
			var ecols = [
				{"title": "只读编号", "width": 130},
				{"title": "任务名称（独立可编辑格）", "width": 250},
				{"title": "前缀徽章 + 内嵌编辑", "width": 200},
			]
			var e_init_names = ["重构列宽拖拽", "补充单元格提交测试", "整理键盘游标逻辑", "优化行绘制批处理", "编写使用文档", "修复窄屏列隐藏", "增加排序箭头提示", "核对主题色对比度", "压缩首帧布局耗时", "整理示例代码"]
			var g = view.cui_call("data_grid_begin", ["demo_dtt_dg_edit", ecols, 10, {
				"width": 600, "height": 240, "row_height": 38, "striped": true,
			}])
			var last_text = ""
			for r in range(int(g["first"]), int(g["last"])):
				view.cui_call("data_grid_row", [r])
				view.cui_call("data_grid_cell_text", ["TASK-%03d" % (r + 1)])
				var e1 = view.cui_call("data_grid_cell_edit", ["demo_dtt_dg_cell_name_%d" % r, {"text": e_init_names[r % e_init_names.size()], "cap": 256}])
				view.cui_call("data_grid_cell", [])
				view.badge("编", {"size": "sm", "tone": "accent"})
				var e2 = view.cui_call("data_grid_edit", ["demo_dtt_dg_inline_role_%d" % r, {"text": "高优先级备注 %d" % (r + 1), "cap": 256}])
				if bool(e1["committed"]):
					last_text = "第 %d 行名称已提交：%s" % [r, str(e1["text"])]
				if bool(e2["committed"]):
					last_text = "第 %d 行备注已提交：%s" % [r, str(e2["text"])]
			view.cui_call("data_grid_end", [])
			view.secondary("双击单元格或选中行按 Enter 编辑；Enter 提交，Esc 取消。" + (last_text if last_text != "" else "（编辑提交后此处显示最新内容）"))

		"virtual_list":
			var vl = view.cui_call("virtual_list_begin", ["demo_dtt_vlist", 100000, 36.0, 240])
			for i in range(int(vl["first"]), int(vl["last"])):
				view.box_begin({"dir": "row", "height": 36, "width": "fill", "align": "center", "pad_x": 12, "gap": 12, "bg": "surface_muted" if (i % 2 == 0) else "surface"})
				view.code("#%06d" % i)
				view.label("虚拟列表中的第 %d 项数据" % (i + 1))
				view.spacer()
				view.muted("行高固定 36px")
				view.box_end()
			view.cui_call("virtual_list_end", [])
			view.secondary("总计 100,000 行，当前帧只构建 [%d, %d) 共 %d 行" % [int(vl["first"]), int(vl["last"]), int(vl["last"]) - int(vl["first"])])

		"list_item":
			var items_data = [
				{"title": "交互设计规范 v3.2", "opts": {"icon": "file", "subtitle": "PDF 文档 · 4.8 MB", "trailing": "昨天"}},
				{"title": "林晓（产品组）", "opts": {"avatar": "林晓", "subtitle": "正在评审季度路线图", "trailing": "2 分钟前"}},
				{"title": "渲染性能优化专项", "opts": {"icon": "star", "subtitle": "包含 14 个子任务", "trailing": "12"}},
				{"title": "归档的旧需求池", "opts": {"icon": "folder", "subtitle": "已归档 · 只读", "trailing": "128 项"}},
				{"title": "系统通知渠道", "opts": {"icon": "settings", "subtitle": "邮件、Webhook 与桌面推送", "trailing": "配置"}},
			]
			for i in range(items_data.size()):
				var o: Dictionary = items_data[i]["opts"].duplicate()
				o["selected"] = i == li_selected
				if view.cui_call("list_item", [items_data[i]["title"], o]):
					li_selected = i
			view.secondary("点击列表行更新外部选中索引 · 当前选中第 %d 项（selected 背景由 CUI 绘制）" % li_selected)

		"tree":
			var root_kids = [
				{"label": "components", "open": true, "opts": {"icon": "folder"}, "kids": [
					{"label": "button.cpp", "opts": {"leaf": true}, "kids": []},
					{"label": "data_grid.cpp", "opts": {"leaf": true}, "kids": []},
					{"label": "table.cpp", "opts": {"leaf": true}, "kids": []},
				]},
				{"label": "assets", "open": false, "opts": {}, "kids": [
					{"label": "logo.svg", "opts": {"leaf": true}, "kids": []},
				]},
			]
			var root_opts = {"selected": demo_tree_selected == "src"}
			_render_tree_node(view, "src", true, root_opts, root_kids)
			var other_kids = [
				{"label": "cui.h", "opts": {"leaf": true}, "kids": []},
				{"label": "cui.c", "opts": {"leaf": true}, "kids": []},
			]
			_render_tree_node(view, "third_party/cui", false, {"selected": demo_tree_selected == "third_party/cui"}, other_kids)
			view.secondary("点击任意行选中（tree_clicked），点击文件夹行或 chevron 展开/收起 · 当前选中：%s" % demo_tree_selected)

		"tree_cell":
			var tccols = [{"title": "目录 / 文件", "width": 300}, {"title": "大小", "width": 120, "align": "right"}, {"title": "说明", "width": 140}]
			var trows = [
				{"label": "src", "depth": 0, "hc": true, "icon": "folder", "key": "demo_dtt_tc_src", "size": "—", "desc": "源码目录", "children": [
					{"label": "core", "depth": 1, "hc": true, "icon": "folder", "key": "demo_dtt_tc_core", "size": "—", "desc": "核心模块", "children": [
						{"label": "layout.cpp", "depth": 2, "hc": false, "icon": "file", "key": "demo_dtt_tc_layout", "size": "88 KB", "desc": "布局实现"},
					]},
					{"label": "widgets", "depth": 1, "hc": true, "icon": "folder", "key": "demo_dtt_tc_widgets", "size": "—", "desc": "控件模块"},
				]},
				{"label": "README.md", "depth": 0, "hc": false, "icon": "file", "key": "demo_dtt_tc_readme", "size": "6 KB", "desc": "项目说明"},
			]
			view.cui_call("table_begin", ["demo_dtt_tree_cell_tbl", tccols, {"striped": true, "compact": true}])
			_draw_tc_rows(view, trows)
			view.cui_call("table_end", [])
			view.secondary("点击单元格内 chevron 翻转 tree_cell 的 open；子行根据 view.get_ui_state(state_key) 决定是否绘制")

		"tree_table":
			var tt_id = "demo_dtt_tt_main"
			view.cui_call("tree_table_begin", [tt_id, TREE_COLS, _tt_demo_nodes(), {"width": 600, "height": 250, "guides": true, "draggable": true}])
			var n = view.cui_call("tree_table_row", [])
			var shown_depth = 0
			while int(n) >= 0:
				var ni = int(n)
				shown_depth = int(view.cui_call("tree_table_depth", []))
				view.cui_call("tree_table_name", [TT_NAMES[ni], TT_ICONS[ni]])
				view.cui_call("data_grid_cell_text", [TT_SIZES[ni]])
				view.cui_call("data_grid_cell_text", [TT_TYPES[ni]])
				view.cui_call("data_grid_cell_text", [TT_DATES[ni]])
				n = view.cui_call("tree_table_row", [])
			var ev = view.cui_call("tree_table_end", [])
			if int(ev.get("drop_count", 0)) > 0 and int(ev["drop_target"]) >= 0:
				view.cui_call("tree_move", [tt_id, int(ev.get("root", 0)), ev["dropped"], int(ev["drop_target"]), int(ev["drop_where"])])
				tt_event_msg = "拖拽移动了 %d 个节点到目标节点 %d 的 %d 位置类型" % [int(ev["drop_count"]), int(ev["drop_target"]), int(ev["drop_where"])]
			elif int(ev["activated"]) >= 0:
				tt_event_msg = "激活（双击/Enter）了节点：%s" % TT_NAMES[int(ev["activated"])]
			elif int(ev["expanded"]) >= 0:
				tt_event_msg = "展开了节点：%s" % TT_NAMES[int(ev["expanded"])]
			elif int(ev["collapsed"]) >= 0:
				tt_event_msg = "折叠了节点：%s" % TT_NAMES[int(ev["collapsed"])]
			view.secondary(tt_event_msg + "（最后渲染深度 depth=%d）" % shown_depth)

		"tree_table_menu":
			var tid = "demo_dtt_ttm"
			view.cui_call("tree_table_begin", [tid, TREE_COLS, _tt_demo_nodes(), {"width": 600, "height": 230, "guides": true}])
			var n = view.cui_call("tree_table_row", [])
			while int(n) >= 0:
				var ni = int(n)
				view.cui_call("tree_table_name", [TT_NAMES[ni], TT_ICONS[ni]])
				view.cui_call("data_grid_cell_text", [TT_SIZES[ni]])
				view.cui_call("data_grid_cell_text", [TT_TYPES[ni]])
				view.cui_call("data_grid_cell_text", [TT_DATES[ni]])
				n = view.cui_call("tree_table_row", [])
			view.cui_call("tree_table_end", [])
			if view.cui_call("tree_table_menu_begin", [tid]):
				var node_idx = int(view.get_ui_state(tid + ":menu_node", -1))
				view.label("节点：%s (#%d)" % [TT_NAMES[node_idx] if node_idx >= 0 and node_idx < TT_NAMES.size() else "?", node_idx])
				if view.button("标记为选中项###dtt_ttm_sel", {"variant": "ghost", "width": "fill"}):
					ttm_action = "菜单执行：标记选中节点 #%d" % node_idx
				if view.button("查看节点详情###dtt_ttm_info", {"variant": "ghost", "width": "fill"}):
					ttm_action = "菜单执行：查看 #%d (%s)" % [node_idx, TT_NAMES[node_idx] if node_idx >= 0 and node_idx < TT_NAMES.size() else "?"]
				if view.button("关闭菜单###dtt_ttm_close", {"variant": "ghost", "width": "fill"}):
					ttm_action = "手动点击关闭"
				view.cui_call("tree_table_menu_end", [])
			view.secondary("在上方树表任意行上点击鼠标右键打开菜单 · " + ttm_action)

		"tree_move":
			view.row_begin({"width": "fill", "gap": 8, "wrap": true})
			if view.button("A1、A2 移到 B 前###dtt_tm_b1", {"size": "sm"}):
				var r1 = view.cui_call("tree_move", [tm_nodes, tm_root, [1, 2], 3, "before"])
				tm_nodes = r1["nodes"]
				tm_root = int(r1["root"])
			if view.button("B 移入 A 内部###dtt_tm_b2", {"size": "sm"}):
				var r2 = view.cui_call("tree_move", [tm_nodes, tm_root, [3], 0, "inside"])
				tm_nodes = r2["nodes"]
				tm_root = int(r2["root"])
			if view.button("B1 移到 A1 之后###dtt_tm_b3", {"size": "sm"}):
				var r3 = view.cui_call("tree_move", [tm_nodes, tm_root, [4], 1, "after"])
				tm_nodes = r3["nodes"]
				tm_root = int(r3["root"])
			if view.button("还原初始树###dtt_tm_reset", {"size": "sm", "variant": "outline"}):
				tm_nodes = [
					{"parent": -1, "first_child": 1, "next_sibling": 3, "open": true},
					{"parent": 0, "first_child": -1, "next_sibling": 2},
					{"parent": 0, "first_child": -1, "next_sibling": -1},
					{"parent": -1, "first_child": 4, "next_sibling": -1, "open": true},
					{"parent": 3, "first_child": -1, "next_sibling": 5},
					{"parent": 3, "first_child": -1, "next_sibling": -1},
				]
				tm_root = 0
			view.row_end()
			var lcols = [{"title": "节点", "width": 140}, {"title": "parent", "width": 90, "align": "right"}, {"title": "first_child", "width": 110, "align": "right"}, {"title": "next_sibling", "width": 120, "align": "right"}]
			view.cui_call("table_begin", ["demo_dtt_tree_move_tbl", lcols, {"compact": true, "striped": true}])
			for i in range(tm_nodes.size()):
				var nd: Dictionary = tm_nodes[i]
				view.cui_call("table_row", [false])
				view.cui_call("table_cell_text", ["[%d] %s" % [i, tm_labels[i]]])
				view.cui_call("table_cell_text", [str(nd["parent"])])
				view.cui_call("table_cell_text", [str(nd["first_child"])])
				view.cui_call("table_cell_text", [str(nd["next_sibling"])])
			view.cui_call("table_end", [])
			view.secondary("当前顶层兄弟链头 root = %d（移动按钮实时改写链表指针）" % tm_root)

		"tree_sort":
			view.row_begin({"width": "fill", "gap": 8, "wrap": true})
			if view.button("按名称升序###dtt_ts_a", {"size": "sm"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, ts_fruits, false])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			if view.button("按名称降序###dtt_ts_b", {"size": "sm"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, ts_fruits, true])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			if view.button("按数值 key 排序（奇偶交错值）###dtt_ts_c", {"size": "sm"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, ts_fruit_keys, false])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			if view.button("还原索引顺序###dtt_ts_d", {"size": "sm", "variant": "outline"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, "index", false])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			view.row_end()
			# 沿根节点的 first_child 和 next_sibling 链展示排序结果
			var chain_labels = []
			var nd0: Dictionary = ts_tree_nodes[ts_tree_root]
			var first_child_idx = int(nd0["first_child"])
			var cur = first_child_idx
			var guard = 0
			while cur >= 0 and cur < ts_tree_nodes.size() and guard < ts_tree_nodes.size():
				chain_labels.append(ts_fruits[cur])
				cur = int(Dictionary(ts_tree_nodes[cur])["next_sibling"])
				guard += 1
			for idx in range(chain_labels.size()):
				view.cui_call("list_item", ["%d. %s" % [idx + 1, chain_labels[idx]], {"icon": "chevron_right", "trailing": "兄弟序位 %d" % (idx + 1)}])
			view.secondary("当前根 first_child = %d（稳定归并排序只改变 next_sibling 链接，不搬动数组元素位置）" % first_child_idx)

		"kanban":
			view.cui_call("kanban_begin", ["demo_dtt_kanban"])
			for c in range(kb_cols.size()):
				var col: Dictionary = kb_cols[c]
				var cards: Array = col["cards"]
				var add = view.cui_call("kanban_column_begin", [col["title"], cards.size(), {
					"dot": col["dot"], "limit": int(col["limit"]), "width": 205,
				}])
				if add:
					cards.append({"id": kb_next_id, "title": "新增卡片 #%d" % kb_next_id, "tag": "新建"})
					kb_next_id += 1
				for card in cards:
					var cd: Dictionary = card
					var clicked = view.cui_call("kanban_card_begin", [int(cd["id"])])
					view.label(str(cd["title"]))
					view.badge(str(cd["tag"]), {"tone": "accent", "size": "sm"})
					view.cui_call("kanban_card_end", [])
					if clicked:
						kb_info = "点击了卡片 #%d：%s" % [int(cd["id"]), str(cd["title"])]
				view.cui_call("kanban_column_end", [])
			var kev = view.cui_call("kanban_end", [])
			if bool(kev["dropped"]):
				var cid = int(kev["card"])
				var fc = int(kev["from_column"])
				var tc = int(kev["to_column"])
				if fc >= 0 and fc < kb_cols.size() and tc >= 0 and tc < kb_cols.size():
					var src_cards: Array = kb_cols[fc]["cards"]
					var removed = null
					for idx in range(src_cards.size()):
						if int(Dictionary(src_cards[idx])["id"]) == cid:
							removed = src_cards[idx]
							src_cards.remove_at(idx)
							break
					if removed != null:
						var dst_cards: Array = kb_cols[tc]["cards"]
						var ti = clampi(int(kev["to_index"]), 0, dst_cards.size())
						dst_cards.insert(ti, removed)
						kb_info = "移动卡片 #%d：列 %d → 列 %d 的位置 %d" % [cid, fc, tc, ti]
			view.secondary(kb_info)

		"reorder":
			reorder_order = view.cui_call("reorder_begin", ["demo_dtt_reorder", reorder_order])
			for pos in range(reorder_order.size()):
				var item_idx = int(reorder_order[pos])
				view.cui_call("reorder_item_begin", [pos])
				view.label(str(reorder_items[item_idx]))
				view.muted("条目 ID %d · 当前位置 %d" % [item_idx, pos])
				view.cui_call("reorder_item_end", [])
			var r_changed = view.cui_call("reorder_end", [])
			var seq = PackedStringArray()
			for v in reorder_order:
				seq.append(str(int(v)))
			view.secondary("当前显示顺序的条目索引：[" + ", ".join(seq) + "]" + (" · 本帧刚完成重排！" if bool(r_changed) else " · 按住任意行上下拖动试试"))

		"carousel":
			var slide_info = [
				["数据表格与树表", "支持排序、行选择、自定义单元格与拖拽树节点"],
				["高性能虚拟化", "十万行数据网格与百万行虚拟列表只构建可视窗口"],
				["看板与卡片堆", "手势拖拽跨列移动、平滑让位与弹性吸附动画"],
				["主题自适应", "所有颜色取自 CUI 语义 token，亮暗主题自动切换"],
			]
			view.cui_call("carousel_begin", ["demo_dtt_carousel", 4, 0, {"height": 190, "loop": true, "gap": 14}])
			for k in range(4):
				view.cui_call("carousel_slide_begin", [])
				view.box_begin({"dir": "column", "width": "fill", "height": 190, "bg": "surface_muted", "border": 1.0, "border_color": "border", "radius": 12, "pad": 24, "gap": 10, "justify": "center"})
				view.badge("第 %d / 4 张" % (k + 1), {"tone": "accent", "size": "sm"})
				view.heading(slide_info[k][0], 2)
				view.secondary(slide_info[k][1])
				if view.button("了解详情###dtt_car_btn_%d" % k, {"size": "sm", "variant": "primary"}):
					cs_info = "点击了轮播第 %d 页的按钮" % (k + 1)
				view.box_end()
				view.cui_call("carousel_slide_end", [])
			view.cui_call("carousel_end", [])
			view.secondary("当前页索引（0 起）：%d · 悬停出现左右箭头，也可拖拽滑动或点击圆点切换" % int(view.get_ui_state("demo_dtt_carousel:index", 0)))

		"card_stack":
			view.cui_call("card_stack_begin", ["demo_dtt_card_stack", cs_cards.size(), {"width": 330, "height": 210, "visible": 3}])
			for depth in range(cs_cards.size()):
				view.cui_call("card_stack_item_begin", [depth])
				view.column_begin({"width": "fill", "pad": 20, "gap": 10})
				view.badge("提案 %d · depth %d" % [depth + 1, depth], {"tone": "accent" if depth == 0 else "neutral", "size": "sm"})
				view.heading(str(cs_cards[depth]["title"]), 3)
				view.secondary(str(cs_cards[depth]["desc"]))
				view.muted("左右拖拽或聚焦后按方向键甩出")
				view.column_end()
				view.cui_call("card_stack_item_end", [])
			var dir = int(view.cui_call("card_stack_end", []))
			if dir != 0 and cs_cards.size() > 1:
				var top_card = cs_cards.pop_front()
				cs_cards.push_back(top_card)
				cs_info = ("顶卡向左 (-1)" if dir < 0 else "顶卡向右 (+1)") + "甩出，下一卡已晋升到顶部"
			view.secondary(cs_info)

		"filter_bar":
			var fields = [
				{"name": "状态", "icon": "circle_check", "options": ["进行中", "已完成", "阻塞"]},
				{"name": "负责人", "icon": "user", "options": ["小林", "Mina", "周杰"]},
				{"name": "优先级", "icon": "star", "options": ["高", "普通", "低"]},
			]
			var fr = view.cui_call("filter_bar", ["demo_dtt_filter_bar", fields, [0, 0, 0], ""])
			var sels: Array = fr["selected"]
			var tasks = [
				["接入 CUI 表格排序", 0, 0, 0],
				["完成移动端布局适配", 1, 1, 0],
				["排查树表闪退问题", 2, 2, 2],
				["编写虚拟列表文档", 0, 2, 1],
				["优化看板拖拽帧率", 0, 1, 0],
				["设计文件浏览器图标", 1, 0, 1],
			]
			var shown = 0
			for t in tasks:
				var ok = true
				for f in range(3):
					var mask = int(sels[f]) if f < sels.size() else 0
					if mask != 0 and (mask & (1 << int(t[f + 1]))) == 0:
						ok = false
				var q = str(fr["search"])
				if ok and q != "" and not str(t[0]).contains(q):
					ok = false
				if ok:
					shown += 1
					view.cui_call("list_item", [str(t[0]), {"icon": "circle_check", "subtitle": "状态：%s · 负责人：%s" % [fields[0]["options"][int(t[1])], fields[1]["options"][int(t[2])]], "trailing": fields[2]["options"][int(t[3])]}])
			view.secondary("位掩码 selected = %s · 搜索词 \"%s\" · 命中 %d / %d 条示例任务" % [str(sels), str(fr["search"]), shown, tasks.size()])

		"path_bar":
			var pr = view.cui_call("path_bar", ["demo_dtt_pb_main", pb_main_segs, {"icon": "folder", "menus": false, "width": 600}])
			if int(pr["clicked"]) >= 0 and int(pr["clicked"]) < pb_main_segs.size():
				pb_main_segs.resize(int(pr["clicked"]) + 1)
				pb_info = "点击面包屑跳转到第 %d 段：%s" % [int(pr["clicked"]), pb_main_segs[pb_main_segs.size() - 1]]
			if pr["submitted"] != null:
				var parts = str(pr["submitted"]).replace("\\", "/").split("/", false)
				var new_segs = []
				for p in parts:
					new_segs.append(str(p))
				if new_segs.size() > 0:
					pb_main_segs = new_segs
				pb_info = "提交了新路径文本：" + str(pr["submitted"])
			view.secondary(pb_info + " · 当前是否编辑态：" + str(pr["editing"]))

		"path_bar_menu":
			var prm = view.cui_call("path_bar", ["demo_dtt_pb_menu", pb_menu_segs, {"icon": "folder_open", "menus": true, "width": 600}])
			if int(prm["clicked"]) >= 0 and int(prm["clicked"]) < pb_menu_segs.size():
				pb_menu_segs.resize(int(prm["clicked"]) + 1)
				pb_menu_info = "点击段跳转到：" + str(pb_menu_segs[pb_menu_segs.size() - 1])
			if view.cui_call("path_bar_menu_begin", ["demo_dtt_pb_menu"]):
				var seg = int(view.get_ui_state("demo_dtt_pb_menu:menu_segment", 0))
				var siblings_pool = ["addons", "src", "scenes", "scripts", "docs", "tests"]
				view.label("上级段 #%d 的下级目录" % seg)
				for k in range(siblings_pool.size()):
					if view.button(str(siblings_pool[k]) + "###dtt_pbm_item_%d" % k, {"variant": "ghost", "width": "fill"}):
						var next_segs = []
						for j in range(mini(seg + 1, pb_menu_segs.size())):
							next_segs.append(pb_menu_segs[j])
						next_segs.append(str(siblings_pool[k]))
						pb_menu_segs = next_segs
						pb_menu_info = "通过分隔符菜单跳转到：" + "/".join(PackedStringArray(next_segs))
				view.cui_call("path_bar_menu_end", [])
			view.secondary(pb_menu_info + " · 点击段之间的 chevron 展开下级菜单")

		"file_browser":
			var fbr = view.cui_call("file_browser", ["demo_dtt_file_browser", ".", {"width": 640, "height": 320}])
			if fbr["picked"] != null:
				fb_info = "双击选定文件：" + str(fbr["picked"])
			elif bool(fbr["navigated"]):
				fb_info = "已导航到新目录：" + str(fbr["path"])
			view.secondary(fb_info + " · error=" + str(fbr["error"]))
			view.muted("selected = " + str(fbr["selected"]))

		"file_picker":
			view.row_begin({"width": "fill", "gap": 10})
			var open_click = false
			if view.button("选择文件打开…###dtt_fp_open", {"variant": "primary"}):
				fp_save_mode = false
				open_click = true
			if view.button("另存为新文件…###dtt_fp_save", {"variant": "outline"}):
				fp_save_mode = true
				open_click = true
			view.row_end()
			var popts = {"title": "另存文件" if fp_save_mode else "选择要打开的文件", "save": fp_save_mode, "name": "cui_export.txt" if fp_save_mode else "", "start": ".", "filter": "*.txt;*.gd;*.json;*.png;*.jpg", "filter_label": "常见文档/资源"}
			if open_click:
				popts["set_open"] = true
			var fpr = view.cui_call("file_picker", ["demo_dtt_file_picker", false, "", popts])
			if bool(fpr["confirmed"]):
				fp_info = "对话框确认成功，选中路径：" + str(fpr["path"])
			view.secondary(fp_info)
			view.muted("当前 open = %s · path 缓冲 = %s" % [str(fpr["open"]), str(fpr["path"])])

		"fs_list":
			view.row_begin({"width": "fill", "gap": 8, "align": "center"})
			fs_path_text = view.input("demo_dtt_fs_path_input", {"text": ".", "width": 320, "placeholder": "输入目录路径，如 . 或 E:/Projects"})
			var reload = view.button("读取目录###dtt_fs_reload", {"size": "sm", "variant": "outline"})
			view.row_end()
			if reload or fs_cached_path != fs_path_text:
				fs_cached_path = fs_path_text
				fs_result = view.cui_call("fs_list", [fs_path_text, 512, false, 65536])
			var entries: Array = fs_result.get("entries", [])
			view.secondary("cui_fs_list 返回 count = %d（-1 表示路径无效），显示前 %d 条：" % [int(fs_result.get("count", -1)), mini(entries.size(), 15)])
			var fcols = [{"title": "名称", "width": 260}, {"title": "类型", "width": 90}, {"title": "大小 (B)", "width": 140, "align": "right"}]
			view.cui_call("table_begin", ["demo_dtt_fs_table", fcols, {"compact": true, "striped": true}])
			for i in range(mini(entries.size(), 15)):
				var e: Dictionary = entries[i]
				view.cui_call("table_row", [false])
				view.cui_call("table_cell_text", [str(e["name"])])
				view.cui_call("table_cell_text", ["目录" if bool(e["dir"]) else "文件"])
				view.cui_call("table_cell_text", ["—" if bool(e["dir"]) else str(e["size"])])
			view.cui_call("table_end", [])

		"treemap":
			var titems = [
				{"label": "src 核心源码", "value": 420, "color": "#5b7cfa"},
				{"label": "第三方依赖", "value": 260, "color": "#46c98b"},
				{"label": "演示与文档", "value": 160, "color": "#f0b44c"},
				{"label": "测试套件", "value": 120, "color": "#e56d8c"},
				{"label": "构建脚本", "value": 60, "color": "#46b8c9"},
				{"label": "资源配置", "value": 40, "color": "#a77cf7"},
			]
			var tm = view.cui_call("treemap", ["demo_dtt_treemap", titems, {"width": 600, "height": 280, "format": "%.0f MB", "selectable": true}])
			var sel_idx = int(tm["selected"])
			var sel_name = titems[sel_idx]["label"] if sel_idx >= 0 and sel_idx < titems.size() else "未选中（点击色块选择，再点一次取消）"
			view.secondary("当前选中色块：%s · 本帧按下色块原始索引 clicked = %d" % [str(sel_name), int(tm["clicked"])])


func _tt_demo_nodes() -> Array:
	return [
		{"parent": -1, "first_child": 1, "next_sibling": 5, "open": true},
		{"parent": 0, "first_child": 3, "next_sibling": 2, "open": true},
		{"parent": 0, "first_child": -1, "next_sibling": -1},
		{"parent": 1, "first_child": -1, "next_sibling": 4},
		{"parent": 1, "first_child": -1, "next_sibling": -1},
		{"parent": -1, "first_child": 6, "next_sibling": -1, "open": true},
		{"parent": 5, "first_child": -1, "next_sibling": 7},
		{"parent": 5, "first_child": -1, "next_sibling": -1},
	]


func _draw_tc_rows(view, rows: Array) -> void:
	for row in rows:
		var r: Dictionary = row
		view.cui_call("table_row", [false])
		view.cui_call("table_cell", [])
		var key = str(r["key"])
		view.cui_call("tree_cell", [str(r["label"]), int(r["depth"]), bool(r["hc"]), true, str(r["icon"]), {"state_key": key}])
		view.cui_call("table_cell_text", [str(r["size"])])
		view.cui_call("table_cell_text", [str(r["desc"])])
		if bool(r["hc"]) and bool(view.get_ui_state(key, true)) and r.has("children"):
			_draw_tc_rows(view, r["children"])
