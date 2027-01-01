extends RefCounted

var _avatar_img: Image = null
var _art_img: Image = null

var _chat_msgs: Array = [
	{"text": "你好！帮我看看这个 CUI 组件库怎么快速接入 Godot？", "mine": true, "author": "我", "time": "10:21", "markdown": false},
	{"text": "只需要在场景里放一个 **CuiView** 节点，然后在它的 `frame_callback` 里调用 `cui_call` 即可。\n\n- 支持 **立即模式** 绘制\n- 控件状态按 `id` 自动记忆", "mine": false, "author": "CUI 助手", "time": "10:21", "markdown": true},
	{"text": "那 Markdown 和代码块在气泡里能直接渲染吗？", "mine": true, "author": "我", "time": "10:22", "markdown": false},
	{"text": "可以，`opts.markdown` 设为 `true` 就会用紧凑自适应宽度的 Markdown 排版渲染。", "mine": false, "author": "CUI 助手", "time": "10:22", "markdown": false},
]
var _comp_attachments: Array = ["需求文档.md"]
var _comp_models: Array = [
	{"name": "CUI-Sonar 2", "detail": "日常对话与快速问答", "icon": "zap"},
	{"name": "CUI-Opus Max", "detail": "复杂推理与代码生成", "badge": "New", "icon": "sparkles"},
	{"name": "CUI-Vision", "detail": "图文理解与多模态", "icon": "globe"},
]
var _pending_reply: String = ""
var _reply_due_ms: int = 0
var _chat_last_event: String = "就绪：在下方输入文字并按 Enter 或点击发送按钮"

var _reason_thinking: bool = true
var _reason_start_ms: int = -1
var _reason_custom_title: bool = false

var _plan_steps: Array = [
	{"title": "检索项目文件与符号定义", "detail": "扫描 src/ 下 14 个文件，定位 CuiView 生命周期", "status": "done"},
	{"title": "分析帧回调与纹理上传时序", "detail": "确认 paint 阶段只读取帧内有效指针", "status": "done"},
	{"title": "生成封装代码与文档页", "detail": "正在编写 C++ handler 与 GDScript 预览", "status": "running"},
	{"title": "运行语法检查与回归测试", "detail": "等待编译窗口", "status": "pending"},
]
var _plan_clicked: int = -1

var _picked_model: String = "CUI-Sonar 2"
var _sug_selected: int = -1
var _sug_prompt: String = ""

var _ctx_used: float = 124000.0
var _cite_clicked: int = -1
var _src_clicked: int = -1
var _comment_note: String = "点击心形点赞（自动更新计数）或点击 Reply"

var _np_pos: float = 42.0
var _np_playing: bool = true
var _np_last_ms: int = 0
var _np_track: int = 0
var _np_tracks: Array = [
	{"title": "Midnight City Lights", "artist": "Neon Waves", "color": "#6366f1"},
	{"title": "晨间慢跑 Lo-Fi", "artist": "Coffee Beats", "color": "#f59e0b"},
	{"title": "Deep Focus Piano", "artist": "Studio Trio", "color": "#10b981"},
]
var _np_event: String = "点击播放/暂停、拖动进度条或切换上下首"

var _vn_pos1: float = 3.0
var _vn_play1: bool = true
var _vn_pos2: float = 0.0
var _vn_play2: bool = true
var _vn_last_ms: int = 0

var _orb_state: String = "listening"
var _orb_clicks: int = 0

var _wave_levels: Array = []
var _wave_owners: Array = []
var _wave_last_push: int = 0
var _wave_prog: float = 0.0
var _wave_playing: bool = true
var _wave_last_ms: int = 0
var _vs_said_prog: float = 0.0
var _vs_last_ms: int = 0
var _wave_seek_msg: String = "播放进度自动推进中，也可点击/拖动波形或按左右键手动寻址"

var _vs_state: String = "listening"
var _vs_levels: Array = []
var _vs_owners: Array = []
var _vs_event: String = "会话进行中：可点击 Mute 切换静音或 End 结束"
var _vn_speed1: float = 1.0
var _wave_seek_jump: float = -1.0

func category_name() -> String:
	return "AI 与协作"

func items() -> Array:
	return [
		{"id": "chat_message", "cat": "AI 与协作", "title": "聊天气泡 chat_message", "method": "chat_message", "brief": "左右对齐消息气泡、分组头像、Markdown 与状态", "methods": ["chat_message"]},
		{"id": "chat_composer", "cat": "AI 与协作", "title": "聊天输入框 chat_composer", "method": "chat_composer", "brief": "附件芯片、模型选择、语音录制与发送/停止标志位", "methods": ["chat_composer"]},
		{"id": "chat_divider", "cat": "AI 与协作", "title": "会话分隔线 chat_divider", "method": "chat_divider", "brief": "带居中文本标签的双侧细分隔线", "methods": ["chat_divider"]},
		{"id": "typing_indicator", "cat": "AI 与协作", "title": "输入中指示 typing_indicator", "method": "typing_indicator", "brief": "对方正在输入的三点跳动气泡与昵称提示", "methods": ["typing_indicator"]},
		{"id": "reasoning_block", "cat": "AI 与协作", "title": "思考折叠块 reasoning", "method": "reasoning_begin", "brief": "模型思考过程流式流光标题与折叠作用域", "methods": ["reasoning_begin", "reasoning_end"]},
		{"id": "tool_call", "cat": "AI 与协作", "title": "工具调用 tool_call", "method": "tool_call", "brief": "工具名称、参数/结果展开与任务状态图标", "methods": ["tool_call"]},
		{"id": "agent_plan", "cat": "AI 与协作", "title": "智能体计划 agent_plan", "method": "agent_plan", "brief": "带进度条与连接轨道步骤的智能体计划卡", "methods": ["agent_plan"]},
		{"id": "agent_status", "cat": "AI 与协作", "title": "智能体状态胶囊 agent_status", "method": "agent_status", "brief": "当前任务动作流光胶囊与已用时长", "methods": ["agent_status"]},
		{"id": "model_picker", "cat": "AI 与协作", "title": "模型选择器 model_picker", "method": "model_picker", "brief": "当前模型按钮与带副标题/徽标的下拉列表", "methods": ["model_picker"]},
		{"id": "prompt_suggestions", "cat": "AI 与协作", "title": "提示词建议 prompt_suggestions", "method": "prompt_suggestions", "brief": "开启对话的图标建议卡片网格", "methods": ["prompt_suggestions"]},
		{"id": "context_meter", "cat": "AI 与协作", "title": "上下文用量环 context_meter", "method": "context_meter", "brief": "上下文窗口占用百分比环与悬停构成明细", "methods": ["context_meter"]},
		{"id": "citation", "cat": "AI 与协作", "title": "行内引用 citation", "method": "citation", "brief": "行内来源标签胶囊与悬停摘要悬浮卡", "methods": ["citation"]},
		{"id": "source_list", "cat": "AI 与协作", "title": "参考来源列表 source_list", "method": "source_list", "brief": "横向可滚动来源卡片条与点击索引", "methods": ["source_list"]},
		{"id": "comment_thread", "cat": "AI 与协作", "title": "评论线程 comment", "method": "comment", "brief": "层级连接线缩进回复、点赞与徽标", "methods": ["comment"]},
		{"id": "control_tile", "cat": "语音与媒体", "title": "控制磁贴 control_tile", "method": "control_tile", "brief": "智能家居式大号图标开关磁贴与状态行", "methods": ["control_tile"]},
		{"id": "now_playing", "cat": "语音与媒体", "title": "正在播放卡 now_playing", "method": "now_playing", "brief": "封面、曲名、进度拖动与播放控制条", "methods": ["now_playing"]},
		{"id": "voice_orb", "cat": "语音与媒体", "title": "语音球 voice_orb", "method": "voice_orb", "brief": "随响度呼吸变形的有机语音交互光球", "methods": ["voice_orb"]},
		{"id": "voice_wave", "cat": "语音与媒体", "title": "语音点阵波 voice_wave", "method": "voice_wave", "brief": "细圆点声纹、双人配色、整段寻址与重采样", "methods": ["voice_wave", "voice_resample"]},
		{"id": "voice_note", "cat": "语音与媒体", "title": "语音消息 voice_note", "method": "voice_note", "brief": "气泡内语音播放、声纹进度条与倍速切换", "methods": ["voice_note"]},
		{"id": "voice_session", "cat": "语音与媒体", "title": "语音会话 voice_session", "method": "voice_session", "brief": "双人时间轴声纹、实时转写与静音/结束按钮", "methods": ["voice_session"]},
	]

func docs() -> Dictionary:
	return {
		"chat_message": {
			"intro": "AI 对话与聊天界面的消息气泡。`mine`（或 `opts.role: \"user\"`）为右对齐强调色气泡，对方消息左对齐并在非 grouped 时显示姓名与头像；连续同一人的消息设置 `grouped: true` 与 `last_in_group` 可紧凑堆叠并在组末显示头像或已读状态。`markdown: true` 时用紧凑自适应 Markdown 渲染正文。",
			"code": "var r = view.cui_call(\"chat_message\", [\"**加粗** 与 `代码` 内容\", {\"mine\": false, \"author\": \"CUI 助手\", \"time\": \"10:21\", \"markdown\": true, \"last_in_group\": true}])\nview.cui_call(\"chat_message\", [\"收到，马上试！\", {\"mine\": true, \"status\": \"Read\", \"time\": \"10:22\", \"last_in_group\": true}])\nif r[\"link_clicked\"]:\n    print(\"点击链接: \", r[\"link\"])",
			"opts": [
				["args[0] (text)", "消息正文文本，字符串"],
				["args[1] (opts.mine / role)", "mine: bool 是否本人消息（右对齐 accent 气泡）；role 可传 \"user\"/\"assistant\"（未显式传 mine 时生效）"],
				["opts.author / time / status", "author: 对方首条气泡上方名字；time: 时间字符串；status: 本人消息末尾状态如 \"Read\""],
				["opts.grouped / last_in_group", "grouped: 延续上一条紧凑排列；last_in_group: 显示组末头像（对方）或状态（本人）"],
				["opts.avatar / opts.image", "可选头像图片：Image 对象或图片路径字符串（也支持数值纹理句柄），不传则按名字首字母"],
				["opts.markdown", "bool，用 cui_markdown 紧凑模式渲染 text，支持加粗、列表、行内代码、链接与任务框"],
				["返回值", "Dictionary：{\"link\": 本帧点击的链接 URL, \"link_clicked\": bool, \"hovered_link\": 悬停链接, \"task_offset\": 任务框字节偏移(无则-1), \"task_line\": 行号, \"task_checked\": bool, \"height\": float}（非 markdown 时标量为默认值）"],
			],
		},
		"chat_composer": {
			"intro": "AI 聊天底部输入区：自动增高的多行文本框（Enter 发送、Shift+Enter 换行）、附件芯片（可点 x 移除）、内嵌模型选择器、麦克风语音录制器与发送/停止按钮。返回位掩码 flags 及拆解好的布尔字段；文本保存在持久 `tstate` 缓冲中，发送后默认自动清空并把原文放进 `submitted` 返回。",
			"code": "var r = view.cui_call(\"chat_composer\", [\"composer_main\", {\n    \"placeholder\": \"问点什么…\", \"width\": 620, \"mic\": true, \"busy\": false,\n    \"attachments\": [\"a.pdf\"], \"models\": [{\"name\": \"Pro\"}, {\"name\": \"Fast\"}]\n}])\nif r[\"send\"]:\n    print(\"发送消息: \", r[\"submitted\"])\nif r[\"remove\"]:\n    print(\"移除附件下标: \", r[\"removed\"])",
			"opts": [
				["args[0] (id)", "组件 id 字符串；默认文本缓冲状态键为 \"<id>:buf\""],
				["opts.placeholder / busy", "placeholder: 占位提示（默认 \"Ask anything\"）；busy: true 时发送钮变为停止方块，Enter 不发送（返回 stop 标志）"],
				["opts.attachments", "附件名字符串数组 Array 或 PackedStringArray；点 x 返回 remove=true 与 removed=下标（不自动删数组，由调用方删除）"],
				["opts.models / model", "models: [{name, detail, badge, icon}] 模型数组（传了才显示内嵌选择器）；model 为初始选中下标，内部持久在 \"<buf_key>:model\""],
				["opts.max_lines / width / cap", "max_lines: 最大行数默认 8；width: cui_size 默认 fill；cap: 文本缓冲字节容量默认 4096"],
				["opts.mic / recording / levels", "mic: 显示麦克风按钮；recording 内部由 RECORD 自动置 true、CANCEL/VOICE 自动置 false（也可 opts.set_recording 或 opts.recording 控制）；levels 为录音时声纹数组（0..1）"],
				["opts.record_seconds / opts.clear", "record_seconds: 录音时长秒数（录音器旁显示 mm:ss）；clear: true 在绘制前清空缓冲"],
				["opts.initial_text / text / auto_clear", "initial_text（或 text）为缓冲首次创建时的文本；auto_clear 默认 true（SEND 时清空缓冲并把内容放入 submitted）"],
				["opts.state_key / set_model / set_recording", "state_key 自定义文本缓冲状态键；set_model / set_recording 每帧显式写入对应状态"],
				["返回值", "Dictionary：{\"flags\": 原始位掩码, \"send\", \"stop\", \"attach\", \"remove\", \"removed\"(-1或下标), \"model_flag\", \"model\"(当前模型下标), \"record\", \"cancel\", \"voice\", \"recording\", \"text\"(剩余文本), \"submitted\"(本次发送原文), \"buf_key\"}。C 常量：SEND=1, STOP=2, ATTACH=4, REMOVE=8, MODEL=16, RECORD=32, CANCEL=64, VOICE=128"],
			],
		},
		"chat_divider": {
			"intro": "聊天时间线分隔线：左右两条细横线中间夹一个弱化小字标签（典型为 \"Today\"、\"Yesterday\" 或日期）。宽度自动填满父容器。",
			"code": "view.cui_call(\"chat_divider\", [\"Today\"])",
			"opts": [
				["args[0] (label)", "中间显示的标签文本，默认 \"Today\""],
				["返回值", "true（非绘制期返回 null）"],
			],
		},
		"typing_indicator": {
			"intro": "对方正在输入的提示气泡：左侧 28px 首字母头像，右侧圆角气泡内三个循环跳动的小圆点，旁边显示 \"<name> is typing\"。启用减少动态效果（reduced motion）时圆点静止但仍可见。",
			"code": "view.cui_call(\"typing_indicator\", [\"CUI 助手\"])",
			"opts": [
				["args[0] (name)", "正在输入者的名字（用于头像首字母与右侧说明）；传 null 则气泡内只画圆点不画右侧文字"],
				["返回值", "true（非绘制期返回 null）"],
			],
		},
		"reasoning_block": {
			"intro": "模型思考（reasoning）折叠块：标题栏带流光（thinking=true 时）与箭头，点击标题可手动展开/收起；thinking 从 true 变 false 后自动折叠成 \"Thought for Ns\"。CUI 内部仅在折叠体打开（含折叠动画途中）时返回 true 并 push 子容器，因此只有返回 true 时才构建内容并调用 `reasoning_end`；handler 内部使用 `push_scope` 自动防漏。",
			"code": "var is_open = view.cui_call(\"reasoning_begin\", [\"think1\", {\"thinking\": true, \"seconds\": 4.2}])\nif is_open:\n    view.text(\"先分析上下文窗口预算，再决定检索策略…\", {\"width\": \"fill\", \"size\": 13, \"color\": \"text_secondary\"})\n    view.cui_call(\"reasoning_end\", [])",
			"opts": [
				["reasoning_begin args[0] (id)", "折叠块 id 字符串（CUI 内部按 id 记忆展开/收起状态与用户手动选择）"],
				["reasoning_begin args[1] (opts)", "{\"thinking\": bool 是否仍在思考, \"seconds\": float 已思考秒数, \"title\": 自定义标题(可空，默认 Thinking/Thought for)}"],
				["reasoning_end", "无参数，返回 bool：成功与栈顶 reasoning_begin 配对闭合返回 true；无匹配作用域返回 false 且不调用 C 函数"],
				["返回值 (begin)", "bool：true 表示折叠体已打开可放内容（必须配 reasoning_end）；false 表示折叠关闭，本轮不要画内容也不要调 end"],
			],
		},
		"tool_call": {
			"intro": "紧凑的工具调用行：状态图标、等宽字体工具名、右侧弱化参数摘要与耗时，带 input 或 output 时整行可点击展开查看详情（内容若为 JSON 会自动格式化，failed 时输出标题显示为 Error）。展开折叠动画由 CUI 内部状态驱动。",
			"code": "view.cui_call(\"tool_call\", [\"tc1\", \"read_file\", {\"status\": \"done\", \"detail\": \"src/main.cpp\", \"input\": \"{\\\"path\\\": \\\"src/main.cpp\\\"}\", \"output\": \"// 142 lines\", \"seconds\": 0.42, \"icon\": \"file\"}])",
			"opts": [
				["args[0] (id) / args[1] (name)", "组件唯一 id 字符串；工具名称字符串（等宽字体显示）"],
				["opts.status", "任务状态：\"pending\"/\"running\"/\"done\"/\"failed\"/\"skipped\"（或整数 0..4），默认 pending；图标随状态变化"],
				["opts.icon / detail", "icon: 自定义左侧图标名（默认终端图标）；detail: 工具名右侧的弱化说明（如文件路径或查询语句）"],
				["opts.input / output", "输入/输出文本（JSON 字符串最佳）；两者都不传则该行不可展开"],
				["opts.seconds", "耗时秒数，>0 且非 pending 时显示在状态图标左侧；0 隐藏"],
				["返回值", "true（非绘制期返回 null）"],
			],
		},
		"agent_plan": {
			"intro": "智能体执行计划卡片：顶部标题与 `done / count` 进度和细进度条，下方步骤排列在一条连接轨道上，图标按状态显示空心/旋转/对勾/叉号，正在运行的步骤标题带流光，失败的步骤 detail 变红。返回被点击步骤的 0 基下标。",
			"code": "var clicked = view.cui_call(\"agent_plan\", [\"plan1\", [\n    {\"title\": \"收集上下文\", \"status\": \"done\"},\n    {\"title\": \"编写补丁\", \"detail\": \"修改核心渲染器\", \"status\": \"running\"},\n    {\"title\": \"跑测试\", \"status\": \"pending\"}\n], {\"title\": \"执行计划\"}])\nif clicked >= 0:\n    print(\"点击步骤 \", clicked)",
			"opts": [
				["args[0] (id)", "计划卡唯一 id"],
				["args[1] (steps)", "步骤数组：元素为 Dictionary {\"title\": 文本, \"detail\": 可选副文本(可空), \"status\": 任务状态字符串或整数}，也可直接传标题字符串"],
				["opts.title", "卡片顶部标题，省略时 CUI 默认显示 \"Plan\""],
				["返回值", "int：本帧被点击步骤的索引，未点击为 -1"],
			],
		},
		"agent_status": {
			"intro": "单行紧凑状态胶囊，展示智能体当前正在做什么以及已耗时：running/pending 时左侧带三点加载器或指定图标且文字流光，done/failed 显示对应状态图标。耗时超过 60 秒显示为 `1m 05s` 格式。",
			"code": "view.cui_call(\"agent_status\", [\"正在搜索代码库\", {\"status\": \"running\", \"seconds\": 42.0}])",
			"opts": [
				["args[0] (text)", "状态文本（如 \"Searching files\"）"],
				["opts.status", "任务状态 \"pending\"/\"running\"/\"done\"/\"failed\"/\"skipped\" 或整数，默认 pending"],
				["opts.seconds", "已耗时秒数（float），0 隐藏时间后缀"],
				["opts.icon", "非 running 状态下的前置图标名称（省略则用默认状态图标）"],
				["返回值", "true（非绘制期返回 null）"],
			],
		},
		"model_picker": {
			"intro": "模型选择下拉按钮：按钮上显示当前选中模型图标与名称，点击弹出菜单列出各模型名称、徽标、说明与选中对勾，支持鼠标与键盘方向键/Enter 选择。选中下标由 handler 内 `istate` 跨帧持久保存。",
			"code": "var r = view.cui_call(\"model_picker\", [\"mp1\", [\n    {\"name\": \"Fast\", \"detail\": \"低延迟\", \"icon\": \"zap\"},\n    {\"name\": \"Pro\", \"detail\": \"强推理\", \"badge\": \"Pro\", \"icon\": \"sparkles\"}\n], 0, {\"placement\": \"bottom_start\"}])\nif r[\"changed\"]:\n    print(\"选中模型下标: \", r[\"selected\"])",
			"opts": [
				["args[0] (id)", "选择器 id"],
				["args[1] (models)", "模型数组：元素 {\"name\", \"detail\"(可空), \"badge\"(可空), \"icon\"(可空)} 或纯字符串名称"],
				["args[2] (selected_init 或 opts)", "初始选中下标（整数，默认 0；越界 CUI 按 0 显示）。若第 3 参直接传 Dictionary 则当作 opts，初始下标取 0"],
				["args[3] (opts) / opts.ghost", "当 args[2] 为下标时 args[3] 是 opts；ghost: true 按钮无背景边框直到悬停（适合嵌进输入框工具栏）"],
				["opts.placement", "弹出方向：\"bottom_start\"（handler 默认）/\"bottom\"/\"bottom_end\"/\"top_start\"/\"top\" 等 placement 名或整数"],
				["opts.state_key / set_selected", "state_key 默认 \"<id>:selected\"；set_selected 可显式写入下标；view.clear_state(key) 可重置"],
				["返回值", "Dictionary：{\"changed\": 本帧是否改选, \"selected\": 当前下标, \"index\": 同 selected, \"state_key\": 状态键}。count 为 0 时也可安全绘制占位按钮"],
			],
		},
		"prompt_suggestions": {
			"intro": "新会话开场建议卡片网格：每行显示图标（可选）、加粗标题、弱化副说明，悬停时卡片右上角浮现斜向箭头。适合放在空聊天首屏引导用户快速提问。",
			"code": "var idx = view.cui_call(\"prompt_suggestions\", [\"sug1\", [\n    {\"icon\": \"sparkles\", \"title\": \"解释这段代码\", \"detail\": \"逐行说明核心逻辑\"},\n    {\"icon\": \"chart_line\", \"title\": \"总结数据趋势\", \"detail\": \"提炼关键变化\"}\n], {\"columns\": 2})\nif idx >= 0:\n    print(\"点击建议卡 \", idx)",
			"opts": [
				["args[0] (id)", "建议组唯一 id"],
				["args[1] (items)", "建议数组：元素 {\"icon\": 可选图标名, \"title\": 标题, \"detail\": 可选说明} 或标题字符串"],
				["args[2] (opts 或 columns)", "opts Dictionary（{\"columns\": 列数}）或直接传整数列数；默认 2 列（窄屏 CUI 自动单列）"],
				["返回值", "int：被点击建议卡片的 0 基索引，未点击为 -1"],
			],
		},
		"context_meter": {
			"intro": "上下文窗口占用小圆环 + 百分比数字：默认用强调色，占用超过 80% 变琥珀色警告、超过 95% 变红色危险。悬停或键盘聚焦弹出明细悬浮卡：显示已用/总量单位、分段比例条、各构成项图例与超阈值提示。",
			"code": "view.cui_call(\"context_meter\", [\"ctx1\", 124000, 200000, {\n    \"unit\": \"tokens\",\n    \"parts\": [\n        {\"label\": \"System prompt\", \"value\": 12000, \"color\": \"info\"},\n        {\"label\": \"Conversation\", \"value\": 86000, \"color\": \"accent\"},\n        {\"label\": \"Tool results\", \"value\": 26000, \"color\": \"warning\"}\n    ]\n}])",
			"opts": [
				["args[0] (id)", "组件 id"],
				["args[1] (used) / args[2] (limit)", "已用 token/容量数值（float）与上限数值（float）；limit<=0 时比例按 0 处理"],
				["opts.unit", "悬浮卡中数值后的单位字符串，默认 \"tokens\""],
				["opts.parts", "构成项数组 [{\"label\": 名称, \"value\": 数量, \"color\": 颜色/token名(可省略，自动用系列色)}]；悬停卡会自动追加 Free 剩余部分"],
				["返回值", "true（非绘制期返回 null）；提示用户把鼠标悬停在圆环上查看明细"],
			],
		},
		"citation": {
			"intro": "行内引用胶囊：根据 source.url 提取域名作为标签文字（如 `example.com`），也可内嵌在文字行之间。鼠标悬停延迟 0.3 秒弹出 300 宽悬浮卡展示来源标题与摘要（snippet）；点击返回 true。内部 id 由 number 生成（`cite<number>`），同一父作用域内建议 number 不重复。",
			"code": "view.row_begin({\"gap\": 6, \"align\": \"center\"})\nview.label(\"CUI 使用立即模式渲染\")\nif view.cui_call(\"citation\", [1, {\"title\": \"CUI 架构文档\", \"url\": \"https://example.com/cui/arch\", \"snippet\": \"每帧重建 UI 树并在 end_frame 统一绘制。\"}]):\n    print(\"打开来源 1\")\nview.row_end()",
			"opts": [
				["args[0] (number)", "引用编号整数（默认 1）；决定组件身份 cite<N>"],
				["args[1] (source)", "Dictionary {\"title\"(可空，默认用域名), \"url\", \"snippet\"(悬停摘要)}，或直接传 URL 字符串；省略/传 null 时胶囊显示编号本身"],
				["返回值", "bool：本帧胶囊是否被点击"],
			],
		},
		"source_list": {
			"intro": "回答底部引用的参考来源横向卡片列表：每张卡片显示域名首字母色块 favicon、域名、编号与两行截断的标题，横向超出自动滚动并带边缘渐隐；悬停显示 URL 提示。点击任意卡片返回其 0 基下标。",
			"code": "var idx = view.cui_call(\"source_list\", [\"srcs1\", [\n    {\"title\": \"CUI GitHub 仓库\", \"url\": \"https://github.com/example/cui\", \"snippet\": \"...\"},\n    \"https://docs.example.com/getting-started\"\n])\nif idx >= 0:\n    print(\"选中来源 \", idx)",
			"opts": [
				["args[0] (id)", "列表组件 id（内部滚动状态按此 id 保存）"],
				["args[1] (sources)", "来源数组：元素为 Dictionary {\"title\", \"url\", \"snippet\"} 或 URL 字符串"],
				["返回值", "int：被点击卡片索引，未点击为 -1"],
			],
		},
		"comment_thread": {
			"intro": "带回复层级的评论条目：头像、作者名、可选徽标与时间（支持 edited 后缀）、正文及心形点赞和 Reply 按钮。`depth` 控制层级缩进（每级 44 点）并绘制与父头像相连的圆角连接线。`likes` 与 `liked` 通过 handler 内状态自动维护。",
			"code": "var r = view.cui_call(\"comment\", [\"c1\", \"林小满\", \"这个方案看起来很清晰！\", {\"time\": \"2h ago\", \"likes\": 12, \"liked\": false, \"badge\": \"Author\", \"depth\": 0}])\nif r[\"like\"]:\n    print(\"当前点赞数: \", r[\"likes\"])",
			"opts": [
				["args[0] (id)", "评论 id（点赞状态键默认 \"<id>:likes\" 与 \"<id>:liked\"，或 state_key 派生）"],
				["args[1] (author) / args[2] (text)", "作者名（同时用于头像首字母）与评论正文"],
				["opts.time / edited / badge", "time: 时间文本如 \"2h ago\"；edited: true 在时间后加 · edited；badge: 作者名后的强调小徽标"],
				["opts.depth", "嵌套深度整数，0 为顶级；每个 depth 向右缩进 44px（连线最多画到第 7 级）"],
				["opts.likes / liked", "初始点赞数（默认 0）与初始是否已赞（默认 false）；CUI 点击心形自动翻转 liked 并增减 likes"],
				["opts.set_likes / set_liked / state_key", "显式写入点赞数/状态，或自定义 state_key 前缀"],
				["返回值", "Dictionary：{\"flags\": 位掩码(LIKE=1, REPLY=2), \"like\": bool, \"reply\": bool, \"liked\": 当前布尔, \"likes\": 当前点赞数, \"state_key\": 键前缀}。Reply 只报告点击，不自动添加回复"],
			],
		},
		"control_tile": {
			"intro": "大号开关控制磁贴（常用于智能家居、语音设备或场景控制面板）：圆角图标底座、标题与状态行（默认 On/Off），开启时整体染为主题强调色（或自定义 color）。CUI 直接用 label 作为组件身份 id，同页多个磁贴请使用不同 label 或附加 `###后缀` 区分 id。",
			"code": "var r = view.cui_call(\"control_tile\", [\"智能灯\", true, {\"icon\": \"sun\", \"width\": 170}])\nview.secondary(\"当前: \" + str(r[\"value\"]))",
			"opts": [
				["args[0] (label)", "磁贴标题文字，同时作为 CUI 内部 id（显示名在 \"##\" 处截断，因此 \"灯###living\" 与 \"灯###bed\" 可同显不同 id）"],
				["args[1] (on 初始值)", "首次创建的布尔开关状态（默认 false）；后续点击由内部 bstate 翻转"],
				["opts.icon / detail", "icon: 图标名称（默认 zap 闪电图标）；detail: 标题下状态行文字，省略自动显示 On / Off"],
				["opts.color / width", "color: 开启时的填充色（Color/token/#hex，默认主题 accent）；width: cui_size（默认 fill）"],
				["opts.wide", "bool：true 为横向矮磁贴（图标在左文字在右，默认高 64），false 为竖向高磁贴（默认高 112）"],
				["opts.state_key / set_on", "state_key 默认 \"<label>:on\"；set_on 可显式控制布尔值"],
				["返回值", "Dictionary：{\"value\": 当前布尔, \"on\": 同 value, \"changed\": 本帧是否翻转, \"state_key\": 状态键}。view.get_ui_state(key) 可单独读回"],
			],
		},
		"now_playing": {
			"intro": "正在播放音乐卡片：封面图（无封面时显示 art_color 圆角色块加音符纹）、歌名、歌手、可拖动进度条与上一首/播放暂停/下一首按钮。C 组件本身不播放声音，`position` 与 `playing` 在内部状态持久保存并在交互后写回；外部播放器应每帧用 `set_position`/`set_playing` 同步真实进度。",
			"code": "var r = view.cui_call(\"now_playing\", [\"np1\", {\n    \"title\": \"Midnight City Lights\", \"artist\": \"Neon Waves\",\n    \"art_color\": \"#6366f1\", \"duration\": 214.0, \"width\": 360\n}])\nif r[\"toggle\"]:\n    print(\"播放状态变为: \", r[\"playing\"])",
			"opts": [
				["args[0] (id)", "卡片 id（位置状态键 \"<id>:position\"，播放状态键 \"<id>:playing\"）"],
				["opts.title / artist / art_color", "曲名（默认 Untitled）、歌手（默认 Unknown Artist）、无封面色块颜色（支持 Color/token/#hex）"],
				["opts.art / image", "封面图片：Image 对象或图片路径字符串，不传画色块底"],
				["opts.position / duration / playing", "position 初始秒数(默认0) 与 duration 总时长(默认214)；playing 初始播放布尔(默认false)。注意 position/playing 键仅作首次默认值，后续请用 set_position / set_playing 写入"],
				["opts.set_position / set_playing", "若提供则每帧先写入内部 position / playing，再绘制（适合外部音频播放时钟同步或模拟播放）"],
				["opts.width / compact / state_key", "width: cui_size（默认 360，compact 默认 340）；compact: 小号封面(44px) 和紧凑内边距并隐藏上一首；state_key 自定义状态键前缀"],
				["返回值", "Dictionary：{\"flags\", \"toggle\"(播放/暂停翻转后), \"prev\", \"next\", \"seek\"(拖动进度完成), \"position\", \"duration\", \"playing\", \"state_key\"}。C 位标志：TOGGLE=1, PREV=2, NEXT=4, SEEK=8"],
			],
		},
		"voice_orb": {
			"intro": "经典语音交互光球：多层有机噪声形变圆盘带柔光晕与高光，根据 voice_state（idle/listening/thinking/speaking）平滑过渡形态与颜色；thinking 时外围环绕一圈旋转圆点。level（0..1 音量响度）驱动光球脉动幅度。点击或键盘激活返回 true。（CUI 文档标记为旧版组件，新语音界面推荐 voice_session 等，但完整保留封装。）",
			"code": "var clicked = view.cui_call(\"voice_orb\", [\"orb1\", \"listening\", 0.65, {\"size\": 160}])\nif clicked:\n    print(\"点击了语音球\")",
			"opts": [
				["args[0] (id)", "语音球唯一 id"],
				["args[1] (state)", "状态：\"idle\"/\"waiting\"、\"listening\"、\"thinking\"、\"speaking\" 或整数 0..3（传 \"muted\"/4 会被 C 回退为 idle）"],
				["args[2] (level)", "当前输入/输出音量电平 0..1，驱动缩放与光晕强度"],
				["opts.size", "外框边长像素（正方形），默认 160"],
				["opts.color", "基础主题色（Color/token/#hex），省略时使用主题强调色或默认蓝"],
				["返回值", "bool：本帧是否被点击或键盘激活"],
			],
		},
		"voice_wave": {
			"intro": "细圆点语音声纹：13 行圆点围绕中线镜像点亮，小圆点按电平比例提亮使边缘平滑。默认模式把最新 levels 从右侧滚入、左侧淡出；`clip` 模式把整段录音重采样适配宽度；再传 `progress` 则显示已播放部分与播放头并支持点击/拖动/方向键寻址。`voice_resample` 是配套的纯算法函数，把任意长 levels 重采样为指定列数的峰值数组。levels 中 -1（CUI_VOICE_SILENT）表示纯静音间隔。",
			"code": "# 实时滚动声纹（不传 progress）\nview.cui_call(\"voice_wave\", [\"live_mic\", mic_levels_array, {\"width\": 560, \"pitch\": 3.6}])\n# 可寻址整段声纹（带 progress 即隐含 clip）\nvar w = view.cui_call(\"voice_wave\", [\"clip_wave\", clip_levels, {\"progress\": 0.2, \"width\": 560}])\n# 纯函数重采样：每段最大响度，返回 PackedFloat32Array\nvar cols = view.cui_call(\"voice_resample\", [clip_levels, 48])",
			"opts": [
				["voice_wave args[0] (id)", "声纹组件 id"],
				["voice_wave args[1] (levels)", "声级数组 Array / PackedFloat32Array（0..1，负值视为静音间隔 CUI_VOICE_SILENT=-1.0）"],
				["opts.clip / progress / seekable", "clip: 整段重采样显示；progress 存在（或 seekable=true）时启用进度寻址并隐含 clip，progress 值作为首次初始进度（0..1），内部持久键 \"<id>:progress\""],
				["opts.set_progress / state_key", "set_progress 可每帧显式写入进度（0..1）；state_key 自定义进度状态键"],
				["opts.owners / owner / color", "owners: 与 levels 等长的 \"you\"/\"reply\"（或 0/1）数组，把一条时间轴分成双人双色声纹；owner: 无 owners 时整体归属（\"you\" 前景色 / \"reply\" 强调色，默认 you）；color: 强制指定点亮颜色"],
				["opts.pitch / step / width", "pitch: 圆点中心间距 1.5..24（默认 3.6，总高 14*pitch）；step: 方向键寻址步长比例（默认 0.05）；width: cui_size 默认 fill"],
				["voice_wave 返回值", "Dictionary：{\"changed\": 本帧进度是否改变(拖动/点击/按键), \"progress\": 当前进度(0..1，未开启寻址为 -1), \"seekable\": bool}"],
				["voice_resample(levels, columns)", "纯重采样函数（无需绘制帧）：对每个分段取最大有效响度、空段写 -1，返回 PackedFloat32Array（长度等于 columns）；columns<=0 返回空数组"],
			],
		},
		"voice_note": {
			"intro": "聊天里的语音消息气泡：圆形播放/暂停按钮、整条可点击/拖动及方向键步进的声纹进度条、播放时间/总时长（mm:ss）与循环 1x / 1.5x / 2x 的倍速胶囊。`mine: true` 时用浅强调底色并靠行尾对齐，模拟自己发出的语音。组件不播放音频文件，由调用方推进 position。",
			"code": "var r = view.cui_call(\"voice_note\", [\"vn1\", levels_array, {\"mine\": true, \"duration\": 18.0, \"width\": 330}])\nif r[\"toggle\"]:\n    print(\"语音播放状态: \", r[\"playing\"])",
			"opts": [
				["args[0] (id)", "语音消息 id（位置/倍速/播放状态键分别为 \"<id>:position\"、\":speed\"、\":playing\"）"],
				["args[1] (levels)", "声级数组 Array 或 PackedFloat32Array（ oldest 在前，CUI 自动重采样到条宽）。也可第 2 参直接传含 levels 键的 opts Dictionary"],
				["args[2] (opts.mine / width)", "mine: 是否本人语音（强调浅色、右对齐，默认 false 靠左）；width: 气泡宽度默认 330（窄容器自适应）"],
				["opts.duration / position / speed / playing", "duration 总时长秒数默认 24；position、speed（1/1.5/2，0 按 1）、playing 均为首次初始值，后续交互写回内部状态"],
				["opts.set_position / set_speed / set_playing", "提供则每帧先显式写入对应状态再绘制（用于外部音频播放器时钟同步）"],
				["opts.state_key", "自定义状态键前缀（默认使用 args[0] 的 id）"],
				["返回值", "Dictionary：{\"flags\", \"toggle\"(播放钮), \"seek\"(进度被拖动/按键改变), \"speed_changed\"(倍速切换), \"position\", \"duration\", \"speed\", \"playing\", \"state_key\"}。常量 TOGGLE=1, SEEK=8, SPEED=16"],
			],
		},
		"voice_session": {
			"intro": "实时语音对话完整面板：顶部状态标签（Listening / Thinking… / Speaking / Muted / Waiting，可自定义）与双人颜色图例，中间双人时间轴声纹（`owners` 标记每个采样是你还是 AI），下方实时转写（说话人名 + 已说文字亮色 + 未说 upcoming 文字暗色），底部 Mute/Unmute 与 End 按钮。思考阶段可往 levels 里推 `-1.0`（CUI_VOICE_SILENT）让声纹显示平坦间隙。",
			"code": "var r = view.cui_call(\"voice_session\", [\"vs1\", \"speaking\", levels_array, {\n    \"owners\": owners_array, \"speaker\": \"reply\",\n    \"transcript\": \"我已经查到了相关文件，\",\n    \"upcoming\": \"下面为你总结要点。\",\n    \"width\": 560\n}])\nif r[\"end\"]:\n    print(\"用户点击结束会话\")\nif r[\"mute\"]:\n    print(\"静音切换为: \", r[\"muted\"])",
			"opts": [
				["args[0] (id)", "会话面板 id（静音布尔持久键 \"<id>:muted\"）"],
				["args[1] (state)", "语音状态：\"idle\"/\"waiting\"、\"listening\"、\"thinking\"、\"speaking\"、\"muted\" 或整数 0..4，默认 listening"],
				["args[2] (levels)", "声级数组 Array / PackedFloat32Array；静音/思考无声音段可放 -1（CUI_VOICE_SILENT）"],
				["opts.owners", "与 levels 等长的归属数组（\"you\"/\"reply\" 或 0/1）；长度与 levels 相等时才生效，省略则全部用 you 配色"],
				["opts.label / transcript / upcoming", "label 覆盖顶部状态文字；transcript 当前轮已说文字；upcoming 尚未说出的后续文字（暗色拼接在 transcript 后）；两者任一有值才画转写行"],
				["opts.speaker / you / assistant", "speaker: 当前 transcript 是谁说的（\"you\" 或 \"reply\"，默认 you）；you/assistant: 图例与转写里的名字（默认 You / Assistant）"],
				["opts.muted / no_mute / set_muted", "muted: 初始静音布尔；Mute/Unmute 按钮由 CUI 直接翻转内部 bstate 并返回 mute=true。no_mute: true 传 NULL 隐藏 Mute 按钮；set_muted 显式写入"],
				["opts.no_end / width / state_key", "no_end: true 隐藏 End 按钮；width: cui_size 默认 fill；state_key 自定义状态键前缀"],
				["返回值", "Dictionary：{\"flags\": 位掩码(MUTE=1, END=2), \"mute\": bool, \"end\": bool, \"muted\": 当前静音布尔, \"state\": 本次状态整数}。组件本身不结束音频流，收到 end=true 后由应用关闭会话"],
			],
		},
	}

func _get_avatar_image() -> Image:
	if _avatar_img != null:
		return _avatar_img
	_avatar_img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var dx = float(x - 32) / 32.0
			var dy = float(y - 32) / 32.0
			var d = sqrt(dx * dx + dy * dy)
			var c = Color(0.36 + 0.25 * (float(x) / 63.0), 0.42 + 0.2 * (1.0 - float(y) / 63.0), 0.95, 1.0)
			if d < 0.26 or (d > 0.42 and d < 0.72 and y < 22):
				c = Color(0.92, 0.95, 1.0, 1.0)
			_avatar_img.set_pixel(x, y, c)
	return _avatar_img

func _get_art_image() -> Image:
	if _art_img != null:
		return _art_img
	_art_img = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var u = float(x) / 127.0
			var v = float(y) / 127.0
			var r = 0.16 + 0.55 * u
			var g = 0.12 + 0.22 * (1.0 - v)
			var b = 0.42 + 0.48 * v
			if absf(sin(u * 9.0 + v * 6.0)) > 0.94:
				r = minf(1.0, r + 0.35)
				g = minf(1.0, g + 0.2)
			_art_img.set_pixel(x, y, Color(r, g, b, 1.0))
	return _art_img

func _synth_levels(n: int, phase: float) -> Array:
	var out: Array = []
	for i in range(n):
		var t = float(i) * 0.19 + phase
		var env = 0.35 + 0.3 * sin(t * 0.23) + 0.2 * sin(t * 0.71)
		var v = clampf(env + 0.25 * absf(sin(t * 1.7)), 0.04, 1.0)
		out.append(v)
	return out

func _now_s() -> float:
	return float(Time.get_ticks_msec()) / 1000.0

func _preview_composer_log(view, scroll_id: String, box_w: int) -> void:
	view.scroll_begin({"id": scroll_id, "width": box_w, "height": 250, "pad": 8, "gap": 2})
	view.column_begin({"width": box_w - 18, "gap": 2})
	var count = _chat_msgs.size()
	for i in range(count):
		var m: Dictionary = _chat_msgs[i]
		var prev_same = i > 0 and bool(_chat_msgs[i - 1]["mine"]) == bool(m["mine"])
		var next_same = i + 1 < count and bool(_chat_msgs[i + 1]["mine"]) == bool(m["mine"])
		var mo = {
			"mine": bool(m["mine"]),
			"author": str(m["author"]),
			"time": str(m["time"]),
			"markdown": bool(m.get("markdown", false)),
			"grouped": prev_same,
			"last_in_group": not next_same,
		}
		view.cui_call("chat_message", [str(m["text"]), mo])
	if _pending_reply != "":
		view.cui_call("typing_indicator", ["CUI 助手"])
	view.column_end()
	view.scroll_end()

func preview(page_id: String, view) -> void:
	match page_id:
		"chat_message":
			view.column_begin({"width": 660, "gap": 6})
			view.cui_call("chat_divider", ["Today"])
			view.cui_call("chat_message", ["你好！CUI 的聊天气泡支持分组、Markdown 和自定义头像。", {"author": "CUI 助手", "time": "09:40", "avatar": _get_avatar_image(), "last_in_group": true}])
			view.cui_call("chat_message", ["它还能自动把连续消息叠在一起，只画一次头像。", {"author": "CUI 助手", "grouped": true, "last_in_group": true}])
			view.cui_call("chat_message", ["太棒了，我来发一条 **Markdown** 消息试试：\n\n- 支持 `行内代码` 与 [文档链接](https://example.com/docs)\n- 支持任务列表与 **加粗强调**", {"author": "CUI 助手", "grouped": true, "last_in_group": true, "markdown": true}])
			view.cui_call("chat_message", ["写得不错，排版很紧凑！", {"role": "user", "mine": true, "grouped": false}])
			view.cui_call("chat_message", ["对了，状态行会跟在最后一组消息下面。", {"role": "user", "mine": true, "grouped": true, "status": "Read", "time": "09:41", "last_in_group": true}])
			view.secondary("提示：对方分组第一条不带头像、组末显示头像；本人消息组末显示已读状态（status + time）。")
			view.column_end()

		"chat_composer":
			var now_ms = Time.get_ticks_msec()
			if _pending_reply != "" and now_ms >= _reply_due_ms:
				_chat_msgs.append({"text": _pending_reply, "mine": false, "author": "CUI 助手", "time": Time.get_time_string_from_system().substr(0, 5), "markdown": true})
				_pending_reply = ""
			if _chat_msgs.size() > 40:
				_chat_msgs = _chat_msgs.slice(_chat_msgs.size() - 30)
			_preview_composer_log(view, "demo_aicm_comp_scroll", 660)
			view.gap(6)
			var rec_sec = 0.0
			if view.get_ui_state("demo_aicm_comp_main:buf:recording", false):
				rec_sec = fmod(_now_s(), 59.0)
			var lv = _synth_levels(140, _now_s() * 5.0)
			var r = view.cui_call("chat_composer", ["demo_aicm_comp_main", {
				"placeholder": "输入消息，Enter 发送，Shift+Enter 换行…",
				"width": 660,
				"busy": _pending_reply != "",
				"mic": true,
				"attachments": _comp_attachments,
				"models": _comp_models,
				"model": 1,
				"levels": lv,
				"record_seconds": rec_sec,
			}])
			if bool(r["attach"]):
				_comp_attachments.append("附件_%d.log" % (_comp_attachments.size() + 1))
			if bool(r["remove"]):
				var ri = int(r["removed"])
				if ri >= 0 and ri < _comp_attachments.size():
					_comp_attachments.remove_at(ri)
			if bool(r["stop"]):
				_pending_reply = ""
				_chat_last_event = "已点击 Stop 停止生成"
			if bool(r["record"]):
				_chat_last_event = "开始语音录制（再点发送或 Esc 取消）"
			if bool(r["cancel"]):
				_chat_last_event = "已取消录音"
			if bool(r["voice"]):
				_chat_msgs.append({"text": "[语音消息] 时长约 3s（录音发送事件 voice=true）", "mine": true, "author": "我", "time": Time.get_time_string_from_system().substr(0, 5), "markdown": false})
				_chat_last_event = "发送了一条语音消息"
			if bool(r["send"]):
				var txt = str(r["submitted"])
				if txt.strip_edges() != "":
					_chat_msgs.append({"text": txt, "mine": true, "author": "我", "time": Time.get_time_string_from_system().substr(0, 5), "markdown": false})
					_pending_reply = "收到你的消息：「**" + txt.replace("\"", "'").left(40) + "**」。\n\n这是预览脚本把提交文本加入成员数组后渲染的真实气泡列表。"
					_reply_due_ms = now_ms + 1200
					_chat_last_event = "发送成功（模型 #" + str(r["model"]) + "）"
			view.secondary(_chat_last_event + "  |  剩余草稿长度: %d" % str(r["text"]).length())

		"chat_divider":
			view.column_begin({"width": 600, "gap": 10})
			view.cui_call("chat_message", ["昨天那条消息我已经改好并发 PR 了。", {"mine": false, "author": "Reviewer", "time": "18:02"}])
			view.cui_call("chat_divider", ["Today"])
			view.cui_call("chat_message", ["早！今天把文档页也补齐一下？", {"mine": true, "status": "Delivered", "time": "09:12"}])
			view.cui_call("chat_divider", ["—— 新消息 3 条 ——"])
			view.cui_call("chat_message", ["没问题，顺便加上实时预览。", {"mine": false, "author": "Reviewer", "time": "09:13"}])
			view.secondary("label 直接作为 args[0] 传入，例如 \"Today\"、\"昨天\" 或 \"未读消息\"。")
			view.column_end()

		"typing_indicator":
			view.column_begin({"width": 600, "gap": 12})
			view.cui_call("chat_message", ["我正在整理代码审查意见，稍等…", {"author": "CUI 助手", "time": "10:30"}])
			view.cui_call("typing_indicator", ["CUI 助手"])
			view.cui_call("typing_indicator", ["Reviewer"])
			view.cui_call("typing_indicator", [null])
			view.secondary("最后一条 args[0] 传了 null：CUI 只画三点气泡（头像显示 ?），不画右侧 \"is typing\" 文字。")
			view.column_end()

		"reasoning_block":
			if _reason_start_ms < 0:
				_reason_start_ms = Time.get_ticks_msec()
			var secs = float(Time.get_ticks_msec() - _reason_start_ms) / 1000.0
			view.row_begin({"width": 620, "gap": 10, "align": "center"})
			if view.button("切换 thinking=" + str(not _reason_thinking) + "###aicm_r_toggle", {"variant": "outline", "size": "sm"}):
				_reason_thinking = not _reason_thinking
				if _reason_thinking:
					_reason_start_ms = Time.get_ticks_msec()
			if view.button("自定义标题: " + str(_reason_custom_title) + "###aicm_r_title", {"variant": "ghost", "size": "sm"}):
				_reason_custom_title = not _reason_custom_title
			view.row_end()
			view.column_begin({"width": 620, "gap": 12})
			var opts1 = {"thinking": _reason_thinking, "seconds": secs}
			if _reason_custom_title:
				opts1["title"] = "深度推理过程（自定义标题）"
			var open1 = view.cui_call("reasoning_begin", ["demo_aicm_reason_main", opts1])
			if open1:
				view.text("1. 先读取用户问题中的核心约束：需要全部注册 handler 且写独立文档页。\n2. 检索 cui.h 中函数签名与 cui.c 中的 begin/end 配对语义。\n3. 确认 reasoning_begin 仅在折叠体打开时返回 true，因此这里才绘制并调用 reasoning_end。", {"width": "fill", "size": 13, "color": "text_secondary", "line_height": 1.5})
				view.cui_call("reasoning_end", [])
			view.secondary("上方块 reasoning_begin 本帧返回: " + str(open1) + "（thinking=%s, %.1fs）。点标题栏可手动展开/收起。" % [str(_reason_thinking), secs])
			var open2 = view.cui_call("reasoning_begin", ["demo_aicm_reason_second", {"thinking": false, "seconds": 8.0, "title": "已完成的历史思考（默认收起，点击展开）"}])
			if open2:
				view.muted("历史思考内容：验证所有 opts 字段均已 memset 为 0，并正确处理了可空字符串与 arena 数组生命周期。")
				view.cui_call("reasoning_end", [])
			view.column_end()

		"tool_call":
			view.column_begin({"width": 620, "gap": 8})
			view.cui_call("tool_call", ["demo_aicm_tc_read", "read_file", {
				"status": "done", "detail": "src/cui_view.cpp", "icon": "file",
				"input": "{\"path\": \"src/cui_view.cpp\", \"offset\": 1, \"limit\": 120}",
				"output": "void CuiView::_process(double delta) {\n    impl_->process(this, delta);\n}",
				"seconds": 0.24,
			}])
			view.cui_call("tool_call", ["demo_aicm_tc_search", "grep_search", {
				"status": "running", "detail": "\"reasoning_begin\" 在 third_party/ 中", "icon": "search", "seconds": 0.0,
			}])
			view.cui_call("tool_call", ["demo_aicm_tc_patch", "apply_patch", {
				"status": "failed", "detail": "src/register_types.cpp", "icon": "pencil",
				"input": "{\"file\": \"src/register_types.cpp\", \"hunk\": 3}",
				"output": "Error: context lines do not match target file (line 18).",
				"seconds": 1.82,
			}])
			view.cui_call("tool_call", ["demo_aicm_tc_wait", "run_tests", {
				"status": "pending", "detail": "等待构建锁释放…", "seconds": 0.0,
			}])
			view.secondary("点击带 input/output 的行可展开查看 JSON 参数与返回结果；状态图标和失败红框自动随 status 变化。")
			view.column_end()

		"agent_plan":
			view.column_begin({"width": 620, "gap": 10})
			var idx = view.cui_call("agent_plan", ["demo_aicm_plan_main", _plan_steps, {"title": "实现全组件封装计划"}])
			if int(idx) >= 0:
				_plan_clicked = int(idx)
				var cur = str(_plan_steps[_plan_clicked]["status"])
				var nxt = "running" if cur == "pending" else ("done" if cur == "running" else "pending")
				_plan_steps[_plan_clicked]["status"] = nxt
			view.row_begin({"width": 620, "gap": 10, "align": "center"})
			if view.button("推进全部状态###aicm_plan_next", {"variant": "outline", "size": "sm"}):
				for i in range(_plan_steps.size()):
					var s = str(_plan_steps[i]["status"])
					if s == "running":
						_plan_steps[i]["status"] = "done"
						if i + 1 < _plan_steps.size():
							_plan_steps[i + 1]["status"] = "running"
						break
			if view.button("重置计划###aicm_plan_reset", {"variant": "ghost", "size": "sm"}):
				_plan_steps[0]["status"] = "done"
				_plan_steps[1]["status"] = "done"
				_plan_steps[2]["status"] = "running"
				_plan_steps[3]["status"] = "pending"
			view.secondary("上次点击步骤索引: " + str(_plan_clicked) + "（点击步骤行可直接切换其状态）")
			view.row_end()
			view.column_end()

		"agent_status":
			var t = fmod(_now_s(), 95.0)
			view.row_begin({"width": 620, "gap": 12, "wrap": true, "align": "center"})
			view.cui_call("agent_status", ["正在读取并索引代码文件", {"status": "running", "seconds": t}])
			view.cui_call("agent_status", ["排队等待工具配额", {"status": "pending", "icon": "clock", "seconds": 14.0}])
			view.cui_call("agent_status", ["已生成 3 个文件的补丁", {"status": "done", "seconds": 65.0}])
			view.cui_call("agent_status", ["单元测试断言失败", {"status": "failed", "seconds": 9.0}])
			view.row_end()
			view.secondary("第一项 seconds 每帧实时增长，可观察超过 60 秒后自动切换为 \"Xm YYs\" 格式；running 文字带流光。")

		"model_picker":
			var models = [
				{"name": "CUI-Sonar 2", "detail": "速度快，适合日常问答与总结", "icon": "zap"},
				{"name": "CUI-Opus Max", "detail": "复杂多步推理与架构设计", "badge": "New", "icon": "sparkles"},
				{"name": "CUI-Vision Pro", "detail": "支持截图、图表与文档理解", "icon": "globe"},
			]
			view.row_begin({"width": 620, "gap": 24, "align": "center"})
			var r1 = view.cui_call("model_picker", ["demo_aicm_mp_main", models, 1, {"placement": "bottom_start"}])
			var r2 = view.cui_call("model_picker", ["demo_aicm_mp_ghost", models, 0, {"ghost": true, "placement": "top_start"}])
			view.row_end()
			if bool(r1["changed"]):
				_picked_model = str(models[int(r1["selected"])]["name"])
			view.secondary("右侧为 ghost=true（透明无边框）+ placement=top_start；左侧选中项: " + _picked_model + "（下标 " + str(r1["selected"]) + "）")

		"prompt_suggestions":
			var sugs = [
				{"icon": "sparkles", "title": "解释 CUI 的布局引擎", "detail": "了解 row/column/box 如何计算尺寸"},
				{"icon": "chart_line", "title": "生成一份性能报告", "detail": "统计最近 24 小时的帧耗时分布"},
				{"icon": "search", "title": "查找未封装的 API", "detail": "对比 cui.h 与扩展注册表差异"},
				{"icon": "file", "title": "重构这段 GDScript", "detail": "让状态逻辑更清晰、更健壮"},
			]
			var idx = view.cui_call("prompt_suggestions", ["demo_aicm_ps_main", sugs, {"columns": 2}])
			if int(idx) >= 0:
				_sug_selected = int(idx)
				_sug_prompt = str(sugs[_sug_selected]["title"])
			view.column_begin({"width": 620, "gap": 8})
			view.secondary("点击任意建议卡（args[2] 也可直接写整数列数 2）")
			if _sug_selected >= 0:
				view.label("已选建议 #%d：%s" % [_sug_selected + 1, _sug_prompt])
			else:
				view.muted("尚未点击建议卡片")
			view.column_end()

		"context_meter":
			view.row_begin({"width": 620, "gap": 26, "align": "center"})
			view.cui_call("context_meter", ["demo_aicm_ctx_low", 64000, 200000, {
				"unit": "tokens",
				"parts": [{"label": "System", "value": 12000}, {"label": "Chat", "value": 52000}],
			}])
			view.cui_call("context_meter", ["demo_aicm_ctx_cur", _ctx_used, 200000, {
				"unit": "tokens",
				"parts": [
					{"label": "System prompt", "value": 14000, "color": "info"},
					{"label": "Conversation", "value": maxf(0.0, _ctx_used - 52000.0), "color": "accent"},
					{"label": "Tool outputs", "value": 38000, "color": "warning"},
				],
			}])
			view.cui_call("context_meter", ["demo_aicm_ctx_high", 194000, 200000, {"unit": "tokens"}])
			view.row_end()
			view.row_begin({"width": 620, "gap": 10, "align": "center"})
			if view.button("+20k tokens###aicm_ctx_add", {"variant": "outline", "size": "sm"}):
				_ctx_used = minf(199000.0, _ctx_used + 20000.0)
			if view.button("重置###aicm_ctx_reset", {"variant": "ghost", "size": "sm"}):
				_ctx_used = 124000.0
			view.secondary("中间当前用量: %.0f%%（>80%% 变黄、>95%% 变红）。悬停圆环查看构成明细。" % (_ctx_used / 200000.0 * 100.0))
			view.row_end()

		"citation":
			view.column_begin({"width": 640, "gap": 12})
			view.row_begin({"width": 640, "gap": 6, "align": "center", "wrap": true})
			view.label("CUI 采用立即模式构建 UI")
			if view.cui_call("citation", [1, {"title": "CUI 设计白皮书", "url": "https://docs.cui.dev/architecture/immediate-mode", "snippet": "每一帧根据最新状态重建布局树，控件状态通过 id 散列持久保存。"}]):
				_cite_clicked = 1
			view.label("，并在帧末统一提交绘制指令")
			if view.cui_call("citation", [2, {"title": "渲染器管线说明", "url": "https://graphics.cui.dev/renderer/batch", "snippet": "顶点与索引缓冲批量合批，减少 draw call 数量。"}]):
				_cite_clicked = 2
			view.label("。")
			view.row_end()
			view.row_begin({"width": 640, "gap": 8, "align": "center"})
			view.secondary("纯 URL 字符串参数：")
			if view.cui_call("citation", [3, "https://github.com/example/cui"]):
				_cite_clicked = 3
			view.secondary("省略 source：")
			if view.cui_call("citation", [4]):
				_cite_clicked = 4
			view.row_end()
			view.secondary("把鼠标悬停在域名胶囊上查看来源标题与摘要悬浮卡。上次点击引用编号: " + str(_cite_clicked))
			view.column_end()

		"source_list":
			var srcs = [
				{"title": "Godot GDExtension C++ 开发指南", "url": "https://docs.godotengine.org/en/stable/tutorials/scripting/gdextension"},
				{"title": "CUI Header 单头文件参考手册", "url": "https://github.com/example/cui/blob/main/cui.h"},
				{"title": "立即模式 UI 与保留模式的取舍", "url": "https://ui-notes.example.org/im-vs-retained"},
				{"title": "软件渲染器批处理性能基准", "url": "https://benchmarks.example.org/cui/sw-batch"},
			]
			var idx = view.cui_call("source_list", ["demo_aicm_src_main", srcs])
			if int(idx) >= 0:
				_src_clicked = int(idx)
			view.column_begin({"width": 660, "gap": 8})
			view.secondary("横向卡片超出 660px 容器可滚动；点击卡片返回 0 基索引。")
			if _src_clicked >= 0:
				view.label("已点击来源 #%d：%s" % [_src_clicked + 1, str(srcs[_src_clicked]["title"])])
			view.column_end()

		"comment_thread":
			view.column_begin({"width": 640, "gap": 2})
			var r0 = view.cui_call("comment", ["demo_aicm_cm_root", "林小满", "这个 AI 与语音组件页签做得太精致了，文档也很清楚！", {"time": "2h ago", "likes": 18, "liked": false, "badge": "Maintainer", "depth": 0}])
			var r1 = view.cui_call("comment", ["demo_aicm_cm_r1", "张工", "同感，特别是 reasoning 折叠动画非常顺滑。", {"time": "1h ago", "likes": 5, "liked": true, "depth": 1}])
			var r2 = view.cui_call("comment", ["demo_aicm_cm_r2", "Lin", "补充一点：录音状态下也能看到实时声纹。", {"time": "32m ago", "likes": 0, "depth": 2, "edited": true}])
			if bool(r0["like"]) or bool(r0["reply"]):
				_comment_note = "主评论触发: " + ("LIKE" if bool(r0["like"]) else "REPLY")
			if bool(r1["like"]) or bool(r1["reply"]):
				_comment_note = "回复#1 触发: " + ("LIKE" if bool(r1["like"]) else "REPLY")
			if bool(r2["like"]) or bool(r2["reply"]):
				_comment_note = "回复#2 触发: " + ("LIKE" if bool(r2["like"]) else "REPLY")
			view.gap(6)
			view.secondary(_comment_note + "  |  主评论当前 likes=" + str(r0["likes"]) + " liked=" + str(r0["liked"]))
			view.column_end()

		"control_tile":
			view.row_begin({"width": 620, "gap": 12})
			var t1 = view.cui_call("control_tile", ["智能吸顶灯", true, {"icon": "sun", "width": 180, "detail": "亮度 80%"}])
			var t2 = view.cui_call("control_tile", ["新风系统", false, {"icon": "zap", "width": 180}])
			var t3 = view.cui_call("control_tile", ["家庭安防", true, {"icon": "shield", "width": 180, "color": "#16a34a"}])
			view.row_end()
			var w1 = view.cui_call("control_tile", ["全屋音响联动模式", true, {"icon": "monitor", "wide": true, "width": 340, "detail": "客厅 + 书房 2 台设备在线"}])
			view.secondary("磁贴状态：灯=%s 新风=%s 安防=%s 联动=%s（点击磁贴翻转，label 即内部 id）" % [str(t1["on"]), str(t2["on"]), str(t3["on"]), str(w1["on"])])

		"now_playing":
			var now_ms = Time.get_ticks_msec()
			var dt = clampf(float(now_ms - _np_last_ms) / 1000.0, 0.0, 0.25) if _np_last_ms > 0 else 0.0
			_np_last_ms = now_ms
			if _np_playing:
				_np_pos += dt
			if _np_pos > 214.0:
				_np_pos = 0.0
			var tr: Dictionary = _np_tracks[_np_track]
			view.row_begin({"width": 700, "gap": 18, "align": "start"})
			var r1 = view.cui_call("now_playing", ["demo_aicm_np_main", {
				"title": tr["title"], "artist": tr["artist"], "art": _get_art_image(),
				"art_color": tr["color"], "duration": 214.0, "set_position": _np_pos, "set_playing": _np_playing,
				"width": 360,
			}])
			var r2 = view.cui_call("now_playing", ["demo_aicm_np_compact", {
				"title": "Compact 模式", "artist": "无封面色块示例", "art_color": tr["color"],
				"duration": 180.0, "compact": true, "width": 290, "position": 55.0,
			}])
			view.row_end()
			_np_pos = float(r1["position"])
			_np_playing = bool(r1["playing"])
			if bool(r1["prev"]):
				_np_track = (_np_track + _np_tracks.size() - 1) % _np_tracks.size()
				_np_pos = 0.0
				_np_event = "上一首：切换到 " + str(_np_tracks[_np_track]["title"])
			if bool(r1["next"]):
				_np_track = (_np_track + 1) % _np_tracks.size()
				_np_pos = 0.0
				_np_event = "下一首：切换到 " + str(_np_tracks[_np_track]["title"])
			if bool(r1["toggle"]):
				_np_event = "播放状态切换为: " + ("播放中" if _np_playing else "已暂停")
			if bool(r1["seek"]):
				_np_event = "拖动定位到 %.1f 秒" % _np_pos
			view.secondary(_np_event + "（当前 %.1fs / %.0fs）" % [_np_pos, float(r1["duration"])])

		"voice_orb":
			view.row_begin({"width": 620, "gap": 10, "align": "center", "wrap": true})
			var states = ["idle", "listening", "thinking", "speaking"]
			for s in states:
				var label = ("● " if s == _orb_state else "") + s + "###aicm_orb_" + s
				if view.button(label, {"variant": "outline", "size": "sm", "selected": s == _orb_state}):
					_orb_state = s
			view.row_end()
			var lvl = 0.45 + 0.4 * absf(sin(_now_s() * 3.2))
			if _orb_state == "idle":
				lvl = 0.12 + 0.06 * sin(_now_s() * 1.5)
			view.row_begin({"width": 620, "gap": 32, "align": "center"})
			if view.cui_call("voice_orb", ["demo_aicm_orb_main", _orb_state, lvl, {"size": 170}]):
				_orb_clicks += 1
			if view.cui_call("voice_orb", ["demo_aicm_orb_custom", "speaking", lvl * 0.8, {"size": 110, "color": "#14b8a6"}]):
				_orb_clicks += 1
			view.column_begin({"width": 220, "gap": 6})
			view.label("state = " + _orb_state)
			view.muted("模拟电平 level = %.2f" % lvl)
			view.muted("累计点击次数: " + str(_orb_clicks))
			view.column_end()
			view.row_end()
			view.secondary("点击光球试试：光球会随 level 呼吸缩放，thinking 状态外圈出现旋转圆点。")

		"voice_wave":
			var now_ms = Time.get_ticks_msec()
			if now_ms - _wave_last_push >= 33:
				_wave_last_push = now_ms
				_wave_levels.append(0.2 + 0.65 * absf(sin(_now_s() * 7.3)) * absf(cos(_now_s() * 2.1)))
				_wave_owners.append("you" if fmod(_now_s(), 4.0) < 2.6 else "reply")
				if _wave_levels.size() > 260:
					_wave_levels.pop_front()
					_wave_owners.pop_front()
			view.column_begin({"width": 620, "gap": 8})
			view.label("1. 实时滚动声纹（不传 progress，新电平从右侧滚入，支持 owners 双人配色）")
			view.cui_call("voice_wave", ["demo_aicm_wv_live", _wave_levels, {"width": 600, "pitch": 3.6, "owners": _wave_owners}])
			view.gap(6)
			view.label("2. 整段可寻址声纹（progress 随播放自动推进，点击/拖动或按左右键可寻址）")
			var wnow_ms = Time.get_ticks_msec()
			var wdt = clampf(float(wnow_ms - _wave_last_ms) / 1000.0, 0.0, 0.25) if _wave_last_ms > 0 else 0.0
			_wave_last_ms = wnow_ms
			if _wave_playing:
				_wave_prog = fmod(_wave_prog + wdt * 0.12, 1.0)
			var clip_lv = _synth_levels(600, 1.3)
			var wopts = {"progress": _wave_prog, "width": 600, "pitch": 3.4, "set_progress": _wave_prog}
			if _wave_seek_jump >= 0.0:
				wopts["set_progress"] = _wave_seek_jump
			var wv = view.cui_call("voice_wave", ["demo_aicm_wv_clip", clip_lv, wopts])
			_wave_seek_jump = -1.0
			if bool(wv["changed"]):
				_wave_prog = float(wv["progress"])
				_wave_seek_msg = "用户手动寻址到新进度: %.3f" % _wave_prog
			view.row_begin({"width": 600, "gap": 10, "align": "center"})
			if view.button(("暂停进度" if _wave_playing else "继续播放") + "###aicm_wv_play", {"variant": "outline", "size": "sm"}):
				_wave_playing = not _wave_playing
			if view.button("跳到 25%###aicm_wv_s25", {"variant": "outline", "size": "sm"}):
				_wave_seek_jump = 0.25
			view.secondary(_wave_seek_msg + "  当前 progress = %.3f" % float(wv["progress"]))
			view.row_end()
			view.gap(6)
			view.label("3. voice_resample 纯函数：把 600 点重采样为 48 列峰值（静音段保持 -1）")
			var cols = view.cui_call("voice_resample", [clip_lv, 48])
			view.cui_call("voice_wave", ["demo_aicm_wv_resampled", cols, {"clip": true, "width": 600, "owner": "reply"}])
			view.secondary("voice_resample 返回类型 PackedFloat32Array，长度 = " + str(cols.size()) + "（-1.0 代表 CUI_VOICE_SILENT 静音段）")
			view.column_end()

		"voice_note":
			var now_ms = Time.get_ticks_msec()
			var dt = clampf(float(now_ms - _vn_last_ms) / 1000.0, 0.0, 0.25) if _vn_last_ms > 0 else 0.0
			_vn_last_ms = now_ms
			if _vn_play1:
				_vn_pos1 += dt * _vn_speed1
			if _vn_play2:
				_vn_pos2 += dt * 1.0
			var lv1 = _synth_levels(240, 0.7)
			var lv2 = _synth_levels(200, 2.4)
			var r1 = view.cui_call("voice_note", ["demo_aicm_vn_other", lv1, {
				"mine": false, "duration": 18.0, "width": 330,
				"set_position": _vn_pos1, "set_speed": _vn_speed1, "set_playing": _vn_play1,
			}])
			_vn_pos1 = fmod(float(r1["position"]), 18.0)
			_vn_play1 = bool(r1["playing"])
			_vn_speed1 = float(r1["speed"])
			var r2 = view.cui_call("voice_note", ["demo_aicm_vn_mine", lv2, {
				"mine": true, "duration": 11.5, "width": 330,
				"set_position": _vn_pos2, "set_playing": _vn_play2,
			}])
			_vn_pos2 = fmod(float(r2["position"]), 11.5)
			_vn_play2 = bool(r2["playing"])
			view.secondary("上方为对方语音（mine=false），下方为本人语音（mine=true）。点击 1x 胶囊可循环 1x → 1.5x → 2x；第一条倍速 = %.1fx" % _vn_speed1)

		"voice_session":
			if _vs_levels.is_empty():
				_vs_levels = _synth_levels(220, 0.0)
				for i in range(220):
					_vs_owners.append("you" if (i % 60) < 32 else "reply")
			var phase = _now_s()
			if _vs_state == "listening":
				_vs_levels.append(0.25 + 0.6 * absf(sin(phase * 8.0)))
				_vs_owners.append("you")
			elif _vs_state == "speaking":
				_vs_levels.append(0.3 + 0.6 * absf(cos(phase * 9.0)))
				_vs_owners.append("reply")
			else:
				_vs_levels.append(-1.0)
				_vs_owners.append("reply")
			if _vs_levels.size() > 220:
				_vs_levels.pop_front()
				_vs_owners.pop_front()
			view.column_begin({"width": 620, "gap": 10})
			view.row_begin({"width": 620, "gap": 8, "wrap": true})
			for st in ["listening", "thinking", "speaking", "muted"]:
				if view.button(st + "###aicm_vs_" + st, {"variant": "outline", "size": "sm", "selected": _vs_state == st}):
					_vs_state = st
			view.row_end()
			var spk = "reply" if _vs_state == "speaking" else "you"
			var vs_now = Time.get_ticks_msec()
			var vs_dt = clampf(float(vs_now - _vs_last_ms) / 1000.0, 0.0, 0.25) if _vs_last_ms > 0 else 0.0
			_vs_last_ms = vs_now
			if _vs_state == "speaking" or _vs_state == "listening":
				_vs_said_prog = fmod(_vs_said_prog + vs_dt * 0.18, 1.0)
			var full_line = "你好，请帮我总结一下这个 CUI 库的语音能力。下面我会继续介绍波形、语音消息和实时会话组件。"
			var said_n = clampi(int(floor(float(full_line.length()) * _vs_said_prog)), 0, full_line.length())
			var said_part = full_line.substr(0, said_n)
			var rest_part = full_line.substr(said_n)
			var r = view.cui_call("voice_session", ["demo_aicm_vs_main", _vs_state, _vs_levels, {
				"owners": _vs_owners,
				"speaker": spk,
				"transcript": said_part if not said_part.is_empty() else "…",
				"upcoming": rest_part,
				"you": "我",
				"assistant": "CUI 助手",
				"width": 600,
			}])
			if bool(r["mute"]):
				_vs_event = "点击了静音按钮，当前 muted = " + str(r["muted"]) + "（注意状态 state 也可设为 muted）"
			if bool(r["end"]):
				_vs_event = "点击了 End 按钮（返回 end=true）！"
			view.secondary(_vs_event)
			view.column_end()

