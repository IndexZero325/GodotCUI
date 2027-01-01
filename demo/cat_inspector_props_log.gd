extends RefCounted

# Property inspection and logging domain: all 17 C APIs registered under canonical short names, across 14 standalone component pages.
# Numeric property row state is stored in bool/float/int/text_state (key suffix :value or :text); colors and vectors live in ext_structs.

const CAT := "Inspector and Logging"
const LEVEL_NAMES := ["TRACE", "DEBUG", "INFO", "WARN", "ERROR"]
const LOG_MAIN := "demo_ip_log_main"

var _seeded := {}
var _insp_snapshot := {}
var _append_serial := 0

func category_name() -> String:
	return CAT

func items() -> Array:
	return [
		{"id": "inspector", "cat": CAT, "title": "Property Inspector", "method": "inspector_begin", "brief": "Two-column property inspector container with a draggable splitter", "methods": ["inspector_begin", "inspector_end"]},
		{"id": "inspector_group", "cat": CAT, "title": "Collapsible Group", "method": "inspector_group", "brief": "Collapsible property group header with spring animation", "methods": ["inspector_group"]},
		{"id": "prop_bool", "cat": CAT, "title": "Boolean Property Row", "method": "prop_bool", "brief": "Boolean property row rendered as a switch or checkbox", "methods": ["prop_bool"]},
		{"id": "prop_float", "cat": CAT, "title": "Float Property Row", "method": "prop_float", "brief": "Float property row with draggable scrub editing", "methods": ["prop_float"]},
		{"id": "prop_int", "cat": CAT, "title": "Integer Property Row", "method": "prop_int", "brief": "Integer property row with stepping and range clamping", "methods": ["prop_int"]},
		{"id": "prop_enum", "cat": CAT, "title": "Enum Property Row", "method": "prop_enum", "brief": "Enum property row using a dropdown selector", "methods": ["prop_enum"]},
		{"id": "prop_color", "cat": CAT, "title": "Color Property Row", "method": "prop_color", "brief": "Color property row with swatch preview and hex picker", "methods": ["prop_color"]},
		{"id": "prop_text", "cat": CAT, "title": "Text Property Row", "method": "prop_text", "brief": "Single-line text input property row", "methods": ["prop_text"]},
		{"id": "prop_vec", "cat": CAT, "title": "Vector Property Row", "method": "prop_vec", "brief": "Vector property with side-by-side draggable XYZW components", "methods": ["prop_vec"]},
		{"id": "log_view", "cat": CAT, "title": "Log Console", "method": "log_view", "brief": "Log view with level filtering, search highlighting, follow, and copy", "methods": ["log_view", "log_init"]},
		{"id": "log_append", "cat": CAT, "title": "Append Log", "method": "log_append", "brief": "Append plain-text log entries by level safely (including appendv)", "methods": ["log_append", "log_appendv"]},
		{"id": "log_append_text", "cat": CAT, "title": "Append Timestamped Log", "method": "log_append_text", "brief": "Append a log entry with an explicit second-based timestamp and byte length", "methods": ["log_append_text"]},
		{"id": "log_get", "cat": CAT, "title": "Read Log Line", "method": "log_get", "brief": "Read ring-buffer lines by index with safely copied fields", "methods": ["log_get"]},
		{"id": "log_clear", "cat": CAT, "title": "Clear Log Buffer", "method": "log_clear", "brief": "Reset the ring indices while keeping external storage and cumulative totals", "methods": ["log_clear"]},
	]

func docs() -> Dictionary:
	return {
		"inspector": {
			"intro": "The property inspector organizes the UI into a left label column and a right editor column, separated by a draggable vertical divider that adjusts the width ratio (narrow containers stack into two rows automatically). inspector_begin always returns true internally and opens the container; inspector_end closes the current open group and closes the outer container. Groups from inspector_group close automatically at the next group or at inspector_end.",
			"code": 'var ok = cui_call("inspector_begin", ["props", {"width": 560, "label_width": 150}])\nif ok:\n    if cui_call("inspector_group", ["Transform", true, {"key": "grp_t"}]):\n        var p = cui_call("prop_vec", ["Position", [0, 1, 0], 3, {"key": "pos"}])\n        var s = cui_call("prop_float", ["Scale", 1.0, {"key": "scale", "min": 0.01, "max": 10.0, "step": 0.05}])\n        print(p["value"], s["value"])\n    cui_call("inspector_end", [])',
			"opts": [
				["inspector_begin args[0] (id)", "Unique inspector id string"],
				["opts.width / opts.label_width", "width is cui_size (default fill); label_width is the initial label column width in points (default 38% of container width)"],
				["inspector_begin return value", "bool, always true (inside a ready frame); pushed onto the push_scope auto-close stack"],
				["inspector_end args and return", "No arguments; pops the matching inspector stack and calls cui_inspector_end, returning bool for whether pairing succeeded; unclosed scopes auto-close at frame end"],
				["Row id rules", "Each row creates its editor within the label scope, so labels (including ## suffixes) should be unique under the same parent container"],
			],
		},
		"inspector_group": {
			"intro": "inspector_group draws a 40px-tall collapsible group header (chevron icon plus title text); click the header or focus it and press Left/Right arrow keys to expand or collapse. The return value indicates whether group rows should be built: it stays true while the collapse spring animation is still running and returns false once fully collapsed. When the open pointer is NULL, it is a non-collapsible plain section header. The group container closes automatically at the next group or at inspector_end; never call inspector_end for it separately.",
			"code": 'cui_call("inspector_begin", ["ig_demo", {"width": 540}])\nvar show_a = cui_call("inspector_group", ["Basic Properties", true, {"key": "grp_a"}])\nif show_a:\n    cui_call("prop_bool", ["Visible", true, {"key": "vis"}])\n# Plain section (non-collapsible): opts.foldable = false\ncui_call("inspector_group", ["Read-only Info", {"foldable": false}])\ncui_call("inspector_end", [])',
			"opts": [
				["args[0] (title)", "Group title string; also used as the source of the internal id"],
				["args[1] (open)", "Initial expanded boolean (default true); if args[1] is a Dictionary directly, it is treated as opts"],
				["opts.key", "Overrides the default state key prefix to prevent same-name groups in different panels from sharing state"],
				["opts.foldable", "Defaults to true and binds persistent open state; when false, passes a NULL pointer to C so the title is non-collapsible and always returns true"],
				["State key", "<opts.key or title>:open (bstate, toggled directly by CUI on click)"],
				["Return value", "bool: true to build group rows; false to skip group rows (note that no paired end is needed)"],
			],
		},
		"prop_bool": {
			"intro": "A boolean property row places a switch (default) or checkbox (opts.checkbox=true) to the right of the label; clicking toggles the persistent bool and returns changed. The label column width comes from the current inspector (default 120pt when outside an inspector). Persistent state is managed by the extension per key, so passing the initial value repeatedly across frames does not overwrite user edits.",
			"code": 'var r = cui_call("prop_bool", ["Enable VSync", true, {"key": "vsync"}])\nif r["changed"]:\n    print("Switch toggled: ", r["value"])\ncui_call("prop_bool", ["Checkbox style", false, {"key": "cb_style", "checkbox": true}])',
			"opts": [
				["args[0] (label)", "Left label text (supports ## suffix to distinguish rows with the same label)"],
				["args[1] (value)", "Initial bool value, applied only when the persistent state is first created"],
				["opts.checkbox", "true uses a checkbox; false/omitted uses a switch"],
				["opts.disabled / opts.tooltip", "Disable the whole row / show a tooltip when hovering the label"],
				["opts.key and state key", "Default key is <label>:value (bstate); opts.key overrides the prefix, and view.get_ui_state(key) reads it"],
				["Return value", "Dictionary: {changed: bool, value: bool} (value is the latest value after the call)"],
			],
		},
		"prop_float": {
			"intro": "The float property row provides a left/right draggable scrub field: drag the field or its left label to adjust the value (hold Shift for fine steps), click to type directly, and use arrow keys to step by step. Range clamping and a range track line are enabled when opts.min < opts.max; when the two do not form a valid interval, the range is treated as unbounded.",
			"code": 'var r = cui_call("prop_float", ["Roughness", 0.5, {"key": "roughness", "min": 0.0, "max": 1.0, "step": 0.01, "format": "%.2f"}])\nprint("roughness=", r["value"], " changed_this_frame=", r["changed"])',
			"opts": [
				["args[0] (label) / args[1] (value)", "Label text / initial float value (maintained internally after the persistent fstate is first created)"],
				["opts.min / opts.max", "Numeric range; bounded only when max > min, otherwise unbounded"],
				["opts.step", "Step size for dragging and arrow keys; when <=0, defaults to 1/100 of the range (0.1 when unbounded)"],
				["opts.format / opts.suffix", "printf format string (e.g. \"%.2f\", decimal places inferred from step by default) / unit suffix after the number (e.g. \"px\", \"deg\")"],
				["opts.tooltip / opts.disabled", "Label hover tooltip / disable row"],
				["State key and return value", "State key <opts.key or label>:value (fstate); returns {changed: bool, value: float}"],
			],
		},
		"prop_int": {
			"intro": "The integer property row builds on a step-scrub field for integer editing: drag the label or value field to adjust the integer, while the backend rounds the float scrub result and clamps it to integer bounds. When min > max fails to hold, the range falls back to the bounds of exactly representable floating-point integers.",
			"code": 'var r = cui_call("prop_int", ["Max Particles", 500, {"key": "max_particles", "min": 0, "max": 10000, "step": 10, "suffix": " pcs"}])\nprint(r["value"])',
			"opts": [
				["args[0] (label) / args[1] (value)", "Label text / initial integer value"],
				["opts.min / opts.max / opts.step", "Integer range and step (step is rounded up and at least 1)"],
				["opts.format / opts.suffix", "Format string (default \"%.0f\") and unit suffix"],
				["opts.tooltip / opts.disabled", "Label tooltip / disable"],
				["State key and return value", "State key <opts.key or label>:value (istate); returns {changed: bool, value: int}"],
			],
		},
		"prop_enum": {
			"intro": "The enum property row places a dropdown selector filling the editor column width on the right, using the strings in the items array as options. Clicking opens a popup list; after selection, index updates and changed is returned. items accepts either a plain Array or PackedStringArray; strings are interned for the frame lifetime so pointers remain safe during popup drawing.",
			"code": 'var modes = ["Normal", "Overlay", "Multiply", "Screen"]\nvar r = cui_call("prop_enum", ["Blend Mode", modes, 1, {"key": "blend_mode"}])\nprint("Current option: ", modes[r["index"]], " index=", r["index"])',
			"opts": [
				["args[0] (label) / args[1] (items)", "Label text / option string array (Array or PackedStringArray; count is taken from the array length automatically)"],
				["args[2] (index)", "Initial selected index integer (if a Dictionary is passed, it is treated as opts and index defaults to 0)"],
				["args[3] (opts)", "Option dictionary: placeholder (text when nothing is selected), tooltip, disabled, and other cui_prop_opts fields"],
				["State key", "<opts.key or label>:value (istate)"],
				["Return value", "Dictionary: {changed: bool, value: int, index: int}, where value equals index"],
			],
		},
		"prop_color": {
			"intro": "The color property row shows a color swatch matching the width of the input boxes above and below it plus a #RRGGBB text button; clicking opens a full color picker (HSV panel and swatches). The color value is stored as a cui_color in a persistent object in the extension's ext_structs (fixed address) and converted to a Godot Color on return. Note that this persistent object does not use get_ui_state; read the returned value field instead.",
			"code": 'var r = cui_call("prop_color", ["Base Color", Color(0.3, 0.55, 0.95, 1.0), {"key": "base_col"}])\nif r["changed"]:\n    print("New color hex: ", r["value"].to_html(false))',
			"opts": [
				["args[0] (label) / args[1] (value)", "Label text / initial color (supports Godot Color, #rrggbb string, color token, or [r,g,b,(a)] 0..1 array; default white)"],
				["opts.key / opts.disabled / opts.tooltip", "State key prefix / disable the whole row / label tooltip"],
				["Persistent storage key", "<opts.key or label>:value in ext_structs (cui_color)"],
				["Return value", "Dictionary: {changed: bool, value: Color, color: Color} (value and color are identical)"],
			],
		},
		"prop_text": {
			"intro": "The text property row embeds a single-line editable input on the right, bound internally to a fixed-capacity character buffer allocated by the extension's tstate (its address never changes). Supports placeholder text, right-hand suffix, and disabled state, and returns the latest UTF-8 string for external storage.",
			"code": 'var r = cui_call("prop_text", ["Object Name", "DirectionalLight3D", {"key": "obj_name", "cap": 256, "placeholder": "Enter name"}])\nif r["changed"]:\n    print("Text updated: ", r["text"])',
			"opts": [
				["args[0] (label) / args[1] (text)", "Label text / initial text (written when the buffer is first created)"],
				["opts.text / opts.cap", "opts.text takes priority as initial text when present; cap is the buffer capacity in bytes (default 4096, max 4MB) and only applies on first allocation"],
				["opts.placeholder / opts.suffix", "Placeholder hint when input is empty / unit or hint at the end of the input"],
				["opts.disabled / opts.tooltip / opts.key", "Disable / label tooltip / state key prefix override"],
				["State key and return value", "tstate key is <opts.key or label>:text; returns {changed: bool, text: String, value: String} (text and value are identical)"],
			],
		},
		"prop_vec": {
			"intro": "The vector property row packs 2, 3, or 4 float scrub boxes compactly side by side in one row, with X/Y/Z/W axis prefixes colored in rose, green, sky blue, and purple palette tones. The underlying float array is allocated at fixed length by ext_make on first creation (and never resized afterwards), so C pointers are absolutely stable across frames.",
			"code": 'var r = cui_call("prop_vec", ["Position", [0.0, 1.5, -2.0], 3, {"key": "position", "step": 0.1}])\nprint("x=", r["value"][0], " y=", r["value"][1], " z=", r["value"][2])',
			"opts": [
				["args[0] (label) / args[1] (value)", "Label text / initial component array (supports Array, PackedFloat32Array/64Array, Vector2/3/4)"],
				["args[2] (components)", "Component count 1..4 (when omitted or an opts dictionary is passed, inferred from initial array length, defaulting to 3 if empty); fixed after first creation"],
				["args[3] (opts)", "cui_prop_opts: min, max, step, format, suffix, disabled, tooltip, key"],
				["Persistent storage", "Fixed-length std::vector<float> created by ext_make, keyed by <opts.key or label>:value; returns the latest Array"],
				["Return value", "Dictionary: {changed: bool, value: Array, values: Array, components: int}, where value is the float array"],
			],
		},
		"log_view": {
			"intro": "The log view is a console with a full toolbar: 5 level filter toggles, a search box (filters and highlights matches), Follow auto-scroll to the latest line, Copy (selected or all visible lines), and Clear. Supports click selection, Shift range selection, and Ctrl+A/Ctrl+C/Esc/End keyboard shortcuts. The underlying cui_log_buffer uses an external storage model: the extension holds a fixed line array and character ring buffer per log id, appends without malloc, and drops the oldest lines when full.",
			"code": 'cui_call("log_init", ["app_log", {"line_cap": 512, "text_cap": 131072}])\ncui_call("log_append", ["app_log", "info", "Server started successfully"])\ncui_call("log_view", ["lv", "app_log", {"height": 300, "timestamps": true, "width": 540}])',
			"opts": [
				["log_init (id, opts)", "Allocates a persistent LogHolder for the log id (lines + text + cui_log_buffer) and calls cui_log_init to bind it after make_shared; defaults to 512 lines / 128KB text"],
				["opts.line_cap / opts.text_cap / opts.now", "Line capacity and text byte capacity on first creation; now optionally sets an initial timestamp in seconds (explicitly setting now switches to a manual clock)"],
				["log_init return", "Dictionary: {count, first, line_cap, text_cap, total, now, created, level_count}; repeated calls do not reset existing buffers (created=false)"],
				["log_view args[0] / args[1]", "View id / log buffer id (when omitted or args[1] is an opts dictionary, log id defaults to view id; auto-created with default capacity if not initialized)"],
				["opts.width / opts.height", "width defaults to fill; height defaults to 320, and a negative value fills the remaining parent height"],
				["opts.timestamps / no_toolbar / size", "Whether to show the HH:MM:SS.mmm time column (default false) / hide toolbar (default false) / font size (default 12)"],
				["log_view return value", "bool true (the C function returns void)"],
			],
		},
		"log_append": {
			"intro": "Appends a log line to the specified log buffer. level supports integers 0..4 (TRACE/DEBUG/INFO/WARN/ERROR) or strings \"trace\"/\"debug\"/\"info\"/\"warn\"/\"warning\"/\"error\". The wrapper always writes plain text via cui_log_append(buf, level, \"%s\", text) and never expands user text as a format string, so characters like %s and %d in messages display literally and safely. log_appendv is implemented as the same safe thin alias because GDScript cannot construct a C va_list.",
			"code": 'cui_call("log_append", ["app_log", "warn", "Shader compile took %d ms"]) # %d shown literally\nvar st = cui_call("log_appendv", ["app_log", 4, "Plain-text error %s"])\nprint("Current line count: ", st["count"], " Total appended: ", st["total"])',
			"opts": [
				["args[0] (id) / args[1] (level)", "Log buffer id / log level (integer 0..4 or level name string, clamped to valid range if out of bounds)"],
				["args[2] (text)", "Plain-text log body; trailing newlines are stripped and other control characters replaced with spaces"],
				["args[3] (opts.now)", "Optional: buf.now timestamp (seconds) for this entry; when omitted and not in manual clock mode, auto-updated to seconds since holder creation"],
				["log_appendv notes", "Identical signature to log_append; performs no variadic printf formatting and is only a thin alias calling the %s-safe wrapper"],
				["Return value", "Dictionary log state: {count, first, line_cap, text_cap, total, now, level_count, ...} (no ready-frame guard needed; callable outside frames)"],
			],
		},
		"log_append_text": {
			"intro": "cui_log_append_text appends a log entry with a directly specified timestamp (in seconds, double) and byte length, and the time column formats it as HH:MM:SS.mmm. time can also be null to use the buffer's current now; len = -1 means up to the string terminator, while a positive value truncates to that many bytes (the extension clamps automatically to the actual UTF-8 byte length to prevent out-of-bounds reads).",
			"code": 'cui_call("log_append_text", ["app_log", "error", 3661.25, "Error line with explicit timestamp", -1])\n# time=3661.25 s -> displays 01:01:01.250; with len=6 only the first 6 bytes are taken (align UTF-8 truncation to character boundaries)',
			"opts": [
				["args[0] (id) / args[1] (level)", "Log buffer id / log level (0..4 or string)"],
				["args[2] (time)", "Timestamp in seconds (double); pass null to use buffer now (and refresh the auto clock); passing a string directly in this slot is shorthand for text"],
				["args[3] (text) / args[4] (len)", "Body text / number of bytes to append (default -1 means the whole string, clamped to actual string byte length)"],
				["args[5] (opts)", "Optional Dictionary; supports a now field specifying a fallback time when time is null"],
				["Return value", "Dictionary log state (count, total, level_count, etc.); safe-copy timing is handled synchronously by CUI"],
			],
		},
		"log_get": {
			"intro": "log_get reads a log line by row index i: 0 is the oldest line currently in the buffer and count-1 is the newest (converted to a ring position underneath). The returned cui_log_line* and text pointer are only valid inside the buffer, so this wrapper immediately copies level, time, len, text, and other fields into a standalone GDScript Dictionary and String before returning, safe to hold long-term.",
			"code": 'var st = cui_call("log_init", ["app_log"])\nfor i in range(st["count"]):\n    var line = cui_call("log_get", ["app_log", i])\n    print(line["index"], " [", line["level_name"], "] ", line["text"])',
			"opts": [
				["args[0] (id) / args[1] (index)", "Log buffer id / row index (0 is the oldest line; valid range is 0 <= i < buf->count)"],
				["Return value (hit)", "Dictionary: {index, seq (global line number), level (0..4), level_name (lowercase label), time (seconds), len, text (String copy), count, total}"],
				["Return value (out of bounds)", "Mapped to null (Variant NIL) when C returns NULL"],
				["count source", "Read directly from the cui_log_buffer.count field (no need to iterate lines)"],
			],
		},
		"log_clear": {
			"intro": "cui_log_clear zeroes first, count, text_end, and each level_count of the ring buffer, without freeing or reallocating external lines/text memory and without resetting the cumulative appended-line total. Existing storage is immediately reusable after clearing, making it suitable for a Clear Console button or resetting logs before a new build.",
			"code": 'cui_call("log_append", ["app_log", "info", "This line will be cleared"])\nvar st = cui_call("log_clear", ["app_log"])\nprint("count after clear=", st["count"], " total(cumulative)=", st["total"])',
			"opts": [
				["args[0] (id)", "Log buffer id to clear (an empty buffer with default capacity is auto-created if missing)"],
				["Scope of clearing", "Resets first/count/text_end/level_count; keeps lines/text capacity and pointers, and preserves total and now"],
				["log_view toolbar Clear", "The Clear button on the log_view toolbar also calls cui_log_clear internally in C"],
				["Return value", "Dictionary log state (count=0 after clearing, total keeps the historical cumulative value)"],
			],
		},
	}

func _ensure_seeded(view, log_id: String, n: int) -> void:
	var st = view.cui_call("log_init", [log_id, {"line_cap": 512, "text_cap": 131072}])
	var need = bool(st.get("created", false)) or (int(st["count"]) == 0 and not bool(_seeded.get(log_id, false)))
	if need:
		_seed_lines(view, log_id, n)

func _seed_lines(view, log_id: String, n: int) -> void:
	var samples := [
		[2, "Application initialized · Vulkan render backend ready"],
		[0, "Trace: entered main loop iteration, dt=%.4f"],
		[1, "Debug: resource cache cache_hit_rate=98.4%"],
		[2, "Loaded 42 textures in 18.6 ms · texture atlas packing complete"],
		[3, "Warning: shadow map resolution exceeds recommended 2048"],
		[1, "Debug: net packet seq=1042 rtt=12ms"],
		[2, "Scene `Level_01` instantiated · scene node count 318"],
		[4, "Error: failed to open optional config (fallback used)"],
		[0, "Trace: pool alloc bytes=4096 slot=7"],
		[2, "Audio mixer ready: 48kHz stereo · audio driver OK"],
		[3, "Warn: texture `ui/hero_bg` does not have mipmaps enabled"],
		[2, "Worker pool resized to 8 threads · thread pool expanded"],
		[1, "Debug: GC stats live=1024 freed=128"],
		[2, "Window resized to 1280x720 · logical size updated"],
		[4, "Error: script exception caught NullInstance @ player.gd:42"],
		[0, "Trace: input event key=SPACE pressed"],
		[2, "Autosave completed in 12 ms · autosave succeeded"],
		[3, "Deprecated API `get_fps` used in plugin_x"],
		[1, "Debug: memory usage RSS=184MB, VRAM=312MB"],
		[2, "Physics tick stable at 60Hz · physics step 16.67ms"],
		[3, "Warning: particle emitter count > budget (1050/1024)"],
		[2, "Nav mesh baked: 128 polygons · navmesh bake complete"],
		[0, "Trace: draw calls=214, triangles=48210"],
		[1, "Debug: HTTP 200 /api/v1/status in 34ms"],
		[2, "Localization loaded `zh_CN` · loaded 1420 entries"],
		[4, "Error: audio stream decode failed (corrupt header)"],
		[3, "Warn: shader variant compilation took 240 ms"],
		[2, "Physics body sleeping · rigid body entered sleep state"],
		[1, "Debug: joystick 0 connected (XInput)"],
		[2, "Shader cache flushed · shader cache cleared"],
		[3, "Warning: animation blend tree node `BlendSpace2D` weights not normalized"],
		[2, "Connection established to lobby.example.com:7777"],
		[0, "Trace: mutex lock/unlock ok id=net_send"],
		[2, "Inventory synced · inventory item count 57"],
		[1, "Debug: GC pause 0.42 ms"],
		[3, "Warn: audio bus `Music` peak near clipping (-0.4dB)"],
		[2, "Plugin `cui_godot` initialized · extension plugin ready"],
		[0, "Trace: profiler begin frame scope=ui"],
		[4, "Error: texture upload failed for slot 13 (retrying)"],
		[2, "Retry succeeded · retry #2 succeeded"],
		[1, "Debug: frame time avg=4.2ms p99=7.8ms"],
		[2, "Ready for input · waiting for player input"],
		[3, "Warn: format strings %s %d are kept literally in plain-text mode"],
		[2, "Demo log seed complete · sample log initialization finished"],
		[2, "Tip: click the trace/debug/warn pills in the toolbar to filter by level"],
		[1, "Tip: type `texture` or `Error` in the search box to test filtering and highlighting"],
		[3, "Tip: scrolling up disables Follow; scroll back to bottom or press End to resume"],
		[2, "Tip: click a log row to select, Shift+click for range select, Ctrl+C to copy"],
	]
	var base_t = float(Time.get_ticks_msec()) / 1000.0 - float(n) * 0.23
	for i in range(n):
		var s = samples[i % samples.size()]
		view.cui_call("log_append_text", [log_id, s[0], base_t + float(i) * 0.23, s[1], -1])
	_seeded[log_id] = true

func _prop_row_opts() -> Dictionary:
	return {"key": "demo_ip_tmp", "min": -100.0, "max": 100.0, "step": 0.1}

func preview(page_id: String, view) -> void:
	view.column_begin({"width": 560, "gap": 10})
	match page_id:
		"inspector":
			var b_ok = view.cui_call("inspector_begin", ["demo_ip_insp", {"width": 560, "label_width": 150}])
			var e_ok = false
			if b_ok:
				var g1 = view.cui_call("inspector_group", ["Transform", true, {"key": "demo_ip_grp_t"}])
				if g1:
					var r_pos = view.cui_call("prop_vec", ["Position", [0.0, 1.5, -2.0], 3, {"key": "demo_ip_pos"}])
					var r_rot = view.cui_call("prop_float", ["Rotation Yaw", 45.0, {"key": "demo_ip_yaw", "min": -180.0, "max": 180.0, "step": 1.0, "suffix": " deg"}])
					var r_vis = view.cui_call("prop_bool", ["Visible", true, {"key": "demo_ip_vis"}])
					_insp_snapshot["Position"] = r_pos["value"]
					_insp_snapshot["Rotation"] = "%.1f" % float(r_rot["value"])
					_insp_snapshot["Visible"] = r_vis["value"]
				var g2 = view.cui_call("inspector_group", ["Material Appearance", true, {"key": "demo_ip_grp_m"}])
				if g2:
					var r_col = view.cui_call("prop_color", ["Base Color Albedo", Color(0.36, 0.56, 0.95, 1.0), {"key": "demo_ip_albedo"}])
					var r_shade = view.cui_call("prop_enum", ["Shading Mode", ["Standard", "Unshaded", "Wireframe"], 0, {"key": "demo_ip_shade"}])
					var r_name = view.cui_call("prop_text", ["Material Name", "Mat_Floor_01", {"key": "demo_ip_matname", "cap": 128}])
					_insp_snapshot["Base Color"] = "#" + (r_col["value"] as Color).to_html(false).to_upper()
					_insp_snapshot["Shading"] = r_shade["index"]
					_insp_snapshot["Name"] = r_name["text"]
				e_ok = view.cui_call("inspector_end", [])
			view.muted("Panel open/end pairing done: " + str(e_ok) + " (begin always opens the container; end closes the current group and the inspector)")
			view.label("Live property snapshot (syncs here after editing any property above):")
			var lines := ""
			for k in _insp_snapshot.keys():
				lines += str(k) + " = " + str(_insp_snapshot[k]) + "\n"
			view.code(lines)
			var sk = view.get_ui_state("demo_ip_yaw:value", 0.0)
			view.secondary("get_ui_state(\"demo_ip_yaw:value\") = " + str(sk) + " (read colors and vectors from the returned Dictionary)")
		"inspector_group":
			view.cui_call("inspector_begin", ["demo_ip_grp_insp", {"width": 560, "label_width": 140}])
			var ga = view.cui_call("inspector_group", ["Expanded by Default", true, {"key": "demo_ip_ga"}])
			if ga:
				view.cui_call("prop_float", ["Group Value A", 10.0, {"key": "demo_ip_ga_v", "min": 0.0, "max": 50.0}])
			var gb = view.cui_call("inspector_group", ["Collapsed by Default (click title to expand)", false, {"key": "demo_ip_gb"}])
			if gb:
				view.cui_call("prop_bool", ["Group Toggle B", true, {"key": "demo_ip_gb_v"}])
			var gc = view.cui_call("inspector_group", ["Plain Section Header (foldable=false)", true, {"key": "demo_ip_gc", "foldable": false}])
			if gc:
				view.muted("This group passes a NULL open pointer: no chevron, header always expanded and returns true.")
			view.cui_call("inspector_end", [])
			view.secondary("Group A expanded = " + str(view.get_ui_state("demo_ip_ga:open", true)) +
				" · Group B expanded = " + str(view.get_ui_state("demo_ip_gb:open", true)))
		"prop_bool":
			view.label("Boolean property row (works directly outside an inspector too; label column defaults to 120pt):")
			var r1 = view.cui_call("prop_bool", ["Enable MSAA##demo_ip_pb1", true, {"key": "demo_ip_pb1"}])
			var r2 = view.cui_call("prop_bool", ["Soft Shadows (checkbox mode)##demo_ip_pb2", false, {"key": "demo_ip_pb2", "checkbox": true}])
			var r3 = view.cui_call("prop_bool", ["Lock Transform (disabled)##demo_ip_pb3", true, {"key": "demo_ip_pb3", "disabled": true, "tooltip": "Cannot click while disabled"}])
			view.code("MSAA = " + str(r1["value"]) + " (changed=" + str(r1["changed"]) + ")\n" +
				"Soft Shadows = " + str(r2["value"]) + "\n" +
				"Lock Transform = " + str(r3["value"]) + "\n" +
				"get_ui_state(\"demo_ip_pb2:value\") = " + str(view.get_ui_state("demo_ip_pb2:value", false)))
		"prop_float":
			view.label("Float scrub property row: drag value or label horizontally, Shift for fine steps, click to type a number.")
			var a = view.cui_call("prop_float", ["Roughness##demo_ip_pf1", 0.42, {"key": "demo_ip_pf1", "min": 0.0, "max": 1.0, "step": 0.01, "format": "%.2f"}])
			var b = view.cui_call("prop_float", ["Exposure##demo_ip_pf2", 0.0, {"key": "demo_ip_pf2", "min": -5.0, "max": 5.0, "step": 0.1, "suffix": " EV"}])
			var c = view.cui_call("prop_float", ["Unbounded Offset##demo_ip_pf3", 12.5, {"key": "demo_ip_pf3", "tooltip": "No min/max set; value is unbounded"}])
			var d = view.cui_call("prop_float", ["Read-only Percentage##demo_ip_pf4", 66.6, {"key": "demo_ip_pf4", "min": 0.0, "max": 100.0, "suffix": "%", "disabled": true}])
			view.secondary("Roughness = " + ("%.2f" % float(a["value"])) + " · Exposure = " + ("%.1f" % float(b["value"])) +
				" EV · Offset = " + ("%.2f" % float(c["value"])) + " · Disabled value = " + ("%.1f" % float(d["value"])))
		"prop_int":
			view.label("Integer property row: automatic rounding and integer bound clamping.")
			var r1 = view.cui_call("prop_int", ["Render Samples##demo_ip_pi1", 32, {"key": "demo_ip_pi1", "min": 1, "max": 256, "step": 1}])
			var r2 = view.cui_call("prop_int", ["Max Health##demo_ip_pi2", 150, {"key": "demo_ip_pi2", "min": 0, "max": 999, "step": 5, "suffix": " HP"}])
			var r3 = view.cui_call("prop_int", ["Unbounded Count##demo_ip_pi3", -7, {"key": "demo_ip_pi3", "disabled": false}])
			view.code("Samples = %d (changed=%s)\nHealth = %d HP\nUnbounded int = %d" % [int(r1["value"]), str(r1["changed"]), int(r2["value"]), int(r3["value"])])
		"prop_enum":
			view.label("Enum dropdown property row (items length derived automatically from array):")
			var modes := ["Normal", "Overlay", "Multiply", "Screen", "Color Dodge"]
			var r1 = view.cui_call("prop_enum", ["Blend Mode##demo_ip_pe1", modes, 1, {"key": "demo_ip_pe1"}])
			var filters := ["Nearest", "Linear", "Anisotropic", "Cubic"]
			var r2 = view.cui_call("prop_enum", ["Texture Filter##demo_ip_pe2", PackedStringArray(filters), 1, {"key": "demo_ip_pe2", "placeholder": "Select filter mode"}])
			var r3 = view.cui_call("prop_enum", ["Disabled Enum##demo_ip_pe3", ["A", "B", "C"], 2, {"key": "demo_ip_pe3", "disabled": true}])
			view.code("Blend mode = [%d] %s (changed=%s)\nTexture filter = %s\nDisabled enum index = %d" % [
				int(r1["index"]), modes[int(r1["index"])], str(r1["changed"]), filters[int(r2["index"])], int(r3["index"])])
		"prop_color":
			view.label("Color property row: click the swatch button to open the color picker.")
			var c1 = view.cui_call("prop_color", ["Theme Accent##demo_ip_pc1", Color(0.45, 0.3, 0.95, 1.0), {"key": "demo_ip_pc1"}])
			var c2 = view.cui_call("prop_color", ["Warning Highlight##demo_ip_pc2", "#ff7a45", {"key": "demo_ip_pc2"}])
			var c3 = view.cui_call("prop_color", ["Disabled Color##demo_ip_pc3", [0.2, 0.8, 0.5, 1.0], {"key": "demo_ip_pc3", "disabled": true}])
			var col1: Color = c1["value"]
			var col2: Color = c2["value"]
			view.row_begin({"width": 540, "gap": 12, "align": "center"})
			view.badge("#" + col1.to_html(false).to_upper(), {"tone": "accent"})
			view.badge("#" + col2.to_html(false).to_upper(), {"tone": "warning"})
			view.secondary("changed: " + str(c1["changed"]) + " / " + str(c2["changed"]))
			view.row_end()
		"prop_text":
			view.label("Text property row: fixed-capacity tstate buffer, edit results returned in real time.")
			var t1 = view.cui_call("prop_text", ["Node Name##demo_ip_pt1", "PlayerCharacter", {"key": "demo_ip_pt1", "cap": 256, "placeholder": "Enter node name"}])
			var t2 = view.cui_call("prop_text", ["Custom Tag##demo_ip_pt2", "hero", {"key": "demo_ip_pt2", "suffix": "tag", "placeholder": "tag", "cap": 64}])
			var t3 = view.cui_call("prop_text", ["Read-only Path##demo_ip_pt3", "res://scenes/player.tscn", {"key": "demo_ip_pt3", "disabled": true}])
			view.code("name = \"" + str(t1["text"]) + "\" (changed=" + str(t1["changed"]) + ")\n" +
				"tag = \"" + str(t2["value"]) + "\"\npath = \"" + str(t3["text"]) + "\"")
		"prop_vec":
			view.label("Vector property row: X/Y/Z/W axis letters use theme accent colors.")
			var v3 = view.cui_call("prop_vec", ["World Position##demo_ip_pv3", [0.0, 1.25, -3.5], 3, {"key": "demo_ip_pv3", "step": 0.05, "min": -50.0, "max": 50.0}])
			var v2 = view.cui_call("prop_vec", ["UV Offset##demo_ip_pv2", [0.0, 0.0], 2, {"key": "demo_ip_pv2", "format": "%.2f"}])
			var v4 = view.cui_call("prop_vec", ["Clip Rect##demo_ip_pv4", [0.0, 0.0, 320.0, 180.0], 4, {"key": "demo_ip_pv4", "step": 1.0, "min": 0.0, "max": 1920.0}])
			var a: Array = v3["value"]
			var b: Array = v2["value"]
			var c: Array = v4["value"]
			view.code("Position = [%.2f, %.2f, %.2f] (components=%d)\nUV = [%.2f, %.2f]\nRect = [%.1f, %.1f, %.1f, %.1f]" % [
				float(a[0]), float(a[1]), float(a[2]), int(v3["components"]),
				float(b[0]), float(b[1]), float(c[0]), float(c[1]), float(c[2]), float(c[3])])
		"log_view":
			_ensure_seeded(view, LOG_MAIN, 48)
			view.row_begin({"width": 540, "gap": 8, "align": "center"})
			if view.button("Append Entry###demo_ip_lv_add", {"variant": "secondary"}):
				_append_serial += 1
				var lv = _append_serial % 5
				var now_s = float(Time.get_ticks_msec()) / 1000.0
				view.cui_call("log_append", [LOG_MAIN, lv, "Manual log entry #" + str(_append_serial) + " · click-time test (with literal %s)", {"now": now_s}])
			if view.button("Append 5 Entries###demo_ip_lv_add5", {"variant": "outline"}):
				for i in range(5):
					_append_serial += 1
					view.cui_call("log_append_text", [LOG_MAIN, _append_serial % 5, float(Time.get_ticks_msec()) / 1000.0, "Batch log #%d" % _append_serial, -1])
			if view.button("Clear Logs###demo_ip_lv_clr", {"variant": "danger"}):
				view.cui_call("log_clear", [LOG_MAIN])
			if view.button("Restore Sample Logs###demo_ip_lv_reset", {"variant": "ghost"}):
				view.cui_call("log_clear", [LOG_MAIN])
				_seed_lines(view, LOG_MAIN, 48)
			view.row_end()
			view.cui_call("log_view", ["demo_ip_logv_main", LOG_MAIN, {"width": 540, "height": 290, "timestamps": true}])
			var st = view.cui_call("log_init", [LOG_MAIN])
			view.muted("count=" + str(st["count"]) + " / line_cap=" + str(st["line_cap"]) +
				" · total(cumulative)=" + str(st["total"]) + " · level counts " + str(st["level_count"]))
		"log_append":
			var aid = "demo_ip_log_append"
			_ensure_seeded(view, aid, 12)
			view.label("Click the buttons below to append plain text by level; %s in messages is never formatted:")
			view.row_begin({"width": 540, "gap": 6, "wrap": true})
			var levels := ["trace", "debug", "info", "warn", "error"]
			for i in range(5):
				if view.button("+" + levels[i].to_upper() + "###demo_ip_la_btn_" + str(i), {"variant": "secondary", "size": "sm"}):
					_append_serial += 1
					var now_s = float(Time.get_ticks_msec()) / 1000.0
					view.cui_call("log_append", [aid, levels[i], "Level " + levels[i] + " test message #" + str(_append_serial) + " · 100% done", {"now": now_s}])
			if view.button("log_appendv Alias###demo_ip_lav_btn", {"variant": "outline", "size": "sm"}):
				view.cui_call("log_appendv", [aid, "info", "From log_appendv: %d and %s output literally"])
			view.row_end()
			view.cui_call("log_view", ["demo_ip_logv_append", aid, {"width": 540, "height": 220, "timestamps": true}])
			var last_idx = int(view.cui_call("log_init", [aid])["count"]) - 1
			if last_idx >= 0:
				var line = view.cui_call("log_get", [aid, last_idx])
				view.secondary("Latest line level=" + str(line["level_name"]) + " content: " + str(line["text"]))
		"log_append_text":
			var tid = "demo_ip_log_atext"
			_ensure_seeded(view, tid, 10)
			var t_r = view.cui_call("prop_float", ["Custom Timestamp (s)", 65.5, {"key": "demo_ip_lat_t", "min": 0.0, "max": 3600.0, "step": 0.25, "format": "%.2f"}])
			var m_r = view.cui_call("prop_text", ["Message Text", "Custom timestamp message from log_append_text", {"key": "demo_ip_lat_msg", "cap": 256}])
			var l_r = view.cui_call("prop_int", ["Byte Length len (-1=full)", -1, {"key": "demo_ip_lat_len", "min": -1, "max": 128, "step": 1}])
			view.row_begin({"width": 540, "gap": 8, "align": "center"})
			if view.button("Append with time###demo_ip_lat_btn", {"variant": "primary"}):
				var r = view.cui_call("log_append_text", [tid, "info", float(t_r["value"]), str(m_r["text"]), int(l_r["value"])])
				_append_serial = int(r["count"])
			var ts = float(t_r["value"])
			var hh = int(ts / 3600.0) % 24
			var mm = int(ts / 60.0) % 60
			var ss = ts - float(int(ts / 60.0)) * 60.0
			view.muted("time=%.2fs -> %02d:%02d:%05.2f time format" % [ts, hh, mm, ss])
			view.row_end()
			view.cui_call("log_view", ["demo_ip_logv_atext", tid, {"width": 540, "height": 210, "timestamps": true, "no_toolbar": true}])
			view.muted("timestamps=true and no_toolbar=true are enabled; compare the HH:MM:SS.mmm display above for the specified seconds.")
		"log_get":
			var gid = "demo_ip_log_get"
			_ensure_seeded(view, gid, 18)
			view.row_begin({"width": 540, "gap": 10, "align": "center"})
			if view.button("Append 3 More###demo_ip_lg_add", {"variant": "secondary"}):
				for i in range(3):
					_append_serial += 1
					view.cui_call("log_append", [gid, _append_serial % 5, "log_get demo append #%d" % _append_serial, {"now": float(Time.get_ticks_msec()) / 1000.0}])
			view.row_end()
			var i_r = view.cui_call("prop_int", ["Row Index i (0=oldest)", 0, {"key": "demo_ip_lg_idx", "min": -1, "max": 30, "step": 1}])
			var item = view.cui_call("log_get", [gid, int(i_r["value"])])
			if item == null:
				view.badge("Out of bounds: log_get returned null (NULL on C side)", {"tone": "danger"})
			else:
				view.code("index=%d  seq=%d  level=%s(%d)  time=%.3f  len=%d\ntext: %s\ncount=%d  total=%d" % [
					int(item["index"]), int(item["seq"]), str(item["level_name"]), int(item["level"]), float(item["time"]), int(item["len"]), str(item["text"]), int(item["count"]), int(item["total"])])
			var st = view.cui_call("log_init", [gid])
			var dump := "All lines currently in buffer (i = 0 .. count-1):\n"
			for i in range(mini(int(st["count"]), 24)):
				var ln = view.cui_call("log_get", [gid, i])
				dump += "%02d [%-5s] %s\n" % [i, str(ln["level_name"]).to_upper(), str(ln["text"])]
			view.code(dump)
		"log_clear":
			var cid = "demo_ip_log_clear"
			_ensure_seeded(view, cid, 20)
			view.row_begin({"width": 540, "gap": 10, "align": "center"})
			if view.button("Append 5 Log Entries###demo_ip_lc_add", {"variant": "secondary"}):
				for i in range(5):
					_append_serial += 1
					view.cui_call("log_append", [cid, _append_serial % 5, "New entry before clear #%d" % _append_serial, {"now": float(Time.get_ticks_msec()) / 1000.0}])
			if view.button("Clear with cui_log_clear###demo_ip_lc_clr", {"variant": "danger"}):
				view.cui_call("log_clear", [cid])
			view.row_end()
			var st = view.cui_call("log_init", [cid])
			view.badge("count = " + str(st["count"]), {"tone": "accent"})
			view.badge("total (historical cumulative, not reset) = " + str(st["total"]), {"tone": "neutral"})
			view.cui_call("log_view", ["demo_ip_logv_clear", cid, {"width": 540, "height": 220, "timestamps": true}])
	view.column_end()
