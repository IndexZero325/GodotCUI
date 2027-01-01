extends CuiView
## 组件库文档式全组件展示：概览页 + 全量 CUI 组件独立介绍页。
## 每页包含面包屑、简介、实时可交互预览、调用示例代码、opts 参数说明与上一个/下一个导航。

const ACCENTS := ["中性", "紫", "蓝", "绿", "琥珀", "橙", "珊瑚", "玫红"]
const FONT_SCALE_VALUES := [0.85, 1.0, 1.15, 1.3]
const FONT_SCALE_LABELS := ["85%", "100%", "115%", "130%"]
const NAV_W := 216.0
const NAV_VIEW_TOP := 152.0
const NAV_VIEW_BOTTOM := 704.0

const EXT_CATALOG_SCRIPTS: Array[String] = [
	"res://demo/cat_forms.gd",
	"res://demo/cat_menus_overlays.gd",
	"res://demo/cat_nav_chrome.gd",
	"res://demo/cat_feedback_misc.gd",
	"res://demo/cat_data_tables_trees.gd",
	"res://demo/cat_charts.gd",
	"res://demo/cat_text_editors.gd",
	"res://demo/cat_devtools.gd",
	"res://demo/cat_nodes_board_dock.gd",
	"res://demo/cat_inspector_props_log.gd",
	"res://demo/cat_ai_chat_media.gd",
	"res://demo/cat_motion_decor_custom.gd",
	"res://demo/cat_schedules_calendars.gd",
]

var CATALOG: Array = [
	{
		"category": "布局容器",
		"items": [
			{"id": "column", "title": "纵向容器 column", "method": "column_begin", "brief": "垂直堆叠子组件"},
			{"id": "row", "title": "横向容器 row", "method": "row_begin", "brief": "水平排列与换行"},
			{"id": "box", "title": "通用盒子 box", "method": "box_begin", "brief": "方向、背景、圆角与阴影卡片"},
			{"id": "scroll", "title": "滚动区域 scroll", "method": "scroll_begin", "brief": "纵向与横向滚动容器"},
			{"id": "spacer", "title": "弹性占位 spacer", "method": "spacer", "brief": "吸收剩余主轴空间"},
			{"id": "gap", "title": "固定间距 gap", "method": "gap", "brief": "精确控制局部间距"},
			{"id": "separator", "title": "分隔线 separator", "method": "separator", "brief": "横向或纵向内容分隔"},
		],
	},
	{
		"category": "文本排版",
		"items": [
			{"id": "text", "title": "正文文本 text", "method": "text", "brief": "字体、字号、颜色与对齐"},
			{"id": "heading", "title": "标题 heading", "method": "heading", "brief": "1..4 级标题层级"},
			{"id": "label", "title": "强调标签 label", "method": "label", "brief": "中等字重标签文本"},
			{"id": "secondary", "title": "次要文本 secondary", "method": "secondary", "brief": "次级说明文字"},
			{"id": "muted", "title": "弱化文本 muted", "method": "muted", "brief": "小号弱化辅助信息"},
			{"id": "code", "title": "行内代码 code", "method": "code", "brief": "等宽字体胶囊样式"},
			{"id": "link", "title": "超链接 link", "method": "link", "brief": "可点击链接文本"},
		],
	},
	{
		"category": "动作与反馈",
		"items": [
			{"id": "button", "title": "按钮 button", "method": "button", "brief": "变体、尺寸、图标与状态"},
			{"id": "icon_button", "title": "图标按钮 icon_button", "method": "icon_button", "brief": "纯图标紧凑操作按钮"},
			{"id": "badge", "title": "徽章 badge", "method": "badge", "brief": "色调、圆点、实心标签"},
			{"id": "progress", "title": "进度条 progress", "method": "progress", "brief": "确定与不确定进度反馈"},
		],
	},
	{
		"category": "表单控件",
		"items": [
			{"id": "checkbox", "title": "复选框 checkbox", "method": "checkbox", "brief": "勾选、半选与描述说明"},
			{"id": "toggle", "title": "开关 toggle", "method": "toggle", "brief": "即时切换布尔状态"},
			{"id": "slider", "title": "滑块 slider", "method": "slider", "brief": "连续/步进数值与格式化"},
			{"id": "select", "title": "下拉选择 select", "method": "select", "brief": "普通、图标与可搜索下拉"},
			{"id": "input", "title": "单行输入框 input", "method": "input", "brief": "前后缀、密码、错误态等"},
			{"id": "textarea", "title": "多行文本域 textarea", "method": "textarea", "brief": "多行编辑与 Ctrl+Enter"},
			{"id": "search", "title": "搜索框 search", "method": "search", "brief": "内置搜索图标与清除键"},
		],
	},
	{
		"category": "图像与媒体",
		"items": [
			{"id": "image", "title": "图片 image", "method": "image", "brief": "圆角、尺寸与 tint 着色"},
			{"id": "image_viewer", "title": "图片查看器 image_viewer", "method": "image_viewer", "brief": "缩放平移与棋盘格背景"},
			{"id": "subviewport", "title": "子视口 subviewport", "method": "subviewport", "brief": "把 Godot SubViewport 嵌入 CUI 布局并直接交互"},
			{"id": "signature_pad", "title": "签名板 signature_pad", "method": "signature_pad", "brief": "手写笔画采集与读取"},
		],
	},
	{
		"category": "日期、表情与终端",
		"items": [
			{"id": "calendar", "title": "日历 calendar", "method": "calendar", "brief": "月视图与中英文区域设置"},
			{"id": "date_picker", "title": "日期选择器 date_picker", "method": "date_picker", "brief": "弹出日历选择日期"},
			{"id": "emoji", "title": "彩色表情 emoji", "method": "emoji", "brief": "系统彩色 Emoji 渲染"},
			{"id": "emoji_picker", "title": "表情选择器 emoji_picker", "method": "emoji_picker", "brief": "搜索、肤色与最近使用"},
			{"id": "terminal", "title": "内嵌终端 terminal", "method": "terminal", "brief": "ANSI 输出与命令交互"},
		],
	},
	{
		"category": "系统集成",
		"items": [
			{"id": "dropzone", "title": "文件投放区 dropzone", "method": "dropzone", "brief": "拖放接收、过滤与模拟投递"},
			{"id": "file_dialog", "title": "原生对话框 file_dialog", "method": "open_file_dialog", "brief": "系统原生打开与另存对话框"},
			{"id": "title_bar", "title": "自定义标题栏 title_bar", "method": "title_bar_begin", "brief": "无边框窗口与标题栏容器"},
			{"id": "accessibility", "title": "无障碍 accessibility", "method": "get_accessibility_snapshot", "brief": "语义快照与 AccessKit 桥"},
		],
	},
]

const DOCS := {
	"column": {
		"intro": "column_begin / column_end 创建纵向布局容器，子节点沿垂直方向依次排列。列容器默认沿交叉轴拉伸子项（STRETCH），可用 align 覆盖为 start / center / end，并通过 justify 控制主轴方向的对齐与分布。所有 begin/end 必须成对出现在 frame_callback 内，漏掉 end 时帧末也会安全自动补齐。",
		"code": "column_begin({ \"width\": \"fill\", \"gap\": 12, \"pad\": 16, \"align\": \"start\" })\nheading(\"面板标题\", 3)\ntext(\"第一段说明文字\", { \"width\": \"fill\" })\nrow_begin({ \"gap\": 8 })\nbutton(\"确定\", { \"variant\": \"primary\" })\nbutton(\"取消\", { \"variant\": \"ghost\" })\nrow_end()\ncolumn_end()",
		"opts": [
			["width / height", "尺寸规则：数字点数、\"fill\" 填充、\"fit\" 适应内容、\"50%\" 父容器百分比"],
			["gap / pad", "子项间距与内边距（点数），支持 pad_x / pad_y / pad_top 等细分方向"],
			["align", "交叉轴对齐：\"start\" / \"center\" / \"end\" / \"stretch\" / \"baseline\""],
			["justify", "主轴分布：\"start\" / \"center\" / \"end\" / \"between\" / \"around\""],
			["columns", "多列网格布局列数，配合 min_column_width 使用"],
			["method: column_end", "关闭 column_begin 打开的块；容器中漏闭合的块会在帧末自动补齐"],
		],
	},
	"row": {
		"intro": "row_begin / row_end 创建横向布局容器，子节点从左到右（或按 direction 指定方向）排列。row 默认交叉轴垂直居中，适合工具栏、按钮组和表单行。开启 wrap 后超出宽度的子项会自动折到下一行；justify: \"between\" 可实现两端对齐的工具条。",
		"code": "row_begin({ \"width\": \"fill\", \"gap\": 10, \"align\": \"center\", \"wrap\": true })\nbadge(\"状态正常\", { \"tone\": \"success\", \"dot\": true })\nspacer()\nbutton(\"刷新\", { \"variant\": \"outline\", \"icon\": \"refresh\" })\nbutton(\"新建\", { \"variant\": \"primary\", \"icon\": \"plus\" })\nrow_end()",
		"opts": [
			["width / height", "横向行宽与行高；height 固定时 align 决定子项垂直对齐方式"],
			["align", "垂直交叉轴对齐：默认 center，也可设 start / end / stretch / baseline"],
			["justify", "水平主轴对齐：start / center / end / between / around"],
			["wrap", "为 true 时子项超出容器宽度自动换行，适合标签云与按钮组"],
			["gap / pad", "水平间距由 gap 控制；容器内边距由 pad 或 pad_x / pad_y 控制"],
		],
	},
	"box": {
		"intro": "box_begin / box_end 是最通用的布局盒子，通过 dir 指定 row 或 column 排列方向，并支持背景色、边框、圆角、阴影层级（elevation）与透明度。它是构建卡片、预览面板、彩色标签底衬和悬浮容器的基础构件。bg、border_color 既接受语义 token 字符串，也接受 Godot Color。",
		"code": "box_begin({\n  \"dir\": \"column\", \"bg\": \"surface\", \"border\": 1.0,\n  \"border_color\": \"border\", \"radius\": 12, \"elevation\": 2,\n  \"pad\": 18, \"gap\": 8, \"width\": \"fill\"\n})\nheading(\"卡片标题\", 3)\nsecondary(\"带细边框与柔和阴影的卡片容器\")\nbox_end()",
		"opts": [
			["dir", "盒子主轴方向：\"row\" 横向或 \"column\" 纵向（column_begin 等价于 dir=column）"],
			["bg / border_color", "背景色与边框颜色：token 字符串（如 \"surface\"、\"border\"、\"accent\"）或 Color"],
			["border / radius", "数值线宽 border（如 1.0）与圆角半径 radius；可用 radius_tl/tr/br/bl 单独指定四角"],
			["elevation", "阴影抬升层级 0..3，数值越大阴影越明显，适合浮层与重点卡片"],
			["clip / opacity", "clip 为 true 时裁剪超出圆角的子内容；opacity 设置整体不透明度 0..1"],
			["min/max 尺寸", "min_width / max_width / min_height / max_height 约束盒子尺寸边界"],
		],
	},
	"scroll": {
		"intro": "scroll_begin / scroll_end 创建带平滑滚动和悬浮滚动条的滚动区域，可按 id 独立保存滚动位置。默认纵向滚动，设置 horizontal: true 切换为横向滚动；内部子内容尺寸超过可视区时自动出现滚动条，支持鼠标滚轮与触控板。本页右侧内容区与左侧导航栏都使用了它，并为每个文档页使用独立 scroll id（page_scroll_<id>），因此每页各自记住滚动位置、新页面从顶部开始。",
		"code": "scroll_begin({ \"id\": \"list_scroll\", \"height\": 200, \"width\": \"fill\", \"pad\": 8, \"gap\": 6 })\ncolumn_begin({ \"width\": \"fill\", \"gap\": 6 })\nfor i in 20:\n    button(\"列表项 %d\" % i, { \"variant\": \"ghost\", \"width\": \"fill\" })\ncolumn_end()\nscroll_end()",
		"opts": [
			["id", "滚动区域唯一标识；相同 id 跨帧保持滚动偏移，不同页面使用不同 id 互不干扰"],
			["horizontal", "为 true 时横向滚动（需内部 row 或固定宽度内容超出可视宽度）"],
			["width / height", "滚动可视区尺寸，通常 width: \"fill\"，height 给固定点数或 \"fill\""],
			["pad / gap", "滚动容器内边距与子项间距"],
			["fade_edges / fade_color", "开启边缘渐隐遮罩；fade_color 可指定遮罩边缘融合的颜色 token"],
		],
	},
	"spacer": {
		"intro": "spacer() 是一个无参数的弹性占位节点，用于吸收父容器在主轴上剩余的可用空间。在 row 中调用时它水平拉伸，把两侧内容分别推向左端和右端；在 column 中调用时它垂直拉伸，将上下内容撑开（需要父容器有确定的剩余高度）。工具栏左右分区、底部操作栏对齐是典型用法。",
		"code": "row_begin({ \"width\": \"fill\", \"align\": \"center\" })\nlabel(\"左侧标题\")\nspacer()  # 吸收中间全部剩余宽度\nbutton(\"右侧按钮\", { \"variant\": \"primary\" })\nrow_end()",
		"opts": [
			["参数（无）", "spacer() 不接收 opts 或尺寸参数，自动填充当前父容器主轴方向的剩余空间"],
			["布局上下文", "在 row_begin 内表现为水平弹性宽度；在 column_begin 内表现为垂直弹性高度"],
			["相关方法", "固定间距请使用 gap(size)；容器剩余高度分配请给父容器设置 height: \"fill\" 或固定高度"],
		],
	},
	"gap": {
		"intro": "gap(size) 插入一个固定尺寸的空白占位节点，用于在两个相邻组件之间精确追加额外间距。它会根据父容器方向自动选择占位方向：在 row 中生成宽度为 size 的水平间隔，在 column 中生成高度为 size 的垂直间隔。相比修改整个容器的 gap 属性，它适合只对局部相邻项微调距离的场景。",
		"code": "row_begin({ \"align\": \"center\" })\nbutton(\"紧凑\")\ngap(4)\nbutton(\"间隔 4px\")\ngap(24)\nbutton(\"前方额外间隔 24px\")\nrow_end()",
		"opts": [
			["参数 size (float)", "占位间距点数；在 row 内是宽度，在 column 内是高度"],
			["与容器 gap 区别", "容器 opts 的 gap 均匀作用于所有相邻子项，gap(size) 只插入当前位置的一次性间隔"],
			["组合技巧", "可先用 gap(8) 制造小分组间隔，再用 gap(32) 拉开不同功能组之间的距离"],
		],
	},
	"separator": {
		"intro": "separator() 绘制一条使用主题 border 颜色的细分隔线，方向同样随父容器自适应：在 column 中生成横跨整行宽度的水平线，在 row 中生成贯穿高度的 1px 竖直分隔线。常用于文档分节、表单分组、下拉或工具栏区域划分，不需要任何参数即可保持一致的视觉分隔。",
		"code": "column_begin({ \"width\": \"fill\", \"gap\": 10 })\nlabel(\"基本信息\")\nseparator()\ntext(\"用户名与邮箱设置项…\", { \"width\": \"fill\" })\nrow_begin({ \"gap\": 10, \"align\": \"center\", \"height\": 32 })\nlabel(\"左栏\")\nseparator()\nlabel(\"右栏（竖直分隔线）\")\nrow_end()\ncolumn_end()",
		"opts": [
			["参数（无）", "separator() 无 opts；颜色自动取主题 BORDER token，随亮/暗主题切换"],
			["方向自适应", "父容器为 column 时宽度 fill、厚度 1px；父容器为 row 时宽度 1px、高度 fill"],
			["搭配建议", "配合容器 gap 留出呼吸空间，避免线条紧贴文字；row 中使用建议给行设置固定 height"],
		],
	},
	"text": {
		"intro": "text(text, opts) 是最灵活的正文文本组件，支持 body / medium / display / mono 四种字体角色、自定义字号、颜色 token 或 Color、行高、对齐和等宽数字。默认开启自动换行（wrap），给 width: \"fill\" 后段落会在容器宽度内自然折行；nowrap: true 时单行截断为省略号，悬停可查看完整文本。",
		"code": "text(\"这是一段支持中文自动换行的正文。\", { \"font\": \"body\", \"size\": 14, \"width\": \"fill\", \"line_height\": 1.5 })\ntext(\"强调色标题文字\", { \"font\": \"medium\", \"size\": 18, \"color\": \"accent\" })\ntext(\"001,234.50\", { \"tabular\": true, \"align\": \"end\", \"width\": \"fill\" })\ntext(\"这段文字被限制在固定宽度内…\", { \"width\": 180, \"nowrap\": true })",
		"opts": [
			["font", "字体角色：\"body\" / \"medium\" / \"display\" / \"mono\""],
			["size / line_height", "字号点数（默认主题正文字号）与行高倍数（如 1.5）"],
			["color", "文字颜色：语义 token（如 \"accent\"、\"text_secondary\"）或 Godot Color"],
			["align", "文本对齐：\"start\" / \"left\" / \"center\" / \"right\" / \"end\""],
			["width / nowrap", "宽度规则同容器；nowrap 为 true 时强制单行、超宽省略号显示并提供悬停全文提示"],
			["tabular", "开启等宽数字（tabular figures），适合实时跳动的数值、计时与表格对齐"],
		],
	},
	"heading": {
		"intro": "heading(text, level) 按 1..4 级渲染标题，自动使用主题对应的标题字号与行高，level >= 3 或较大字号时自动采用展示型字体角色。它适合页面主标题、章节标题与卡片小标题。注意 heading 参数是位置参数 level，而不是 opts 字典。",
		"code": "heading(\"一级页面主标题\", 1)\nheading(\"二级章节标题\", 2)\nheading(\"三级小节标题\", 3)\nheading(\"四级卡片标题\", 4)",
		"opts": [
			["参数 level (int)", "标题级别 1..4（默认 2），超出范围由 CUI 钳制到 1..4"],
			["样式来源", "字号、字体角色与行高来自当前 CUI 主题，并受全局 font_scale 影响"],
			["层级建议", "每个文档页用一个 1 级标题作页头，预览/代码/参数分节用 label 或 3 级标题"],
		],
	},
	"label": {
		"intro": "label(text) 输出中等字重（MEDIUM）的正文大小文本，常用于小节标题、字段名、分组标题和需要比普通正文略重一档的短句。它没有 opts 参数，接口极简，宽度随父容器默认对齐规则伸展。需要指定颜色、字号或对齐时请改用 text()。",
		"code": "column_begin({ \"gap\": 8, \"width\": \"fill\" })\nlabel(\"账户信息（label 中等字重）\")\nseparator()\nrow_begin({ \"gap\": 12, \"align\": \"center\" })\nlabel(\"邮箱地址\")\nsecondary(\"name@example.com\")\nrow_end()\ncolumn_end()",
		"opts": [
			["参数 text (String)", "显示的文本内容，支持中文与 fallback 字体回退"],
			["样式特点", "固定使用 CUI_FONT_MEDIUM 与主题正文字号，前景色为 FOREGROUND"],
			["相关组件", "需要更轻的字色用 secondary()，需要辅助小字用 muted()，需要自定义参数用 text()"],
		],
	},
	"secondary": {
		"intro": "secondary(text) 渲染次要色（TEXT_SECONDARY）说明文本，用于主标题下的副标题、字段补充说明、元数据描述等需要与主文本拉开层级、又不希望字号太小的场景。在亮色与暗色主题下都会自动切换为对应的协调对比度。",
		"code": "heading(\"个人资料\", 2)\nsecondary(\"这些信息将展示给你的团队成员，可随时修改。\")\nrow_begin({ \"gap\": 8 })\nlabel(\"已同步\")\nsecondary(\"· 2 分钟前\")\nrow_end()",
		"opts": [
			["参数 text (String)", "显示的说明文字，不支持 opts 字典"],
			["颜色语义", "自动使用主题 TEXT_SECONDARY token，比主文本柔和但保持可读性"],
			["对比 muted", "secondary 与正文字号接近、适合正文级副说明；muted 字号更小、弱化程度更高"],
		],
	},
	"muted": {
		"intro": "muted(text) 渲染小号弱化文本（TEXT_MUTED + 较小字号），适合脚注、时间戳、快捷键旁注、版权信息、提示性补充和状态栏次级指标。它在中性背景上呈现低视觉权重，让主要操作和信息保持突出。",
		"code": "row_begin({ \"gap\": 12, \"align\": \"center\" })\nlabel(\"保存更改\")\nmuted(\"快捷键 Ctrl+S · 自动保存已开启\")\nrow_end()",
		"opts": [
			["参数 text (String)", "辅助说明文本，无 opts 参数"],
			["视觉层级", "使用 TEXT_MUTED token 与小号字体，适合不抢注意力的辅助信息"],
			["底部状态栏", "本 demo 底部状态栏的运行指标与最近事件提示均使用了 muted()"],
		],
	},
	"code": {
		"intro": "code(text) 用 MONO 等宽字体渲染带圆角底色的小胶囊，是行内代码样式。它是单行、不拉伸的组件（self_align 不随父级拉伸），适合嵌在文字或按钮旁边标记方法名、变量名与短代码片段。若要展示多行代码块，建议用带边框的 box 包一层 font: \"mono\"、width: \"fill\" 的 text（本页下方的示例代码块正是这种做法）。",
		"code": "row_begin({ \"gap\": 8, \"align\": \"center\", \"wrap\": true })\ntext(\"调用\")\ncode(\"CuiView::button()\")\ntext(\"并传入 opts 字典，例如\")\ncode(\"{\\\"variant\\\": \\\"primary\\\"}\")\nrow_end()",
		"opts": [
			["参数 text (String)", "行内代码字符串；单行渲染（内部不换行）"],
			["样式特点", "MONO 字体 + ACTIVE 圆角底色 + 6×2 内边距，宽度适应文字内容"],
			["多行代码块方案", "使用 box_begin（bg/border/radius/pad）包裹 text(code_str, {\"font\": \"mono\", \"size\": 12, \"width\": \"fill\"})"],
		],
	},
	"link": {
		"intro": "link(text) 渲染带主题强调色与下划线（悬停反馈）的链接文本，当用户点击时返回 true。与 button(variant=\"link\") 不同，它体积更轻、直接融入文本流，适合文档里的参考链接或跳转入口。点击动作的业务处理完全由脚本根据返回值执行。",
		"code": "row_begin({ \"gap\": 6, \"align\": \"center\" })\ntext(\"遇到问题？查看\")\nif link(\"常见问题与故障排查\"):\n    last_event = \"用户点击了 FAQ 链接\"\nrow_end()",
		"opts": [
			["返回值 bool", "本帧被点击时返回 true，未点击返回 false"],
			["参数 text (String)", "链接文字；没有 opts 参数"],
			["交互反馈", "链接内置指针手型光标、悬停提示与可聚焦交互状态（CUI_IF_FOCUSABLE）"],
		],
	},
}

const DOCS_B := {
	"button": {
		"intro": "button(text, opts) 是最常用的动作组件，本帧被点击时返回 true。它提供 7 种 variant 视觉变体、sm/md/lg 三档尺寸，并支持左右图标、快捷键提示、加载中旋转指示、禁用态和选中态。按钮的 CUI 内部 id 由文字生成（可用 \"显示文字###唯一id\" 后缀在不改变显示文字的情况下区分同名按钮）。",
		"code": "if button(\"保存\", { \"variant\": \"primary\", \"icon\": \"check\", \"shortcut\": \"Ctrl S\" }):\n    save_document()\nbutton(\"删除\", { \"variant\": \"danger\", \"icon\": \"trash\" })\nbutton(\"加载中…\", { \"variant\": \"secondary\", \"loading\": true })\nbutton(\"全宽描边\", { \"variant\": \"outline\", \"width\": \"fill\" })",
		"opts": [
			["variant", "\"default\" / \"secondary\" / \"primary\" / \"outline\" / \"ghost\" / \"danger\" / \"link\""],
			["size", "按钮尺寸档位：\"sm\" 紧凑 / \"md\" 默认 / \"lg\" 宽松"],
			["icon / icon_right", "左侧图标名与右侧图标名（如 \"sparkles\"、\"arrow_right\"）"],
			["shortcut / tooltip", "按钮尾部快捷键提示文本（如 \"Ctrl S\"），悬停提示气泡文字"],
			["loading / disabled", "loading 显示旋转加载圈且不响应点击；disabled 禁用交互并降低不透明度"],
			["selected / full_width", "selected 显示选中高亮；full_width 等价于宽度拉满填充父容器"],
			["width / color / tooltip", "width 支持数字、\"fill\"、\"fit\"；color 自定义前景色；tooltip 鼠标悬停提示"],
			["signal: toggled 等", "按钮本身通过返回值 true 反馈点击；键盘聚焦后按 Enter/Space 也可触发"],
		],
	},
	"icon_button": {
		"intro": "icon_button(icon, opts) 是正方形图标按钮，宽度自动等于控件高度，opts 与 button 完全一致（但通常不传文字）。它非常适合工具栏的刷新、设置、关闭、收藏等紧凑动作。注意其内部 id 由 icon 与 tooltip 共同决定，同一容器内放置多个相同图标按钮时务必提供不同的 tooltip。",
		"code": "row_begin({ \"gap\": 8, \"align\": \"center\" })\nif icon_button(\"heart\", { \"variant\": \"ghost\", \"tooltip\": \"点赞\" }):\n    likes += 1\nicon_button(\"settings\", { \"variant\": \"outline\", \"tooltip\": \"设置\" })\nicon_button(\"trash\", { \"variant\": \"ghost\", \"tooltip\": \"删除\" })\nrow_end()",
		"opts": [
			["icon (首参)", "内置友好图标名：check / x / plus / search / settings / heart / star / sun / moon 等"],
			["variant", "与 button 相同的 7 种变体；不传 variant 时默认样式为 ghost"],
			["size", "\"sm\" / \"md\" / \"lg\"，按钮边长随之变化"],
			["tooltip", "悬停提示文字；同时参与内部 id 计算，建议为同组按钮设置不同值"],
			["selected / disabled", "selected 高亮激活态（常用于开关型图标按钮）；disabled 禁用"],
		],
	},
	"badge": {
		"intro": "badge(text, opts) 是紧凑的状态或分类标签，支持 9 种 tone 语义色调（中性、信息、成功、警告、危险、紫、青、玫红、强调色）。dot 在前面加状态小圆点，solid 切换为实心高对比底色，icon 可附加小图标。它不可点击，适合状态标注、计数、标签与版本标识。",
		"code": "row_begin({ \"gap\": 8, \"wrap\": true })\nbadge(\"运行中\", { \"tone\": \"success\", \"dot\": true })\nbadge(\"新功能\", { \"tone\": \"accent\", \"solid\": true })\nbadge(\"v2.4.0\", { \"tone\": \"info\", \"icon\": \"sparkles\" })\nbadge(\"高危\", { \"tone\": \"danger\", \"size\": \"sm\" })\nrow_end()",
		"opts": [
			["tone", "neutral / info / success / warning / danger / violet / teal / rose / accent"],
			["dot", "为 true 时在文字前显示色调圆点，常用于在线/离线/告警状态"],
			["solid", "为 true 时使用实心高饱和背景配反色文字"],
			["icon", "在文字前显示内置图标（与 dot 搭配时可组合使用）"],
			["size", "徽章尺寸：\"sm\" 高 20 / 默认 \"md\" 高 22 / \"lg\" 高 26 点"],
		],
	},
	"progress": {
		"intro": "progress(value, opts) 绘制 0..1 的进度条（超出范围自动钳制）。支持标题 label 与右侧百分比数值 show_value、不同语义 tone 配色、自定义高度 height、像素抖动纹理 dither，以及用于未知时长任务的 indeterminate 往返动画。value 通常由状态变量或 slider 驱动。",
		"code": "progress(0.65, { \"label\": \"下载资源\", \"show_value\": true, \"tone\": \"accent\" })\nprogress(0.0, { \"indeterminate\": true, \"label\": \"正在连接服务器…\", \"tone\": \"info\" })\nprogress(1.0, { \"tone\": \"success\", \"height\": 6.0 })",
		"opts": [
			["indeterminate", "为 true 时忽略 value 播放不确定进度动画，适合等待响应阶段"],
			["tone", "进度条颜色语义：neutral / accent / info / success / warning / danger 等"],
			["label / show_value", "左侧进度说明文字；show_value 在右侧显示当前百分比数值"],
			["height / width", "进度轨道高度点数（默认主题高度）与整体宽度（如 \"fill\"）"],
			["dither", "开启有序抖动填充质感，可营造复古或像素风进度效果"],
		],
	},
	"checkbox": {
		"intro": "checkbox(id, label, default_value, opts) 是有状态复选框，返回当前勾选布尔值，并在变化时发射 toggled 信号。default_value 仅在 id 首次创建时生效，之后状态由 CuiView 内部按 id 持久保存。支持半选状态 indeterminate（适合全选/部分子项选中场景）、辅助说明 description 和禁用态。",
		"code": "var enabled := checkbox(\"opt_feature\", \"启用实时预览\", true, {\n    \"description\": \"修改参数后立即重新渲染画面\"\n})\ncheckbox(\"opt_all\", \"部分选中（半选态）\", false, { \"indeterminate\": true })\ncheckbox(\"opt_lock\", \"不可修改项\", true, { \"disabled\": true })",
		"opts": [
			["description", "复选框下方或旁边的次级说明文字，解释该选项作用"],
			["indeterminate", "显示半选横线状态（不强制改变返回的 bool 值本身）"],
			["disabled", "禁用鼠标/键盘交互并降低视觉不透明度"],
			["default_value (参数)", "第 3 个位置参数：仅在该 id 首次构建时生效；清除状态用 clear_state(id)"],
			["signal: toggled", "状态改变时发射 toggled(id, pressed)"],
		],
	},
	"toggle": {
		"intro": "toggle(id, label, default_value, opts) 是滑动开关，用于表达即时生效的布尔设置（如开关通知、暗色模式、自动保存）。用法、返回值与状态持久化规则和 checkbox 一致，视觉上是滑动轨道加圆形滑块，支持 description 说明与 disabled 禁用。",
		"code": "var notify_on := toggle(\"set_notify\", \"消息推送通知\", true, {\n    \"description\": \"开启后接收桌面与声音提醒\"\n})\ntoggle(\"set_offline\", \"离线模式（禁用）\", false, { \"disabled\": true })",
		"opts": [
			["description", "开关下方的补充说明文本"],
			["disabled", "禁止切换并弱化显示"],
			["default_value (参数)", "首次创建 id 时的初始布尔状态；跨帧由内部 bool_state 维护"],
			["signal: toggled", "切换完成时发射 toggled(id, pressed)，返回值为最新状态"],
		],
	},
	"slider": {
		"intro": "slider(id, label, min_value, max_value, default_value, opts) 是数值滑块，返回当前浮点值并在拖动时发射 slider_changed(id, value)。支持步进粒度 step、右侧实时数值 show_value、自定义单浮点格式 format（只接受单个 %f / %e / %g 浮点转换，如 \"%.1f\" 或 \"%.2f\"）。反向或退化边界会自动归一，始终保证返回值有限且在 [min, max] 内。",
		"code": "var vol := slider(\"audio_vol\", \"音量\", 0.0, 100.0, 65.0, {\n    \"step\": 1.0, \"show_value\": true, \"width\": \"fill\"\n})\nvar opacity := slider(\"fx_alpha\", \"不透明度\", 0.0, 1.0, 0.8, {\n    \"step\": 0.05, \"show_value\": true, \"format\": \"%.2f\"\n})",
		"opts": [
			["step", "拖动吸附步长；0 表示连续无步进"],
			["show_value", "在滑块右侧显示当前数值"],
			["format", "printf 浮点格式，只接受单个 %f / %e / %g（精度 ≤9），非法格式自动回退默认 \"%.0f\""],
			["width / disabled", "滑块宽度（如 \"fill\"）与禁用开关"],
			["signal: slider_changed", "数值改变时发射 slider_changed(id, value)，返回值为当前浮点值"],
		],
	},
	"select": {
		"intro": "select(id, items, default_index, opts) 是下拉选择框，返回当前选中项索引 int，并在变化时发射 selection_changed(id, index)。支持字段 label、placeholder 占位、searchable 搜索过滤、与 items 对应的 icons 图标数组以及 disabled 禁用。下拉列表在 CUI 画布内以弹出层绘制，请给弹出层下方留出足够空间。",
		"code": "var idx := select(\"quality\", PackedStringArray([\"低\", \"中\", \"高\"]), 1, {\n    \"label\": \"渲染画质\", \"width\": 220\n})\nselect(\"city\", cities, 0, { \"searchable\": true, \"placeholder\": \"搜索城市…\" })\nselect(\"align\", labels, 0, { \"icons\": [\"star\", \"heart\", \"sun\"] })",
		"opts": [
			["label / placeholder", "上方字段标签与未选占位提示文字"],
			["searchable", "开启后弹出层顶部带搜索输入框，可按文字过滤选项"],
			["icons", "与 items 对应的图标名数组（Array 或 PackedStringArray），可含空字符串占位"],
			["width / disabled", "下拉框宽度（如 240 或 \"fill\"）与禁用状态"],
			["signal: selection_changed", "选项改变时发射 selection_changed(id, index)，返回值为选中下标"],
		],
	},
	"input": {
		"intro": "input(id, opts) 是功能完整的单行输入框，支持字段 label、左侧 icon、底部 hint、错误提示 error、前后缀 prefix/suffix、徽标 badge、密码掩码 password、一键清除 clearable、只读与禁用。文本内容按 id 保存在 CuiView 内部缓冲（opts 的 text 仅在首次创建缓冲时作为初始值），并自动接入 Godot IME 中文输入法与预编辑光标定位。",
		"code": "var name := input(\"user_name\", {\n    \"label\": \"用户名\", \"placeholder\": \"请输入…\", \"icon\": \"user\",\n    \"hint\": \"支持中文输入法\", \"clearable\": true, \"width\": \"fill\"\n})\nvar pwd := input(\"user_pwd\", { \"password\": true, \"label\": \"密码\", \"icon\": \"lock\" })\nvar email := input(\"user_email\", { \"error\": \"邮箱格式不正确\" })",
		"opts": [
			["label / placeholder / hint", "字段标签、空值占位提示与底部灰色帮助文本"],
			["icon / prefix / suffix", "左侧图标、文本前固定前缀（如 \"https://\"）与后缀（如 \".com\"）"],
			["error", "非空时切换为错误态红框并在下方显示错误文案（优先于 hint）"],
			["badge / badge_tone", "输入框内嵌徽标文字与徽标色调（如 \"NEW\"、tone \"accent\"）"],
			["password / clearable", "密码模式掩码显示（且无障碍快照中 value 恒为空串）；clearable 显示清除小按钮"],
			["max_length / text", "UTF-8 字节长度上限（1..1048576，首次建缓冲生效）；初始文本 text"],
			["read_only / disabled / autofocus / size", "只读、禁用、请求 Godot 焦点激活 IME、控件尺寸档位 \"sm\"/\"md\"/\"lg\""],
			["width / height", "输入框宽度与显式高度（height 为点数）"],
			["信号 text_changed / text_submitted", "内容改变与 Enter 提交时分别发射 text_changed(id, text) 和 text_submitted(id, text)"],
		],
	},
	"textarea": {
		"intro": "textarea(id, opts) 是多行文本域，与 input 共享绝大多数 opts 和内部文本缓冲机制，适合简介、备注、日志备注和多行代码片段输入。高度 height 用点数指定（负数表示填满可用高度），支持中文换行与内部滚动。按 Ctrl+Enter 触发 text_submitted 信号，普通 Enter 插入换行。",
		"code": "var bio := textarea(\"profile_bio\", {\n    \"label\": \"个人简介\", \"placeholder\": \"介绍一下自己…\",\n    \"text\": \"CUI 多行编辑示例\\n支持自动换行与滚动。\",\n    \"height\": 120, \"width\": \"fill\", \"hint\": \"Ctrl+Enter 提交\"\n})",
		"opts": [
			["height / width", "文本域高度点数（负值填充可用空间）与宽度"],
			["label / placeholder / hint / error", "与 input 相同的标签、占位、提示与错误态文案"],
			["text / max_length", "初始文本与 UTF-8 字节长度上限"],
			["disabled / read_only", "禁用编辑或设为只读浏览"],
			["signal: text_submitted", "按 Ctrl+Enter 时发射 text_submitted(id, text)；普通输入发射 text_changed"],
		],
	},
	"search": {
		"intro": "search(id, opts) 是专用搜索输入框，opts 与 input 相同，但 CUI 会强制显示左侧搜索放大镜图标和右侧清除按钮（因此传入的 icon / clearable 不生效），placeholder 为空时默认显示 \"Search\"。本 demo 左侧导航栏顶部的组件过滤框就是一个实时驱动列表的 search。",
		"code": "var query := search(\"doc_search\", {\n    \"label\": \"搜索文档\", \"placeholder\": \"输入组件名或关键词…\",\n    \"width\": \"fill\"\n})\n# query 每帧返回最新文本，可直接用于过滤列表\nvar results := catalog_items.filter(func(s): return s.contains(query))",
		"opts": [
			["placeholder / label / hint", "默认占位 \"Search\"；label 字段标题与 hint 辅助说明均可用"],
			["icon / clearable（固定）", "由 CUI 强制开启搜索图标与清除按钮，传入这两个键不会改变外观"],
			["width / height / size", "宽度、高度点数与尺寸档位"],
			["disabled / read_only / max_length", "禁用、只读与字节长度上限"],
			["signal: text_changed", "每次输入变化实时发射 text_changed(id, text)"],
		],
	},
}

const DOCS_C := {
	"subviewport": {
		"intro": "subviewport(id, viewport, opts) 把任意 Godot SubViewport 作为 CUI 原生叶子组件画进 CUI 软件绘制列表（参与 CUI 布局、滚动、裁剪、圆角与圆角背景），并把鼠标移动、点击、拖拽（含拖出槽位后的持续捕获）、滚轮、触控板手势和键盘事件实时转发进 SubViewport。内部复用 CUI 图片纹理句柄池按 cache_key 原位更新像素，组件持续提交期间自动唤醒 CUI 帧刷新动画内容，无需外挂 Timer 或修改 _process。",
		"code": "var sv := SubViewport.new()\nsv.size = Vector2i(640, 360)\nadd_child(sv)\n# 往 sv 里放任意 Godot 3D 或 UI 节点...\nvar r = subviewport(\"my_view\", sv, { \"width\": 640, \"height\": 360, \"radius\": 10 })\n# r 返回 {rect, content_rect, hovered, focused, size, valid}",
		"opts": [
			["args[1] (viewport)", "Godot SubViewport 对象；组件默认将其 update_mode 切到 UPDATE_ALWAYS 保证 CPU 回读能拿到新画面（组件移除/视图停止时自动恢复原设置）"],
			["width / height", "在 CUI 布局中的宽高（cui_size 规则）；默认 width = \"fill\"，height = SubViewport 像素高度"],
			["fit", "\"stretch\"（默认拉伸铺满）/ \"contain\"（等比完整显示留黑边）/ \"cover\"（等比裁切铺满）；鼠标/拖动坐标会按同一矩形与 UV 精确换算"],
			["interactive", "bool，默认 true：转发鼠标/键盘/滚轮到 SubViewport，并吞掉对应 CUI 滚轮与键盘输入；false 时不拦截，鼠标穿透给下层 CUI"],
			["auto_refresh / refresh_interval", "auto_refresh 默认 true：组件在页面提交期间自动驱动 CUI 帧更新像素；refresh_interval（秒）> 0 时可降频回读省资源"],
			["radius / tint", "图片圆角点数（默认 0）与叠色（Color 或颜色 token），均由 CUI 软件绘制器原生处理"],
			["hidpi", "bool，默认 true：按 CUI 槽位逻辑尺寸 × 缩放系数匹配 SubViewport 物理像素缓冲并关闭 size_2d_override 拉伸，实现纹理与字体 1:1 物理像素原生渲染不模糊；false 保持 SubViewport 原始像素尺寸。切换或释放视图自动恢复原尺寸"],
			["焦点规则", "点击交互槽位内部把键盘交给 SubViewport 并清空 CUI 内部文本焦点；点击外部区域或视图失焦后键盘交还给 CUI"],
			["返回值", "Dictionary：{rect, content_rect, hovered（CUI 裁剪感知）, focused, size, valid}"],
		],
	},
	"image": {
		"intro": "image(source, opts) 绘制静态图片，source 可以是 Godot Image 对象，也可以是 res:// / user:// 路径字符串。内部会统一转换为 RGBA8 并缓存纹理句柄，同一 source（或同一 cache_key）跨帧复用 GPU/软件句柄，绝不每帧重建。支持圆角、自定义显示尺寸和 tint 叠色。",
		"code": "image(demo_img, { \"width\": 360, \"height\": 225, \"radius\": 12 })\nimage(demo_img, { \"width\": 180, \"height\": 112, \"radius\": 16, \"tint\": Color(1.0, 0.8, 0.9) })\n# 修改 Image 像素后原位刷新：\n# image(demo_img, { \"refresh\": true })",
		"opts": [
			["width / height", "显示尺寸（数字 / \"fill\" / \"fit\" 等），不传时默认取图片像素宽高对应的点数"],
			["radius", "圆角半径点数，默认 0"],
			["tint", "叠色颜色（Color 或颜色 token），不传入时为原图颜色"],
			["cache_key / refresh", "非空 cache_key 用于跨不同 Image 实例共享缓存项；refresh 为 true 时原位更新纹理像素"],
			["clear_image_cache()", "主动销毁并清空图片纹理句柄缓存；句柄生命周期与 CUI 上下文绑定"],
			["生命周期说明", "字体重启（如切换 use_godot_fonts）时旧句柄自动释放，下一帧按缓存的原 Image 懒重建"],
		],
	},
	"image_viewer": {
		"intro": "image_viewer(id, source, opts) 是可缩放、可平移的图片查看器，自带悬浮缩放工具栏。支持鼠标滚轮缩放、按住拖动平移、双击在适配窗口与 100% 之间切换。视图缩放与偏移按 id 保存在 CuiView 中并跨字体重启保留；checkerboard 棋盘格背景特别适合检查透明通道素材。",
		"code": "image_viewer(\"asset_preview\", demo_img, {\n    \"width\": \"fill\", \"height\": 320,\n    \"checkerboard\": true, \"max_zoom\": 12.0,\n    \"no_toolbar\": false\n})",
		"opts": [
			["width / height", "查看器可视区域宽高；height 默认 360，width 默认填充可用宽度"],
			["max_zoom", "最大缩放倍率，默认 16（<=0 时回退 16）"],
			["no_toolbar", "为 true 时隐藏底部悬浮缩放工具栏（手势缩放平移仍可用）"],
			["checkerboard", "为 true 时绘制棋盘格底纹，用于观察透明像素或抠图边缘"],
			["cache_key / refresh", "图片缓存键与原位像素更新，语义同 image()"],
			["交互手势", "滚轮/捏合缩放 · 拖动平移 · 双击在适配视图与 100% 间切换"],
		],
	},
	"signature_pad": {
		"intro": "signature_pad(id, opts) 是手写签名板，按住鼠标左键在板面拖动即可绘制平滑笔画，本帧笔画有变化时返回 true。笔画数据通过 get_signature_points(id) 读取，返回 points（所有逻辑坐标点）、stroke_ends（每笔累计终点下标）和 stroke_count（笔画数），可用于回放笔迹或导出点集。clear_signature(id) 清空签名。",
		"code": "signature_pad(\"user_sign\", { \"width\": \"fill\", \"height\": 200, \"placeholder\": \"请在此签名\", \"ink\": Color(0.15, 0.25, 0.85) })\nvar data := get_signature_points(\"user_sign\")\nprint(\"笔画数：\", data[\"stroke_count\"], \" 总点数：\", (data[\"points\"] as PackedVector2Array).size())\nif button(\"清除签名\"):\n    clear_signature(\"user_sign\")",
		"opts": [
			["width / height", "签名板宽度（默认 \"fill\"）与高度点数（默认 180）"],
			["placeholder", "空白时显示的提示文字（默认 \"Sign here\"）"],
			["ink", "笔画颜色 Color 或颜色 token（默认前景色 FOREGROUND）"],
			["get_signature_points", "返回 {\"points\": PackedVector2Array, \"stroke_ends\": PackedInt32Array, \"stroke_count\": int}"],
			["clear_signature(id)", "清空指定签名板全部笔画并请求重绘"],
		],
	},
	"calendar": {
		"intro": "calendar(id, default_date, opts) 是内嵌月视图日历，返回当前选中的日期字典 {\"year\", \"month\", \"day\"}。用户改选日期时先更新内部 date_state 再发射 date_changed 信号，跨帧与字体重启保持选中日期（浏览月份视图属于瞬态，重启后回到选中日期所在月）。date_locale 属性控制中英文月份、星期与“今天”文案。注意 calendar 不更新 last_id，get_last_rect() 在它之后仍是上一个控件的矩形。",
		"code": "# 在 _ready 中：date_locale = \"zh\"（中文，周一在前）\nvar today := calendar(\"meeting_cal\", { \"year\": 2027, \"month\": 1, \"day\": 1 }, {})\ndate_changed.connect(func(id, d):\n    print(\"选中日期：%d-%02d-%02d\" % [d[\"year\"], d[\"month\"], d[\"day\"]])\n)",
		"opts": [
			["opts（预留）", "当前 CUI calendar 的 opts 字典为预留参数，传 {} 即可"],
			["default_date (参数)", "首次见到该 id 时的默认日期 {\"year\": int, \"month\": 1..12, \"day\": int}；非法值回退今天"],
			["属性 date_locale", "\"\" 自动跟随系统 locale；以 \"zh\" 开头用中文文案且周一开始，其它（如 \"en\"）用英文"],
			["signal: date_changed", "用户选择日期时发射 date_changed(id, date)，发射前 date_state 已写回"],
			["clear_state(id)", "清除该 id 的 date_state，下一帧按新的 default_date 重新初始化"],
		],
	},
	"date_picker": {
		"intro": "date_picker(id, default_date, opts) 是日期选择触发框，外观像一个表单字段，点击后弹出内嵌日历供选择日期。返回最新日期字典并发射 date_changed 信号，日期状态同样按 id 持久保存。适合预订时间、筛选日期范围、排期表单等空间有限但只需要一个日期输入位的场景。",
		"code": "var start_d := date_picker(\"trip_start\", { \"year\": 2027, \"month\": 5, \"day\": 1 }, {\n    \"label\": \"出发日期\", \"width\": 260\n})\ndate_picker(\"trip_end\", { \"year\": 2027, \"month\": 5, \"day\": 7 }, {\n    \"label\": \"返回日期\", \"placeholder\": \"请选择返回日期\"\n})",
		"opts": [
			["label", "选择框上方的字段标签，不传则不显示标签"],
			["placeholder", "占位提示文本（默认 CUI \"Pick a date\"）"],
			["width", "触发框宽度，默认填充可用宽度，也可传固定点数如 260"],
			["default_date (参数)", "首次初始化时的默认日期字典；date_locale 同样作用于弹出的日历"],
			["signal: date_changed", "日期变化时发射 date_changed(id, date)"],
		],
	},
	"emoji": {
		"intro": "emoji(text, opts) 专门绘制彩色 Emoji 字符（可一次传一个表情符号或复合 Emoji 序列）。当 load_emoji 开启（默认 true）时，封装层通过 CUI 的 platform.draw_emoji 钩子直接调用 Godot TextServer（FreeType + HarfBuzz）渲染系统彩色 Emoji 字体（Windows 为 seguiemj.ttf），完整支持 COLR v1 渐变配色、v0 分层、复合字形与肤色/ZWJ 序列，再以 RGBA 位图进入 CUI 图集缓存。",
		"code": "row_begin({ \"gap\": 14, \"align\": \"center\" })\nemoji(\"\\u{1F600}\", { \"size\": 28 })\nemoji(\"\\u{1F389}\", { \"size\": 40 })\nemoji(\"\\u{1F680}\", { \"size\": 56 })\nrow_end()",
		"opts": [
			["size", "Emoji 边长点数，默认 26，内部钳制到 4..512"],
			["属性 load_emoji", "默认 true；设为 false 并重启上下文后不挂载彩色 Emoji 平台钩子（系统 Emoji 字体加载失败时回退 CUI 内置光栅器）"],
			["图标与文字路径", "图标字体与文字分别走各自字体链；彩色 Emoji 组件、emoji_picker 与画布 draw_emoji 统一走彩色 RGBA 通道"],
		],
	},
	"emoji_picker": {
		"intro": "emoji_picker(id, opts) 是完整的 Emoji 选择面板，内置分组标签、最近使用记录、肤色切换、搜索框与底部预览提示。当用户本帧选中某个 Emoji 时返回该 Emoji 的 UTF-8 字符串，未选中时返回空字符串 \"\"（返回值已拷贝为 Godot String，可安全跨帧保存）。最近使用记录与肤色选择按 id 保存在 CuiView 内。",
		"code": "var picked := emoji_picker(\"chat_emoji_picker\", {\n    \"width\": 360, \"height\": 260, \"size\": 24,\n    \"placeholder\": \"搜索 Emoji\", \"hint\": \"点击表情插入\"\n})\nif picked != \"\":\n    message_text += picked",
		"opts": [
			["width / height / size", "面板宽度（默认最大 360）、网格高度点数（0 用默认 280）与格内 Emoji 尺寸（默认 26）"],
			["placeholder / empty_text", "搜索框占位文本（默认 \"Search emoji\"）与无搜索结果提示（默认 \"No emoji found\"）"],
			["hint", "底部预览区默认提示文字（默认 \"Pick an emoji\"）"],
			["no_search", "为 true 时隐藏顶部搜索输入行"],
			["状态持久化", "最近使用缓冲（1024 字节）与肤色 tone 随 id 跨帧保存，clear_state(id) 可重置"],
		],
	},
	"terminal": {
		"intro": "terminal(id, opts) 提供带 ANSI 颜色输出缓冲、命令提示符和命令历史记录的内嵌终端。每个 id 拥有独立的固定容量缓冲（256 KiB 文本环 + 8192 行记录），跨字体重启保留。用户在输入行按 Enter 发射 terminal_command(id, command)，处理器中可安全调用 terminal_write 回写输出；空选区按 Ctrl+C 发射 terminal_interrupt。注意 CUI 终端采用固定等宽字符网格逐码点定位，英文等宽（ASCII）输出对齐最佳，宽字符中文建议放在普通文本组件中展示。",
		"code": "terminal(\"repl_term\", { \"height\": 280, \"prompt\": \"cui$ \", \"size\": 13 })\nterminal_command.connect(func(id, cmd):\n    if cmd.strip_edges() == \"clear\":\n        terminal_clear(id)\n    else:\n        terminal_write(id, \"Executed: \" + cmd + \"\\n\")\n)\nterminal_write(\"repl_term\", \"\\u001b[32mReady\\u001b[0m\\n\")  # ANSI 颜色码，建议使用 ASCII 输出",
		"opts": [
			["width / height", "终端尺寸；width 默认填充，height 默认 320 点（负数填满可用高度）"],
			["size / prompt", "终端字号点数（默认 13）与提示符字符串（默认 \"$ \"）"],
			["no_input", "为 true 时隐藏底部输入行，仅作为只读输出日志视图使用"],
			["terminal_write / terminal_clear", "追加输出（支持 \\n \\t 与 ANSI 颜色转义，可在帧外或信号内调用）与清空缓冲"],
			["等宽网格特性", "终端按单字符等宽单元绘制文本（每码点 1 格），ASCII 等宽输出最整齐"],
			["信号", "terminal_command(id, command) 与 terminal_interrupt(id)"],
		],
	},
	"dropzone": {
		"intro": "dropzone(id, opts) 是文件投放区，接收系统窗口拖入的文件：在 Windows 非嵌入窗口上由原生 OLE IDropTarget 桥自动接管 DragEnter/Over/Leave 悬停高亮与精确落点（也可调用 drop_files 手动投递）。accept 按分号分隔的扩展名过滤（如 \"png;jpg;pdf\"），被接受的文件通过返回值 PackedStringArray 与 dropzone_files_dropped 信号给出且不会跨帧重复发射。open_on_click 默认 false，点击投放区默认只发射 dropzone_clicked。",
		"code": "var files := dropzone(\"asset_drop\", {\n    \"accept\": \"png;jpg;pdf\", \"title\": \"拖入素材文件\",\n    \"description\": \"仅接受 PNG / JPG / PDF\", \"height\": 160\n})\n# 手动模拟投递（local_pos 为视图内逻辑坐标，决定落入哪个投放区）：\ndrop_files(PackedStringArray([\"C:/demo/a.png\"]), Vector2(560, 320))",
		"opts": [
			["accept", "允许的文件扩展名，分号分隔（如 \"png;jpg;pdf\"），不传接收全部类型"],
			["title / description / icon", "主标题、副说明与顶部图标名（默认上传图标）"],
			["height / compact", "高度点数（默认 168）；compact: true 切换为单行紧凑模式（高 64）"],
			["open_on_click / dialog_opts", "open_on_click 为 true 时点击自动 call_deferred 打开原生对话框（绝不帧内同步弹窗）；dialog_opts 传对话框 opts"],
			["set_file_hover(hover, pos) / 查询", "Windows 上系统拖拽悬停由原生 OLE 桥自动驱动，此方法用于手动模拟/转发；has_native_file_drag() 查原生桥是否激活，is_file_drag_hovering() 查当前是否有文件悬停"],
			["信号与回调", "dropzone_files_dropped(id, files)、dropzone_clicked(id) 与视图自身 files_dropped(files)"],
		],
	},
	"file_dialog": {
		"intro": "open_file_dialog(opts) 通过 Godot DisplayServer 弹出操作系统原生文件对话框，完成后异步发射 file_dialog_result(ok, files, tag)。mode 支持 open_file / open_files / open_dir / open_any / save_file（或整数 0..4），tag 会原样带回方便同时区分多个业务请求。它有异步保护：即使在 frame_callback 内调用也会自动 call_deferred 到帧外打开，不会阻塞或重入当前 UI 帧。若平台不支持则发射 file_dialog_error(tag) 并返回 false。",
		"code": "open_file_dialog({\n    \"mode\": \"open_files\",          # open_file / open_files / open_dir / open_any / save_file\n    \"title\": \"选择素材图片\",\n    \"filters\": [\"*.png;*.jpg\", \"*.pdf\"],\n    \"tag\": \"import_assets\"\n})\nfile_dialog_result.connect(func(ok, files, tag):\n    if ok:\n        print(tag, \" 选择了：\", files)\n)",
		"opts": [
			["mode", "\"open_file\"（默认）/ \"open_files\" / \"open_dir\" / \"open_any\" / \"save_file\" 或 0..4"],
			["title / current_directory / filename", "对话框标题、初始目录路径与初始文件名（另存为常用）"],
			["filters / show_hidden", "过滤器数组如 [\"*.png;*.jpg\", \"*.pdf\"]；是否显示隐藏文件"],
			["tag", "自定义请求标记字符串，随 file_dialog_result(ok, files, tag) 原样返回"],
			["信号 file_dialog_result / file_dialog_error", "关闭对话框后发射结果（ok 为 false 表示取消）；不支持或调用失败时发射 file_dialog_error(tag)"],
			["测试注意", "真实点击会弹出系统模态窗口，自动化测试请勿点击触发按钮（本 demo 冒烟测试仅验证页面导航）"],
		],
	},
	"title_bar": {
		"intro": "当 CuiView 的 custom_title_bar 属性设为 true 时，所属 Window 会被置为无边框（FLAG_BORDERLESS，多实例共享引用计数与原始值备份），并注册 CUI 窗口平台钩子：title_bar_begin(id, opts) 渲染自定义标题栏，右侧自动绘制最小化、最大化/还原、关闭按钮，空白区域支持原生窗口拖动、双击最大化/还原。窗口标志在所有持有视图释放后自动恢复，字体重启也不会丢失。上方页内预览展示标题栏结构；点击按钮会在独立非嵌入的原生 OS 窗口中打开完整的 custom_title_bar 实时演示（不嵌入遮挡文档）。",
		"code": "# 在子 Window 内添加一个 CuiView 并开启 custom_title_bar：\nview.custom_title_bar = true\nview.frame_callback = func():\n    view.title_bar_begin(\"app_tb\", { \"title\": \"我的无边框应用\", \"icon\": \"sparkles\" })\n    # 标题文字右侧、窗口按钮左侧还可以放自定义按钮\n    view.title_bar_end()\n    view.label(\"窗口正文内容\")",
		"opts": [
			["icon / title", "标题栏左侧图标名与标题文字（都可选）"],
			["no_border", "为 true 时去掉标题栏底部边框线（默认 false）"],
			["no_window_buttons", "为 true 时隐藏右侧最小化/最大化/关闭按钮（默认 false）"],
			["属性 custom_title_bar", "布尔属性：开启后把所属 Window 设为 FLAG_BORDERLESS 并挂上拖动/双击/窗口按钮钩子"],
			["窗口行为与生命周期", "关闭属性、视图离树或释放时按引用计数恢复窗口原始 borderless；子 Window 可连接 close_requested 信号释放窗口"],
		],
	},
	"accessibility": {
		"intro": "accessibility_enabled 开启后，CuiView 会启用 CUI 语义收集并在帧完成时通过 Godot 4.7 原生无障碍系统（Windows AccessKit）同步语义子元素：button 映射为按钮角色、checkbox 映射为复选框、input/textarea 映射为文本输入框角色，并推送 role、name、value（密码框恒推空串保护隐私）、bounds 与点击/聚焦动作。脚本还可随时调用 get_accessibility_snapshot() 获取最近一次已完成帧的被动语义快照数组。未运行读屏器时快照同样可用。",
		"code": "accessibility_enabled = true\n# 完成至少一帧后读取语义快照：\nfor item in get_accessibility_snapshot():\n    print(item[\"role\"], \" | \", item[\"name\"], \" | \", item[\"value\"], \" | \", item[\"rect\"])\naccessibility_action.connect(func(id, action, data):\n    last_event = \"收到无障碍动作 %d\" % action\n)",
		"opts": [
			["属性 accessibility_enabled", "默认 false；开启后推送 AccessKit 元素并启用语义快照收集，字体重启后自动恢复"],
			["get_accessibility_snapshot()", "返回 Array[Dictionary]，每项含 id、role、name、value、state、rect（逻辑点）"],
			["role 映射", "\"button\" → ROLE_BUTTON，\"checkbox\" → ROLE_CHECK_BOX，\"text_field\" → 单行/多行文本框角色"],
			["密码隐私", "password: true 的输入框在快照与 AccessKit 中的 value 始终为空字符串 \"\""],
			["signal: accessibility_action", "读屏器触发 ACTION_CLICK / ACTION_FOCUS 时发射 accessibility_action(id, action, data)，桥接已先请求 CUI 焦点"],
		],
	},
}

const IMG_TINTS := [
	{"name": "原色", "color": Color(1, 1, 1, 0)},
	{"name": "暖色滤镜", "color": Color(1.0, 0.78, 0.62, 1.0)},
	{"name": "冷色滤镜", "color": Color(0.62, 0.85, 1.0, 1.0)},
	{"name": "柔粉滤镜", "color": Color(1.0, 0.68, 0.88, 1.0)},
]

var current_page: String = "overview"
var last_event: String = "欢迎使用 CUI 组件文档，从左侧选择一个组件开始探索"
var nav_rects: Dictionary = {}
var theme_button_rect: Rect2 = Rect2()
var preview_rects: Dictionary = {}
var primary_clicks: int = 0

var docs: Dictionary = {}
var _ext_preview_map: Dictionary = {}
var _method_first_page: Dictionary = {}
var page_render_counts: Dictionary = {}
var demo_img: Image
var nav_filter: String = ""
var link_clicks: int = 0
var heart_likes: int = 0
var img_tint_idx: int = 0
var _sv_demo: SubViewport = null
var _sv_interactive := true
var _sv_fit := "contain"
var _sv_state := {}
var _sv_last_info := {}
var viewer_checkerboard: bool = true
var viewer_no_toolbar: bool = false
var sig_ink_mode: int = 0
var cal_date: Dictionary = {"year": 2027, "month": 1, "day": 1}
var dp_date_a: Dictionary = {"year": 2027, "month": 5, "day": 1}
var dp_date_b: Dictionary = {"year": 2027, "month": 5, "day": 7}
var picked_emoji: String = "🎉"
var drop_events: Array[String] = []
var dialog_status: String = "尚未打开原生对话框（点击上方按钮体验真实系统对话框）"
var term_cmd_count: int = 0
var demo_child_win: Window = null

var _drop_rect: Rect2 = Rect2(340, 280, 400, 170)
var _pending_drop: Dictionary = {}
var a11y_snapshot_cache: Array = []
var _a11y_sync_val: bool = false
var _hdr_fonts_sync_val: bool = true


func _ready() -> void:
	docs = DOCS.duplicate()
	for k in DOCS_B.keys():
		docs[k] = DOCS_B[k]
	for k in DOCS_C.keys():
		docs[k] = DOCS_C[k]
	_load_ext_catalogs()
	demo_img = _make_demo_image()
	frame_callback = _build_ui

	text_submitted.connect(_on_text_submitted)
	toggled.connect(_on_toggled)
	slider_changed.connect(_on_slider_changed)
	selection_changed.connect(_on_selection_changed)
	date_changed.connect(_on_date_changed)
	terminal_command.connect(_on_terminal_command)
	terminal_interrupt.connect(_on_terminal_interrupt)
	dropzone_files_dropped.connect(_on_dropzone_files_dropped)
	dropzone_clicked.connect(_on_dropzone_clicked)
	file_dialog_result.connect(_on_file_dialog_result)
	file_dialog_error.connect(_on_file_dialog_error)
	accessibility_action.connect(_on_accessibility_action)

	terminal_write("term_main", "\u001b[36mCUI Embedded Terminal Ready\u001b[0m  -  type 'help' for demo commands (hello, stats, clear)\n")

	var a11y_timer := Timer.new()
	a11y_timer.wait_time = 0.25
	a11y_timer.timeout.connect(_refresh_a11y_cache)
	add_child(a11y_timer)
	a11y_timer.start()
	tick_callback = _on_anim_tick


const ANIMATED_PREVIEW_PAGES := {
	"now_playing": true, "voice_wave": true, "voice_note": true, "voice_session": true, "voice_orb": true,
	"canvas": true, "push_clip": true, "live_cursors": true, "draw_arc": true, "draw_polyline": true,
	"gradient_text": true, "shimmer_text": true, "typewriter": true, "word_rotate": true,
}


func _on_anim_tick(_delta: float) -> void:
	if ANIMATED_PREVIEW_PAGES.has(current_page) and is_visible_in_tree():
		request_frame()



func _load_ext_catalogs() -> void:
	var cat_index := {}
	for ci in CATALOG.size():
		cat_index[str(CATALOG[ci]["category"])] = ci
	for path in EXT_CATALOG_SCRIPTS:
		var script_res = load(path)
		if script_res == null:
			push_error("缺少组件目录脚本: " + path)
			continue
		var inst = script_res.new()
		var default_cat := str(inst.category_name())
		var new_docs: Dictionary = inst.docs()
		for raw_it in inst.items():
			var it: Dictionary = raw_it.duplicate(true)
			var pid := str(it.get("id", ""))
			if pid.is_empty() or docs.has(pid) or not new_docs.has(pid):
				continue
			if not it.has("title"):
				it["title"] = pid
			if not it.has("method"):
				it["method"] = pid
			if not it.has("brief"):
				it["brief"] = ""
			docs[pid] = new_docs[pid]
			var cname := str(it.get("cat", default_cat))
			if not cat_index.has(cname):
				cat_index[cname] = CATALOG.size()
				CATALOG.append({"category": cname, "items": []})
			CATALOG[int(cat_index[cname])]["items"].append(it)
			_ext_preview_map[pid] = inst
			var mlist: Array = it.get("methods", [])
			for m in mlist:
				var ms := str(m)
				if not _method_first_page.has(ms):
					_method_first_page[ms] = pid


func get_method_page(method: String) -> String:
	return str(_method_first_page.get(method, ""))


func _refresh_a11y_cache() -> void:
	if accessibility_enabled and current_page == "accessibility":
		a11y_snapshot_cache = get_accessibility_snapshot()
		request_frame()


func _exit_tree() -> void:
	if is_instance_valid(demo_child_win):
		demo_child_win.queue_free()


func get_page_ids() -> PackedStringArray:
	var ids := PackedStringArray(["overview"])
	for cat in CATALOG:
		for item in cat["items"]:
			ids.append(str(item["id"]))
	return ids


func go_to_page(page_id: String) -> void:
	if page_id != "overview" and not docs.has(page_id):
		return
	current_page = page_id
	if current_page != "accessibility" and accessibility_enabled:
		accessibility_enabled = false
		clear_state("a11y_page_switch")
		a11y_snapshot_cache = []
	request_frame()


func _flat_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for cat in CATALOG:
		for item in cat["items"]:
			out.append(str(item["id"]))
	return out


func _category_of(page_id: String) -> String:
	for cat in CATALOG:
		for item in cat["items"]:
			if item["id"] == page_id:
				return str(cat["category"])
	return "文档概览"


func _item_of(page_id: String) -> Dictionary:
	for cat in CATALOG:
		for item in cat["items"]:
			if item["id"] == page_id:
				return item
	return {}


func _item_title(page_id: String) -> String:
	var it := _item_of(page_id)
	return str(it.get("title", page_id))


# ---------- 信号处理 ----------

func _on_text_submitted(id: String, text: String) -> void:
	last_event = "text_submitted：%s 提交「%s」" % [id, text]
	request_frame()


func _on_toggled(id: String, pressed: bool) -> void:
	if id == "a11y_page_switch":
		accessibility_enabled = pressed
		_a11y_sync_val = pressed
		if not pressed:
			a11y_snapshot_cache = []
	elif id == "hdr_godot_fonts":
		use_godot_fonts = pressed
		_hdr_fonts_sync_val = pressed
		last_event = "切换 use_godot_fonts = %s" % pressed
		request_frame()
		return
	last_event = "toggled：%s → %s" % [id, "开启" if pressed else "关闭"]
	request_frame()


func _on_slider_changed(id: String, value: float) -> void:
	last_event = "slider_changed：%s = %.2f" % [id, value]


func _on_selection_changed(id: String, index: int) -> void:
	if id == "hdr_accent" or id == "hdr_font_scale":
		return
	last_event = "selection_changed：%s 选中第 %d 项" % [id, index]
	request_frame()


func _on_date_changed(id: String, date: Dictionary) -> void:
	last_event = "date_changed：%s → %d-%02d-%02d" % [id, int(date.get("year", 0)), int(date.get("month", 0)), int(date.get("day", 0))]
	request_frame()


func _on_terminal_command(id: String, command: String) -> void:
	if id != "term_main":
		return
	term_cmd_count += 1
	last_event = "terminal_command：收到命令「%s」" % command
	var cmd := command.strip_edges()
	match cmd:
		"help":
			terminal_write(id, "\u001b[33mAvailable demo commands:\u001b[0m\n  help   Show this help message\n  hello  Print a greeting from CUI\n  stats  Print current render statistics\n  clear  Clear terminal buffer\n  (ASCII commands echo below; non-ASCII input is logged in the status bar)\n")
		"hello":
			terminal_write(id, "\u001b[32mHello from CUI!\u001b[0m Written via terminal_write() inside terminal_command signal.\n")
		"stats":
			var st := get_stats()
			terminal_write(id, "Buffer %dx%d px | scale=%.2f | draw_calls=%d | render=%.2fms\n" % [int(st["width_px"]), int(st["height_px"]), float(st["scale"]), int(st["draw_calls"]), float(st["render_ms"])])
		"clear":
			terminal_clear(id)
		"":
			pass
		_:
			if _is_ascii(cmd):
				terminal_write(id, "\u001b[35mcui:\u001b[0m command \"%s\" (#%d) received. Type 'help' for help.\n" % [cmd, term_cmd_count])
			else:
				terminal_write(id, "\u001b[33mcui:\u001b[0m non-ASCII command (#%d) received; see last_event in the status bar.\n" % term_cmd_count)
	request_frame()


func _is_ascii(s: String) -> bool:
	for b in s.to_utf8_buffer():
		if b >= 128:
			return false
	return true


func _on_terminal_interrupt(id: String) -> void:
	if id == "term_main":
		terminal_write(id, "\u001b[31m^C interrupt:\u001b[0m received terminal_interrupt signal\n")
	last_event = "terminal_interrupt：用户按下 Ctrl+C"
	request_frame()


func _on_dropzone_files_dropped(id: String, files: PackedStringArray) -> void:
	var names: Array[String] = []
	for f in files:
		names.append(f.get_file())
	drop_events.push_front("接受 %d 个文件：%s" % [files.size(), ", ".join(names)])
	while drop_events.size() > 6:
		drop_events.pop_back()
	last_event = "dropzone_files_dropped：接收 %d 个文件" % files.size()
	request_frame()


func _on_dropzone_clicked(id: String) -> void:
	drop_events.push_front("点击了投放区 %s（open_on_click=false，未弹对话框）" % id)
	while drop_events.size() > 6:
		drop_events.pop_back()
	last_event = "dropzone_clicked：用户点击了投放区"
	request_frame()


func _on_file_dialog_result(ok: bool, files: PackedStringArray, tag: String) -> void:
	if ok:
		dialog_status = "file_dialog_result(ok=true, tag=%s)：\n%s" % [tag, "\n".join(files)]
	else:
		dialog_status = "file_dialog_result(ok=false, tag=%s)：用户取消或关闭了对话框" % tag
	last_event = "原生文件对话框返回：%s" % ("确认" if ok else "取消")
	request_frame()


func _on_file_dialog_error(tag: String) -> void:
	dialog_status = "平台不支持原生文件对话框或调用失败（file_dialog_error, tag=%s）" % tag
	last_event = "file_dialog_error：" + tag
	request_frame()


func _on_accessibility_action(id: int, action: int, _data: Variant) -> void:
	last_event = "accessibility_action：cui_id=%d action=%d" % [id, action]
	request_frame()


# ---------- 程序化示例图片 ----------

func _make_demo_image() -> Image:
	var w := 640
	var h := 400
	var data := PackedByteArray()
	data.resize(w * h * 4)
	for y in h:
		var fy := float(y) / float(h)
		for x in w:
			var fx := float(x) / float(w)
			var r := lerpf(0.20, 0.99, minf(fy * 1.45, 1.0))
			var g := lerpf(0.22, 0.71, minf(fy * 1.45, 1.0))
			var b := lerpf(0.46, 0.43, minf(fy * 1.45, 1.0))
			# 星星
			if y < 150:
				var hsh := (x * 73856093) ^ (y * 19349663)
				if (hsh & 1023) == 7:
					r = 0.95
					g = 0.95
					b = 1.0
			# 太阳光晕与圆盘
			var dx := (float(x) - 455.0) / w
			var dy := (float(y) - 128.0) / h
			var dist := sqrt(dx * dx + dy * dy)
			if dist < 0.115:
				var glow := (1.0 - dist / 0.115) * 0.28
				r = minf(1.0, r + glow)
				g = minf(1.0, g + glow * 0.8)
			if dist < 0.068:
				r = 1.0
				g = 0.93
				b = 0.74
			# 三层远山
			var ridge1 := 0.58 + 0.075 * sin(fx * 11.0) + 0.04 * sin(fx * 27.0 + 1.3)
			if fy > ridge1:
				r = lerpf(0.53, 0.36, fy)
				g = lerpf(0.36, 0.25, fy)
				b = lerpf(0.58, 0.46, fy)
			var ridge2 := 0.70 + 0.06 * sin(fx * 15.0 + 2.1) + 0.03 * sin(fx * 39.0)
			if fy > ridge2:
				r = lerpf(0.28, 0.20, fy)
				g = lerpf(0.26, 0.22, fy)
				b = lerpf(0.50, 0.38, fy)
			var ridge3 := 0.83 + 0.04 * sin(fx * 19.0 + 4.0) + 0.018 * sin(fx * 51.0)
			if fy > ridge3:
				r = 0.11
				g = 0.19
				b = 0.29
			var i := (y * w + x) * 4
			data[i] = clampi(int(r * 255.0), 0, 255)
			data[i + 1] = clampi(int(g * 255.0), 0, 255)
			data[i + 2] = clampi(int(b * 255.0), 0, 255)
			data[i + 3] = 255
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)


# ---------- 主界面框架 ----------

func _build_ui() -> void:
	nav_rects.clear()
	preview_rects.clear()
	if not _pending_drop.is_empty():
		var paths: PackedStringArray = _pending_drop.get("paths", PackedStringArray())
		var pos: Vector2 = _pending_drop.get("pos", Vector2(560, 320))
		_pending_drop = {}
		drop_files(paths, pos)

	column_begin({"pad": 0, "gap": 0, "width": "fill", "height": "fill"})
	_build_header()
	row_begin({"width": "fill", "height": "fill", "gap": 0, "align": "stretch"})
	_build_sidebar()
	scroll_begin({"id": "page_scroll_" + current_page, "width": "fill", "height": "fill", "pad": 22, "gap": 12})
	column_begin({"width": "fill", "gap": 12})
	if current_page == "overview":
		_build_overview()
	else:
		_build_doc_page(current_page)
	column_end()
	scroll_end()
	row_end()
	separator()
	row_begin({"width": "fill", "height": 28, "pad_x": 16, "gap": 10, "align": "center"})
	muted("最近事件：" + last_event)
	spacer()
	var st := get_stats()
	muted("%d×%d px · scale %.2f · render %.2f ms · %s" % [int(st["width_px"]), int(st["height_px"]), float(st["scale"]), float(st["render_ms"]), "Godot 字体" if use_godot_fonts else "CUI 内置字体"])
	row_end()
	column_end()


func _build_header() -> void:
	box_begin({"dir": "row", "width": "fill", "height": 58, "pad_x": 18, "gap": 10, "align": "center", "bg": "surface"})
	column_begin({"gap": 1, "width": 286})
	heading("CUI 组件文档", 2)
	secondary("Godot 4.7 GDExtension · 组件参考与实时预览")
	column_end()
	spacer()
	if button("亮色主题" if dark_mode else "暗色主题", {
		"variant": "outline", "size": "sm", "width": 96,
		"icon": "moon" if dark_mode else "sun",
		"tooltip": "切换 dark_mode（亮色 / 暗色主题）",
	}):
		dark_mode = not dark_mode
		last_event = "切换主题：dark_mode = %s" % dark_mode
	theme_button_rect = get_last_rect()

	muted("强调色")
	var acc_idx := select("hdr_accent", PackedStringArray(ACCENTS), accent, {"width": 104})
	if acc_idx != accent:
		accent = acc_idx
		last_event = "切换强调色 accent = %d（%s）" % [acc_idx, ACCENTS[acc_idx]]

	muted("字号")
	var fs_idx := select("hdr_font_scale", PackedStringArray(FONT_SCALE_LABELS), FONT_SCALE_VALUES.find(font_scale), {"width": 86})
	if fs_idx >= 0 and fs_idx < FONT_SCALE_VALUES.size() and not is_equal_approx(float(FONT_SCALE_VALUES[fs_idx]), font_scale):
		font_scale = float(FONT_SCALE_VALUES[fs_idx])
		last_event = "切换 font_scale = %.2f" % font_scale

	if use_godot_fonts != _hdr_fonts_sync_val:
		clear_state("hdr_godot_fonts")
		_hdr_fonts_sync_val = use_godot_fonts
	toggle("hdr_godot_fonts", "Godot 字体", use_godot_fonts)
	muted("hinting")
	box_end()
	separator()


func _build_sidebar() -> void:
	box_begin({"dir": "column", "width": NAV_W, "height": "fill", "bg": "surface", "pad": 12, "gap": 8, "border": 1.0, "border_color": "border"})
	nav_filter = search("nav_filter", {"placeholder": "过滤组件（中文/英文）…", "width": "fill"})
	var ov_sel := current_page == "overview"
	if button("概览 Overview", {"variant": "secondary" if ov_sel else "ghost", "size": "sm", "width": "fill", "icon": "sparkles", "selected": ov_sel}):
		go_to_page("overview")
	var r_ov := get_last_rect()
	if r_ov.size.y > 0.0 and r_ov.position.y >= NAV_VIEW_TOP - 40.0 and r_ov.end.y <= NAV_VIEW_BOTTOM:
		nav_rects["overview"] = r_ov

	scroll_begin({"id": "nav_scroll", "width": "fill", "height": "fill", "pad": 2, "gap": 4})
	column_begin({"width": "fill", "gap": 3})
	var q := nav_filter.strip_edges().to_lower()
	var first_group := true
	for cat in CATALOG:
		var matched: Array = []
		for item in cat["items"]:
			if q == "":
				matched.append(item)
			else:
				var hay := (str(item["id"]) + " " + str(item["title"]) + " " + str(item["method"]) + " " + str(cat["category"])).to_lower()
				if hay.contains(q):
					matched.append(item)
		if matched.is_empty():
			continue
		if not first_group:
			gap(8)
		first_group = false
		text(str(cat["category"]), {"size": 11, "font": "medium", "color": "text_muted", "width": "fill"})
		for item in matched:
			var pid := str(item["id"])
			var sel := current_page == pid
			if button(str(item["title"]), {
				"variant": "secondary" if sel else "ghost",
				"size": "sm", "width": "fill", "selected": sel,
				"tooltip": str(item["brief"]),
			}):
				go_to_page(pid)
			var r := get_last_rect()
			if r.size.y > 0.0 and r.position.y >= NAV_VIEW_TOP and r.end.y <= NAV_VIEW_BOTTOM:
				nav_rects[pid] = r
	if not q.is_empty() and _has_no_match(q):
		muted("未找到匹配「%s」的组件" % nav_filter)
	column_end()
	scroll_end()
	box_end()


func _has_no_match(q: String) -> bool:
	for cat in CATALOG:
		for item in cat["items"]:
			var hay := (str(item["id"]) + " " + str(item["title"]) + " " + str(item["method"]) + " " + str(cat["category"])).to_lower()
			if hay.contains(q):
				return false
	return true

# ---------- 概览与文档页框架 ----------

func _kv_row(k: String, v: String, kw: float = 148.0) -> void:
	row_begin({"width": "fill", "gap": 10, "align": "start"})
	box_begin({"width": kw, "dir": "column", "gap": 0, "clip": true})
	muted(k)
	box_end()
	text(v, {"width": "fill", "size": 13})
	row_end()


func _build_overview() -> void:
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 12, "pad": 18, "gap": 8, "width": "fill"})
	row_begin({"gap": 8, "align": "center", "wrap": true})
	badge("组件库文档", {"tone": "accent", "dot": true})
	badge("%d 个组件页 + 概览" % (get_page_ids().size() - 1), {"tone": "info"})
	badge("Godot 4.7 GDExtension", {"tone": "success"})
	row_end()
	heading("CUI 组件文档与实时预览", 1)
	text("CUI 是一个用 C 编写的轻量立即模式（Immediate Mode）UI 库，本项目通过 GDExtension 把它完整封装为 Godot 的 CuiView 控件。本应用按功能分为 %d 大类、共 %d 个组件独立介绍页（另含概览页，覆盖 %d 个扩展方法）：左侧支持按中文标题或英文方法名实时过滤，右侧每页提供可直接交互的实时预览、干净的 GDScript 调用示例与 opts 参数说明。" % [CATALOG.size(), get_page_ids().size() - 1, get_cui_methods().size()], {"width": "fill", "size": 14, "line_height": 1.55, "color": "text_secondary"})
	row_begin({"gap": 10, "wrap": true, "align": "center"})
	if button("开始浏览：按钮 button →", {"variant": "primary", "icon": "sparkles"}):
		go_to_page("button")
	if button("查看表单控件", {"variant": "outline"}):
		go_to_page("input")
	if button("试试内嵌终端", {"variant": "outline"}):
		go_to_page("terminal")
	secondary("右上角可随时切换主题、8 种强调色、Godot 字体渲染与全局字号缩放。")
	row_end()
	box_end()

	row_begin({"width": "fill", "gap": 16, "align": "start"})
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 16, "gap": 8, "width": 408})
	heading("库特性一览", 3)
	_feature_row("软件渲染", "CUI 软件光栅化到 RGBA 缓冲，再经 ImageTexture 绘制，跨渲染后端一致")
	_feature_row("中文与 CJK", "默认加载微软雅黑等系统 CJK fallback，也可指定 TTF/TTC/OTF 路径")
	_feature_row("Godot IME", "中文输入法候选窗跟随 CUI 光标，Godot 叠加绘制预编辑文本")
	_feature_row("Godot 字体互通", "use_godot_fonts 默认开启：TextServer FreeType hinting 位图与度量 + CUI 布局")
	_feature_row("1.25 高清拉伸", "canvas_items 1.25 下逻辑 1100×760 映射到物理 1375×950，像素 1:1 对齐")
	_feature_row("状态与信号", "控件状态按 id 跨帧保存；toggled / text_changed 等信号驱动业务逻辑")
	box_end()

	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 16, "gap": 8, "width": 408})
	heading("实时运行信息（get_stats）", 3)
	var st := get_stats()
	_kv_row("物理纹理尺寸", "%d × %d px（逻辑 %.0f×%.0f）" % [int(st["width_px"]), int(st["height_px"]), size.x, size.y], 128)
	_kv_row("软件渲染 scale", "%.3f（计入 stretch_transform）" % float(st["scale"]), 128)
	_kv_row("帧耗时", "render %.2f ms · upload %.2f ms" % [float(st["render_ms"]), float(st["upload_ms"])], 128)
	_kv_row("绘制与帧数", "%d draw_calls · 第 %d 帧" % [int(st["draw_calls"]), int(st["frames"])], 128)
	_kv_row("字体方案", "use_godot_fonts=%s · 当前上下文 godot_fonts=%s" % [str(use_godot_fonts), str(st["godot_fonts"])], 128)
	_kv_row("主题与强调色", "%s · accent %d（%s）· font_scale %.2f" % ["暗色" if dark_mode else "亮色", accent, ACCENTS[clampi(accent, 0, ACCENTS.size() - 1)], font_scale], 128)
	_kv_row("图片与无障碍", "图片缓存 %d 项 · 有效句柄 %d · a11y %s" % [int(st.get("image_cache_size", 0)), int(st.get("image_handles", 0)), "开" if accessibility_enabled else "关"], 128)
	box_begin({"dir": "column", "width": "fill", "gap": 2, "clip": true})
	text("font_info: " + get_font_info(), {"font": "mono", "size": 11, "width": "fill", "color": "text_secondary"})
	box_end()
	box_end()
	row_end()

	heading("分类导览（%d 大类 · %d 个组件页）" % [CATALOG.size(), get_page_ids().size() - 1], 2)
	row_begin({"width": "fill", "gap": 14, "wrap": true, "align": "start"})
	for ci in CATALOG.size():
		var cat: Dictionary = CATALOG[ci]
		var items: Array = cat["items"]
		box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 14, "gap": 8, "width": 404})
		row_begin({"width": "fill", "align": "center", "gap": 8})
		heading(str(cat["category"]), 3)
		spacer()
		badge("%d 个组件" % items.size(), {"size": "sm", "tone": "neutral"})
		row_end()
		var names: Array[String] = []
		for ni in mini(items.size(), 8):
			names.append(str(items[ni]["method"]))
		var names_txt := "、".join(names) + (" 等 %d 项" % items.size() if items.size() > 8 else "")
		text("包含：" + names_txt, {"width": "fill", "size": 12, "color": "text_secondary"})
		row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
		if button("进入分类 →###ov_cat_%d" % ci, {"variant": "primary" if ci == 0 else "outline", "size": "sm", "icon_right": "arrow_right"}):
			go_to_page(str(items[0]["id"]))
		for qi in mini(2, items.size()):
			var qit: Dictionary = items[qi]
			if button("直达 %s###ov_q_%s" % [str(qit["id"]), str(qit["id"])], {"variant": "ghost", "size": "sm"}):
				go_to_page(str(qit["id"]))
		row_end()
		box_end()
	row_end()


func _feature_row(tag: String, desc: String) -> void:
	row_begin({"width": "fill", "gap": 10, "align": "start"})
	box_begin({"dir": "column", "width": 112, "gap": 0})
	label(tag)
	box_end()
	text(desc, {"width": "fill", "size": 12, "color": "text_secondary"})
	row_end()


func _build_doc_page(page_id: String) -> void:
	var item := _item_of(page_id)
	if item.is_empty() or not docs.has(page_id):
		current_page = "overview"
		return
	var doc: Dictionary = docs[page_id]
	var flat := _flat_ids()
	var idx := flat.find(page_id)

	row_begin({"width": "fill", "gap": 10, "align": "center"})
	badge(_category_of(page_id), {"tone": "accent"})
	code("CuiView::%s()" % str(item["method"]))
	spacer()
	muted("组件页 %d / %d" % [idx + 1, flat.size()])
	row_end()

	heading(str(item["title"]), 1)
	text(str(doc["intro"]), {"width": "fill", "max_width": 840, "size": 14, "line_height": 1.5, "color": "text_secondary"})

	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 18, "gap": 10, "width": "fill", "max_width": 840})
	row_begin({"width": "fill", "align": "center", "gap": 8})
	label("实时预览")
	spacer()
	muted("可直接点击、输入或拖拽 · 控件状态按 id 跨页保持")
	row_end()
	separator()
	_render_preview(page_id)
	box_end()

	label("调用示例（GDScript）")
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 14, "gap": 6, "width": "fill", "max_width": 840})
	text(str(doc["code"]), {"font": "mono", "size": 12, "width": "fill", "line_height": 1.45})
	box_end()

	label("参数 / opts 说明与相关 API")
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad_x": 16, "pad_y": 10, "gap": 8, "width": "fill", "max_width": 840})
	var rows: Array = doc["opts"]
	for i in rows.size():
		var pair: Array = rows[i]
		var key := str(pair[0])
		row_begin({"width": "fill", "gap": 14, "align": "start"})
		box_begin({"dir": "column", "width": 196, "gap": 0, "clip": true})
		if key.length() <= 20:
			code(key)
		else:
			text(key, {"font": "mono", "size": 11, "width": "fill"})
		box_end()
		text(str(pair[1]), {"width": "fill", "size": 13})
		row_end()
		if i < rows.size() - 1:
			separator()
	box_end()

	separator()
	row_begin({"width": "fill", "gap": 12, "align": "center"})
	if button("← 上一个###doc_prev", {"variant": "outline", "width": 124}):
		var prev_id := flat[(idx - 1 + flat.size()) % flat.size()]
		go_to_page(prev_id)
	secondary("%s" % _item_title(flat[(idx - 1 + flat.size()) % flat.size()]))
	spacer()
	secondary("下一个：%s" % _item_title(flat[(idx + 1) % flat.size()]))
	if button("下一个 →###doc_next", {"variant": "primary", "width": 124}):
		var next_id := flat[(idx + 1) % flat.size()]
		go_to_page(next_id)
	row_end()


func _render_preview(page_id: String) -> void:
	page_render_counts[page_id] = int(page_render_counts.get(page_id, 0)) + 1
	if _ext_preview_map.has(page_id):
		_ext_preview_map[page_id].preview(page_id, self)
		return
	match page_id:
		"column": _prev_column()
		"row": _prev_row()
		"box": _prev_box()
		"scroll": _prev_scroll()
		"spacer": _prev_spacer()
		"gap": _prev_gap()
		"separator": _prev_separator()
		"text": _prev_text()
		"heading": _prev_heading()
		"label": _prev_label()
		"secondary": _prev_secondary()
		"muted": _prev_muted()
		"code": _prev_code()
		"link": _prev_link()
		"button": _prev_button()
		"icon_button": _prev_icon_button()
		"badge": _prev_badge()
		"progress": _prev_progress()
		"checkbox": _prev_checkbox()
		"toggle": _prev_toggle()
		"slider": _prev_slider()
		"select": _prev_select()
		"input": _prev_input()
		"textarea": _prev_textarea()
		"search": _prev_search()
		"image": _prev_image()
		"image_viewer": _prev_image_viewer()
		"subviewport": _prev_subviewport()
		"signature_pad": _prev_signature_pad()
		"calendar": _prev_calendar()
		"date_picker": _prev_date_picker()
		"emoji": _prev_emoji()
		"emoji_picker": _prev_emoji_picker()
		"terminal": _prev_terminal()
		"dropzone": _prev_dropzone()
		"file_dialog": _prev_file_dialog()
		"title_bar": _prev_title_bar()
		"accessibility": _prev_accessibility()

# ---------- 布局容器预览 ----------

func _prev_column() -> void:
	row_begin({"width": "fill", "gap": 16, "align": "start"})
	box_begin({"dir": "column", "width": 250, "gap": 8, "pad": 12, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8})
	label("gap: 8 · 垂直堆叠")
	button("第一项", {"variant": "secondary", "width": "fill"})
	button("第二项", {"variant": "secondary", "width": "fill"})
	button("第三项（全宽）", {"variant": "primary", "width": "fill"})
	box_end()
	column_begin({"width": "fill", "gap": 8})
	label("外层 column 中的自适应列（width: \"fill\"）")
	text("列容器把子节点从上到下排列。右侧区域剩余宽度全部分配给这一列，文本宽度设为 fill 后随列宽自动换行。", {"width": "fill", "color": "text_secondary"})
	column_begin({"width": "fill", "gap": 4, "align": "center", "pad": 8, "bg": "background", "radius": 6})
	label("align: \"center\" 子项居中")
	row_begin({"gap": 6})
	badge("A", {"tone": "accent"})
	badge("B", {"tone": "info"})
	badge("C", {"tone": "success"})
	row_end()
	column_end()
	column_end()
	row_end()


func _prev_row() -> void:
	label("align: \"center\" + justify: \"between\"（两端分布）")
	row_begin({"width": "fill", "align": "center", "justify": "between", "pad": 10, "bg": "background", "radius": 8, "border": 1.0, "border_color": "border"})
	label("左侧品牌标题")
	badge("v1.0 稳定版", {"tone": "success", "dot": true})
	row_begin({"gap": 8})
	button("文档", {"variant": "ghost", "size": "sm"})
	button("下载", {"variant": "primary", "size": "sm"})
	row_end()
	row_end()
	label("wrap: true 自动折行（缩放右侧空间或观察标签流式排列）")
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	for i in 12:
		badge("标签 %d · 自适应宽度" % (i + 1), {"tone": "info" if i % 3 == 0 else ("accent" if i % 3 == 1 else "neutral")})
	row_end()


func _prev_box() -> void:
	row_begin({"width": "fill", "gap": 14, "align": "start", "wrap": true})
	for e in 4:
		box_begin({"dir": "column", "width": 188, "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "elevation": e, "pad": 14, "gap": 6})
		label("elevation = %d" % e)
		muted("阴影层级 %d" % e)
		box_end()
	row_end()
	box_begin({"dir": "row", "width": "fill", "gap": 12, "align": "center", "pad": 14, "bg": "accent_subtle", "border": 1.0, "border_color": "accent", "radius": 12})
	box_begin({"dir": "column", "width": 48, "height": 48, "bg": "accent", "radius": 24, "align": "center", "justify": "center"})
	text("C", {"font": "display", "size": 22, "color": "accent_foreground"})
	box_end()
	column_begin({"width": "fill", "gap": 4})
	label("dir: \"row\" 横向卡片 · bg: accent_subtle · radius: 12")
	secondary("圆角边框 + 语义背景色，轻松拼出信息卡片与头像行。")
	column_end()
	box_end()


func _prev_scroll() -> void:
	box_begin({"dir": "column", "width": 780, "gap": 8, "clip": true})
	label("纵向滚动（宽 780 / 高 160，独立 id 记忆滚动位置）")
	scroll_begin({"id": "demo_scroll_v", "height": 160, "width": "fill", "pad": 8, "gap": 6})
	column_begin({"width": "fill", "gap": 6})
	for i in 16:
		row_begin({"width": "fill", "gap": 10, "align": "center", "pad": 6, "bg": "background", "radius": 6})
		badge("#%02d" % (i + 1), {"size": "sm", "tone": "info"})
		label("纵向列表项目第 %d 行" % (i + 1))
		spacer()
		muted("滚轮滚动查看")
		row_end()
	column_end()
	scroll_end()
	label("横向滚动（horizontal: true，高 76）")
	scroll_begin({"id": "demo_scroll_h", "height": 76, "width": "fill", "horizontal": true, "pad": 6, "gap": 10})
	row_begin({"width": 1100, "gap": 10})
	for i in 10:
		box_begin({"dir": "column", "width": 130, "height": 58, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8, "pad": 8, "align": "center", "justify": "center"})
		label("横向卡片 %d" % (i + 1))
		muted("width: 1100")
		box_end()
	row_end()
	scroll_end()
	box_end()


func _prev_spacer() -> void:
	label("在 row 中把内容推到两端")
	row_begin({"width": "fill", "align": "center", "pad": 10, "bg": "background", "radius": 8})
	button("左侧固定", {"variant": "outline", "size": "sm"})
	spacer()
	badge("中间由 spacer() 撑开", {"tone": "accent", "dot": true})
	spacer()
	button("右侧固定", {"variant": "primary", "size": "sm"})
	row_end()
	label("在固定高度 column 中上下撑开（box height: 130）")
	box_begin({"dir": "column", "height": 130, "width": "fill", "pad": 10, "bg": "background", "radius": 8})
	secondary("顶部内容：靠近上边缘")
	spacer()
	secondary("底部内容：spacer() 吸收了中间垂直剩余空间")
	box_end()


func _prev_gap() -> void:
	label("row 内：gap(4)、gap(20)、gap(40) 精确控制间隔")
	row_begin({"width": "fill", "align": "center", "pad": 10, "bg": "background", "radius": 8})
	badge("起点", {"tone": "neutral"})
	gap(4)
	badge("+4px", {"tone": "info"})
	gap(20)
	badge("+20px", {"tone": "accent"})
	gap(40)
	badge("+40px", {"tone": "success"})
	row_end()
	label("column 内：gap(size) 自动变为垂直间距")
	column_begin({"width": "fill", "gap": 0, "pad": 8, "bg": "background", "radius": 8})
	text("第一行（gap 0）")
	gap(12)
	text("上方调用了 gap(12)")
	gap(24)
	text("上方调用了 gap(24)")
	column_end()


func _prev_separator() -> void:
	column_begin({"width": "fill", "gap": 10})
	label("第一段：账户与登录")
	text("管理你的登录密码、二次验证与已登录设备列表。", {"color": "text_secondary", "width": "fill"})
	separator()
	label("第二段：通知偏好")
	text("配置邮件、桌面弹窗与声音提醒规则。", {"color": "text_secondary", "width": "fill"})
	separator()
	row_begin({"width": "fill", "height": 36, "gap": 12, "align": "center", "justify": "center"})
	label("行内左段")
	separator()
	label("行内中段（竖直分隔线）")
	separator()
	label("行内右段")
	row_end()
	column_end()


# ---------- 文本排版预览 ----------

func _prev_text() -> void:
	text("这是一段正文 body 字体文本，设置了 width: \"fill\" 与 line_height: 1.55，因此长中文段落会在容器宽度内自然换行并保持舒适的阅读行距。CUI 通过系统字体回退（fallback）同时渲染拉丁字母与汉字。", {"font": "body", "size": 14, "width": "fill", "line_height": 1.55})
	row_begin({"width": "fill", "gap": 24, "wrap": true, "align": "center"})
	text("display 28pt", {"font": "display", "size": 28})
	text("medium 18pt 强调色", {"font": "medium", "size": 18, "color": "accent"})
	text("mono 13pt: const x = 1", {"font": "mono", "size": 13})
	row_end()
	column_begin({"width": "fill", "gap": 6})
	text("居中对齐 align: \"center\" · 支持语义色 token \"success\"", {"align": "center", "color": "success", "width": "fill"})
	text("右对齐等宽数字 align: \"end\" tabular: true →  009,876.50", {"align": "end", "tabular": true, "width": "fill", "font": "mono"})
	text("nowrap 单行省略号示例：这段文字超出了 240 点宽度限制，末尾会以省略号截断并在鼠标悬停时弹出完整文本提示气泡。", {"width": 240, "nowrap": true, "color": "text_secondary"})
	column_end()


func _prev_heading() -> void:
	heading("Level 1 · 页面主标题（heading level 1）", 1)
	heading("Level 2 · 章节大标题（heading level 2）", 2)
	heading("Level 3 · 小节标题（heading level 3）", 3)
	heading("Level 4 · 卡片标题（heading level 4）", 4)
	secondary("上方依次调用 heading(text, 1..4)，字号与字体角色取自当前主题并随 font_scale 缩放。")


func _prev_label() -> void:
	label("label() 使用中等字重 MEDIUM，适合表单字段名与小节标题")
	row_begin({"width": "fill", "gap": 12, "align": "center", "pad": 10, "bg": "background", "radius": 8})
	label("工作区名称")
	input("label_demo_input", {"text": "GodotCUI 设计规范", "width": 260, "clearable": true})
	secondary("右侧是 input 输入框对照")
	row_end()
	row_begin({"gap": 20, "wrap": true})
	label("常规标签一")
	label("常规标签二")
	secondary("对比：secondary() 次要色更柔和")
	row_end()


func _prev_secondary() -> void:
	column_begin({"width": "fill", "gap": 8})
	heading("次要文本的典型位置", 3)
	secondary("这是页面副标题：介绍本页面的主要用途与适用范围，字色使用 TEXT_SECONDARY token。")
	row_begin({"gap": 8, "align": "center", "wrap": true})
	label("项目状态")
	secondary("· 更新于 5 分钟前 · 负责团队：客户端研发组")
	row_end()
	secondary("对比暗色/亮色主题：点击右上角主题按钮后，secondary 的字色会自动适配当前主题对比度。")
	column_end()


func _prev_muted() -> void:
	column_begin({"width": "fill", "gap": 6})
	label("下方是弱化辅助说明（muted）")
	muted("提示：支持 Ctrl+S 快捷保存，所有更改会自动同步到云端草稿箱。")
	muted("版本 v2.4.0 · 构建时间 2027-01-01 09:30 · 字体信息见概览页")
	row_begin({"gap": 6, "align": "center"})
	label("快捷键旁注")
	muted("Alt + F4")
	secondary("vs secondary 对照")
	row_end()
	column_end()


func _prev_code() -> void:
	row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
	text("在正文里插入行内代码：")
	code("CuiView")
	text("继承自 Godot 的")
	code("Control")
	text("，调用")
	code("button(\"确定\", {\"variant\": \"primary\"})")
	text("即可创建主按钮。")
	row_end()
	column_begin({"width": "fill", "gap": 10, "pad": 10, "bg": "background", "radius": 8})
	row_begin({"gap": 8, "align": "center", "wrap": true})
	code("opts")
	code("default_date")
	code("accessibility_enabled")
	code("font_scale")
	code("mono 字体样式")
	row_end()
	text("多行代码块请使用下方示例的 box + mono text 方式（code() 本身为不换行行内胶囊）。", {"font": "mono", "size": 12, "color": "text_secondary", "width": "fill"})
	column_end()


func _prev_link() -> void:
	var n := link_clicks
	row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
	text("行内文本链接示例：阅读")
	if link("CUI 使用指南"):
		link_clicks += 1
		last_event = "点击了链接「CUI 使用指南」"
	text("与")
	if link("GDExtension 文档"):
		link_clicks += 1
		last_event = "点击了链接「GDExtension 文档」"
	text("了解更多，或")
	if link("直接跳转到按钮页"):
		link_clicks += 1
		last_event = "通过 link 跳转到 button 页"
		go_to_page("button")
	text("。")
	row_end()
	secondary("本页链接累计点击 %d 次 · last_event：%s" % [link_clicks, last_event])

# ---------- 动作与反馈预览 ----------

func _prev_button() -> void:
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if button("主要按钮", {"variant": "primary", "icon": "sparkles", "shortcut": "Ctrl P", "tooltip": "文档冒烟测试点击目标"}):
		primary_clicks += 1
		last_event = "点击了主要按钮（累计 %d 次）" % primary_clicks
	preview_rects["demo_primary_btn"] = get_last_rect()
	if button("默认 default", {"variant": "default"}):
		last_event = "点击了 default 变体"
		preview_rects["demo_default_btn"] = get_last_rect()
	if button("描边 outline", {"variant": "outline"}):
		last_event = "点击了 outline 变体"
	if button("危险 danger", {"variant": "danger", "icon": "trash"}):
		last_event = "点击了 danger 变体"
	row_end()

	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if button("次要 secondary", {"variant": "secondary", "icon_right": "arrow_right"}):
		last_event = "点击了 secondary 变体"
	if button("幽灵 ghost", {"variant": "ghost"}):
		last_event = "点击了 ghost 变体"
	if button("链接 link", {"variant": "link"}):
		last_event = "点击了 link 变体按钮"
	button("选中态 selected", {"variant": "secondary", "selected": true, "icon": "check"})
	row_end()

	label("尺寸档位 size")
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	button("小尺寸 sm", {"size": "sm", "variant": "outline"})
	button("默认尺寸 md", {"size": "md", "variant": "outline"})
	button("大尺寸 lg", {"size": "lg", "variant": "outline"})
	row_end()

	label("图标、快捷键、加载与禁用状态")
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	button("带左图标", {"icon": "star", "variant": "secondary"})
	button("右箭头", {"icon_right": "arrow_right", "variant": "primary"})
	button("快捷键", {"shortcut": "Ctrl S", "variant": "outline", "tooltip": "保存文档"})
	button("加载中 loading", {"loading": true, "variant": "secondary"})
	button("禁用 disabled", {"disabled": true, "variant": "primary"})
	row_end()

	secondary("主按钮点击计数 primary_clicks = %d（可点击上方“主要按钮”或全宽按钮实测）" % primary_clicks)


func _prev_icon_button() -> void:
	label("常用图标按钮（variant: ghost / secondary / outline）")
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if icon_button("heart", {"variant": "secondary", "tooltip": "点赞"}):
		heart_likes += 1
		last_event = "icon_button 收到点赞 ×%d" % heart_likes
	icon_button("star", {"variant": "ghost", "tooltip": "收藏"})
	icon_button("settings", {"variant": "outline", "tooltip": "设置"})
	icon_button("bell", {"variant": "ghost", "tooltip": "通知"})
	icon_button("copy", {"variant": "secondary", "tooltip": "复制"})
	icon_button("search", {"variant": "ghost", "tooltip": "搜索"})
	icon_button("refresh", {"variant": "outline", "tooltip": "刷新"})
	icon_button("trash", {"variant": "danger", "tooltip": "删除"})
	row_end()

	label("尺寸、激活态与禁用态（tooltip 各不相同以保证 id 唯一）")
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	icon_button("plus", {"size": "sm", "tooltip": "sm 新增"})
	icon_button("plus", {"size": "md", "tooltip": "md 新增"})
	icon_button("plus", {"size": "lg", "tooltip": "lg 新增"})
	icon_button("check", {"selected": true, "tooltip": "已启用"})
	icon_button("lock", {"disabled": true, "tooltip": "已锁定"})
	icon_button("pencil", {"variant": "primary", "tooltip": "编辑"})
	row_end()
	secondary("累计点赞次数：%d" % heart_likes)


func _prev_badge() -> void:
	label("9 种 tone 色调")
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	for t in ["neutral", "info", "success", "warning", "danger", "violet", "teal", "rose", "accent"]:
		badge(t, {"tone": t})
	row_end()
	label("dot 状态圆点 与 solid 实心样式")
	row_begin({"width": "fill", "gap": 8, "wrap": true, "align": "center"})
	badge("在线服务", {"tone": "success", "dot": true})
	badge("排队中", {"tone": "warning", "dot": true})
	badge("已断开", {"tone": "danger", "dot": true})
	badge("NEW", {"tone": "accent", "solid": true})
	badge("PRO", {"tone": "violet", "solid": true})
	badge("稳定", {"tone": "success", "solid": true})
	row_end()
	label("icon 图标、size 尺寸与正文混排")
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	badge("小尺寸 sm", {"size": "sm", "tone": "info", "icon": "info"})
	badge("默认尺寸 md", {"tone": "neutral", "icon": "star"})
	badge("大尺寸 lg", {"size": "lg", "tone": "accent", "icon": "sparkles"})
	text("正文中的版本号：", {"size": 13})
	badge("v4.7.2", {"size": "sm", "tone": "success"})
	row_end()


func _prev_progress() -> void:
	var pv: float = slider("prog_demo_slider", "拖动调节进度值", 0.0, 100.0, 65.0, {"step": 1.0, "show_value": true, "width": "fill"})
	progress(pv / 100.0, {"label": "任务执行进度（tone: accent）", "show_value": true, "tone": "accent", "width": "fill"})
	row_begin({"width": "fill", "gap": 16, "wrap": true})
	column_begin({"width": "fill", "gap": 8})
	progress(pv / 100.0, {"label": "success", "tone": "success", "show_value": true})
	progress(pv / 100.0, {"label": "warning", "tone": "warning", "show_value": true})
	progress(pv / 100.0, {"label": "danger · dither", "tone": "danger", "dither": true, "height": 12.0})
	column_end()
	column_begin({"width": "fill", "gap": 8})
	progress(pv / 100.0, {"label": "info · height 14", "tone": "info", "height": 14.0})
	progress(0.0, {"label": "indeterminate 不确定进度动画", "indeterminate": true, "tone": "accent"})
	muted("indeterminate: true 时忽略 value，持续往返动画表示等待中。")
	column_end()
	row_end()
	secondary("当前进度值 = %.1f%%（归一化后传入 0..1：%.2f）" % [pv, pv / 100.0])


# ---------- 表单控件预览 ----------

func _prev_checkbox() -> void:
	var cb1 := checkbox("cb_page_normal", "启用桌面通知", true)
	var cb2 := checkbox("cb_page_desc", "接收产品更新邮件", true, {"description": "每月最多一封，不会发送营销广告"})
	var cb3 := checkbox("cb_page_indet", "部分子项已选中（indeterminate 半选）", false, {"indeterminate": true})
	checkbox("cb_page_dis1", "禁用未选中项", false, {"disabled": true})
	checkbox("cb_page_dis2", "禁用已选中项", true, {"disabled": true})
	var sel: Array[String] = []
	if cb1: sel.append("桌面通知")
	if cb2: sel.append("更新邮件")
	secondary("当前选中项：%s · 半选示例返回 bool = %s（indeterminate 只影响视觉标记）" % ["、".join(sel) if sel.size() > 0 else "无", str(cb3)])


func _prev_toggle() -> void:
	var t1 := toggle("toggle_page_1", "开启暗色同步（示例开关）", true)
	var t2 := toggle("toggle_page_2", "自动保存草稿", true, {"description": "每隔 30 秒自动保存未提交的更改，切换开关即时生效"})
	toggle("toggle_page_3", "企业策略锁定项", false, {"disabled": true})
	toggle("toggle_page_4", "禁用但保持开启", true, {"disabled": true})
	secondary("返回状态：示例开关 = %s，自动保存 = %s" % ["开" if t1 else "关", "开" if t2 else "关"])


func _prev_slider() -> void:
	var s1 := slider("slider_page_vol", "音量（step: 1）", 0.0, 100.0, 60.0, {"step": 1.0, "show_value": true, "width": "fill"})
	var s2 := slider("slider_page_op", "不透明度（format: \"%.2f\"）", 0.0, 1.0, 0.75, {"step": 0.05, "show_value": true, "format": "%.2f", "width": "fill"})
	var s3 := slider("slider_page_step", "角度（step: 15）", 0.0, 360.0, 90.0, {"step": 15.0, "show_value": true, "width": "fill"})
	slider("slider_page_dis", "禁用滑块", 0.0, 10.0, 3.0, {"show_value": true, "disabled": true, "width": "fill"})
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	badge("音量 %d" % int(round(s1)), {"tone": "accent"})
	badge("不透明度 %.2f" % s2, {"tone": "info"})
	badge("角度 %d°" % int(round(s3)), {"tone": "success"})
	row_end()


func _prev_select() -> void:
	row_begin({"width": "fill", "gap": 20, "align": "start"})
	column_begin({"width": 340, "gap": 10})
	var i1 := select("select_page_basic", PackedStringArray(["低 (流畅优先)", "中 (均衡)", "高 (极致画质)"]), 1, {"label": "画质档位（普通）", "width": "fill"})
	var i2 := select("select_page_icons", PackedStringArray(["浅色模式", "深色模式", "收藏夹", "关注列表"]), 0, {"label": "带 icons 图标数组", "icons": ["sun", "moon", "star", "heart"], "width": "fill"})
	column_end()
	column_begin({"width": 340, "gap": 10})
	var cities := PackedStringArray(["北京 Beijing", "上海 Shanghai", "深圳 Shenzhen", "杭州 Hangzhou", "成都 Chengdu", "广州 Guangzhou", "南京 Nanjing"])
	var i3 := select("select_page_search", cities, 0, {"label": "searchable 可搜索下拉", "searchable": true, "placeholder": "搜索城市…", "width": "fill"})
	select("select_page_dis", PackedStringArray(["不可选项 A", "不可选项 B"]), 0, {"label": "禁用下拉", "disabled": true, "width": "fill"})
	label("当前选中摘要：画质 %d · 图标 %d · 城市 %d" % [i1, i2, i3])
	column_end()
	row_end()
	secondary("点击下拉框会在 CUI 画布内弹出列表；select 返回值是当前选中项索引（从 0 开始）。")


func _prev_input() -> void:
	row_begin({"width": "fill", "gap": 20, "align": "start"})
	column_begin({"width": 360, "gap": 10})
	var name_v := input("input_page_main", {"label": "基础用户名输入", "placeholder": "输入中文或英文…", "icon": "user", "hint": "支持 Godot IME 中文输入，clearable 一键清除", "clearable": true, "width": "fill", "text": "CUI 开发者"})
	preview_rects["input_main"] = get_last_rect()
	input("input_page_pre", {"label": "prefix / suffix / badge", "placeholder": "0.00", "prefix": "¥", "suffix": "CNY", "badge": "RMB", "badge_tone": "accent", "width": "fill"})
	var pwd_v := input("input_page_pwd", {"label": "密码模式 password", "placeholder": "请输入密码", "icon": "lock", "password": true, "clearable": true, "width": "fill"})
	column_end()
	column_begin({"width": 360, "gap": 10})
	input("input_page_err", {"label": "错误态 error", "text": "not-an-email", "icon": "warning", "error": "邮箱格式不正确，请检查 @ 符号", "width": "fill"})
	input("input_page_dis", {"label": "禁用态 disabled", "text": "只读且不可编辑", "disabled": true, "width": "fill"})
	var max_v := input("input_page_max", {"label": "只读 read_only + max_length", "text": "最多 24 字节", "read_only": true, "max_length": 24, "hint": "read_only 不可改字但可聚焦复制", "width": "fill"})
	column_end()
	row_end()
	secondary("实时值：用户名「%s」· 密码长度 %d 位（密码内容不回显）· 第三组输入长度 %d" % [name_v, pwd_v.length(), max_v.length()])


func _prev_textarea() -> void:
	var bio := textarea("textarea_page_main", {
		"label": "个人简介（height: 120）",
		"placeholder": "写几句自我介绍，支持中文多行编辑…",
		"text": "CUI 的 textarea 支持多行文本输入、自动折行与内部滚动。\n按普通 Enter 换行，按 Ctrl+Enter 触发 text_submitted 信号。",
		"height": 120, "width": "fill", "hint": "提示：试试输入中文并滚动查看光标位置",
	})
	textarea("textarea_page_ro", {"label": "只读多行示例（read_only: true）", "text": "这段文本用于展示只读文本域，高度设为 68 点。", "height": 68, "width": "fill", "read_only": true})
	secondary("主文本域当前长度：%d 个字符（按 Ctrl+Enter 可触发提交信号更新最近事件）" % bio.length())


func _prev_search() -> void:
	var sq := search("search_page_main", {"label": "搜索组件目录", "placeholder": "输入关键词过滤下方列表，例如 button / 表单…", "width": "fill"})
	var all_names := PackedStringArray()
	for pid in _flat_ids():
		all_names.append("%s (%s)" % [pid, _item_title(pid)])
	var matches: Array[String] = []
	var q := sq.strip_edges().to_lower()
	for s in all_names:
		if q == "" or s.to_lower().contains(q):
			matches.append(s)
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	secondary("匹配到 %d 个组件：" % matches.size())
	for i in mini(matches.size(), 6):
		badge(matches[i], {"size": "sm", "tone": "info"})
	if matches.size() > 6:
		muted("…等共 %d 项" % matches.size())
	row_end()
	search("search_page_compact", {"placeholder": "紧凑宽度 width: 300", "width": 300, "hint": "CUI 强制显示搜索图标与清除按钮"})

# ---------- 图像与媒体预览 ----------

func _ensure_sv_demo() -> SubViewport:
	if is_instance_valid(_sv_demo):
		return _sv_demo
	_sv_state = {"clicks": 0, "hover_pos": Vector2.ZERO, "slider": 35.0, "glow": false, "dots": []}
	var sv := SubViewport.new()
	sv.size = Vector2i(640, 360)
	sv.transparent_bg = false
	add_child(sv)
	_sv_demo = sv

	var bg := ColorRect.new()
	bg.color = Color("#eef2ff")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sv.add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	sv.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var title := Label.new()
	title.text = "Godot 原生控件 · 运行在 SubViewport 内"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#1e293b"))
	vb.add_child(title)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	vb.add_child(hb)

	var btn := Button.new()
	btn.text = "Godot 按钮：点击 0 次"
	btn.custom_minimum_size = Vector2(190, 36)
	var st := _sv_state
	btn.pressed.connect(func() -> void:
		st["clicks"] = int(st["clicks"]) + 1
		btn.text = "Godot 按钮：点击 %d 次" % int(st["clicks"])
		last_event = "SubViewport 内 Godot 按钮被点击：%d 次" % int(st["clicks"])
	)
	hb.add_child(btn)

	var cb := CheckBox.new()
	cb.text = "切换背景色"
	cb.add_theme_color_override("font_color", Color("#1e293b"))
	cb.add_theme_color_override("font_checked_color", Color("#1e293b"))
	cb.toggled.connect(func(on: bool) -> void:
		st["glow"] = on
		bg.color = Color("#dcfce7") if on else Color("#eef2ff")
	)
	hb.add_child(cb)

	var le := LineEdit.new()
	le.placeholder_text = "点击这里输入中英文（试试键盘与 IME）…"
	le.custom_minimum_size = Vector2(0, 36)
	le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	le.text_changed.connect(func(t: String) -> void:
		last_event = "SubViewport 内 LineEdit 输入：%s" % t
	)
	vb.add_child(le)

	var hb2 := HBoxContainer.new()
	hb2.add_theme_constant_override("separation", 12)
	vb.add_child(hb2)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 100.0
	sl.value = 35.0
	sl.custom_minimum_size = Vector2(260, 32)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sl_label := Label.new()
	sl_label.text = "滑块 35%"
	sl_label.add_theme_color_override("font_color", Color("#1e293b"))
	sl.value_changed.connect(func(v: float) -> void:
		st["slider"] = v
		sl_label.text = "滑块 %d%%" % int(round(v))
	)
	hb2.add_child(sl)
	hb2.add_child(sl_label)

	var pad := ColorRect.new()
	pad.color = Color("#1e293b")
	pad.custom_minimum_size = Vector2(0, 168)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pad.mouse_default_cursor_shape = Control.CURSOR_CROSS
	pad.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			st["dots"].append(ev.position)
			pad.queue_redraw()
		elif ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			st["dots"].append(ev.position)
			pad.queue_redraw()
	)
	pad.draw.connect(func() -> void:
		pad.draw_string(ThemeDB.fallback_font, Vector2(12, 24), "在深色画板上按住左键拖动涂鸦（Godot Control._gui_input 收到）", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93c5fd"))
		var pts: Array = st["dots"]
		if pts.size() > 1:
			pad.draw_polyline(PackedVector2Array(pts), Color("#38bdf8"), 3.0, true)
	)
	vb.add_child(pad)
	return sv


func _prev_subviewport() -> void:
	column_begin({"width": "fill", "gap": 10, "align": "start"})
	row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
	if button("交互转发：%s" % ("开启" if _sv_interactive else "关闭"), {"variant": "primary" if _sv_interactive else "outline", "size": "sm"}):
		_sv_interactive = not _sv_interactive
		last_event = "subviewport interactive = %s" % str(_sv_interactive)
	for f in ["contain", "stretch", "cover"]:
		var sel: bool = _sv_fit == f
		if button("fit: %s" % f, {"variant": "primary" if sel else "outline", "size": "sm"}):
			_sv_fit = f
	row_end()
	text("直接点下方按钮、勾选复选框、点击输入框打字、拖动滑块、在深色画板涂鸦。点击槽位外任意区域把键盘交还给 CUI（上方搜索框可验证）。", {"width": "fill", "size": 13, "color": "text_secondary"})
	var sv := _ensure_sv_demo()
	var r := subviewport("demo_sv_main", sv, {"width": 640, "height": 360, "fit": _sv_fit, "radius": 10, "interactive": _sv_interactive})
	_sv_last_info = r
	muted("hovered=%s focused=%s rect=%s 尺寸=%s · 键盘焦点在槽位内时点击上方搜索框可切回 CUI" % [str(r["hovered"]), str(r["focused"]), str(r["rect"].size), str(r["size"])])
	column_end()


func _prev_image() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	muted("切换 tint 叠色：")
	for i in IMG_TINTS.size():
		var is_sel := img_tint_idx == i
		if button(str(IMG_TINTS[i]["name"]), {"variant": "primary" if is_sel else "outline", "size": "sm", "selected": is_sel}):
			img_tint_idx = i
			last_event = "image 切换 tint：%s" % str(IMG_TINTS[i]["name"])
	row_end()

	var img_opts := {"width": 400, "height": 250, "radius": 12}
	if img_tint_idx > 0:
		img_opts["tint"] = IMG_TINTS[img_tint_idx]["color"]
	row_begin({"width": "fill", "gap": 16, "align": "start", "wrap": true})
	column_begin({"width": 400, "gap": 6})
	label("示例风景图（640×400 程序化生成）· radius: 12")
	image(demo_img, img_opts)
	muted("当前 tint：%s" % str(IMG_TINTS[img_tint_idx]["name"]))
	column_end()
	column_begin({"width": 220, "gap": 10})
	label("小尺寸圆角头像/卡片")
	row_begin({"gap": 12, "align": "center"})
	image(demo_img, {"width": 110, "height": 110, "radius": 55})
	image(demo_img, {"width": 88, "height": 88, "radius": 12})
	row_end()
	secondary("圆形头像 radius: 55，以及小卡片圆角 12。所有 image 共享同一缓存句柄。")
	var st := get_stats()
	muted("缓存项 %d 个 · 有效纹理句柄 %d 个" % [int(st["image_cache_size"]), int(st["image_handles"])])
	column_end()
	row_end()


func _prev_image_viewer() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	if button("棋盘格：%s" % ("开" if viewer_checkerboard else "关"), {"variant": "secondary" if viewer_checkerboard else "outline", "size": "sm", "selected": viewer_checkerboard}):
		viewer_checkerboard = not viewer_checkerboard
		last_event = "image_viewer checkerboard = %s" % viewer_checkerboard
	if button("工具栏：%s" % ("隐藏" if viewer_no_toolbar else "显示"), {"variant": "secondary" if not viewer_no_toolbar else "outline", "size": "sm", "selected": not viewer_no_toolbar}):
		viewer_no_toolbar = not viewer_no_toolbar
	if button("清空图片缓存并重建", {"variant": "outline", "size": "sm", "icon": "refresh"}):
		clear_image_cache()
		last_event = "调用了 clear_image_cache()，下一帧重新建立纹理句柄"
	secondary("滚轮缩放 · 拖动平移 · 双击适配/100%")
	row_end()
	if image_viewer("img_viewer_main", demo_img, {"width": "fill", "height": 280, "max_zoom": 12.0, "checkerboard": viewer_checkerboard, "no_toolbar": viewer_no_toolbar}):
		last_event = "image_viewer 缩放/平移视图已更新"
	secondary("提示：切换 use_godot_fonts 字体重启后查看器视图状态仍保留，图片句柄懒重建。")


func _prev_signature_pad() -> void:
	var opts := {"width": "fill", "height": 190, "placeholder": "请按住鼠标左键在此区域签名…"}
	if sig_ink_mode == 1:
		opts["ink"] = Color(0.15, 0.28, 0.9)
	elif sig_ink_mode == 2:
		opts["ink"] = Color(0.85, 0.2, 0.25)
	if signature_pad("sig_page_main", opts):
		last_event = "signature_pad 笔画绘制中…"
	var data := get_signature_points("sig_page_main")
	var pts: PackedVector2Array = data["points"]
	var stroke_ends: PackedInt32Array = data["stroke_ends"]
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	muted("墨迹颜色：")
	for i in 3:
		var nm: String = ["默认前景色", "靛蓝", "朱砂红"][i]
		if button(nm, {"size": "sm", "variant": "primary" if sig_ink_mode == i else "outline"}):
			sig_ink_mode = i
	spacer()
	if button("清除签名 clear_signature", {"variant": "outline", "icon": "trash"}):
		clear_signature("sig_page_main")
		last_event = "已调用 clear_signature(\"sig_page_main\") 清空签名"
	row_end()
	secondary("实时笔画数据：stroke_count = %d 笔 · points = %d 点 · stroke_ends 末项 = %d" % [int(data["stroke_count"]), pts.size(), stroke_ends[stroke_ends.size() - 1] if stroke_ends.size() > 0 else 0])


# ---------- 日期、表情与终端预览 ----------

func _prev_calendar() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center"})
	muted("date_locale 切换：")
	var cur_zh := date_locale.begins_with("zh") or (date_locale == "" and OS.get_locale().begins_with("zh"))
	if button("中文 date_locale=\"zh\"", {"variant": "primary" if cur_zh else "outline", "size": "sm"}):
		date_locale = "zh"
		last_event = "date_locale 已切换为 \"zh\""
	if button("英文 date_locale=\"en\"", {"variant": "primary" if not cur_zh else "outline", "size": "sm"}):
		date_locale = "en"
		last_event = "date_locale 已切换为 \"en\""
	spacer()
	secondary("当前 date_locale = \"%s\"" % date_locale)
	row_end()

	row_begin({"width": "fill", "gap": 24, "align": "start"})
	box_begin({"dir": "column", "width": 320, "gap": 0, "pad": 12, "bg": "background", "border": 1.0, "border_color": "border", "radius": 10})
	cal_date = calendar("cal_page_main", {"year": 2027, "month": 1, "day": 1}, {})
	box_end()
	column_begin({"width": "fill", "gap": 8})
	label("当前选中的日期字典")
	code("{year: %d, month: %d, day: %d}" % [int(cal_date["year"]), int(cal_date["month"]), int(cal_date["day"])])
	text("calendar 每次调用返回当前选中日期；点击上方任意日期会立即写回内部 date_state 并发射 date_changed(id, date) 信号。切换中英文按钮直接修改属性 date_locale，无需重启 CUI 上下文。", {"width": "fill", "color": "text_secondary"})
	secondary("注意：calendar 不更新 last_id，因此不要在它之后立刻用 get_last_rect() 取矩形。")
	column_end()
	row_end()


func _prev_date_picker() -> void:
	row_begin({"width": "fill", "gap": 24, "align": "start"})
	column_begin({"width": 300, "gap": 6})
	dp_date_a = date_picker("dp_page_start", {"year": 2027, "month": 5, "day": 1}, {"label": "出发日期（label + width）", "placeholder": "请选择出发日期", "width": "fill"})
	muted("点击字段弹出内嵌日历")
	column_end()
	column_begin({"width": 300, "gap": 6})
	dp_date_b = date_picker("dp_page_end", {"year": 2027, "month": 5, "day": 7}, {"label": "返回日期（跟随 date_locale）", "placeholder": "请选择返回日期", "width": "fill"})
	muted("修改 date_locale 后弹出文案也会切换")
	column_end()
	row_end()
	separator()
	_kv_row("出发日期 dp_date_a", "%04d-%02d-%02d" % [int(dp_date_a["year"]), int(dp_date_a["month"]), int(dp_date_a["day"])])
	_kv_row("返回日期 dp_date_b", "%04d-%02d-%02d" % [int(dp_date_b["year"]), int(dp_date_b["month"]), int(dp_date_b["day"])])
	_kv_row("当前 date_locale", "\"%s\"（可在 calendar 页切换后回到本页查看）" % date_locale)


func _prev_emoji() -> void:
	label("不同 size 尺寸的彩色 Emoji")
	row_begin({"width": "fill", "gap": 22, "align": "end", "wrap": true})
	for item in [["😀", 24], ["🎉", 32], ["🚀", 44], ["🔥", 56], ["✨", 68], ["🌈", 80]]:
		column_begin({"gap": 4, "align": "center"})
		emoji(str(item[0]), {"size": int(item[1])})
		muted("size %d" % int(item[1]))
		column_end()
	row_end()
	label("更多彩色表情组合")
	row_begin({"width": "fill", "gap": 14, "wrap": true, "align": "center"})
	for e in ["🎨", "🎮", "🎧", "📱", "💻", "🔔", "🌏", "🍀", "🐱", "🍰", "☕", "🏆", "❤️", "💡", "⭐"]:
		emoji(e, {"size": 34})
	row_end()
	row_begin({"width": "fill", "gap": 10, "align": "center"})
	emoji("🎉", {"size": 30})
	text("Emoji 彩色渲染：默认 load_emoji = true，由 Godot TextServer 直接渲染系统彩色字体（Windows seguiemj.ttf，COLR v1 渐变）。", {"width": "fill"})
	row_end()


func _prev_emoji_picker() -> void:
	row_begin({"width": "fill", "gap": 24, "align": "start"})
	column_begin({"width": 380, "gap": 6})
	var picked := emoji_picker("emoji_picker_main", {"width": 380, "height": 250, "size": 24, "placeholder": "搜索 Emoji…", "empty_text": "没有找到匹配的 Emoji", "hint": "点击上方任意 Emoji 进行选择"})
	if picked != "":
		picked_emoji = picked
		last_event = "emoji_picker 选中了 %s" % picked
	column_end()
	column_begin({"width": "fill", "gap": 10, "align": "start"})
	label("实时回显选中的 Emoji")
	box_begin({"dir": "column", "width": 120, "height": 110, "bg": "background", "border": 1.0, "border_color": "border", "radius": 12, "align": "center", "justify": "center"})
	emoji(picked_emoji, {"size": 64})
	box_end()
	label("选中结果（左图）：Unicode 编码")
	code("U+%05X · %d bytes" % [picked_emoji.unicode_at(0), picked_emoji.to_utf8_buffer().size()])
	secondary("emoji_picker 本帧选中时返回 UTF-8 字符串，否则返回空字符串。切换肤色或查看“最近使用”标签试试。")
	column_end()
	row_end()


func _prev_terminal() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	if button("写入示例输出", {"variant": "primary", "size": "sm", "icon": "plus"}):
		terminal_write("term_main", "\u001b[32m[OK]\u001b[0m Build finished -> bin/libcui_godot.dll (%.2f MB)\n\u001b[90m     10 files compiled, 0 warnings, 0 errors. ANSI colors & tabs supported.\u001b[0m\n" % (5.2 + float(term_cmd_count % 5) * 0.1))
		last_event = "按钮调用 terminal_write 写入示例输出"
	if button("清空终端", {"variant": "outline", "size": "sm", "icon": "trash"}):
		terminal_clear("term_main")
		last_event = "按钮调用 terminal_clear 清空终端缓冲"
	spacer()
	muted("在终端输入 help / hello / stats / clear 后按 Enter")
	row_end()
	terminal("term_main", {"width": "fill", "height": 250, "size": 13, "prompt": "cui$ "})
	secondary("已执行命令 %d 条 · 点击终端聚焦后输入 help / hello / stats / clear 回车 · Ctrl+C 中断 · 状态栏可查看中文命令回显" % term_cmd_count)


# ---------- 系统集成预览 ----------

func _prev_dropzone() -> void:
	var files := dropzone("dropzone_page_main", {
		"accept": "png;jpg;jpeg;pdf;txt",
		"title": "拖拽文件到这里，或点击投放区",
		"description": "accept = \"png;jpg;jpeg;pdf;txt\"，不在列表内的扩展名会被过滤",
		"height": 150, "width": "fill", "open_on_click": false,
	})
	_drop_rect = get_last_rect()
	preview_rects["dropzone"] = _drop_rect
	if not files.is_empty():
		last_event = "dropzone 本帧返回 %d 个文件" % files.size()

	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	if button("注入模拟拖放文件", {"variant": "primary", "size": "sm", "icon": "sparkles", "tooltip": "投递 3 个混合扩展名路径到投放区中心"}):
		_inject_simulated_drop(PackedStringArray(["C:/Users/demo/Pictures/sunset.png", "C:/Users/demo/Docs/spec.pdf", "C:/Users/demo/tools/setup.exe"]))
	if button("注入不支持类型 (.zip)", {"variant": "outline", "size": "sm"}):
		_inject_simulated_drop(PackedStringArray(["C:/Users/demo/archive.zip"]))
	spacer()
	secondary("drop_files(paths, local_pos) 使用视图逻辑坐标")
	row_end()

	box_begin({"dir": "column", "width": "fill", "gap": 4, "pad": 10, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8})
	label("投放区事件日志（dropzone_files_dropped / dropzone_clicked）")
	if drop_events.is_empty():
		muted("暂无事件：可以直接从系统资源管理器拖文件进来，或点击上方“注入模拟拖放文件”按钮。")
	for i in mini(drop_events.size(), 5):
		text("• " + drop_events[i], {"font": "mono", "size": 12, "width": "fill"})
	box_end()


func _inject_simulated_drop(paths: PackedStringArray) -> void:
	var center := Vector2(520, 330)
	if _drop_rect.size.x > 0.0 and _drop_rect.size.y > 0.0:
		center = _drop_rect.get_center()
	_pending_drop = {"paths": paths, "pos": center}
	last_event = "已请求模拟投递 %d 个文件到 (%d, %d)" % [paths.size(), int(center.x), int(center.y)]
	request_frame()


func _prev_file_dialog() -> void:
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if button("打开文件（open_file）", {"variant": "primary", "icon": "search"}):
		open_file_dialog({"mode": "open_file", "title": "选择一个文件", "filters": ["*.png;*.jpg", "*.pdf", "*.*"], "tag": "demo_open_one"})
		last_event = "已请求打开原生对话框（open_file）"
	if button("打开多个（open_files）", {"variant": "outline"}):
		open_file_dialog({"mode": "open_files", "title": "选择多个图片", "filters": ["*.png;*.jpg;*.jpeg"], "tag": "demo_open_multi"})
		last_event = "已请求打开原生对话框（open_files）"
	if button("选择目录（open_dir）", {"variant": "outline"}):
		open_file_dialog({"mode": "open_dir", "title": "选择项目目录", "tag": "demo_open_dir"})
		last_event = "已请求打开原生对话框（open_dir）"
	if button("另存为（save_file）", {"variant": "secondary"}):
		open_file_dialog({"mode": "save_file", "title": "导出文档另存为", "filename": "cui_export.txt", "filters": ["*.txt"], "tag": "demo_save"})
		last_event = "已请求打开原生对话框（save_file）"
	row_end()

	box_begin({"dir": "column", "width": "fill", "gap": 6, "pad": 12, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8})
	label("file_dialog_result 实时回显")
	text(dialog_status, {"font": "mono", "size": 12, "width": "fill"})
	box_end()
	muted("注意：上方按钮会弹出真实的系统模态对话框，请手动体验；自动化测试不会点击它们。取消选择也会收到 ok=false 的回调。")


func _prev_title_bar() -> void:
	column_begin({"width": "fill", "gap": 12, "align": "start"})
	label("页内无边框窗口效果预览（纯文档内嵌模拟，不遮挡正文）")
	box_begin({"dir": "column", "width": "fill", "gap": 0, "bg": "surface", "border": 1.0, "border_color": "border_strong", "radius": 10})
	title_bar_begin("doc_titlebar_preview", {"title": "CUI Studio · 无边框窗口模型", "icon": "sparkles", "no_window_buttons": true})
	badge("自定义控件区", {"tone": "accent", "size": "sm"})
	spacer()
	for item in [["minus", "最小化"], ["square", "最大化"], ["x", "关闭"]]:
		if icon_button(str(item[0]), {"variant": "ghost", "size": "sm", "tooltip": "预览" + str(item[1]) + "按钮"}):
			last_event = "预览模型点击了「" + str(item[1]) + "」按钮（页内模型不改变主窗口标志）"
			request_frame()
	title_bar_end()
	box_begin({"dir": "column", "width": "fill", "gap": 10, "pad": 22, "bg": "background"})
	heading("无边框窗口标题栏 title_bar_begin", 3)
	text("在未开启 custom_title_bar 的普通视图里，title_bar_begin 只作为标题栏布局容器；开启 custom_title_bar = true 后，所属 Window 去掉系统原生边框与标题栏，由 CUI 绘制右侧最小化 / 最大化 / 关闭按钮，标题栏空白区支持原生拖动与双击最大化。", {"width": "fill", "size": 13, "color": "text_secondary"})
	box_end()
	box_end()
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	if button("在独立原生 OS 窗口中体验", {"variant": "primary", "icon": "sparkles"}):
		_open_titlebar_demo_window()
	if is_instance_valid(demo_child_win):
		badge("原生无边框窗口正在运行", {"tone": "success", "dot": true})
		if button("关闭演示窗口", {"variant": "outline", "size": "sm"}):
			demo_child_win.queue_free()
			demo_child_win = null
	else:
		secondary("将打开独立非嵌入的原生无边框 OS 窗口（不嵌入主窗口、不遮挡文档），可拖动、缩放、最大化。")
	row_end()
	column_end()


func _open_titlebar_demo_window() -> void:
	if is_instance_valid(demo_child_win):
		demo_child_win.grab_focus()
		last_event = "无边框演示窗口已存在，已移到前台 grab_focus()"
		request_frame()
		return
	var rt := get_tree().root
	var restore_embed: bool = rt.gui_embed_subwindows
	if restore_embed and rt.get_embedded_subwindows().is_empty():
		rt.gui_embed_subwindows = false
	else:
		restore_embed = false
	var w := Window.new()
	w.title = "CUI 无边框窗口演示"
	w.size = Vector2i(960, 540)
	w.tree_exiting.connect(func() -> void:
		demo_child_win = null
		if restore_embed and is_instance_valid(rt):
			rt.call_deferred("set_embedding_subwindows", true)
	)
	rt.add_child(w)
	w.position = DisplayServer.window_get_position(get_window().get_window_id()) + ((get_window().size - w.size) / 2)
	demo_child_win = w

	var v := CuiView.new()
	w.add_child(v)
	v.anchor_right = 1.0
	v.anchor_bottom = 1.0
	v.offset_left = 0.0
	v.offset_top = 0.0
	v.offset_right = 0.0
	v.offset_bottom = 0.0
	v.dark_mode = dark_mode
	v.accent = accent
	var st := {"clicks": 0, "opt": true, "notice": "窗口状态就绪：可拖动顶部标题栏、双击最大化、点右侧按钮最小化/还原/关闭。"}
	v.frame_callback = func() -> void:
		v.title_bar_begin("child_demo_tb", {"title": "CUI 无边框原生窗口 · custom_title_bar = true", "icon": "sparkles"})
		if v.button("应用自定义按钮", {"variant": "ghost", "size": "sm", "icon": "zap"}):
			st["clicks"] = int(st["clicks"]) + 1
			st["notice"] = "点击了标题栏自定义操作按钮（第 %d 次）" % int(st["clicks"])
		v.title_bar_end()
		v.box_begin({"dir": "column", "pad": 28, "gap": 14, "width": "fill", "height": "fill", "bg": "background"})
		v.heading("无边框原生窗口", 2)
		v.text("这个窗口是独立的非嵌入 OS 窗口：没有系统原生边框和标题栏，顶部完全由 CUI title_bar 绘制。拖动标题栏空白处可移动窗口，双击切换最大化，右上角三个按钮分别为最小化、最大化/还原、关闭。", {"width": "fill", "color": "text_secondary", "size": 14})
		st["opt"] = v.checkbox("child_demo_cb", "独立的复选框状态（窗口内交互）", bool(st["opt"]))
		if v.button("在窗口内点击计数：%d" % int(st["clicks"]), {"variant": "primary", "icon": "plus"}):
			st["clicks"] = int(st["clicks"]) + 1
			v.request_frame()
		v.muted(str(st["notice"]))
		v.spacer()
		v.secondary("关闭方式：右上角 × 按钮，或回到主文档点击「关闭演示窗口」。")
		v.box_end()
	v.custom_title_bar = true
	w.close_requested.connect(func() -> void:
		if is_instance_valid(w):
			w.queue_free()
	)
	last_event = "已创建 960×540 原生无边框演示窗口（非嵌入独立 OS 窗口）"
	request_frame()


func _prev_accessibility() -> void:
	if accessibility_enabled != _a11y_sync_val:
		clear_state("a11y_page_switch")
		_a11y_sync_val = accessibility_enabled
	toggle("a11y_page_switch", "开启 accessibility_enabled（无障碍语义桥）", accessibility_enabled, {"description": "开启后下方按钮、复选框与输入框会出现在语义快照与 AccessKit 元素树中（CUI toggle 本身不导出语义）"})

	row_begin({"width": "fill", "gap": 12, "align": "center", "wrap": true})
	if button("示例按钮 A（语义角色 button）", {"variant": "primary"}):
		last_event = "点击了无障碍页示例按钮 A"
	if button("示例按钮 B", {"variant": "outline"}):
		last_event = "点击了无障碍页示例按钮 B"
	checkbox("a11y_demo_cb", "示例复选框（语义角色 checkbox）", true)
	row_end()
	row_begin({"width": "fill", "gap": 12, "align": "center", "wrap": true})
	input("a11y_demo_input", {"placeholder": "示例普通输入框（text_field）", "text": "可读屏器朗读的文本", "width": 280})
	input("a11y_demo_pwd", {"placeholder": "密码输入框（value 恒为空串）", "password": true, "width": 280})
	secondary("密码值在快照中始终为空字符串")
	row_end()

	var snap: Array = a11y_snapshot_cache if accessibility_enabled else []
	var n_btn := 0
	var n_cb := 0
	var n_tf := 0
	for it in snap:
		match str(it.get("role", "")):
			"button": n_btn += 1
			"checkbox": n_cb += 1
			"text_field": n_tf += 1
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	badge("快照共 %d 项" % snap.size(), {"tone": "accent"})
	badge("button: %d" % n_btn, {"tone": "info"})
	badge("checkbox: %d" % n_cb, {"tone": "success"})
	badge("text_field: %d" % n_tf, {"tone": "warning"})
	if accessibility_enabled and snap.is_empty():
		muted("快照缓存正在由定时器每 0.25 秒更新，请稍等…")
	elif not accessibility_enabled:
		muted("当前关闭，上方打开开关并等待一帧后即可看到语义列表。")
	row_end()

	if accessibility_enabled:
		scroll_begin({"id": "a11y_snap_scroll", "height": 200, "width": "fill", "pad": 8, "gap": 4})
		column_begin({"width": "fill", "gap": 4})
		for it in snap:
			var r: Rect2 = it.get("rect", Rect2())
			var val := str(it.get("value", ""))
			if val.length() > 22:
				val = val.substr(0, 22) + "…"
			var line := "%s | name=\"%s\" | value=\"%s\" | rect(%d,%d %dx%d)" % [str(it.get("role", "")), str(it.get("name", "")), val, int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)]
			text(line, {"font": "mono", "size": 11, "width": "fill"})
		column_end()
		scroll_end()
	secondary("说明：开启后 CuiView 在 NOTIFICATION_ACCESSIBILITY_UPDATE 中把语义子元素挂到自身无障碍元素下并推送 role/name/value/bounds/actions；读屏器触发点击/聚焦时会发射 accessibility_action 信号。")
