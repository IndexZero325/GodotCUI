extends RefCounted

var _demo_image: Image = null
var _swipe_last: int = -1
var _selbar_last: int = -1
var _rem_tag_alive: bool = true
var _rem_tag_clicked: bool = false

func category_name() -> String:
	return "Feedback & Display"

func items() -> Array:
	return [
		{"id": "avatar", "title": "Avatar", "method": "avatar", "brief": "Initials, status dot, square corners, and image avatars", "methods": ["avatar"]},
		{"id": "avatar_group", "title": "Avatar Group", "method": "avatar_group", "brief": "Stacked avatars with +N overflow count", "methods": ["avatar_group"]},
		{"id": "icon", "title": "Icon", "method": "icon", "brief": "Built-in Lucide icon rendering with name, size, and color", "methods": ["icon"]},
		{"id": "banner", "title": "Banner", "method": "banner", "brief": "Notification banner with tone, action button, and close button", "methods": ["banner"]},
		{"id": "empty_state", "title": "Empty State", "method": "empty_state", "brief": "Placeholder for empty data with description and primary action button", "methods": ["empty_state"]},
		{"id": "skeleton", "title": "Skeleton", "method": "skeleton", "brief": "Content loading placeholder bar with a sweeping shimmer", "methods": ["skeleton"]},
		{"id": "skeleton_group", "title": "Skeleton Group", "method": "skeleton_group_begin", "brief": "Skeletons in a group share the same shimmer sweep and dither mode", "methods": ["skeleton_group_begin", "skeleton_group_end", "skeleton"]},
		{"id": "spinner", "title": "Spinner", "method": "spinner", "brief": "15 animated loading indicators (arc, comet, matrix, ripple, etc.)", "methods": ["spinner"]},
		{"id": "loader", "title": "Loader", "method": "loader", "brief": "Lightweight geometric loaders (dots, bars, pulse, orbit, grid)", "methods": ["loader"]},
		{"id": "status_spinner", "title": "Status Spinner", "method": "status_spinner", "brief": "Busy spinner that dissolves into a checkmark or cross when done", "methods": ["status_spinner"]},
		{"id": "status_tag", "title": "Status Tag", "method": "status_tag", "brief": "Task/review workflow status badge with removable tag support", "methods": ["status_tag"]},
		{"id": "progress_ring", "title": "Progress Ring", "method": "progress_ring", "brief": "Circular progress ring with a central percentage value", "methods": ["progress_ring"]},
		{"id": "level_meter", "title": "Level Meter", "method": "level_meter", "brief": "Multi-channel dB level bars with peak hold and clip indicator", "methods": ["level_meter"]},
		{"id": "meter", "title": "Meter", "method": "meter", "brief": "Progress bar with usage readout and threshold-based color changes", "methods": ["meter"]},
		{"id": "metric", "title": "Metric", "method": "metric", "brief": "Card with key value, delta trend arrows, and mini sparkline", "methods": ["metric"]},
		{"id": "counter", "title": "Counter", "method": "counter", "brief": "Odometer-style rolling digit counter with thousands separators", "methods": ["counter"]},
		{"id": "readout", "title": "Readout", "method": "readout", "brief": "Large numeric value with unit and secondary detail line", "methods": ["readout"]},
		{"id": "countdown", "title": "Countdown", "method": "countdown", "brief": "Flip-tile countdown with rolling days, hours, minutes, and seconds", "methods": ["countdown"]},
		{"id": "dot_display", "title": "Dot Display", "method": "dot_display", "brief": "LED dot-matrix text display with marquee scrolling", "methods": ["dot_display"]},
		{"id": "ticker", "title": "Ticker", "method": "ticker", "brief": "Seamlessly scrolling horizontal ticker tape of quotes or updates", "methods": ["ticker"]},
		{"id": "selection_ring", "title": "Selection Ring", "method": "selection_ring", "brief": "Overlays a collaborative selection outline and name flag on the previous widget", "cat": "Collaboration & Online", "methods": ["selection_ring"]},
		{"id": "presence", "title": "Presence", "method": "presence", "brief": "Overlapping online collaborator avatars that spread apart on hover", "cat": "Collaboration & Online", "methods": ["presence"]},
		{"id": "presence_pill", "title": "Presence Pill", "method": "presence_pill", "brief": "Voice room member pill with animated speaker wave ring", "cat": "Collaboration & Online", "methods": ["presence_pill"]},
		{"id": "selection_bar", "title": "Selection Bar", "method": "selection_bar", "brief": "Floating bar with selected count and batch actions, Esc to clear", "methods": ["selection_bar"]},
		{"id": "checklist", "title": "Checklist", "method": "checklist", "brief": "Onboarding task checklist with clickable circles to toggle completion", "methods": ["checklist"]},
		{"id": "expandable_card", "title": "Expandable Card", "method": "expandable_card_begin", "brief": "Collapsible card with avatar icon, subtitle, and badge", "methods": ["expandable_card_begin", "expandable_card_end"]},
		{"id": "expandable_text", "title": "Expandable Text", "method": "expandable_text", "brief": "Long text with collapsed fade-out and expand/collapse toggle", "methods": ["expandable_text"]},
		{"id": "result_card", "title": "Result Card", "method": "result_card", "brief": "Result card with cover image, bottom gradient title, and status badge", "methods": ["result_card"]},
		{"id": "swipe_item", "title": "Swipe Item", "method": "swipe_item_begin", "brief": "Row container that reveals left/right swipe actions when dragged horizontally", "methods": ["swipe_item_begin", "swipe_item_end"]},
		{"id": "toc", "title": "Table of Contents", "method": "toc", "brief": "Scroll-linked TOC rail with highlight and click-to-anchor navigation", "methods": ["toc", "toc_anchor"]},
		{"id": "user_menu", "title": "User Menu", "method": "user_menu_begin", "cat": "Menus & Account", "brief": "Click avatar to open an account menu with identity header", "methods": ["user_menu_begin", "user_menu_end"]},
		{"id": "theme_switcher", "title": "Theme Switcher", "method": "theme_switcher", "cat": "Theme Switching", "brief": "Icon segmented switcher for light, dark, or system theme", "methods": ["theme_switcher"]},
		{"id": "theme_toggle", "title": "Theme Toggle", "method": "theme_toggle", "cat": "Theme Switching", "brief": "Sun/moon morphing icon button for toggling light and dark themes", "methods": ["theme_toggle"]},
	]

func docs() -> Dictionary:
	return {
		"avatar": {
			"intro": "The avatar widget renders a name as an initials disc with a color derived deterministically from the name, or accepts an image texture instead of initials. A status dot is supported at the bottom-right (green for online, red for busy, amber for away, gray for anything else), and square switches to a rounded square. Default size is 32; when no image is given, initials are drawn safely.",
			"code": "cui_call(\"avatar\", [\"Lin Xiaoman\", {\"size\": 48, \"status\": \"online\"}])\ncui_call(\"avatar\", [\"Kate\", {\"size\": 48, \"square\": true, \"status\": \"busy\"}])",
			"opts": [
				["args[0] (name)", "Name or display name string, used to generate initials and a stable hue"],
				["args[1] (opts.size)", "Avatar diameter in pixels, default 32"],
				["opts.status", "Bottom-right status dot: \"online\" green, \"busy\" red, \"away\" amber, other strings gray; omitted means no dot"],
				["opts.square", "bool, true draws a rounded-square avatar (corner radius size*0.28), default false circle"],
				["opts.image / opts.avatar", "Optional image: Image object or image file path string (uploaded to texture via CuiView image cache); defaults to initials"],
				["Returns", "bool, returns true when drawn (null outside build phase)"],
			],
		},
		"avatar_group": {
			"intro": "Renders a list of names as compactly overlapping avatars separated by outlined rings. Members beyond max_visible collapse into a trailing +N count disc. Great for comment lists, collaborator bars, or card corners.",
			"code": "cui_call(\"avatar_group\", [[\"Alice\", \"Bob\", \"Carol\", \"Dan\", \"Eve\"], 4, 32])",
			"opts": [
				["args[0] (names)", "Array or PackedStringArray of name strings"],
				["args[1] (max_visible)", "Maximum number of avatars shown directly, default 4; <=0 falls back to CUI default 4"],
				["args[2] (size)", "Diameter of a single avatar, default 32"],
				["Returns", "true (draw command)"],
			],
		},
		"icon": {
			"intro": "Draws a single icon from the built-in Lucide icon font. The first argument can be an icon short name (e.g. \"check\", \"plus\", \"folder\", \"download\", \"trash\", \"settings\"), automatically mapped to the CUI icon glyph, or a raw UTF-8 glyph string. Color supports Color, \"#rrggbb\", or a theme token name (e.g. \"accent\", \"success\").",
			"code": "cui_call(\"icon\", [\"star\", 24, \"#f59e0b\"])\ncui_call(\"icon\", [\"settings\", 20, \"muted\"])",
			"opts": [
				["args[0] (icon)", "Icon name string (mapped to a built-in icon glyph) or a direct glyph character"],
				["args[1] (size)", "Icon size, default 16"],
				["args[2] (color)", "Color: Color, \"#rrggbb\", color token name (\"accent\"/\"danger\"/\"muted\" etc.), or [r,g,b]; omitted or null uses foreground color"],
				["Returns", "true (draw command)"],
			],
		},
		"banner": {
			"intro": "Full-width banner alert with tone, leading icon, right-side action button, and top-right close button. Dismissal state is kept in persistent bool state: default key is \"banner:open:<text>\", and the close button sets *open to false with a spring collapse animation. The return value reports both action clicks and the current open state.",
			"code": "var r = cui_call(\"banner\", [\"New version v2.4 released with performance improvements\", true, {\"tone\": \"info\", \"icon\": \"sparkles\", \"action\": \"View Update\", \"dismissible\": true}])\nif r[\"action\"]:\n    print(\"Banner action clicked\")",
			"opts": [
				["args[0] (text)", "Banner body text (also part of the internal CUI widget identity)"],
				["args[1] (open)", "Initial open bool (default true); if a string is passed, it is used as a custom state key name"],
				["opts.tone", "Tone: \"neutral\"/\"info\"/\"success\"/\"warning\"/\"danger\"/\"violet\"/\"teal\"/\"rose\"/\"accent\", default accent"],
				["opts.icon", "Leading icon name (e.g. \"info\", \"warning\", \"circle_check\")"],
				["opts.action", "Action button text on the right of the banner; returns action=true on the click frame; omitted hides the button"],
				["opts.dismissible", "bool, whether to show the close x button on the right, default false (recommended on in previews)"],
				["opts.open", "When explicitly provided, acts as controlled mode forcing *open every frame; omitted lets user interaction drive it"],
				["Returns", "Dictionary: {\"action\": whether action button was clicked this frame, \"clicked\": same as action, \"open\": current open bool, \"key\": persistent state key}. Clear state key with view.clear_state(key) to reopen"],
			],
		},
		"empty_state": {
			"intro": "Placeholder panel for empty lists, no search results, or not-yet-created content. Centers a large icon, title, description paragraph, and a primary-colored button. Returns true only when the user clicks the action button.",
			"code": "var clicked = cui_call(\"empty_state\", [\"No projects yet\", {\"icon\": \"folder\", \"description\": \"Click the button below to create your first project.\", \"action\": \"New Project\"}])\nif clicked:\n    print(\"New Project\")",
			"opts": [
				["args[0] (title)", "Empty state title string"],
				["opts.icon", "Large top icon name (e.g. \"inbox\", \"folder\", \"search\"); omitted means no icon"],
				["opts.description", "Description text below the title (supports line breaks, max width 360)"],
				["opts.action", "Bottom primary button text (includes a + icon); omitted hides the button"],
				["Returns", "bool: whether the action button was clicked this frame"],
			],
		},
		"skeleton": {
			"intro": "Content loading skeleton placeholder bar with a continuous soft shimmer sweeping across its surface. Width uses CUI size (numeric fixed px, \"fill\", or \"50%\" percentage); height defaults to 14 and corner radius defaults to half the height. Often combined with skeleton_group so multiple placeholders share one sweep.",
			"code": "cui_call(\"skeleton\", [\"45%\", 22])\ncui_call(\"skeleton\", [\"fill\", 14])",
			"opts": [
				["args[0] (width)", "cui_size: numeric px, \"fill\"/\"grow\", \"fit\", or \"50%\" string, default \"fill\""],
				["args[1] (height)", "Skeleton bar height in pixels, default 14"],
				["Returns", "true (draw command)"],
			],
		},
		"skeleton_group": {
			"intro": "Skeleton scope container: skeletons placed between begin/end share one sweeping highlight instead of animating independently. dither mode draws placeholders as a dot matrix with a sweeping bright band (requests ~20 fps). Groups support nesting; the handler pairs end via an internal scope stack, closing at end of frame even if you forget to call it manually.",
			"code": "cui_call(\"skeleton_group_begin\", [{\"dither\": true, \"width\": 520, \"gap\": 10}])\ncui_call(\"skeleton\", [\"45%\", 20])\ncui_call(\"skeleton\", [\"fill\", 12])\ncui_call(\"skeleton\", [\"fill\", 12])\ncui_call(\"skeleton_group_end\", [])",
			"opts": [
				["args[0] (opts.dither)", "bool, true uses dot matrix with sweeping highlight band; default false uses regular shimmer"],
				["opts.width", "Group container width cui_size, default fill (numeric px or \"fill\")"],
				["opts.gap", "Spacing in pixels between group items, default 8"],
				["skeleton_group_end args", "No arguments; only closes the pair if the matching begin succeeded in opening"],
				["Returns", "Both begin/end return true"],
			],
		},
		"spinner": {
			"intro": "High-expression animated loader with 15 built-in styles (arc, comet, dot_matrix, fill_drain, radar, ripple, upload, download, transfer, orbit, bounce, scan, pulse, spiral, plasma). Most styles are square; upload/download width is 25/32 of height, transfer 50/32, bounce 40/28, scan 28/32. Automatically shows a static frame under reduced motion.",
			"code": "cui_call(\"spinner\", [28, {\"style\": \"comet\", \"color\": \"accent\"}])\ncui_call(\"spinner\", [28, {\"style\": \"ripple\", \"color\": \"#38bdf8\"}])",
			"opts": [
				["args[0] (size)", "Main size (height basis) in pixels, default 20"],
				["opts.style", "Style name or enum int 0..14: \"arc\"(default)/\"comet\"/\"dot_matrix\"/\"fill_drain\"/\"radar\"/\"ripple\"/\"upload\"/\"download\"/\"transfer\"/\"orbit\"/\"bounce\"/\"scan\"/\"pulse\"/\"spiral\"/\"plasma\""],
				["opts.color", "Primary color (Color or token string), default secondary text color"],
				["opts.track", "Track color for dot matrix/comet, default color at 12% opacity"],
				["Returns", "true (draw command)"],
			],
		},
		"loader": {
			"intro": "Lightweight geometric animated loaders in five clean styles: dots, bars, pulse, orbit, grid. More compact and restrained than spinner, ideal for inline buttons, partial card loading, and small spaces. Default size is 24; dots height is automatically half of size.",
			"code": "cui_call(\"loader\", [{\"style\": \"orbit\", \"size\": 28, \"color\": \"accent\"}])",
			"opts": [
				["args[0] (opts.style)", "Style: \"dots\"(default)/\"bars\"/\"pulse\"/\"orbit\"/\"grid\" or integer 0..4"],
				["opts.size", "Main size in pixels, default 24"],
				["opts.color", "Color (Color, hex, or token name), default secondary text color"],
				["Returns", "true (draw command)"],
			],
		},
		"status_spinner": {
			"intro": "Renders async task state changes as a breathing disc: shows a comet spinner when busy, and a checkmark or cross fades in inside the disc on success or error, staying for ~1.8s before dissolving automatically (kept visible if keep=true). Returns bool indicating whether the graphic is still displayed.",
			"code": "var shown = cui_call(\"status_spinner\", [\"save_task\", \"busy\", {\"size\": 24}])\n# status also accepts integers: 0 idle, 1 busy, 2 success, 3 error",
			"opts": [
				["args[0] (id)", "Unique widget id string (state transition timing depends on it)"],
				["args[1] (status)", "\"idle\"/\"busy\"(or \"running\")/\"success\"/\"error\", or integer 0..3"],
				["opts.size", "Diameter in pixels, default 20"],
				["opts.color", "Busy ring color, default text color"],
				["opts.keep", "bool, when true the success/error check or cross stays visible, default false"],
				["Returns", "bool: whether the current status indicator is still displayed (shown returned by the C function)"],
			],
		},
		"status_tag": {
			"intro": "Workflow and task status tag with built-in colors and icons for eight statuses: pending, in_progress, submitted, in_review, success, failed, expired, custom. With removable enabled, an x appears on hover and clicking (or pressing Enter/Delete/Backspace) returns true.",
			"code": "var removed = cui_call(\"status_tag\", [\"Pending Review\", \"in_review\", {\"removable\": true, \"size\": \"sm\"}])",
			"opts": [
				["args[0] (label)", "Tag label text string"],
				["args[1] (status)", "\"pending\"/\"in_progress\"/\"submitted\"/\"in_review\"/\"success\"/\"failed\"/\"expired\"/\"custom\" or integer 0..7"],
				["opts.size", "\"sm\" (24 high, good for tables)/\"md\" (default, 30 high)/\"lg\""],
				["opts.removable", "bool, removable mode, returns true on click, default false"],
				["opts.icon", "Custom leading icon name replacing the default status icon"],
				["opts.tone", "Custom tone (\"danger\"/\"accent\" etc.), default uses status color"],
				["opts.id", "Independent identity id for a removable tag (distinguishes two tags with the same text in one row)"],
				["Returns", "bool: whether removed in removable mode (always false in normal mode)"],
			],
		},
		"progress_ring": {
			"intro": "Circular progress indicator with a central value and optional bottom/center label. value ranges 0..1 with smooth transition animation. label also serves as the widget identity id; when drawing multiple rings on one page, use the \"text##unique_id\" form to distinguish ids; the part after \"##\" in label is used only as id and not displayed.",
			"code": "cui_call(\"progress_ring\", [\"Export##exp\", 0.68, 96])",
			"opts": [
				["args[0] (label)", "Label text (supports \"title##id\" hidden suffix), also used as widget id"],
				["args[1] (value)", "Progress value 0..1 (clamped if out of range)"],
				["args[2] (size)", "Ring outer diameter in pixels, defaults to 96 when <=0"],
				["Returns", "true (draw command)"],
			],
		},
		"level_meter": {
			"intro": "Professional audio multi-channel level meter. Pass levels as a linear amplitude array (0..1, >=1.0 triggers and holds a red clip light), internally converted to dB via 20*log10, with peak hold, decay rate, LED segments, and scale. Clicking the meter clears clip hold and returns true on that frame.",
			"code": "var cleared = cui_call(\"level_meter\", [\"master_out\", [0.42, 0.61], {\"scale\": true, \"segmented\": true, \"length\": 160}])",
			"opts": [
				["args[0] (id)", "Unique id string"],
				["args[1] (levels)", "Linear amplitude array Array or PackedFloat32Array (0..1, >=1 clips); array length is channel count (CUI limit 1..8)"],
				["opts.min_db / opts.max_db", "Display range, defaults to -60 and +6"],
				["opts.length", "Bar length in pixels, default 160"],
				["opts.thickness", "Single channel bar width in pixels, default 6"],
				["opts.horizontal", "bool, true draws horizontal bars (left to right), default vertical"],
				["opts.scale", "bool, draws dB scale labels beside vertical bars"],
				["opts.segmented", "bool, draws LED segment bars instead of solid bars"],
				["opts.hold", "Peak hold seconds, default 1.5, <0 disables"],
				["opts.decay", "Decay rate in dB/s, default 20"],
				["Returns", "bool: whether the level meter was clicked this frame to clear clip indicators"],
			],
		},
		"meter": {
			"intro": "Clean quota/capacity usage bar: name on the top left, monospaced \"used / total unit\" readout on the top right, and a progress bar below that turns warning yellow above 75% and danger red above 90%. Ideal for storage, memory, or CPU quota panels.",
			"code": "cui_call(\"meter\", [\"Memory\", 12.4, 16.0, \"GB\"])",
			"opts": [
				["args[0] (label)", "Name string (also used as progress bar id)"],
				["args[1] (used)", "Used amount value"],
				["args[2] (total)", "Total amount value (ratio computed when >0)"],
				["args[3] (unit)", "Unit string such as \"GB\" or \"%\", optional and defaults to \"\""],
				["Returns", "true (draw command)"],
			],
		},
		"metric": {
			"intro": "Metric card widget arranging an optional-icon title, large value, period-over-period change (with up/down trend arrows and red/green semantic colors), and a bottom mini sparkline. lower_is_better suits metrics like latency or error rate where a decrease is good, showing green when decreasing.",
			"code": "cui_call(\"metric\", [\"Avg Latency\", \"42 ms\", {\"delta\": -8.4, \"lower_is_better\": true, \"icon\": \"zap\", \"width\": 220, \"spark\": [60, 55, 52, 50, 48, 42]}])",
			"opts": [
				["args[0] (label)", "Metric name string"],
				["args[1] (value)", "Formatted value string (e.g. \"48.2K\", \"99.98%\")"],
				["opts.delta", "Percentage change value (e.g. 4.2 shows +4.2%); hidden when 0 and no delta_label"],
				["opts.delta_label", "Custom delta caption (replaces percentage text; arrow direction and color still follow delta)"],
				["opts.spark", "sparkline numeric array (drawn only with at least 2 elements)"],
				["opts.icon", "Small icon name before the title"],
				["opts.width", "Card width cui_size, default fill; numeric values like 200 are recommended for side-by-side cards"],
				["opts.lower_is_better", "bool, true shows green when value decreases (favorable)"],
				["opts.color", "Large value text color (Color or token name)"],
				["Returns", "true (draw command)"],
			],
		},
		"counter": {
			"intro": "Odometer-style rolling digit widget where each digit rolls independently when the value changes. Supports printf formats (e.g. \"%.1f\"), thousands comma grouping, font role and color customization, and forces LTR ordering to keep digits in order.",
			"code": "cui_call(\"counter\", [\"views\", 48210, {\"group_thousands\": true, \"size\": 40, \"color\": \"accent\"}])",
			"opts": [
				["args[0] (id)", "Unique widget id (rolling animation state depends on it)"],
				["args[1] (value)", "Numeric value to display (double)"],
				["opts.format", "printf format string, default \"%.0f\""],
				["opts.size", "Font size in pixels, default 32"],
				["opts.font", "Font role: \"display\"(default)/\"medium\"/\"body\"/\"mono\" or integer"],
				["opts.color", "Digit color, default foreground color"],
				["opts.group_thousands", "bool, true adds thousands commas (48210 -> 48,210), default false"],
				["Returns", "true (draw command)"],
			],
		},
		"readout": {
			"intro": "Sensor/industrial panel style numeric readout with a small top label, large value with optional unit, and a muted detail line below. Font size is set via size (sm=17 / md=28 / lg=44), and value color via tone or accent.",
			"code": "cui_call(\"readout\", [\"CPU Temp\", \"64.5\", {\"unit\": \"°C\", \"detail\": \"+1.2° vs yesterday\", \"tone\": \"warning\", \"size\": \"lg\"}])",
			"opts": [
				["args[0] (label)", "Top small label string"],
				["args[1] (value)", "Value text string"],
				["opts.unit", "Smaller muted unit right after the value (e.g. \"MG\", \"rpm\")"],
				["opts.detail", "Caption text below the value; omitted means not drawn"],
				["opts.size", "\"sm\"/\"md\"(default)/\"lg\""],
				["opts.tone", "Value tone: \"success\"/\"warning\"/\"danger\"/\"info\" etc., default neutral"],
				["opts.accent", "bool, true draws the value in theme accent color"],
				["opts.align", "\"start\"(default)/\"center\"/\"end\" alignment"],
				["opts.width", "Width cui_size, default fit"],
				["Returns", "true (draw command)"],
			],
		},
		"countdown": {
			"intro": "Event/launch countdown board splitting remaining seconds into four flip tiles for days, hours, minutes, and seconds; on change the old digit rolls up and out while the new digit rolls in. hide_days hides the days tile and folds days into hours; compact draws small colon-separated tiles. The widget wakes itself to redraw every second.",
			"code": "cui_call(\"countdown\", [\"launch\", 90061.0, {\"hide_days\": false, \"compact\": false}])",
			"opts": [
				["args[0] (id)", "Unique countdown id"],
				["args[1] (seconds_left)", "Remaining seconds (double, negative treated as 0)"],
				["opts.hide_days", "bool, true hides the Days tile, default false"],
				["opts.compact", "bool, true uses compact digit tiles with colon separators and hides bottom unit names, default false"],
				["Returns", "true (draw command)"],
			],
		},
		"dot_display": {
			"intro": "Retro LED dot-matrix text display rendering text as 5x7 dot-matrix glyphs. Supports custom dot pitch, dot color, accent highlight color, hiding unlit dim dots via no_dim, and marquee scrolling when text overflows.",
			"code": "cui_call(\"dot_display\", [\"DEPARTURE 20:45\", {\"pitch\": 4, \"accent\": true, \"marquee\": true, \"width\": 360}])",
			"opts": [
				["args[0] (text)", "Text string to display (uppercase English/numbers recommended for best dot-matrix look)"],
				["opts.pitch", "Dot center spacing in pixels, default 4"],
				["opts.color", "Lit dot color, default foreground color"],
				["opts.accent", "bool, lit dots use accent color"],
				["opts.no_dim", "bool, true hides unlit dim dots"],
				["opts.marquee", "bool, scrolls horizontally when text overflows instead of shrinking font"],
				["opts.align", "\"start\"(default)/\"center\"/\"end\" text position"],
				["opts.width", "Display box width cui_size, default fit to text width"],
				["Returns", "true (draw command)"],
			],
		},
		"ticker": {
			"intro": "Horizontally looping seamless ticker tape where each item consists of label, monospaced value, and percentage change delta. Scrolling pauses automatically on mouse hover, with fade masks at left and right edges; lower_is_better treats drops as favorable (green).",
			"code": "cui_call(\"ticker\", [\"stocks\", [{\"label\": \"NVDA\", \"value\": \"128.40\", \"delta\": 2.35}, {\"label\": \"AAPL\", \"value\": \"232.10\", \"delta\": -0.82}], {\"speed\": 60}])",
			"opts": [
				["args[0] (id)", "Unique ticker id"],
				["args[1] (items)", "Dictionary array, each {\"label\": name, \"value\": value text (optional), \"delta\": pct change (0 hides), \"lower_is_better\": bool}"],
				["opts.speed", "Scroll speed in px/s, default 40"],
				["opts.height", "Widget height in pixels, default 40"],
				["Returns", "true (draw command; widget width fills parent and clips)"],
			],
		},
		"selection_ring": {
			"intro": "Overlays a collaborative selection outline and a small name flag at the top-left corner around the widget just drawn in the current frame (ui->last_node), commonly used in multiplayer whiteboards/canvases to show \"Kate is selecting this\". Call it immediately after the target widget in preview or callbacks.",
			"code": "view.button(\"Selected Layer\", {\"width\": 200})\ncui_call(\"selection_ring\", [\"#ec4899\", {\"name\": \"Kate\", \"radius\": 8}])",
			"opts": [
				["args[0] (color)", "Outline color: Color, hex, or token name; omitted/all-zero uses theme accent color"],
				["args[1] (opts.name)", "Name flag text at the top corner; null or omitted draws no flag"],
				["opts.radius", "Ring corner radius in pixels; 0 (default) follows the selected widget's corner radius"],
				["Returns", "true (overlay draw command)"],
			],
		},
		"presence": {
			"intro": "Online member stack for collaboration scenarios. Member avatars normally overlap tightly in a row; on mouse hover they spring apart and reveal tooltips (offline members dim and show away). Beyond max_visible shows a +N count.",
			"code": "cui_call(\"presence\", [\"room_members\", [{\"name\": \"Alice\", \"color\": \"#6366f1\"}, {\"name\": \"Bob\", \"idle\": true}, \"Chen Chen\"], 5, 32])",
			"opts": [
				["args[0] (id)", "Unique widget id"],
				["args[1] (users)", "User array: elements are dicts {\"name\", \"color\"(optional), \"idle\"(bool), \"avatar\"/\"image\"(optional image)}, or plain name strings"],
				["args[2] (max_visible)", "Maximum number of avatars shown, default 5"],
				["args[3] (size)", "Avatar diameter in pixels, default 30"],
				["Returns", "true (draw command)"],
			],
		},
		"presence_pill": {
			"intro": "Member capsule bar for voice/meeting scenarios. Avatars overlap inside the capsule with name tooltips; the first speaking and non-away user gets an accent halo and triggers wave bars inside the capsule, while other members spread outward to make room.",
			"code": "cui_call(\"presence_pill\", [\"voice_room\", [{\"name\": \"Ming\", \"speaking\": true, \"tone\": \"accent\"}, {\"name\": \"Alice\", \"away\": true}], {\"size\": 28, \"max_visible\": 5}])",
			"opts": [
				["args[0] (id)", "Unique capsule id"],
				["args[1] (users)", "Dictionary array: {\"name\", \"color\"(optional color), \"tone\"(optional theme tone), \"speaking\"(bool), \"away\"(bool), \"avatar\"/\"image\"(optional image)}"],
				["opts.size", "Avatar diameter inside the capsule in pixels, default 26"],
				["opts.max_visible", "Maximum number of avatars shown directly; extras collapse into +n, default 5"],
				["Returns", "true (draw command)"],
			],
		},
		"selection_bar": {
			"intro": "Floating batch action bar: when selected count > 0 (or the count of true entries in opts.selected bool array > 0), a rounded capsule floats below the previous widget (or opts.anchor) showing count, a clear button, and custom batch action buttons. Pressing Esc or the clear button clears selection and returns CUI_SELECTION_CLEARED(-2).",
			"code": "var r = cui_call(\"selection_bar\", [\"file_sel\", 0, [{\"icon\": \"download\", \"label\": \"Download\"}, {\"icon\": \"trash\", \"label\": \"Delete\", \"tone\": \"danger\"}], {\"item_count\": 4}])\n# r.action: >=0 action index, -1 no action (CUI_SELECTION_NONE), -2 clear selection (CUI_SELECTION_CLEARED)",
			"opts": [
				["args[0] (id)", "Unique widget id; prefix for persistent selection state keys \"<id>:sel:<i>\""],
				["args[1] (count)", "Selected count (int) when selection flags are not enabled; automatically counted by CUI when flags are used"],
				["args[2] (actions)", "Action button dictionary array: {\"icon\": icon name, \"label\": text, \"tone\": tone such as \"danger\"}"],
				["opts.item_count", "Number of persistent selection bool flags; when >0 the handler holds bool_state keys \"<id>:sel:<i>\" and writes back after clearing"],
				["opts.selected", "Optional initial bool array (provides initial values and sets item_count); with opts.controlled=true syncs from the array every frame"],
				["opts.count_format", "Count printf format, default \"%d selected\""],
				["opts.anchor", "Optional anchor cui_id (int); 0 (default) uses the previous widget ui->last_id"],
				["opts.no_escape", "bool, true disables Esc clearing"],
				["Returns", "Dictionary: {\"action\": result code, \"result\": same as action, \"cleared\": whether cleared, \"count\": current selected count, \"selected\": current bool array of flags}. Read state keys via view.get_ui_state(key)"],
			],
		},
		"checklist": {
			"intro": "Onboarding/pre-launch checklist card with title, completion count subtitle, top-right progress ring, and checkable step list. The first incomplete step automatically expands to show its description and action button; clicking a step circle toggles that step's done state, saved by the handler in persistent bool_state and returned as the latest done array.",
			"code": "var r = cui_call(\"checklist\", [\"onboard\", [{\"title\": \"Create Project\", \"done\": true}, {\"title\": \"Invite Members\", \"description\": \"Collaborate more efficiently\", \"action\": \"Invite Now\"}], {\"title\": \"Quick Start\"}])\nprint(r[\"done_count\"], r[\"action\"])",
			"opts": [
				["args[0] (id)", "Unique checklist id; step state keys are \"<id>:step:<index>\""],
				["args[1] (steps)", "Step dictionary array: {\"title\": step text, \"description\": expanded caption (optional), \"action\": primary button text (optional), \"done\": initial done bool}. State persists automatically after circle clicks"],
				["opts.title", "Card title, default \"Get started\""],
				["opts.description", "Custom caption under title (defaults to auto \"x of n complete\")"],
				["Returns", "Dictionary: {\"action\": step index of clicked action button (-1 if none), \"index\": same as action, \"done\": done bool array per step, \"done_count\": completed count}. Reset a step with view.clear_state(\"<id>:step:<k>\")"],
			],
		},
		"expandable_card": {
			"intro": "Expandable/collapsible card whose header contains an optional icon, title, description, custom-tone badge, and rotating arrow. The open bool pointer is held in persistent state key \"ec:open:<title>\" (or opts.state_key); clicking the header toggles open with a spring expand animation. begin returns true and pushes a scope only when the content container actually opens.",
			"code": "var open_body = cui_call(\"expandable_card_begin\", [\"Advanced Network Settings\", true, {\"description\": \"Proxy, timeout, and retry policies\", \"icon\": \"settings\", \"badge\": \"Pro\", \"badge_tone\": \"accent\"}])\nif open_body:\n    view.secondary(\"Max retries: 3\")\n    view.button(\"Save Settings###net_save\")\ncui_call(\"expandable_card_end\", [])",
			"opts": [
				["args[0] (title)", "Card title string (also part of the internal identity id)"],
				["args[1] (open)", "Initial expanded bool, default false"],
				["opts.description", "Muted subtitle below the title"],
				["opts.icon", "Small icon name before the title"],
				["opts.badge", "Small badge text before the arrow"],
				["opts.badge_tone", "Badge tone (\"accent\"/\"success\"/\"warning\" etc.), default neutral"],
				["opts.open", "When explicitly provided, acts as controlled mode forcing open every frame; opts.state_key customizes the persistent state key name"],
				["Returns & Pairing", "expandable_card_begin returns bool (whether content area is open; pushes onto auto-close stack only on true); expandable_card_end() closes the most recently opened card (safe no-op if begin was false). Read open state via view.get_ui_state(\"ec:open:<title>\")"],
			],
		},
		"expandable_text": {
			"intro": "Long text collapsing widget: when collapsed shows only the given number of lines with a fade-out mask at the bottom of the last line and a \"Show more\" link below; when expanded smoothly transitions to full text height and becomes \"Show less\". The toggle link hides automatically when text fits within the line count.",
			"code": "var toggled = cui_call(\"expandable_text\", [\"intro_p1\", \"Very long body text...\", {\"lines\": 2}])",
			"opts": [
				["args[0] (id)", "Unique widget id"],
				["args[1] (text)", "Body text string"],
				["opts.lines", "Number of lines shown when collapsed, default 3"],
				["opts.size", "Body font size in pixels, default theme body size"],
				["opts.color", "Text color (Color or token), default foreground color"],
				["opts.fade_to", "Background color the last line fades into (should match page background, e.g. \"background\" or \"surface\"), default background color"],
				["Returns", "bool: whether the user clicked the expand/collapse link this frame"],
			],
		},
		"result_card": {
			"intro": "Visual result card with a large cover image and a dark bottom gradient overlay, with white title and caption text overlaid at the bottom and an optional status-dot capsule badge at the top-left. Returns true when the image texture or card is clicked (slight press-scale feedback on hover). Draws a muted theme background block as a safe placeholder when no image is given.",
			"code": "var clicked = cui_call(\"result_card\", [\"gen_img_1\", image_or_path, \"Sunset Seascape Concept\", {\"caption\": \"Flux Pro · 1024x768\", \"badge\": \"Done\", \"width\": 240, \"image_w\": 320, \"image_h\": 240}])",
			"opts": [
				["args[0] (id)", "Unique card id"],
				["args[1] (image)", "Cover source: Image object, image file path string (auto-uploaded and cached as cui_texture), or integer texture handle; pass null/\"\" to draw a placeholder block"],
				["args[2] (title)", "White title string at the bottom of the cover"],
				["opts.caption", "Semi-transparent white subtitle below the title"],
				["opts.badge", "Dark capsule badge text at the top-left"],
				["opts.badge_tone", "Badge dot tone, default \"success\""],
				["opts.image_w / opts.image_h", "Original image pixel width and height; once set, center-crops to container aspect ratio without stretching; 0 stretches"],
				["opts.width", "Card width cui_size, default fill capped at 320"],
				["opts.aspect", "Aspect ratio (height/width), default 1.25"],
				["Returns", "bool: whether the card was clicked this frame"],
			],
		},
		"swipe_item": {
			"intro": "Mobile-style horizontal swipe action row: place foreground row content (label, icons, buttons, etc.) between begin and end; the user drags left/right (or swipes horizontally on a trackpad) to reveal the underlying action area. The wrapper forwards trackpad smooth-wheel and Pan gesture scroll phases (FINGERS / MOMENTUM after pause / reset WHEEL) via cui_input_scroll_phase to CUI to arbitrate horizontal swipes vs vertical parent scrolling. Releasing or a long swipe triggers an action; end returns the triggered action code: 0..left_count-1 for left actions, 100+i for the i-th right action, -1 for none.",
			"code": "cui_call(\"swipe_item_begin\", [\"mail_1\", [{\"icon\": \"check\", \"label\": \"Archive\", \"tone\": \"success\"}], [{\"icon\": \"trash\", \"label\": \"Delete\", \"tone\": \"danger\"}]])\nview.label(\"Subject: Weekly Product Report###mail_lbl\")\nvar action = cui_call(\"swipe_item_end\", [])\nif action >= 100:\n    print(\"Deleted\", action - 100)",
			"opts": [
				["args[0] (id)", "Unique row id (automatically push_id/pop_id internally)"],
				["args[1] (left)", "Left-side action array revealed on swipe: {\"icon\", \"label\", \"tone\"} dicts or plain text strings"],
				["args[2] (right)", "Right-side action array revealed on swipe, same format as above"],
				["swipe_item_end", "No arguments, returns int action code (-1 none, 0..L-1 left index, 100.. right 100+index)"],
				["Pairing Rules", "begin returns void and always opens the container; handler pushes onto the scope stack automatically. Calling swipe_item_end manually pops and closes it; if omitted, it auto-closes at end of frame"],
			],
		},
		"toc": {
			"intro": "Table-of-contents navigation rail linked to a scroll area: a thin progress track on the left that grows with reading progress and marks the current section, plus up to 64 section titles on the right. Clicking a TOC item smoothly scrolls the scroll area with the matching scroll_id to that anchor. anchor must match the name passed to cui_toc_anchor inside the scroll area.",
			"code": "# Call after scroll_end in the same parent scope as scroll_begin:\nview.scroll_begin({\"id\": \"doc_scroll\", \"width\": 360, \"height\": 240})\ncui_call(\"toc_anchor\", [\"sec1\"])\nview.heading(\"Section 1\", 3)\nview.text(\"Body text...\")\nview.scroll_end()\nvar active = cui_call(\"toc\", [\"doc_scroll\", [{\"title\": \"Section 1\", \"anchor\": \"sec1\", \"level\": 0}]])",
			"opts": [
				["args[0] (scroll_id)", "Target scroll area id string (must match opts.id of scroll_begin and be called in the same parent scope)"],
				["args[1] (items)", "TOC item dictionary array: {\"title\": display title, \"anchor\": anchor string, \"level\": indent level 0..4 (12px per level)}"],
				["toc_anchor", "cui_call(\"toc_anchor\", [anchor]) placed at each section heading inside the scroll area, drawing a zero-height anchor marker"],
				["Returns", "toc returns the active section index int (0-based); toc_anchor returns true"],
			],
		},
		"user_menu": {
			"intro": "User account menu trigger button plus popup menu scope. The trigger draws avatar, status dot, name, email subline, and up/down arrows; clicking opens a floating menu with a large identity header, and when begin returns true you draw menu items inside it. Pushes a scope only when the menu is actually open.",
			"code": "var opened = cui_call(\"user_menu_begin\", [\"Lin Xiaoman\", {\"detail\": \"xiaoman@example.com\", \"status\": \"online\", \"placement\": \"bottom\", \"width\": 248}])\nif opened:\n    view.button(\"Profile###um_p1\", {\"variant\": \"ghost\"})\n    view.separator()\n    view.button(\"Sign Out###um_logout\", {\"variant\": \"ghost\"})\ncui_call(\"user_menu_end\", [])",
			"opts": [
				["args[0] (name)", "User name (used for avatar initials, title, and internal identity id)"],
				["opts.detail", "Subline text below the name (such as email), also shown in the popup menu header"],
				["opts.status", "Avatar status dot: \"online\"/\"busy\"/\"away\" or gray for other strings"],
				["opts.avatar / opts.image", "Optional avatar image (Image object or file path) replacing initials"],
				["opts.compact", "bool, true shows only a compact avatar button (menu opens below), default false full name row"],
				["opts.placement", "Popup placement enum name or integer: \"bottom_start\"(0; note C treats 0 as default)/\"bottom\"/\"bottom_end\"/\"top_start\" etc.; non-compact defaults to top_start, compact to bottom_end"],
				["opts.width", "Popup menu width in pixels, default 248"],
				["Returns & Pairing", "user_menu_begin returns bool (whether menu is open; pushes scope only on true); user_menu_end takes no arguments and returns true, closing the popup"],
			],
		},
		"theme_switcher": {
			"intro": "Compact icon segmented theme switcher with sun (light) and moon (dark), plus an optional monitor (system) icon. Choosing light or dark switches the theme immediately and syncs CuiView's dark_mode; choosing the 3rd segment (mode=2, system) resolves DisplayServer.is_dark_mode() and follows system light/dark. The wrapper pushes an isolated cui_push_id scope per state_key so multiple switchers on one page do not collide and overdraw on the shared CUI internal \"##theme-switcher\" node ID. mode is persisted in the int_state key named by state_key (default \"theme_switcher:mode\").",
			"code": "var r = cui_call(\"theme_switcher\", [1, true])\nprint(\"Current mode:\", r[\"mode\"], \"Changed this frame:\", r[\"changed\"])",
			"opts": [
				["args[0] (mode)", "Initial mode int: 0 light, 1 dark, 2 system; when omitted defaults to current view light/dark state"],
				["args[1] (with_system)", "bool, whether to include the 3rd \"system\" button, default true"],
				["args[2] (state_key)", "Optional custom state key string, default \"theme_switcher:mode\""],
				["Returns", "Dictionary: {\"mode\": current mode (0/1/2), \"value\": same as mode, \"changed\": whether switched this frame}. Note: at mode=2 CUI does not apply the system theme automatically; the app handles it"],
			],
		},
		"theme_toggle": {
			"intro": "Sun/moon single-icon button that toggles light and dark themes with a morph animation on click (internally calls cui_theme_toggle and cui_set_theme). The handler syncs CuiView's dark_mode property so CUI internal colors and view background stay consistent. Returns whether clicked this frame.",
			"code": "var clicked = cui_call(\"theme_toggle\", [])\n# Current dark state can also be queried via view.is_dark_mode()",
			"opts": [
				["Parameters", "No parameters (pass an empty array [])"],
				["Returns", "bool: whether the button was clicked this frame (theme switches automatically on click)"],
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
			view.cui_call("avatar", ["Lin Xiaoman", {"size": 48, "status": "online"}])
			view.cui_call("avatar", ["Kate Zhao", {"size": 48, "status": "busy", "square": true}])
			view.cui_call("avatar", ["Tomas", {"size": 48, "status": "away"}])
			view.cui_call("avatar", ["Offline User", {"size": 48}])
			view.cui_call("avatar", ["Image Avatar", {"size": 56, "image": _get_demo_image(), "status": "online"}])
			view.cui_call("avatar", ["Mini", {"size": 28, "status": "online"}])
			view.row_end()
			view.secondary("Initials avatars use stable name-based colors; green/red/yellow dots at bottom-right indicate online / busy / away respectively.")

		"avatar_group":
			view.cui_call("avatar_group", [["Alice", "Bobby", "Chen", "Dora", "Ethan", "Fiona"], 4, 36])
			view.gap(16)
			view.cui_call("avatar_group", [["Alice Zhang", "Bob Li", "Cindy Wang"], 5, 28])
			view.gap(16)
			view.muted("First group has 6 people with max_visible=4, remaining fold into +2; no hover expansion, group shown as a whole.")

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
			var b1_text = "Your team space upgrades to Pro in 7 days; new feature preview is open"
			var r1 = view.cui_call("banner", [b1_text, true, {"tone": "info", "icon": "sparkles", "action": "View Details", "dismissible": true}])
			view.gap(10)
			var b2_text = "3 background tasks failed; check runtime logs promptly"
			var r2 = view.cui_call("banner", [b2_text, true, {"tone": "warning", "icon": "warning", "action": "View Logs", "dismissible": true}])
			view.gap(10)
			view.cui_call("banner", ["Account password updated; signed out on all other devices", true, {"tone": "success", "icon": "circle_check", "dismissible": false}])
			view.gap(12)
			view.row_begin({"width": 560, "gap": 12})
			if view.button("Reset Dismissible Banners###banner_reset", {"variant": "outline", "size": "sm"}):
				view.clear_state("banner:open:" + b1_text)
				view.clear_state("banner:open:" + b2_text)
			view.secondary("Action clicked b1=%s b2=%s, open b1=%s b2=%s" % [str(r1["action"]), str(r2["action"]), str(r1["open"]), str(r2["open"])])
			view.row_end()

		"empty_state":
			view.box_begin({"width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 14})
			var clicked = view.cui_call("empty_state", ["No matching files found", {"icon": "inbox", "description": "Try different keywords or clear filters, or upload a new file directly.", "action": "Upload File"}])
			view.box_end()
			if clicked:
				view.secondary("User clicked the \"Upload File\" button!")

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
			view.muted("Top group dither=true dot-matrix sweep, bottom group dither=false regular shimmer; skeletons in a group share one sweep.")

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
			view.button("Loading Button###loader_btn", {"loading": true})
			view.cui_call("loader", [{"style": "pulse", "size": 20, "color": "danger"}])
			view.cui_call("loader", [{"style": "bars", "size": 20, "color": "#14b8a6"}])
			view.muted("Small colored loaders are often used for inline async status hints")
			view.row_end()

		"status_spinner":
			var phase = int(Time.get_ticks_msec() / 2800) % 4
			var statuses = ["busy", "success", "busy", "error"]
			var labels = ["Autosave Draft", "Deploy Prod", "Sync Repo", "Index Docs"]
			view.row_begin({"width": 560, "gap": 26, "align": "center"})
			for i in range(4):
				var st = statuses[(phase + i) % 4]
				view.row_begin({"width": 132, "gap": 8, "align": "center"})
				var shown = view.cui_call("status_spinner", ["demo_fb_ss_" + str(i), st, {"size": 22, "keep": i == 1}])
				view.secondary(labels[i] if labels[i].length() < 8 else st)
				view.row_end()
			view.row_end()
			view.muted("Cycles status every 2.8s: busy spinner -> success/error check or cross dissolves after a pause; 2nd example has keep=true and stays visible.")

		"status_tag":
			var tags = [
				["Queued", "pending"], ["In Progress", "in_progress"], ["Submitted", "submitted"],
				["In Review", "in_review"], ["Approved", "success"], ["Failed", "failed"],
				["Expired", "expired"], ["Custom Tag", "custom"],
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
				if view.cui_call("status_tag", ["Removable Tag (click to delete)", "success", {"removable": true}]):
					_rem_tag_alive = false
					_rem_tag_clicked = true
			else:
				view.muted("Tag removed")
			if view.button("Restore Tag###stag_reset", {"variant": "outline", "size": "sm"}):
				_rem_tag_alive = true
			view.muted("Last click removed=" + str(_rem_tag_clicked))
			view.row_end()

		"progress_ring":
			view.row_begin({"width": 560, "gap": 40, "align": "center"})
			view.cui_call("progress_ring", ["Upload##ring1", 0.68, 104])
			var t = Time.get_ticks_msec() / 1000.0
			var anim_v = 0.5 + 0.5 * sin(t * 1.4)
			view.cui_call("progress_ring", ["Live##ring2", anim_v, 104])
			view.cui_call("progress_ring", ["##ring_hidden", 0.92, 80])
			view.cui_call("progress_ring", ["Done##ring3", 1.0, 96])
			view.row_end()
			view.muted("value ranges 0..1; the third ring label is \"##ring_hidden\" (id only, no bottom text).")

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
			view.muted("Click meter to clear clip:\n" + str(cleared))
			view.row_end()
			view.column_begin({"width": 320, "gap": 18})
			view.cui_call("level_meter", ["demo_fb_meter_h1", [lv[0], lv[1]], {"horizontal": true, "scale": false, "length": 280, "thickness": 12}])
			view.cui_call("level_meter", ["demo_fb_meter_h2", [lv[1] * 0.6, lv[0] * 0.5], {"horizontal": true, "segmented": true, "length": 280, "thickness": 8}])
			view.cui_call("level_meter", ["demo_fb_meter_v2", [lv[2], lv[0]], {"length": 100, "thickness": 8, "scale": false}])
			view.column_end()
			view.row_end()

		"meter":
			view.column_begin({"width": 540, "gap": 16})
			view.cui_call("meter", ["CPU Quota", 42, 100, "%"])
			view.cui_call("meter", ["Memory Usage (>75% yellow)", 13.2, 16.0, "GB"])
			view.cui_call("meter", ["Disk Space (>90% red)", 932, 1000, "GB"])
			view.cui_call("meter", ["Peak Bandwidth", 4.8, 10.0, "Gbps"])
			view.column_end()

		"metric":
			view.row_begin({"width": 580, "gap": 14, "wrap": true})
			view.cui_call("metric", ["Monthly Active Users", "48.2K", {"delta": 12.5, "icon": "users", "width": 180, "spark": [20, 24, 23, 30, 36, 41, 48]}])
			view.cui_call("metric", ["API P95 Latency", "128 ms", {"delta": -9.6, "lower_is_better": true, "icon": "zap", "width": 180, "spark": [210, 195, 180, 166, 150, 128]}])
			view.cui_call("metric", ["Error Rate", "2.4%", {"delta": 1.8, "icon": "alert", "width": 180, "spark": [1.1, 1.0, 1.4, 1.9, 1.6, 2.4], "color": "danger"}])
			view.row_end()

		"counter":
			var val = view.slider("demo_fb_counter_slider", "Adjust Value", 0.0, 999999.0, 48210.0, {"width": 480, "show_value": true})
			view.cui_call("counter", ["demo_fb_counter_main", val, {"group_thousands": true, "size": 46, "color": "accent"}])
			view.cui_call("counter", ["demo_fb_counter_dec", val * 1.25, {"format": "%.2f", "size": 30, "font": "mono"}])
			var t = Time.get_ticks_msec() / 1000.0
			view.cui_call("counter", ["demo_fb_counter_live", 500000.0 + 400000.0 * sin(t), {"group_thousands": true, "size": 36}])
			view.muted("The third row is an automatically rolling counter; watch each digit wheel transition independently.")

		"readout":
			view.row_begin({"width": 580, "gap": 30, "wrap": true, "align": "end"})
			view.cui_call("readout", ["CPU Frequency", "4.85", {"unit": "GHz", "detail": "Load normal", "size": "md", "accent": true}])
			view.cui_call("readout", ["VRAM Temp", "78.4", {"unit": "°C", "detail": "Near threshold", "tone": "warning", "size": "lg"}])
			view.cui_call("readout", ["Queue Backlog", "128", {"unit": "items", "size": "sm", "tone": "danger"}])
			view.row_end()

		"countdown":
			var elapsed = fmod(Time.get_ticks_msec() / 1000.0, 3600.0)
			var remain = 2.0 * 86400.0 + 5.0 * 3600.0 + 18.0 * 60.0 + 30.0 - elapsed
			view.cui_call("countdown", ["demo_fb_cd_main", remain, {}])
			view.gap(16)
			view.cui_call("countdown", ["demo_fb_cd_compact", remain, {"compact": true, "hide_days": true}])
			view.muted("Top: standard four-tile flip countdown (rolls every second); bottom: compact + hide_days mode.")

		"dot_display":
			view.column_begin({"width": 560, "gap": 16})
			view.cui_call("dot_display", ["READY  88:99:00", {"pitch": 5}])
			view.cui_call("dot_display", ["SIGNAL OK", {"pitch": 4, "accent": true}])
			view.cui_call("dot_display", ["#1A  DEPARTURE   NOW BOARDING  GATE 12  ", {"pitch": 3.5, "color": "#22c55e", "marquee": true, "width": 480}])
			view.cui_call("dot_display", ["PURE DOTS", {"pitch": 4, "no_dim": true, "color": "accent"}])
			view.column_end()
			view.muted("3rd row sets marquee=true with fixed width=480, scrolling overflowing text like a marquee.")

		"ticker":
			var items = [
				{"label": "NVDA", "value": "128.42", "delta": 2.36},
				{"label": "AAPL", "value": "231.80", "delta": -0.74},
				{"label": "TSLA", "value": "412.15", "delta": 4.12},
				{"label": "BTC/USD", "value": "96420.5", "delta": 1.85},
				{"label": "ETH/USD", "value": "3420.0", "delta": -1.26},
				{"label": "CSI 300", "value": "3988.2", "delta": 0.64},
				{"label": "USD/CNY", "value": "7.14", "delta": 0.0},
			]
			view.box_begin({"width": 580, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "clip": true})
			view.cui_call("ticker", ["demo_fb_ticker", items, {"speed": 70, "height": 44}])
			view.box_end()
			view.muted("Hover over the ticker tape to pause scrolling; left and right edges have built-in fade masks.")

		"selection_ring":
			view.box_begin({"width": 540, "gap": 18})
			view.button("Unselected Button###sr_b1", {"width": 200})
			view.button("Kate Selected This Card###sr_b2", {"width": 280, "variant": "primary"})
			view.cui_call("selection_ring", ["#ec4899", {"name": "Kate", "radius": 10}])
			view.button("Item Selected by Li Lei###sr_b3", {"width": 240, "variant": "outline"})
			view.cui_call("selection_ring", ["accent", {"name": "Li Lei"}])
			view.box_end()
			view.muted("selection_ring overlays the outer edge of the previously drawn widget without taking extra layout space.")

		"presence":
			view.row_begin({"width": 560, "gap": 30, "align": "center"})
			view.cui_call("presence", ["demo_fb_pres1", [
				{"name": "Alice Wang", "color": "#6366f1"},
				{"name": "Bob Li", "color": "#10b981"},
				{"name": "Chen Chen", "color": "#f59e0b"},
				{"name": "Kate", "idle": true},
				{"name": "Diana", "color": "#ec4899"},
				{"name": "Ethan"},
			], 5, 34])
			view.muted("Hover the avatar group on the left: members spread apart and away members dim")
			view.row_end()

		"presence_pill":
			view.column_begin({"width": 560, "gap": 16})
			view.cui_call("presence_pill", ["demo_fb_pp1", [
				{"name": "Zhou Zhou", "speaking": true, "tone": "accent"},
				{"name": "Alice", "tone": "teal"},
				{"name": "Boris", "tone": "violet"},
				{"name": "Xiao Ming", "away": true},
			], {"size": 28}])
			view.cui_call("presence_pill", ["demo_fb_pp2", [
				{"name": "Rachel", "speaking": false, "color": "#22c55e"},
				{"name": "Momo", "speaking": false},
			], {"size": 24, "max_visible": 4}])
			view.muted("In the 1st capsule \"Zhou Zhou\" has speaking=true, showing an avatar halo and wave bars on the capsule left.")
			view.column_end()

		"selection_bar":
			view.row_begin({"width": 540, "gap": 14, "wrap": true})
			for i in range(4):
				view.checkbox("demo_fb_selbar:sel:" + str(i), "File " + str(i + 1), i < 2)
			view.row_end()
			view.gap(8)
			view.box_begin({"id": "demo_fb_selbar_anchor", "width": 520, "pad": 12, "bg": "surface", "border": 1, "radius": 10})
			view.secondary("Batch action bar anchor card (check boxes above to see the floating bar)")
			view.box_end()
			var acts = [
				{"icon": "download", "label": "Download"},
				{"icon": "tag", "label": "Tag"},
				{"icon": "trash", "label": "Delete", "tone": "danger"},
			]
			var r = view.cui_call("selection_bar", ["demo_fb_selbar", 0, acts, {"item_count": 4, "count_format": "%d selected"}])
			if int(r["action"]) != -1:
				_selbar_last = int(r["action"])
			view.gap(72)
			view.secondary("Last non-empty action code: " + str(_selbar_last) + " (0..2 action index, -2 cleared); current selected: " + str(r["count"]))

		"checklist":
			var steps = [
				{"title": "Create your first workspace", "description": "Workspaces organize your team, projects, and permissions.", "done": true},
				{"title": "Invite 2 team members", "description": "Invite colleagues by email to collaborate with real-time sync.", "action": "Invite Now", "done": false},
				{"title": "Set up automation integrations", "description": "Connect GitHub or Slack for real-time notifications.", "action": "Set Up", "done": false},
			]
			view.box_begin({"width": 540})
			var r = view.cui_call("checklist", ["demo_fb_checklist", steps, {"title": "Quick Start Guide"}])
			view.box_end()
			view.gap(8)
			view.row_begin({"width": 540, "gap": 14, "align": "center"})
			if view.button("Reset Checks###cl_reset", {"variant": "outline", "size": "sm"}):
				for i in range(3):
					view.clear_state("demo_fb_checklist:step:" + str(i))
			view.secondary("Completed %d / 3 steps, action step index this frame: %d (click circles to toggle done)" % [int(r["done_count"]), int(r["action"])])
			view.row_end()

		"expandable_card":
			view.column_begin({"width": 560, "gap": 14})
			var b1 = view.cui_call("expandable_card_begin", ["Smart Alert Rules", false, {"description": "Configure trigger thresholds, notification channels, and quiet hours", "icon": "bell", "badge": "Recommended", "badge_tone": "accent", "state_key": "demo_fb_ec1"}])
			if b1:
				view.secondary("Current threshold: error rate > 2% for 5 minutes triggers phone and email alerts.")
				view.row_begin({"gap": 10})
				view.button("Test Alert###ec_t1", {"size": "sm"})
				view.button("Edit Rule###ec_t2", {"size": "sm", "variant": "outline"})
				view.row_end()
			view.cui_call("expandable_card_end", [])
			var b2 = view.cui_call("expandable_card_begin", ["Storage & Quota Details", true, {"description": "View current instance disk usage and expansion plan", "icon": "dashboard", "state_key": "demo_fb_ec2"}])
			if b2:
				view.secondary("Used 128 GB of 500 GB total; plenty of space left. Auto-renews next billing cycle.")
				view.progress(0.256, {"width": 500, "label": "Disk Usage", "show_value": true})
			view.cui_call("expandable_card_end", [])
			view.column_end()
			view.muted("Click a card header to expand or collapse; the second starts open=true, state key queryable via view.get_ui_state(\"demo_fb_ec1\").")

		"expandable_text":
			var long_txt = "CUI is an immediate-mode C UI library designed for real-time applications. All widgets are declared during each frame's build phase, so there is no tedious widget-tree lifecycle to maintain. Its layout engine combines flexible sizing with intrinsic measurement, supporting rows, columns, grids, and layered containers, with built-in spring physics animations, focus management, keyboard navigation, and a full accessibility semantic tree. Whether you are building a game editor, audio workstation, 3D toolchain, or data-intensive desktop software, CUI delivers smooth, refined interactions with minimal runtime overhead. This paragraph demonstrates the soft fade-out at the bottom of the last line when expandable_text is collapsed to two lines, and the smooth transition to full text after clicking Show more."
			view.box_begin({"width": 560})
			var toggled = view.cui_call("expandable_text", ["demo_fb_et1", long_txt, {"lines": 2, "fade_to": "background"}])
			view.box_end()
			view.secondary("Toggle link clicked this frame: " + str(toggled))

		"result_card":
			view.row_begin({"width": 560, "gap": 20, "align": "start"})
			var c1 = view.cui_call("result_card", ["demo_fb_rc1", _get_demo_image(), "Twilight Mountain & Sea Render", {"caption": "Diffusion v4 · 320x240", "badge": "Generated", "badge_tone": "success", "width": 260, "aspect": 1.15, "image_w": 320, "image_h": 240}])
			var c2 = view.cui_call("result_card", ["demo_fb_rc2", _get_demo_image(), "Aspect Crop Example", {"caption": "aspect=1.35, center-cropped from 1:1", "badge": "Queued 12s", "badge_tone": "warning", "width": 240, "aspect": 1.35, "image_w": 320, "image_h": 240}])
			view.row_end()
			view.secondary("Click card to return clicked: " + str(c1 or c2))

		"swipe_item":
			view.muted("Press and drag left or right on row content, release to trigger action (a long swipe triggers the first action directly):")
			view.box_begin({"width": 560, "pad": 8, "gap": 8, "bg": "surface", "border": 1, "radius": 12})
			var left_acts = [{"icon": "check", "label": "Done", "tone": "success"}]
			var right_acts = [{"icon": "bell", "label": "Remind Later", "tone": "warning"}, {"icon": "trash", "label": "Delete", "tone": "danger"}]
			for i in range(3):
				view.cui_call("swipe_item_begin", ["demo_fb_swipe_" + str(i), left_acts, right_acts])
				view.cui_call("icon", ["mail", 20, "muted"])
				view.column_begin({"gap": 2})
				view.label("Product Design Review Notes #" + str(i + 1))
				view.muted("Today 14:00 · Product Collaboration Group")
				view.column_end()
				var act = int(view.cui_call("swipe_item_end", []))
				if act != -1:
					_swipe_last = act
			view.box_end()
			view.secondary("Last triggered action code: " + str(_swipe_last) + " (-1 none; 0 left done; 100=right remind, 101=right delete)")

		"toc":
			view.row_begin({"width": 580, "gap": 20, "align": "start"})
			view.scroll_begin({"id": "demo_fb_toc_scroll", "width": 380, "height": 260, "pad": 6, "gap": 6})
			var sections = [
				["intro", "Quick Start", "Create a CuiView node in your project after installing the extension to declare UI with immediate-mode APIs inside frame callbacks. All widgets are built around a lightweight context pointer with no manual widget allocation."],
				["layout", "Layout System", "Row, column, grid, and layer box models support fixed pixels, intrinsic fit, and remaining grow. Combined with flex stretch ratios, they build responsive desktop panels and toolbars."],
				["theme", "Themes & Colors", "Built-in light and dark themes with accent palettes and color references by token name. Changing the theme smoothly transitions backgrounds, borders, and text colors across all widgets."],
				["input", "Input & Focus", "Keyboard Tab navigation, mouse capture, and IME candidate window positioning for text input are built in. Focus rings appear only during keyboard navigation, keeping mouse-driven UI clean."],
				["anim", "Animation System", "Spring physics and easing curves are built into the core. Widget size collapse, ring progress, and rolling digits share a unified time step and reduced-motion accessibility fallback."],
			]
			for s in sections:
				view.cui_call("toc_anchor", [s[0]])
				view.heading(s[1], 3)
				view.text(s[2] + s[2].substr(0, 20), {"width": 350, "size": 13})
			view.scroll_end()
			var toc_items = [
				{"title": "Quick Start", "anchor": "intro", "level": 0},
				{"title": "Layout System", "anchor": "layout", "level": 0},
				{"title": "Flexible Sizing", "anchor": "layout", "level": 1},
				{"title": "Themes & Colors", "anchor": "theme", "level": 0},
				{"title": "Input & Focus", "anchor": "input", "level": 0},
				{"title": "Animation System", "anchor": "anim", "level": 0},
			]
			var active = int(view.cui_call("toc", ["demo_fb_toc_scroll", toc_items]))
			view.column_begin({"width": 130, "gap": 8})
			view.secondary("Active\nindex: " + str(active))
			view.muted("Try scrolling left or clicking the TOC on the right")
			view.column_end()
			view.row_end()

		"user_menu":
			view.row_begin({"width": 560, "gap": 30, "align": "start"})
			view.box_begin({"width": 270})
			var opened = view.cui_call("user_menu_begin", ["Lin Xiaoman", {"detail": "xiaoman@example.com", "status": "online", "placement": "bottom", "width": 248}])
			if opened:
				view.button("Profile###um_p1", {"variant": "ghost", "icon": "user", "width": "fill"})
				view.button("Preferences###um_p2", {"variant": "ghost", "icon": "settings", "width": "fill"})
				view.separator()
				view.button("Sign Out###um_p3", {"variant": "ghost", "icon": "log_out", "width": "fill"})
			view.cui_call("user_menu_end", [])
			view.box_end()
			var opened2 = view.cui_call("user_menu_begin", ["Admin", {"compact": true, "placement": "bottom_end", "width": 220}])
			if opened2:
				view.button("Switch Account###um_c1", {"variant": "ghost", "width": "fill"})
				view.button("Log Out###um_c2", {"variant": "ghost", "width": "fill"})
			view.cui_call("user_menu_end", [])
			view.column_begin({"width": 200, "gap": 6})
			view.secondary("Left: full name trigger\nRight: compact avatar-only")
			view.muted("Click avatar or name row to open menu (begin/end scope pushed only while menu is expanded)")
			view.column_end()
			view.row_end()

		"theme_switcher":
			view.column_begin({"width": 600, "gap": 14, "align": "start"})
			view.row_begin({"width": "fill", "gap": 18, "align": "center"})
			var def1 = 1 if view.is_dark_mode() else 0
			var r1 = view.cui_call("theme_switcher", [def1, true, "theme_switcher:mode_a"])
			view.column_begin({"gap": 2})
			view.secondary("With system mode (3 segments), current mode=" + str(r1["mode"]))
			view.muted("0=Light  1=Dark  2=System (system dark currently " + str(DisplayServer.is_dark_mode()) + ")")
			view.column_end()
			view.row_end()
			view.row_begin({"width": "fill", "gap": 18, "align": "center"})
			var r2 = view.cui_call("theme_switcher", [def1, false, "theme_switcher:mode_b"])
			view.column_begin({"gap": 2})
			view.secondary("Light/dark only (2 segments), current mode=" + str(r2["mode"]))
			view.muted("No monitor icon; clicking switches the current CuiView theme immediately")
			view.column_end()
			view.row_end()
			view.muted("Resolved dark_mode of current view = " + str(view.is_dark_mode()) + ". Both instances have independent state keys and node IDs; outside system mode, light/dark syncs with the global CUI theme.")
			view.column_end()

		"theme_toggle":
			view.row_begin({"width": 560, "gap": 18, "align": "center"})
			var clicked = view.cui_call("theme_toggle", [])
			view.heading("Current Theme: " + ("Dark" if view.is_dark_mode() else "Light"), 3)
			view.row_end()
			view.secondary("Click the sun/moon icon button to morph between light and dark themes; click result this time: " + str(clicked))
