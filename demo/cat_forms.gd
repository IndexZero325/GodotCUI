extends RefCounted

# 表单控件域：45 个 C API 全部注册为规范短名，42 个独立组件页面（子接口并入所属页）。
# 持久状态由 C++ handler 按 id/label + 后缀键保存在 Impl 的 bool/float/int/text/ext_structs 中，
# 每帧重复传入初始值不会重置已修改的状态；可用 view.clear_state(完整键) 或 view.reset_states() 清除。

var _confirm_count := 0
var _copy_count := 0
var _hold_count := 0
var _roll_value := 64210
var _split_ret := -1
var _status_demo := 0
var _status_ms := 0

func category_name() -> String:
	return "表单控件"

func items() -> Array:
	return [
		{"id": "aspect_picker", "cat": "表单控件", "title": "比例选择器 aspect_picker", "method": "aspect_picker", "brief": "画幅宽高比与自定义比例", "methods": ["aspect_picker"]},
		{"id": "avatar_upload", "cat": "表单控件", "title": "头像上传 avatar_upload", "method": "avatar_upload", "brief": "拖放图片更新的圆形头像", "methods": ["avatar_upload"]},
		{"id": "button_group", "cat": "表单控件", "title": "连接按钮组 button_group", "method": "button_group_begin", "brief": "共享圆角与分隔线的按钮组", "methods": ["button_group_begin", "button_group_end"]},
		{"id": "chip", "cat": "表单控件", "title": "筛选胶囊 chip", "method": "chip", "brief": "可切换选中的圆角标签", "methods": ["chip"]},
		{"id": "color_picker", "cat": "表单控件", "title": "颜色选择器 color_picker", "method": "color_picker", "brief": "弹出 HSV 取色板与色板", "methods": ["color_picker"]},
		{"id": "confirm_button", "cat": "表单控件", "title": "二次确认按钮 confirm_button", "method": "confirm_button", "brief": "点击后二次确认的危险操作", "methods": ["confirm_button"]},
		{"id": "copy_button", "cat": "表单控件", "title": "复制按钮 copy_button", "method": "copy_button", "brief": "复制文本并短暂显示对勾", "methods": ["copy_button"]},
		{"id": "fader", "cat": "表单控件", "title": "推子 fader", "method": "fader", "brief": "调音台推拉杆、刻度与电平表", "methods": ["fader"]},
		{"id": "gradient_slider", "cat": "表单控件", "title": "渐变滑块 gradient_slider", "method": "gradient_slider", "brief": "色相、色温、不透明度与自定义色带", "methods": ["gradient_slider"]},
		{"id": "histogram_slider", "cat": "表单控件", "title": "直方图区间滑块 histogram_slider", "method": "histogram_slider", "brief": "带分布直方图的双滑块区间", "methods": ["histogram_slider"]},
		{"id": "hold_button", "cat": "表单控件", "title": "长按按钮 hold_button", "method": "hold_button", "brief": "持续按住达到时长才触发", "methods": ["hold_button"]},
		{"id": "inline_edit", "cat": "表单控件", "title": "原地编辑 inline_edit", "method": "inline_edit", "brief": "点击文本直接变为输入框", "methods": ["inline_edit"]},
		{"id": "knob", "cat": "表单控件", "title": "旋钮 knob", "method": "knob", "brief": "旋转式数值调节与对数刻度", "methods": ["knob"]},
		{"id": "money_input", "cat": "表单控件", "title": "金额输入 money_input", "method": "money_input", "brief": "千分位货币金额编辑", "methods": ["money_input"]},
		{"id": "multi_select", "cat": "表单控件", "title": "多选下拉 multi_select", "method": "multi_select", "brief": "标签胶囊多选与可搜索列表", "methods": ["multi_select"]},
		{"id": "number", "cat": "表单控件", "title": "数字输入 number", "method": "number", "brief": "带上下步进按钮的有界数值框", "methods": ["number"]},
		{"id": "number_roll", "cat": "表单控件", "title": "数字滚动 number_roll", "method": "number_roll", "brief": "变化位滚动翻页的数值展示", "methods": ["number_roll"]},
		{"id": "option_action", "cat": "表单控件", "title": "选项加动作栏 option_action", "method": "option_action", "brief": "分段选项搭配右侧工具按钮", "methods": ["option_action"]},
		{"id": "otp_input", "cat": "表单控件", "title": "验证码输入 otp_input", "method": "otp_input", "brief": "多格一次性验证码输入", "methods": ["otp_input"]},
		{"id": "palette_strip", "cat": "表单控件", "title": "色板条 palette_strip", "method": "palette_strip", "brief": "锁定色块并随机重排调色板", "methods": ["palette_strip"]},
		{"id": "password_strength", "cat": "表单控件", "title": "密码强度条 password_strength", "method": "password_strength", "brief": "四段式密码强度评估", "methods": ["password_strength"]},
		{"id": "radio_cards", "cat": "表单控件", "title": "卡片单选 radio_cards", "method": "radio_cards", "brief": "带图标徽章与说明的单选卡片网格", "methods": ["radio_cards"]},
		{"id": "radio", "cat": "表单控件", "title": "单选按钮 radio", "method": "radio", "brief": "单项 radio 与 option 值比较", "methods": ["radio"]},
		{"id": "radio_group", "cat": "表单控件", "title": "单选列表 radio_group", "method": "radio_group", "brief": "一组纵向排列的单选项", "methods": ["radio_group"]},
		{"id": "range_slider", "cat": "表单控件", "title": "双头区间滑块 range_slider", "method": "range_slider", "brief": "两个不相交滑块限定上下界", "methods": ["range_slider"]},
		{"id": "rating", "cat": "表单控件", "title": "星级评分 rating", "method": "rating", "brief": "点击打星再次点击清零", "methods": ["rating"]},
		{"id": "ratio_slider", "cat": "表单控件", "title": "占比滑块 ratio_slider", "method": "ratio_slider", "brief": "两部分的百分比分配比例", "methods": ["ratio_slider"]},
		{"id": "reactions", "cat": "表单控件", "title": "表情回应 reactions", "method": "reactions", "brief": "可点亮并计数的回应胶囊组", "methods": ["reactions"]},
		{"id": "ruler_slider", "cat": "表单控件", "title": "标尺滑块 ruler_slider", "method": "ruler_slider", "brief": "水平卷尺刻度盘拖拽与滚轮微调", "methods": ["ruler_slider"]},
		{"id": "scrub", "cat": "表单控件", "title": "拖拽数值框 scrub", "method": "scrub", "brief": "水平拖动或点击输入数值", "methods": ["scrub"]},
		{"id": "seed_field", "cat": "表单控件", "title": "随机种子 seed_field", "method": "seed_field", "brief": "数字滚动随机种子与锁定开关", "methods": ["seed_field"]},
		{"id": "segmented", "cat": "表单控件", "title": "分段选择 segmented", "method": "segmented", "brief": "单选分段按钮与滑动高亮", "methods": ["segmented"]},
		{"id": "shortcut_recorder", "cat": "表单控件", "title": "快捷键录制 shortcut_recorder", "method": "shortcut_recorder", "brief": "按键组合录制与快捷键查询工具", "methods": ["shortcut_recorder", "shortcut", "shortcut_label"]},
		{"id": "speed_dial", "cat": "表单控件", "title": "悬浮展开球 speed_dial", "method": "speed_dial", "brief": "主按钮展开一组圆形动作项", "methods": ["speed_dial"]},
		{"id": "split_button", "cat": "表单控件", "title": "分裂按钮 split_button", "method": "split_button", "brief": "主操作与下拉更多操作合一", "methods": ["split_button"]},
		{"id": "status_button", "cat": "表单控件", "title": "状态按钮 status_button", "method": "status_button", "brief": "空闲忙碌成功失败四态切换", "methods": ["status_button"]},
		{"id": "step_slider", "cat": "表单控件", "title": "档位滑块 step_slider", "method": "step_slider", "brief": "离散整数档位与命名标签", "methods": ["step_slider"]},
		{"id": "tag_input", "cat": "表单控件", "title": "标签输入 tag_input", "method": "tag_input", "brief": "逗号或回车提交标签胶囊", "methods": ["tag_input"]},
		{"id": "time_dial", "cat": "表单控件", "title": "时钟表盘 time_dial", "method": "time_dial", "brief": "拖动时针分针指针选择时间", "methods": ["time_dial"]},
		{"id": "time_picker", "cat": "表单控件", "title": "时间选择器 time_picker", "method": "time_picker", "brief": "下拉滚动列选择时分", "methods": ["time_picker"]},
		{"id": "toggle_group", "cat": "表单控件", "title": "切换按钮组 toggle_group", "method": "toggle_group", "brief": "多选或互斥的切换按钮集合", "methods": ["toggle_group"]},
		{"id": "wheel_picker", "cat": "表单控件", "title": "滚轮选择器 wheel_picker", "method": "wheel_picker", "brief": "3D 鼓轮滚动选择列表项", "methods": ["wheel_picker"]},
	]

func docs() -> Dictionary:
	return {
		"aspect_picker": {
			"intro": "比例选择器在一个井框内展示多个画幅宽高比的小方框与名称，右侧显示按 base 短边换算出的像素尺寸。点击或用左右方向键移动焦点即可选择，开启 custom 后末尾会出现虚线自定义项。若 opts 传入自定义 ratios 数组则完全替换内置的 6 种常用画幅。",
			"code": 'var r = cui_call("aspect_picker", ["画面比例", 3, {"custom": true, "custom_label": "自定义", "base": 1080}])\nprint(r["index"], r["changed"])',
			"opts": [
				["args[0] (label)", "井框标题，同时作为内部组件 id 来源"],
				["args[1] (index)", "初始选中索引（整数）；首次创建后由内部持久状态维护"],
				["opts.ratios", "可选比例数组，元素为 {w, h, label} 字典或 [w, h] 数组（最多 32 项）；不传用内置 6 种"],
				["opts.custom / custom_label", "custom 为 true 时在末尾分隔线后追加自定义项（index 等于比例数表示选中它）"],
				["opts.base", "换算像素尺寸的短边像素数，默认 1080；负数隐藏右侧尺寸文字"],
				["opts.value / plain", "value 指定右侧自定义显示文本；plain 为 true 时去掉外圈井框"],
				["状态键", "<label>:index（istate，可用 view.get_ui_state 读取）"],
				["返回值", "Dictionary：{index: int, changed: bool}，index 已自动钳制在有效范围"],
			],
		},
		"avatar_upload": {
			"intro": "头像上传是一个圆形头像投放目标：未设置图片时显示姓名首字母，悬停时浮现半透明遮罩与相机图标，右下角常驻铅笔小徽标。拖入 png/jpg/jpeg/bmp/gif/tga 图片文件会用 cui_image_load 加载并替换旧纹理（旧纹理自动销毁）；直接点击则返回 -1 由应用打开文件选择框。纹理句柄由扩展跨帧持有并在视图销毁前自动清理。",
			"code": 'var r = cui_call("avatar_upload", ["user_avatar", "林晓", 0, 96])\nif r["clicked"]:\n    view.open_file_dialog({"filter": "png;jpg"})\nelif r["changed"]:\n    print("新头像纹理: ", r["image"])',
			"opts": [
				["args[0] (id)", "组件唯一 id，字符串"],
				["args[1] (name)", "显示姓名（无图片时取首字母，同时作为无障碍名称）"],
				["args[2] (image)", "初始 cui_texture 句柄整数，通常传 0；组件接管后由 CUI/扩展管理生命周期"],
				["args[3] (size)", "头像直径点数，<=0 时按默认 88 处理"],
				["返回值", "Dictionary：{result, changed, clicked, image}；result=1 表示拖入图片更新，-1 表示点击浏览，0 无事件"],
			],
		},
		"button_group": {
			"intro": "button_group_begin / button_group_end 把内部放的一组普通按钮（如 view.button 或 button_ex）合并成一个无缝工具组：外框共享圆角和细边框，子按钮之间的竖向分隔线自动绘制。子按钮需要至少 8px 侧内边距，空间不足时自动收紧到 8px 再省略文字。begin 返回 true 并压入自动闭合栈，未手动 end 时帧末也会自动补齐。",
			"code": 'view.cui_call("button_group_begin", [])\nview.button("日", {"variant": "secondary"})\nview.button("周", {"variant": "secondary"})\nview.button("月", {"variant": "secondary"})\nview.cui_call("button_group_end", [])',
			"opts": [
				["button_group_begin 参数", "无位置参数，无 opts；返回 bool（成功打开为 true）"],
				["内部按钮", "在两个调用之间调用普通按钮接口（如 view.button(text, {variant: \"secondary\"})），建议变体一致"],
				["button_group_end", "无参数，弹出并关闭最近一个 button_group；返回 bool 表示是否成功配对"],
				["生命周期", "手动 end 时 pop_scope 弹栈；漏写 end 时帧末 close_ext_scopes 按 LIFO 自动闭合"],
			],
		},
		"chip": {
			"intro": "chip 是带 15px 圆角的筛选胶囊，点击在选中和未选中之间翻转布尔值，选中时背景变为强调色浅 tint 并显示对勾图标。它适合标签筛选、特性开关、兴趣多选等轻量场景；未传入 selected 指针语义的普通点击也会返回 changed（本封装始终绑定持久布尔状态）。可通过 label 中的 ## 后缀区分相同可见文字的不同实例。",
			"code": 'var r = cui_call("chip", ["精选推荐##chip1", true, {"icon": "star"}])\nprint(r["selected"], r["changed"])',
			"opts": [
				["args[0] (label)", "胶囊显示文字；支持 ## 隐藏后缀区分内部 id"],
				["args[1] (selected)", "初始选中布尔值；仅首次创建持久状态时生效"],
				["opts.icon", "未选中时显示的图标名（如 star、tag、check），选中时固定显示对勾"],
				["opts.disabled", "为 true 时禁用点击并降低不透明度"],
				["状态键", "完整 label 字符串加上 \":selected\"（bstate，包含 ## 后缀原文）"],
				["返回值", "Dictionary：{changed: bool, value: bool, selected: bool}"],
			],
		},
		"color_picker": {
			"intro": "颜色选择器绘制一个带 24px 圆角色块与 #RRGGBB 十六进制文本的触发框，点击弹出包含饱和度/明度面板、色相条、8 个预设色板和 hex 输入框的浮层。支持透明度的 alpha 保持、外部改色同步（比较 RGB 变化）以及 Esc 焦点归还。颜色以 Godot Color 对象传入和返回。",
			"code": 'var r = cui_call("color_picker", ["theme_color", Color(0.47, 0.28, 1.0, 1.0)])\nif r["changed"]:\n    print("新颜色: ", r["value"].to_html())',
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (value)", "初始 Godot Color（也支持颜色 token 或 #rrggbb 字符串）；之后内部持久保存"],
				["持久存储", "存储于 ext_structs 的 <id>:color，跨帧地址稳定"],
				["返回值", "Dictionary：{changed: bool, value: Color, color: Color}（value 与 color 相同）"],
			],
		},
		"confirm_button": {
			"intro": "二次确认按钮第一次点击后不会执行业务动作，而是平滑变形为红色危险态确认文案并在底部显示倒计时进度条；再次点击才真正返回 true。超时（默认 3 秒）、点击按钮外部或按 Esc 都会自动解除待发状态，键盘焦点保持在按钮上。",
			"code": 'var ok = cui_call("confirm_button", ["删除账户", {"confirm_label": "确认永久删除", "icon": "trash", "variant": "outline", "timeout": 3.0}])\nif ok:\n    print("执行删除")',
			"opts": [
				["args[0] (label)", "静止态按钮文字（同时决定内部 id，可用 ## 后缀区分）"],
				["opts.confirm_label", "待发确认态文案，默认 \"Click to confirm\""],
				["opts.icon", "静止态前置图标名；确认态固定使用警告三角图标"],
				["opts.variant / size", "静止态按钮变体（默认 secondary）与尺寸（\"sm\"/\"md\"/\"lg\"）"],
				["opts.timeout", "自动解除确认的秒数，<=0 时按默认 3 秒处理"],
				["返回值", "bool：仅在待发状态下被第二次点击确认时返回 true"],
			],
		},
		"copy_button": {
			"intro": "复制按钮是一个紧凑的图标按钮：点击时通过平台剪贴板接口把 text 写入系统剪贴板，并在 1.6 秒内把图标切换为绿色对勾、tooltip 改为 Copied。图标切换前后组件 id 刻意保持一致，因此键盘焦点不会丢失；在确认期间再次点击会重新计时并再次复制。",
			"code": 'var clicked = cui_call("copy_button", ["copy_token_btn", "sk-live-9f8e7d6c"])\nif clicked:\n    print("已复制到剪贴板")',
			"opts": [
				["args[0] (id)", "按钮唯一 id"],
				["args[1] (text)", "点击时要复制到系统剪贴板的字符串"],
				["返回值", "bool：本帧发生点击时为 true（同时已写入剪贴板）"],
			],
		},
		"fader": {
			"intro": "fader 是专业音频调音台风格的推子，默认垂直向上递增，horizontal: true 时变为横向。支持自定义刻度标记与标签、相邻的线性峰值电平表（按 dB 范围映射）、双击重置值与 Shift 微调拖拽。滚轮在悬停时也可调节数值，适合混音台、均衡器与灯光控制台。",
			"code": 'var r = cui_call("fader", ["master_db", -6.0, -60.0, 6.0, {"label": "主输出", "unit": "dB", "length": 160, "ticks": [-60, -30, -12, -6, 0, 6]}])\nprint(r["value"])',
			"opts": [
				["args[0..3]", "依次为 id 字符串、初始 value 浮点数、min、max（min>=max 时 CUI 自动取 min+1）"],
				["opts.label / format / unit", "推子标签（缺省用 id）、数值格式（默认 \"%.1f\"）与单位后缀（如 dB）"],
				["opts.length / horizontal", "轨道长度点数（默认 160）与是否横向"],
				["opts.step / reset", "键盘/滚轮步进值（0 为连续）、双击重置值（默认 0 并钳制到范围）"],
				["opts.ticks / tick_count", "ticks 传数值数组自动得到 tick_count（最多 32 个），旁边画出刻度与标签"],
				["opts.meter / meter_channels", "线性峰值数组（0..1）绘制相邻电平表，通道数取数组长度与 meter_channels 的较小者（最多 8）"],
				["opts.hide_value / disabled", "隐藏数值读数 / 禁用交互"],
				["状态键与返回值", "状态键 <id>:value；返回 {changed: bool, value: float}"],
			],
		},
		"gradient_slider": {
			"intro": "渐变滑块在一条彩色渐变轨道上拖动滑块取值，内置三种轨道：hue 色相环（0..360 度）、temperature 色温（冷蓝到暖琥珀）、opacity 不透明度（带棋盘格底纹并混合 color 指定的颜色）。也可通过 stops 传入完全自定义的渐变停靠点，并附加色点预览或右侧工具按钮。",
			"code": 'var r = cui_call("gradient_slider", ["色相", 210.0, 0.0, 360.0, {"swatch": true, "tool": "settings", "tool_tooltip": "色板设置"}])\nif r["changed"]:\n    print(r["value"], r["color"])\nif r["action"]:\n    print("工具按钮被点击")',
			"opts": [
				["args[0..3]", "label（标题及内部 id 前缀）、初始 value、min、max"],
				["opts.track", "内置轨道：\"hue\"（默认）/ \"temperature\" / \"opacity\"，也可传整数 0/1/2"],
				["opts.stops", "自定义停靠点数组：[{pos: 0..1, color: Color 或 \"#hex\"}, ...]，非空时覆盖 track"],
				["opts.color / swatch", "opacity 轨道的基色（支持 token/#hex/Color）；swatch 为 true 在轨道后显示当前色点"],
				["opts.tool / tool_tooltip / tool_on", "右侧工具按钮的图标名、tooltip 与按下高亮状态；点击置位 action 位"],
				["opts.format / value / step", "数值格式化 printf 串、右侧固定显示文本、键盘步进量"],
				["opts.plain / disabled", "去掉井框 / 禁用交互"],
				["返回值", "Dictionary：{flags, changed, action, value: float, color: Color（滑块下颜色）}；CUI_WELL_CHANGED=1、CUI_WELL_ACTION=2"],
			],
		},
		"histogram_slider": {
			"intro": "直方图区间滑块把一组分布桶计数画成竖向小柱，并在下方贴合一条双滑块区间轨道，用强调色标出 lo..hi 选中的桶范围。适合图片编辑的色阶/曝光分布筛选、价格分布筛选和数据分析阈值选择。",
			"code": 'var r = cui_call("histogram_slider", ["亮度分布", [2, 5, 9, 14, 18, 22, 19, 15, 10, 6, 3], 20.0, 70.0, 0.0, 100.0, {"height": 64}])\nprint(r["lo"], r["hi"])',
			"opts": [
				["args[0] (label)", "上方标题文字，同时作为内部 id 与状态键前缀"],
				["args[1] (bins)", "直方图数值数组（Array 或 PackedFloat32Array），自动得到 bin_count"],
				["args[2..5]", "初始 lo、初始 hi、min、max 四个浮点数"],
				["opts.height / format", "直方图柱高（默认 56 点）与区间读数 printf 格式（默认 \"%.0f\"）"],
				["状态键", "<label>:lo 与 <label>:hi（fstate）"],
				["返回值", "Dictionary：{changed: bool, lo: float, hi: float, value: [lo, hi]}"],
			],
		},
		"hold_button": {
			"intro": "长按按钮要求用户持续按住鼠标左键（或键盘聚焦时按住 Space/Enter）达到 duration 秒才触发一次 true，内部填充层会随按住进度从左向右扫过按钮。松开提前释放会弹性回退进度，长按触发后必须松手才能再次触发，能有效防止误删等危险误操作。",
			"code": 'var fired = cui_call("hold_button", ["按住清空缓存", {"duration": 1.5, "icon": "trash", "variant": "danger"}])\nif fired:\n    print("已确认长按执行")',
			"opts": [
				["args[0] (label)", "按钮文字（也是内部 id，支持 ## 后缀）"],
				["opts.duration", "需要持续按住的秒数，默认 1.2；<=0 时取默认 1.2"],
				["opts.icon", "前置图标名"],
				["opts.variant", "按钮变体：默认 \"danger\"，可传 \"primary\"/\"secondary\"/\"outline\" 等"],
				["返回值", "bool：仅在本帧进度达到 1 首次触发时返回 true"],
			],
		},
		"inline_edit": {
			"intro": "原地编辑组件平时渲染为和正文同字体的文本与悬停铅笔图标，点击（或聚焦后按 Enter）原地变为输入框并全选文本。按 Enter 或失去焦点提交，若内容与进入编辑前不同则返回 CUI_CHANGED(1)；按 Esc 取消并恢复备份文本。缓冲区由 tstate 持久持有。",
			"code": 'var r = cui_call("inline_edit", ["doc_title", "未命名文档", {"placeholder": "输入标题", "font": "medium", "size": 16, "width": 320}])\nif r["changed"]:\n    print("新标题: ", r["text"])',
			"opts": [
				["args[0] (id)", "组件唯一 id，同时作为 tstate 文本键（可用 view.get_ui_state(id) 读回文本）"],
				["args[1] (initial_text)", "首次创建缓冲时的初始文本；opts.text 优先级更高"],
				["opts.cap / opts.text", "cap 指定缓冲字节容量（默认 4096，最大 4MB）；text 指定初始文本"],
				["opts.font / size", "字体角色（\"body\"/\"medium\"/\"display\"/\"mono\"，默认 medium）与字号点数"],
				["opts.placeholder / width", "空文本占位符与字段宽度（cui_size）"],
				["返回值", "Dictionary：{changed: bool, text: String, value: String, result: int}；result 为 C 返回值（0 或 CUI_CHANGED=1）"],
			],
		},
		"knob": {
			"intro": "旋钮是圆形旋转调节控件，向上拖动顺时针增大、向下减小（按住 Shift 精细调节），也支持滚轮与方向键、双击重置。开启 bipolar 后弧线从中点向两侧生长，开启 log_scale（要求 min>0）后可对数刻度映射频率或时间。",
			"code": 'var r = cui_call("knob", ["cutoff_hz", 1200.0, 20.0, 20000.0, {"label": "截止频率", "unit": "Hz", "size": 64, "log_scale": true, "format": "%.0f"}])\nprint(r["value"])',
			"opts": [
				["args[0..3]", "id、初始 value、min、max（max<=min 时取 min+1）"],
				["opts.label / format / unit", "下方标签（默认取 id）、printf 格式（默认 \"%.0f\"）与单位后缀"],
				["opts.size / color", "旋钮直径点数（默认 48）与数值弧线颜色（支持 token/Color/#hex）"],
				["opts.step / reset", "步进量（0 为连续，按键默认走 1% 量程）与双击重置值"],
				["opts.bipolar / log_scale", "双极中点弧线 / 对数刻度映射（min>0 生效）"],
				["opts.hide_value / disabled", "隐藏数值文字 / 禁用"],
				["状态键与返回值", "状态键 <id>:value；返回 {changed: bool, value: float}"],
			],
		},
		"money_input": {
			"intro": "金额输入框在失焦时显示带千分位逗号与固定小数位的金额（如 12,800.50），获得焦点时切换为纯数字草稿方便键盘修改。输入过程中实时过滤非法字符并按 decimals 限制小数位数，只有格式化后放得进内部缓冲的完整数值才会写回。",
			"code": 'var r = cui_call("money_input", ["order_amount", 12800.5, {"label": "订单金额", "symbol": "¥", "code": "CNY", "decimals": 2, "width": 260}])\nprint(r["value"])',
			"opts": [
				["args[0..1]", "id 字符串与初始金额 double（GDScript float）"],
				["opts.label / hint", "上方字段标签与下方辅助说明文字"],
				["opts.symbol / code", "金额前缀货币符号（默认 \"$\"）与后缀货币代码（如 \"USD\"/\"CNY\"）"],
				["opts.decimals", "小数位数（默认 2，负数记为 0，本封装钳制在 0..18）"],
				["opts.width", "字段宽度（cui_size）"],
				["持久存储与返回值", "存于 ext_structs 的 <id>:double；返回 {changed: bool, value: float(double)}"],
			],
		},
		"multi_select": {
			"intro": "多选下拉在输入框位置展示已选选项的胶囊标签（超出 max_chips 后折叠为 +N 徽标），点击展开带勾选列表的弹出层。可开启 searchable 在列表顶部提供即时过滤搜索框，列表头部带全选/清空操作，右侧提供清空单个标签的 x 按钮。布尔选中数组由扩展跨帧持久保存。",
			"code": 'var r = cui_call("multi_select", ["team_members", ["设计", "研发", "测试", "运营"], [true, false, true, false], {"label": "协作团队", "searchable": true, "icons": ["star", "settings", "check", "user"]}])\nprint(r["indices"], r["selected"])',
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (items)", "选项字符串数组（Array 或 PackedStringArray），自动得到 count"],
				["args[2] (selected)", "初始布尔数组（长度建议与 items 一致，不足补 false）"],
				["opts.label / placeholder / width", "字段标签、空选择占位文本与宽度"],
				["opts.icons", "与 items 对应的图标名数组，不足项自动补空"],
				["opts.searchable / max_chips", "是否开启弹出层搜索框；输入框内最多直接展示的胶囊数（默认 3）"],
				["持久键与返回值", "BoolArray 存于 ext_structs 的 <id>:selected；返回 {changed, selected: Array[bool], indices: Array[int], value: Array[bool]}"],
			],
		},
		"number": {
			"intro": "有界数字输入框右侧内嵌 - / + 步进按钮，键盘上下方向键也可增减（Shift 放大 10 倍）。只有完整且有限的数字草稿才会写入 double 值，非法输入在 Enter 或失焦时回滚为格式化后的接受值，并始终钳制在 min..max 内。",
			"code": 'var r = cui_call("number", ["batch_size", 32.0, 1.0, 512.0, {"label": "批大小", "step": 8.0, "decimals": 0, "suffix": "条", "width": 220}])\nprint(r["value"])',
			"opts": [
				["args[0..3]", "id、初始 double 值、min double、max double（min>max 时封装自动交换）"],
				["opts.label / width", "上方标签与宽度（cui_size，默认约 160 点）"],
				["opts.step", "步进量 double（默认 1）"],
				["opts.decimals", "显示与失焦格式化的小数位数（默认 0，本封装钳制 0..18）"],
				["opts.suffix / disabled", "数值后的弱化单位文字 / 禁用整组控件"],
				["持久存储与返回值", "存于 ext_structs 的 <id>:double；返回 {changed: bool, value: float(double)}"],
			],
		},
		"number_roll": {
			"intro": "数字滚动展示一个已格式化的数字文本（如 \"$64,210\"），当数值变化时只有变化的数字槽位发生滚动动画：数值上升向上滚、下降向下滚，并从左到右错开约 35ms 节拍。前后非数字前后缀（货币符号、单位）保持固定，等宽数字保证宽度稳定。",
			"code": 'var n = 64210\n# 业务数值变化时，下一帧传入新的格式化字符串即可触发滚动\ncui_call("number_roll", ["revenue_figure", "$" + str(n), {"font": "display", "size": 32, "color": "accent"}])',
			"opts": [
				["args[0] (id)", "组件唯一 id，用于跟踪上一次的文本"],
				["args[1] (text)", "已格式化的显示文本（如 \"$64,210\"、\"1.2k\"）"],
				["opts.font / size", "字体角色（默认 body，推荐 display/mono 配 tabular）与字号点数"],
				["opts.color / width / nowrap", "文本颜色（token/Color/#hex）、宽度（cui_size）与单行不换行开关"],
				["返回值", "bool（调用成功执行时为 true）；纯展示组件无选中状态"],
			],
		},
		"option_action": {
			"intro": "option_action 把一行小尺寸分段单选选项（segmented）包进标准井框，并在右侧附带一个工具动作图标按钮。选择分段项返回 CUI_WELL_CHANGED(1)，点击右侧工具按钮返回 CUI_WELL_ACTION(2)，两个标志可能同时置位。适合导出格式加导出按钮、裁剪比例加应用、视图模式加配置等场景。",
			"code": 'var r = cui_call("option_action", ["导出格式", ["PNG", "JPEG", "WebP"], 0, "download", {"tooltip": "立即导出", "value": "有损压缩"}])\nif r["action"]:\n    print("导出当前索引: ", r["index"])',
			"opts": [
				["args[0] (label)", "井框标题（同时作为内部 id 前缀与状态键前缀）"],
				["args[1] (items)", "分段选项字符串数组，自动得到 count"],
				["args[2] (index)", "初始选中分段索引（int）"],
				["args[3] (icon)", "右侧工具按钮图标名（如 \"download\"），传 null 则不显示工具按钮"],
				["opts.tooltip / action_on / action_disabled", "工具按钮悬停提示、按下高亮状态与禁用状态"],
				["opts.value / plain", "标题右侧弱化文本与去掉外框的 plain 模式"],
				["状态键与返回值", "状态键 <label>:index；返回 {flags, changed, action, index, value(=index)}；changed/action 对应标志位 1 和 2"],
			],
		},
		"otp_input": {
			"intro": "一次性验证码输入把 code 拆分到 length 个大方格中（length>=6 时中间自动画一条分组短横线），支持字母与数字输入、退格删除、Ctrl+V 粘贴自动过滤非字母数字。所有格子填满的当帧（包括粘贴把一个完整码替换成另一个完整码）返回 true。内部缓冲固定 16 字节，length 支持 1..12（推荐 4 或 6）。",
			"code": 'var r = cui_call("otp_input", ["login_otp", "4281", 6])\nif r["complete"]:\n    print("验证码已填满: ", r["text"])',
			"opts": [
				["args[0] (id)", "组件唯一 id；tstate 缓冲键为 id + \":otp\"（避免与其它文本组件碰撞）"],
				["args[1] (initial_code)", "首次创建时的初始验证码字符串（可短于 length）"],
				["args[2] (length)", "格子数量 1..12（默认 6；CUI 同样钳制在 1..12）"],
				["交互特性", "点击任意处聚焦整组，从左到右依次填入；Escape 取消焦点；RTL 环境下仍保持从左到右"],
				["返回值", "Dictionary：{changed: bool(=C 返回的填满完成事件), complete: bool(当前字符数==length), text: String, value: String}"],
			],
		},
		"palette_strip": {
			"intro": "色板条把一组颜色渲染成等宽的色带条，悬停或键盘聚焦的色块会平滑加宽并显示 HEX 值，点击色块切换右上角锁图标锁定。右侧洗牌按钮按下后只重随机未锁定的色块（使用 xorshift32 确定性种子推进），同一 seed 序列可复现相同配色结果。",
			"code": 'var r = cui_call("palette_strip", ["品牌色板", ["#7747ff", "#0562ef", "#00864b", "#f3ad20", "#d23286"], [false, true, false, false, false], {"seed": 42, "height": 36}])\nprint(r["colors"], r["locked"])',
			"opts": [
				["args[0] (label)", "井框标题（也是持久色板状态键前缀）"],
				["args[1] (colors)", "初始颜色数组（Color、token 或 \"#rrggbb\" 字符串），最多取前 16 个作为色块数"],
				["args[2] (locked)", "初始锁定布尔数组（不足补 false）"],
				["opts.seed", "初始随机种子整数（默认 20270101）；洗牌后内部种子自动推进"],
				["opts.value / no_shuffle / height / plain", "右侧提示文字、隐藏洗牌按钮、色带高度（默认 32）与去井框模式"],
				["返回值", "Dictionary：{flags, changed, action, colors: Array[Color], locked: Array[bool], value(=colors)}；洗牌同时置 changed 和 action"],
			],
		},
		"password_strength": {
			"intro": "密码强度条接收一个密码字符串，按长度（8、12 字符）和字符种类（大小写兼有、数字、符号）计算 0..4 的强度分，并渲染 4 段圆角条与强度名称（Too short / Weak / Fair / Good / Strong）。它本身不绘制输入框，通常与 input(password=true) 组合，把输入框返回的当前文本每帧传给它。",
			"code": 'var pw = view.input("pwd", {"placeholder": "输入密码", "password": true})\nvar score = cui_call("password_strength", [pw])\nprint("强度分: ", score)',
			"opts": [
				["args[0] (password)", "待评估的密码字符串（明文传入用于即时计算，CUI 不存储该字符串）"],
				["评分规则", "len>=8、len>=12、大小写兼有、含数字、含符号各 +1（不足 8 字符最高 1 分，上限 4 分，空串为 0）"],
				["返回值", "int：当前强度分 0..4（0 最弱/空，4 最强）"],
			],
		},
		"radio_cards": {
			"intro": "卡片单选把若干带标题、说明文字、图标和可选徽章的选择项排成响应式网格，每项右上角（或右缘）有一个单选圆点指示器，选中卡片带强调色边框和浅色背景。网格自动按容器宽度在 1 到 columns 列之间折行，支持方向键在卡片间移动并选中。",
			"code": 'var choices = [\n    {"title": "入门版", "description": "适合个人项目", "icon": "user", "badge": "免费"},\n    {"title": "专业版", "description": "含高级组件与优先支持", "icon": "sparkles", "badge": "推荐"},\n    {"title": "企业版", "description": "私有化部署与定制 SLA", "icon": "shield"}\n]\nvar r = cui_call("radio_cards", ["plan_cards", choices, 1, {"columns": 3}])\nprint(r["index"])',
			"opts": [
				["args[0] (id)", "组件唯一 id（也压入 ID 栈隔离内部卡片 id）"],
				["args[1] (choices)", "字典数组，每项字段：title(必填), description, icon(图标名), badge(小徽章文字)"],
				["args[2] (index)", "初始选中索引（int）"],
				["opts.columns", "每行卡片列数；0 表示不超过 3 项时单列行、超过时 2 列；窄容器自动减列（min_column_width 220）"],
				["状态键与返回值", "状态键 <id>:index（istate）；返回 {index: int, changed: bool}"],
			],
		},
		"radio": {
			"intro": "radio 是单个圆形单选项：当共享的整数值等于本项 option 时圆点为选中态，点击后把共享整数值改成 option 并返回 changed=true。由于 C 签名只有 label 而没有组 id，本封装通过 opts.group 指定同组共享的状态键；同组多个 radio 传同一个 group 字符串即可互斥联动。",
			"code": 'var r1 = cui_call("radio", ["按月付费", 1, 1, {"group": "billing_cycle"}])\nvar r2 = cui_call("radio", ["按年付费", 1, 2, {"group": "billing_cycle", "description": "省 20%"}])\nprint(r2["value"])',
			"opts": [
				["args[0] (label)", "单选项文字（支持 ## 后缀区分同组显示名）"],
				["args[1] (value)", "共享组当前整数值的初始值（仅首次创建时生效）"],
				["args[2] (option)", "本选项代表的整数（点击后写入共享 value）"],
				["opts.group", "同组共享的组名字符串（强烈建议同组显式传入；默认取 label 则各项互不共享）"],
				["opts.description / disabled / indeterminate", "cui_check_opts 通用字段：下方说明文字、禁用与半选外观"],
				["状态键与返回值", "状态键 <group>:radio_value（istate）；返回 {changed, value, option, selected}"], 
			],
		},
		"radio_group": {
			"intro": "radio_group 把一组字符串按纵向列排成一组互斥单选项（内部逐项调用 radio，项间距 10 点），自动压入以 id 命名的作用域避免与其他组冲突。点击任一项更新共享索引并返回 changed=true，无需手动维护数组或逐条传 group。",
			"code": 'var r = cui_call("radio_group", ["notify_channel", ["邮件通知", "短信通知", "站内信"], 0])\nprint("选中通道索引: ", r["index"])',
			"opts": [
				["args[0] (id)", "组唯一 id（压入 cui_push_id 作用域，同时作为状态键前缀）"],
				["args[1] (items)", "选项文字字符串数组（自动得到 count）"],
				["args[2] (index)", "初始选中索引（默认 0）"],
				["状态键与返回值", "状态键 <id>:index（istate）；返回 {index: int, changed: bool}"], 
			],
		},
		"range_slider": {
			"intro": "双头区间滑块在同一轨道上放置两个不会交叉的滑块分别控制 lo 和 hi。Tab 只聚焦一次整个滑块，Space 在两个滑块之间切换键盘控制对象，方向键移动当前滑块。上方标题右侧自动显示 \"lo – hi\" 读数。",
			"code": 'var r = cui_call("range_slider", ["价格区间", 25.0, 75.0, 0.0, 100.0])\nprint(r["lo"], r["hi"])',
			"opts": [
				["args[0] (label)", "标题文字（默认右端显示区间读数）"],
				["args[1..2] (lo, hi)", "初始下限与上限浮点数（仅首次创建持久状态时生效）"],
				["args[3..4] (min, max)", "最小值与最大值浮点数（max<=min 时按 min+1 处理）"],
				["状态键", "<label>:lo 与 <label>:hi（fstate）"],
				["返回值", "Dictionary：{changed: bool, lo: float, hi: float, value: [lo, hi]}"],
			],
		},
		"rating": {
			"intro": "星级评分渲染一排金色五角星（最多 16 颗，默认 5 颗），悬停时从第一颗到当前颗都有暖色预览高亮，点击第 k 颗星设为 k+1 分并带轻微弹跳动效；再次点击已选中的同一颗星则清零为 0。",
			"code": 'var r = cui_call("rating", ["product_stars", 4, 5])\nprint("当前评分: ", r["value"])',
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (value)", "初始星数整数（0 表示未评分）"],
				["args[2] (max)", "星星总数（<=0 默认 5，CUI 内部限制最大 16）"],
				["状态键与返回值", "状态键 <id>:value（istate）；返回 {changed: bool, value: int}"],
			],
		},
		"ratio_slider": {
			"intro": "占比滑块把一根横向长条按比例分成两个命名区域（如 \"代码 / 预览\"、\"图片 / 文字\"），拖动中间手柄调整两部分百分比分配。分割位置会受两侧文字最小可读宽度约束，不会把某一部分挤没；支持方向键按 step 微调。",
			"code": 'var r = cui_call("ratio_slider", ["代码", "预览", 0.4, {"tone": "accent", "width": 520, "height": 56}])\nprint("第一部分占比: ", r["value"])',
			"opts": [
				["args[0..1] (first, second)", "左右两部分的名称文字（参与内部 id 哈希与最小宽度计算）"],
				["args[2] (ratio)", "第一部分初始占比（0..1 浮点，建议 0.5）"],
				["opts.tone", "第一部分主题色调：\"accent\"/\"info\"/\"success\"/\"warning\"/\"danger\" 等（默认 neutral 时映射为 accent）"],
				["opts.step / height / width / disabled", "方向键步进比例（默认 0.01）、条高（默认 52）与宽度（默认 fill）"],
				["状态键与返回值", "状态键 <first>:<second>:ratio（fstate）；返回 {changed: bool, value: float(0..1)}"],
			],
		},
		"reactions": {
			"intro": "表情回应是一排圆角胶囊，每个胶囊包含图标与滚动翻页数字计数。点击胶囊翻转当前用户的 active 状态：点亮时计数加 1 并高亮胶囊边框与图标，取消时减 1（最低为 0）并带弹性缩放反馈。各胶囊的 count 和 active 由扩展按 id 跨帧持久保存，返回更新后的完整数组。",
			"code": 'var r = cui_call("reactions", ["msg_reactions", [{"icon": "heart", "count": 12, "active": false}, {"icon": "star", "count": 5, "active": true}, {"icon": "zap", "count": 2, "active": false}]])\nif r["changed"]:\n    print("变化项: ", r["index"], r["items"][r["index"]])',
			"opts": [
				["args[0] (id)", "组件唯一 id（同一 id 的多胶囊各自持久保存计数与点亮状态）"],
				["args[1] (items)", "字典数组 [{icon: 图标名, count: 初始计数 int, active: 初始点亮 bool}, ...]；count 由数组长度决定"],
				["返回值", "Dictionary：{changed: bool(是否有项被切换), index: int(变化项索引，无则 -1，同时放在 value), items: Array[Dictionary(更新后 icon/count/active)]}"],
			],
		},
		"ruler_slider": {
			"intro": "标尺滑块像一把会滚动的刻度卷尺：中心红色/强调色三角指针固定不动，拖动下方刻度带（或滚轮、方向键）让数值从指针下经过。刻度带支持惯性滑动并按 step 对齐取整，Shift+方向键一次移动 major_every 个步长。",
			"code": 'var r = cui_call("ruler_slider", ["体重", 68.5, 0.0, 200.0, {"step": 0.5, "major_every": 10, "unit": "kg", "format": "%.1f", "width": 520}])\nprint(r["value"])',
			"opts": [
				["args[0] (label)", "上方弱化标签文字（可用 ## 后缀区分）"],
				["args[1..3]", "初始 value、min、max 浮点数（max<=min 时取 min+1）"],
				["opts.step / spacing / major_every", "刻度步长（默认 1）、相邻刻度像素间距（默认 9）、长刻度间隔（默认 10）"],
				["opts.format / unit / width", "大刻度与顶部大字号数值的 printf 格式（默认 \"%.0f\"）、单位后缀与宽度"],
				["状态键与返回值", "状态键 <label>:value（fstate）；返回 {changed: bool, value: float}"],
			],
		},
		"scrub": {
			"intro": "拖拽数值框（scrub）是 3D/设计软件属性面板常见的紧凑字段：在标签上水平左右拖动连续改值（Shift 精度缩小 10 倍），单击则原地展开输入框直接键入精确数值（Esc 取消、Enter 提交），键盘方向键同样支持步进。",
			"code": 'var r = cui_call("scrub", ["不透明度##scrub_op", 0.8, 0.0, 1.0, {"step": 0.01, "format": "%.2f", "suffix": "", "icon": "eye", "width": 180}])\nprint(r["value"])',
			"opts": [
				["args[0] (label)", "字段左侧标签文字（支持 ## 后缀）"],
				["args[1..3]", "初始 value、min、max 浮点数"],
				["opts.step / format", "每次拖动/按键步进值（默认 (max-min)/100）与 printf 格式（默认 \"%.0f\"）"],
				["opts.suffix / icon / width", "数值后弱化后缀（如 \"px\"）、前置图标名（设置后替代左侧 label 显示）与宽度（默认约 160）"],
				["状态键与返回值", "状态键 <label>:value（fstate）；返回 {changed: bool, value: float}"],
			],
		},
		"seed_field": {
			"intro": "随机种子字段在井框内展示 10 位种子数字、当前模式文字（random/fixed）与骰子按钮。未锁定状态下点击骰子会生成一个新的 10 位种子，并让每一位数字像老虎机一样错峰滚动到新数字；点击锁图标切换锁定状态，锁定后骰子禁用。",
			"code": 'var r = cui_call("seed_field", ["世界种子", 123456789, false, {"random_text": "随机", "fixed_text": "已锁定"}])\nprint(r["seed"], r["locked"], r["action"])',
			"opts": [
				["args[0] (label)", "井框标题（也是持久状态键前缀）"],
				["args[1] (seed)", "初始种子无符号整数（GDScript int，转为 uint32_t 存储）"],
				["args[2] (locked)", "初始锁定布尔值；locked 指针在本封装中始终提供，因此锁按钮始终可切换"],
				["opts.random_text / fixed_text / value / plain", "解锁与锁定态模式文字（默认 random/fixed）、右侧显示文本与去井框开关"],
				["返回值", "Dictionary：{flags, changed, action, seed: int, locked: bool, value(=seed)}；掷骰同时置 changed 与 action"],
			],
		},
		"segmented": {
			"intro": "分段选择器把一组互斥选项放进圆角条形容器，选中项背后有一个平滑移动的滑块指示器。支持纯文字、图标或图标加文字，可用 full_width 撑满父容器宽度；键盘聚焦后左右方向键在选项间移动。count 最多取前 32 项。",
			"code": 'var r = cui_call("segmented", ["view_mode", ["列表", "网格", "图表"], 0, {"icons": ["menu", "dashboard", "chart_bar"], "size": "md"}])\nprint(r["index"])',
			"opts": [
				["args[0] (id)", "组件唯一 id（也是内部 segment 控件 id）"],
				["args[1] (items)", "选项字符串数组，自动得到 count"],
				["args[2] (index)", "初始选中索引（int，自动钳制 0..count-1）"],
				["opts.size", "控件尺寸：\"sm\" / \"md\"（默认）/ \"lg\""],
				["opts.full_width / icons", "是否拉伸填满父宽度；与 items 对应的图标名数组（图标按项索引取，缺失补空）"],
				["状态键与返回值", "状态键 <id>:index（istate）；返回 {index: int, changed: bool}"],
			],
		},
		"shortcut_recorder": {
			"intro": "快捷键录制器是一个焦点按钮：点击（或聚焦后按 Enter/Space）进入录制态，红色脉冲圆点闪烁并暂时挂起应用级快捷键，用户按下组合键即写入 cui_key_combo 并返回 true；按 Esc 或点外部取消录制，按 Backspace/Delete 清空绑定。本页同时合并封装非绘制查询工具 shortcut（检测某组合键本帧是否按下）与 shortcut_label（生成平台本地化按键文案）。",
			"code": 'var r = cui_call("shortcut_recorder", ["save_shortcut", {"mods": "ctrl", "key": KEY_S}, {"placeholder": "点击录制快捷键", "width": 240}])\nvar label = cui_call("shortcut_label", [{"mods": "ctrl+shift", "key": KEY_P}])\nvar hit = cui_call("shortcut", ["ctrl", KEY_S])\nprint(r["label"], label, hit)',
			"opts": [
				["shortcut_recorder args[0..1]", "id 字符串与初始组合键 Dictionary {mods, key}（也接受 [mods, key] 数组）"],
				["组合键表示", "mods 可为 CUI_MOD_* 位掩码整数（Shift=1, Ctrl=2, Alt=4, Super=8）或字符串如 \"ctrl+shift\"、数组 [\"ctrl\", \"shift\"]；key 可为 Godot Key 常量（KEY_K/KEY_S/KEY_F1 等）或字符串（\"K\"、\"Enter\"）"],
				["shortcut_recorder opts", "placeholder（未录制且组合为空时提示文本）与 width（cui_size）"],
				["shortcut_recorder 返回", "Dictionary：{changed, value: label 文本, label: String, mods: int, key: int(CUI cui_key 枚举值)}"],
				["shortcut(mods, key)", "查询组合键本帧是否按下（要求 ready_ui，不消费按键；建议放在组件绘制之前调用），返回 bool"],
				["shortcut_label(combo) 或 (key, mods)", "返回 String，立即拷贝自帧内存，可安全保存到 GDScript 字符串"],
				["状态存储", "录制结果存于 ext_structs 的 <id>:combo"],
			],
		},
		"speed_dial": {
			"intro": "speed_dial 是一个 52px 圆形主按钮，点击后向指定方向展开一列圆形动作按钮与文字气泡，图标在主按钮加号与关闭叉之间平滑切换。点击任一动作项返回该项索引（0..count-1）并收起面板；按 Esc 或点击外部关闭。count 最多 16。",
			"code": 'var r = cui_call("speed_dial", ["fab_create", [{"icon": "pencil", "label": "写笔记"}, {"icon": "image", "label": "传图片"}], {"icon": "plus", "placement": "bottom_end", "tooltip": "新建"}])\nif r >= 0:\n    print("执行动作索引: ", r)',
			"opts": [
				["args[0] (id)", "主按钮唯一 id"],
				["args[1] (actions)", "动作字典数组 [{icon: 图标名, label: 气泡文字}, ...]（最多 16 项）"],
				["opts.icon / tooltip", "主按钮关闭态图标（默认 plus）与未展开时的 tooltip"],
				["opts.placement", "展开方位：默认 C 的 TOP_END；常用 \"bottom_end\"、\"bottom_start\"、\"top_end\" 或全部 CUI_PLACE_* 名/整数"],
				["返回值", "int：-1 表示本帧未选中动作（或 guard 未就绪），0..count-1 表示被点击的 action 下标"],
			],
		},
		"split_button": {
			"intro": "分裂按钮把主按钮和右侧小箭头下拉按钮无缝拼接在一起：点击左半部分立即执行主操作，点击右半箭头（或键盘方向下键）弹出带可选图标的更多操作菜单。菜单项用稳定序号 id 保证键盘 Enter 选择正确项。",
			"code": 'var r = cui_call("split_button", ["导出", ["导出 PDF", "导出 PNG", "复制链接"], {"icon": "download", "variant": "primary", "item_icons": ["file", "image", "link"]})\nif r == 0:\n    print("主按钮") # 0=主按钮\nelif r > 0:\n    print("菜单项下标: ", r - 1)',
			"opts": [
				["args[0] (label)", "主按钮文字（同时决定组 id 与弹出层 id）"],
				["args[1] (items)", "下拉菜单文字数组，自动得到 count"],
				["opts.variant / size / icon / disabled", "按钮变体（默认 primary）、尺寸、主按钮图标与禁用开关"],
				["opts.item_icons", "与 items 一一对应的菜单项图标名数组（长度不足自动补空，未传则不显示图标）"],
				["返回值", "int：-1 本帧无动作，0 主按钮被点击，1+k 第 k 个菜单项被点击（k 从 0 起）"],
			],
		},
		"status_button": {
			"intro": "状态按钮在空闲、忙碌、成功、失败四种状态间做交叉淡入淡出与宽度弹性形变：忙碌态带旋转 spinner，成功态文字变绿（主按钮变体时整块变绿），失败态变为危险红。只有在 CUI_STATUS_IDLE(0) 状态下的点击才返回 true，业务层收到点击后把状态推进为 busy 即可。",
			"code": 'var r = cui_call("status_button", ["同步云端", 0, {"busy_label": "同步中", "success_label": "已同步", "error_label": "同步失败", "icon": "refresh"}])\n# status 也可直接传字符串 \"idle\"/\"busy\"/\"success\"/\"error\"\nif r:\n    print("开始异步任务")',
			"opts": [
				["args[0] (label)", "idle 状态按钮文字（同时作为内部 id）"],
				["args[1] (status)", "当前状态：整数 0..3 或字符串 \"idle\" / \"busy\" / \"success\" / \"error\""],
				["opts.busy_label / success_label / error_label", "三态对应文案（busy 默认 label+\"…\"，success 默认 \"Done\"，error 默认 \"Failed\"）"],
				["opts.icon / variant / size", "idle 态图标（busy 态自动换 spinner）、按钮变体（默认 primary）与尺寸"],
				["返回值", "bool：仅在 idle 状态被点击且未禁用时为 true"],
			],
		},
		"step_slider": {
			"intro": "档位滑块只停在 min..max 之间的整数档位上（含两端共 max-min+1 档），轨道画出每个档位的圆点刻度。可通过 labels 数组为每一档指定右侧显示的名称文字（如 流畅/均衡/高清/原画），也可在右侧挂工具按钮。",
			"code": 'var r = cui_call("step_slider", ["渲染质量", 1, 0, 3, {"labels": ["低", "中", "高", "极致"], "tool": "settings", "tool_tooltip": "自定义"}])\nprint(r["value"])',
			"opts": [
				["args[0] (label)", "井框标题（同时作为内部 id 与状态键前缀）"],
				["args[1..3] (value, min, max)", "初始整数值与整数范围；若 max<=min 自动按 max=min+1 计算档位数"],
				["opts.labels", "档位名称字符串数组：仅当数组长度 >= (max-min+1) 时才传给 CUI（防止越界读取），否则用 format 显示数字"],
				["opts.format / value", "数值 printf 格式（默认 \"%d\"）或右侧固定文本"],
				["opts.tool / tool_tooltip / tool_on / plain / disabled", "工具按钮图标名与提示、按下态、去井框与禁用"],
				["状态键与返回值", "状态键 <label>:value（istate）；返回 {flags, changed, action, value: int(当前档位值)}"],
			],
		},
		"tag_input": {
			"intro": "标签输入框把已提交的标签显示为带 x 删除按钮的圆角胶囊，并内嵌一个无边框打字区域。输入逗号可一次批量提交多个标签（中文逗号请先替换为英文逗号），按 Enter 提交当前草稿，输入为空时按 Backspace 删除最后一个标签，点胶囊上的 x 单独移除。buf 持久保存在 tstate 中。",
			"code": 'var r = cui_call("tag_input", ["article_tags", "Godot, CUI", {"label": "文章标签", "placeholder": "输入标签后回车", "max_tags": 6, "width": 480}])\nif r["changed"]:\n    print("标签串: ", r["text"])',
			"opts": [
				["args[0] (id)", "组件唯一 id，同时作为 tstate 缓冲键（可用 view.get_ui_state(id) 读回）"],
				["args[1] (initial_text)", "初始标签串（英文逗号分隔）；opts.text 优先于它"],
				["opts.cap / opts.text", "缓冲字节容量（默认 4096）与初始文本"],
				["opts.label / placeholder", "外框上方标签与空列表时的占位提示"],
				["opts.max_tags / width", "最大标签数（含批量逗号提交，逐个检查上限；0 表示不限）与整体宽度"],
				["返回值", "Dictionary：{changed: bool, text: String}（buf 内以逗号分隔的标签串）"],
			],
		},
		"time_dial": {
			"intro": "时钟表盘顶部显示大号时:分读数（点击可切换正在设置的部分），下方圆盘上拖动指针先选小时、松手后自动切到分钟模式。外圈数字为 1..12，内圈小数字对应 0/13..23 的 24 小时制。hour 始终保存在 0..23，minute 在 0..59。",
			"code": 'var r = cui_call("time_dial", ["alarm_dial", 7, 30, 220.0])\nprint(r["value"], r["hour"], r["minute"])',
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1..2] (hour, minute)", "初始小时（0..23）与分钟（0..59）整数"],
				["args[3] (size)", "圆形表盘直径点数（<=0 时 CUI 默认 248）"],
				["状态键", "<id>:hour 与 <id>:minute（istate）"],
				["返回值", "Dictionary：{changed: bool, hour: int, minute: int, value: String(\"HH:MM\" 格式文本)}"],
			],
		},
		"time_picker": {
			"intro": "时间选择器是一个带时钟图标的下拉字段，点击弹出两列（或 12 小时制三列含 AM/PM）可滚动时间列表，顶部和底部带渐隐遮罩。twelve_hour: true 时字段显示 \"2:30 PM\"，但内部 hour 始终保持 0..23。",
			"code": 'var r = cui_call("time_picker", ["meeting_time", 14, 30, {"label": "会议时间", "twelve_hour": false, "minute_step": 5, "width": 220}])\nprint(r["value"])',
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1..2] (hour, minute)", "初始小时（0..23）与分钟（0..59）整数"],
				["opts.label / width", "字段上方标签与字段宽度（cui_size）"],
				["opts.twelve_hour / minute_step", "是否显示 12 小时 AM/PM 格式；分钟列步进间隔（默认 5）"],
				["状态键与返回值", "状态键 <id>:hour 与 <id>:minute（istate）；返回 {changed, hour, minute, value: \"HH:MM\"}（value 始终 24 小时制文本）"],
			],
		},
		"toggle_group": {
			"intro": "切换按钮组把一组开关式按钮放进同一个带边框的圆角容器，可传入图标数组并在 icon_only: true 时只显示图标（标签作为 tooltip）。默认每个按钮独立翻转布尔值；设置 exclusive: true 后变为互斥单选行为（点击一个打开它并关闭其余，注意点击已打开项也会保留它）。最多处理前 32 项。",
			"code": 'var r = cui_call("toggle_group", ["text_marks", ["重点", "收藏", "锁定"], [true, false, false], {"icons": ["star", "bookmark", "lock"], "size": "md"}])\nprint(r["values"])',
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (labels)", "按钮文字数组（icons 缺项回退显示文字），自动得到 count（内部上限 32）"],
				["args[2] (values)", "初始布尔数组（也可传单个 bool 统一填充）"],
				["opts.icons / icon_only", "每项图标名数组；icon_only 为 true 时只画图标并隐藏文字标签"],
				["opts.exclusive / size", "互斥单选模式开关；尺寸 \"sm\"/\"md\"/\"lg\""],
				["返回值", "Dictionary：{changed: bool, value: Array[bool], values: Array[bool]}（value 与 values 相同）"],
			],
		},
		"wheel_picker": {
			"intro": "滚轮选择器是一个 3D 圆柱鼓轮，选中项落在中央圆角高亮带内，上下文字按弧度弯曲排列并在上下边缘渐隐。支持上下拖动惯性滚动、鼠标滚轮、键盘上下方向键以及 loop 无限循环回绕。",
			"code": 'var months = ["一月", "二月", "三月", "四月", "五月", "六月"]\nvar r = cui_call("wheel_picker", ["month_wheel", months, 2, {"rows": 5, "width": 120, "loop": true}])\nprint(months[r["index"]])',
			"opts": [
				["args[0] (id)", "组件唯一 id"],
				["args[1] (items)", "选项字符串数组（不能为空，否则 CUI 直接返回 false）"],
				["args[2] (index)", "初始选中索引（自动钳制 0..count-1）"],
				["opts.rows / width", "可见行数（自动向上凑成奇数使选中项居中，默认 5）与鼓轮宽度（默认 84）"],
				["opts.loop / join_left / join_right", "循环滚动、左侧选择带直角拼接与右侧选择带直角拼接"],
				["状态键与返回值", "状态键 <id>:index（istate）；返回 {index: int, changed: bool}（仅 index 与 changed，无 value 键）"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	view.column_begin({"width": 560, "gap": 12, "align": "start"})
	match page_id:
		"aspect_picker":
			var r = view.cui_call("aspect_picker", ["导出画幅##demo_forms_aspect_main", 3, {"custom": true, "custom_label": "自定义", "base": 1080}])
			var r2 = view.cui_call("aspect_picker", ["社媒封面##demo_forms_aspect_custom", 0, {"ratios": [{"w": 1, "h": 1, "label": "1:1"}, {"w": 16, "h": 9}, {"w": 4, "h": 3, "label": "4:3"}], "base": -1}])
			view.muted("内置比例选中: " + str(r["index"]) + " · 自定义比例索引: " + str(r2["index"]))
		"avatar_upload":
			var r = view.cui_call("avatar_upload", ["demo_forms_avatar_main", "林晓", 0, 88])
			view.secondary("把图片文件拖到头像素或点击头像（点击返回浏览请求）")
			view.muted("result=" + str(r["result"]) + " · changed=" + str(r["changed"]) + " · clicked=" + str(r["clicked"]))
		"button_group":
			view.label("视图缩放工具组")
			var b0 = view.cui_call("button_group_begin", [])
			view.button("缩小", {"variant": "secondary"})
			view.button("100%", {"variant": "secondary"})
			view.button("放大", {"variant": "secondary"})
			var e0 = view.cui_call("button_group_end", [])
			view.gap(4)
			var b1 = view.cui_call("button_group_begin", [])
			view.button("加粗", {"variant": "outline"})
			view.button("斜体", {"variant": "outline"})
			view.button("下划线", {"variant": "outline"})
			var e1 = view.cui_call("button_group_end", [])
			view.muted("配对结果: " + str(b0 and e0 and b1 and e1))
			view.muted("button_group_begin 与 button_group_end 成对调用，未手动 end 时帧末自动闭合。")
		"chip":
			view.label("选择你关注的方向")
			view.row_begin({"width": 560, "gap": 8, "wrap": true})
			var labels = ["视觉设计", "游戏开发", "工具链", "插件生态"]
			var icons = ["star", "sparkles", "settings", "zap"]
			var states = []
			for i in labels.size():
				var r = view.cui_call("chip", [labels[i] + "##demo_forms_chip_" + str(i), i == 0, {"icon": icons[i]}])
				states.append(r["selected"])
			view.row_end()
			view.muted("当前选中状态: " + str(states))
		"color_picker":
			var r = view.cui_call("color_picker", ["demo_forms_color_main", Color(0.47, 0.28, 1.0, 1.0)])
			var col: Color = r["value"]
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			view.label("主题强调色")
			view.badge("#" + col.to_html(false).to_upper(), {"tone": "accent"})
			view.row_end()
			view.muted("changed=" + str(r["changed"]) + "（点击上方色条展开 HSV 取色面板）")
		"confirm_button":
			var r = view.cui_call("confirm_button", ["删除项目##demo_forms_confirm_main", {"confirm_label": "再次点击永久删除", "icon": "trash", "variant": "secondary", "timeout": 3.5}])
			if r:
				_confirm_count += 1
			view.muted("已确认执行次数: " + str(_confirm_count) + "（首次点击进入待发确认态）")
		"copy_button":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			view.code("git clone https://example.com/cui.git")
			var r = view.cui_call("copy_button", ["demo_forms_copy_main", "git clone https://example.com/cui.git"])
			view.row_end()
			if r:
				_copy_count += 1
			view.muted("点击次数: " + str(_copy_count) + "（文本已写入系统剪贴板，悬停图标查看 Copied 提示）")
		"fader":
			view.row_begin({"width": 560, "gap": 28, "align": "start"})
			var a = view.cui_call("fader", ["demo_forms_fader_a", -6.0, -60.0, 6.0, {"label": "主声道", "unit": "dB", "length": 170, "ticks": [-60, -36, -18, -12, -6, 0, 6], "meter": [0.55], "meter_channels": 1}])
			var b = view.cui_call("fader", ["demo_forms_fader_b", -12.0, -60.0, 6.0, {"label": "人声", "unit": "dB", "length": 170, "step": 0.5}])
			var c = view.cui_call("fader", ["demo_forms_fader_c", 0.65, 0.0, 1.0, {"label": "混响", "format": "%.2f", "length": 170}])
			view.row_end()
			var h = view.cui_call("fader", ["demo_forms_fader_h", 32.0, 0.0, 100.0, {"label": "横向电平", "horizontal": true, "length": 320, "unit": "%"}])
			view.muted("主声道=" + "%.1f" % a["value"] + " · 人声=" + "%.1f" % b["value"] + " · 混响=" + "%.2f" % c["value"] + " · 横向=" + "%.0f" % h["value"])
		"gradient_slider":
			var hue = view.cui_call("gradient_slider", ["色相##demo_forms_grad_hue", 210.0, 0.0, 360.0, {"swatch": true}])
			var temp = view.cui_call("gradient_slider", ["色温##demo_forms_grad_temp", 5600.0, 2000.0, 10000.0, {"track": "temperature", "swatch": true}])
			var op = view.cui_call("gradient_slider", ["不透明度##demo_forms_grad_op", 68.0, 0.0, 100.0, {"track": "opacity", "color": "#7747ff", "tool": "settings", "tool_tooltip": "高级颜色设置", "swatch": true}])
			var custom = view.cui_call("gradient_slider", ["自定义渐变##demo_forms_grad_custom", 0.4, 0.0, 1.0, {"stops": [{"pos": 0.0, "color": "#ff3366"}, {"pos": 0.5, "color": "#ffd166"}, {"pos": 1.0, "color": "#06d6a0"}], "swatch": true, "format": "%.2f"}])
			view.muted("色相 " + "%.0f" % hue["value"] + "° · 色温 " + "%.0f" % temp["value"] + "K · 不透明度 " + "%.0f" % op["value"] + "% · 工具点击=" + str(op["action"]))
		"histogram_slider":
			var r = view.cui_call("histogram_slider", ["曝光直方图区间##demo_forms_hist_main", [3, 6, 12, 19, 28, 36, 42, 40, 33, 26, 18, 12, 9, 7, 5, 3], 20.0, 72.0, 0.0, 100.0, {"height": 68, "format": "%.0f"}])
			view.muted("当前选中曝光区间: %.1f – %.1f" % [r["lo"], r["hi"]])
		"hold_button":
			var r = view.cui_call("hold_button", ["按住清空回收站##demo_forms_hold_main", {"duration": 1.3, "icon": "trash", "variant": "danger"}])
			if r:
				_hold_count += 1
			view.muted("持续按住约 1.3 秒触发一次；已成功触发次数: " + str(_hold_count))
		"inline_edit":
			var r = view.cui_call("inline_edit", ["demo_forms_inline_title", "点击这行文字直接修改标题", {"placeholder": "未命名文档", "font": "medium", "size": 17, "width": 380}])
			view.secondary("提交后的标题内容: " + str(r["text"]))
			view.muted("result=" + str(r["result"]) + "（1 表示提交时文本有变化；Esc 取消修改）")
		"knob":
			view.row_begin({"width": 560, "gap": 22, "align": "start"})
			var pan = view.cui_call("knob", ["demo_forms_knob_pan", 0.0, -1.0, 1.0, {"label": "声像 Pan", "size": 64, "bipolar": true, "format": "%.2f"}])
			var freq = view.cui_call("knob", ["demo_forms_knob_freq", 440.0, 20.0, 20000.0, {"label": "频率", "unit": "Hz", "size": 64, "log_scale": true, "color": "accent"}])
			var gain = view.cui_call("knob", ["demo_forms_knob_gain", 6.0, -24.0, 24.0, {"label": "增益", "unit": "dB", "size": 64, "step": 0.5}])
			view.row_end()
			view.muted("Pan=" + "%.2f" % pan["value"] + " · Freq=" + "%.0f" % freq["value"] + "Hz · Gain=" + "%.1f" % gain["value"] + "dB")
		"money_input":
			var r = view.cui_call("money_input", ["demo_forms_money_main", 12800.5, {"label": "结算金额", "symbol": "¥", "code": "CNY", "decimals": 2, "width": 280, "hint": "失焦自动添加千分位分隔符"}])
			var usd = view.cui_call("money_input", ["demo_forms_money_usd", 99.0, {"label": "外币金额", "symbol": "$", "code": "USD", "decimals": 2, "width": 280}])
			view.muted("人民币: " + str(r["value"]) + " · 美元: " + str(usd["value"]))
		"multi_select":
			var r = view.cui_call("multi_select", ["demo_forms_ms_main", ["视觉设计", "客户端研发", "服务端研发", "质量保证", "产品运营", "社区支持"], [true, true, false, false, false, false], {"label": "参与团队", "placeholder": "选择团队", "searchable": true, "max_chips": 3, "width": 380, "icons": ["star", "settings", "zap", "check", "user", "heart"]}])
			view.muted("已选下标: " + str(r["indices"]) + " · 共 " + str(r["indices"].size()) + " 项")
		"number":
			var r = view.cui_call("number", ["demo_forms_num_int", 32.0, 0.0, 256.0, {"label": "最大并发任务", "step": 4.0, "decimals": 0, "width": 240, "suffix": "个"}])
			var r2 = view.cui_call("number", ["demo_forms_num_dec", 1.25, 0.0, 10.0, {"label": "缩放倍率", "step": 0.25, "decimals": 2, "width": 240, "suffix": "x"}])
			view.muted("并发数=" + str(r["value"]) + " · 倍率=" + "%.2f" % r2["value"])
		"number_roll":
			view.row_begin({"width": 560, "gap": 16, "align": "center"})
			if view.button("模拟行情刷新", {"variant": "secondary"}):
				_roll_value = 18000 + (Time.get_ticks_msec() % 82000)
			var rolled = view.cui_call("number_roll", ["demo_forms_roll_price", "$" + str(_roll_value), {"font": "display", "size": 34, "color": "accent"}])
			view.muted("绘制状态: " + str(rolled))
			view.row_end()
			view.muted("点击左侧按钮改变数值，观察只有变化的数位错峰滚动，$ 前缀保持不动。")
		"option_action":
			var r = view.cui_call("option_action", ["导出分辨率##demo_forms_opt_main", ["1x", "2x", "3x", "4x"], 1, "download", {"tooltip": "按所选分辨率导出", "value": "PNG"}])
			if r["action"]:
				view.secondary("已触发导出动作，当前倍率下标: " + str(r["index"]))
			else:
				view.muted("当前倍率下标: " + str(r["index"]) + "（右侧按钮可独立触发 action）")
		"otp_input":
			var r = view.cui_call("otp_input", ["demo_forms_otp_main", "4281", 6])
			var short_otp = view.cui_call("otp_input", ["demo_forms_otp_short", "", 4])
			view.muted("6 位验证码: " + str(r["text"]) + "（满格事件=" + str(r["complete"]) + "） · 4 位验证码: " + str(short_otp["text"]))
		"palette_strip":
			var r = view.cui_call("palette_strip", ["品牌色板##demo_forms_palette_main", ["#7747ff", "#0562ef", "#00864b", "#f3ad20", "#d23286"], [false, true, false, false, false], {"seed": 42, "height": 38, "value": "点击色块锁定/解锁"}])
			var hexes = []
			for c in r["colors"]:
				var cc: Color = c
				hexes.append("#" + cc.to_html(false).to_upper())
			view.muted("色板: " + str(hexes) + " · 锁定: " + str(r["locked"]))
		"password_strength":
			var pw = view.input("demo_forms_pw_input", {"label": "账户密码", "password": true, "placeholder": "输入密码实时评估强度", "width": 340, "text": "Abcdef12"})
			var score = view.cui_call("password_strength", [pw])
			view.muted("强度得分: " + str(score) + " / 4（尝试增减小写字母、数字与符号）")
		"radio_cards":
			var choices = [
				{"title": "免费版", "description": "适合个人学习与小型演示项目", "icon": "user"},
				{"title": "专业版", "description": "解锁全部高级控件与商业授权", "icon": "sparkles", "badge": "推荐"},
				{"title": "团队版", "description": "多席位协作与专属技术支持", "icon": "users"},
			]
			var r = view.cui_call("radio_cards", ["demo_forms_radio_cards_main", choices, 1, {"columns": 3}])
			view.muted("当前套餐索引: " + str(r["index"]))
		"radio":
			var r0 = view.cui_call("radio", ["标准配送##demo_forms_radio_0", 1, 0, {"group": "demo_forms_radio_ship", "description": "免运费，预计 3-5 天送达"}])
			var r1 = view.cui_call("radio", ["加急配送##demo_forms_radio_1", 1, 1, {"group": "demo_forms_radio_ship", "description": "次日达，运费 ¥15"}])
			var r2 = view.cui_call("radio", ["门店自提##demo_forms_radio_2", 1, 2, {"group": "demo_forms_radio_ship", "description": "下单后 2 小时可自提"}])
			view.muted("共享配送方式值: " + str(r0["value"]) + "（互斥状态键 group=demo_forms_radio_ship）")
			var _unused_r = [r1["selected"], r2["selected"]]
		"radio_group":
			var items = ["邮件通知", "短信通知", "站内信通知", "暂不接收通知"]
			var r = view.cui_call("radio_group", ["demo_forms_rg_main", items, 1])
			var idx = clampi(int(r["index"]), 0, items.size() - 1)
			view.muted("当前选择: " + str(items[idx]) + "（索引 " + str(idx) + "）")
		"range_slider":
			var r = view.cui_call("range_slider", ["价格筛选区间##demo_forms_range_main", 25.0, 78.0, 0.0, 100.0])
			view.muted("下限=" + "%.1f" % r["lo"] + " · 上限=" + "%.1f" % r["hi"] + "（聚焦后按 Space 切换键盘控制的滑块）")
		"rating":
			var r = view.cui_call("rating", ["demo_forms_rating_main", 4, 5])
			view.muted("本次评分: " + str(r["value"]) + " 星（再次点击当前星可清零）")
		"ratio_slider":
			var r = view.cui_call("ratio_slider", ["代码", "预览", 0.4, {"tone": "accent", "width": 560, "height": 60, "step": 0.02}])
			view.muted("分割占比: " + "%.0f%%" % (r["value"] * 100.0))
		"reactions":
			var r = view.cui_call("reactions", ["demo_forms_reactions_main", [{"icon": "heart", "count": 24, "active": false}, {"icon": "star", "count": 9, "active": true}, {"icon": "zap", "count": 6, "active": false}, {"icon": "sparkles", "count": 11, "active": false}]])
			var total = 0
			for it in r["items"]:
				total += int(it["count"])
			view.muted("累计回应数: " + str(total) + " · 最近变化下标: " + str(r["index"]))
		"ruler_slider":
			var r = view.cui_call("ruler_slider", ["目标重量##demo_forms_ruler_main", 68.5, 0.0, 200.0, {"step": 0.5, "major_every": 10, "spacing": 10, "unit": "kg", "format": "%.1f", "width": 520}])
			view.muted("读数: " + "%.1f" % r["value"] + " kg（拖动刻度带、滚轮或方向键调节）")
		"scrub":
			view.row_begin({"width": 560, "gap": 16})
			var a = view.cui_call("scrub", ["宽度##demo_forms_scrub_w", 320.0, 16.0, 1920.0, {"suffix": "px", "width": 220}])
			var b = view.cui_call("scrub", ["不透明度##demo_forms_scrub_op", 0.75, 0.0, 1.0, {"step": 0.01, "format": "%.2f", "suffix": "α", "icon": "eye", "width": 200}])
			view.row_end()
			view.muted("宽=" + "%.0f" % a["value"] + "px · 不透明度=" + "%.2f" % b["value"] + "（左右拖动标签或单击输入数值）")
		"seed_field":
			var r = view.cui_call("seed_field", ["世界生成种子##demo_forms_seed_main", 428193762, false, {"random_text": "random", "fixed_text": "locked"}])
			view.muted("当前种子=" + str(r["seed"]) + " · 锁定=" + str(r["locked"]) + " · changed=" + str(r["changed"]))
		"segmented":
			var r = view.cui_call("segmented", ["demo_forms_seg_main", ["列表", "网格", "统计"], 1, {"icons": ["menu", "dashboard", "chart_bar"]}])
			var r2 = view.cui_call("segmented", ["demo_forms_seg_full", ["全部", "进行中", "已完成"], 0, {"full_width": true, "size": "sm"}])
			view.muted("视图索引=" + str(r["index"]) + " · 状态筛选索引=" + str(r2["index"]))
		"shortcut_recorder":
			var r = view.cui_call("shortcut_recorder", ["demo_forms_shortcut_rec_main", {"mods": "ctrl", "key": KEY_S}, {"placeholder": "点击后按下新快捷键", "width": 260}])
			var label = view.cui_call("shortcut_label", [{"mods": "ctrl+shift", "key": KEY_P}])
			var label2 = view.cui_call("shortcut_label", ["ctrl", KEY_S])
			var hit = view.cui_call("shortcut", ["ctrl", KEY_K])
			view.secondary("当前录制快捷键: " + str(r["label"]) + "（mods=" + str(r["mods"]) + ", key=" + str(r["key"]) + "）")
			view.muted("shortcut_label 示例: " + str(label) + " · " + str(label2) + " · 本帧 Ctrl+K=" + str(hit))
		"speed_dial":
			view.box_begin({"width": 560, "height": 210, "pad": 16, "dir": "column"})
			var r = view.cui_call("speed_dial", ["demo_forms_speed_dial_main", [{"icon": "pencil", "label": "新建笔记"}, {"icon": "image", "label": "上传图片"}, {"icon": "mail", "label": "发送邮件"}], {"icon": "plus", "placement": "bottom_end", "tooltip": "快捷新建"}])
			if r >= 0:
				view.muted("上次选中的动作索引: " + str(r))
			else:
				view.muted("点击 + 主按钮向下展开动作列表（当前返回 " + str(r) + "）")
			view.box_end()
		"split_button":
			var r = view.cui_call("split_button", ["立即部署##demo_forms_split_main", ["灰度部署到 10%", "回滚到上一版本", "查看部署日志"], {"icon": "upload", "variant": "primary", "item_icons": ["chart_line", "refresh", "file"]}])
			if r != -1:
				_split_ret = r
			view.muted("主按钮点击返回 0；菜单第 k 项返回 1+k。上次返回值: " + str(_split_ret))
		"status_button":
			var now_ms = Time.get_ticks_msec()
			if _status_demo == 1 and now_ms - _status_ms > 1100:
				_status_demo = 2
				_status_ms = now_ms
			elif _status_demo == 2 and now_ms - _status_ms > 1800:
				_status_demo = 0
				_status_ms = now_ms
			var r = view.cui_call("status_button", ["保存到云端##demo_forms_status_main", _status_demo, {"busy_label": "正在同步", "success_label": "已同步", "error_label": "同步失败", "icon": "refresh", "variant": "primary"}])
			if r:
				_status_demo = 1
				_status_ms = now_ms
			var names = ["idle", "busy", "success", "error"]
			view.muted("当前状态: " + names[clampi(_status_demo, 0, 3)] + "（点击按钮模拟一次异步保存流程）")
		"step_slider":
			var r = view.cui_call("step_slider", ["画面质量档位##demo_forms_step_main", 1, 0, 3, {"labels": ["流畅", "均衡", "高清", "原画"], "tool": "settings", "tool_tooltip": "自定义画质"}])
			var r2 = view.cui_call("step_slider", ["缩放倍率档位##demo_forms_step_num", 50, 25, 100, {"format": "%d 档", "plain": false}])
			view.muted("画质=" + str(r["value"]) + "（labels 显示名） · 档位=" + str(r2["value"]) + " · 工具点击=" + str(r["action"]))
		"tag_input":
			var r = view.cui_call("tag_input", ["demo_forms_tags_main", "Godot, GDExtension, CUI", {"label": "文章标签", "placeholder": "输入后按回车或逗号添加", "max_tags": 8, "width": 520}])
			view.muted("标签串: " + str(r["text"]))
		"time_dial":
			var r = view.cui_call("time_dial", ["demo_forms_timedial_main", 14, 30, 220.0])
			view.muted("表盘时间: " + str(r["value"]) + "（hour=" + str(r["hour"]) + ", minute=" + str(r["minute"]) + "）")
		"time_picker":
			view.row_begin({"width": 560, "gap": 20})
			var r = view.cui_call("time_picker", ["demo_forms_tp_24", 14, 25, {"label": "24 小时制", "twelve_hour": false, "minute_step": 5, "width": 220}])
			var r2 = view.cui_call("time_picker", ["demo_forms_tp_12", 14, 30, {"label": "12 小时 AM/PM", "twelve_hour": true, "minute_step": 10, "width": 230}])
			view.row_end()
			view.muted("24h=" + str(r["value"]) + " · 12h=" + str(r2["value"]) + "（内部 hour 均为 0..23）")
		"toggle_group":
			var r = view.cui_call("toggle_group", ["demo_forms_tg_main", ["精选", "收藏", "锁定"], [true, false, false], {"icons": ["star", "bookmark", "lock"]}])
			var r2 = view.cui_call("toggle_group", ["demo_forms_tg_ex", ["左", "中", "右"], [true, false, false], {"exclusive": true, "size": "sm"}])
			view.muted("多选布尔组: " + str(r["values"]) + " · 互斥组: " + str(r2["values"]))
		"wheel_picker":
			var items = ["一月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "十一月", "十二月"]
			var r = view.cui_call("wheel_picker", ["demo_forms_wheel_main", items, 3, {"rows": 5, "width": 120, "loop": true}])
			var idx = clampi(int(r["index"]), 0, items.size() - 1)
			view.muted("当前滚轮项: " + str(items[idx]) + "（下标 " + str(idx) + "）")
	view.column_end()
