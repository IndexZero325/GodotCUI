extends RefCounted

func category_name() -> String:
	return "图表与可视化"

func items() -> Array:
	return [
		{"id": "line_chart", "cat": "图表与可视化", "title": "折线图 line_chart", "method": "line_chart", "brief": "多系列折线、面积填充与标注", "methods": ["line_chart"]},
		{"id": "bar_chart", "cat": "图表与可视化", "title": "柱状图 bar_chart", "method": "bar_chart", "brief": "分组与堆叠柱状对比", "methods": ["bar_chart"]},
		{"id": "donut_chart", "cat": "图表与可视化", "title": "环形图 donut_chart", "method": "donut_chart", "brief": "占比份额环形图与图例", "methods": ["donut_chart"]},
		{"id": "sparkline", "cat": "图表与可视化", "title": "迷你趋势线 sparkline", "method": "sparkline", "brief": "内联紧凑走势曲线", "methods": ["sparkline"]},
		{"id": "radar_chart", "cat": "图表与可视化", "title": "雷达图 radar_chart", "method": "radar_chart", "brief": "多维能力对比雷达多边形", "methods": ["radar_chart"]},
		{"id": "scatter_chart", "cat": "图表与可视化", "title": "散点与气泡图 scatter_chart", "method": "scatter_chart", "brief": "二维分布散点与气泡大小", "methods": ["scatter_chart"]},
		{"id": "candlestick", "cat": "图表与可视化", "title": "K线蜡烛图 candlestick", "method": "candlestick", "brief": "OHLC 蜡烛、成交量与均线叠加", "methods": ["candlestick"]},
		{"id": "dot_chart", "cat": "图表与可视化", "title": "点阵图 dot_chart", "method": "dot_chart", "brief": "圆点堆叠采样式分布图", "methods": ["dot_chart"]},
		{"id": "gauge", "cat": "图表与可视化", "title": "简易仪表 gauge", "method": "gauge", "brief": "轻量 0..1 弧形仪表", "methods": ["gauge"]},
		{"id": "radial_gauge", "cat": "图表与可视化", "title": "径向仪表盘 radial_gauge", "method": "radial_gauge", "brief": "多风格量程仪表与色带目标", "methods": ["radial_gauge"]},
		{"id": "activity_rings", "cat": "图表与可视化", "title": "活动圆环 activity_rings", "method": "activity_rings", "brief": "多环进度闭合与中心摘要", "methods": ["activity_rings"]},
		{"id": "heatmap", "cat": "图表与可视化", "title": "热力图 heatmap", "method": "heatmap", "brief": "矩阵网格五阶色阶热力", "methods": ["heatmap"]},
		{"id": "calendar_heatmap", "cat": "图表与可视化", "title": "日历热力图 calendar_heatmap", "method": "calendar_heatmap", "brief": "按周排列的每日活跃度方格", "methods": ["calendar_heatmap"]},
		{"id": "waffle", "cat": "图表与可视化", "title": "华夫饼图 waffle", "method": "waffle", "brief": "方格矩阵百分比构成", "methods": ["waffle"]},
		{"id": "funnel", "cat": "图表与可视化", "title": "漏斗图 funnel", "method": "funnel", "brief": "阶段转化漏斗与留存比例", "methods": ["funnel"]},
		{"id": "sankey", "cat": "图表与可视化", "title": "桑基图 sankey", "method": "sankey", "brief": "流量分流与节点去向", "methods": ["sankey"]},
		{"id": "bar_list", "cat": "图表与可视化", "title": "排行条列表 bar_list", "method": "bar_list", "brief": "横向数值排名与比例条", "methods": ["bar_list"]},
		{"id": "split_bar", "cat": "图表与可视化", "title": "分段比例条 split_bar", "method": "split_bar", "brief": "单条堆叠份额与图例", "methods": ["split_bar"]},
		{"id": "pattern_meter", "cat": "图表与可视化", "title": "点阵纹理计量 pattern_meter", "method": "pattern_meter", "brief": "点阵密度区分的容量占用条", "methods": ["pattern_meter"]},
		{"id": "flame_graph", "cat": "图表与可视化", "title": "火焰图 flame_graph", "method": "flame_graph", "brief": "调用栈耗时火焰及 span 工具", "methods": ["flame_graph", "flame_sort", "flame_span_rect"]},
		{"id": "curve_editor", "cat": "图表与可视化", "title": "曲线编辑器 curve_editor", "method": "curve_editor", "brief": "可拖拽关键帧与贝塞尔曲线", "methods": ["curve_editor", "curve_eval"]},
		{"id": "gradient_editor", "cat": "图表与可视化", "title": "渐变编辑器 gradient_editor", "method": "gradient_editor", "brief": "色标位置与颜色渐变编辑", "methods": ["gradient_editor", "gradient_eval"]},
		{"id": "timeline_editor", "cat": "图表与可视化", "title": "时间线编辑器 timeline_editor", "method": "timeline_editor", "brief": "多轨道关键帧、片段与播放头", "methods": ["timeline_editor"]},
		{"id": "time_histogram", "cat": "图表与可视化", "title": "时间直方图 time_histogram", "method": "time_histogram", "brief": "时间分桶柱状与区间框选", "methods": ["time_histogram"]},
		{"id": "uptime", "cat": "图表与可视化", "title": "服务可用率 uptime", "method": "uptime", "brief": "多服务逐日可用性状态条", "methods": ["uptime"]},
		{"id": "coverage", "cat": "图表与可视化", "title": "测试覆盖率 coverage", "method": "coverage", "brief": "代码行/分支/函数覆盖树表", "methods": ["coverage"]},
		{"id": "waterfall", "cat": "图表与可视化", "title": "网络瀑布图 waterfall", "method": "waterfall", "brief": "请求阶段耗时瀑布时间轴", "methods": ["waterfall"]},
		{"id": "waveform", "cat": "图表与可视化", "title": "音频波形 waveform", "method": "waveform", "brief": "峰值波形与可拖拽播放进度", "methods": ["waveform"]},
	]

func docs() -> Dictionary:
	return {
		"line_chart": {
			"intro": "折线图 line_chart 绘制一组或多组按索引（或 x_min..x_max 区间）排列的数值曲线，内置十字准星悬停提示、入场动画与图例。支持平滑曲线 smooth、线下面积 area、点阵渐隐填充 dither、多系列堆叠 stacked 以及垂直/水平/点标注 annotations。所有数值与字符串由封装层复制到帧内存，安全用于延迟绘制。",
			"code": "var r = cui_call(\"line_chart\", [\"lc1\", [\n    {\"name\": \"收入\", \"values\": [12, 18, 15, 24, 30]},\n    {\"name\": \"支出\", \"values\": [8, 11, 10, 14, 16], \"color\": \"#f97316\"}\n], {\"width\": 520, \"height\": 200, \"area\": true, \"smooth\": true, \"format\": \"%.0f\"}])",
			"opts": [
				["args[0] (id)", "图表唯一 id 字符串，相同 id 共享悬停与入场动画状态"],
				["args[1] (series)", "系列数组 Array：每项 Dictionary 含 name (String，可省)、values (数值数组)、color (可选颜色)"],
				["opts.width / opts.height", "宽度 cui_size（数值、\"fill\" 等）与高度点数（默认 220）"],
				["opts.labels / label_count", "x 轴标签字符串数组；label_count 自动取数组长度，0 表示按数据点索引"],
				["opts.area / smooth / stacked", "area 线下填充；smooth 曲线插值；stacked 多系列堆叠"],
				["opts.dither", "点阵抖动填充（隐含 area=true），沿曲线向下渐稀"],
				["opts.min / opts.max", "固定 y 轴范围；min == max 时自动取整范围"],
				["opts.format / no_grid / no_legend", "数值 printf 格式（默认 \"%.0f\"）；隐藏网格线；隐藏图例"],
				["opts.x_min / opts.x_max", "首末点的 x 坐标（double）；相等时标注 x 按点索引解释"],
				["opts.annotations", "标注数组：{kind: \"x\"/\"y\"/\"point\", x, y, label, detail, accent, color}，数量自动统计"],
				["返回值", "成功绘制返回 true（C 原函数返回 void）；未在构建帧调用返回 null"],
			],
		},
		"bar_chart": {
			"intro": "柱状图 bar_chart 与折线图共用 cui_chart_opts 和系列结构，将每个系列画成分组柱（默认）或堆叠柱（stacked=true）。支持平滑之外的面积无关参数，适合月度营收对比、分类计数与直方对比。hover 显示十字线及数值提示。",
			"code": "cui_call(\"bar_chart\", [\"bc1\", [\n    {\"name\": \"本季\", \"values\": [30, 45, 38, 60]},\n    {\"name\": \"上季\", \"values\": [24, 39, 35, 48]}\n], {\"width\": 520, \"height\": 200, \"labels\": [\"Q1\", \"Q2\", \"Q3\", \"Q4\"], \"format\": \"%.0f\"}])",
			"opts": [
				["args[0] (id)", "图表唯一 id 字符串"],
				["args[1] (series)", "系列数组 [{name, values, color?}]，多系列自动并排分组"],
				["opts.stacked", "为 true 时多系列堆叠在同一柱内"],
				["opts.labels / width / height", "x 轴标签数组、宽度 cui_size 与高度点数"],
				["opts.min / max / format", "y 轴固定范围与数值格式"],
				["opts.no_grid / no_legend", "隐藏网格或图例"],
				["opts.annotations / x_min / x_max", "与 line_chart 相同的标注数组与首末点 x 坐标"],
				["返回值", "成功绘制返回 true"],
			],
		},
		"donut_chart": {
			"intro": "环形图 donut_chart 用一组正数份额画成圆环分段，右侧（空间不足时下方）自动绘制名称、百分比与份额小条图例。format 含 % 时中心显示最大（或悬停分段）的百分比，否则显示总值。悬停分段会加粗高亮。",
			"code": "cui_call(\"donut_chart\", [\"dc1\", [42, 28, 18, 12], [\"研发\", \"市场\", \"运营\", \"其他\"], {\"width\": 520, \"height\": 180, \"format\": \"%.0f%%\"}])",
			"opts": [
				["args[0] (id)", "图表唯一 id 字符串"],
				["args[1] (values)", "非负数值数组 Array 或 PackedFloat32Array；分段数 count 取数组长度"],
				["args[2] (labels)", "标签字符串数组（与 values 等长）；传 null 则隐藏图例"],
				["opts.format", "中心数值格式，如 \"%.0f\" 或 \"%.0f%%\"（含 %% 时显示分段占比）"],
				["opts.height / opts.width", "圆环直径高度（默认 180）与整体宽度 cui_size"],
				["opts.no_legend", "为 true 时不绘制图例"],
				["返回值", "成功绘制返回 true"],
			],
		},
		"sparkline": {
			"intro": "迷你趋势线 sparkline 是不带坐标轴、图例和背景盒子的超紧凑内联曲线，常用于指标卡片、表格单元格或 KPI 数值下方展示近期走势。参数不含 id（CUI 内部用自动 id），颜色未指定时使用主题 series_1。",
			"code": "cui_call(\"sparkline\", [[3.2, 3.8, 3.5, 4.4, 5.1, 4.9, 6.0], 160, 36, \"#22c55e\"])",
			"opts": [
				["args[0] (values)", "数值数组 Array 或 PackedFloat32Array（count 自动取长度）"],
				["args[1] (width)", "宽度 cui_size：数值点数、\"fill\" 等（默认 120）"],
				["args[2] (height)", "高度点数（默认 32，<=0 按 32 处理）"],
				["args[3] (color)", "曲线颜色：Color、token 名、\"#rrggbb\" 或 [r,g,b,a]；默认主题 series_1"],
				["返回值", "成功绘制返回 true"],
			],
		},
		"radar_chart": {
			"intro": "雷达图 radar_chart 在多个径向轴上比较一组或多组数值，适合能力评估、产品六维对比与偏好画像。系列最后一个通常是当前方案，会被重点强调；悬停某轴会显示该轴最近系列的数值提示片。",
			"code": "var clicked = cui_call(\"radar_chart\", [\"rc1\", [\n    {\"name\": \"方案A\", \"values\": [82, 90, 76, 88, 70]},\n    {\"name\": \"方案B\", \"values\": [70, 78, 88, 72, 84]}\n], [\"速度\", \"画质\", \"续航\", \"散热\", \"价格\"], {\"size\": 220, \"max\": 100, \"format\": \"%.0f\"}])",
			"opts": [
				["args[0] (id)", "图表唯一 id 字符串"],
				["args[1] (series)", "系列数组 [{name, values, color?}]，每个 values 长度建议等于轴数"],
				["args[2] (axes)", "各轴名称字符串数组（axis_count 自动取长度）"],
				["opts.size / max", "雷达外圈目标直径（默认 260，会随容器宽度收缩）与外圈最大值（0 自动取整）"],
				["opts.format / no_legend", "数值格式与是否隐藏图例"],
				["返回值", "int：本帧点击的轴索引（0..axis_count-1），未点击为 -1"],
			],
		},
		"scatter_chart": {
			"intro": "散点图 scatter_chart 在二维平面绘制数据点分布；系列提供 sizes 数组时变为气泡图，气泡半径按最大 size 归一缩放。两个及以上系列显示图例，悬停数据点显示 x、y 及气泡大小详情。",
			"code": "var clicked = cui_call(\"scatter_chart\", [\"sc1\", [\n    {\"name\": \"产品甲\", \"points\": [[10, 20], [25, 38], [40, 31], [55, 62]], \"sizes\": [10, 22, 16, 30]},\n    {\"name\": \"产品乙\", \"points\": [[15, 30], [30, 24], [48, 50]], \"color\": \"#ec4899\"}\n], {\"width\": 520, \"height\": 240, \"x_label\": \"价格\", \"y_label\": \"满意度\"}])",
			"opts": [
				["args[0] (id)", "图表唯一 id 字符串"],
				["args[1] (series)", "系列数组：{name, points: 二维点数组 (Vector2 / [x,y] / {x,y}), sizes?: 数值数组, color?}；points 数量作为该系列 count"],
				["opts.width / height", "画布宽度 cui_size 与高度（默认 280）"],
				["opts.x_label / y_label", "x 轴下方标题与 y 轴上方标题，同时用于 tooltip 字段名"],
				["opts.x_format / y_format", "坐标数值 printf 格式"],
				["opts.no_legend", "多系列时设为 true 可隐藏图例"],
				["返回值", "int：被点击数据点在全部系列点顺序展开后的下标 flat（即前面系列点数之和 + 系列内索引），未点击为 -1"],
			],
		},
		"candlestick": {
			"intro": "K线蜡烛图 candlestick 绘制金融 OHLC 蜡烛与底部成交量柱，支持滚轮缩放、拖拽平移、键盘十字光标移动，以及最多 4 条叠加折线（如均线 MA5/MA20）。可通过 overlays 叠加趋势线，通过 ohlc=true 切换为美式 OHLC 竖线。",
			"code": "var idx = cui_call(\"candlestick\", [\"cs1\", [\n    {\"open\": 100, \"high\": 106, \"low\": 98, \"close\": 104, \"volume\": 1200},\n    {\"open\": 104, \"high\": 109, \"low\": 102, \"close\": 103, \"volume\": 1500},\n    {\"open\": 103, \"high\": 112, \"low\": 102, \"close\": 110, \"volume\": 2100}\n], {\"width\": 520, \"height\": 240, \"labels\": [\"周一\", \"周二\", \"周三\"], \"overlays\": [{\"name\": \"MA2\", \"values\": [100, 103, 106]}]})",
			"opts": [
				["args[0] (id)", "图表唯一 id 字符串"],
				["args[1] (candles)", "蜡烛数组 Dictionary：{open, high, low, close, volume?}，volume 为 0 不画量柱"],
				["opts.width / height", "宽度 cui_size 与高度点数（默认 320）"],
				["opts.labels", "每根蜡烛对应的日期/时间标签字符串数组，用于时间轴和 tooltip"],
				["opts.format / ohlc / no_volume", "价格格式（默认 \"%.2f\"）；OHLC 棒线模式；隐藏成交量柱"],
				["opts.overlays", "叠加折线系列数组 [{name, values, color?}]，最多 4 条，每条一值对应一根蜡烛"],
				["opts.up / down", "上涨与下跌颜色（默认主题 success 与 danger）"],
				["返回值", "int：十字光标（指针或方向键）所在蜡烛索引，无则 -1"],
			],
		},
		"dot_chart": {
			"intro": "点阵图 dot_chart 把每个采样的数值画成垂直堆叠的圆点，形成类似点阵直方/声级的视觉密度，适合负载采样、信号强度与生物信息序列。支持小时时间轴 x_units=\"hours\"、自定义点距 pitch、注释线与悬停数值读数。",
			"code": "var r = cui_call(\"dot_chart\", [\"dot1\", [\n    {\"name\": \"A通道\", \"values\": [2, 5, 8, 4, 10, 7, 3, 6], \"accent\": true},\n    {\"name\": \"B通道\", \"values\": [1, 2, 3, 5, 4, 3, 2, 2]}\n], null, {\"width\": 520, \"height\": 190, \"unit\": \"MS\", \"pitch\": 8}])",
			"opts": [
				["args[0] (id)", "图表唯一 id 字符串"],
				["args[1] (series)", "点阵系列数组 [{name?, values: 数值数组, accent?: bool}]（最多 16 个系列，负值按 0 计）"],
				["args[2] (count)", "每个系列的采样数；传 null 或省略时自动取各系列 values 的最大长度"],
				["opts.width / height", "宽度 cui_size 与绘图区高度（默认 200）"],
				["opts.x_min / x_max / x_units / x_step", "首尾采样 x 值（相等则 0..count-1）、\"number\"/\"hours\" 单位、标签间距（0 自动）"],
				["opts.min / max / format / unit", "数值范围（min==max 自动）与读数格式、单位后缀"],
				["opts.pitch", "圆点中心间距点数（默认 6，钳制 3..40）"],
				["opts.no_grid / no_axis / no_readout", "隐藏背景暗点网格 / x 标签 / 指针处数值读数"],
				["opts.annotations", "同 line_chart 的标注数组"],
				["返回值", "Dictionary：{hovered (悬停采样索引或 -1), x (采样 x 坐标), value (堆叠总值), clicked (本帧点击或 Enter 激活)}"],
			],
		},
		"gauge": {
			"intro": "简易仪表 gauge 是 CUI 最轻量的 0..1 弧形仪表：圆角粗弧轨道 + 数值弧线 + 下方标签。数值超过 0.75 自动变为警告黄、超过 0.9 变为危险红，自带平滑补间动画。注意内部 id 由 label 生成，同一容器放多个仪表需让 label 不同（或用 \"显示名###唯一id\"）。",
			"code": "cui_call(\"gauge\", [\"CPU 占用###demo_cpu\", 0.68, 130])\ncui_call(\"gauge\", [\"内存压力###demo_mem\", 0.92, 130])",
			"opts": [
				["args[0] (label)", "仪表下方显示文字，同时作为内部 id（同父容器内避免重复）"],
				["args[1] (value)", "0..1 比例值（超出自动钳制），驱动动画与颜色分档"],
				["args[2] (size)", "仪表外接正方形边长点数（默认 140，<=0 时取 140）"],
				["返回值", "成功绘制返回 true"],
			],
		},
		"radial_gauge": {
			"intro": "径向仪表盘 radial_gauge 支持四种视觉样式：自动 auto（有 bands 用分段 segments，否则 arc 圆弧）、arc 圆头圆弧、segments 分段指示灯、ring 顶部起转的细圆环。可设置分段色带 bands、目标刻度 target、端点数值标签与下方详情文字。",
			"code": "cui_call(\"radial_gauge\", [\"rg1\", 72, 0, 100, {\n    \"label\": \"负载\", \"unit\": \"%\", \"size\": 200, \"style\": \"arc\",\n    \"bands\": [{\"to\": 60, \"tone\": \"success\"}, {\"to\": 85, \"tone\": \"warning\"}, {\"to\": 100, \"tone\": \"danger\"}],\n    \"show_target\": true, \"target\": 80, \"detail\": \"今日峰值 89%\"\n}])",
			"opts": [
				["args[0] (id)", "仪表唯一 id 字符串"],
				["args[1] (value)", "当前数值（在 min..max 之间）"],
				["args[2] / args[3] (min, max)", "量程最小值与最大值"],
				["opts.label / unit / detail", "数值下方标签、数值后单位后缀、底部次级说明文字"],
				["opts.format / size / sweep", "数值格式（默认大数缩写如 1.8k）、宽度点数（默认 200）与弧 sweep 角度（默认 270）"],
				["opts.bands", "色带数组 [{to: 上界, tone: \"success\"/\"warning\"/\"danger\" 等, name?: 分段名}]，最多 16 个"],
				["opts.style", "\"auto\" / \"arc\" / \"segments\" / \"ring\"（也可传整数 0..3）"],
				["opts.ticks / target / show_target / color", "ticks=-1 隐藏两端刻度；target 与 show_target 画目标标记；color 自定义弧线色"],
				["返回值", "成功绘制返回 true"],
			],
		},
		"activity_rings": {
			"intro": "活动圆环 activity_rings 借鉴运动健康圆环，用同心多层圆环展示最多 8 项指标的完成度（value=1 为一整圈，最多支持到 4 倍圈数叠绕）。支持中心大字 center、说明 caption 和旁边的名称百分比图例，带弹性入场动画与悬停 tooltip。",
			"code": "var clicked = cui_call(\"activity_rings\", [\"ar1\", [\n    {\"label\": \"运动\", \"value\": 0.86, \"color\": \"#ef4444\"},\n    {\"label\": \"锻炼\", \"value\": 0.64, \"color\": \"#22c55e\"},\n    {\"label\": \"站立\", \"value\": 0.45, \"color\": \"#3b82f6\"}\n], {\"size\": 170, \"center\": \"65%\", \"caption\": \"今日目标\", \"legend\": true}])",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (rings)", "圆环数组 [{label, value (1=满圈), color?}]，最多取前 8 个"],
				["opts.size / thickness", "外圆直径点数（默认 150）与每环厚度（默认 size/10 且至少 8）"],
				["opts.center / caption", "中心大字与下方小字（caption 仅在 center 非空且空间足够时显示）"],
				["opts.legend", "为 true 时在圆环旁显示名称与百分比图例"],
				["返回值", "int：本帧点击的圆环索引（点击图例行也计入），未点击为 -1"],
			],
		},
		"heatmap": {
			"intro": "热力图 heatmap 将 rows × cols 的矩阵数值映射为五档离散步进色阶（从空白底色混向目标色），每个格子是独立圆角方块。适合展示星期×小时活跃矩阵、相关性矩阵或机房负载。行标签在左、列标签在下，重叠列标签自动省略。",
			"code": "var idx = cui_call(\"heatmap\", [\"hm1\", [\n    1, 3, 5, 2,\n    4, 8, 9, 6,\n    2, 6, 10, 7\n], 3, 4, {\"row_labels\": [\"周一\", \"周二\", \"周三\"], \"col_labels\": [\"早\", \"午\", \"晚\", \"夜\"], \"cell\": 34}])",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (values)", "按行优先展开的数值数组（长度至少 rows*cols；不足时封装层自动补 0 防越界）"],
				["args[2] / args[3] (rows, cols)", "矩阵行数与列数（非负整数）"],
				["opts.row_labels / col_labels", "行标签与列标签字符串数组"],
				["opts.cell", "格子边长点数（默认按宽度自适应）"],
				["opts.min / max", "数值映射范围（max<=min 时自动统计全矩阵最小最大值）"],
				["opts.color / format / width", "最高阶目标颜色（默认 accent）、数值格式与整体宽度"],
				["返回值", "int：本帧点击的格子下标（row * cols + col），未点击为 -1"],
			],
		},
		"calendar_heatmap": {
			"intro": "日历热力图 calendar_heatmap 按 GitHub 贡献日历样式，从 start 日期起把每日数值画进 7 行（周一到周日）的周列网格中，颜色深浅按最大值分为五阶。适合代码提交、运动打卡与学习活跃度。",
			"code": "var idx = cui_call(\"calendar_heatmap\", [\"chm1\", \"2025-01-01\", [0, 2, 1, 5, 3, 0, 4, 2, 7, 1, 3, 6], {\"cell\": 12, \"unit\": \"次\"}])",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (start_date)", "起始日期：Dictionary {year, month, day}、数组 [y, m, d] 或字符串 \"YYYY-MM-DD\"；无效时取今天"],
				["args[2] (values)", "从 start 起每日数值数组"],
				["opts.days", "可选最多绘制天数（默认 values 长度，超出 values 长度时截断到安全长度）"],
				["opts.cell / color / format / unit", "方格边长（默认 11）、色阶顶端色、悬停 tooltip 数值格式与单位"],
				["返回值", "int：本帧点击的天序号（相对 start 的第几天，0 起），未点击为 -1"],
			],
		},
		"waffle": {
			"intro": "华夫饼图 waffle 用一个 columns × rows 的小方块矩阵（默认 10×10 共 100 格）表示整体构成，按最大余数法分配各方格归属，右侧配名称与份额图例。比饼图更适合离散百分比与可读性强的报表。",
			"code": "var idx = cui_call(\"waffle\", [\"wf1\", [\n    {\"label\": \"已完成\", \"value\": 58, \"color\": \"#22c55e\"},\n    {\"label\": \"进行中\", \"value\": 27, \"color\": \"#3b82f6\"},\n    {\"label\": \"未开始\", \"value\": 15, \"color\": \"#a1a1aa\"}\n], {\"columns\": 10, \"rows\": 10, \"cell\": 18})",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (items)", "分类数组 [{label, value, color?}]，颜色省略时自动用系列色板"],
				["opts.cell", "每格边长点数（默认 18）"],
				["opts.columns / rows", "方格列数与行数（各最多 60，默认 10×10）"],
				["opts.format", "tooltip 数值格式"],
				["返回值", "int：本帧点击的分类索引（悬停方格所属分类或图例行），未点击为 -1"],
			],
		},
		"funnel": {
			"intro": "漏斗图 funnel 从上到下按阶段绘制逐渐收窄的水平横条，左侧标注阶段名称，悬停提示当前数量、相对首阶段比例和相对上一阶段转化率。适合用户注册转化、销售线索漏斗与流程通过率分析。",
			"code": "var idx = cui_call(\"funnel\", [\"fn1\", [\n    {\"label\": \"访问落地页\", \"value\": 10000},\n    {\"label\": \"注册账号\", \"value\": 4200},\n    {\"label\": \"完成引导\", \"value\": 2600},\n    {\"label\": \"付费订阅\", \"value\": 980}\n], {\"width\": 520, \"format\": \"%.0f\"})",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (stages)", "阶段数组 [{label, value, color?}]，按数组顺序自上而下绘制"],
				["opts.width / height", "宽度 cui_size 与高度（0 时自动按阶段数计算）"],
				["opts.format / color", "数值格式与漏斗主色（默认主题 accent）"],
				["返回值", "int：本帧点击的阶段索引，未点击为 -1"],
			],
		},
		"sankey": {
			"intro": "桑基图 sankey 展示多节点之间的流量分配：左侧源节点流出，经中间节点汇聚或分流到右侧结果节点，流带粗细与 value 成正比。非正流量或越界索引的链接自动过滤。点击链接返回 node_count + 输入链接下标，便于区分节点与边。",
			"code": "var hit = cui_call(\"sankey\", [\"sk1\",\n    [\"搜索\", \"直接访问\", \"自然流量\", \"付费\", \"流失\"],\n    [\n        {\"from\": 0, \"to\": 2, \"value\": 60}, {\"from\": 1, \"to\": 2, \"value\": 40},\n        {\"from\": 0, \"to\": 4, \"value\": 20}, {\"from\": 2, \"to\": 3, \"value\": 70}\n], {\"width\": 540, \"height\": 260, \"format\": \"%.0f\"})",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (nodes)", "节点名称字符串数组（node_count 自动取长度）"],
				["args[2] (links)", "流链接数组 [{from: 源索引, to: 目标索引, value: 流量}]（link_count 自动取长度）"],
				["opts.width / height", "宽度 cui_size 与高度（默认 300）"],
				["opts.format / node_width", "数值格式与节点竖条宽度（默认 6）"],
				["opts.node_colors", "每节点颜色数组；null 或空色项回退到调色板/中性灰"],
				["返回值", "int：点击节点返回节点下标；点击流带返回 node_count + 原始 links 下标；未点击为 -1"],
			],
		},
		"bar_list": {
			"intro": "排行条列表 bar_list 将一组带名称和数值的条目渲染为横向比例条行，默认按数值从大到小排序（keep_order=true 保持输入顺序），适合热门页面排行、关键词来源或库存排名。条形带数值格式化与悬停动画。",
			"code": "var idx = cui_call(\"bar_list\", [\"bl1\", [\n    {\"label\": \"/dashboard\", \"value\": 4820},\n    {\"label\": \"/pricing\", \"value\": 3150},\n    {\"label\": \"/docs\", \"value\": 2740}\n], {\"width\": 520, \"max_rows\": 5, \"format\": \"%.0f\"})",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (items)", "条目数组 [{label, value, color?}]"],
				["opts.width / format", "宽度 cui_size（默认填充）与数值格式"],
				["opts.max_rows", "只显示前 N 行（0 显示全部）"],
				["opts.keep_order", "true 保持输入顺序；false（默认）按值从大到小排序"],
				["opts.color", "统一条形颜色（优先级高于 item.color）"],
				["返回值", "int：被点击行在原始输入数组中的索引（排序后仍返回原始下标），未点击为 -1"],
			],
		},
		"split_bar": {
			"intro": "分段比例条 split_bar 用一条紧凑的圆角水平堆叠条展示多类份额，下方附自适应换行的图例（含数值与百分比）。适合磁盘分区占比、预算分配与单卡片顶部摘要条。",
			"code": "var idx = cui_call(\"split_bar\", [\"sb1\", [\n    {\"label\": \"代码\", \"value\": 45, \"color\": \"#6366f1\"},\n    {\"label\": \"资源\", \"value\": 35, \"color\": \"#14b8a6\"},\n    {\"label\": \"文档\", \"value\": 20, \"color\": \"#f59e0b\"}\n], {\"width\": 520, \"height\": 14})",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (items)", "分段数组 [{label, value, color?}]"],
				["opts.width / height / format", "宽度 cui_size、条高度点数（默认 10）与数值格式"],
				["opts.no_legend", "为 true 时隐藏下方图例"],
				["返回值", "int：本帧点击的分段（条形或图例）索引，未点击为 -1"],
			],
		},
		"pattern_meter": {
			"intro": "点阵纹理计量 pattern_meter 把一条计量带切成 2pt 圆点网格，各部分以不同点阵密度（density 0..1）填充区分，特别适合打印、黑白阅读或灰度仪表盘。支持总容量 total（超出各部分之和时显示剩余 Free 空间）与悬停图例联动。",
			"code": "var shown = cui_call(\"pattern_meter\", [\"pm1\", [\n    {\"name\": \"文档\", \"value\": 42, \"color\": \"#6366f1\", \"density\": 1.0},\n    {\"name\": \"图片\", \"value\": 28, \"color\": \"#14b8a6\", \"density\": 0.6},\n    {\"name\": \"缓存\", \"value\": 15, \"color\": \"#f59e0b\", \"density\": 0.3}\n], {\"label\": \"存储空间\", \"unit\": \"GB\", \"total\": 128})",
			"opts": [
				["args[0] (id)", "组件唯一 id 字符串"],
				["args[1] (parts)", "部分数组 [{name, value, color?, density?}]（最多 32 部分；density=0 时自动取默认密度序列）"],
				["opts.total", "整根条代表的总量；0 表示各部分之和（无空闲段）"],
				["opts.label / unit / format", "顶部标题、数值单位后缀与数值 printf 格式（默认 \"%g\"）"],
				["opts.free_label", "剩余空间在图例中的名称（默认 \"Free\"，传空字符串省略该图例）"],
				["opts.grayscale / no_legend", "灰度前景色仅靠密度区分 / 隐藏图例"],
				["opts.height / width", "条高度点数（默认 18）与宽度 cui_size（默认填充）"],
				["返回值", "int：当前高亮的部分索引（悬停部分优先，其次键盘选中部分），无则 -1"],
			],
		},
		"flame_graph": {
			"intro": "火焰图 flame_graph 以深度 depth 分行、start..end 为时间宽度绘制性能剖析火焰图，支持滚轮缩放、拖拽平移、点击选中与双击放大到 span。spans 需按深度和起点排序（可先调 flame_sort）。视口与选中状态按 id 持久保存。flame_span_rect 查询指定 span 上一帧绘制的屏幕矩形，flame_sort 返回排序后的新数组。",
			"code": "var spans = cui_call(\"flame_sort\", [[\n    {\"name\": \"render\", \"start\": 0.3, \"end\": 0.9, \"depth\": 1},\n    {\"name\": \"main\", \"start\": 0.0, \"end\": 1.0, \"depth\": 0},\n    {\"name\": \"layout\", \"start\": 0.32, \"end\": 0.65, \"depth\": 2}\n]])\nvar r = cui_call(\"flame_graph\", [\"fg1\", spans, {\"width\": 540, \"height\": 200}])\nvar rect = cui_call(\"flame_span_rect\", [r[\"flame_id\"], spans[0]])",
			"opts": [
				["args[0] (id)", "火焰图唯一 id 字符串"],
				["args[1] (spans)", "span 数组：{name, start, end (秒), depth (0 顶行起), color_key? (uint32 哈希键)}；建议先经 flame_sort 排序"],
				["opts.width / height / row_height", "宽度 cui_size、高度（0 自适应行数，上限 360）与每行高度（默认 20）"],
				["opts.min_range / clock_epoch / utc", "最深缩放时间跨度（默认 1e-8 秒）、Unix 时钟纪元（非 0 时刻度显示本地时钟）与 utc 开关"],
				["opts.colors", "自定义 span 颜色数组（color_count 自动取长度），未设置用主题六色"],
				["opts.view / opts.selected", "初始视口 {start, end, scroll} 与初始选中下标；之后状态自动持久于 id+':flame_view' 与 '<id>:selected'"],
				["flame_sort(spans)", "纯工具：按 depth、start（同起点更长者在前）排序，返回新 Dictionary 数组，不改变传入数组"],
				["flame_span_rect(flame, span)", "返回 span 最新一帧绘制位置 Rect2 字典 {x,y,w,h}（屏幕外为零）；flame 可传 flame_graph 返回的 flame_id 整数或 id 字符串，也可只传 1 个 span 字典自动取 last_id"],
				["flame_graph 返回值", "Dictionary：{selection_changed, view_changed, hovered, zoomed, has_hover_time, hover_time, selected, flame_id, view: {start, end, scroll}}"],
			],
		},
		"curve_editor": {
			"intro": "曲线编辑器 curve_editor 提供完整可交互的动画曲线编辑面板：双击绘图区添加关键帧，拖动关键帧或切线手柄调整形状，选中关键帧后下方属性栏可改数值/模式（smooth 自动切线、free 自由手柄、linear 线性、step 阶梯），支持方向键微调和 Delete 删除。关键帧数组按 id 持久保存在扩展中，跨帧不丢失修改；返回值实时带回 keys 与 count。",
			"code": "var r = cui_call(\"curve_editor\", [\"ce1\", [\n    {\"x\": 0.0, \"y\": 0.1}, {\"x\": 0.3, \"y\": 0.8},\n    {\"x\": 0.7, \"y\": 0.25}, {\"x\": 1.0, \"y\": 0.9}\n], {\"width\": 540, \"height\": 200, \"x_label\": \"时间\", \"y_label\": \"权重\"})\nvar y_mid = cui_call(\"curve_eval\", [r[\"keys\"], 0.5])",
			"opts": [
				["args[0] (id)", "编辑器唯一 id；关键帧模型存于扩展 ext_structs，停止/重置时自动释放"],
				["args[1] (keys)", "初始关键帧数组：{x, y, in_dx?, in_dy?, out_dx?, out_dy?, mode? (\"smooth\"/\"free\"/\"linear\"/\"step\" 或 0..3)}；首次创建或 opts.sync=true 时载入"],
				["opts.x_min / x_max / y_min / y_max", "曲线显示范围；成对都为 0 时默认 0..1"],
				["opts.width / height", "宽度 cui_size（默认 fill）与绘图区高度（默认 220）"],
				["opts.x_format / y_format / x_label / y_label", "标签格式与读数名称（默认 X、Y）"],
				["opts.selected / snap / show_playhead / playhead", "初始选中关键帧下标（持久于 '<id>:selected'）；拖动吸附网格；绘制 x=playhead 游标线"],
				["opts.capacity / opts.sync", "关键帧最大容量（默认 max(64, 初始关键帧数)）；sync=true 强制用传入数组重置模型"],
				["curve_eval(keys, x) 参数与返回", "纯计算：按 x 升序的关键帧数组 + 求值位置 x，返回曲线在该点的精确 float 值（与编辑器绘制的曲线一致）"],
				["curve_editor 返回值", "Dictionary：{changed, added, removed, selected, hovered, hover_x, hover_y, count, keys: 当前最新关键帧数组（mode 字段为整数枚举）}"],
			],
		},
		"gradient_editor": {
			"intro": "渐变编辑器 gradient_editor 展示一条色标渐变带与下方色标列表/颜色选择器，可拖动色标调整 pos（0..1），双击渐变带或添加按钮新增色标，将色标拖离色带删除，点击色标后用内置取色器/十六进制输入修改颜色。色标模型按 id 持久保存，返回值实时带回最新色标数组。",
			"code": "var r = cui_call(\"gradient_editor\", [\"ge1\", [\n    {\"pos\": 0.0, \"color\": \"#3b82f6\"},\n    {\"pos\": 0.5, \"color\": \"#a855f7\"},\n    {\"pos\": 1.0, \"color\": \"#f43f5e\"}\n], {\"width\": 540, \"height\": 30})\nvar c_mid = cui_call(\"gradient_eval\", [r[\"stops\"], 0.25])",
			"opts": [
				["args[0] (id)", "编辑器唯一 id"],
				["args[1] (stops)", "初始色标数组 [{pos: 0..1, color: Color/\"#hex\"/token/[r,g,b,a]}]；首次创建或 opts.sync=true 时载入"],
				["opts.width / height", "宽度 cui_size（默认 fill）与色带高度（默认 28）"],
				["opts.selected", "初始选中色标下标，持久于 '<id>:selected'"],
				["opts.capacity / opts.sync", "最大色标容量（默认 16）与是否从传入数组重置模型"],
				["gradient_eval(stops, t) 参数与返回", "纯计算：传入色标数组（不必有序，支持 sRGB 逐通道含 alpha 插值）和 t，返回 Godot Color；超出首尾范围延续端点颜色"],
				["gradient_editor 返回值", "Dictionary：{changed, added, removed, selected, count, stops: [{pos, color: Color}]}"],
			],
		},
		"timeline_editor": {
			"intro": "时间线编辑器 timeline_editor 是面向动画/视频剪辑的多轨道时间线：左侧轨道列表（支持分组 depth、折叠、静音、锁定按钮），右侧关键帧曲线轨道与片段（clip）轨道，顶部标尺支持点击/拖拽移动播放头、框选播放区间、缩放平移视图，轨道内双击可添加关键帧。轨道数据与播放头按 id 持久保存于扩展模型。",
			"code": "var r = cui_call(\"timeline_editor\", [\"tle1\", [\n    {\"name\": \"亮度曲线\", \"keys\": [{\"x\": 0.5, \"y\": 0.3}, {\"x\": 2.5, \"y\": 0.9}, {\"x\": 5.0, \"y\": 0.4}]},\n    {\"name\": \"镜头片段\", \"clips\": [{\"start\": 0.2, \"end\": 2.4, \"name\": \"开场\"}, {\"start\": 2.8, \"end\": 5.6, \"name\": \"高潮\"}]}\n], {\"start\": 0, \"end\": 6, \"fps\": 30, \"ruler\": \"seconds\", \"width\": 540, \"height\": 210, \"toggles\": true})",
			"opts": [
				["args[0] (id)", "时间线唯一 id；轨道模型持久存于扩展 ext_structs"],
				["args[1] (tracks)", "轨道数组：{name, icon?, depth?, collapsed?, muted?, locked?, color?(1..6), keys?: [{x,y,mode?...}], clips?: [{start, end, offset?, name?, selected?}]}；轨道数量变化或 sync=true 时重建模型"],
				["opts.start / end / fps / ruler", "时间线总区间（全 0 默认 0..10 秒）、帧率（默认 30）与标尺样式 \"frames\"/\"seconds\"/\"timecode\""],
				["opts.time / in / out", "初始播放头秒数（持久）；当 opts 含 \"in\" 或 \"out\" 键时开启播放范围标记并持久保存两者"],
				["opts.view", "可选初始视图 {start, end, scroll}；随后缩放滚动自动持久"],
				["opts.width / height / row_height / track_width", "整体宽度（默认 fill）、高度（默认自适应轨道最多 360）、行高（默认 26）与轨道列表宽（默认 184）"],
				["opts.toggles / free_drag / sync", "显示轨道静音锁定按钮；拖动不按帧吸附；强制重建模型"],
				["opts.key_capacity / clip_capacity", "每轨道关键帧容量（默认 64）与片段槽容量（默认 32，≥初始片段数）"],
				["返回值", "Dictionary：含 changed, time_changed, scrubbing, play_toggled, selection_changed, view_changed, keys_moved, added_track, added_key, removed_keys, removed_clips, clip_track, clip, toggled, current_track, current_key, hovered_track, hovered_key，以及 time, in, out, view, tracks（最新 keys 与 clips 数据）"],
			],
		},
		"time_histogram": {
			"intro": "时间直方图 time_histogram 按等长时间桶绘制一个或多个系列的时间分布柱状图，支持多系列堆叠与鼠标横向拖拽框选时间范围（高亮所选桶，单击清除选择）。start/bucket_seconds 单位为秒（通常为 Unix 时间戳），标签默认显示本地时间，可设 utc=true。",
			"code": "var r = cui_call(\"time_histogram\", [\"th1\", 1735689600.0, 3600.0, 12, [\n    {\"name\": \"成功请求\", \"counts\": [4, 8, 12, 9, 15, 22, 18, 11, 7, 5, 3, 2], \"tone\": \"success\"},\n    {\"name\": \"失败请求\", \"counts\": [1, 0, 2, 1, 3, 4, 1, 0, 2, 1, 0, 0], \"tone\": \"danger\"}\n], {\"width\": 540, \"height\": 140})",
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (start)", "第一个时间桶的起始时间（double 秒）"],
				["args[2] (bucket_seconds)", "每个桶的时长秒数（<=0 时 CUI 按 60 处理）"],
				["args[3] (buckets)", "桶数量（整数）"],
				["args[4] (series)", "系列数组 [{name, counts: 长度≥buckets 的数值数组, tone?: \"success\"/\"danger\" 或整数}]（series 与 series_count 合并为此数组）"],
				["args[5] (opts)", "选项字典：见下方字段"],
				["opts.width / height / utc", "宽度 cui_size、高度点数（默认 140）与是否用 UTC 标注时间"],
				["opts.sel_start / opts.sel_end", "初始选中区间起点/终点（默认 0 表示无选择）；状态持久于扩展模型"],
				["返回值", "Dictionary：{selection_changed (本帧选择是否改变), hovered (悬停桶索引或 -1), sel_start, sel_end (当前选择区间)}"],
			],
		},
		"uptime": {
			"intro": "服务可用率 uptime 为每个服务绘制一行历史状态：顶部显示服务名、当前状态文案（Operational/Degraded/Outage/No data）与平均可用率，下方是按天的状态方条（全绿/部分黄/故障红/无数据灰）。days 中负数表示当天无数据，适合状态页与监控面板。",
			"code": "var r = cui_call(\"uptime\", [\"up1\", [\n    {\"name\": \"API 网关\", \"days\": [1.0, 1.0, 0.98, 1.0, 0.62, 1.0, 1.0, 1.0, 1.0, 0.95, 1.0, 1.0, 1.0, -1]},\n    {\"name\": \"对象存储\", \"days\": [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]}\n], {\"width\": 540, \"last_day\": \"2025-12-31\"})",
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (services)", "服务数组 [{name, days: 0..1 浮点数组（负数表示无数据，最旧在前）}]"],
				["opts.width", "整体宽度 cui_size（默认填充父容器）"],
				["opts.last_day", "最后一个值对应的日期（Dictionary/数组/字符串），用于 tooltip 日期显示；不设则按日期推算"],
				["返回值", "Dictionary：{service (指针悬停的服务索引，无则 -1), day (悬停的天索引，无则 -1)}"],
			],
		},
		"coverage": {
			"intro": "测试覆盖率 coverage 以可排序的树形表格展示各源文件的行覆盖率、分支覆盖率与函数覆盖率，顶部汇总整体行覆盖率并按 low/high 百分比阈值把数字染成红/黄/绿。支持点击列头排序、点击文件夹展开折叠、双击或 Enter 打开文件。",
			"code": "var r = cui_call(\"coverage\", [\"cov1\", [\n    {\"path\": \"src/core\", \"lines\": 500, \"lines_hit\": 470, \"branches\": 120, \"branches_hit\": 100, \"functions\": 40, \"functions_hit\": 38},\n    {\"path\": \"src/net/http.cpp\", \"lines\": 320, \"lines_hit\": 190, \"branches\": 80, \"branches_hit\": 40, \"functions\": 25, \"functions_hit\": 18}\n], {\"width\": 540, \"height\": 220})",
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (files)", "文件数组：{path (用 \"/\" 分隔路径层级自动建树), lines, lines_hit, branches?, branches_hit?, functions?, functions_hit?}；branches 为 0 表示未测量分支"],
				["opts.width / height", "宽度 cui_size 与高度点数（0 按行数自适应，负值填充可用空间）"],
				["opts.low / high", "行覆盖率红黄绿阈值百分比（默认 50 与 80）"],
				["opts.plain", "为 true 时去掉背景盒子、边框与圆角"],
				["返回值", "Dictionary：{activated (本帧打开的文件索引，无则 -1), lines (整体行覆盖率百分比 0..100)}"],
			],
		},
		"waterfall": {
			"intro": "网络瀑布图 waterfall 仿浏览器开发者工具 Network 面板：左侧列出请求路径、方法与状态码，右侧时间轴上把每个请求的排队、DNS、连接、TLS、等待与下载六个阶段画成彩色堆叠横条。支持点击选中请求、双击或 Enter 激活，dom_loaded 与 loaded 可画两条里程碑竖线。",
			"code": "var r = cui_call(\"waterfall\", [\"wf_net1\", [\n    {\"name\": \"/index.html\", \"method\": \"GET\", \"status\": 200, \"type\": \"fetch\", \"size\": 12400, \"start\": 0.0, \"timing\": [0.02, 0.01, 0.03, 0.02, 0.05, 0.06]},\n    {\"name\": \"/app.js\", \"method\": \"GET\", \"status\": 200, \"type\": \"script\", \"size\": 84000, \"start\": 0.12, \"timing\": [0.01, 0, 0, 0, 0.04, 0.12]}\n], {\"width\": 540, \"height\": 200, \"dom_loaded\": 0.45, \"loaded\": 0.8})",
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (requests)", "请求数组：{name (路径或 URL), method?, status (0 表示进行中/失败), type? (\"fetch\"/\"script\"/\"image\" 等), size? (字节数), start? (起始秒), timing?: [排队,DNS,连接,TLS,等待,下载] 6 个秒数}"],
				["opts.width / height", "宽度 cui_size 与高度点数（默认 320，负值填充）"],
				["opts.selected", "初始选中请求索引（默认 -1）；选择状态持久于 '<id>:selected'"],
				["opts.dom_loaded / opts.loaded", "DOMContentLoaded 与 load 里程碑时间秒数（0 不画对应竖线）"],
				["返回值", "Dictionary：{clicked, activated, hovered, selected (当前选中请求索引)}，索引无匹配时为 -1"],
			],
		},
		"waveform": {
			"intro": "音频波形 waveform 将峰值数组画成竖条声波图。传入 progress 后显示已播放部分强调色、播放头竖线、悬停预览位置，并支持点击/拖拽跳转与左右方向键快进快退。封装层用 id 驱动的持久 float 保存 progress，返回值带回最新播放进度。",
			"code": "var peaks = []\nfor i in 96:\n    peaks.append(0.25 + 0.7 * abs(sin(i * 0.37)) * abs(cos(i * 0.11)))\nvar r = cui_call(\"waveform\", [\"wave1\", peaks, {\"width\": 540, \"height\": 72, \"bar\": 4, \"gap\": 2, \"color\": \"#6366f1\"}])\n# r[\"progress\"] 即当前 0..1 播放进度",
			"opts": [
				["args[0] (id)", "波形唯一 id；进度持久保存在 float_state 键 '<id>:progress'（也可通过 view.get_ui_state(\"<id>:progress\") 读取）"],
				["args[1] (peaks)", "峰值振幅数组（0..1，建议数十至数百个采样）"],
				["opts.progress", "初始播放进度 0..1（仅首次创建该 id 状态时生效，默认 0.0）"],
				["opts.width / height", "宽度 cui_size（默认填充）与高度点数（默认 40）"],
				["opts.bar / gap / color", "每根竖条宽度（默认 3）与间距（默认 2）及已播放部分颜色（默认 accent）"],
				["返回值", "Dictionary：{changed: 本帧进度是否被拖动/键盘改变, progress: 当前最新播放进度 0..1}"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	match page_id:
		"line_chart":
			view.cui_call("line_chart", ["demo_charts_lc_main", [
				{"name": "营收", "values": [12, 18, 15, 26, 31, 28, 39, 46], "color": "#6366f1"},
				{"name": "成本", "values": [8, 11, 10, 14, 15, 18, 17, 22], "color": "#14b8a6"}
			], {
				"width": 540, "height": 210, "area": true, "smooth": true, "format": "%.0f万",
				"labels": ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月"],
				"annotations": [{"kind": "point", "x": 7, "y": 46, "label": "新高 46万", "detail": "8月营收", "accent": true}]
			}])
		"bar_chart":
			view.cui_call("bar_chart", ["demo_charts_bc_main", [
				{"name": "2024", "values": [42, 55, 49, 68]},
				{"name": "2025", "values": [51, 63, 58, 82]}
			], {"width": 540, "height": 210, "labels": ["Q1", "Q2", "Q3", "Q4"], "format": "%.0f 单", "stacked": false}])
			var stack_on = view.checkbox("demo_charts_bc_stack", "堆叠显示", false)
			view.cui_call("bar_chart", ["demo_charts_bc_stack_demo", [
				{"name": "A 产品", "values": [30, 40, 35]},
				{"name": "B 产品", "values": [20, 25, 30]}
			], {"width": 540, "height": 150, "labels": ["五月", "六月", "七月"], "stacked": stack_on}])
		"donut_chart":
			var r = view.cui_call("donut_chart", ["demo_charts_donut", [45, 27, 18, 10], ["研发", "市场", "运维", "行政"], {"width": 520, "height": 185, "format": "%.0f%%"}])
			view.secondary("返回: " + str(r) + "（悬停分段查看高亮与中心百分比）")
		"sparkline":
			view.label("本周活跃走势（带 sparkline 内联趋势）")
			view.cui_call("sparkline", [[12, 18, 15, 22, 28, 25, 34, 31, 40], 180, 38, "#22c55e"])
			view.cui_call("sparkline", [[40, 36, 38, 30, 26, 28, 21, 19, 16], 180, 38, "#ef4444"])
			view.row_begin({"gap": 24, "width": 540, "align": "center"})
			view.label("订单转化")
			view.cui_call("sparkline", [[5, 8, 7, 12, 11, 15, 19], "fill", 32, "accent"])
			view.row_end()
		"radar_chart":
			var hit = view.cui_call("radar_chart", ["demo_charts_radar", [
				{"name": "上一代", "values": [68, 74, 62, 80, 55, 70]},
				{"name": "新一代", "values": [88, 92, 85, 78, 76, 90]}
			], ["性能", "能效", "图形", "AI 算力", "网络", "可靠性"], {"size": 220, "max": 100, "format": "%.0f"}])
			view.secondary("点击某个轴查看返回值：axis index = " + str(hit))
		"scatter_chart":
			var clicked = view.cui_call("scatter_chart", ["demo_charts_scatter", [
				{"name": "A 组", "points": [[12, 30], [22, 45], [35, 38], [48, 62], [60, 58]], "sizes": [10, 16, 12, 26, 20], "color": "#6366f1"},
				{"name": "B 组", "points": [[18, 52], [28, 36], [42, 55], [55, 42], [70, 68]], "sizes": [14, 12, 22, 18, 30], "color": "#f59e0b"}
			], {"width": 540, "height": 250, "x_label": "样本量", "y_label": "得分", "x_format": "%.0f", "y_format": "%.0f"}])
			view.secondary("点击散点后返回其在合并点序列中的 flat 下标：" + str(clicked))
		"candlestick":
			var candles = [
				{"open": 100, "high": 108, "low": 97, "close": 105, "volume": 3200},
				{"open": 105, "high": 112, "low": 102, "close": 110, "volume": 4100},
				{"open": 110, "high": 115, "low": 104, "close": 106, "volume": 3600},
				{"open": 106, "high": 118, "low": 105, "close": 116, "volume": 5200},
				{"open": 116, "high": 121, "low": 111, "close": 113, "volume": 3900},
				{"open": 113, "high": 124, "low": 112, "close": 122, "volume": 6100},
				{"open": 122, "high": 128, "low": 119, "close": 125, "volume": 4800}
			]
			var cur = view.cui_call("candlestick", ["demo_charts_candle", candles, {
				"width": 540, "height": 250,
				"labels": ["12-23", "12-24", "12-25", "12-26", "12-27", "12-30", "12-31"],
				"overlays": [{"name": "MA3", "values": [100, 102.5, 105, 110, 111.6, 117, 120]}],
				"format": "%.2f"
			}])
			view.secondary("十字光标所在蜡烛索引（支持滚轮缩放、拖拽平移）：" + str(cur))
		"dot_chart":
			var res = view.cui_call("dot_chart", ["demo_charts_dot", [
				{"name": "负载 A", "values": [1, 3, 6, 8, 12, 9, 5, 2, 4, 7, 11, 14, 10, 6, 3], "accent": true},
				{"name": "负载 B", "values": [1, 2, 3, 4, 5, 4, 3, 2, 3, 4, 5, 6, 5, 3, 2]}
			], null, {"width": 540, "height": 200, "unit": "MS", "pitch": 8, "format": "%.0f"}])
			view.secondary("悬停采样：hovered=" + str(res.get("hovered")) + " value=" + str(res.get("value")) + " clicked=" + str(res.get("clicked")))
		"gauge":
			var v = view.slider("demo_charts_gauge_slider", "拖动调整仪表值", 0.0, 1.0, 0.62)
			view.row_begin({"gap": 28, "width": 560, "align": "center"})
			view.cui_call("gauge", ["CPU 负载###demo_charts_g1", v, 130])
			view.cui_call("gauge", ["内存占用###demo_charts_g2", min(v + 0.2, 1.0), 130])
			view.cui_call("gauge", ["磁盘 IO###demo_charts_g3", max(v - 0.3, 0.0), 130])
			view.row_end()
			view.secondary("当前值：" + ("%.2f" % v) + "（>0.75 变黄，>0.9 变红）")
		"radial_gauge":
			var val = view.slider("demo_charts_rg_slider", "调节仪表读数", 0.0, 100.0, 68.0)
			view.cui_call("radial_gauge", ["demo_charts_rg_arc", val, 0, 100, {
				"label": "核心温度", "unit": "°C", "size": 200, "style": "arc",
				"bands": [{"to": 55, "tone": "success"}, {"to": 80, "tone": "warning"}, {"to": 100, "tone": "danger"}],
				"show_target": true, "target": 85, "detail": "阈值 85°C"
			}])
			view.row_begin({"gap": 24, "width": 560, "align": "center"})
			view.cui_call("radial_gauge", ["demo_charts_rg_seg", val, 0, 100, {"style": "segments", "size": 140, "label": "分段式"}])
			view.cui_call("radial_gauge", ["demo_charts_rg_ring", val / 100.0, 0, 1, {"style": "ring", "size": 140, "label": "圆环式"}])
			view.row_end()
		"activity_rings":
			var hit = view.cui_call("activity_rings", ["demo_charts_rings", [
				{"label": "运动消耗", "value": 0.88, "color": "#ef4444"},
				{"label": "锻炼分钟", "value": 0.72, "color": "#22c55e"},
				{"label": "站立次数", "value": 0.50, "color": "#06b6d4"}
			], {"size": 175, "thickness": 16, "center": "70%", "caption": "综合完成度", "legend": true}])
			view.secondary("点击圆环或图例返回索引：" + str(hit))
		"heatmap":
			var vals = []
			for r in 4:
				for c in 8:
					vals.append(float((r * 7 + c * 3) % 13))
			var cell = view.cui_call("heatmap", ["demo_charts_heatmap", vals, 4, 8, {
				"row_labels": ["周一", "周二", "周三", "周四"],
				"col_labels": ["00", "03", "06", "09", "12", "15", "18", "21"],
				"cell": 36, "color": "#6366f1", "format": "%.0f 次"
			}])
			view.secondary("点击色块返回下标（row*cols+col）：" + str(cell))
		"calendar_heatmap":
			var days = []
			for i in 196:
				days.append(float((i * 17 + (i / 7) * 3) % 9))
			var hit = view.cui_call("calendar_heatmap", ["demo_charts_calhm", [2025, 1, 1], days, {"cell": 12, "color": "#16a34a", "unit": "次提交"}])
			view.secondary("28 周共 196 天的活跃度；点击某天返回序号：" + str(hit))
		"waffle":
			var hit = view.cui_call("waffle", ["demo_charts_waffle", [
				{"label": "已测试", "value": 64, "color": "#6366f1"},
				{"label": "开发中", "value": 24, "color": "#14b8a6"},
				{"label": "待排期", "value": 12, "color": "#f59e0b"}
			], {"columns": 10, "rows": 10, "cell": 20, "format": "%.0f%%"}])
			view.secondary("点击方格或图例返回分类下标：" + str(hit))
		"funnel":
			var hit = view.cui_call("funnel", ["demo_charts_funnel", [
				{"label": "广告曝光", "value": 50000},
				{"label": "落地页访问", "value": 18500},
				{"label": "试用注册", "value": 6200},
				{"label": "付费转化", "value": 1580}
			], {"width": 540, "format": "%.0f"}])
			view.secondary("点击漏斗层级返回阶段索引：" + str(hit))
		"sankey":
			var hit = view.cui_call("sankey", ["demo_charts_sankey",
				["自然搜索", "社交推广", "直接访问", "免费版", "付费版", "流失"],
				[
					{"from": 0, "to": 3, "value": 520}, {"from": 0, "to": 5, "value": 180},
					{"from": 1, "to": 3, "value": 260}, {"from": 2, "to": 4, "value": 340},
					{"from": 2, "to": 5, "value": 90}, {"from": 3, "to": 4, "value": 380}
				], {"width": 540, "height": 250, "format": "%.0f"}])
			view.secondary("点击节点/流带返回：" + str(hit) + "（≥6 表示流带，对应 links 索引 = 返回值 - 6）")
		"bar_list":
			var hit = view.cui_call("bar_list", ["demo_charts_barlist", [
				{"label": "/products", "value": 8432},
				{"label": "/docs/quickstart", "value": 6210},
				{"label": "/pricing", "value": 5120},
				{"label": "/blog/release", "value": 3480}
			], {"width": 540, "format": "%.0f 次访问", "max_rows": 5}])
			view.secondary("点击某行返回其原始数组下标（非排序后位置）：" + str(hit))
		"split_bar":
			var hit = view.cui_call("split_bar", ["demo_charts_splitbar", [
				{"label": "代码", "value": 52, "color": "#6366f1"},
				{"label": "美术资源", "value": 31, "color": "#14b8a6"},
				{"label": "音频", "value": 17, "color": "#f59e0b"}
			], {"width": 540, "height": 16}])
			view.secondary("点击色段或图例返回索引：" + str(hit))
		"pattern_meter":
			var shown = view.cui_call("pattern_meter", ["demo_charts_pm", [
				{"name": "系统", "value": 32, "color": "#6366f1", "density": 1.0},
				{"name": "应用", "value": 48, "color": "#14b8a6", "density": 0.62},
				{"name": "媒体", "value": 24, "color": "#f59e0b", "density": 0.34}
			], {"label": "存储占用", "unit": "GB", "total": 160, "width": 540}])
			view.cui_call("pattern_meter", ["demo_charts_pm_gray", [
				{"name": "用户态", "value": 55}, {"name": "内核态", "value": 25}, {"name": "空闲", "value": 20}
			], {"label": "灰度模式（纯点密度区分）", "total": 100, "grayscale": true, "width": 540}])
			view.secondary("当前高亮部分索引（悬停查看各部分详情）：" + str(shown))
		"flame_graph":
			var raw_spans = [
				{"name": "idle_wait", "start": 0.62, "end": 1.0, "depth": 1},
				{"name": "main_loop", "start": 0.0, "end": 1.0, "depth": 0},
				{"name": "render_scene", "start": 0.28, "end": 0.60, "depth": 1},
				{"name": "simulate_physics", "start": 0.04, "end": 0.26, "depth": 1},
				{"name": "broadphase", "start": 0.04, "end": 0.12, "depth": 2},
				{"name": "narrowphase", "start": 0.12, "end": 0.25, "depth": 2},
				{"name": "draw_meshes", "start": 0.30, "end": 0.54, "depth": 2}
			]
			var sorted_spans = view.cui_call("flame_sort", [raw_spans])
			var fr = view.cui_call("flame_graph", ["demo_charts_flame", sorted_spans, {"width": 540, "height": 210}])
			var first_rect = view.cui_call("flame_span_rect", [fr.get("flame_id", 0), sorted_spans[0]])
			view.secondary("选中 span: %s，悬停: %s，双击放大 / 滚轮缩放；main_loop 绘制矩形: %s" % [str(fr.get("selected")), str(fr.get("hovered")), str(first_rect)])
		"curve_editor":
			var ce = view.cui_call("curve_editor", ["demo_charts_curve", [
				{"x": 0.0, "y": 0.15}, {"x": 0.28, "y": 0.85}, {"x": 0.68, "y": 0.30}, {"x": 1.0, "y": 0.95}
			], {"width": 540, "height": 195, "x_min": 0, "x_max": 1, "y_min": 0, "y_max": 1, "x_label": "时间", "y_label": "权重", "playhead": 0.5, "show_playhead": true}])
			var keys_now = ce.get("keys", [])
			var mid_y = 0.0
			if keys_now.size() > 0:
				mid_y = view.cui_call("curve_eval", [keys_now, 0.5])
			view.secondary("关键帧数=%d 选中=%d changed=%s；curve_eval(0.5)=%.3f（双击加帧、Delete 删帧）" % [int(ce.get("count", 0)), int(ce.get("selected", -1)), str(ce.get("changed")), float(mid_y)])
		"gradient_editor":
			var ge = view.cui_call("gradient_editor", ["demo_charts_gradient", [
				{"pos": 0.0, "color": "#2563eb"}, {"pos": 0.48, "color": "#9333ea"}, {"pos": 1.0, "color": "#f43f5e"}
			], {"width": 540, "height": 30}])
			var stops_now = ge.get("stops", [])
			var col_mid = view.cui_call("gradient_eval", [stops_now, 0.5]) if stops_now.size() > 0 else Color.BLACK
			var col_hex = col_mid.to_html(false) if col_mid is Color else str(col_mid)
			view.secondary("色标数=%d selected=%d changed=%s；gradient_eval(0.5) = #%s" % [int(ge.get("count", 0)), int(ge.get("selected", 0)), str(ge.get("changed")), str(col_hex)])
		"timeline_editor":
			var tle = view.cui_call("timeline_editor", ["demo_charts_tle", [
				{"name": "不透明度曲线", "color": 1, "keys": [{"x": 0.4, "y": 0.2}, {"x": 2.2, "y": 0.95}, {"x": 4.6, "y": 0.45}]},
				{"name": "缩放曲线", "color": 3, "keys": [{"x": 0.0, "y": 0.5}, {"x": 3.0, "y": 1.0}]},
				{"name": "镜头片段", "color": 5, "clips": [{"start": 0.2, "end": 2.6, "name": "远景"}, {"start": 2.9, "end": 5.8, "name": "特写"}]}
			], {"start": 0.0, "end": 6.0, "fps": 30, "ruler": "timecode", "width": 540, "height": 215, "toggles": true, "in": 0.5, "out": 5.0}])
			view.secondary("播放头 time=%.2fs（当前区间 %.2f..%.2f），changed=%s，play_toggled=%s" % [float(tle.get("time", 0)), float(tle.get("in", 0)), float(tle.get("out", 0)), str(tle.get("changed")), str(tle.get("play_toggled"))])
		"time_histogram":
			var r = view.cui_call("time_histogram", ["demo_charts_thist", 1735689600.0, 3600.0, 12, [
				{"name": "200 OK", "counts": [4, 8, 14, 19, 26, 34, 31, 22, 18, 11, 7, 5], "tone": "success"},
				{"name": "5xx 错误", "counts": [1, 0, 1, 2, 5, 9, 4, 1, 0, 2, 1, 0], "tone": "danger"}
			], {"width": 540, "height": 150, "utc": true}])
			view.secondary("在柱状区域横向拖拽框选时间范围：sel=[%.0f, %.0f]，changed=%s" % [float(r.get("sel_start", 0)), float(r.get("sel_end", 0)), str(r.get("selection_changed"))])
		"uptime":
			var d1 = []
			var d2 = []
			for i in 45:
				d1.append(0.58 if i == 9 else (0.93 if i == 27 else 1.0))
				d2.append(0.0 if i == 14 or i == 15 else (0.98 if i == 30 else 1.0))
			d2[44] = -1.0
			var up = view.cui_call("uptime", ["demo_charts_uptime", [
				{"name": "边缘 CDN 节点", "days": d1},
				{"name": "订单数据库主库", "days": d2}
			], {"width": 540, "last_day": "2025-12-31"}])
			view.secondary("悬停某日查看日期与可用率详情：service=%s day=%s" % [str(up.get("service")), str(up.get("day"))])
		"coverage":
			var cov = view.cui_call("coverage", ["demo_charts_cov", [
				{"path": "src/core/layout.c", "lines": 1240, "lines_hit": 1182, "branches": 410, "branches_hit": 388, "functions": 96, "functions_hit": 94},
				{"path": "src/core/parse.c", "lines": 860, "lines_hit": 690, "branches": 290, "branches_hit": 210, "functions": 64, "functions_hit": 55},
				{"path": "src/net/http_client.cpp", "lines": 540, "lines_hit": 220, "branches": 180, "branches_hit": 62, "functions": 42, "functions_hit": 20},
				{"path": "src/render/gl_backend.cpp", "lines": 980, "lines_hit": 470, "branches": 330, "branches_hit": 170, "functions": 70, "functions_hit": 38}
			], {"width": 540, "height": 200, "low": 50, "high": 80}])
			view.secondary("整体行覆盖率：%.1f%%（点击列头排序；activated=%s）" % [float(cov.get("lines", 0)), str(cov.get("activated"))])
		"waterfall":
			var wf = view.cui_call("waterfall", ["demo_charts_waterfall", [
				{"name": "/index.html", "method": "GET", "status": 200, "type": "fetch", "size": 18200, "start": 0.0, "timing": [0.02, 0.015, 0.04, 0.025, 0.06, 0.05]},
				{"name": "/assets/app.js", "method": "GET", "status": 200, "type": "script", "size": 245000, "start": 0.13, "timing": [0.01, 0.0, 0.0, 0.0, 0.05, 0.14]},
				{"name": "/assets/theme.css", "method": "GET", "status": 200, "type": "stylesheet", "size": 38400, "start": 0.14, "timing": [0.01, 0.0, 0.0, 0.0, 0.04, 0.06]},
				{"name": "/api/v1/profile", "method": "GET", "status": 200, "type": "fetch", "size": 4200, "start": 0.24, "timing": [0.005, 0.0, 0.0, 0.0, 0.12, 0.02]},
				{"name": "/analytics/batch", "method": "POST", "status": 0, "type": "fetch", "size": 0, "start": 0.52, "timing": [0.005, 0.0, 0.0, 0.0, 0.35, 0.0]}
			], {"width": 540, "height": 210, "dom_loaded": 0.36, "loaded": 0.62}])
			view.secondary("点击或双击请求行查看详情：selected=%s activated=%s" % [str(wf.get("selected")), str(wf.get("activated"))])
		"waveform":
			var peaks = []
			for i in 110:
				peaks.append(0.18 + 0.8 * abs(sin(i * 0.31)) * (0.5 + 0.5 * abs(cos(i * 0.07))))
			var wf = view.cui_call("waveform", ["demo_charts_wave", peaks, {"width": 540, "height": 72, "bar": 4, "gap": 2, "color": "#6366f1"}])
			view.secondary("在波形上点击或拖拽跳转进度：progress=%.3f changed=%s" % [float(wf.get("progress", 0)), str(wf.get("changed"))])
