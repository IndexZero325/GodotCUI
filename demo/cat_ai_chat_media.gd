extends RefCounted

var _avatar_img: Image = null
var _art_img: Image = null

var _chat_msgs: Array = [
	{"text": "Hi! How can I quickly integrate this CUI widget library into Godot?", "mine": true, "author": "Me", "time": "10:21", "markdown": false},
	{"text": "Just drop a **CuiView** node into the scene and call `cui_call` in its `frame_callback`.\n\n- Supports **immediate-mode** drawing\n- Widget state is remembered automatically by `id`", "mine": false, "author": "CUI Assistant", "time": "10:21", "markdown": true},
	{"text": "Can Markdown and code blocks render directly inside bubbles?", "mine": true, "author": "Me", "time": "10:22", "markdown": false},
	{"text": "Yes, set `opts.markdown` to `true` to render with compact, adaptive-width Markdown layout.", "mine": false, "author": "CUI Assistant", "time": "10:22", "markdown": false},
]
var _comp_attachments: Array = ["requirements.md"]
var _comp_models: Array = [
	{"name": "CUI-Sonar 2", "detail": "Everyday chat and quick Q&A", "icon": "zap"},
	{"name": "CUI-Opus Max", "detail": "Complex reasoning and code generation", "badge": "New", "icon": "sparkles"},
	{"name": "CUI-Vision", "detail": "Image-text understanding and multimodal tasks", "icon": "globe"},
]
var _pending_reply: String = ""
var _reply_due_ms: int = 0
var _chat_last_event: String = "Ready: type below and press Enter or click the Send button"

var _reason_thinking: bool = true
var _reason_start_ms: int = -1
var _reason_custom_title: bool = false

var _plan_steps: Array = [
	{"title": "Search project files and symbol definitions", "detail": "Scanned 14 files under src/ and located the CuiView lifecycle", "status": "done"},
	{"title": "Analyze frame callback and texture upload timing", "detail": "Confirmed paint only reads pointers valid within the frame", "status": "done"},
	{"title": "Generate wrapper code and docs page", "detail": "Writing C++ handler and GDScript preview", "status": "running"},
	{"title": "Run syntax checks and regression tests", "detail": "Waiting for build slot", "status": "pending"},
]
var _plan_clicked: int = -1

var _picked_model: String = "CUI-Sonar 2"
var _sug_selected: int = -1
var _sug_prompt: String = ""

var _ctx_used: float = 124000.0
var _cite_clicked: int = -1
var _src_clicked: int = -1
var _comment_note: String = "Click the heart to like (auto-updates the count) or click Reply"

var _np_pos: float = 42.0
var _np_playing: bool = true
var _np_last_ms: int = 0
var _np_track: int = 0
var _np_tracks: Array = [
	{"title": "Midnight City Lights", "artist": "Neon Waves", "color": "#6366f1"},
	{"title": "Morning Jog Lo-Fi", "artist": "Coffee Beats", "color": "#f59e0b"},
	{"title": "Deep Focus Piano", "artist": "Studio Trio", "color": "#10b981"},
]
var _np_event: String = "Click play/pause, drag the progress bar, or switch tracks"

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
var _wave_seek_msg: String = "Playback advances automatically; click/drag the waveform or press Left/Right to seek"

var _vs_state: String = "listening"
var _vs_levels: Array = []
var _vs_owners: Array = []
var _vs_event: String = "Session active: click Mute to toggle mute or End to finish"
var _vn_speed1: float = 1.0
var _wave_seek_jump: float = -1.0

func category_name() -> String:
	return "AI & Collaboration"

func items() -> Array:
	return [
		{"id": "chat_message", "cat": "AI & Collaboration", "title": "Chat Bubble", "method": "chat_message", "brief": "Left/right-aligned message bubbles, grouped avatars, Markdown, and status", "methods": ["chat_message"]},
		{"id": "chat_composer", "cat": "AI & Collaboration", "title": "Chat Composer", "method": "chat_composer", "brief": "Attachment chips, model picker, voice recording, and send/stop flags", "methods": ["chat_composer"]},
		{"id": "chat_divider", "cat": "AI & Collaboration", "title": "Chat Divider", "method": "chat_divider", "brief": "Thin divider lines with a centered text label", "methods": ["chat_divider"]},
		{"id": "typing_indicator", "cat": "AI & Collaboration", "title": "Typing Indicator", "method": "typing_indicator", "brief": "Bouncing three-dot bubble and nickname label while someone is typing", "methods": ["typing_indicator"]},
		{"id": "reasoning_block", "cat": "AI & Collaboration", "title": "Reasoning Block", "method": "reasoning_begin", "brief": "Streaming shimmer title and collapsible scope for model reasoning", "methods": ["reasoning_begin", "reasoning_end"]},
		{"id": "tool_call", "cat": "AI & Collaboration", "title": "Tool Call", "method": "tool_call", "brief": "Tool name, expandable arguments/results, and task status icon", "methods": ["tool_call"]},
		{"id": "agent_plan", "cat": "AI & Collaboration", "title": "Agent Plan", "method": "agent_plan", "brief": "Agent plan card with a progress bar and connected step track", "methods": ["agent_plan"]},
		{"id": "agent_status", "cat": "AI & Collaboration", "title": "Agent Status", "method": "agent_status", "brief": "Shimmering capsule for the current task action with elapsed time", "methods": ["agent_status"]},
		{"id": "model_picker", "cat": "AI & Collaboration", "title": "Model Picker", "method": "model_picker", "brief": "Current model button and dropdown list with subtitles and badges", "methods": ["model_picker"]},
		{"id": "prompt_suggestions", "cat": "AI & Collaboration", "title": "Prompt Suggestions", "method": "prompt_suggestions", "brief": "Grid of icon suggestion cards to start a conversation", "methods": ["prompt_suggestions"]},
		{"id": "context_meter", "cat": "AI & Collaboration", "title": "Context Meter", "method": "context_meter", "brief": "Context window usage percentage ring with hover breakdown", "methods": ["context_meter"]},
		{"id": "citation", "cat": "AI & Collaboration", "title": "Inline Citation", "method": "citation", "brief": "Inline source label capsule with hover summary card", "methods": ["citation"]},
		{"id": "source_list", "cat": "AI & Collaboration", "title": "Source List", "method": "source_list", "brief": "Horizontally scrollable source card strip with click index", "methods": ["source_list"]},
		{"id": "comment_thread", "cat": "AI & Collaboration", "title": "Comment Thread", "method": "comment", "brief": "Nested replies with connector lines, likes, and badges", "methods": ["comment"]},
		{"id": "control_tile", "cat": "Voice & Media", "title": "Control Tile", "method": "control_tile", "brief": "Smart-home style large icon toggle tile with status row", "methods": ["control_tile"]},
		{"id": "now_playing", "cat": "Voice & Media", "title": "Now Playing", "method": "now_playing", "brief": "Cover art, track title, progress seeking, and playback controls", "methods": ["now_playing"]},
		{"id": "voice_orb", "cat": "Voice & Media", "title": "Voice Orb", "method": "voice_orb", "brief": "Organic voice interaction orb that breathes and morphs with loudness", "methods": ["voice_orb"]},
		{"id": "voice_wave", "cat": "Voice & Media", "title": "Voice Wave", "method": "voice_wave", "brief": "Fine dot waveform, dual-speaker colors, full-clip seeking, and resampling", "methods": ["voice_wave", "voice_resample"]},
		{"id": "voice_note", "cat": "Voice & Media", "title": "Voice Note", "method": "voice_note", "brief": "In-bubble voice playback, waveform progress bar, and speed toggle", "methods": ["voice_note"]},
		{"id": "voice_session", "cat": "Voice & Media", "title": "Voice Session", "method": "voice_session", "brief": "Dual-speaker timeline waveform, live transcript, and mute/end buttons", "methods": ["voice_session"]},
	]

func docs() -> Dictionary:
	return {
		"chat_message": {
			"intro": "Message bubble for AI chat interfaces. `mine` (or `opts.role: \"user\"`) creates a right-aligned accent bubble; incoming messages are left-aligned and show author and avatar when not grouped. Set `grouped: true` and `last_in_group` on consecutive messages from the same sender to stack them compactly and show the avatar or read status at the end of the group. With `markdown: true`, body text is rendered in compact adaptive Markdown.",
			"code": "var r = view.cui_call(\"chat_message\", [\"**Bold** and `code` content\", {\"mine\": false, \"author\": \"CUI Assistant\", \"time\": \"10:21\", \"markdown\": true, \"last_in_group\": true}])\nview.cui_call(\"chat_message\", [\"Got it, trying it right away!\", {\"mine\": true, \"status\": \"Read\", \"time\": \"10:22\", \"last_in_group\": true}])\nif r[\"link_clicked\"]:\n    print(\"Link clicked: \", r[\"link\"])",
			"opts": [
				["args[0] (text)", "Message body text, string"],
				["args[1] (opts.mine / role)", "mine: bool, whether this is your own message (right-aligned accent bubble); role accepts \"user\"/\"assistant\" (used when mine is not explicitly passed)"],
				["opts.author / time / status", "author: name above the first bubble from the other person; time: time string; status: status at the end of your message such as \"Read\""],
				["opts.grouped / last_in_group", "grouped: stack compactly continuing the previous message; last_in_group: show the avatar (other person) or status (self) at the end of the group"],
				["opts.avatar / opts.image", "Optional avatar image: Image object or image path string (numeric texture handle also supported); falls back to the name initial if omitted"],
				["opts.markdown", "bool, renders text with cui_markdown in compact mode; supports bold, lists, inline code, links, and task checkboxes"],
				["Returns", "Dictionary: {\"link\": link URL clicked this frame, \"link_clicked\": bool, \"hovered_link\": hovered link, \"task_offset\": task checkbox byte offset (or -1 if none), \"task_line\": line number, \"task_checked\": bool, \"height\": float} (non-markdown scalar fields use default values)"],
			],
		},
		"chat_composer": {
			"intro": "Bottom input area for AI chat: auto-growing multiline text box (Enter to send, Shift+Enter for newline), attachment chips (click x to remove), embedded model picker, microphone voice recorder, and send/stop button. Returns a flags bitmask plus decoded boolean fields; text is kept in a persistent `tstate` buffer, cleared automatically on send by default with the original text returned in `submitted`.",
			"code": "var r = view.cui_call(\"chat_composer\", [\"composer_main\", {\n    \"placeholder\": \"Ask anything...\", \"width\": 620, \"mic\": true, \"busy\": false,\n    \"attachments\": [\"a.pdf\"], \"models\": [{\"name\": \"Pro\"}, {\"name\": \"Fast\"}]\n}])\nif r[\"send\"]:\n    print(\"Sent message: \", r[\"submitted\"])\nif r[\"remove\"]:\n    print(\"Removed attachment index: \", r[\"removed\"])",
			"opts": [
				["args[0] (id)", "Component id string; default text buffer state key is \"<id>:buf\""],
				["opts.placeholder / busy", "placeholder: hint text (default \"Ask anything\"); when busy is true the send button becomes a stop square and Enter returns stop instead of sending"],
				["opts.attachments", "Array or PackedStringArray of attachment name strings; clicking x returns remove=true and removed=index (does not delete from the array; caller removes it)"],
				["opts.models / model", "models: [{name, detail, badge, icon}] model array (embedded picker only shown when passed); model is the initial selected index, persisted internally at \"<buf_key>:model\""],
				["opts.max_lines / width / cap", "max_lines: max line count, default 8; width: cui_size, default fill; cap: text buffer byte capacity, default 4096"],
				["opts.mic / recording / levels", "mic: show microphone button; recording is set true automatically by RECORD and false by CANCEL/VOICE internally (can also be controlled via opts.set_recording or opts.recording); levels is the waveform array (0..1) during recording"],
				["opts.record_seconds / opts.clear", "record_seconds: recording duration in seconds (shown as mm:ss next to recorder); clear: true clears the buffer before drawing"],
				["opts.initial_text / text / auto_clear", "initial_text (or text) is the text when the buffer is first created; auto_clear defaults to true (clears buffer on SEND and puts content into submitted)"],
				["opts.state_key / set_model / set_recording", "state_key sets a custom text buffer state key; set_model / set_recording explicitly write the corresponding state every frame"],
				["Returns", "Dictionary: {\"flags\": raw bitmask, \"send\", \"stop\", \"attach\", \"remove\", \"removed\"(-1 or index), \"model_flag\", \"model\"(current model index), \"record\", \"cancel\", \"voice\", \"recording\", \"text\"(remaining text), \"submitted\"(original text of this submission), \"buf_key\"}. C constants: SEND=1, STOP=2, ATTACH=4, REMOVE=8, MODEL=16, RECORD=32, CANCEL=64, VOICE=128"],
			],
		},
		"chat_divider": {
			"intro": "Chat timeline divider: two thin horizontal lines with a muted small label in between (typically \"Today\", \"Yesterday\" or a date). Width automatically fills the parent container.",
			"code": "view.cui_call(\"chat_divider\", [\"Today\"])",
			"opts": [
				["args[0] (label)", "Label text shown in the middle, default \"Today\""],
				["Returns", "true (returns null outside draw pass)"],
			],
		},
		"typing_indicator": {
			"intro": "Typing hint bubble for an incoming reply: 28px initial avatar on the left, three looping bouncing dots in a rounded bubble on the right, with \"<name> is typing\" shown next to it. When reduced motion is enabled, the dots stay still but remain visible.",
			"code": "view.cui_call(\"typing_indicator\", [\"CUI Assistant\"])",
			"opts": [
				["args[0] (name)", "Name of the person typing (used for avatar initial and right-side label); pass null to draw only dots in the bubble without the right-side text"],
				["Returns", "true (returns null outside draw pass)"],
			],
		},
		"reasoning_block": {
			"intro": "Collapsible model reasoning block: header bar has a shimmer (when thinking=true) and arrow; click to expand/collapse manually. Auto-collapses to \"Thought for Ns\". CUI only returns true and pushes a child container while the collapsible body is open (including during collapse animation), so only build content and call `reasoning_end` when it returns true; the handler uses `push_scope` internally to prevent leaks.",
			"code": "var is_open = view.cui_call(\"reasoning_begin\", [\"think1\", {\"thinking\": true, \"seconds\": 4.2}])\nif is_open:\n    view.text(\"Analyze context window budget first, then decide retrieval strategy...\", {\"width\": \"fill\", \"size\": 13, \"color\": \"text_secondary\"})\n    view.cui_call(\"reasoning_end\", [])",
			"opts": [
				["reasoning_begin args[0] (id)", "Collapsible block id string (CUI remembers expanded/collapsed state and manual user choice by id)"],
				["reasoning_begin args[1] (opts)", "{\"thinking\": bool, still thinking, \"seconds\": float, seconds thought, \"title\": custom title (optional, defaults to Thinking/Thought for)}"],
				["reasoning_end", "No arguments, returns bool: returns true when successfully paired and closed with the top-of-stack reasoning_begin; returns false and does not call the C function if there is no matching scope"],
				["Returns (begin)", "bool: true means the body is open for content (must pair with reasoning_end); false means collapsed, do not draw content or call end this frame"],
			],
		},
		"tool_call": {
			"intro": "Compact tool call row: status icon, monospace tool name, muted argument summary and elapsed time on the right. Clickable to expand details when input or output is present (JSON content is auto-formatted; output title shows Error when failed). Expand/collapse animation is driven by CUI internal state.",
			"code": "view.cui_call(\"tool_call\", [\"tc1\", \"read_file\", {\"status\": \"done\", \"detail\": \"src/main.cpp\", \"input\": \"{\\\"path\\\": \\\"src/main.cpp\\\"}\", \"output\": \"// 142 lines\", \"seconds\": 0.42, \"icon\": \"file\"}])",
			"opts": [
				["args[0] (id) / args[1] (name)", "Unique component id string; tool name string (shown in monospace)"],
				["opts.status", "Task status: \"pending\"/\"running\"/\"done\"/\"failed\"/\"skipped\" (or integer 0..4), default pending; icon changes with status"],
				["opts.icon / detail", "icon: custom left icon name (default terminal icon); detail: muted note to the right of the tool name (such as file path or query)"],
				["opts.input / output", "Input/output text (JSON strings preferred); row is not expandable if neither is passed"],
				["opts.seconds", "Elapsed seconds, shown left of status icon when >0 and not pending; 0 hides it"],
				["Returns", "true (returns null outside draw pass)"],
			],
		},
		"agent_plan": {
			"intro": "Agent execution plan card: header title with `done / count` progress and a thin progress bar; steps below sit on a connected track. Icons show hollow/spinner/check/cross by status, running step titles shimmer, and failed step details turn red. Returns the 0-based index of the clicked step.",
			"code": "var clicked = view.cui_call(\"agent_plan\", [\"plan1\", [\n    {\"title\": \"Gather context\", \"status\": \"done\"},\n    {\"title\": \"Write patch\", \"detail\": \"Modify core renderer\", \"status\": \"running\"},\n    {\"title\": \"Run tests\", \"status\": \"pending\"}\n], {\"title\": \"Execution plan\"}])\nif clicked >= 0:\n    print(\"Clicked step \", clicked)",
			"opts": [
				["args[0] (id)", "Unique plan card id"],
				["args[1] (steps)", "Step array: elements are Dictionary {\"title\": text, \"detail\": optional subtext (can be empty), \"status\": task status string or integer}, or pass a title string directly"],
				["opts.title", "Card header title, defaults to \"Plan\""],
				["Returns", "int: index of clicked step this frame, or -1 if none"],
			],
		},
		"agent_status": {
			"intro": "Single-line compact status capsule showing what the agent is currently doing and elapsed time: running/pending shows a three-dot loader or given icon on the left with shimmering text; done/failed shows the matching status icon. Durations over 60 seconds format as `1m 05s`.",
			"code": "view.cui_call(\"agent_status\", [\"Searching codebase\", {\"status\": \"running\", \"seconds\": 42.0}])",
			"opts": [
				["args[0] (text)", "Status text (such as \"Searching files\")"],
				["opts.status", "Task status \"pending\"/\"running\"/\"done\"/\"failed\"/\"skipped\" or integer, default pending"],
				["opts.seconds", "Elapsed seconds (float); 0 hides the time suffix"],
				["opts.icon", "Leading icon name when not in running state (falls back to default status icon if omitted)"],
				["Returns", "true (returns null outside draw pass)"],
			],
		},
		"model_picker": {
			"intro": "Model picker dropdown button: shows the selected model icon and name; click to open a menu listing each model name, badge, detail, and selection checkmark, with mouse and keyboard arrow/Enter support. Selected index is persisted across frames in `istate` inside the handler.",
			"code": "var r = view.cui_call(\"model_picker\", [\"mp1\", [\n    {\"name\": \"Fast\", \"detail\": \"Low latency\", \"icon\": \"zap\"},\n    {\"name\": \"Pro\", \"detail\": \"Strong reasoning\", \"badge\": \"Pro\", \"icon\": \"sparkles\"}\n], 0, {\"placement\": \"bottom_start\"}])\nif r[\"changed\"]:\n    print(\"Selected model index: \", r[\"selected\"])",
			"opts": [
				["args[0] (id)", "Picker id"],
				["args[1] (models)", "Model array: elements are {\"name\", \"detail\"(optional), \"badge\"(optional), \"icon\"(optional)} or plain string names"],
				["args[2] (selected_init or opts)", "Initial selected index (integer, default 0; out-of-range values are shown as 0 by CUI). If the 3rd argument is a Dictionary, it is treated as opts and initial index is 0"],
				["args[3] (opts) / opts.ghost", "args[3] is opts when args[2] is an index; ghost: true removes button background and border until hover (good for embedding in an input toolbar)"],
				["opts.placement", "Popup direction: \"bottom_start\" (handler default)/\"bottom\"/\"bottom_end\"/\"top_start\"/\"top\" or other placement names or integers"],
				["opts.state_key / set_selected", "state_key defaults to \"<id>:selected\"; set_selected explicitly writes the index; view.clear_state(key) resets it"],
				["Returns", "Dictionary: {\"changed\": whether selection changed this frame, \"selected\": current index, \"index\": same as selected, \"state_key\": state key}. A placeholder button can also be drawn safely when count is 0"],
			],
		},
		"prompt_suggestions": {
			"intro": "Starter suggestion card grid for new sessions: each card shows an icon (optional), bold title, and muted subtitle, with a diagonal arrow appearing at the top-right on hover. Great for the empty-chat first screen to prompt quick questions.",
			"code": "var idx = view.cui_call(\"prompt_suggestions\", [\"sug1\", [\n    {\"icon\": \"sparkles\", \"title\": \"Explain this code\", \"detail\": \"Walk through core logic line by line\"},\n    {\"icon\": \"chart_line\", \"title\": \"Summarize data trends\", \"detail\": \"Highlight key changes\"}\n], {\"columns\": 2})\nif idx >= 0:\n    print(\"Clicked suggestion card \", idx)",
			"opts": [
				["args[0] (id)", "Unique suggestion group id"],
				["args[1] (items)", "Suggestion array: elements are {\"icon\": optional icon name, \"title\": title, \"detail\": optional detail} or a title string"],
				["args[2] (opts or columns)", "opts Dictionary ({\"columns\": column count}) or pass an integer column count directly; default 2 columns (CUI switches to 1 column on narrow screens)"],
				["Returns", "int: 0-based index of clicked suggestion card, or -1 if none"],
			],
		},
		"context_meter": {
			"intro": "Small ring for context window usage plus percentage number: accent color by default, amber warning above 80%, red danger above 95%. Hovering or keyboard focus opens a breakdown card showing used/total units, segmented bar, part legends, and threshold warnings.",
			"code": "view.cui_call(\"context_meter\", [\"ctx1\", 124000, 200000, {\n    \"unit\": \"tokens\",\n    \"parts\": [\n        {\"label\": \"System prompt\", \"value\": 12000, \"color\": \"info\"},\n        {\"label\": \"Conversation\", \"value\": 86000, \"color\": \"accent\"},\n        {\"label\": \"Tool results\", \"value\": 26000, \"color\": \"warning\"}\n    ]\n}])",
			"opts": [
				["args[0] (id)", "Component id"],
				["args[1] (used) / args[2] (limit)", "Used token/capacity value (float) and limit value (float); ratio is treated as 0 when limit<=0"],
				["opts.unit", "Unit string shown after values in the hover card, default \"tokens\""],
				["opts.parts", "Parts array [{\"label\": name, \"value\": value, \"color\": color/token name (optional, auto series color)}]; hover card automatically appends a Free remaining segment"],
				["Returns", "true (returns null outside draw pass); tell users to hover the ring to see the breakdown"],
			],
		},
		"citation": {
			"intro": "Inline citation capsule: extracts the domain from source.url as label text (such as `example.com`), and can sit inline between text segments. Hovering for 0.3s opens a 300-wide card showing source title and snippet; clicking returns true. Internal id is derived from number (`cite<number>`); avoid duplicate numbers within the same parent scope.",
			"code": "view.row_begin({\"gap\": 6, \"align\": \"center\"})\nview.label(\"CUI uses immediate-mode rendering\")\nif view.cui_call(\"citation\", [1, {\"title\": \"CUI Architecture Docs\", \"url\": \"https://example.com/cui/arch\", \"snippet\": \"Rebuilds the UI tree every frame and flushes draws in end_frame.\"}]):\n    print(\"Open source 1\")\nview.row_end()",
			"opts": [
				["args[0] (number)", "Citation number integer (default 1); determines widget identity cite<N>"],
				["args[1] (source)", "Dictionary {\"title\"(optional, domain by default), \"url\", \"snippet\"(hover snippet)}, or pass a URL string directly; capsule shows the number itself when omitted or null"],
				["Returns", "bool: whether the capsule was clicked this frame"],
			],
		},
		"source_list": {
			"intro": "Horizontally scrollable source card list cited below an answer: each card shows a domain-initial color-block favicon, domain, number, and two-line truncated title. Overwide lists scroll horizontally with edge fade; hover shows a URL tooltip. Clicking a card returns its 0-based index.",
			"code": "var idx = view.cui_call(\"source_list\", [\"srcs1\", [\n    {\"title\": \"CUI GitHub Repo\", \"url\": \"https://github.com/example/cui\", \"snippet\": \"...\"},\n    \"https://docs.example.com/getting-started\"\n])\nif idx >= 0:\n    print(\"Selected source \", idx)",
			"opts": [
				["args[0] (id)", "List widget id (internal scroll state is stored under this id)"],
				["args[1] (sources)", "Source array: elements are Dictionary {\"title\", \"url\", \"snippet\"} or URL strings"],
				["Returns", "int: clicked card index, or -1 if none"],
			],
		},
		"comment_thread": {
			"intro": "Comment item with reply hierarchy: avatar, author name, optional badge and time (supports edited suffix), body text, heart like and Reply button. `depth` controls indentation (44 points per level) and draws a rounded connector line to the parent avatar. `likes` and `liked` are maintained automatically via handler state.",
			"code": "var r = view.cui_call(\"comment\", [\"c1\", \"Lin Xiaoman\", \"This design looks very clear!\", {\"time\": \"2h ago\", \"likes\": 12, \"liked\": false, \"badge\": \"Author\", \"depth\": 0}])\nif r[\"like\"]:\n    print(\"Current likes: \", r[\"likes\"])",
			"opts": [
				["args[0] (id)", "Comment id (like state keys default to \"<id>:likes\" and \"<id>:liked\", or derived from state_key)"],
				["args[1] (author) / args[2] (text)", "Author name (also used for avatar initial) and comment body"],
				["opts.time / edited / badge", "time: time text such as \"2h ago\"; edited: true appends · edited after the time; badge: small accent badge after the author name"],
				["opts.depth", "Nesting depth integer, 0 is top level; each depth indents 44px right (connectors drawn up to depth 7)"],
				["opts.likes / liked", "Initial like count (default 0) and initial liked state (default false); clicking the heart flips liked and increments/decrements likes in CUI"],
				["opts.set_likes / set_liked / state_key", "Explicitly write like count/state, or set a custom state_key prefix"],
				["Returns", "Dictionary: {\"flags\": bitmask (LIKE=1, REPLY=2), \"like\": bool, \"reply\": bool, \"liked\": current bool, \"likes\": current like count, \"state_key\": key prefix}. Reply only reports clicks and does not add replies automatically"],
			],
		},
		"control_tile": {
			"intro": "Large toggle control tile (common for smart home, voice devices, or scene panels): rounded icon base, title, and status row (default On/Off); tinted with theme accent color (or custom color) when on. CUI uses label directly as the widget identity id, so use distinct labels on the same page or append a `###suffix` to distinguish ids.",
			"code": "var r = view.cui_call(\"control_tile\", [\"Smart Lamp\", true, {\"icon\": \"sun\", \"width\": 170}])\nview.secondary(\"State: \" + str(r[\"value\"]))",
			"opts": [
				["args[0] (label)", "Tile title text, also used as the CUI internal id. Display name is cut at \"##\"; thus \"Light###living\" and \"Light###bed\" can share the same label with different ids)"],
				["args[1] (initial on)", "Boolean toggle state on first creation (default false); subsequent clicks flip internal bstate"],
				["opts.icon / detail", "icon: icon name (default zap lightning icon); detail: status row text under title, auto-displays On / Off when omitted"],
				["opts.color / width", "color: fill color when on (Color/token/#hex, default theme accent); width: cui_size (default fill)"],
				["opts.wide", "bool: true for a wide short tile (icon left, text right, default height 64), false for a tall tile (default height 112)"],
				["opts.state_key / set_on", "state_key defaults to \"<label>:on\"; set_on explicitly controls the boolean value"],
				["Returns", "Dictionary: {\"value\": current bool, \"on\": same as value, \"changed\": whether toggled this frame, \"state_key\": state key}. view.get_ui_state(key) can read it back individually"],
			],
		},
		"now_playing": {
			"intro": "Now playing music card: cover image (art_color rounded block with a music note motif when no art), track title, artist, draggable progress bar, and prev/play-pause/next buttons. The C widget itself plays no audio; `position` and `playing` are persisted in internal state and written back after interaction. External players should sync real progress every frame with `set_position`/`set_playing`.",
			"code": "var r = view.cui_call(\"now_playing\", [\"np1\", {\n    \"title\": \"Midnight City Lights\", \"artist\": \"Neon Waves\",\n    \"art_color\": \"#6366f1\", \"duration\": 214.0, \"width\": 360\n}])\nif r[\"toggle\"]:\n    print(\"Playing state changed to: \", r[\"playing\"])",
			"opts": [
				["args[0] (id)", "Card id (position state key \"<id>:position\", playback state key \"<id>:playing\")"],
				["opts.title / artist / art_color", "Track title (default Untitled), artist (default Unknown Artist), fallback art color (supports Color/token/#hex)"],
				["opts.art / image", "Cover image: Image object or image path string; draws a color block background if omitted"],
				["opts.position / duration / playing", "position initial seconds (default 0) and duration total seconds (default 214); playing initial play bool (default false). Note position/playing keys are only first-time defaults; use set_position / set_playing afterwards"],
				["opts.set_position / set_playing", "If provided, writes internal position / playing before drawing each frame (good for syncing external audio clock or simulated playback)"],
				["opts.width / compact / state_key", "width: cui_size (default 360, compact default 340); compact: small cover (44px), tighter padding, and hides prev button; state_key custom state key prefix"],
				["Returns", "Dictionary: {\"flags\", \"toggle\"(after play/pause toggle), \"prev\", \"next\", \"seek\"(seek finished), \"position\", \"duration\", \"playing\", \"state_key\"}. C bit flags: TOGGLE=1, PREV=2, NEXT=4, SEEK=8"],
			],
		},
		"voice_orb": {
			"intro": "Classic voice interaction orb: layered organic noise-displaced discs with soft halo and highlight, smoothly morphing shape and color across voice_state (idle/listening/thinking/speaking); rotating dots ring the orb in thinking. level (0..1 loudness) drives pulse amplitude. Returns true on click or keyboard activation. (Marked as legacy in CUI docs; voice_session etc. are recommended for new voice UIs, but the wrapper is kept in full.)",
			"code": "var clicked = view.cui_call(\"voice_orb\", [\"orb1\", \"listening\", 0.65, {\"size\": 160}])\nif clicked:\n    print(\"Voice orb clicked\")",
			"opts": [
				["args[0] (id)", "Unique voice orb id"],
				["args[1] (state)", "State: \"idle\"/\"waiting\", \"listening\", \"thinking\", \"speaking\" or integer 0..3 (passing \"muted\"/4 falls back to idle in C)"],
				["args[2] (level)", "Current input/output audio level 0..1, driving scale and halo intensity"],
				["opts.size", "Outer box side length in pixels (square), default 160"],
				["opts.color", "Base theme color (Color/token/#hex); uses theme accent or default blue when omitted"],
				["Returns", "bool: whether clicked or keyboard-activated this frame"],
			],
		},
		"voice_wave": {
			"intro": "Fine dot voice waveform: 13 rows of dots mirrored around the center line, with small dots brightened proportionally to level for smooth edges. Default mode scrolls new levels in from the right and fades out on the left; `clip` mode resamples the whole recording to fit the width; adding `progress` shows played portion and playhead with click/drag/arrow-key seeking. `voice_resample` is the companion pure function that resamples arbitrary-length levels into peak values for a given column count. -1 in levels (CUI_VOICE_SILENT) marks pure silence gaps.",
			"code": "# Live scrolling waveform (no progress)\nview.cui_call(\"voice_wave\", [\"live_mic\", mic_levels_array, {\"width\": 560, \"pitch\": 3.6}])\n# Seekable full-clip waveform (progress implies clip)\nvar w = view.cui_call(\"voice_wave\", [\"clip_wave\", clip_levels, {\"progress\": 0.2, \"width\": 560}])\n# Pure resample: max loudness per bin, returns PackedFloat32Array\nvar cols = view.cui_call(\"voice_resample\", [clip_levels, 48])",
			"opts": [
				["voice_wave args[0] (id)", "Waveform widget id"],
				["voice_wave args[1] (levels)", "Level array Array / PackedFloat32Array (0..1, negative values treated as silence gaps CUI_VOICE_SILENT=-1.0)"],
				["opts.clip / progress / seekable", "clip: resample and show the full clip; progress (or seekable=true) enables seeking and implies clip; progress value is used as the initial progress (0..1); internal state key \"<id>:progress\""],
				["opts.set_progress / state_key", "set_progress explicitly writes progress (0..1) each frame; state_key sets a custom progress state key"],
				["opts.owners / owner / color", "owners: array as long as levels of \"you\"/\"reply\" (or 0/1) values that split one timeline into two-speaker colored waveforms; owner: fallback owner when owners is omitted (\"you\" foreground / \"reply\" accent color, default you); color: force the lit dot color"],
				["opts.pitch / step / width", "pitch: dot center spacing 1.5..24 (default 3.6, total height 14*pitch); step: arrow-key seek step ratio (default 0.05); width: cui_size, default fill"],
				["voice_wave return", "Dictionary: {\"changed\": whether progress changed this frame (drag/click/key), \"progress\": current progress (0..1, -1 when seeking is off), \"seekable\": bool}"],
				["voice_resample(levels, columns)", "Pure resample function (no draw frame needed): takes max valid level per segment and writes -1 for empty segments, returning PackedFloat32Array (length equals columns); returns an empty array when columns<=0"],
			],
		},
		"voice_note": {
			"intro": "Voice message bubble in chat: circular play/pause button, waveform progress bar clickable/draggable and arrow-key steppable, elapsed/total time (mm:ss), and a speed capsule cycling 1x / 1.5x / 2x. With `mine: true` it uses a light accent background and aligns to the row end like your own voice message. Plays no audio file itself; the caller advances position.",
			"code": "var r = view.cui_call(\"voice_note\", [\"vn1\", levels_array, {\"mine\": true, \"duration\": 18.0, \"width\": 330}])\nif r[\"toggle\"]:\n    print(\"Voice note playing: \", r[\"playing\"])",
			"opts": [
				["args[0] (id)", "Voice message id (position/speed/playing state keys are \"<id>:position\", \":speed\", \":playing\")"],
				["args[1] (levels)", "Level array Array or PackedFloat32Array (oldest first, CUI resamples to bar width automatically). Alternatively pass an opts Dictionary containing levels as the 2nd argument"],
				["args[2] (opts.mine / width)", "mine: whether it is your own voice message (light accent, right-aligned; default false left-aligned); width: bubble width, default 330 (adapts to narrow containers)"],
				["opts.duration / position / speed / playing", "duration total seconds, default 24; position, speed (1/1.5/2, 0 treated as 1), and playing are initial values only, with later interaction written back to internal state"],
				["opts.set_position / set_speed / set_playing", "If provided, explicitly writes the matching state before drawing each frame (for syncing with an external audio player clock)"],
				["opts.state_key", "Custom state key prefix (defaults to the id in args[0])"],
				["Returns", "Dictionary: {\"flags\", \"toggle\"(play button), \"seek\"(progress changed by drag/key), \"speed_changed\"(speed changed), \"position\", \"duration\", \"speed\", \"playing\", \"state_key\"}. Constants TOGGLE=1, SEEK=8, SPEED=16"],
			],
		},
		"voice_session": {
			"intro": "Full live voice conversation panel: status label at the top (Listening / Thinking... / Speaking / Muted / Waiting, customizable) with two-speaker color legend, dual-speaker timeline waveform in the middle (`owners` marks whether each sample is you or the AI), live transcript below (speaker name + spoken text bright + unsaid upcoming text dim), and Mute/Unmute and End buttons at the bottom. Push `-1.0` (CUI_VOICE_SILENT) into levels while thinking for a flat waveform gap.",
			"code": "var r = view.cui_call(\"voice_session\", [\"vs1\", \"speaking\", levels_array, {\n    \"owners\": owners_array, \"speaker\": \"reply\",\n    \"transcript\": \"I have found the relevant files, \",\n    \"upcoming\": \"Next I will summarize the key points.\",\n    \"width\": 560\n}])\nif r[\"end\"]:\n    print(\"User clicked End session\")\nif r[\"mute\"]:\n    print(\"Muted changed to: \", r[\"muted\"])",
			"opts": [
				["args[0] (id)", "Session panel id (mute bool persistent key \"<id>:muted\")"],
				["args[1] (state)", "Voice state: \"idle\"/\"waiting\", \"listening\", \"thinking\", \"speaking\", \"muted\" or integer 0..4, default listening"],
				["args[2] (levels)", "Level array Array / PackedFloat32Array; put -1 (CUI_VOICE_SILENT) for silent segments during mute/thinking"],
				["opts.owners", "Owner array matching levels length (\"you\"/\"reply\" or 0/1); only takes effect when length equals levels, otherwise all use you colors"],
				["opts.label / transcript / upcoming", "label overrides the top status text; transcript is text already spoken in the current turn; upcoming is unsaid following text (appended after transcript in dim color); transcript row is drawn when either has content"],
				["opts.speaker / you / assistant", "speaker: who is speaking the current transcript (\"you\" or \"reply\", default you); you/assistant: names used in the legend and transcript (default You / Assistant)"],
				["opts.muted / no_mute / set_muted", "muted: initial mute bool; Mute/Unmute button is toggled directly by CUI in internal bstate and returns mute=true. no_mute: true passes NULL to hide the Mute button; set_muted writes explicitly"],
				["opts.no_end / width / state_key", "no_end: true hides the End button; width: cui_size, default fill; state_key custom state key prefix"],
				["Returns", "Dictionary: {\"flags\": bitmask (MUTE=1, END=2), \"mute\": bool, \"end\": bool, \"muted\": current mute bool, \"state\": current state integer}. The widget itself does not stop the audio stream; the app closes the session on end=true"],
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
		view.cui_call("typing_indicator", ["CUI Assistant"])
	view.column_end()
	view.scroll_end()

func preview(page_id: String, view) -> void:
	match page_id:
		"chat_message":
			view.column_begin({"width": 660, "gap": 6})
			view.cui_call("chat_divider", ["Today"])
			view.cui_call("chat_message", ["Hi! CUI chat bubbles support grouping, Markdown, and custom avatars.", {"author": "CUI Assistant", "time": "09:40", "avatar": _get_avatar_image(), "last_in_group": true}])
			view.cui_call("chat_message", ["They also stack consecutive messages automatically and draw the avatar only once.", {"author": "CUI Assistant", "grouped": true, "last_in_group": true}])
			view.cui_call("chat_message", ["Nice, let me send a **Markdown** message to try it:\n\n- Supports `inline code` and [doc links](https://example.com/docs)\n- Supports task lists and **bold emphasis**", {"author": "CUI Assistant", "grouped": true, "last_in_group": true, "markdown": true}])
			view.cui_call("chat_message", ["Well written, very compact layout!", {"role": "user", "mine": true, "grouped": false}])
			view.cui_call("chat_message", ["By the way, the status line sits below the last message group.", {"role": "user", "mine": true, "grouped": true, "status": "Read", "time": "09:41", "last_in_group": true}])
			view.secondary("Tip: the first message in a peer group has no avatar and the group end shows it; your own group end shows read status (status + time).")
			view.column_end()

		"chat_composer":
			var now_ms = Time.get_ticks_msec()
			if _pending_reply != "" and now_ms >= _reply_due_ms:
				_chat_msgs.append({"text": _pending_reply, "mine": false, "author": "CUI Assistant", "time": Time.get_time_string_from_system().substr(0, 5), "markdown": true})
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
				"placeholder": "Type a message, Enter to send, Shift+Enter for newline...",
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
				_comp_attachments.append("attachment_%d.log" % (_comp_attachments.size() + 1))
			if bool(r["remove"]):
				var ri = int(r["removed"])
				if ri >= 0 and ri < _comp_attachments.size():
					_comp_attachments.remove_at(ri)
			if bool(r["stop"]):
				_pending_reply = ""
				_chat_last_event = "Clicked Stop to halt generation"
			if bool(r["record"]):
				_chat_last_event = "Voice recording started (press send again or Esc to cancel)"
			if bool(r["cancel"]):
				_chat_last_event = "Recording cancelled"
			if bool(r["voice"]):
				_chat_msgs.append({"text": "[Voice message] ~3s duration (voice recording send event voice=true)", "mine": true, "author": "Me", "time": Time.get_time_string_from_system().substr(0, 5), "markdown": false})
				_chat_last_event = "Sent a voice message"
			if bool(r["send"]):
				var txt = str(r["submitted"])
				if txt.strip_edges() != "":
					_chat_msgs.append({"text": txt, "mine": true, "author": "Me", "time": Time.get_time_string_from_system().substr(0, 5), "markdown": false})
					_pending_reply = "Got your message: '**" + txt.replace("\"", "'").left(40) + "**'.\n\nThis is a real bubble list rendered after the preview script appends the submitted text to the member array."
					_reply_due_ms = now_ms + 1200
					_chat_last_event = "Sent successfully (model #" + str(r["model"]) + ")"
			view.secondary(_chat_last_event + "  |  Draft length left: %d" % str(r["text"]).length())

		"chat_divider":
			view.column_begin({"width": 600, "gap": 10})
			view.cui_call("chat_message", ["I fixed the message from yesterday and opened a PR.", {"mine": false, "author": "Reviewer", "time": "18:02"}])
			view.cui_call("chat_divider", ["Today"])
			view.cui_call("chat_message", ["Morning! Want to finish the docs page today too?", {"mine": true, "status": "Delivered", "time": "09:12"}])
			view.cui_call("chat_divider", ["--- 3 new messages ---"])
			view.cui_call("chat_message", ["Sure, and I will add live preview along the way.", {"mine": false, "author": "Reviewer", "time": "09:13"}])
			view.secondary("Pass label directly as args[0], for example \"Today\", \"Yesterday\" or \"Unread\".")
			view.column_end()

		"typing_indicator":
			view.column_begin({"width": 600, "gap": 12})
			view.cui_call("chat_message", ["I am organizing code review notes, one moment...", {"author": "CUI Assistant", "time": "10:30"}])
			view.cui_call("typing_indicator", ["CUI Assistant"])
			view.cui_call("typing_indicator", ["Reviewer"])
			view.cui_call("typing_indicator", [null])
			view.secondary("In the last call args[0] is null: CUI draws only the three-dot bubble (avatar shows ?) without the right-side \"is typing\" label.")
			view.column_end()

		"reasoning_block":
			if _reason_start_ms < 0:
				_reason_start_ms = Time.get_ticks_msec()
			var secs = float(Time.get_ticks_msec() - _reason_start_ms) / 1000.0
			view.row_begin({"width": 620, "gap": 10, "align": "center"})
			if view.button("Toggle thinking=" + str(not _reason_thinking) + "###aicm_r_toggle", {"variant": "outline", "size": "sm"}):
				_reason_thinking = not _reason_thinking
				if _reason_thinking:
					_reason_start_ms = Time.get_ticks_msec()
			if view.button("Custom title: " + str(_reason_custom_title) + "###aicm_r_title", {"variant": "ghost", "size": "sm"}):
				_reason_custom_title = not _reason_custom_title
			view.row_end()
			view.column_begin({"width": 620, "gap": 12})
			var opts1 = {"thinking": _reason_thinking, "seconds": secs}
			if _reason_custom_title:
				opts1["title"] = "Deep reasoning trace (custom title)"
			var open1 = view.cui_call("reasoning_begin", ["demo_aicm_reason_main", opts1])
			if open1:
				view.text("1. Read core constraints from the prompt: register every handler and write a dedicated docs page.\n2. Look up function signatures in cui.h and begin/end pairing semantics in cui.c.\n3. Confirm reasoning_begin only returns true when the body is open, which is why content is drawn and reasoning_end is called here.", {"width": "fill", "size": 13, "color": "text_secondary", "line_height": 1.5})
				view.cui_call("reasoning_end", [])
			view.secondary("reasoning_begin above returned this frame: " + str(open1) + " (thinking=%s, %.1fs). Click the header bar to expand/collapse manually." % [str(_reason_thinking), secs])
			var open2 = view.cui_call("reasoning_begin", ["demo_aicm_reason_second", {"thinking": false, "seconds": 8.0, "title": "Completed earlier reasoning (collapsed by default, click to expand)"}])
			if open2:
				view.muted("Earlier reasoning content: verified all opts fields are memset to 0 and nullable strings and arena array lifetimes are handled correctly.")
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
				"status": "running", "detail": "\"reasoning_begin\" in third_party/", "icon": "search", "seconds": 0.0,
			}])
			view.cui_call("tool_call", ["demo_aicm_tc_patch", "apply_patch", {
				"status": "failed", "detail": "src/register_types.cpp", "icon": "pencil",
				"input": "{\"file\": \"src/register_types.cpp\", \"hunk\": 3}",
				"output": "Error: context lines do not match target file (line 18).",
				"seconds": 1.82,
			}])
			view.cui_call("tool_call", ["demo_aicm_tc_wait", "run_tests", {
				"status": "pending", "detail": "Waiting for build lock release...", "seconds": 0.0,
			}])
			view.secondary("Click rows with input/output to expand JSON arguments and results; status icons and failure highlight follow status automatically.")
			view.column_end()

		"agent_plan":
			view.column_begin({"width": 620, "gap": 10})
			var idx = view.cui_call("agent_plan", ["demo_aicm_plan_main", _plan_steps, {"title": "Full widget wrapper implementation plan"}])
			if int(idx) >= 0:
				_plan_clicked = int(idx)
				var cur = str(_plan_steps[_plan_clicked]["status"])
				var nxt = "running" if cur == "pending" else ("done" if cur == "running" else "pending")
				_plan_steps[_plan_clicked]["status"] = nxt
			view.row_begin({"width": 620, "gap": 10, "align": "center"})
			if view.button("Advance statuses###aicm_plan_next", {"variant": "outline", "size": "sm"}):
				for i in range(_plan_steps.size()):
					var s = str(_plan_steps[i]["status"])
					if s == "running":
						_plan_steps[i]["status"] = "done"
						if i + 1 < _plan_steps.size():
							_plan_steps[i + 1]["status"] = "running"
						break
			if view.button("Reset plan###aicm_plan_reset", {"variant": "ghost", "size": "sm"}):
				_plan_steps[0]["status"] = "done"
				_plan_steps[1]["status"] = "done"
				_plan_steps[2]["status"] = "running"
				_plan_steps[3]["status"] = "pending"
			view.secondary("Last clicked step index: " + str(_plan_clicked) + " (click a step row to cycle its status)")
			view.row_end()
			view.column_end()

		"agent_status":
			var t = fmod(_now_s(), 95.0)
			view.row_begin({"width": 620, "gap": 12, "wrap": true, "align": "center"})
			view.cui_call("agent_status", ["Reading and indexing code files", {"status": "running", "seconds": t}])
			view.cui_call("agent_status", ["Queued for tool quota", {"status": "pending", "icon": "clock", "seconds": 14.0}])
			view.cui_call("agent_status", ["Generated patches for 3 files", {"status": "done", "seconds": 65.0}])
			view.cui_call("agent_status", ["Unit test assertion failed", {"status": "failed", "seconds": 9.0}])
			view.row_end()
			view.secondary("The first item seconds grows live each frame; watch it switch to \"Xm YYs\" format after 60s; running text shimmers.")

		"model_picker":
			var models = [
				{"name": "CUI-Sonar 2", "detail": "Fast, great for daily Q&A and summaries", "icon": "zap"},
				{"name": "CUI-Opus Max", "detail": "Complex multi-step reasoning and architecture design", "badge": "New", "icon": "sparkles"},
				{"name": "CUI-Vision Pro", "detail": "Supports screenshots, charts, and document understanding", "icon": "globe"},
			]
			view.row_begin({"width": 620, "gap": 24, "align": "center"})
			var r1 = view.cui_call("model_picker", ["demo_aicm_mp_main", models, 1, {"placement": "bottom_start"}])
			var r2 = view.cui_call("model_picker", ["demo_aicm_mp_ghost", models, 0, {"ghost": true, "placement": "top_start"}])
			view.row_end()
			if bool(r1["changed"]):
				_picked_model = str(models[int(r1["selected"])]["name"])
			view.secondary("Right side is ghost=true (transparent, borderless) + placement=top_start; left selection: " + _picked_model + " (index " + str(r1["selected"]) + ")")

		"prompt_suggestions":
			var sugs = [
				{"icon": "sparkles", "title": "Explain CUI layout engine", "detail": "See how row/column/box compute sizes"},
				{"icon": "chart_line", "title": "Generate a performance report", "detail": "Analyze frame time distribution over the last 24h"},
				{"icon": "search", "title": "Find unwrapped APIs", "detail": "Diff cui.h against the extension registry"},
				{"icon": "file", "title": "Refactor this GDScript", "detail": "Make state logic clearer and more robust"},
			]
			var idx = view.cui_call("prompt_suggestions", ["demo_aicm_ps_main", sugs, {"columns": 2}])
			if int(idx) >= 0:
				_sug_selected = int(idx)
				_sug_prompt = str(sugs[_sug_selected]["title"])
			view.column_begin({"width": 620, "gap": 8})
			view.secondary("Click any suggestion card (args[2] can also be an integer column count 2)")
			if _sug_selected >= 0:
				view.label("Selected suggestion #%d: %s" % [_sug_selected + 1, _sug_prompt])
			else:
				view.muted("No suggestion card clicked yet")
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
			if view.button("Reset###aicm_ctx_reset", {"variant": "ghost", "size": "sm"}):
				_ctx_used = 124000.0
			view.secondary("Middle current usage: %.0f%% (yellow >80%%, red >95%%). Hover the ring for the breakdown." % (_ctx_used / 200000.0 * 100.0))
			view.row_end()

		"citation":
			view.column_begin({"width": 640, "gap": 12})
			view.row_begin({"width": 640, "gap": 6, "align": "center", "wrap": true})
			view.label("CUI builds UI in immediate mode")
			if view.cui_call("citation", [1, {"title": "CUI Design Whitepaper", "url": "https://docs.cui.dev/architecture/immediate-mode", "snippet": "The layout tree is rebuilt from the latest state each frame, and widget state is persisted by id hash."}]):
				_cite_clicked = 1
			view.label(", and batches draw calls at frame end")
			if view.cui_call("citation", [2, {"title": "Renderer Pipeline Guide", "url": "https://graphics.cui.dev/renderer/batch", "snippet": "Batches vertex and index buffers together to reduce draw calls."}]):
				_cite_clicked = 2
			view.label(".")
			view.row_end()
			view.row_begin({"width": 640, "gap": 8, "align": "center"})
			view.secondary("Plain URL string argument: ")
			if view.cui_call("citation", [3, "https://github.com/example/cui"]):
				_cite_clicked = 3
			view.secondary("Omitted source: ")
			if view.cui_call("citation", [4]):
				_cite_clicked = 4
			view.row_end()
			view.secondary("Hover a domain capsule to see the source title and snippet card. Last clicked citation number: " + str(_cite_clicked))
			view.column_end()

		"source_list":
			var srcs = [
				{"title": "Godot GDExtension C++ Guide", "url": "https://docs.godotengine.org/en/stable/tutorials/scripting/gdextension"},
				{"title": "CUI Header Single-Header Reference", "url": "https://github.com/example/cui/blob/main/cui.h"},
				{"title": "Immediate Mode vs Retained Mode UI Tradeoffs", "url": "https://ui-notes.example.org/im-vs-retained"},
				{"title": "Software Renderer Batching Benchmarks", "url": "https://benchmarks.example.org/cui/sw-batch"},
			]
			var idx = view.cui_call("source_list", ["demo_aicm_src_main", srcs])
			if int(idx) >= 0:
				_src_clicked = int(idx)
			view.column_begin({"width": 660, "gap": 8})
			view.secondary("Cards scroll horizontally past the 660px container; clicking a card returns its 0-based index.")
			if _src_clicked >= 0:
				view.label("Clicked source #%d: %s" % [_src_clicked + 1, str(srcs[_src_clicked]["title"])])
			view.column_end()

		"comment_thread":
			view.column_begin({"width": 640, "gap": 2})
			var r0 = view.cui_call("comment", ["demo_aicm_cm_root", "Lin Xiaoman", "This AI and voice tab is super polished, and the docs are very clear!", {"time": "2h ago", "likes": 18, "liked": false, "badge": "Maintainer", "depth": 0}])
			var r1 = view.cui_call("comment", ["demo_aicm_cm_r1", "Engineer Zhang", "Agreed, especially how smooth the reasoning collapse animation is.", {"time": "1h ago", "likes": 5, "liked": true, "depth": 1}])
			var r2 = view.cui_call("comment", ["demo_aicm_cm_r2", "Lin", "One more thing: you can see the live waveform while recording too.", {"time": "32m ago", "likes": 0, "depth": 2, "edited": true}])
			if bool(r0["like"]) or bool(r0["reply"]):
				_comment_note = "Root comment triggered: " + ("LIKE" if bool(r0["like"]) else "REPLY")
			if bool(r1["like"]) or bool(r1["reply"]):
				_comment_note = "Reply #1 triggered: " + ("LIKE" if bool(r1["like"]) else "REPLY")
			if bool(r2["like"]) or bool(r2["reply"]):
				_comment_note = "Reply #2 triggered: " + ("LIKE" if bool(r2["like"]) else "REPLY")
			view.gap(6)
			view.secondary(_comment_note + "  |  Root comment current likes=" + str(r0["likes"]) + " liked=" + str(r0["liked"]))
			view.column_end()

		"control_tile":
			view.row_begin({"width": 620, "gap": 12})
			var t1 = view.cui_call("control_tile", ["Ceiling Light", true, {"icon": "sun", "width": 180, "detail": "Brightness 80%"}])
			var t2 = view.cui_call("control_tile", ["Fresh Air System", false, {"icon": "zap", "width": 180}])
			var t3 = view.cui_call("control_tile", ["Home Security", true, {"icon": "shield", "width": 180, "color": "#16a34a"}])
			view.row_end()
			var w1 = view.cui_call("control_tile", ["Whole-Home Audio Sync", true, {"icon": "monitor", "wide": true, "width": 340, "detail": "2 devices online in living room + study"}])
			view.secondary("Tile states: light=%s fresh air=%s security=%s sync=%s (click tiles to toggle; label is internal id)" % [str(t1["on"]), str(t2["on"]), str(t3["on"]), str(w1["on"])])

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
				"title": "Compact Mode", "artist": "No-cover color block sample", "art_color": tr["color"],
				"duration": 180.0, "compact": true, "width": 290, "position": 55.0,
			}])
			view.row_end()
			_np_pos = float(r1["position"])
			_np_playing = bool(r1["playing"])
			if bool(r1["prev"]):
				_np_track = (_np_track + _np_tracks.size() - 1) % _np_tracks.size()
				_np_pos = 0.0
				_np_event = "Previous: switched to " + str(_np_tracks[_np_track]["title"])
			if bool(r1["next"]):
				_np_track = (_np_track + 1) % _np_tracks.size()
				_np_pos = 0.0
				_np_event = "Next: switched to " + str(_np_tracks[_np_track]["title"])
			if bool(r1["toggle"]):
				_np_event = "Playback state changed to: " + ("Playing" if _np_playing else "Paused")
			if bool(r1["seek"]):
				_np_event = "Sought to %.1f s" % _np_pos
			view.secondary(_np_event + " (current %.1fs / %.0fs)" % [_np_pos, float(r1["duration"])])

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
			view.muted("Simulated level = %.2f" % lvl)
			view.muted("Total clicks: " + str(_orb_clicks))
			view.column_end()
			view.row_end()
			view.secondary("Try clicking the orb: it breathes and scales with level, and a ring of rotating dots appears around it in thinking state.")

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
			view.label("1. Live scrolling waveform (no progress; new levels scroll in from the right, with owners dual-speaker colors)")
			view.cui_call("voice_wave", ["demo_aicm_wv_live", _wave_levels, {"width": 600, "pitch": 3.6, "owners": _wave_owners}])
			view.gap(6)
			view.label("2. Seekable full-clip waveform (progress advances with playback; click/drag or press Left/Right to seek)")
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
				_wave_seek_msg = "User manually seeked to progress: %.3f" % _wave_prog
			view.row_begin({"width": 600, "gap": 10, "align": "center"})
			if view.button(("Pause progress" if _wave_playing else "Resume playback") + "###aicm_wv_play", {"variant": "outline", "size": "sm"}):
				_wave_playing = not _wave_playing
			if view.button("Jump to 25%###aicm_wv_s25", {"variant": "outline", "size": "sm"}):
				_wave_seek_jump = 0.25
			view.secondary(_wave_seek_msg + "  Current progress = %.3f" % float(wv["progress"]))
			view.row_end()
			view.gap(6)
			view.label("3. voice_resample pure function: resamples 600 points to 48 peak columns (silence stays -1)")
			var cols = view.cui_call("voice_resample", [clip_lv, 48])
			view.cui_call("voice_wave", ["demo_aicm_wv_resampled", cols, {"clip": true, "width": 600, "owner": "reply"}])
			view.secondary("voice_resample returns PackedFloat32Array, length = " + str(cols.size()) + " (-1.0 means CUI_VOICE_SILENT silence)")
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
			view.secondary("Top is peer voice (mine=false), bottom is own voice (mine=true). Click the 1x capsule to cycle 1x -> 1.5x -> 2x; first note speed = %.1fx" % _vn_speed1)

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
			var full_line = "Hi, please summarize the voice features of this CUI library for me. Next I will walk through waveforms, voice notes, and live session widgets."
			var said_n = clampi(int(floor(float(full_line.length()) * _vs_said_prog)), 0, full_line.length())
			var said_part = full_line.substr(0, said_n)
			var rest_part = full_line.substr(said_n)
			var r = view.cui_call("voice_session", ["demo_aicm_vs_main", _vs_state, _vs_levels, {
				"owners": _vs_owners,
				"speaker": spk,
				"transcript": said_part if not said_part.is_empty() else "...",
				"upcoming": rest_part,
				"you": "Me",
				"assistant": "CUI Assistant",
				"width": 600,
			}])
			if bool(r["mute"]):
				_vs_event = "Clicked Mute button, current muted = " + str(r["muted"]) + " (note state can also be set to muted)"
			if bool(r["end"]):
				_vs_event = "Clicked End button (returns end=true)!"
			view.secondary(_vs_event)
			view.column_end()

