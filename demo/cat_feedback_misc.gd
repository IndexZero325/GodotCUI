extends RefCounted

var _demo_image: Image = null
var _swipe_last: int = -1
var _selbar_last: int = -1
var _rem_tag_alive: bool = true
var _rem_tag_clicked: bool = false

func category_name() -> String:
	return "反馈与展示"

func items() -> Array:
	return [
		{"id": "avatar", "title": "头像 avatar", "method": "avatar", "brief": "姓名首字母、状态点、方角与图片头像", "methods": ["avatar"]},
		{"id": "avatar_group", "title": "头像组 avatar_group", "method": "avatar_group", "brief": "叠放头像与 +N 剩余计数", "methods": ["avatar_group"]},
		{"id": "icon", "title": "图标 icon", "method": "icon", "brief": "内置 Lucide 图标绘制，支持名称与尺寸颜色", "methods": ["icon"]},
		{"id": "banner", "title": "横幅通知 banner", "method": "banner", "brief": "带色调、动作按钮与关闭按钮的通知横幅", "methods": ["banner"]},
		{"id": "empty_state", "title": "空状态 empty_state", "method": "empty_state", "brief": "空数据占位、说明文案与主操作按钮", "methods": ["empty_state"]},
		{"id": "skeleton", "title": "骨架条 skeleton", "method": "skeleton", "brief": "流光扫过的内容加载占位条", "methods": ["skeleton"]},
		{"id": "skeleton_group", "title": "骨架屏组 skeleton_group", "method": "skeleton_group_begin", "brief": "组内骨架共享同一道扫光与点阵模式", "methods": ["skeleton_group_begin", "skeleton_group_end", "skeleton"]},
		{"id": "spinner", "title": "旋转加载 spinner", "method": "spinner", "brief": "15 种动画加载指示器（弧、彗星、矩阵、波纹等）", "methods": ["spinner"]},
		{"id": "loader", "title": "几何加载 loader", "method": "loader", "brief": "轻量几何动画加载器（点、条、脉冲、轨道、网格）", "methods": ["loader"]},
		{"id": "status_spinner", "title": "状态加载 status_spinner", "method": "status_spinner", "brief": "忙碌转圈完成后溶解为对勾或叉号", "methods": ["status_spinner"]},
		{"id": "status_tag", "title": "状态标签 status_tag", "method": "status_tag", "brief": "任务/审核流程状态徽标，支持可移除标签", "methods": ["status_tag"]},
		{"id": "progress_ring", "title": "环形进度 progress_ring", "method": "progress_ring", "brief": "圆环进度与中央百分比数值", "methods": ["progress_ring"]},
		{"id": "level_meter", "title": "音频电平表 level_meter", "method": "level_meter", "brief": "多声道 dB 电平柱、峰值保持与削波指示", "methods": ["level_meter"]},
		{"id": "meter", "title": "用量计量 meter", "method": "meter", "brief": "带用量读数与超阈值变色的进度条", "methods": ["meter"]},
		{"id": "metric", "title": "指标卡 metric", "method": "metric", "brief": "核心数值、环比涨跌箭头与迷你趋势线卡片", "methods": ["metric"]},
		{"id": "counter", "title": "滚动数字 counter", "method": "counter", "brief": "逐位滚动跳变的数字计数器与千分位", "methods": ["counter"]},
		{"id": "readout", "title": "数值读数 readout", "method": "readout", "brief": "大字号数值、单位与辅助说明行", "methods": ["readout"]},
		{"id": "countdown", "title": "倒计时牌 countdown", "method": "countdown", "brief": "天/时/分/秒翻牌式滚动倒计时", "methods": ["countdown"]},
		{"id": "dot_display", "title": "点阵屏 dot_display", "method": "dot_display", "brief": "LED 点阵文字显示，支持跑马灯滚动", "methods": ["dot_display"]},
		{"id": "ticker", "title": "滚动行情 ticker", "method": "ticker", "brief": "横向无缝滚动的行情/动态信息流", "methods": ["ticker"]},
		{"id": "selection_ring", "title": "选中光环 selection_ring", "method": "selection_ring", "brief": "给前一个组件叠加协作选中描边与名字旗标", "cat": "协作与在线", "methods": ["selection_ring"]},
		{"id": "presence", "title": "在线成员 presence", "method": "presence", "brief": "悬停散开的在线协作者头像叠放", "cat": "协作与在线", "methods": ["presence"]},
		{"id": "presence_pill", "title": "语音胶囊 presence_pill", "method": "presence_pill", "brief": "语音房成员胶囊与说话人动态声浪环", "cat": "协作与在线", "methods": ["presence_pill"]},
		{"id": "selection_bar", "title": "批量选择栏 selection_bar", "method": "selection_bar", "brief": "浮动的已选计数与批量操作栏，支持 Esc 清除", "methods": ["selection_bar"]},
		{"id": "checklist", "title": "检查清单 checklist", "method": "checklist", "brief": "新手引导任务清单，点击圆圈翻转完成态", "methods": ["checklist"]},
		{"id": "expandable_card", "title": "可展开卡 expandable_card", "method": "expandable_card_begin", "brief": "带头像图标、副标题、徽标的折叠卡片", "methods": ["expandable_card_begin", "expandable_card_end"]},
		{"id": "expandable_text", "title": "展开文本 expandable_text", "method": "expandable_text", "brief": "长文本折叠渐隐与展开/收起切换", "methods": ["expandable_text"]},
		{"id": "result_card", "title": "结果卡 result_card", "method": "result_card", "brief": "封面图底部渐暗叠加标题与状态胶囊的结果卡", "methods": ["result_card"]},
		{"id": "swipe_item", "title": "滑动行 swipe_item", "method": "swipe_item_begin", "brief": "横向拖动露出左右滑动操作按钮的行容器", "methods": ["swipe_item_begin", "swipe_item_end"]},
		{"id": "toc", "title": "目录导航 toc", "method": "toc", "brief": "滚动区联动高亮目录轨与点击定位锚点", "methods": ["toc", "toc_anchor"]},
		{"id": "user_menu", "title": "用户菜单 user_menu", "method": "user_menu_begin", "cat": "菜单与账户", "brief": "点击头像弹出带身份头部的账户菜单", "methods": ["user_menu_begin", "user_menu_end"]},
		{"id": "theme_switcher", "title": "主题切换组 theme_switcher", "method": "theme_switcher", "cat": "主题切换", "brief": "浅色/深色/跟随系统的图标分段切换器", "methods": ["theme_switcher"]},
		{"id": "theme_toggle", "title": "明暗切换钮 theme_toggle", "method": "theme_toggle", "cat": "主题切换", "brief": "太阳月亮图标形变切换明暗主题按钮", "methods": ["theme_toggle"]},
	]

func docs() -> Dictionary:
	return {
		"avatar": {
			"intro": "头像组件把姓名渲染为按名字稳定配色的首字母圆盘，也可传入图片纹理替代首字母。右下角支持在线状态小圆点（online/busy/away/其他灰色），square 可切换为圆角方形。尺寸默认 32，不传图片时安全使用首字母绘制。",
			"code": "cui_call(\"avatar\", [\"林小满\", {\"size\": 48, \"status\": \"online\"}])\ncui_call(\"avatar\", [\"Kate\", {\"size\": 48, \"square\": true, \"status\": \"busy\"}])",
			"opts": [
				["args[0] (name)", "姓名或显示名，字符串，用于生成首字母与稳定色相"],
				["args[1] (opts.size)", "头像直径，数值像素，默认 32"],
				["opts.status", "右下角状态点：\"online\" 绿、\"busy\" 红、\"away\" 琥珀、其他字符串灰，省略不画"],
				["opts.square", "bool，true 画圆角方形头像（圆角为 size*0.28），默认 false 圆形"],
				["opts.image / opts.avatar", "可选图片：Image 对象或图片文件路径字符串（经 CuiView 图片缓存上传纹理），缺省画首字母"],
				["返回值", "bool，绘制返回 true（非构建期返回 null）"],
			],
		},
		"avatar_group": {
			"intro": "把一组姓名渲染为紧凑叠放的头像组，相邻头像之间带描边圆环隔开。超出 max_visible 的成员折叠为末尾的 +N 计数圆盘。适合放在评论列表、协作者栏或卡片右上角。",
			"code": "cui_call(\"avatar_group\", [[\"Alice\", \"Bob\", \"Carol\", \"Dan\", \"Eve\"], 4, 32])",
			"opts": [
				["args[0] (names)", "姓名字符串数组 Array 或 PackedStringArray"],
				["args[1] (max_visible)", "最多直接显示的头像数，默认 4，<=0 时按 CUI 默认 4"],
				["args[2] (size)", "单个头像直径，默认 32"],
				["返回值", "true（绘制命令）"],
			],
		},
		"icon": {
			"intro": "绘制内置 Lucide 图标字体的单图标。第一个参数可直接写图标短名（如 \"check\"、\"plus\"、\"folder\"、\"download\"、\"trash\"、\"settings\"），自动映射到 CUI 图标字形；也可传原始 UTF-8 字形字符串。颜色支持 Color、\"#rrggbb\"、主题 token 名（如 \"accent\"、\"success\"）。",
			"code": "cui_call(\"icon\", [\"star\", 24, \"#f59e0b\"])\ncui_call(\"icon\", [\"settings\", 20, \"muted\"])",
			"opts": [
				["args[0] (icon)", "图标名称字符串（映射到内置图标字形）或直接字形字符"],
				["args[1] (size)", "图标尺寸，默认 16"],
				["args[2] (color)", "颜色：Color、\"#rrggbb\"、颜色 token 名（\"accent\"/\"danger\"/\"muted\" 等）或 [r,g,b]；省略或 null 用前景色"],
				["返回值", "true（绘制命令）"],
			],
		},
		"banner": {
			"intro": "通栏横幅提示，支持 tone 色调、前置图标、右侧动作按钮与右上角关闭按钮。关闭状态通过持久 bool 状态维护：默认状态键为 \"banner:open:<text>\"，关闭按钮会把 *open 置 false 并带弹性收起动画。返回值同时报告动作按钮点击与当前 open 状态。",
			"code": "var r = cui_call(\"banner\", [\"新版本 v2.4 已发布，包含性能优化\", true, {\"tone\": \"info\", \"icon\": \"sparkles\", \"action\": \"查看更新\", \"dismissible\": true}])\nif r[\"action\"]:\n    print(\"点击了横幅动作\")",
			"opts": [
				["args[0] (text)", "横幅正文文本（同时作为 CUI 内部组件身份的一部分）"],
				["args[1] (open)", "初始 open 布尔值（默认 true）；若传字符串则作为自定义状态键名"],
				["opts.tone", "色调：\"neutral\"/\"info\"/\"success\"/\"warning\"/\"danger\"/\"violet\"/\"teal\"/\"rose\"/\"accent\"，默认 accent"],
				["opts.icon", "前置图标名称（如 \"info\"、\"warning\"、\"circle_check\"）"],
				["opts.action", "横幅右侧动作按钮文字，点击时本次调用返回 action=true；省略则不显示按钮"],
				["opts.dismissible", "bool，是否显示右侧关闭 x 按钮，默认 false（预览建议开启）"],
				["opts.open", "若显式提供则作为受控模式每帧强制写入 *open；省略则由用户交互驱动"],
				["返回值", "Dictionary：{\"action\": 动作按钮本帧是否点击, \"clicked\": 同 action, \"open\": 当前 open 布尔, \"key\": 持久状态键}。清除状态键可用 view.clear_state(key) 重新打开"],
			],
		},
		"empty_state": {
			"intro": "用于列表为空、搜索无结果或尚未创建内容时的占位面板。居中显示大图标、标题、说明段落与一个主色按钮。仅当用户点击动作按钮时返回 true。",
			"code": "var clicked = cui_call(\"empty_state\", [\"还没有项目\", {\"icon\": \"folder\", \"description\": \"点击下方按钮创建你的第一个项目。\", \"action\": \"新建项目\"}])\nif clicked:\n    print(\"新建项目\")",
			"opts": [
				["args[0] (title)", "空状态标题字符串"],
				["opts.icon", "顶部大图标名称（如 \"inbox\"、\"folder\"、\"search\"），省略不画图标"],
				["opts.description", "标题下方的说明文本（可换行，最大宽度 360）"],
				["opts.action", "底部主按钮文字（自带 + 图标），省略则不画按钮"],
				["返回值", "bool：动作按钮本帧是否被点击"],
			],
		},
		"skeleton": {
			"intro": "内容加载时的骨架占位条，表面有持续流动的柔光扫过。宽度用 CUI size 表达（数值固定像素、\"fill\" 填满、\"50%\" 百分比），高度默认 14，圆角自动取高度一半。常与 skeleton_group 组合让多条占位共享扫光。",
			"code": "cui_call(\"skeleton\", [\"45%\", 22])\ncui_call(\"skeleton\", [\"fill\", 14])",
			"opts": [
				["args[0] (width)", "cui_size：数值 px、\"fill\"/\"grow\"、\"fit\" 或 \"50%\" 字符串，默认 \"fill\""],
				["args[1] (height)", "骨架条高度像素，默认 14"],
				["返回值", "true（绘制命令）"],
			],
		},
		"skeleton_group": {
			"intro": "骨架屏作用域容器，begin/end 之间放置的 skeleton 共享同一道扫过高光，而不是各自为政。dither 模式把占位画成点阵并让亮点带扫过（每秒请求约 20 帧）。组支持嵌套；handler 内部用作用域栈自动配对 end，即使忘记手动调用也会在帧末闭合。",
			"code": "cui_call(\"skeleton_group_begin\", [{\"dither\": true, \"width\": 520, \"gap\": 10}])\ncui_call(\"skeleton\", [\"45%\", 20])\ncui_call(\"skeleton\", [\"fill\", 12])\ncui_call(\"skeleton\", [\"fill\", 12])\ncui_call(\"skeleton_group_end\", [])",
			"opts": [
				["args[0] (opts.dither)", "bool，true 使用点阵与高亮带扫过，默认 false 普通流光"],
				["opts.width", "组容器宽度 cui_size，默认 fill（数值 px 或 \"fill\"）"],
				["opts.gap", "组内子项间距像素，默认 8"],
				["skeleton_group_end 参数", "无参数；仅当对应 begin 成功打开时执行配对闭合"],
				["返回值", "begin/end 均返回 true"],
			],
		},
		"spinner": {
			"intro": "高表现力动画加载器，共 15 种内置样式（arc、comet、dot_matrix、fill_drain、radar、ripple、upload、download、transfer、orbit、bounce、scan、pulse、spiral、plasma）。大多数样式为正方形，upload/download 宽为高的 25/32，transfer 为 50/32，bounce 为 40/28，scan 为 28/32。reduced motion 下自动显示静态帧。",
			"code": "cui_call(\"spinner\", [28, {\"style\": \"comet\", \"color\": \"accent\"}])\ncui_call(\"spinner\", [28, {\"style\": \"ripple\", \"color\": \"#38bdf8\"}])",
			"opts": [
				["args[0] (size)", "主尺寸（高度基准）像素，默认 20"],
				["opts.style", "样式名或枚举整数 0..14：\"arc\"(默认)/\"comet\"/\"dot_matrix\"/\"fill_drain\"/\"radar\"/\"ripple\"/\"upload\"/\"download\"/\"transfer\"/\"orbit\"/\"bounce\"/\"scan\"/\"pulse\"/\"spiral\"/\"plasma\""],
				["opts.color", "主色（Color 或 token 字符串），默认次级文本色"],
				["opts.track", "点阵/彗星底轨颜色，默认 color 的 12% 不透明度"],
				["返回值", "true（绘制命令）"],
			],
		},
		"loader": {
			"intro": "轻量几何动画加载器，提供 dots、bars、pulse、orbit、grid 五种简洁风格。相比 spinner 更小巧克制，适合按钮内嵌、卡片局部加载与小空间占位。默认尺寸 24，dots 的高度自动为 size 的一半。",
			"code": "cui_call(\"loader\", [{\"style\": \"orbit\", \"size\": 28, \"color\": \"accent\"}])",
			"opts": [
				["args[0] (opts.style)", "样式：\"dots\"(默认)/\"bars\"/\"pulse\"/\"orbit\"/\"grid\" 或整数 0..4"],
				["opts.size", "主尺寸像素，默认 24"],
				["opts.color", "颜色（Color、hex 或 token 名），默认次级文本色"],
				["返回值", "true（绘制命令）"],
			],
		},
		"status_spinner": {
			"intro": "把异步任务的状态变化画成一颗会呼吸的圆盘：busy 时显示彗星转圈，切换到 success 或 error 时圆盘内浮现对勾或叉号，停留约 1.8 秒后自动溶解消失（keep=true 则常驻）。返回 bool 表示当前图形是否仍在显示。",
			"code": "var shown = cui_call(\"status_spinner\", [\"save_task\", \"busy\", {\"size\": 24}])\n# status 也可传整数：0 idle, 1 busy, 2 success, 3 error",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串（状态变化计时依赖它）"],
				["args[1] (status)", "\"idle\"/\"busy\"(或 \"running\")/\"success\"/\"error\"，或整数 0..3"],
				["opts.size", "直径像素，默认 20"],
				["opts.color", "busy 圆环颜色，默认文本色"],
				["opts.keep", "bool，true 时 success/error 对勾叉号保持不消失，默认 false"],
				["返回值", "bool：当前状态标记是否仍在显示（C 函数返回的 shown）"],
			],
		},
		"status_tag": {
			"intro": "工作流与任务状态标签，内置 pending、in_progress、submitted、in_review、success、failed、expired、custom 八种状态的配色与图标。开启 removable 后悬停显示 x，点击（或 Enter/Delete/Backspace）时返回 true。",
			"code": "var removed = cui_call(\"status_tag\", [\"待审核\", \"in_review\", {\"removable\": true, \"size\": \"sm\"}])",
			"opts": [
				["args[0] (label)", "标签文本字符串"],
				["args[1] (status)", "\"pending\"/\"in_progress\"/\"submitted\"/\"in_review\"/\"success\"/\"failed\"/\"expired\"/\"custom\" 或整数 0..7"],
				["opts.size", "\"sm\"（24 高，适合表格）/\"md\"（默认，30 高）/\"lg\""],
				["opts.removable", "bool，可移除模式，点击返回 true，默认 false"],
				["opts.icon", "自定义前置图标名，替代状态默认图标"],
				["opts.tone", "自定义色调（\"danger\"/\"accent\" 等），默认使用状态色"],
				["opts.id", "可移除标签的独立身份 id（同一行有两个同名标签时用于区分）"],
				["返回值", "bool：removable 模式下是否被移除（普通模式恒 false）"],
			],
		},
		"progress_ring": {
			"intro": "圆环进度指示器，中央显示数值、底部/中心可带标签，value 范围 0..1 并带平滑过渡动画。label 同时作为组件身份 id；同一页画多个圆环时用 \"文字##唯一id\" 形式区分 id，label 中 \"##\" 后部分只作 id 不显示。",
			"code": "cui_call(\"progress_ring\", [\"导出##exp\", 0.68, 96])",
			"opts": [
				["args[0] (label)", "标签文本（支持 \"标题##id\" 隐藏后缀），同时作组件 id"],
				["args[1] (value)", "进度值 0..1（超出会钳制）"],
				["args[2] (size)", "圆环外径像素，<=0 时默认 96"],
				["返回值", "true（绘制命令）"],
			],
		},
		"level_meter": {
			"intro": "专业音频多声道电平表。levels 传入线性振幅数组（0..1，>=1.0 触发削波红灯并保持），内部按 20*log10 换算 dB 显示，支持峰值保持、下落速率、LED 分段与刻度。点击电平表可清除削波保持，点击本帧返回 true。",
			"code": "var cleared = cui_call(\"level_meter\", [\"master_out\", [0.42, 0.61], {\"scale\": true, \"segmented\": true, \"length\": 160}])",
			"opts": [
				["args[0] (id)", "唯一 id 字符串"],
				["args[1] (levels)", "线性振幅数组 Array 或 PackedFloat32Array（0..1，>=1 削波），数组长度即声道数（CUI 限制 1..8）"],
				["opts.min_db / opts.max_db", "显示范围，默认 -60 与 +6"],
				["opts.length", "柱长像素，默认 160"],
				["opts.thickness", "单声道柱宽像素，默认 6"],
				["opts.horizontal", "bool，true 横向柱（左到右），默认纵向"],
				["opts.scale", "bool，纵向时旁边画 dB 刻度标签"],
				["opts.segmented", "bool，画 LED 分段灯柱而非实心柱"],
				["opts.hold", "峰值保持秒数，默认 1.5，<0 关闭"],
				["opts.decay", "下落速率 dB/秒，默认 20"],
				["返回值", "bool：本帧是否点击了电平表清除削波指示灯"],
			],
		},
		"meter": {
			"intro": "简洁的配额/容量用量条：上方左侧名称、右侧 \"used / total unit\" 等宽数字，下方进度条在超过 75% 变警告黄、超过 90% 变危险红。适合存储空间、内存、CPU 配额面板。",
			"code": "cui_call(\"meter\", [\"内存\", 12.4, 16.0, \"GB\"])",
			"opts": [
				["args[0] (label)", "名称字符串（同时作进度条 id）"],
				["args[1] (used)", "已用量数值"],
				["args[2] (total)", "总量数值（>0 时计算占比）"],
				["args[3] (unit)", "单位字符串，如 \"GB\"、\"%\"，可省略为 \"\""],
				["返回值", "true（绘制命令）"],
			],
		},
		"metric": {
			"intro": "指标卡组件，卡片内依次排列带可选图标的标题、大号数值、环比变化（带上下趋势箭头与红绿语义色）以及底部迷你 sparkline 趋势线。lower_is_better 用于延迟/错误率等下降为好的指标，下降时显示绿色。",
			"code": "cui_call(\"metric\", [\"平均延迟\", \"42 ms\", {\"delta\": -8.4, \"lower_is_better\": true, \"icon\": \"zap\", \"width\": 220, \"spark\": [60, 55, 52, 50, 48, 42]}])",
			"opts": [
				["args[0] (label)", "指标名称字符串"],
				["args[1] (value)", "格式化好的数值字符串（如 \"48.2K\"、\"99.98%\"）"],
				["opts.delta", "涨跌百分比数值（如 4.2 显示 +4.2%），0 且无 delta_label 时隐藏"],
				["opts.delta_label", "自定义涨跌说明文字（替代百分比文本，箭头方向与颜色仍看 delta）"],
				["opts.spark", "sparkline 数值数组（至少 2 个元素才画）"],
				["opts.icon", "标题前小图标名称"],
				["opts.width", "卡片宽度 cui_size，默认 fill；并排卡片建议给数值如 200"],
				["opts.lower_is_better", "bool，true 时数值下降显示绿色（利好）"],
				["opts.color", "大数值文字颜色（Color 或 token 名）"],
				["返回值", "true（绘制命令）"],
			],
		},
		"counter": {
			"intro": "里程表式滚动数字组件，数值变化时每位数字独立滚动过渡。支持 printf 格式（如 \"%.1f\"）、千分位逗号分组、字体角色与颜色自定义，并强制 LTR 排列避免数字方向错乱。",
			"code": "cui_call(\"counter\", [\"views\", 48210, {\"group_thousands\": true, \"size\": 40, \"color\": \"accent\"}])",
			"opts": [
				["args[0] (id)", "组件唯一 id（滚动动画状态依赖它）"],
				["args[1] (value)", "要显示的数值（double）"],
				["opts.format", "printf 格式字符串，默认 \"%.0f\""],
				["opts.size", "字号像素，默认 32"],
				["opts.font", "字体角色：\"display\"(默认)/\"medium\"/\"body\"/\"mono\" 或整数"],
				["opts.color", "数字颜色，默认前景色"],
				["opts.group_thousands", "bool，true 加千分位逗号（48210 -> 48,210），默认 false"],
				["返回值", "true（绘制命令）"],
			],
		},
		"readout": {
			"intro": "传感器/工业面板风格数值读数，包含上方小标签、大号数值与可选单位、以及下方一行弱化 detail 说明。字号通过 size（sm=17 / md=28 / lg=44）调节，tone 或 accent 控制数值颜色。",
			"code": "cui_call(\"readout\", [\"CPU 温度\", \"64.5\", {\"unit\": \"°C\", \"detail\": \"较昨日 +1.2°\", \"tone\": \"warning\", \"size\": \"lg\"}])",
			"opts": [
				["args[0] (label)", "顶部小标签字符串"],
				["args[1] (value)", "数值文本字符串"],
				["opts.unit", "紧跟数值后的小号弱化单位（如 \"MG\"、\"rpm\"）"],
				["opts.detail", "数值下方的说明文字，省略不画"],
				["opts.size", "\"sm\"/\"md\"(默认)/\"lg\""],
				["opts.tone", "数值色调：\"success\"/\"warning\"/\"danger\"/\"info\" 等，默认 neutral"],
				["opts.accent", "bool，true 用主题强调色画数值"],
				["opts.align", "\"start\"(默认)/\"center\"/\"end\" 对齐"],
				["opts.width", "宽度 cui_size，默认 fit"],
				["返回值", "true（绘制命令）"],
			],
		},
		"countdown": {
			"intro": "活动/发布倒计时牌，把剩余秒数拆成 天、时、分、秒 四块翻牌砖，数字变化时旧数字向上滚出、新数字滚入。hide_days 隐藏天砖并把天数折算进小时；compact 画紧凑冒号分隔小砖。组件自动按秒唤醒重绘。",
			"code": "cui_call(\"countdown\", [\"launch\", 90061.0, {\"hide_days\": false, \"compact\": false}])",
			"opts": [
				["args[0] (id)", "倒计时唯一 id"],
				["args[1] (seconds_left)", "剩余秒数（double，负数按 0 处理）"],
				["opts.hide_days", "bool，true 不显示 Days 砖，默认 false"],
				["opts.compact", "bool，true 用紧凑数字砖加冒号分隔、隐藏底部单位名，默认 false"],
				["返回值", "true（绘制命令）"],
			],
		},
		"dot_display": {
			"intro": "复古 LED 点阵文字显示屏，把文本渲染为 5x7 点阵字模。支持自定义点间距 pitch、点颜色、accent 强调色、隐藏未点亮暗点 no_dim，以及文本超宽时的 marquee 跑马灯滚动。",
			"code": "cui_call(\"dot_display\", [\"DEPARTURE 20:45\", {\"pitch\": 4, \"accent\": true, \"marquee\": true, \"width\": 360}])",
			"opts": [
				["args[0] (text)", "要显示的文字字符串（建议大写英文/数字以获得最佳点阵效果）"],
				["opts.pitch", "点中心间距像素，默认 4"],
				["opts.color", "亮点颜色，默认前景色"],
				["opts.accent", "bool，亮点使用强调色"],
				["opts.no_dim", "bool，true 隐藏未点亮的暗点"],
				["opts.marquee", "bool，文本超宽时横向滚动而非缩小字号"],
				["opts.align", "\"start\"(默认)/\"center\"/\"end\" 文本位置"],
				["opts.width", "显示框宽度 cui_size，默认 fit 文本宽"],
				["返回值", "true（绘制命令）"],
			],
		},
		"ticker": {
			"intro": "横向无缝循环滚动的行情/快讯带，每项由 label、等宽数值 value 与涨跌百分比 delta 组成。鼠标悬停时自动暂停滚动，左右边缘带渐隐遮罩；lower_is_better 控制跌为利好（绿色）。",
			"code": "cui_call(\"ticker\", [\"stocks\", [{\"label\": \"NVDA\", \"value\": \"128.40\", \"delta\": 2.35}, {\"label\": \"AAPL\", \"value\": \"232.10\", \"delta\": -0.82}], {\"speed\": 60}])",
			"opts": [
				["args[0] (id)", "滚动带唯一 id"],
				["args[1] (items)", "字典数组，每项 {\"label\": 名称, \"value\": 数值文本(可空), \"delta\": 涨跌百分比(0 隐藏), \"lower_is_better\": bool}"],
				["opts.speed", "滚动速度 px/秒，默认 40"],
				["opts.height", "组件高度像素，默认 40"],
				["返回值", "true（绘制命令，组件宽度 fill 父容器并裁剪）"],
			],
		},
		"selection_ring": {
			"intro": "在当前帧刚画完的组件（ui->last_node）外叠加一圈协作选中描边与左上角名字小旗标，常用于多人白板/画布中表示“这项正被 Kate 选中”。需要在预览或回调中紧跟被标记的组件调用。",
			"code": "view.button(\"选中的图层\", {\"width\": 200})\ncui_call(\"selection_ring\", [\"#ec4899\", {\"name\": \"Kate\", \"radius\": 8}])",
			"opts": [
				["args[0] (color)", "描边颜色：Color、hex 或 token 名；不传/全零则用主题强调色"],
				["args[1] (opts.name)", "顶部角落的名字小旗标文字，null 或省略不画旗标"],
				["opts.radius", "圆环圆角半径像素，0（默认）跟随被选中组件圆角"],
				["返回值", "true（叠加层绘制命令）"],
			],
		},
		"presence": {
			"intro": "协作场景在线成员叠放组件。平时成员头像紧凑重叠成一排，鼠标悬停时头像弹簧展开并露出 tooltip（离线成员变暗并标注 away）。超出 max_visible 显示 +N 计数。",
			"code": "cui_call(\"presence\", [\"room_members\", [{\"name\": \"Alice\", \"color\": \"#6366f1\"}, {\"name\": \"Bob\", \"idle\": true}, \"陈晨\"], 5, 32])",
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (users)", "用户数组：元素为字典 {\"name\", \"color\"(可选), \"idle\"(bool), \"avatar\"/\"image\"(可选图片)}，也可直接写姓名字符串"],
				["args[2] (max_visible)", "最多显示头像数，默认 5"],
				["args[3] (size)", "头像直径像素，默认 30"],
				["返回值", "true（绘制命令）"],
			],
		},
		"presence_pill": {
			"intro": "语音/会议场景的成员胶囊条。胶囊内叠放用户头像与姓名 tooltip，第一个 speaking 且未 away 的用户会带上强调色光环并触发胶囊内声浪条动画，其余成员外扩让位。",
			"code": "cui_call(\"presence_pill\", [\"voice_room\", [{\"name\": \"小明\", \"speaking\": true, \"tone\": \"accent\"}, {\"name\": \"Alice\", \"away\": true}], {\"size\": 28, \"max_visible\": 5}])",
			"opts": [
				["args[0] (id)", "胶囊唯一 id"],
				["args[1] (users)", "字典数组：{\"name\", \"color\"(可选颜色), \"tone\"(可选主题色调), \"speaking\"(bool), \"away\"(bool), \"avatar\"/\"image\"(可选图片)}"],
				["opts.size", "胶囊内头像直径像素，默认 26"],
				["opts.max_visible", "最多直接显示头像数，超出折叠为 +n，默认 5"],
				["返回值", "true（绘制命令）"],
			],
		},
		"selection_bar": {
			"intro": "批量选择浮动操作栏：当已选数量大于 0（或由 opts.selected 的布尔数组统计出的数量大于 0）时，在前一个组件（或 opts.anchor）下方浮出圆角胶囊，显示计数、清除按钮和自定义批量动作按钮。按 Esc 或清除按钮会清空选择并返回 CUI_SELECTION_CLEARED(-2)。",
			"code": "var r = cui_call(\"selection_bar\", [\"file_sel\", 0, [{\"icon\": \"download\", \"label\": \"下载\"}, {\"icon\": \"trash\", \"label\": \"删除\", \"tone\": \"danger\"}], {\"item_count\": 4}])\n# r.action: >=0 动作下标, -1 无操作(CUI_SELECTION_NONE), -2 清除选择(CUI_SELECTION_CLEARED)",
			"opts": [
				["args[0] (id)", "组件唯一 id；持久选中状态键前缀 \"<id>:sel:<i>\""],
				["args[1] (count)", "未启用选中标志数组时的已选数量（int）；启用 flags 时由 CUI 自动统计"],
				["args[2] (actions)", "动作按钮字典数组：{\"icon\": 图标名, \"label\": 文字, \"tone\": 色调如 \"danger\"}"],
				["opts.item_count", "持久选中布尔标志数量；>0 时 handler 用 bool_state 键 \"<id>:sel:<i>\" 持有并在清除后写回"],
				["opts.selected", "可选初始布尔数组（提供初值并决定 item_count）；若加 opts.controlled=true 则每帧强制按数组同步"],
				["opts.count_format", "计数 printf 格式，默认 \"%d selected\""],
				["opts.anchor", "可选锚点 cui_id（整数），0（默认）取前一个组件 ui->last_id"],
				["opts.no_escape", "bool，true 禁用 Esc 清除"],
				["返回值", "Dictionary：{\"action\": 结果码, \"result\": 同 action, \"cleared\": 是否清除, \"count\": 当前选中数, \"selected\": 当前各标志布尔数组}。状态键可用 view.get_ui_state(key) 读取"],
			],
		},
		"checklist": {
			"intro": "新手引导/上线前检查清单卡片，带标题、完成计数副标题、右上角进度圆环与可勾选步骤列表。当前第一个未完成步骤自动展开显示描述与动作按钮；点击步骤圆圈会翻转该步 done 状态，handler 用持久 bool_state 保存并返回最新完成数组。",
			"code": "var r = cui_call(\"checklist\", [\"onboard\", [{\"title\": \"创建项目\", \"done\": true}, {\"title\": \"邀请成员\", \"description\": \"协作更高效\", \"action\": \"去邀请\"}], {\"title\": \"快速上手\"}])\nprint(r[\"done_count\"], r[\"action\"])",
			"opts": [
				["args[0] (id)", "清单唯一 id；步骤状态键为 \"<id>:step:<下标>\""],
				["args[1] (steps)", "步骤字典数组：{\"title\": 步骤文字, \"description\": 展开说明(可选), \"action\": 主按钮文字(可选), \"done\": 初始完成布尔}。点击圆圈后状态自动持久"],
				["opts.title", "卡片标题，默认 \"Get started\""],
				["opts.description", "标题下自定义说明（默认自动显示 \"x of n complete\"）"],
				["返回值", "Dictionary：{\"action\": 被点击动作按钮的步骤下标(-1 无), \"index\": 同 action, \"done\": 各步完成布尔数组, \"done_count\": 已完成数}。可用 view.clear_state(\"<id>:step:<k>\") 重置某步"],
			],
		},
		"expandable_card": {
			"intro": "可展开折叠卡片，头部包含可选图标、标题、描述、自定义色调徽标与旋转箭头。open 布尔指针由持久状态键 \"ec:open:<title>\"（或 opts.state_key）持有，点击头部翻转 open 并播放弹簧展开动画。仅当内容容器实际打开时 begin 返回 true 并压入作用域。",
			"code": "var open_body = cui_call(\"expandable_card_begin\", [\"高级网络设置\", true, {\"description\": \"代理、超时与重试策略\", \"icon\": \"settings\", \"badge\": \"Pro\", \"badge_tone\": \"accent\"}])\nif open_body:\n    view.secondary(\"最大重试次数：3\")\n    view.button(\"保存设置###net_save\")\ncui_call(\"expandable_card_end\", [])",
			"opts": [
				["args[0] (title)", "卡片标题字符串（同时作为内部身份 id 的一部分）"],
				["args[1] (open)", "初始展开布尔值，默认 false"],
				["opts.description", "标题下方弱化副标题"],
				["opts.icon", "标题前小图标名称"],
				["opts.badge", "箭头前的小徽标文字"],
				["opts.badge_tone", "徽标色调（\"accent\"/\"success\"/\"warning\" 等），默认 neutral"],
				["opts.open", "显式提供时作为受控模式每帧强制设置 open；opts.state_key 可自定义持久状态键名"],
				["返回值与配对", "expandable_card_begin 返回 bool（内容区是否打开，仅 true 时推入自动闭合栈）；expandable_card_end() 闭合最近打开的卡片（begin 为 false 时调用安全无副作用）。open 状态可用 view.get_ui_state(\"ec:open:<title>\") 读取"],
			],
		},
		"expandable_text": {
			"intro": "长文本折叠组件，收起时只显示指定行数并在末行底部做渐隐遮罩，下方附 \"Show more\" 链接；展开后平滑过渡到全文高度并变为 \"Show less\"。文本不足指定行数时自动隐藏切换链接。",
			"code": "var toggled = cui_call(\"expandable_text\", [\"intro_p1\", \"很长的正文……\", {\"lines\": 2}])",
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (text)", "正文文本字符串"],
				["opts.lines", "收起时显示行数，默认 3"],
				["opts.size", "正文字号像素，默认主题正文大小"],
				["opts.color", "文字颜色（Color 或 token），默认前景色"],
				["opts.fade_to", "末行渐隐到的背景色（应与底色一致，如 \"background\" 或 \"surface\"），默认背景色"],
				["返回值", "bool：本帧用户是否点击了展开/收起链接"],
			],
		},
		"result_card": {
			"intro": "带封面大图与底部深色渐变压暗层的视觉结果卡片，白色标题与说明文字叠在图片底部，左上角可放带状态色圆点的胶囊徽标。点击图片纹理或卡片返回 true（鼠标悬停有轻微按压缩放反馈）。不传图片时绘制主题弱化底色块（安全占位）。",
			"code": "var clicked = cui_call(\"result_card\", [\"gen_img_1\", image_or_path, \"日落海景概念图\", {\"caption\": \"Flux Pro · 1024x768\", \"badge\": \"完成\", \"width\": 240, \"image_w\": 320, \"image_h\": 240}])",
			"opts": [
				["args[0] (id)", "卡片唯一 id"],
				["args[1] (image)", "封面来源：Image 对象、图片文件路径字符串（自动上传缓存为 cui_texture）或纹理整数句柄；传 null/\"\" 画占位色块"],
				["args[2] (title)", "封面底部白色标题字符串"],
				["opts.caption", "标题下方白色半透明副标题"],
				["opts.badge", "左上角深色胶囊徽标文字"],
				["opts.badge_tone", "徽标圆点色调，默认 \"success\""],
				["opts.image_w / opts.image_h", "图片原始像素宽高，设置后按容器比例居中裁剪不拉伸；0 则拉伸"],
				["opts.width", "卡片宽度 cui_size，默认 fill 上限 320"],
				["opts.aspect", "高宽比（height/width），默认 1.25"],
				["返回值", "bool：卡片本帧是否被点击"],
			],
		},
		"swipe_item": {
			"intro": "移动端风格横向滑动操作行：begin 与 end 之间放前景行内容（label、图标、按钮等），用户左右拖动（或触控板横向滑动）露出底层动作区。封装层会把触控板平滑滚轮与 Pan 手势的滚动相位（FINGERS / 停顿后 MOMENTUM / 复位 WHEEL）经 cui_input_scroll_phase 传给 CUI，用于仲裁横向滑动与纵向父容器滚动。松手或长滑触发动作，end 返回被触发的动作编码：0..left_count-1 表示左侧动作，100+i 表示右侧第 i 个动作，-1 表示未触发。",
			"code": "cui_call(\"swipe_item_begin\", [\"mail_1\", [{\"icon\": \"check\", \"label\": \"归档\", \"tone\": \"success\"}], [{\"icon\": \"trash\", \"label\": \"删除\", \"tone\": \"danger\"}]])\nview.label(\"主题：本周产品周报###mail_lbl\")\nvar action = cui_call(\"swipe_item_end\", [])\nif action >= 100:\n    print(\"删除\", action - 100)",
			"opts": [
				["args[0] (id)", "行唯一 id（内部会自动 push_id/pop_id）"],
				["args[1] (left)", "左滑露出的左侧动作数组：{\"icon\", \"label\", \"tone\"} 字典或纯文字字符串"],
				["args[2] (right)", "右滑露出的右侧动作数组，格式同上"],
				["swipe_item_end", "无参数，返回 int 动作编码（-1 无，0..L-1 左侧索引，100.. 右侧 100+索引）"],
				["配对规则", "begin 返回 void 并始终打开容器，handler 自动压入作用域栈；手动调用 swipe_item_end 会从栈弹出并闭合，漏调时帧末自动闭合"],
			],
		},
		"toc": {
			"intro": "与滚动区域联动的目录导航条：左侧有随阅读进度增长的细进度轨和当前章节标记，右侧列出最多 64 个章节标题，点击目录项会平滑滚动对应 scroll_id 的滚动区到该锚点。anchor 必须与滚动区内部调用 cui_toc_anchor 的名字一致。",
			"code": "# 在与 scroll_begin 相同的父作用域中、scroll_end 之后调用：\nview.scroll_begin({\"id\": \"doc_scroll\", \"width\": 360, \"height\": 240})\ncui_call(\"toc_anchor\", [\"sec1\"])\nview.heading(\"第一节\", 3)\nview.text(\"正文……\")\nview.scroll_end()\nvar active = cui_call(\"toc\", [\"doc_scroll\", [{\"title\": \"第一节\", \"anchor\": \"sec1\", \"level\": 0}]])",
			"opts": [
				["args[0] (scroll_id)", "目标滚动区 id 字符串（须与 scroll_begin 的 opts.id 一致，并在同一父作用域内调用）"],
				["args[1] (items)", "目录项字典数组：{\"title\": 显示标题, \"anchor\": 锚点字符串, \"level\": 缩进层级 0..4(每级 12px)}"],
				["toc_anchor", "cui_call(\"toc_anchor\", [anchor]) 放在滚动区内部各章节标题处，画一个 0 高度的锚点标记"],
				["返回值", "toc 返回当前激活章节下标 int（0 起始）；toc_anchor 返回 true"],
			],
		},
		"user_menu": {
			"intro": "用户账户菜单触发器加弹出菜单作用域。触发按钮画头像、状态点、姓名、邮箱副行与上下箭头；点击后弹出带大号身份头部的浮层菜单，begin 返回 true 时在浮层内继续绘制菜单项。仅当菜单真正打开时压入作用域。",
			"code": "var opened = cui_call(\"user_menu_begin\", [\"林小满\", {\"detail\": \"xiaoman@example.com\", \"status\": \"online\", \"placement\": \"bottom\", \"width\": 248}])\nif opened:\n    view.button(\"个人资料###um_p1\", {\"variant\": \"ghost\"})\n    view.separator()\n    view.button(\"退出登录###um_logout\", {\"variant\": \"ghost\"})\ncui_call(\"user_menu_end\", [])",
			"opts": [
				["args[0] (name)", "用户名（用于头像首字母、标题和内部身份 id）"],
				["opts.detail", "名字下方副行文字（如邮箱），同时出现在弹出菜单头部"],
				["opts.status", "头像状态点：\"online\"/\"busy\"/\"away\" 或其他灰色"],
				["opts.avatar / opts.image", "可选头像图片（Image 对象或文件路径），替代首字母"],
				["opts.compact", "bool，true 只显示紧凑头像按钮（菜单在下方打开），默认 false 完整姓名行"],
				["opts.placement", "弹出位置枚举名或整数：\"bottom_start\"(0，注意 C 把 0 当默认)/\"bottom\"/\"bottom_end\"/\"top_start\" 等；非 compact 默认 top_start，compact 默认 bottom_end"],
				["opts.width", "弹出菜单宽度像素，默认 248"],
				["返回值与配对", "user_menu_begin 返回 bool（菜单是否打开，仅 true 时推入作用域）；user_menu_end 无参数返回 true，闭合浮层"],
			],
		},
		"theme_switcher": {
			"intro": "紧凑的图标分段主题切换器，包含太阳（浅色）、月亮（深色），可选显示器（跟随系统）图标。选择浅色或深色立即切换主题并同步 CuiView 的 dark_mode；选择第 3 段（mode=2 跟随系统）时按 DisplayServer.is_dark_mode() 解析并跟随系统深浅色。封装按 state_key 推入独立 cui_push_id 作用域，避免同页多个切换器共享 CUI 内部 \"##theme-switcher\" 节点 ID 而碰撞叠画。mode 持久保存在 state_key 指定的 int_state 键中（默认 \"theme_switcher:mode\"）。",
			"code": "var r = cui_call(\"theme_switcher\", [1, true])\nprint(\"当前模式:\", r[\"mode\"], \"本帧变化:\", r[\"changed\"])",
			"opts": [
				["args[0] (mode)", "初始模式整数：0 浅色、1 深色、2 跟随系统；省略时默认取当前视图明暗状态"],
				["args[1] (with_system)", "bool，是否包含第 3 个“跟随系统”按钮，默认 true"],
				["args[2] (state_key)", "可选自定义状态键字符串，默认 \"theme_switcher:mode\""],
				["返回值", "Dictionary：{\"mode\": 当前模式(0/1/2), \"value\": 同 mode, \"changed\": 本帧是否切换}。注意：mode=2 时 CUI 不自动应用系统主题，由应用自行处理"],
			],
		},
		"theme_toggle": {
			"intro": "太阳/月亮单图标按钮，点击时带形变动画切换浅色与深色主题（内部调用 cui_theme_toggle 与 cui_set_theme）。handler 会同步 CuiView 的 dark_mode 属性，使 CUI 内部配色与视图背景保持一致。返回本帧是否点击。",
			"code": "var clicked = cui_call(\"theme_toggle\", [])\n# 当前是否深色也可通过 view.is_dark_mode() 查询",
			"opts": [
				["参数", "无参数（传空数组 [] 即可）"],
				["返回值", "bool：本帧按钮是否被点击（主题在点击时已自动切换）"],
			],
		},
	}

func _get_demo_image() -> Image:
	if _demo_image != null:
		return _demo_image
	_demo_image = Image.create(320, 240, false, Image.FORMAT_RGBA8)
	for y in range(240):
		var u = float(y) / 239.0
		for x in range(320):
			var t = float(x) / 319.0
			var c = Color(0.12 + 0.55 * t, 0.18 + 0.38 * (1.0 - u) + 0.12 * t, 0.48 + 0.42 * u, 1.0)
			if y > 140 + int(28.0 * sin(t * 9.0)):
				c = Color(0.07 + 0.1 * t, 0.09 + 0.08 * t, 0.22 + 0.12 * u, 1.0)
			_demo_image.set_pixel(x, y, c)
	return _demo_image

func preview(page_id: String, view) -> void:
	match page_id:
		"avatar":
			view.row_begin({"width": 560, "gap": 20, "align": "center", "wrap": true})
			view.cui_call("avatar", ["林小满", {"size": 48, "status": "online"}])
			view.cui_call("avatar", ["Kate Zhao", {"size": 48, "status": "busy", "square": true}])
			view.cui_call("avatar", ["Tomas", {"size": 48, "status": "away"}])
			view.cui_call("avatar", ["离线用户", {"size": 48}])
			view.cui_call("avatar", ["图片头像", {"size": 56, "image": _get_demo_image(), "status": "online"}])
			view.cui_call("avatar", ["Mini", {"size": 28, "status": "online"}])
			view.row_end()
			view.secondary("首字母头像按姓名稳定配色；右下角绿/红/黄点分别表示 online / busy / away。")

		"avatar_group":
			view.cui_call("avatar_group", [["Alice", "Bobby", "Chen", "Dora", "Ethan", "Fiona"], 4, 36])
			view.gap(16)
			view.cui_call("avatar_group", [["张三", "李四", "王五"], 5, 28])
			view.gap(16)
			view.muted("第一组共 6 人、max_visible=4，其余折叠为 +2；悬停无展开但头像组整体显示。")

		"icon":
			view.row_begin({"width": 560, "gap": 22, "wrap": true, "align": "center"})
			var names = ["check", "x", "plus", "search", "settings", "user", "bell", "mail", "calendar", "clock", "star", "heart", "folder", "file", "download", "upload", "trash", "edit"]
			for i in range(names.size()):
				var nm = names[i]
				if nm == "edit":
					nm = "pencil"
				view.cui_call("icon", [nm, 24, "accent" if i % 3 == 0 else null])
			view.row_end()
			view.row_begin({"width": 560, "gap": 18, "align": "center"})
			view.cui_call("icon", ["circle_check", 32, "success"])
			view.cui_call("icon", ["warning", 32, "warning"])
			view.cui_call("icon", ["circle_alert", 32, "danger"])
			view.cui_call("icon", ["heart", 40, "#ec4899"])
			view.cui_call("icon", ["sparkles", 40, "#8b5cf6"])
			view.row_end()

		"banner":
			var b1_text = "你的团队空间将在 7 天后升级到专业版，新功能预览已开放"
			var r1 = view.cui_call("banner", [b1_text, true, {"tone": "info", "icon": "sparkles", "action": "查看详情", "dismissible": true}])
			view.gap(10)
			var b2_text = "检测到 3 个后台任务失败，请及时检查运行日志"
			var r2 = view.cui_call("banner", [b2_text, true, {"tone": "warning", "icon": "warning", "action": "查看日志", "dismissible": true}])
			view.gap(10)
			view.cui_call("banner", ["账户密码已成功更新，所有其他设备已退出登录", true, {"tone": "success", "icon": "circle_check", "dismissible": false}])
			view.gap(12)
			view.row_begin({"width": 560, "gap": 12})
			if view.button("重置可关闭横幅###banner_reset", {"variant": "outline", "size": "sm"}):
				view.clear_state("banner:open:" + b1_text)
				view.clear_state("banner:open:" + b2_text)
			view.secondary("动作点击 b1=%s b2=%s，open 状态 b1=%s b2=%s" % [str(r1["action"]), str(r2["action"]), str(r1["open"]), str(r2["open"])])
			view.row_end()

		"empty_state":
			view.box_begin({"width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 14})
			var clicked = view.cui_call("empty_state", ["没有找到匹配的文件", {"icon": "inbox", "description": "试试更换搜索关键词或清除筛选条件，也可以直接上传新文件。", "action": "上传文件"}])
			view.box_end()
			if clicked:
				view.secondary("用户点击了“上传文件”按钮！")

		"skeleton":
			view.box_begin({"width": 560, "gap": 10})
			view.cui_call("skeleton", ["40%", 22])
			view.cui_call("skeleton", ["fill", 14])
			view.cui_call("skeleton", ["fill", 14])
			view.cui_call("skeleton", ["72%", 14])
			view.row_begin({"width": 520, "gap": 12, "align": "center"})
			view.cui_call("skeleton", [48, 48])
			view.column_begin({"width": 440, "gap": 8})
			view.cui_call("skeleton", ["60%", 16])
			view.cui_call("skeleton", ["90%", 12])
			view.column_end()
			view.row_end()
			view.box_end()

		"skeleton_group":
			view.cui_call("skeleton_group_begin", [{"dither": true, "width": 560, "gap": 12}])
			view.row_begin({"width": 540, "gap": 14})
			view.cui_call("skeleton", [56, 56])
			view.column_begin({"width": 460, "gap": 10})
			view.cui_call("skeleton", ["45%", 20])
			view.cui_call("skeleton", ["95%", 12])
			view.cui_call("skeleton", ["80%", 12])
			view.column_end()
			view.row_end()
			view.cui_call("skeleton", ["fill", 16])
			view.cui_call("skeleton", ["70%", 16])
			view.cui_call("skeleton_group_end", [])
			view.gap(14)
			view.cui_call("skeleton_group_begin", [{"dither": false, "width": 560, "gap": 10}])
			view.cui_call("skeleton", ["55%", 22])
			view.cui_call("skeleton", ["fill", 12])
			view.cui_call("skeleton_group_end", [])
			view.muted("上组 dither=true 点阵扫光，下组 dither=false 普通流光；组内骨架共享同一道扫光。")

		"spinner":
			var styles = ["arc", "comet", "dot_matrix", "fill_drain", "radar", "ripple", "upload", "download", "transfer", "orbit", "bounce", "scan", "pulse", "spiral", "plasma"]
			var cols = 5
			for r in range(3):
				view.row_begin({"width": 580, "gap": 26, "align": "center"})
				for c in range(cols):
					var idx = r * cols + c
					if idx < styles.size():
						view.column_begin({"width": 92, "gap": 8, "align": "center"})
						view.cui_call("spinner", [34, {"style": styles[idx], "color": "accent"}])
						view.muted(styles[idx])
						view.column_end()
				view.row_end()

		"loader":
			var styles = ["dots", "bars", "pulse", "orbit", "grid"]
			view.row_begin({"width": 560, "gap": 28, "align": "center"})
			for s in styles:
				view.column_begin({"width": 96, "gap": 12, "align": "center"})
				view.cui_call("loader", [{"style": s, "size": 32, "color": "accent"}])
				view.secondary(s)
				view.column_end()
			view.row_end()
			view.gap(10)
			view.row_begin({"width": 560, "gap": 16, "align": "center"})
			view.button("加载中按钮###loader_btn", {"loading": true})
			view.cui_call("loader", [{"style": "pulse", "size": 20, "color": "danger"}])
			view.cui_call("loader", [{"style": "bars", "size": 20, "color": "#14b8a6"}])
			view.muted("小尺寸彩色 loader 常用于局部异步状态提示")
			view.row_end()

		"status_spinner":
			var phase = int(Time.get_ticks_msec() / 2800) % 4
			var statuses = ["busy", "success", "busy", "error"]
			var labels = ["自动保存草稿", "部署生产环境", "同步远端仓库", "索引知识库"]
			view.row_begin({"width": 560, "gap": 26, "align": "center"})
			for i in range(4):
				var st = statuses[(phase + i) % 4]
				view.row_begin({"width": 132, "gap": 8, "align": "center"})
				var shown = view.cui_call("status_spinner", ["demo_fb_ss_" + str(i), st, {"size": 22, "keep": i == 1}])
				view.secondary(labels[i] if labels[i].length() < 8 else st)
				view.row_end()
			view.row_end()
			view.muted("每 2.8 秒自动轮播状态：busy 转圈 -> success/error 对勾叉号停留后溶解；第 2 个示例 keep=true 常驻。")

		"status_tag":
			var tags = [
				["排队中", "pending"], ["进行中", "in_progress"], ["已提交", "submitted"],
				["审核中", "in_review"], ["已通过", "success"], ["已失败", "failed"],
				["已过期", "expired"], ["定制标签", "custom"],
			]
			view.row_begin({"width": 580, "gap": 10, "wrap": true})
			for t in tags:
				var opts = {}
				if t[1] == "custom":
					opts = {"icon": "star", "tone": "violet"}
				elif t[1] == "in_review":
					opts = {"size": "sm"}
				view.cui_call("status_tag", [t[0], t[1], opts])
			view.row_end()
			view.gap(12)
			view.row_begin({"width": 560, "gap": 14, "align": "center"})
			if _rem_tag_alive:
				if view.cui_call("status_tag", ["可移除标签（点我删除）", "success", {"removable": true}]):
					_rem_tag_alive = false
					_rem_tag_clicked = true
			else:
				view.muted("标签已移除")
			if view.button("恢复标签###stag_reset", {"variant": "outline", "size": "sm"}):
				_rem_tag_alive = true
			view.muted("上次点击移除=" + str(_rem_tag_clicked))
			view.row_end()

		"progress_ring":
			view.row_begin({"width": 560, "gap": 40, "align": "center"})
			view.cui_call("progress_ring", ["上传##ring1", 0.68, 104])
			var t = Time.get_ticks_msec() / 1000.0
			var anim_v = 0.5 + 0.5 * sin(t * 1.4)
			view.cui_call("progress_ring", ["实时##ring2", anim_v, 104])
			view.cui_call("progress_ring", ["##ring_hidden", 0.92, 80])
			view.cui_call("progress_ring", ["完成##ring3", 1.0, 96])
			view.row_end()
			view.muted("value 取值 0..1；第三个环 label 为 \"##ring_hidden\"（只作 id 不画底部文字）。")

		"level_meter":
			var t = Time.get_ticks_msec() / 1000.0
			var lv = [
				0.35 + 0.45 * abs(sin(t * 3.7)) * abs(cos(t * 1.3)),
				0.35 + 0.5 * abs(sin(t * 2.9 + 0.6)),
				0.15 + 0.2 * abs(sin(t * 5.1)),
			]
			view.row_begin({"width": 560, "gap": 40, "align": "center"})
			view.row_begin({"gap": 18, "align": "end"})
			var cleared = view.cui_call("level_meter", ["demo_fb_meter_v", lv, {"scale": true, "segmented": true, "length": 170, "thickness": 10}])
			view.muted("点击电平表清削波：\n" + str(cleared))
			view.row_end()
			view.column_begin({"width": 320, "gap": 18})
			view.cui_call("level_meter", ["demo_fb_meter_h1", [lv[0], lv[1]], {"horizontal": true, "scale": false, "length": 280, "thickness": 12}])
			view.cui_call("level_meter", ["demo_fb_meter_h2", [lv[1] * 0.6, lv[0] * 0.5], {"horizontal": true, "segmented": true, "length": 280, "thickness": 8}])
			view.cui_call("level_meter", ["demo_fb_meter_v2", [lv[2], lv[0]], {"length": 100, "thickness": 8, "scale": false}])
			view.column_end()
			view.row_end()

		"meter":
			view.column_begin({"width": 540, "gap": 16})
			view.cui_call("meter", ["CPU 配额", 42, 100, "%"])
			view.cui_call("meter", ["内存占用（>75% 变黄）", 13.2, 16.0, "GB"])
			view.cui_call("meter", ["磁盘空间（>90% 变红）", 932, 1000, "GB"])
			view.cui_call("meter", ["带宽峰值", 4.8, 10.0, "Gbps"])
			view.column_end()

		"metric":
			view.row_begin({"width": 580, "gap": 14, "wrap": true})
			view.cui_call("metric", ["月活跃用户", "48.2K", {"delta": 12.5, "icon": "users", "width": 180, "spark": [20, 24, 23, 30, 36, 41, 48]}])
			view.cui_call("metric", ["接口 P95 延迟", "128 ms", {"delta": -9.6, "lower_is_better": true, "icon": "zap", "width": 180, "spark": [210, 195, 180, 166, 150, 128]}])
			view.cui_call("metric", ["错误率", "2.4%", {"delta": 1.8, "icon": "alert", "width": 180, "spark": [1.1, 1.0, 1.4, 1.9, 1.6, 2.4], "color": "danger"}])
			view.row_end()

		"counter":
			var val = view.slider("demo_fb_counter_slider", "调整数值", 0.0, 999999.0, 48210.0, {"width": 480, "show_value": true})
			view.cui_call("counter", ["demo_fb_counter_main", val, {"group_thousands": true, "size": 46, "color": "accent"}])
			view.cui_call("counter", ["demo_fb_counter_dec", val * 1.25, {"format": "%.2f", "size": 30, "font": "mono"}])
			var t = Time.get_ticks_msec() / 1000.0
			view.cui_call("counter", ["demo_fb_counter_live", 500000.0 + 400000.0 * sin(t), {"group_thousands": true, "size": 36}])
			view.muted("第三行为自动连续滚动数字，观察每位数字独立的滚轮过渡。")

		"readout":
			view.row_begin({"width": 580, "gap": 30, "wrap": true, "align": "end"})
			view.cui_call("readout", ["CPU 频率", "4.85", {"unit": "GHz", "detail": "负载正常", "size": "md", "accent": true}])
			view.cui_call("readout", ["显存温度", "78.4", {"unit": "°C", "detail": "接近阈值", "tone": "warning", "size": "lg"}])
			view.cui_call("readout", ["队列积压", "128", {"unit": "条", "size": "sm", "tone": "danger"}])
			view.row_end()

		"countdown":
			var elapsed = fmod(Time.get_ticks_msec() / 1000.0, 3600.0)
			var remain = 2.0 * 86400.0 + 5.0 * 3600.0 + 18.0 * 60.0 + 30.0 - elapsed
			view.cui_call("countdown", ["demo_fb_cd_main", remain, {}])
			view.gap(16)
			view.cui_call("countdown", ["demo_fb_cd_compact", remain, {"compact": true, "hide_days": true}])
			view.muted("上半为标准四格翻牌倒计时（每秒滚动），下半为 compact + hide_days 紧凑模式。")

		"dot_display":
			view.column_begin({"width": 560, "gap": 16})
			view.cui_call("dot_display", ["READY  88:99:00", {"pitch": 5}])
			view.cui_call("dot_display", ["SIGNAL OK", {"pitch": 4, "accent": true}])
			view.cui_call("dot_display", ["#1A  DEPARTURE   NOW BOARDING  GATE 12  ", {"pitch": 3.5, "color": "#22c55e", "marquee": true, "width": 480}])
			view.cui_call("dot_display", ["PURE DOTS", {"pitch": 4, "no_dim": true, "color": "accent"}])
			view.column_end()
			view.muted("第 3 行开启 marquee=true 与固定 width=480，超长文本横向跑马灯滚动。")

		"ticker":
			var items = [
				{"label": "NVDA", "value": "128.42", "delta": 2.36},
				{"label": "AAPL", "value": "231.80", "delta": -0.74},
				{"label": "TSLA", "value": "412.15", "delta": 4.12},
				{"label": "BTC/USD", "value": "96420.5", "delta": 1.85},
				{"label": "ETH/USD", "value": "3420.0", "delta": -1.26},
				{"label": "沪深300", "value": "3988.2", "delta": 0.64},
				{"label": "USD/CNY", "value": "7.14", "delta": 0.0},
			]
			view.box_begin({"width": 580, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "clip": true})
			view.cui_call("ticker", ["demo_fb_ticker", items, {"speed": 70, "height": 44}])
			view.box_end()
			view.muted("鼠标移入行情带悬停可暂停滚动；左右边缘自带渐隐效果。")

		"selection_ring":
			view.box_begin({"width": 540, "gap": 18})
			view.button("未被选中的普通按钮###sr_b1", {"width": 200})
			view.button("Kate 选中了这块卡片###sr_b2", {"width": 280, "variant": "primary"})
			view.cui_call("selection_ring", ["#ec4899", {"name": "Kate", "radius": 10}])
			view.button("李雷选中的操作项###sr_b3", {"width": 240, "variant": "outline"})
			view.cui_call("selection_ring", ["accent", {"name": "李雷"}])
			view.box_end()
			view.muted("selection_ring 叠加在刚绘制的上一个组件外缘，不占用额外布局空间。")

		"presence":
			view.row_begin({"width": 560, "gap": 30, "align": "center"})
			view.cui_call("presence", ["demo_fb_pres1", [
				{"name": "Alice Wang", "color": "#6366f1"},
				{"name": "Bob Li", "color": "#10b981"},
				{"name": "陈晨", "color": "#f59e0b"},
				{"name": "Kate", "idle": true},
				{"name": "Diana", "color": "#ec4899"},
				{"name": "Ethan"},
			], 5, 34])
			view.muted("悬停左侧头像组：成员会展开间距，离开的成员变暗")
			view.row_end()

		"presence_pill":
			view.column_begin({"width": 560, "gap": 16})
			view.cui_call("presence_pill", ["demo_fb_pp1", [
				{"name": "周舟", "speaking": true, "tone": "accent"},
				{"name": "Alice", "tone": "teal"},
				{"name": "Boris", "tone": "violet"},
				{"name": "小明", "away": true},
			], {"size": 28}])
			view.cui_call("presence_pill", ["demo_fb_pp2", [
				{"name": "Rachel", "speaking": false, "color": "#22c55e"},
				{"name": "Momo", "speaking": false},
			], {"size": 24, "max_visible": 4}])
			view.muted("第 1 个胶囊中“周舟” speaking=true，头像带光环且胶囊左侧展开声浪条。")
			view.column_end()

		"selection_bar":
			view.row_begin({"width": 540, "gap": 14, "wrap": true})
			for i in range(4):
				view.checkbox("demo_fb_selbar:sel:" + str(i), "文件 " + str(i + 1), i < 2)
			view.row_end()
			view.gap(8)
			view.box_begin({"id": "demo_fb_selbar_anchor", "width": 520, "pad": 12, "bg": "surface", "border": 1, "radius": 10})
			view.secondary("批量操作栏锚点卡片（勾选上方复选框查看浮动条）")
			view.box_end()
			var acts = [
				{"icon": "download", "label": "下载"},
				{"icon": "tag", "label": "加标签"},
				{"icon": "trash", "label": "删除", "tone": "danger"},
			]
			var r = view.cui_call("selection_bar", ["demo_fb_selbar", 0, acts, {"item_count": 4, "count_format": "已选 %d 项"}])
			if int(r["action"]) != -1:
				_selbar_last = int(r["action"])
			view.gap(72)
			view.secondary("最近非空 action 码：" + str(_selbar_last) + "（0..2 动作下标，-2 已清除）；当前选中数：" + str(r["count"]))

		"checklist":
			var steps = [
				{"title": "创建第一个工作区", "description": "工作区用于组织你的团队、项目与权限。", "done": true},
				{"title": "邀请 2 位团队成员", "description": "通过邮箱邀请同事加入协作，实时同步编辑。", "action": "立即邀请", "done": false},
				{"title": "配置自动化集成", "description": "连接 GitHub 或 Slack 接收实时通知。", "action": "配置集成", "done": false},
			]
			view.box_begin({"width": 540})
			var r = view.cui_call("checklist", ["demo_fb_checklist", steps, {"title": "快速上手指南"}])
			view.box_end()
			view.gap(8)
			view.row_begin({"width": 540, "gap": 14, "align": "center"})
			if view.button("重置勾选状态###cl_reset", {"variant": "outline", "size": "sm"}):
				for i in range(3):
					view.clear_state("demo_fb_checklist:step:" + str(i))
			view.secondary("已完成 %d / 3 步，本帧动作步骤索引：%d（圆圈可点击翻转完成态）" % [int(r["done_count"]), int(r["action"])])
			view.row_end()

		"expandable_card":
			view.column_begin({"width": 560, "gap": 14})
			var b1 = view.cui_call("expandable_card_begin", ["智能告警规则", false, {"description": "配置触发阈值、通知渠道与静默时段", "icon": "bell", "badge": "推荐", "badge_tone": "accent", "state_key": "demo_fb_ec1"}])
			if b1:
				view.secondary("当前阈值：错误率 > 2% 持续 5 分钟时触发电话与邮件告警。")
				view.row_begin({"gap": 10})
				view.button("测试告警###ec_t1", {"size": "sm"})
				view.button("编辑规则###ec_t2", {"size": "sm", "variant": "outline"})
				view.row_end()
			view.cui_call("expandable_card_end", [])
			var b2 = view.cui_call("expandable_card_begin", ["存储与配额详情", true, {"description": "查看当前实例的磁盘用量与扩容计划", "icon": "dashboard", "state_key": "demo_fb_ec2"}])
			if b2:
				view.secondary("已使用 128 GB / 共 500 GB，剩余空间充足。下次账单周期自动续期。")
				view.progress(0.256, {"width": 500, "label": "磁盘用量", "show_value": true})
			view.cui_call("expandable_card_end", [])
			view.column_end()
			view.muted("点击卡片头部展开或收起；第二张初始 open=true，状态键可用 view.get_ui_state(\"demo_fb_ec1\") 查询。")

		"expandable_text":
			var long_txt = "CUI 是一个专为实时应用设计的 C 语言立即模式 UI 库，所有控件都在每帧的构建阶段声明，无需维护繁琐的控件树生命周期。它的布局引擎采用弹性伸缩与固有尺寸测量相结合的方式，支持行、列、网格与层叠容器，并内置弹簧物理动画、焦点管理、键盘导航与完整的无障碍语义树。无论你是在开发游戏编辑器、音频工作站、3D 工具链还是数据密集型桌面软件，CUI 都能以极小的运行时开销提供细腻流畅的交互体验。这一整段说明文字用于演示 expandable_text 在折叠两行时末行底部的柔和渐隐效果，以及点击 Show more 后平滑展开全文的过渡动画。"
			view.box_begin({"width": 560})
			var toggled = view.cui_call("expandable_text", ["demo_fb_et1", long_txt, {"lines": 2, "fade_to": "background"}])
			view.box_end()
			view.secondary("本帧是否点击切换链接：" + str(toggled))

		"result_card":
			view.row_begin({"width": 560, "gap": 20, "align": "start"})
			var c1 = view.cui_call("result_card", ["demo_fb_rc1", _get_demo_image(), "暮色山海生成图", {"caption": "Diffusion v4 · 320x240", "badge": "生成完成", "badge_tone": "success", "width": 260, "aspect": 1.15, "image_w": 320, "image_h": 240}])
			var c2 = view.cui_call("result_card", ["demo_fb_rc2", _get_demo_image(), "构图裁剪示例", {"caption": "aspect=1.35，1:1 原图居中裁切", "badge": "排队 12s", "badge_tone": "warning", "width": 240, "aspect": 1.35, "image_w": 320, "image_h": 240}])
			view.row_end()
			view.secondary("点击卡片返回 clicked：" + str(c1 or c2))

		"swipe_item":
			view.muted("用鼠标在行内容上按住向左或向右拖动，松手触发动作（长滑直接触发首个动作）：")
			view.box_begin({"width": 560, "pad": 8, "gap": 8, "bg": "surface", "border": 1, "radius": 12})
			var left_acts = [{"icon": "check", "label": "完成", "tone": "success"}]
			var right_acts = [{"icon": "bell", "label": "稍后提醒", "tone": "warning"}, {"icon": "trash", "label": "删除", "tone": "danger"}]
			for i in range(3):
				view.cui_call("swipe_item_begin", ["demo_fb_swipe_" + str(i), left_acts, right_acts])
				view.cui_call("icon", ["mail", 20, "muted"])
				view.column_begin({"gap": 2})
				view.label("产品设计评审纪要 第 " + str(i + 1) + " 期")
				view.muted("今天 14:00 · 项目协作群")
				view.column_end()
				var act = int(view.cui_call("swipe_item_end", []))
				if act != -1:
					_swipe_last = act
			view.box_end()
			view.secondary("最近一次触发的动作码：" + str(_swipe_last) + "（-1 未触发；0 左侧完成；100=右侧提醒，101=右侧删除）")

		"toc":
			view.row_begin({"width": 580, "gap": 20, "align": "start"})
			view.scroll_begin({"id": "demo_fb_toc_scroll", "width": 380, "height": 260, "pad": 6, "gap": 6})
			var sections = [
				["intro", "快速开始", "安装扩展后在项目中创建 CuiView 节点，即可在帧回调里使用立即模式 API 声明界面。所有组件都围绕轻量上下文指针构建，无需手动 new 控件对象。"],
				["layout", "布局系统", "行、列、网格与层叠盒模型支持固定像素、自适应 fit 与剩余填充 grow。配合弹性盒伸缩比例可以实现响应式桌面面板与工具栏。"],
				["theme", "主题与色彩", "内置明暗两套主题与强调色板，支持通过 token 名引用颜色。修改主题后所有控件自动平滑过渡背景、边框与文字颜色。"],
				["input", "输入与焦点", "键盘 Tab 导航、鼠标捕获、文本输入法（IME）候选框定位均已内建。焦点环仅在键盘导航时显示，保持鼠标点击界面干净。"],
				["anim", "动画系统", "弹簧动画与补间曲线内置于核心，控件尺寸折叠、圆环进度和数字滚动都共享统一的时间步长与 reduced motion 无障碍降级。"],
			]
			for s in sections:
				view.cui_call("toc_anchor", [s[0]])
				view.heading(s[1], 3)
				view.text(s[2] + s[2].substr(0, 20), {"width": 350, "size": 13})
			view.scroll_end()
			var toc_items = [
				{"title": "快速开始", "anchor": "intro", "level": 0},
				{"title": "布局系统", "anchor": "layout", "level": 0},
				{"title": "弹性尺寸", "anchor": "layout", "level": 1},
				{"title": "主题与色彩", "anchor": "theme", "level": 0},
				{"title": "输入与焦点", "anchor": "input", "level": 0},
				{"title": "动画系统", "anchor": "anim", "level": 0},
			]
			var active = int(view.cui_call("toc", ["demo_fb_toc_scroll", toc_items]))
			view.column_begin({"width": 130, "gap": 8})
			view.secondary("当前激活\n下标：" + str(active))
			view.muted("滚动左侧或点击右侧目录试试")
			view.column_end()
			view.row_end()

		"user_menu":
			view.row_begin({"width": 560, "gap": 30, "align": "start"})
			view.box_begin({"width": 270})
			var opened = view.cui_call("user_menu_begin", ["林小满", {"detail": "xiaoman@example.com", "status": "online", "placement": "bottom", "width": 248}])
			if opened:
				view.button("个人资料###um_p1", {"variant": "ghost", "icon": "user", "width": "fill"})
				view.button("偏好设置###um_p2", {"variant": "ghost", "icon": "settings", "width": "fill"})
				view.separator()
				view.button("退出登录###um_p3", {"variant": "ghost", "icon": "log_out", "width": "fill"})
			view.cui_call("user_menu_end", [])
			view.box_end()
			var opened2 = view.cui_call("user_menu_begin", ["Admin", {"compact": true, "placement": "bottom_end", "width": 220}])
			if opened2:
				view.button("切换账号###um_c1", {"variant": "ghost", "width": "fill"})
				view.button("退出###um_c2", {"variant": "ghost", "width": "fill"})
			view.cui_call("user_menu_end", [])
			view.column_begin({"width": 200, "gap": 6})
			view.secondary("左侧：完整姓名触发器\n右侧：compact 纯头像")
			view.muted("点击头像或姓名行弹出菜单（菜单展开时才压入 begin/end 作用域）")
			view.column_end()
			view.row_end()

		"theme_switcher":
			view.column_begin({"width": 600, "gap": 14, "align": "start"})
			view.row_begin({"width": "fill", "gap": 18, "align": "center"})
			var def1 = 1 if view.is_dark_mode() else 0
			var r1 = view.cui_call("theme_switcher", [def1, true, "theme_switcher:mode_a"])
			view.column_begin({"gap": 2})
			view.secondary("含系统模式（3 段）当前 mode=" + str(r1["mode"]))
			view.muted("0=浅色  1=深色  2=跟随系统（系统深色当前为 " + str(DisplayServer.is_dark_mode()) + "）")
			view.column_end()
			view.row_end()
			view.row_begin({"width": "fill", "gap": 18, "align": "center"})
			var r2 = view.cui_call("theme_switcher", [def1, false, "theme_switcher:mode_b"])
			view.column_begin({"gap": 2})
			view.secondary("仅明暗（2 段）当前 mode=" + str(r2["mode"]))
			view.muted("不含显示器图标；点击立即切换当前 CuiView 主题")
			view.column_end()
			view.row_end()
			view.muted("当前视图解析后的 dark_mode = " + str(view.is_dark_mode()) + "。两个实例状态键与节点 ID 独立；非跟随系统模式下明暗主题随 CUI 全局主题同步。")
			view.column_end()

		"theme_toggle":
			view.row_begin({"width": 560, "gap": 18, "align": "center"})
			var clicked = view.cui_call("theme_toggle", [])
			view.heading("当前为" + ("深色" if view.is_dark_mode() else "浅色") + "主题", 3)
			view.row_end()
			view.secondary("点击太阳/月亮图标按钮会在明暗主题间做形变切换，本次点击返回：" + str(clicked))
