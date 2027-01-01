extends RefCounted

# Form controls domain: all 45 C APIs are registered under canonical short names, with 42 standalone component pages (sub-interfaces merged into their parent page).
# Persistent state is stored by C++ handlers under id/label plus suffix keys in Impl bool/float/int/text/ext_structs.
# Passing initial values again each frame does not reset modified state; clear it with view.clear_state(full_key) or view.reset_states().

var _confirm_count := 0
var _copy_count := 0
var _hold_count := 0
var _roll_value := 64210
var _split_ret := -1
var _status_demo := 0
var _status_ms := 0

func category_name() -> String:
	return "Form controls"

func items() -> Array:
	return [
		{"id": "aspect_picker", "cat": "Form controls", "title": "Aspect ratio picker", "method": "aspect_picker", "brief": "Aspect ratios and custom ratios", "methods": ["aspect_picker"]},
		{"id": "avatar_upload", "cat": "Form controls", "title": "Avatar upload", "method": "avatar_upload", "brief": "Circular avatar updated by dropping an image", "methods": ["avatar_upload"]},
		{"id": "button_group", "cat": "Form controls", "title": "Button group", "method": "button_group_begin", "brief": "Joined buttons sharing corners and dividers", "methods": ["button_group_begin", "button_group_end"]},
		{"id": "chip", "cat": "Form controls", "title": "Chip", "method": "chip", "brief": "Toggleable rounded filter tag", "methods": ["chip"]},
		{"id": "color_picker", "cat": "Form controls", "title": "Color picker", "method": "color_picker", "brief": "Popup HSV color palette and swatches", "methods": ["color_picker"]},
		{"id": "confirm_button", "cat": "Form controls", "title": "Confirm button", "method": "confirm_button", "brief": "Destructive action with click-to-confirm", "methods": ["confirm_button"]},
		{"id": "copy_button", "cat": "Form controls", "title": "Copy button", "method": "copy_button", "brief": "Copies text and briefly shows a checkmark", "methods": ["copy_button"]},
		{"id": "fader", "cat": "Form controls", "title": "Fader", "method": "fader", "brief": "Mixer fader with ticks and level meter", "methods": ["fader"]},
		{"id": "gradient_slider", "cat": "Form controls", "title": "Gradient slider", "method": "gradient_slider", "brief": "Hue, temperature, opacity, and custom stops", "methods": ["gradient_slider"]},
		{"id": "histogram_slider", "cat": "Form controls", "title": "Histogram slider", "method": "histogram_slider", "brief": "Range slider paired with a distribution histogram", "methods": ["histogram_slider"]},
		{"id": "hold_button", "cat": "Form controls", "title": "Hold button", "method": "hold_button", "brief": "Triggers only after being held for a duration", "methods": ["hold_button"]},
		{"id": "inline_edit", "cat": "Form controls", "title": "Inline edit", "method": "inline_edit", "brief": "Click text to turn it into an input field", "methods": ["inline_edit"]},
		{"id": "knob", "cat": "Form controls", "title": "Knob", "method": "knob", "brief": "Rotary value control with logarithmic scale support", "methods": ["knob"]},
		{"id": "money_input", "cat": "Form controls", "title": "Money input", "method": "money_input", "brief": "Currency amount editing with thousands separators", "methods": ["money_input"]},
		{"id": "multi_select", "cat": "Form controls", "title": "Multi-select", "method": "multi_select", "brief": "Multi-select dropdown with chips and search", "methods": ["multi_select"]},
		{"id": "number", "cat": "Form controls", "title": "Number input", "method": "number", "brief": "Bounded numeric field with step buttons", "methods": ["number"]},
		{"id": "number_roll", "cat": "Form controls", "title": "Number roll", "method": "number_roll", "brief": "Animated digit rolling for changing numbers", "methods": ["number_roll"]},
		{"id": "option_action", "cat": "Form controls", "title": "Option with action", "method": "option_action", "brief": "Segmented options paired with a tool button", "methods": ["option_action"]},
		{"id": "otp_input", "cat": "Form controls", "title": "OTP input", "method": "otp_input", "brief": "Multi-cell one-time password input", "methods": ["otp_input"]},
		{"id": "palette_strip", "cat": "Form controls", "title": "Palette strip", "method": "palette_strip", "brief": "Lockable color swatches with random shuffle", "methods": ["palette_strip"]},
		{"id": "password_strength", "cat": "Form controls", "title": "Password strength", "method": "password_strength", "brief": "Four-segment password strength meter", "methods": ["password_strength"]},
		{"id": "radio_cards", "cat": "Form controls", "title": "Radio cards", "method": "radio_cards", "brief": "Selectable card grid with badges and descriptions", "methods": ["radio_cards"]},
		{"id": "radio", "cat": "Form controls", "title": "Radio button", "method": "radio", "brief": "Single radio option compared against an option value", "methods": ["radio"]},
		{"id": "radio_group", "cat": "Form controls", "title": "Radio group", "method": "radio_group", "brief": "Vertically stacked exclusive radio options", "methods": ["radio_group"]},
		{"id": "range_slider", "cat": "Form controls", "title": "Range slider", "method": "range_slider", "brief": "Two non-crossing thumbs for lower and upper bounds", "methods": ["range_slider"]},
		{"id": "rating", "cat": "Form controls", "title": "Rating", "method": "rating", "brief": "Click to rate stars; click the same star to clear", "methods": ["rating"]},
		{"id": "ratio_slider", "cat": "Form controls", "title": "Ratio slider", "method": "ratio_slider", "brief": "Percentage split between two parts", "methods": ["ratio_slider"]},
		{"id": "reactions", "cat": "Form controls", "title": "Reactions", "method": "reactions", "brief": "Toggleable reaction pills with counts", "methods": ["reactions"]},
		{"id": "ruler_slider", "cat": "Form controls", "title": "Ruler slider", "method": "ruler_slider", "brief": "Draggable ruler track with wheel fine-tuning", "methods": ["ruler_slider"]},
		{"id": "scrub", "cat": "Form controls", "title": "Scrub input", "method": "scrub", "brief": "Drag horizontally or click to type a value", "methods": ["scrub"]},
		{"id": "seed_field", "cat": "Form controls", "title": "Seed field", "method": "seed_field", "brief": "Rolling random seed with a lock toggle", "methods": ["seed_field"]},
		{"id": "segmented", "cat": "Form controls", "title": "Segmented control", "method": "segmented", "brief": "Single-choice segments with sliding highlight", "methods": ["segmented"]},
		{"id": "shortcut_recorder", "cat": "Form controls", "title": "Shortcut recorder", "method": "shortcut_recorder", "brief": "Key combo recording and shortcut query helpers", "methods": ["shortcut_recorder", "shortcut", "shortcut_label"]},
		{"id": "speed_dial", "cat": "Form controls", "title": "Speed dial", "method": "speed_dial", "brief": "Floating button that expands circular actions", "methods": ["speed_dial"]},
		{"id": "split_button", "cat": "Form controls", "title": "Split button", "method": "split_button", "brief": "Primary action combined with a dropdown menu", "methods": ["split_button"]},
		{"id": "status_button", "cat": "Form controls", "title": "Status button", "method": "status_button", "brief": "Cycles through idle, busy, success, and error states", "methods": ["status_button"]},
		{"id": "step_slider", "cat": "Form controls", "title": "Step slider", "method": "step_slider", "brief": "Discrete integer steps with named labels", "methods": ["step_slider"]},
		{"id": "tag_input", "cat": "Form controls", "title": "Tag input", "method": "tag_input", "brief": "Commit tag chips with comma or Enter", "methods": ["tag_input"]},
		{"id": "time_dial", "cat": "Form controls", "title": "Time dial", "method": "time_dial", "brief": "Drag hour and minute hands to pick a time", "methods": ["time_dial"]},
		{"id": "time_picker", "cat": "Form controls", "title": "Time picker", "method": "time_picker", "brief": "Dropdown scroll columns for hour and minute", "methods": ["time_picker"]},
		{"id": "toggle_group", "cat": "Form controls", "title": "Toggle group", "method": "toggle_group", "brief": "Multi-select or exclusive toggle button set", "methods": ["toggle_group"]},
		{"id": "wheel_picker", "cat": "Form controls", "title": "Wheel picker", "method": "wheel_picker", "brief": "3D drum-wheel list selection", "methods": ["wheel_picker"]},
	]

func docs() -> Dictionary:
	return {
		"aspect_picker": {
			"intro": "The aspect ratio picker shows small boxes and names for several aspect ratios inside a well frame, with pixel dimensions on the right scaled from the short side given by base. Click or use the Left and Right arrow keys to select an item. When custom is enabled, a dashed custom item appears at the end. Passing a custom ratios array in opts replaces the 6 built-in presets.",
			"code": 'var r = cui_call("aspect_picker", ["Aspect ratio", 3, {"custom": true, "custom_label": "Custom", "base": 1080}])\nprint(r["index"], r["changed"])',
			"opts": [
				["args[0] (label)", "Well frame title, also used as the source of the internal component id"],
				["args[1] (index)", "Initial selected index (int); maintained by internal persistent state after first creation"],
				["opts.ratios", "Optional ratio array of {w, h, label} dictionaries or [w, h] arrays (up to 32 entries); uses the 6 built-in presets when omitted"],
				["opts.custom / custom_label", "When custom is true, appends a custom item after a trailing divider (index equal to the ratio count means it is selected)"],
				["opts.base", "Short-side pixel count used to scale pixel dimensions; defaults to 1080. A negative value hides the size text on the right."],
				["opts.value / plain", "value sets custom display text on the right; plain set to true removes the outer well frame"],
				["State key", "<label>:index (istate, readable with view.get_ui_state)"],
				["Return value", "Dictionary: {index: int, changed: bool}; index is automatically clamped to the valid range"],
			],
		},
		"avatar_upload": {
			"intro": "Avatar upload is a circular drop target for an avatar. It shows the initials of the name when no image is set, a translucent overlay and camera icon on hover, and a small pencil badge at the bottom-right corner. Dropping a png/jpg/jpeg/bmp/gif/tga image file loads it with cui_image_load and replaces the old texture (which is destroyed automatically). Clicking it directly returns -1 so the app can open a file dialog. The extension holds the texture handle across frames and cleans it up before the view is destroyed.",
			"code": 'var r = cui_call("avatar_upload", ["user_avatar", "Lin Xiao", 0, 96])\nif r["clicked"]:\n    view.open_file_dialog({"filter": "png;jpg"})\nelif r["changed"]:\n    print("New avatar texture: ", r["image"])',
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (name)", "Display name (initials are shown when no image is set, and used as the accessibility name)"],
				["args[2] (image)", "Initial cui_texture handle integer, usually 0; lifecycle is managed by CUI/extension once taken over"],
				["args[3] (size)", "Avatar diameter in points; values <=0 fall back to the default 88"],
				["Return value", "Dictionary: {result, changed, clicked, image}; result=1 means an image was dropped, -1 means click-to-browse, 0 means no event"],
			],
		},
		"button_group": {
			"intro": "button_group_begin / button_group_end merge a group of regular buttons placed between them (such as view.button or button_ex) into one seamless tool group with shared outer corners, a thin border, and automatic vertical dividers between child buttons. Child buttons need at least 8px side padding; when space is tight they shrink to 8px before eliding text. begin returns true and pushes onto the auto-close stack; any group not manually ended is closed automatically at the end of the frame.",
			"code": 'view.cui_call("button_group_begin", [])\nview.button("Day", {"variant": "secondary"})\nview.button("Week", {"variant": "secondary"})\nview.button("Month", {"variant": "secondary"})\nview.cui_call("button_group_end", [])',
			"opts": [
				["button_group_begin arguments", "No positional arguments and no opts; returns bool (true when opened successfully)"],
				["Child buttons", "Call regular button methods (such as view.button(text, {variant: \"secondary\"})) between the two calls; keeping variants consistent is recommended"],
				["button_group_end", "No arguments; pops and closes the most recent button_group. Returns bool indicating whether pairing succeeded."],
				["Lifecycle", "Manual end calls pop_scope; a missing end is closed in LIFO order by close_ext_scopes at frame end"],
			],
		},
		"chip": {
			"intro": "chip is a filter pill with a 15px corner radius. Clicking flips its boolean between selected and unselected; when selected, the background changes to a light accent tint and a checkmark icon appears. It suits tag filtering, feature toggles, interest selection, and similar lightweight cases. A plain click also returns changed without a selected pointer (this wrapper always binds persistent boolean state). Use the ## suffix in label to distinguish instances with the same visible text.",
			"code": 'var r = cui_call("chip", ["Featured picks##chip1", true, {"icon": "star"}])\nprint(r["selected"], r["changed"])',
			"opts": [
				["args[0] (label)", "Pill label text; supports a hidden ## suffix to distinguish internal ids"],
				["args[1] (selected)", "Initial selected boolean; only applies when the persistent state is first created"],
				["opts.icon", "Icon name shown when unselected (such as star, tag, check); a checkmark is always shown when selected"],
				["opts.disabled", "When true, disables clicking and lowers opacity"],
				["State key", "Full label string plus \":selected\" (bstate, including the literal ## suffix)"],
				["Return value", "Dictionary: {changed: bool, value: bool, selected: bool}"],
			],
		},
		"color_picker": {
			"intro": "The color picker draws a trigger box with a 24px-radius swatch and #RRGGBB hex text. Clicking opens a popup with a saturation/value panel, hue bar, 8 preset swatches, and a hex input field. It supports keeping alpha while preserving transparency edits, syncing external color changes (by comparing RGB changes), and returning focus on Esc. Colors are passed in and returned as Godot Color objects.",
			"code": 'var r = cui_call("color_picker", ["theme_color", Color(0.47, 0.28, 1.0, 1.0)])\nif r["changed"]:\n    print("New color: ", r["value"].to_html())',
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (value)", "Initial Godot Color (color tokens or #rrggbb strings are also accepted); stored internally and persisted afterwards"],
				["Persistent storage", "Stored in ext_structs under <id>:color with a stable address across frames"],
				["Return value", "Dictionary: {changed: bool, value: Color, color: Color} (value and color are identical)"],
			],
		},
		"confirm_button": {
			"intro": "The first click on a confirm button does not run the action; instead it smoothly morphs into a red danger-state confirmation label with a countdown progress bar along the bottom. Only a second click returns true. A timeout (3 seconds by default), clicking outside the button, or pressing Esc automatically cancels the pending state while keyboard focus stays on the button.",
			"code": 'var ok = cui_call("confirm_button", ["Delete account", {"confirm_label": "Confirm permanent deletion", "icon": "trash", "variant": "outline", "timeout": 3.0}])\nif ok:\n    print("Performing deletion")',
			"opts": [
				["args[0] (label)", "Resting button text (also determines the internal id; supports ## suffixes)"],
				["opts.confirm_label", "Pending confirmation text; defaults to \"Click to confirm\""],
				["opts.icon", "Leading icon name in the resting state; the confirmation state always uses a warning triangle icon"],
				["opts.variant / size", "Resting button variant (default secondary) and size (\"sm\"/\"md\"/\"lg\")"],
				["opts.timeout", "Seconds before confirmation auto-cancels; values <=0 fall back to the default of 3 seconds"],
				["Return value", "bool: returns true only when clicked a second time while in the pending confirmation state"],
			],
		},
		"copy_button": {
			"intro": "The copy button is a compact icon button: clicking writes text to the system clipboard via the platform clipboard API and switches the icon to a green checkmark with a Copied tooltip for 1.6 seconds. The component id deliberately stays the same before and after the icon swap so keyboard focus is not lost. Clicking again during confirmation restarts the timer and copies again.",
			"code": 'var clicked = cui_call("copy_button", ["copy_token_btn", "sk-live-9f8e7d6c"])\nif clicked:\n    print("Copied to clipboard")',
			"opts": [
				["args[0] (id)", "Unique button id"],
				["args[1] (text)", "String copied to the system clipboard on click"],
				["Return value", "bool: true on frames when clicked (the text has also been written to the clipboard)"],
			],
		},
		"fader": {
			"intro": "fader is a professional audio-mixer style fader, vertical and increasing upward by default, or horizontal when horizontal: true. It supports custom tick marks and labels, an adjacent linear peak meter (mapped over a dB range), double-click to reset, and Shift-drag for fine adjustment. The mouse wheel also adjusts the value on hover, making it suitable for mixers, equalizers, and lighting consoles.",
			"code": 'var r = cui_call("fader", ["master_db", -6.0, -60.0, 6.0, {"label": "Master out", "unit": "dB", "length": 160, "ticks": [-60, -30, -12, -6, 0, 6]}])\nprint(r["value"])',
			"opts": [
				["args[0..3]", "In order: id string, initial value float, min, max (CUI uses min+1 when min>=max)"],
				["opts.label / format / unit", "Fader label (defaults to id), value format (default \"%.1f\"), and unit suffix (such as dB)"],
				["opts.length / horizontal", "Track length in points (default 160) and whether the fader is horizontal"],
				["opts.step / reset", "Keyboard/wheel step (0 for continuous) and double-click reset value (default 0, clamped to range)"],
				["opts.ticks / tick_count", "Passing a numeric array as ticks automatically sets tick_count (up to 32); ticks and labels are drawn alongside"],
				["opts.meter / meter_channels", "A linear peak array (0..1) draws an adjacent meter; channel count is min(array size, meter_channels), capped at 8"],
				["opts.hide_value / disabled", "Hide the numeric readout / disable interaction"],
				["State key and return value", "State key <id>:value; returns {changed: bool, value: float}"],
			],
		},
		"gradient_slider": {
			"intro": "A gradient slider drags a thumb along a colored gradient track to pick a value. Three built-in tracks are available: hue (color wheel, 0..360 degrees), temperature (cool blue to warm amber), and opacity (checkerboard backdrop blended with the color given by color). Fully custom gradient stops can also be supplied via stops, along with a color swatch preview or a right-side tool button.",
			"code": 'var r = cui_call("gradient_slider", ["Hue", 210.0, 0.0, 360.0, {"swatch": true, "tool": "settings", "tool_tooltip": "Swatch settings"}])\nif r["changed"]:\n    print(r["value"], r["color"])\nif r["action"]:\n    print("Tool button clicked")',
			"opts": [
				["args[0..3]", "label (title and internal id prefix), initial value, min, max"],
				["opts.track", "Built-in tracks: \"hue\" (default) / \"temperature\" / \"opacity\", or integers 0/1/2"],
				["opts.stops", "Custom stops array: [{pos: 0..1, color: Color or \"#hex\"}, ...]; overrides track when non-empty"],
				["opts.color / swatch", "Base color for the opacity track (token/#hex/Color supported); swatch set to true shows the current color dot after the track"],
				["opts.tool / tool_tooltip / tool_on", "Icon name, tooltip, and pressed highlight state of the right-side tool button; clicking sets the action bit"],
				["opts.format / value / step", "printf format string for the value, fixed display text on the right, and keyboard step"],
				["opts.plain / disabled", "Remove well frame / disable interaction"],
				["Return value", "Dictionary: {flags, changed, action, value: float, color: Color (color under the thumb)}; CUI_WELL_CHANGED=1, CUI_WELL_ACTION=2"],
			],
		},
		"histogram_slider": {
			"intro": "The histogram slider draws a set of distribution bin counts as small vertical bars above a fitted dual-thumb range track, highlighting the selected lo..hi bin range in the accent color. It suits level/exposure distribution filtering in image editing, price distribution filtering, and threshold selection in data analysis.",
			"code": 'var r = cui_call("histogram_slider", ["Brightness distribution", [2, 5, 9, 14, 18, 22, 19, 15, 10, 6, 3], 20.0, 70.0, 0.0, 100.0, {"height": 64}])\nprint(r["lo"], r["hi"])',
			"opts": [
				["args[0] (label)", "Title text above the control, also used as the internal id and state key prefix"],
				["args[1] (bins)", "Histogram value array (Array or PackedFloat32Array); bin_count is derived automatically"],
				["args[2..5]", "Four floats: initial lo, initial hi, min, max"],
				["opts.height / format", "Bar height in points (default 56) and printf format for the range readout (default \"%.0f\")"],
				["State key", "<label>:lo and <label>:hi (fstate)"],
				["Return value", "Dictionary: {changed: bool, lo: float, hi: float, value: [lo, hi]}"],
			],
		},
		"hold_button": {
			"intro": "A hold button fires true once only after the user holds the left mouse button (or Space/Enter while focused) continuously for duration seconds. An internal fill layer sweeps left to right with hold progress. Releasing early springs progress back, and after firing the user must release before it can fire again, effectively preventing accidental destructive actions.",
			"code": 'var fired = cui_call("hold_button", ["Hold to clear cache", {"duration": 1.5, "icon": "trash", "variant": "danger"}])\nif fired:\n    print("Confirmed by long press")',
			"opts": [
				["args[0] (label)", "Button text (also the internal id; supports ## suffixes)"],
				["opts.duration", "Seconds the button must be held; default 1.2, and values <=0 use 1.2"],
				["opts.icon", "Leading icon name"],
				["opts.variant", "Button variant: defaults to \"danger\"; \"primary\"/\"secondary\"/\"outline\" and others are accepted"],
				["Return value", "bool: returns true only on the frame progress first reaches 1"],
			],
		},
		"inline_edit": {
			"intro": "Inline edit normally renders as body-font text with a pencil icon on hover. Clicking (or pressing Enter when focused) turns it into an input box in place with the text selected. Pressing Enter or losing focus commits and returns CUI_CHANGED(1) if the content differs from before editing; Esc cancels and restores the backed-up text. The buffer is held persistently in tstate.",
			"code": 'var r = cui_call("inline_edit", ["doc_title", "Untitled document", {"placeholder": "Enter title", "font": "medium", "size": 16, "width": 320}])\nif r["changed"]:\n    print("New title: ", r["text"])',
			"opts": [
				["args[0] (id)", "Unique component id, also the tstate text key (read text back with view.get_ui_state(id))"],
				["args[1] (initial_text)", "Initial text when the buffer is first created; opts.text takes precedence"],
				["opts.cap / opts.text", "cap sets buffer byte capacity (default 4096, max 4MB); text sets the initial text"],
				["opts.font / size", "Font role (\"body\"/\"medium\"/\"display\"/\"mono\", default medium) and point size"],
				["opts.placeholder / width", "Placeholder for empty text and field width (cui_size)"],
				["Return value", "Dictionary: {changed: bool, text: String, value: String, result: int}; result is the C return value (0 or CUI_CHANGED=1)"],
			],
		},
		"knob": {
			"intro": "The knob is a circular rotary control: drag up to increase clockwise and down to decrease (hold Shift for fine adjustment). It also supports the mouse wheel, arrow keys, and double-click reset. With bipolar enabled, the arc grows outward from the midpoint; with log_scale enabled (requires min>0), values map logarithmically for frequency or time.",
			"code": 'var r = cui_call("knob", ["cutoff_hz", 1200.0, 20.0, 20000.0, {"label": "Cutoff frequency", "unit": "Hz", "size": 64, "log_scale": true, "format": "%.0f"}])\nprint(r["value"])',
			"opts": [
				["args[0..3]", "id, initial value, min, max (uses min+1 when max<=min)"],
				["opts.label / format / unit", "Label below (defaults to id), printf format (default \"%.0f\"), and unit suffix"],
				["opts.size / color", "Knob diameter in points (default 48) and value arc color (token/Color/#hex supported)"],
				["opts.step / reset", "Step size (0 for continuous; keys step 1% of the range by default) and double-click reset value"],
				["opts.bipolar / log_scale", "Bipolar midpoint arc / logarithmic value mapping (active when min>0)"],
				["opts.hide_value / disabled", "Hide value text / disable"],
				["State key and return value", "State key <id>:value; returns {changed: bool, value: float}"],
			],
		},
		"money_input": {
			"intro": "The money input shows an amount with thousands separators and fixed decimals on blur (such as 12,800.50), and switches to a plain numeric draft on focus for easy keyboard editing. Illegal characters are filtered live and decimal places are limited by decimals; only complete values that fit the internal buffer after formatting are written back.",
			"code": 'var r = cui_call("money_input", ["order_amount", 12800.5, {"label": "Order amount", "symbol": "¥", "code": "CNY", "decimals": 2, "width": 260}])\nprint(r["value"])',
			"opts": [
				["args[0..1]", "id string and initial amount double (GDScript float)"],
				["opts.label / hint", "Field label above and helper text below"],
				["opts.symbol / code", "Leading currency symbol (default \"$\") and trailing currency code (such as \"USD\"/\"CNY\")"],
				["opts.decimals", "Decimal places (default 2; negative values are treated as 0; clamped to 0..18 by this wrapper)"],
				["opts.width", "Field width (cui_size)"],
				["Persistent storage and return value", "Stored in ext_structs under <id>:double; returns {changed: bool, value: float(double)}"],
			],
		},
		"multi_select": {
			"intro": "The multi-select dropdown shows chips for selected options in place of the input field (collapsing into a +N badge beyond max_chips), and clicking opens a popup list with checkboxes. With searchable enabled, an instant filter box appears at the top of the list; the list header provides Select all/Clear actions, and each chip has an x button to remove it individually. The boolean selection array is persisted across frames by the extension.",
			"code": 'var r = cui_call("multi_select", ["team_members", ["Design", "Engineering", "QA", "Operations"], [true, false, true, false], {"label": "Team", "searchable": true, "icons": ["star", "settings", "check", "user"]}])\nprint(r["indices"], r["selected"])',
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (items)", "Option string array (Array or PackedStringArray); count is derived automatically"],
				["args[2] (selected)", "Initial boolean array (recommended length matches items; missing entries are padded with false)"],
				["opts.label / placeholder / width", "Field label, placeholder text for an empty selection, and width"],
				["opts.icons", "Icon name array corresponding to items; missing entries are padded with empty strings"],
				["opts.searchable / max_chips", "Whether to enable the popup search box; maximum number of chips shown directly in the field (default 3)"],
				["Persistent key and return value", "BoolArray stored in ext_structs under <id>:selected; returns {changed, selected: Array[bool], indices: Array[int], value: Array[bool]}"],
			],
		},
		"number": {
			"intro": "The bounded number input embeds - / + step buttons on its right, and Up/Down arrow keys also step the value (10x faster with Shift). Only complete, finite numeric drafts are written to the double value; invalid input rolls back to the formatted accepted value on Enter or blur, and values are always clamped to min..max.",
			"code": 'var r = cui_call("number", ["batch_size", 32.0, 1.0, 512.0, {"label": "Batch size", "step": 8.0, "decimals": 0, "suffix": " items", "width": 220}])\nprint(r["value"])',
			"opts": [
				["args[0..3]", "id, initial double value, min double, max double (wrapper swaps them automatically when min>max)"],
				["opts.label / width", "Label above and width (cui_size, default about 160 points)"],
				["opts.step", "Step size double (default 1)"],
				["opts.decimals", "Decimal places for display and blur formatting (default 0; clamped to 0..18 by this wrapper)"],
				["opts.suffix / disabled", "Muted unit text after the number / disable the entire control group"],
				["Persistent storage and return value", "Stored in ext_structs under <id>:double; returns {changed: bool, value: float(double)}"],
			],
		},
		"number_roll": {
			"intro": "Number roll displays an already formatted number string (such as \"$64,210\"). When the value changes, only the digit slots that change roll: increasing values roll up and decreasing values roll down, staggered from left to right by about 35ms. Non-digit prefixes and suffixes (currency symbols, units) stay fixed, and tabular digits keep the width stable.",
			"code": 'var n = 64210\n# When the business value changes, pass the new formatted string on the next frame to trigger rolling\ncui_call("number_roll", ["revenue_figure", "$" + str(n), {"font": "display", "size": 32, "color": "accent"}])',
			"opts": [
				["args[0] (id)", "Unique component id, used to track the previous text"],
				["args[1] (text)", "Formatted display text (such as \"$64,210\" or \"1.2k\")"],
				["opts.font / size", "Font role (default body; display/mono with tabular figures recommended) and point size"],
				["opts.color / width / nowrap", "Text color (token/Color/#hex), width (cui_size), and single-line nowrap toggle"],
				["Return value", "bool (true when the call executes successfully); display-only component with no selection state"],
			],
		},
		"option_action": {
			"intro": "option_action wraps a row of small segmented options (segmented) in a standard well frame and attaches a tool action icon button on the right. Selecting a segment returns CUI_WELL_CHANGED(1), and clicking the right tool button returns CUI_WELL_ACTION(2); both flags can be set at once. Suitable for export format plus export button, crop ratio plus apply, view mode plus configure, and similar combinations.",
			"code": 'var r = cui_call("option_action", ["Export format", ["PNG", "JPEG", "WebP"], 0, "download", {"tooltip": "Export now", "value": "Lossy compression"}])\nif r["action"]:\n    print("Export current index: ", r["index"])',
			"opts": [
				["args[0] (label)", "Well frame title (also used as internal id prefix and state key prefix)"],
				["args[1] (items)", "Segmented option string array; count is derived automatically"],
				["args[2] (index)", "Initial selected segment index (int)"],
				["args[3] (icon)", "Right-side tool button icon name (such as \"download\"); pass null to hide the tool button"],
				["opts.tooltip / action_on / action_disabled", "Tool button hover tooltip, pressed highlight state, and disabled state"],
				["opts.value / plain", "Muted text to the right of the title and plain mode that removes the outer frame"],
				["State key and return value", "State key <label>:index; returns {flags, changed, action, index, value(=index)}; changed/action correspond to flag bits 1 and 2"],
			],
		},
		"otp_input": {
			"intro": "OTP input spreads code across length large cells (a short grouping dash is drawn in the middle when length>=6) and supports alphanumeric entry, Backspace deletion, and Ctrl+V paste with automatic filtering of non-alphanumeric characters. It returns true on the frame all cells become filled, including pasting to replace one complete code with another. The internal buffer is fixed at 16 bytes; length supports 1..12 (4 or 6 recommended).",
			"code": 'var r = cui_call("otp_input", ["login_otp", "4281", 6])\nif r["complete"]:\n    print("Verification code filled: ", r["text"])',
			"opts": [
				["args[0] (id)", "Unique component id; the tstate buffer key is id + \":otp\" (to avoid colliding with other text components)"],
				["args[1] (initial_code)", "Initial verification code string on first creation (may be shorter than length)"],
				["args[2] (length)", "Number of cells, 1..12 (default 6; CUI also clamps to 1..12)"],
				["Interaction details", "Clicking anywhere focuses the whole group and fills left to right; Escape releases focus; left-to-right order is kept in RTL layouts"],
				["Return value", "Dictionary: {changed: bool(=fill-complete event returned by C), complete: bool(character count == length), text: String, value: String}"],
			],
		},
		"palette_strip": {
			"intro": "The palette strip renders a set of colors as equal-width bands. The hovered or keyboard-focused swatch smoothly widens to show its HEX value, and clicking toggles the lock icon in its top-right corner. The shuffle button on the right only re-randomizes unlocked swatches (advancing a deterministic xorshift32 seed), so the same seed sequence reproduces the same palettes.",
			"code": 'var r = cui_call("palette_strip", ["Brand palette", ["#7747ff", "#0562ef", "#00864b", "#f3ad20", "#d23286"], [false, true, false, false, false], {"seed": 42, "height": 36}])\nprint(r["colors"], r["locked"])',
			"opts": [
				["args[0] (label)", "Well frame title (also the prefix of the persistent palette state key)"],
				["args[1] (colors)", "Initial color array (Color, token, or \"#rrggbb\" string); at most the first 16 are used as swatches"],
				["args[2] (locked)", "Initial lock boolean array (missing entries are filled with false)"],
				["opts.seed", "Initial random seed integer (default 20270101); the internal seed advances automatically after shuffling"],
				["opts.value / no_shuffle / height / plain", "Hint text on the right, hide the shuffle button, strip height (default 32), and frameless mode"],
				["Return value", "Dictionary: {flags, changed, action, colors: Array[Color], locked: Array[bool], value(=colors)}; shuffling sets both changed and action"],
			],
		},
		"password_strength": {
			"intro": "The password strength bar takes a password string and computes a 0..4 score from length (8 and 12 characters) and character classes (mixed case, digits, symbols), rendering 4 rounded segments with a strength name (Too short / Weak / Fair / Good / Strong). It does not draw an input field itself; pair it with input(password=true) and pass the current text returned by the input each frame.",
			"code": 'var pw = view.input("pwd", {"placeholder": "Enter password", "password": true})\nvar score = cui_call("password_strength", [pw])\nprint("Strength score: ", score)',
			"opts": [
				["args[0] (password)", "Password string to evaluate (passed in plain text for instant scoring; CUI does not store this string)"],
				["Scoring rule", "+1 each for len>=8, len>=12, mixed case, digits, and symbols (max 1 below 8 chars, capped at 4, empty string scores 0)"],
				["Return value", "int: current strength score 0..4 (0 is weakest/empty, 4 is strongest)"],
			],
		},
		"radio_cards": {
			"intro": "Radio cards arrange selectable items with a title, description, icon, and optional badge in a responsive grid. Each card has a radio circle indicator at its top-right (or right edge), and the selected card gets an accent border and light background. The grid wraps between 1 and columns based on container width, and arrow keys move between and select cards.",
			"code": 'var choices = [\n    {"title": "Starter", "description": "For personal projects", "icon": "user", "badge": "Free"},\n    {"title": "Pro", "description": "Advanced components and priority support", "icon": "sparkles", "badge": "Recommended"},\n    {"title": "Enterprise", "description": "Private deployment and custom SLAs", "icon": "shield"}\n]\nvar r = cui_call("radio_cards", ["plan_cards", choices, 1, {"columns": 3}])\nprint(r["index"])',
			"opts": [
				["args[0] (id)", "Unique component id (also pushed onto the ID stack to isolate internal card ids)"],
				["args[1] (choices)", "Dictionary array with per-item fields: title (required), description, icon (icon name), badge (small badge text)"],
				["args[2] (index)", "Initial selected index (int)"],
				["opts.columns", "Cards per row; 0 means a single row when there are at most 3 items and 2 columns otherwise. Narrow containers reduce columns automatically (min_column_width 220)."],
				["State key and return value", "State key <id>:index (istate); returns {index: int, changed: bool}"],
			],
		},
		"radio": {
			"intro": "radio is a single circular radio option: the dot is selected when the shared integer value equals the option of this item. Clicking sets the shared integer value to option and returns changed=true. Because the C signature only has label and no group id, this wrapper uses opts.group to specify the shared state key; pass the same group string to multiple radios in one group to make them mutually exclusive.",
			"code": 'var r1 = cui_call("radio", ["Monthly billing", 1, 1, {"group": "billing_cycle"}])\nvar r2 = cui_call("radio", ["Yearly billing", 1, 2, {"group": "billing_cycle", "description": "Save 20%"}])\nprint(r2["value"])',
			"opts": [
				["args[0] (label)", "Radio option text (supports ## suffixes to distinguish display names in a group)"],
				["args[1] (value)", "Initial value of the shared integer for the group (only applies on first creation)"],
				["args[2] (option)", "Integer represented by this option (written to the shared value on click)"],
				["opts.group", "Group name string shared by the group (strongly recommended to pass explicitly; defaulting to label means options do not share state)"],
				["opts.description / disabled / indeterminate", "Common cui_check_opts fields: description text below, disabled state, and indeterminate appearance"],
				["State key and return value", "State key <group>:radio_value (istate); returns {changed, value, option, selected}"], 
			],
		},
		"radio_group": {
			"intro": "radio_group arranges a set of strings vertically as mutually exclusive radio options (calling radio internally per item with 10-point spacing), and automatically pushes a scope named by id to avoid conflicts with other groups. Clicking any option updates the shared index and returns changed=true, with no need to maintain an array or pass group per item manually.",
			"code": 'var r = cui_call("radio_group", ["notify_channel", ["Email notifications", "SMS notifications", "In-app messages"], 0])\nprint("Selected channel index: ", r["index"])',
			"opts": [
				["args[0] (id)", "Unique group id (pushed as a cui_push_id scope and used as the state key prefix)"],
				["args[1] (items)", "Option text string array (count derived automatically)"],
				["args[2] (index)", "Initial selected index (default 0)"],
				["State key and return value", "State key <id>:index (istate); returns {index: int, changed: bool}"], 
			],
		},
		"range_slider": {
			"intro": "The range slider places two non-crossing thumbs on one track to control lo and hi separately. Tab focuses the slider once, Space switches which thumb keyboard control targets, and arrow keys move the current thumb. A \"lo – hi\" readout appears automatically on the right of the title above.",
			"code": 'var r = cui_call("range_slider", ["Price range", 25.0, 75.0, 0.0, 100.0])\nprint(r["lo"], r["hi"])',
			"opts": [
				["args[0] (label)", "Title text (the range readout is shown on the right by default)"],
				["args[1..2] (lo, hi)", "Initial lower and upper bound floats (only apply on first creation of persistent state)"],
				["args[3..4] (min, max)", "Minimum and maximum floats (treated as min+1 when max<=min)"],
				["State key", "<label>:lo and <label>:hi (fstate)"],
				["Return value", "Dictionary: {changed: bool, lo: float, hi: float, value: [lo, hi]}"],
			],
		},
		"rating": {
			"intro": "Rating renders a row of gold stars (up to 16, 5 by default). On hover, stars from the first through the hovered one preview with a warm highlight. Clicking star k sets the rating to k+1 with a subtle bounce; clicking the already selected same star again resets it to 0.",
			"code": 'var r = cui_call("rating", ["product_stars", 4, 5])\nprint("Current rating: ", r["value"])',
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (value)", "Initial star count integer (0 means unrated)"],
				["args[2] (max)", "Total number of stars (<=0 defaults to 5; CUI caps at 16 internally)"],
				["State key and return value", "State key <id>:value (istate); returns {changed: bool, value: int}"],
			],
		},
		"ratio_slider": {
			"intro": "The ratio slider divides a horizontal bar into two named regions in proportion (such as \"Code / Preview\" or \"Image / Text\"), and dragging the middle handle adjusts the percentage split. The divider position is constrained by the minimum readable width of text on both sides so neither part is squeezed out; arrow keys fine-tune by step.",
			"code": 'var r = cui_call("ratio_slider", ["Code", "Preview", 0.4, {"tone": "accent", "width": 520, "height": 56}])\nprint("First part share: ", r["value"])',
			"opts": [
				["args[0..1] (first, second)", "Names of the left and right parts (used in internal id hashing and minimum width calculation)"],
				["args[2] (ratio)", "Initial share of the first part (float 0..1; 0.5 recommended)"],
				["opts.tone", "Theme tone of the first part: \"accent\"/\"info\"/\"success\"/\"warning\"/\"danger\" and more (neutral default maps to accent)"],
				["opts.step / height / width / disabled", "Arrow key step ratio (default 0.01), bar height (default 52), and width (default fill)"],
				["State key and return value", "State key <first>:<second>:ratio (fstate); returns {changed: bool, value: float(0..1)}"],
			],
		},
		"reactions": {
			"intro": "Reactions is a row of rounded pills, each containing an icon and a rolling number counter. Clicking a pill toggles the active state of the current user: activating adds 1 and highlights the pill border and icon, while deactivating subtracts 1 (minimum 0) with springy scale feedback. The count and active flag of each pill are persisted across frames by the extension under the id, and the updated full arrays are returned.",
			"code": 'var r = cui_call("reactions", ["msg_reactions", [{"icon": "heart", "count": 12, "active": false}, {"icon": "star", "count": 5, "active": true}, {"icon": "zap", "count": 2, "active": false}]])\nif r["changed"]:\n    print("Changed item: ", r["index"], r["items"][r["index"]])',
			"opts": [
				["args[0] (id)", "Unique component id (each pill under the same id persists its own count and active state)"],
				["args[1] (items)", "Dictionary array [{icon: icon name, count: initial count int, active: initial active bool}, ...]; count is determined by array length"],
				["Return value", "Dictionary: {changed: bool(whether any item was toggled), index: int(index of the changed item, or -1 if none; also in value), items: Array[Dictionary(updated icon/count/active)]}"],
			],
		},
		"ruler_slider": {
			"intro": "The ruler slider behaves like a rolling measuring tape: a central red/accent triangle pointer stays fixed while you drag the scale strip below (or use the wheel or arrow keys) to move values under the pointer. The strip supports inertia and snaps to step increments; Shift+arrow moves by major_every steps at once.",
			"code": 'var r = cui_call("ruler_slider", ["Weight", 68.5, 0.0, 200.0, {"step": 0.5, "major_every": 10, "unit": "kg", "format": "%.1f", "width": 520}])\nprint(r["value"])',
			"opts": [
				["args[0] (label)", "Muted label text above (supports ## suffixes for disambiguation)"],
				["args[1..3]", "Initial value, min, and max floats (uses min+1 when max<=min)"],
				["opts.step / spacing / major_every", "Tick step (default 1), pixel spacing between adjacent ticks (default 9), and major tick interval (default 10)"],
				["opts.format / unit / width", "printf format for major ticks and the large value at top (default \"%.0f\"), unit suffix, and width"],
				["State key and return value", "State key <label>:value (fstate); returns {changed: bool, value: float}"],
			],
		},
		"scrub": {
			"intro": "The scrub numeric field is a compact field common in property panels of 3D/design tools: drag left or right on the label to change the value continuously (Shift reduces precision 10x), or click to expand an input box in place for typing an exact number (Esc cancels, Enter commits). Arrow keys also support stepping.",
			"code": 'var r = cui_call("scrub", ["Opacity##scrub_op", 0.8, 0.0, 1.0, {"step": 0.01, "format": "%.2f", "suffix": "", "icon": "eye", "width": 180}])\nprint(r["value"])',
			"opts": [
				["args[0] (label)", "Label text on the left of the field (supports ## suffixes)"],
				["args[1..3]", "Initial value, min, and max floats"],
				["opts.step / format", "Step value per drag/key press (default (max-min)/100) and printf format (default \"%.0f\")"],
				["opts.suffix / icon / width", "Muted suffix after the number (such as \"px\"), leading icon name (replaces the left label when set), and width (default about 160)"],
				["State key and return value", "State key <label>:value (fstate); returns {changed: bool, value: float}"],
			],
		},
		"seed_field": {
			"intro": "The seed field shows a 10-digit seed number, current mode text (random/fixed), and a dice button inside a well frame. While unlocked, clicking the dice generates a new 10-digit seed and rolls each digit into place with a staggered slot-machine animation. Clicking the lock icon toggles lock state, and the dice is disabled while locked.",
			"code": 'var r = cui_call("seed_field", ["World seed", 123456789, false, {"random_text": "random", "fixed_text": "Locked"}])\nprint(r["seed"], r["locked"], r["action"])',
			"opts": [
				["args[0] (label)", "Well frame title (also the state key prefix)"],
				["args[1] (seed)", "Initial unsigned seed integer (GDScript int, converted to uint32_t for storage)"],
				["args[2] (locked)", "Initial lock boolean; the locked pointer is always supplied by this wrapper, so the lock button is always toggleable"],
				["opts.random_text / fixed_text / value / plain", "Mode text for unlocked and locked states (default random/fixed), display text on the right, and frameless toggle"],
				["Return value", "Dictionary: {flags, changed, action, seed: int, locked: bool, value(=seed)}; rolling the dice sets both changed and action"],
			],
		},
		"segmented": {
			"intro": "The segmented control puts a set of mutually exclusive options into a rounded bar container, with a smoothly moving thumb indicator behind the selected item. It supports text only, icons, or icons with text, and full_width stretches it to fill the parent width. Left and Right arrow keys move between options once focused. At most the first 32 items are used.",
			"code": 'var r = cui_call("segmented", ["view_mode", ["List", "Grid", "Chart"], 0, {"icons": ["menu", "dashboard", "chart_bar"], "size": "md"}])\nprint(r["index"])',
			"opts": [
				["args[0] (id)", "Unique component id (also the internal segment control id)"],
				["args[1] (items)", "Option string array; count is derived automatically"],
				["args[2] (index)", "Initial selected index (int, automatically clamped to 0..count-1)"],
				["opts.size", "Control size: \"sm\" / \"md\" (default) / \"lg\""],
				["opts.full_width / icons", "Whether to stretch to fill parent width; icon name array corresponding to items (icons are indexed per item, missing entries are empty)"],
				["State key and return value", "State key <id>:index (istate); returns {index: int, changed: bool}"],
			],
		},
		"shortcut_recorder": {
			"intro": "The shortcut recorder is a focusable button: clicking it (or pressing Enter/Space while focused) enters recording mode, a red pulse dot blinks, and app-level shortcuts are temporarily suspended. Pressing a key combo writes it into cui_key_combo and returns true; Esc or clicking outside cancels recording, and Backspace/Delete clears the binding. This page also bundles two non-drawing query helpers: shortcut (whether a combo is pressed this frame) and shortcut_label (platform-localized key label text).",
			"code": 'var r = cui_call("shortcut_recorder", ["save_shortcut", {"mods": "ctrl", "key": KEY_S}, {"placeholder": "Click to record shortcut", "width": 240}])\nvar label = cui_call("shortcut_label", [{"mods": "ctrl+shift", "key": KEY_P}])\nvar hit = cui_call("shortcut", ["ctrl", KEY_S])\nprint(r["label"], label, hit)',
			"opts": [
				["shortcut_recorder args[0..1]", "id string and initial combo Dictionary {mods, key} (also accepts a [mods, key] array)"],
				["Combo representation", "mods can be a CUI_MOD_* bitmask integer (Shift=1, Ctrl=2, Alt=4, Super=8) or a string like \"ctrl+shift\" or array [\"ctrl\", \"shift\"]; key can be a Godot Key constant (KEY_K/KEY_S/KEY_F1 etc.) or string (\"K\", \"Enter\")"],
				["shortcut_recorder opts", "placeholder (hint text when unrecorded and combo is empty) and width (cui_size)"],
				["shortcut_recorder return", "Dictionary: {changed, value: label text, label: String, mods: int, key: int(CUI cui_key enum value)}"],
				["shortcut(mods, key)", "Checks whether the combo is pressed this frame (requires ready_ui and does not consume the key; best called before drawing components); returns bool"],
				["shortcut_label(combo) or (key, mods)", "Returns a String copied immediately from frame memory, safe to keep in a GDScript string"],
				["State storage", "Recorded results are stored in ext_structs under <id>:combo"],
			],
		},
		"speed_dial": {
			"intro": "speed_dial is a 52px circular main button that expands a column of circular action buttons with text bubbles in the specified direction when clicked, smoothly morphing the icon between a plus and a close cross. Clicking an action returns its index (0..count-1) and collapses the panel; Esc or clicking outside closes it. count is capped at 16.",
			"code": 'var r = cui_call("speed_dial", ["fab_create", [{"icon": "pencil", "label": "Write note"}, {"icon": "image", "label": "Upload image"}], {"icon": "plus", "placement": "bottom_end", "tooltip": "Create new"}])\nif r >= 0:\n    print("Action index executed: ", r)',
			"opts": [
				["args[0] (id)", "Unique main button id"],
				["args[1] (actions)", "Action dictionary array [{icon: icon name, label: bubble text}, ...] (up to 16 items)"],
				["opts.icon / tooltip", "Main button icon when collapsed (default plus) and tooltip while not expanded"],
				["opts.placement", "Expansion placement: defaults to C TOP_END; common values are \"bottom_end\", \"bottom_start\", \"top_end\", or any CUI_PLACE_* name/integer"],
				["Return value", "int: -1 when no action was selected this frame (or guard is not ready); 0..count-1 is the clicked action index"],
			],
		},
		"split_button": {
			"intro": "The split button seamlessly joins a primary button and a small arrow dropdown button on its right: clicking the left half runs the primary action immediately, while clicking the arrow on the right (or pressing Down arrow on the keyboard) opens a menu of extra actions with optional icons. Menu items use stable ordinal ids so keyboard Enter selects the right item.",
			"code": 'var r = cui_call("split_button", ["Export", ["Export PDF", "Export PNG", "Copy link"], {"icon": "download", "variant": "primary", "item_icons": ["file", "image", "link"]})\nif r == 0:\n    print("Main button") # 0=main button\nelif r > 0:\n    print("Menu item index: ", r - 1)',
			"opts": [
				["args[0] (label)", "Primary button text (also determines the group id and popup id)"],
				["args[1] (items)", "Dropdown menu text array; count is derived automatically"],
				["opts.variant / size / icon / disabled", "Button variant (default primary), size, primary button icon, and disabled toggle"],
				["opts.item_icons", "Menu item icon name array matching items one-to-one (short arrays are padded with empty strings; omitted means no icons)"],
				["Return value", "int: -1 for no action this frame, 0 for primary button clicked, 1+k for menu item k clicked (k starts at 0)"],
			],
		},
		"status_button": {
			"intro": "The status button cross-fades and spring-morphs its width across four states: idle, busy, success, and error. Busy shows a spinning spinner, success turns the label green (or fills the whole button green for the primary variant), and error turns danger red. Only clicks in CUI_STATUS_IDLE(0) return true; on click, the business layer advances status to busy.",
			"code": 'var r = cui_call("status_button", ["Sync to cloud", 0, {"busy_label": "Syncing", "success_label": "Synced", "error_label": "Sync failed", "icon": "refresh"}])\n# status can also be passed directly as the string \"idle\"/\"busy\"/\"success\"/\"error\"\nif r:\n    print("Starting async task")',
			"opts": [
				["args[0] (label)", "Button text in idle state (also used as internal id)"],
				["args[1] (status)", "Current status: integer 0..3 or string \"idle\" / \"busy\" / \"success\" / \"error\""],
				["opts.busy_label / success_label / error_label", "Labels for the three non-idle states (busy defaults to label+\"…\", success defaults to \"Done\", error defaults to \"Failed\")"],
				["opts.icon / variant / size", "Icon in idle state (automatically replaced by a spinner while busy), button variant (default primary), and size"],
				["Return value", "bool: true only when clicked in idle state and not disabled"],
			],
		},
		"step_slider": {
			"intro": "The step slider stops only at integer steps between min..max (inclusive, max-min+1 steps total), drawing a dot tick for each step on the track. A labels array can give each step a display name on the right (such as Smooth/Balanced/HD/Original), and a tool button can be attached on the right.",
			"code": 'var r = cui_call("step_slider", ["Render quality", 1, 0, 3, {"labels": ["Low", "Medium", "High", "Ultra"], "tool": "settings", "tool_tooltip": "Custom"}])\nprint(r["value"])',
			"opts": [
				["args[0] (label)", "Well frame title (also used as internal id and state key prefix)"],
				["args[1..3] (value, min, max)", "Initial integer value and integer range; when max<=min, the step count is computed with max=min+1"],
				["opts.labels", "Step name string array: passed to CUI only when array length >= (max-min+1) (to prevent out-of-bounds reads); otherwise format shows numbers"],
				["opts.format / value", "Numeric printf format (default \"%d\") or fixed text on the right"],
				["opts.tool / tool_tooltip / tool_on / plain / disabled", "Tool button icon name and tooltip, pressed state, frameless mode, and disabled state"],
				["State key and return value", "State key <label>:value (istate); returns {flags, changed, action, value: int(current step value)}"],
			],
		},
		"tag_input": {
			"intro": "The tag input displays committed tags as rounded chips with x remove buttons above an inline borderless typing area. Typing a comma submits multiple tags at once (replace full-width commas with ASCII commas first), Enter commits the current draft, Backspace on an empty draft removes the last tag, and clicking the x on a chip removes it individually. buf is persisted in tstate.",
			"code": 'var r = cui_call("tag_input", ["article_tags", "Godot, CUI", {"label": "Article tags", "placeholder": "Type a tag and press Enter", "max_tags": 6, "width": 480}])\nif r["changed"]:\n    print("Tag string: ", r["text"])',
			"opts": [
				["args[0] (id)", "Unique component id, also the tstate buffer key (read back with view.get_ui_state(id))"],
				["args[1] (initial_text)", "Initial tag string (comma-separated with ASCII commas); opts.text takes precedence over it"],
				["opts.cap / opts.text", "Buffer byte capacity (default 4096) and initial text"],
				["opts.label / placeholder", "Label above the outer frame and placeholder hint when the tag list is empty"],
				["opts.max_tags / width", "Maximum tag count (checked individually including batch comma submission; 0 means unlimited) and overall width"],
				["Return value", "Dictionary: {changed: bool, text: String} (comma-separated tag string inside buf)"],
			],
		},
		"time_dial": {
			"intro": "The time dial shows a large hour:minute readout at the top (click to switch which part is being edited). Dragging the hand on the dial below selects the hour first, then switches automatically to minute mode on release. Outer numbers are 1..12, and inner small numbers correspond to 0/13..23 for 24-hour time. hour always stays in 0..23 and minute in 0..59.",
			"code": 'var r = cui_call("time_dial", ["alarm_dial", 7, 30, 220.0])\nprint(r["value"], r["hour"], r["minute"])',
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1..2] (hour, minute)", "Initial hour (0..23) and minute (0..59) integers"],
				["args[3] (size)", "Circular dial diameter in points (CUI defaults to 248 when <=0)"],
				["State key", "<id>:hour and <id>:minute (istate)"],
				["Return value", "Dictionary: {changed: bool, hour: int, minute: int, value: String(\"HH:MM\" formatted text)}"],
			],
		},
		"time_picker": {
			"intro": "The time picker is a dropdown field with a clock icon. Clicking opens two scrollable time columns (or three in 12-hour mode including AM/PM) with fade masks at the top and bottom. With twelve_hour: true the field shows \"2:30 PM\", while the internal hour always stays in 0..23.",
			"code": 'var r = cui_call("time_picker", ["meeting_time", 14, 30, {"label": "Meeting time", "twelve_hour": false, "minute_step": 5, "width": 220}])\nprint(r["value"])',
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1..2] (hour, minute)", "Initial hour (0..23) and minute (0..59) integers"],
				["opts.label / width", "Label above the field and field width (cui_size)"],
				["opts.twelve_hour / minute_step", "Whether to show 12-hour AM/PM format; minute column step interval (default 5)"],
				["State key and return value", "State keys <id>:hour and <id>:minute (istate); returns {changed, hour, minute, value: \"HH:MM\"} (value is always 24-hour text)"],
			],
		},
		"toggle_group": {
			"intro": "The toggle group puts a set of switch-like buttons inside one bordered rounded container, accepting an icon array and showing icons only when icon_only: true (with labels as tooltips). By default each button toggles its boolean independently; setting exclusive: true switches to mutually exclusive radio-like behavior (clicking one turns it on and turns off the rest, and clicking an already active item keeps it on). At most the first 32 items are processed.",
			"code": 'var r = cui_call("toggle_group", ["text_marks", ["Highlight", "Bookmark", "Lock"], [true, false, false], {"icons": ["star", "bookmark", "lock"], "size": "md"}])\nprint(r["values"])',
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (labels)", "Button text array (fallback shown when an icon is missing); count is derived automatically (internal cap 32)"],
				["args[2] (values)", "Initial boolean array (a single bool may also be passed to fill all entries)"],
				["opts.icons / icon_only", "Icon name array per item; when icon_only is true only icons are drawn and text labels are hidden"],
				["opts.exclusive / size", "Mutually exclusive single-select mode toggle; size \"sm\"/\"md\"/\"lg\""],
				["Return value", "Dictionary: {changed: bool, value: Array[bool], values: Array[bool]} (value and values are identical)"],
			],
		},
		"wheel_picker": {
			"intro": "The wheel picker is a 3D cylindrical drum wheel where the selected item sits inside a central rounded highlight band, with text above and below curved along the arc and faded at the top and bottom edges. It supports drag inertia, mouse wheel scrolling, Up/Down arrow keys, and infinite wrapping with loop.",
			"code": 'var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun"]\nvar r = cui_call("wheel_picker", ["month_wheel", months, 2, {"rows": 5, "width": 120, "loop": true}])\nprint(months[r["index"]])',
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (items)", "Option string array (must not be empty, otherwise CUI returns false directly)"],
				["args[2] (index)", "Initial selected index (automatically clamped to 0..count-1)"],
				["opts.rows / width", "Visible row count (rounded up to an odd number so the selected item stays centered, default 5) and drum width (default 84)"],
				["opts.loop / join_left / join_right", "Looping scroll, square-joined left edge of the selection band, and square-joined right edge of the selection band"],
				["State key and return value", "State key <id>:index (istate); returns {index: int, changed: bool} (only index and changed, no value key)"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	view.column_begin({"width": 560, "gap": 12, "align": "start"})
	match page_id:
		"aspect_picker":
			var r = view.cui_call("aspect_picker", ["Export size##demo_forms_aspect_main", 3, {"custom": true, "custom_label": "Custom", "base": 1080}])
			var r2 = view.cui_call("aspect_picker", ["Social cover##demo_forms_aspect_custom", 0, {"ratios": [{"w": 1, "h": 1, "label": "1:1"}, {"w": 16, "h": 9}, {"w": 4, "h": 3, "label": "4:3"}], "base": -1}])
			view.muted("Built-in selected: " + str(r["index"]) + " · Custom ratio index: " + str(r2["index"]))
		"avatar_upload":
			var r = view.cui_call("avatar_upload", ["demo_forms_avatar_main", "Lin Xiao", 0, 88])
			view.secondary("Drop an image file onto the avatar or click it (clicking returns a browse request)")
			view.muted("result=" + str(r["result"]) + " · changed=" + str(r["changed"]) + " · clicked=" + str(r["clicked"]))
		"button_group":
			view.label("View zoom button group")
			var b0 = view.cui_call("button_group_begin", [])
			view.button("Zoom out", {"variant": "secondary"})
			view.button("100%", {"variant": "secondary"})
			view.button("Zoom in", {"variant": "secondary"})
			var e0 = view.cui_call("button_group_end", [])
			view.gap(4)
			var b1 = view.cui_call("button_group_begin", [])
			view.button("Bold", {"variant": "outline"})
			view.button("Italic", {"variant": "outline"})
			view.button("Underline", {"variant": "outline"})
			var e1 = view.cui_call("button_group_end", [])
			view.muted("Pairing result: " + str(b0 and e0 and b1 and e1))
			view.muted("button_group_begin and button_group_end are called in pairs; a missing end is closed automatically at frame end.")
		"chip":
			view.label("Choose topics you follow")
			view.row_begin({"width": 560, "gap": 8, "wrap": true})
			var labels = ["Visual design", "Game development", "Toolchains", "Plugin ecosystem"]
			var icons = ["star", "sparkles", "settings", "zap"]
			var states = []
			for i in labels.size():
				var r = view.cui_call("chip", [labels[i] + "##demo_forms_chip_" + str(i), i == 0, {"icon": icons[i]}])
				states.append(r["selected"])
			view.row_end()
			view.muted("Current selection: " + str(states))
		"color_picker":
			var r = view.cui_call("color_picker", ["demo_forms_color_main", Color(0.47, 0.28, 1.0, 1.0)])
			var col: Color = r["value"]
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			view.label("Theme accent color")
			view.badge("#" + col.to_html(false).to_upper(), {"tone": "accent"})
			view.row_end()
			view.muted("changed=" + str(r["changed"]) + "(click the swatch above to open the HSV picker)")
		"confirm_button":
			var r = view.cui_call("confirm_button", ["Delete project##demo_forms_confirm_main", {"confirm_label": "Click again to delete permanently", "icon": "trash", "variant": "secondary", "timeout": 3.5}])
			if r:
				_confirm_count += 1
			view.muted("Confirmed executions: " + str(_confirm_count) + "(first click enters pending confirmation)")
		"copy_button":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			view.code("git clone https://example.com/cui.git")
			var r = view.cui_call("copy_button", ["demo_forms_copy_main", "git clone https://example.com/cui.git"])
			view.row_end()
			if r:
				_copy_count += 1
			view.muted("Click count: " + str(_copy_count) + "(text written to clipboard; hover the icon for the Copied tooltip)")
		"fader":
			view.row_begin({"width": 560, "gap": 28, "align": "start"})
			var a = view.cui_call("fader", ["demo_forms_fader_a", -6.0, -60.0, 6.0, {"label": "Master", "unit": "dB", "length": 170, "ticks": [-60, -36, -18, -12, -6, 0, 6], "meter": [0.55], "meter_channels": 1}])
			var b = view.cui_call("fader", ["demo_forms_fader_b", -12.0, -60.0, 6.0, {"label": "Vocals", "unit": "dB", "length": 170, "step": 0.5}])
			var c = view.cui_call("fader", ["demo_forms_fader_c", 0.65, 0.0, 1.0, {"label": "Reverb", "format": "%.2f", "length": 170}])
			view.row_end()
			var h = view.cui_call("fader", ["demo_forms_fader_h", 32.0, 0.0, 100.0, {"label": "Horizontal level", "horizontal": true, "length": 320, "unit": "%"}])
			view.muted("Master=" + "%.1f" % a["value"] + " · Vocals=" + "%.1f" % b["value"] + " · Reverb=" + "%.2f" % c["value"] + " · Horizontal=" + "%.0f" % h["value"])
		"gradient_slider":
			var hue = view.cui_call("gradient_slider", ["Hue##demo_forms_grad_hue", 210.0, 0.0, 360.0, {"swatch": true}])
			var temp = view.cui_call("gradient_slider", ["Temperature##demo_forms_grad_temp", 5600.0, 2000.0, 10000.0, {"track": "temperature", "swatch": true}])
			var op = view.cui_call("gradient_slider", ["Opacity##demo_forms_grad_op", 68.0, 0.0, 100.0, {"track": "opacity", "color": "#7747ff", "tool": "settings", "tool_tooltip": "Advanced color settings", "swatch": true}])
			var custom = view.cui_call("gradient_slider", ["Custom gradient##demo_forms_grad_custom", 0.4, 0.0, 1.0, {"stops": [{"pos": 0.0, "color": "#ff3366"}, {"pos": 0.5, "color": "#ffd166"}, {"pos": 1.0, "color": "#06d6a0"}], "swatch": true, "format": "%.2f"}])
			view.muted("Hue " + "%.0f" % hue["value"] + "° · Temp " + "%.0f" % temp["value"] + "K · Opacity " + "%.0f" % op["value"] + "% · Tool clicked=" + str(op["action"]))
		"histogram_slider":
			var r = view.cui_call("histogram_slider", ["Exposure histogram range##demo_forms_hist_main", [3, 6, 12, 19, 28, 36, 42, 40, 33, 26, 18, 12, 9, 7, 5, 3], 20.0, 72.0, 0.0, 100.0, {"height": 68, "format": "%.0f"}])
			view.muted("Selected exposure range: %.1f - %.1f" % [r["lo"], r["hi"]])
		"hold_button":
			var r = view.cui_call("hold_button", ["Hold to empty trash##demo_forms_hold_main", {"duration": 1.3, "icon": "trash", "variant": "danger"}])
			if r:
				_hold_count += 1
			view.muted("Hold for about 1.3s to trigger once; successful triggers: " + str(_hold_count))
		"inline_edit":
			var r = view.cui_call("inline_edit", ["demo_forms_inline_title", "Click this text to edit the title directly", {"placeholder": "Untitled document", "font": "medium", "size": 17, "width": 380}])
			view.secondary("Committed title: " + str(r["text"]))
			view.muted("result=" + str(r["result"]) + "(1 means text changed on commit; Esc cancels)")
		"knob":
			view.row_begin({"width": 560, "gap": 22, "align": "start"})
			var pan = view.cui_call("knob", ["demo_forms_knob_pan", 0.0, -1.0, 1.0, {"label": "Pan", "size": 64, "bipolar": true, "format": "%.2f"}])
			var freq = view.cui_call("knob", ["demo_forms_knob_freq", 440.0, 20.0, 20000.0, {"label": "Frequency", "unit": "Hz", "size": 64, "log_scale": true, "color": "accent"}])
			var gain = view.cui_call("knob", ["demo_forms_knob_gain", 6.0, -24.0, 24.0, {"label": "Gain", "unit": "dB", "size": 64, "step": 0.5}])
			view.row_end()
			view.muted("Pan=" + "%.2f" % pan["value"] + " · Freq=" + "%.0f" % freq["value"] + "Hz · Gain=" + "%.1f" % gain["value"] + "dB")
		"money_input":
			var r = view.cui_call("money_input", ["demo_forms_money_main", 12800.5, {"label": "Settlement amount", "symbol": "¥", "code": "CNY", "decimals": 2, "width": 280, "hint": "Adds thousands separators on blur"}])
			var usd = view.cui_call("money_input", ["demo_forms_money_usd", 99.0, {"label": "Foreign currency", "symbol": "$", "code": "USD", "decimals": 2, "width": 280}])
			view.muted("CNY: " + str(r["value"]) + " · USD: " + str(usd["value"]))
		"multi_select":
			var r = view.cui_call("multi_select", ["demo_forms_ms_main", ["Visual design", "Client engineering", "Backend engineering", "QA", "Product operations", "Community support"], [true, true, false, false, false, false], {"label": "Teams involved", "placeholder": "Select teams", "searchable": true, "max_chips": 3, "width": 380, "icons": ["star", "settings", "zap", "check", "user", "heart"]}])
			view.muted("Selected indices: " + str(r["indices"]) + " · total " + str(r["indices"].size()) + " items")
		"number":
			var r = view.cui_call("number", ["demo_forms_num_int", 32.0, 0.0, 256.0, {"label": "Max concurrent tasks", "step": 4.0, "decimals": 0, "width": 240, "suffix": " tasks"}])
			var r2 = view.cui_call("number", ["demo_forms_num_dec", 1.25, 0.0, 10.0, {"label": "Zoom factor", "step": 0.25, "decimals": 2, "width": 240, "suffix": "x"}])
			view.muted("Concurrency=" + str(r["value"]) + " · Factor=" + "%.2f" % r2["value"])
		"number_roll":
			view.row_begin({"width": 560, "gap": 16, "align": "center"})
			if view.button("Simulate market refresh", {"variant": "secondary"}):
				_roll_value = 18000 + (Time.get_ticks_msec() % 82000)
			var rolled = view.cui_call("number_roll", ["demo_forms_roll_price", "$" + str(_roll_value), {"font": "display", "size": 34, "color": "accent"}])
			view.muted("Draw status: " + str(rolled))
			view.row_end()
			view.muted("Click the button on the left to change the value; only changing digits roll in staggered order while the $ prefix stays fixed.")
		"option_action":
			var r = view.cui_call("option_action", ["Export resolution##demo_forms_opt_main", ["1x", "2x", "3x", "4x"], 1, "download", {"tooltip": "Export at selected resolution", "value": "PNG"}])
			if r["action"]:
				view.secondary("Export action triggered; current scale index: " + str(r["index"]))
			else:
				view.muted("Current scale index: " + str(r["index"]) + "(the button on the right triggers action independently)")
		"otp_input":
			var r = view.cui_call("otp_input", ["demo_forms_otp_main", "4281", 6])
			var short_otp = view.cui_call("otp_input", ["demo_forms_otp_short", "", 4])
			view.muted("6-digit code: " + str(r["text"]) + "(filled event=" + str(r["complete"]) + ") · 4-digit code: " + str(short_otp["text"]))
		"palette_strip":
			var r = view.cui_call("palette_strip", ["Brand palette##demo_forms_palette_main", ["#7747ff", "#0562ef", "#00864b", "#f3ad20", "#d23286"], [false, true, false, false, false], {"seed": 42, "height": 38, "value": "Click a swatch to lock/unlock"}])
			var hexes = []
			for c in r["colors"]:
				var cc: Color = c
				hexes.append("#" + cc.to_html(false).to_upper())
			view.muted("Palette: " + str(hexes) + " · Locked: " + str(r["locked"]))
		"password_strength":
			var pw = view.input("demo_forms_pw_input", {"label": "Account password", "password": true, "placeholder": "Type a password to evaluate strength live", "width": 340, "text": "Abcdef12"})
			var score = view.cui_call("password_strength", [pw])
			view.muted("Strength score: " + str(score) + " / 4 (try adding or removing lowercase letters, digits, and symbols)")
		"radio_cards":
			var choices = [
				{"title": "Free", "description": "For personal learning and small demo projects", "icon": "user"},
				{"title": "Pro", "description": "Unlocks all advanced controls and commercial licensing", "icon": "sparkles", "badge": "Recommended"},
				{"title": "Team", "description": "Multi-seat collaboration and dedicated technical support", "icon": "users"},
			]
			var r = view.cui_call("radio_cards", ["demo_forms_radio_cards_main", choices, 1, {"columns": 3}])
			view.muted("Current plan index: " + str(r["index"]))
		"radio":
			var r0 = view.cui_call("radio", ["Standard shipping##demo_forms_radio_0", 1, 0, {"group": "demo_forms_radio_ship", "description": "Free shipping, arrives in 3-5 days"}])
			var r1 = view.cui_call("radio", ["Express shipping##demo_forms_radio_1", 1, 1, {"group": "demo_forms_radio_ship", "description": "Next-day delivery, shipping ¥15"}])
			var r2 = view.cui_call("radio", ["Store pickup##demo_forms_radio_2", 1, 2, {"group": "demo_forms_radio_ship", "description": "Available for pickup 2 hours after ordering"}])
			view.muted("Shared shipping method value: " + str(r0["value"]) + "(mutually exclusive state key group=demo_forms_radio_ship)")
			var _unused_r = [r1["selected"], r2["selected"]]
		"radio_group":
			var items = ["Email notifications", "SMS notifications", "In-app notifications", "Do not notify"]
			var r = view.cui_call("radio_group", ["demo_forms_rg_main", items, 1])
			var idx = clampi(int(r["index"]), 0, items.size() - 1)
			view.muted("Current selection: " + str(items[idx]) + "(index " + str(idx) + ")")
		"range_slider":
			var r = view.cui_call("range_slider", ["Price filter range##demo_forms_range_main", 25.0, 78.0, 0.0, 100.0])
			view.muted("Min=" + "%.1f" % r["lo"] + " · Max=" + "%.1f" % r["hi"] + "(press Space after focusing to switch the keyboard-controlled thumb)")
		"rating":
			var r = view.cui_call("rating", ["demo_forms_rating_main", 4, 5])
			view.muted("Current rating: " + str(r["value"]) + " stars (click the current star again to clear)")
		"ratio_slider":
			var r = view.cui_call("ratio_slider", ["Code", "Preview", 0.4, {"tone": "accent", "width": 560, "height": 60, "step": 0.02}])
			view.muted("Split ratio: " + "%.0f%%" % (r["value"] * 100.0))
		"reactions":
			var r = view.cui_call("reactions", ["demo_forms_reactions_main", [{"icon": "heart", "count": 24, "active": false}, {"icon": "star", "count": 9, "active": true}, {"icon": "zap", "count": 6, "active": false}, {"icon": "sparkles", "count": 11, "active": false}]])
			var total = 0
			for it in r["items"]:
				total += int(it["count"])
			view.muted("Total reactions: " + str(total) + " · Last changed index: " + str(r["index"]))
		"ruler_slider":
			var r = view.cui_call("ruler_slider", ["Target weight##demo_forms_ruler_main", 68.5, 0.0, 200.0, {"step": 0.5, "major_every": 10, "spacing": 10, "unit": "kg", "format": "%.1f", "width": 520}])
			view.muted("Reading: " + "%.1f" % r["value"] + " kg (drag the scale strip, use the wheel, or arrow keys)")
		"scrub":
			view.row_begin({"width": 560, "gap": 16})
			var a = view.cui_call("scrub", ["Width##demo_forms_scrub_w", 320.0, 16.0, 1920.0, {"suffix": "px", "width": 220}])
			var b = view.cui_call("scrub", ["Opacity##demo_forms_scrub_op", 0.75, 0.0, 1.0, {"step": 0.01, "format": "%.2f", "suffix": "α", "icon": "eye", "width": 200}])
			view.row_end()
			view.muted("Width=" + "%.0f" % a["value"] + "px · Opacity=" + "%.2f" % b["value"] + "(drag the label left/right or click to enter a value)")
		"seed_field":
			var r = view.cui_call("seed_field", ["World seed##demo_forms_seed_main", 428193762, false, {"random_text": "random", "fixed_text": "locked"}])
			view.muted("Seed=" + str(r["seed"]) + " · Locked=" + str(r["locked"]) + " · changed=" + str(r["changed"]))
		"segmented":
			var r = view.cui_call("segmented", ["demo_forms_seg_main", ["List", "Grid", "Stats"], 1, {"icons": ["menu", "dashboard", "chart_bar"]}])
			var r2 = view.cui_call("segmented", ["demo_forms_seg_full", ["All", "In progress", "Done"], 0, {"full_width": true, "size": "sm"}])
			view.muted("View index=" + str(r["index"]) + " · Status filter index=" + str(r2["index"]))
		"shortcut_recorder":
			var r = view.cui_call("shortcut_recorder", ["demo_forms_shortcut_rec_main", {"mods": "ctrl", "key": KEY_S}, {"placeholder": "Click then press a new shortcut", "width": 260}])
			var label = view.cui_call("shortcut_label", [{"mods": "ctrl+shift", "key": KEY_P}])
			var label2 = view.cui_call("shortcut_label", ["ctrl", KEY_S])
			var hit = view.cui_call("shortcut", ["ctrl", KEY_K])
			view.secondary("Current shortcut: " + str(r["label"]) + "(mods=" + str(r["mods"]) + ", key=" + str(r["key"]) + ")")
			view.muted("shortcut_label examples: " + str(label) + " · " + str(label2) + " · Ctrl+K this frame=" + str(hit))
		"speed_dial":
			view.box_begin({"width": 560, "height": 210, "pad": 16, "dir": "column"})
			var r = view.cui_call("speed_dial", ["demo_forms_speed_dial_main", [{"icon": "pencil", "label": "New note"}, {"icon": "image", "label": "Upload image"}, {"icon": "mail", "label": "Send email"}], {"icon": "plus", "placement": "bottom_end", "tooltip": "Quick create"}])
			if r >= 0:
				view.muted("Last selected action index: " + str(r))
			else:
				view.muted("Click the + main button to expand actions downward (current return: " + str(r) + ")")
			view.box_end()
		"split_button":
			var r = view.cui_call("split_button", ["Deploy now##demo_forms_split_main", ["Roll out to 10%", "Roll back to previous version", "View deployment logs"], {"icon": "upload", "variant": "primary", "item_icons": ["chart_line", "refresh", "file"]}])
			if r != -1:
				_split_ret = r
			view.muted("Primary click returns 0; menu item k returns 1+k. Last return value: " + str(_split_ret))
		"status_button":
			var now_ms = Time.get_ticks_msec()
			if _status_demo == 1 and now_ms - _status_ms > 1100:
				_status_demo = 2
				_status_ms = now_ms
			elif _status_demo == 2 and now_ms - _status_ms > 1800:
				_status_demo = 0
				_status_ms = now_ms
			var r = view.cui_call("status_button", ["Save to cloud##demo_forms_status_main", _status_demo, {"busy_label": "Syncing", "success_label": "Synced", "error_label": "Sync failed", "icon": "refresh", "variant": "primary"}])
			if r:
				_status_demo = 1
				_status_ms = now_ms
			var names = ["idle", "busy", "success", "error"]
			view.muted("Current status: " + names[clampi(_status_demo, 0, 3)] + "(click the button to simulate an async save flow)")
		"step_slider":
			var r = view.cui_call("step_slider", ["Quality preset##demo_forms_step_main", 1, 0, 3, {"labels": ["Smooth", "Balanced", "HD", "Original"], "tool": "settings", "tool_tooltip": "Custom quality"}])
			var r2 = view.cui_call("step_slider", ["Scale step##demo_forms_step_num", 50, 25, 100, {"format": "%d step", "plain": false}])
			view.muted("Quality=" + str(r["value"]) + "(labels names) · Step=" + str(r2["value"]) + " · Tool clicked=" + str(r["action"]))
		"tag_input":
			var r = view.cui_call("tag_input", ["demo_forms_tags_main", "Godot, GDExtension, CUI", {"label": "Article tags", "placeholder": "Type and press Enter or comma to add", "max_tags": 8, "width": 520}])
			view.muted("Tag string: " + str(r["text"]))
		"time_dial":
			var r = view.cui_call("time_dial", ["demo_forms_timedial_main", 14, 30, 220.0])
			view.muted("Dial time: " + str(r["value"]) + "(hour=" + str(r["hour"]) + ", minute=" + str(r["minute"]) + ")")
		"time_picker":
			view.row_begin({"width": 560, "gap": 20})
			var r = view.cui_call("time_picker", ["demo_forms_tp_24", 14, 25, {"label": "24-hour", "twelve_hour": false, "minute_step": 5, "width": 220}])
			var r2 = view.cui_call("time_picker", ["demo_forms_tp_12", 14, 30, {"label": "12-hour AM/PM", "twelve_hour": true, "minute_step": 10, "width": 230}])
			view.row_end()
			view.muted("24h=" + str(r["value"]) + " · 12h=" + str(r2["value"]) + "(internal hour is always 0..23)")
		"toggle_group":
			var r = view.cui_call("toggle_group", ["demo_forms_tg_main", ["Featured", "Bookmark", "Lock"], [true, false, false], {"icons": ["star", "bookmark", "lock"]}])
			var r2 = view.cui_call("toggle_group", ["demo_forms_tg_ex", ["Left", "Middle", "Right"], [true, false, false], {"exclusive": true, "size": "sm"}])
			view.muted("Multi-select booleans: " + str(r["values"]) + " · Exclusive group: " + str(r2["values"]))
		"wheel_picker":
			var items = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
			var r = view.cui_call("wheel_picker", ["demo_forms_wheel_main", items, 3, {"rows": 5, "width": 120, "loop": true}])
			var idx = clampi(int(r["index"]), 0, items.size() - 1)
			view.muted("Current wheel item: " + str(items[idx]) + "(index " + str(idx) + ")")
	view.column_end()
