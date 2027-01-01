extends RefCounted

# Menu and overlay preview helper state (script instance is held long-term by the main controller)
var _alert_gen = 0
var _menu_checks = {"Bold": true, "Italic": false, "Underline": false}
var _mi_checks = {"Body Text": false, "Medium": true, "Mono Code": false}
var _menu_msg = "Click a menu button above to open a menu; selecting an item closes it automatically"
var _ctx_msg = "Right-click any file button above"
var _mbar_msg = "Click a menu bar title (or press Alt / F10) to open a dropdown menu"
var _pop_msg = "Try clicking buttons or typing inside the popover"
var _pop_auto = false
var _pop_pl_auto = false
var _pop_nest_auto = false
var _confirm_msg = "Click a trigger button, or confirm an already-open confirmation popover"
var _confirm_auto = false
var _cp_last_title = "No command executed yet"
var _sheet_side = "right"
var _sheet_pending_open = null
var _dlg_pending_open = null
var _dlg_mode_pending_open = null
var _dlg_save_msg = "Not saved yet"
var _tour_last_ev = "No tour event triggered yet"
var _toast_handles = []
var _toast_msg = "Click a button to send a toast; click the action button on a toast to trigger its callback message"
var _tour_force_step = -2


func category_name() -> String:
	return "Menus & Overlays"


func items() -> Array:
	return [
		{
			"id": "alert",
			"cat": "Menus & Overlays",
			"title": "Inline Alert",
			"method": "alert",
			"brief": "Inline banner with a tone icon and a dismiss button",
			"methods": ["alert"],
		},
		{
			"id": "tooltip",
			"cat": "Menus & Overlays",
			"title": "Tooltip",
			"method": "tooltip",
			"brief": "Help text that appears after hovering the previous component for about 0.55s",
			"methods": ["tooltip"],
		},
		{
			"id": "menu",
			"cat": "Menus & Overlays",
			"title": "Dropdown Menu",
			"method": "menu_begin",
			"brief": "Dropdown menu with a built-in trigger button, shortcuts, and icons",
			"methods": ["menu_begin", "menu_end", "menu_item", "menu_label", "menu_separator"],
		},
		{
			"id": "menu_item",
			"cat": "Menus & Overlays",
			"title": "Menu Item",
			"method": "menu_item",
			"brief": "Menu items with icons, shortcuts, checkmarks, danger style, and font styles",
			"methods": ["menu_item", "menu_label", "menu_separator", "menu_begin", "menu_end"],
		},
		{
			"id": "context_menu",
			"cat": "Menus & Overlays",
			"title": "Context Menu",
			"method": "context_menu_begin",
			"brief": "Context menu opened by right-clicking the previous component",
			"methods": ["context_menu_begin", "context_menu_end", "menu_item", "menu_label", "menu_separator"],
		},
		{
			"id": "menu_bar",
			"cat": "Menus & Overlays",
			"title": "Menu Bar",
			"method": "menu_bar_begin",
			"brief": "Desktop-style top menu bar with Alt mnemonics and arrow-key navigation",
			"methods": ["menu_bar_begin", "menu_bar_end", "menu_bar_menu_begin", "menu_bar_menu_end", "menu_item", "menu_label", "menu_separator"],
		},
		{
			"id": "popover",
			"cat": "Menus & Overlays",
			"title": "Popover",
			"method": "popover_begin",
			"brief": "General-purpose popover anchored to the previous component with open/close/toggle controls",
			"methods": ["popover_begin", "popover_end", "popover_open", "popover_close", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "popover_placements",
			"cat": "Menus & Overlays",
			"title": "Popover Placements",
			"method": "popover_begin",
			"brief": "How the 10 cui_placement positions affect popover placement",
			"methods": ["popover_begin", "popover_end", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "popover_nested",
			"cat": "Menus & Overlays",
			"title": "Nested Popover",
			"method": "popover_begin",
			"brief": "Opening a second-level popover inside a popover and closing across levels",
			"methods": ["popover_begin", "popover_end", "popover_close", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "confirm_popover",
			"cat": "Menus & Overlays",
			"title": "Confirm Popover",
			"method": "confirm_popover",
			"brief": "Lightweight inline confirmation prompt that returns true when confirmed",
			"methods": ["confirm_popover", "popover_open", "popover_toggle", "popover_is_open"],
		},
		{
			"id": "hover_card",
			"cat": "Menus & Overlays",
			"title": "Hover Card",
			"method": "hover_card_begin",
			"brief": "Rich info card that expands after hovering a component for a short delay",
			"methods": ["hover_card_begin", "hover_card_end"],
		},
		{
			"id": "dialog",
			"cat": "Menus & Overlays",
			"title": "Modal Dialog",
			"method": "dialog_begin",
			"brief": "Centered modal window with an overlay backdrop and a bottom action bar",
			"methods": ["dialog_begin", "dialog_end", "dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "dialog_modes",
			"cat": "Menus & Overlays",
			"title": "Dialog Modes",
			"method": "dialog_begin",
			"brief": "Draggable, resizable, persistent modal, and hidden close button options",
			"methods": ["dialog_begin", "dialog_end", "dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "dialog_footer",
			"cat": "Menus & Overlays",
			"title": "Dialog Footer",
			"method": "dialog_footer_begin",
			"brief": "Right-aligned dialog button row with multi-button layout examples",
			"methods": ["dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "sheet",
			"cat": "Menus & Overlays",
			"title": "Sheet",
			"method": "sheet_begin",
			"brief": "Modal drawer panel that slides in from any screen edge",
			"methods": ["sheet_begin", "sheet_end", "dialog_footer_begin", "dialog_footer_end"],
		},
		{
			"id": "command_palette",
			"cat": "Menus & Overlays",
			"title": "Command Palette",
			"method": "command_palette",
			"brief": "Spotlight-style fuzzy-search command palette with live query text",
			"methods": ["command_palette", "command_palette_query"],
		},
		{
			"id": "toast",
			"cat": "Menus & Overlays",
			"title": "Toast",
			"method": "toast",
			"brief": "Queued bottom-right notifications with action callbacks and manual dismissal",
			"methods": ["toast", "toast_action_clicked", "toast_dismiss"],
		},
		{
			"id": "tour",
			"cat": "Menus & Overlays",
			"title": "Tour",
			"method": "tour",
			"brief": "Spotlight step-by-step guide cards highlighting specific controls",
			"methods": ["tour"],
		},
		{
			"id": "veil",
			"cat": "Menus & Overlays",
			"title": "Veil",
			"method": "veil_begin",
			"brief": "Overlay container that hides sensitive content, reveals on click, and can re-hide",
			"methods": ["veil_begin", "veil_end"],
		},
	]


func docs() -> Dictionary:
	return {
		"alert": {
			"intro": "alert(title, opts) is an inline alert banner embedded in a row layout. It picks colors and a default icon from tone (or a custom icon). Returns true while the banner is still visible; with dismissible=true a close button appears at the top right. Once closed by the user, CUI remembers the dismissed state internally and keeps returning false (append \"###suffix\" to title to change its internal id and show it again).",
			"code": "var keep = cui_call(\"alert\", [\"Build failed###a1\", {\n    \"description\": \"3 compile errors; check the output panel.\",\n    \"tone\": \"danger\", \"dismissible\": true\n}])\nif not keep:\n    print(\"User dismissed this alert\")",
			"opts": [
				["args[0] (title)", "Title string; CUI hashes title for its internal id, and a ### suffix changes only the id, not the displayed text"],
				["opts.description", "Optional body text (string; only the title is shown if omitted)"],
				["opts.tone", "Tone: \"neutral\"/\"info\"/\"success\"/\"warning\"/\"danger\"/\"violet\"/\"teal\"/\"rose\"/\"accent\" or a CUI_TONE_* integer"],
				["opts.icon", "Optional icon name (e.g. \"alert\", \"circle_check\", \"bell\"); chosen automatically from tone if omitted"],
				["opts.dismissible", "Bool, default false; when true, shows a close button at the top right"],
				["Returns", "bool: true while the banner is visible; false once closed (or dismissed via its close button)"],
			],
		},
		"tooltip": {
			"intro": "tooltip(text) attaches a plain-text tooltip to the component built immediately before it. The first hover waits about 0.55s (hovering again within 0.4s of a tooltip just shown displays it immediately); text is copied up to 255 bytes and truncated on UTF-8 character boundaries. Call it immediately after building each component.",
			"code": "view.button(\"Save draft###tt_btn\")\ncui_call(\"tooltip\", [\"Save the current document as a draft; shortcut Ctrl+S\"])",
			"opts": [
				["args[0] (text)", "Tooltip string; call right after the target component, which should be an interactive control"],
				["Returns", "None (returns null)"],
			],
		},
		"menu": {
			"intro": "menu_begin(label, opts) draws its own trigger button with a dropdown arrow and manages the popup menu, returning true only while the menu is expanded (or in its exit animation). When it returns true, balance it with menu_end (or omit manual end via the auto-close stack); do not call C's menu_end when it does not return true, since this extension's menu_end performs safe pairing checks. Inside the menu, use menu_item for options, menu_label for group headings, and menu_separator for dividers. Selecting any menu_item closes all popups and returns true.",
			"code": "if cui_call(\"menu_begin\", [\"File\", {\"width\": 220, \"variant\": \"secondary\"}]):\n    if cui_call(\"menu_item\", [\"New\", {\"icon\": \"plus\", \"shortcut\": \"Ctrl+N\"}]):\n        print(\"New\")\n    cui_call(\"menu_separator\")\n    cui_call(\"menu_label\", [\"Danger zone\"])\n    if cui_call(\"menu_item\", [\"Delete all\", {\"icon\": \"trash\", \"danger\": true}]):\n        print(\"Delete\")\ncui_call(\"menu_end\")",
			"opts": [
				["menu_begin args[0] (label)", "Trigger button text; also used to generate the internal menu id"],
				["menu_begin opts.icon / variant", "Button icon name and style (\"default\"/\"secondary\"/\"primary\"/\"outline\"/\"ghost\"/\"danger\"/\"link\")"],
				["menu_begin opts.placement / width", "Popup placement (default bottom_start) and panel width in pixels (0 means at least as wide as the button)"],
				["menu_begin opts.icon_only", "When true, draws only an icon button (ellipsis by default, or icon if specified), with label used as the tooltip"],
				["menu_end", "No arguments; safely closes the top menu scope on the stack and returns whether it actually closed one"],
				["menu_label(text)", "Small gray group heading; menu_separator() draws a horizontal divider (neither returns a value)"],
				["Returns", "menu_begin returns bool (true when menu content is open); menu_item returns bool (clicked or activated with Enter this frame)"],
			],
		},
		"menu_item": {
			"intro": "menu_item(label, opts) is a clickable row inside a menu. Besides menu/popover/context_menu/menu_bar_menu popups, it can also be placed directly in a regular container to render a static menu list. Supports a leading icon, trailing shortcut text, checked checkmark, danger red styling, disabled state, and font / text_size font preview styles. Returns true when selected this frame.",
			"code": "# Inside a popover or a regular container:\nif cui_call(\"menu_item\", [\"Bold\", {\"checked\": bold_on, \"icon\": \"pencil\", \"shortcut\": \"Ctrl+B\"}]):\n    bold_on = not bold_on\ncui_call(\"menu_item\", [\"Delete file\", {\"danger\": true, \"icon\": \"trash\"}])\ncui_call(\"menu_item\", [\"No permission\", {\"disabled\": true, \"icon\": \"lock\"}])",
			"opts": [
				["args[0] (label)", "Menu item text; used to generate the item's internal id"],
				["opts.icon / shortcut", "Left icon name and right shortcut hint text (e.g. \"Ctrl+S\")"],
				["opts.checked", "Bool; when true, draws a checkmark at the right edge"],
				["opts.danger / disabled", "Bool: danger uses red text and highlight; disabled disables input and lowers opacity"],
				["opts.font / text_size", "Font role: \"body\"/\"medium\"/\"display\"/\"mono\" (or 0..4); text_size is point size (row height grows automatically when >0)"],
				["Returns", "bool: whether clicked or activated with Enter while highlighted this frame (always false when disabled)"],
			],
		},
		"context_menu": {
			"intro": "context_menu_begin(id) detects a right-click on the previous component and pops up a floating context menu at the mouse position. It must be called immediately after the target component (no other controls in between), returns true only while the menu is open, and requires context_menu_end when true. Inside the menu, use menu_item / menu_label / menu_separator as usual.",
			"code": "view.button(\"report.pdf (right-click me)\", {\"width\": 220})\nif cui_call(\"context_menu_begin\", [\"file_ctx\"]):\n    cui_call(\"menu_item\", [\"Open\", {\"icon\": \"folder\"}])\n    cui_call(\"menu_item\", [\"Copy path\", {\"icon\": \"copy\", \"shortcut\": \"Ctrl+C\"}])\n    cui_call(\"menu_separator\")\n    cui_call(\"menu_item\", [\"Delete\", {\"icon\": \"trash\", \"danger\": true}])\ncui_call(\"context_menu_end\")",
			"opts": [
				["args[0] (id)", "Unique context menu id (internal popup id hashes this id with a fixed salt; cannot be opened with plain popover_open)"],
				["Anchor requirement", "Call immediately after the target interactive component; opens on right-click, closes on Esc or outside click"],
				["context_menu_end", "No arguments; safely closes the current context_menu scope and returns bool"],
				["Returns", "context_menu_begin returns bool: true when menu content is open, which is the only time context_menu_end is needed"],
			],
		},
		"menu_bar": {
			"intro": "menu_bar_begin(id, opts) starts a horizontal menu bar containing dropdown menus defined by menu_bar_menu_begin(label, opts), and is closed with menu_bar_end. Supports clicking titles to switch, hovering adjacent menus while open, Alt+letter mnemonics, F10 activation, and arrow-key/Enter/Esc keyboard navigation. menu_bar_menu_begin returns true only while its menu is expanded; pair it with menu_bar_menu_end when true.",
			"code": "cui_call(\"menu_bar_begin\", [\"main_bar\", {\"no_border\": false}])\nif cui_call(\"menu_bar_menu_begin\", [\"File\", {\"mnemonic\": \"F\", \"width\": 200}]):\n    if cui_call(\"menu_item\", [\"New file\", {\"shortcut\": \"Ctrl+N\", \"icon\": \"file\"}]):\n        print(\"new\")\ncui_call(\"menu_bar_menu_end\")\nif cui_call(\"menu_bar_menu_begin\", [\"View\"]):\n    cui_call(\"menu_item\", [\"Show line numbers\", {\"checked\": true}])\ncui_call(\"menu_bar_menu_end\")\ncui_call(\"menu_bar_end\")",
			"opts": [
				["menu_bar_begin args[0] (id)", "Menu bar id string (internally push_id'd as the id scope for child menus)"],
				["menu_bar opts.no_border", "Bool; when true, removes the bottom border line of the menu bar"],
				["menu_bar_menu_begin args[0] (label)", "Title text on the menu bar, e.g. \"File\""],
				["menu_bar_menu opts.mnemonic", "Alt mnemonic letter (single-char string like \"F\" or an ASCII code integer); defaults to the first pressable character of the title"],
				["menu_bar_menu opts.width / disabled", "Popup panel width in pixels (default minimum 180) and whether the menu is disabled"],
				["Return value & pairing", "menu_bar_begin returns true (always pair with menu_bar_end); menu_bar_menu_begin returns bool, pair with menu_bar_menu_end when true"],
			],
		},
		"popover": {
			"intro": "popover_begin(id, opts) is a general-purpose popover anchored next to the previous component; it does not draw its own trigger button. Call it immediately after the anchor component, and create/open the popup first via popover_open / popover_toggle (or an initial popover_close) for it to appear. When it returns true, build content and balance with popover_end; clicking outside, pressing Esc, or calling popover_close closes it. open/toggle/close/is_open must be called in the same id scope (same nesting level).",
			"code": "if view.button(\"Open popover\"):\n    cui_call(\"popover_toggle\", [\"demo_pop\"])\nif cui_call(\"popover_begin\", [\"demo_pop\", {\"placement\": \"bottom_start\", \"width\": 280}]):\n    view.label(\"Popover content\")\n    if view.button(\"Close inside\"):\n        cui_call(\"popover_close\", [\"demo_pop\"])\ncui_call(\"popover_end\")\nprint(\"Is open: \", cui_call(\"popover_is_open\", [\"demo_pop\"]))",
			"opts": [
				["popover_begin args[0] (id)", "Popover name id; shared with open/close/toggle/is_open within the same id scope"],
				["opts.placement / width", "placement string (default \"bottom_start\") and width in pixels (0 means auto-fit, at least as wide as the anchor)"],
				["opts.pad / gap", "Padding (default 16 when <=0) and spacing between child controls (default 10 when <=0)"],
				["popover_open / popover_close / popover_toggle", "Each takes one id string argument to open/close/toggle and returns null; open can also create a popover not yet opened in the same scope"],
				["popover_is_open(id)", "Returns bool: whether the popover for this id is currently open (false during exit animation once marked closed)"],
				["Return value & pairing", "popover_begin returns bool; only on true is an internal scope pushed and popover_end required (call explicitly or rely on auto-close)"],
			],
		},
		"popover_placements": {
			"intro": "The cui_placement enum has 10 positions: bottom_start, bottom, bottom_end (bottom side), top_start, top, top_end (top side), and right_start, left_start, right, left (left/right sides and start/end alignment). Placing each popover_begin right after its placement button lets you compare where each position lands relative to the anchor button.",
			"code": "if view.button(\"Right start aligned\"):\n    cui_call(\"popover_toggle\", [\"p_right_start\"])\nif cui_call(\"popover_begin\", [\"p_right_start\", {\"placement\": \"right_start\", \"width\": 240}]):\n    view.label(\"Content for right_start\")\ncui_call(\"popover_end\")",
			"opts": [
				["placement options", "\"bottom_start\"(0), \"bottom\"(1), \"bottom_end\"(2), \"top_start\"(3), \"top\"(4), \"top_end\"(5), \"right_start\"(6), \"left_start\"(7), \"right\"(8), \"left\"(9), or pass the integer directly"],
				["Preview note", "Click any placement button to toggle its popover; keep only a few open at once for easier comparison"],
			],
		},
		"popover_nested": {
			"intro": "A popover can declare and open another popover inside its block for cascading menus or multi-level help. The outer popover_begin pushes its own id scope; inner popover_begin / popover_toggle calls made at the same nesting level match it. CUI's popover_close / popover_is_open / popover_toggle can also look upward by id name among currently built popovers, so a second-level popover can close an outer popover directly.",
			"code": "# Inside the outer popover_begin block:\nif view.button(\"Open second-level popover\"):\n    cui_call(\"popover_toggle\", [\"inner_pop\"])\nif cui_call(\"popover_begin\", [\"inner_pop\", {\"placement\": \"right_start\"}]):\n    if view.button(\"Close both levels\"):\n        cui_call(\"popover_close\", [\"inner_pop\"])\n        cui_call(\"popover_close\", [\"outer_pop\"])\ncui_call(\"popover_end\")",
			"opts": [
				["Inner and outer ids", "Keep the inner id consistent within the same outer block; to close an outer popover, use the id string from its declaration"],
				["placement tip", "For second-level popovers, \"right_start\" or \"left_start\" are commonly used to avoid covering the first level"],
			],
		},
		"confirm_popover": {
			"intro": "confirm_popover(id, opts) is a self-contained (begin/end internally) confirmation bubble: title + optional description + cancel/confirm buttons. It does not draw its own trigger button; open the popover with the same id via a button calling popover_toggle(id) (or popover_open(id)), then call confirm_popover immediately after the trigger button. Returns true when the user clicks confirm or presses Enter this frame, and automatically closes the bubble.",
			"code": "if view.button(\"Delete project\", {\"variant\": \"danger\"}):\n    cui_call(\"popover_toggle\", [\"del_confirm\"])\nif cui_call(\"confirm_popover\", [\"del_confirm\", {\n    \"title\": \"Delete this project?\", \"description\": \"This cannot be undone once deleted.\",\n    \"confirm_label\": \"Delete\", \"cancel_label\": \"Cancel\", \"danger\": true\n}]):\n    print(\"Delete executed\")",
			"opts": [
				["args[0] (id)", "Popover id of the confirmation bubble; call popover_toggle / popover_open with the same id to open it"],
				["opts.title / description", "Question title at the top (medium weight) and description text below it"],
				["opts.confirm_label / cancel_label", "Button labels; default to \"Confirm\" and \"Cancel\" respectively"],
				["opts.danger", "When true, the confirm button uses the danger red style"],
				["opts.placement", "Popup position relative to the trigger button, default bottom_start"],
				["Returns", "bool: true when confirmed this frame; cancel, outside click, Esc, or confirming all close the bubble"],
			],
		},
		"hover_card": {
			"intro": "hover_card_begin(id, opts) provides a rich hover card for the previous component: it pops up automatically after the mouse rests on the anchor control for delay seconds (default 0.45s), stays open while the pointer moves onto the card, and closes about 0.2s after leaving both. Clicking the anchor button or closing manually after leaving suppresses reopening until the mouse leaves the anchor. Build content and pair hover_card_end only when it returns true.",
			"code": "view.link(\"View author profile\")\nif cui_call(\"hover_card_begin\", [\"author_card\", {\"delay\": 0.4, \"width\": 280}]):\n    view.label(\"Lin Xiao @linxiao\")\n    view.secondary(\"Works on design systems and frontend infrastructure\")\ncui_call(\"hover_card_end\")",
			"opts": [
				["args[0] (id)", "Unique hover card id string"],
				["opts.delay", "Hover trigger delay in seconds (uses default 0.45 when <=0)"],
				["opts.width / placement", "Card width in pixels (default 300 when <=0) and placement (default bottom_start)"],
				["Returns", "bool: true while card content should be built (including exit transition); an internal scope is pushed then and hover_card_end is safe"],
			],
		},
		"dialog": {
			"intro": "dialog_begin(title, open_default, opts) is a centered modal dialog with a fullscreen backdrop. The open boolean pointer is held by persistent bstate inside the extension: args[1] is only the initial value on first creation, after which CUI writes it back on user close actions (Esc, top-right x, clicking the backdrop). The title also seeds CUI's internal id; append \"###key\" to title when you need multiple dialogs with the same title. When it returns true, the content scope is open and pushed on the auto-close stack; pair with dialog_end.",
			"code": "var opts = {\"width\": 440, \"description\": \"Edit the project name and description.\", \"key\": \"settings_dialog_open\"}\n# Open once when an external button is clicked: if open_clicked: opts[\"set_open\"] = true\nif cui_call(\"dialog_begin\", [\"Project settings\", true, opts]):\n    view.label(\"Dialog body text\")\n    if cui_call(\"dialog_footer_begin\"):\n        if view.button(\"Close\"):\n            # Close on the next frame via opts[\"set_open\"] = false\n            pass\n    cui_call(\"dialog_footer_end\")\ncui_call(\"dialog_end\")\nvar is_open = view.get_ui_state(\"settings_dialog_open\", true)",
			"opts": [
				["args[0] (title)", "Dialog title (draws the title at the top and a close button at the top right)"],
				["args[1] (open_default)", "Initial bool for the persistent open state (default false)"],
				["opts.description / width", "Description text below the title and panel width (default 440 when <=0)"],
				["opts.no_close_button", "Hides the top-right x close button (Esc and outside click still work when not persistent)"],
				["opts.persistent", "When true, neither Esc nor clicking the outer backdrop closes the dialog"],
				["opts.draggable / resizable", "Allow dragging the title bar to move / resizing from edges and corners"],
				["State key & opts.key / set_open", "Default bstate key is \"dialog_open:\" + title (override with opts.key); opts.set_open true/false forces open state for the current frame; read back via get_ui_state(key)"],
				["Return value & pairing", "Returns bool: true means dialog content is open and push_scope was called; on false nothing is pushed, and the extension's dialog_end checks pop_scope so C end is never called unbalanced"],
			],
		},
		"dialog_modes": {
			"intro": "Combining opts turns the same dialog_begin into a movable window, a resizable panel, or a forced-choice modal. draggable makes the title bar a drag handle (keeping the dialog within the window), resizable allows edge resizing and clips overflowing content, and persistent blocks closing via Esc and backdrop clicks.",
			"code": "var opts = {\n    \"draggable\": true, \"resizable\": true,\n    \"persistent\": true, \"no_close_button\": false,\n    \"width\": 480, \"key\": \"mode_dlg_open\"\n}\nif cui_call(\"dialog_begin\", [\"Draggable resizable panel\", true, opts]):\n    view.text(\"Drag the title bar to move me; drag the edges to resize me.\")\ncui_call(\"dialog_end\")",
			"opts": [
				["opts.draggable", "Default false; when true, hold the title bar with the mouse to move the dialog"],
				["opts.resizable", "Default false; when true, shows edge resize handles and clips content to size"],
				["opts.persistent / no_close_button", "Used together to build workflow dialogs that can only be exited via a specific action button"],
			],
		},
		"dialog_footer": {
			"intro": "dialog_footer_begin / dialog_footer_end builds a right-aligned (justify=end) action button row with gap 8 and top margin 8. Inside a dialog, if the dialog is taller than its content, elastic space is inserted above the footer to push it to the bottom. It also works standalone in non-modal containers (without elastic filler), which is handy for card action bars.",
			"code": "if cui_call(\"dialog_footer_begin\"):\n    view.button(\"Cancel\", {\"variant\": \"ghost\"})\n    view.button(\"Save only\", {\"variant\": \"secondary\"})\n    view.button(\"Publish\", {\"variant\": \"primary\"})\ncui_call(\"dialog_footer_end\")",
			"opts": [
				["Arguments", "Neither begin nor end takes arguments"],
				["Pairing rule", "C begin returns void (extension handler returns true meaning scope entered) and always push_scope's to pair with end"],
				["Returns", "dialog_footer_begin returns true; dialog_footer_end returns whether it successfully popped the close stack and called C end"],
			],
		},
		"sheet": {
			"intro": "sheet_begin(title, open_default, opts) is a modal drawer that slides in from a screen edge. Its structure is similar to dialog, but its content area includes a scroll container. Set direction via opts.side (right default, left, bottom, top): size is panel width for left/right and panel height for top/bottom (default 400). Open state management matches dialog_begin.",
			"code": "var opts = {\"side\": \"right\", \"size\": 380, \"description\": \"Filter options\", \"key\": \"filter_sheet_open\"}\nif cui_call(\"sheet_begin\", [\"Filters\", true, opts]):\n    view.label(\"Drawer content scrolls automatically\")\ncui_call(\"sheet_end\")",
			"opts": [
				["args[0] (title) / args[1] (open_default)", "Title and initial open bool (applied when bstate is first created)"],
				["opts.side", "\"right\"(default, 0) / \"left\"(1) / \"bottom\"(2) / \"top\"(3); integers also accepted"],
				["opts.size / description", "Panel size in pixels (default 400) and description text below the title"],
				["State key & set_open", "Default bstate key is \"sheet_open:\" + title (override with opts.key); opts.set_open forces open/closed; view.get_ui_state(key) reads current open"],
				["Return value & pairing", "bool; opens content and push_scope only on true, pair with sheet_end (internal scroll container is also closed by C's sheet_end)"],
			],
		},
		"command_palette": {
			"intro": "command_palette(open_default, commands, ext_opts) is a Spotlight-style command palette: the top search box gets focus automatically and fuzzy-filters and ranks commands as you type, with Up/Down highlight, Enter to run, and Esc or backdrop click to close. It needs no begin/end; its returned dictionary includes the original selected command index index (-1 if none) and current open state. command_palette_query() returns the current search text (\"\" when closed) and must be called in the same id scope as command_palette.",
			"code": "var cmds = [\n    {\"title\": \"New File\", \"icon\": \"plus\", \"group\": \"File\", \"shortcut\": \"Ctrl+N\"},\n    {\"title\": \"Toggle Theme\", \"icon\": \"moon\", \"group\": \"View\", \"shortcut\": \"Ctrl+T\"}\n]\nvar res = cui_call(\"command_palette\", [false, cmds, {\"key\": \"app_cp_open\"}])\n# To open from an external button: temporarily put {\"set_open\": true} into the third argument\nif res[\"index\"] >= 0:\n    print(\"Command index: \", res[\"index\"], res[\"chosen_title\"])\nvar q = cui_call(\"command_palette_query\")",
			"opts": [
				["args[0] (open_default)", "Bool, initial open value when bstate is first created"],
				["args[1] (commands)", "Command array: elements are Dictionary {title, icon, group, shortcut} (a plain string is also accepted as title); count is the array length"],
				["args[2] (ext_opts) extra options", "The C function has no opts parameter, so pass a dict here: \"key\" sets the bstate key for open (default \"command_palette_open\"), \"set_open\" forces open/closed this frame"],
				["Command item fields", "title (required, searched), icon (icon name), group (section heading when search is empty; keep same group adjacent), shortcut (right-side key hint)"],
				["command_palette_query()", "No arguments; returns a string (current search text when open, \"\" when closed); also available as the query field of the command_palette return value"],
				["Returns", "command_palette returns Dictionary: {index, changed, open, query, chosen_title, state_key}; index is the original index into the commands array"],
			],
		},
		"toast": {
			"intro": "toast(title, opts) is not a static widget called every frame; each call enqueues one notification and returns an int handle. At the end of every frame (cui_end_frame), CUI automatically renders the bottom-right stack, countdown, and fade-out animation, and hovering a toast pauses its timer. For a toast with an action button, calling toast_action_clicked(handle) after the action is clicked returns true once (and resets on read).",
			"code": "# Call once inside a button click callback or frame trigger (do not call unconditionally every frame!)\nvar handle = cui_call(\"toast\", [\"Changes saved\", {\n    \"description\": \"Document synced to the cloud\", \"tone\": \"success\",\n    \"duration\": 5.0, \"action\": \"Undo\", \"show_timer\": true\n}])\n# Poll each frame whether this handle's action button was clicked:\nif cui_call(\"toast_action_clicked\", [handle]):\n    print(\"User clicked Undo\")\n# Dismiss early manually: cui_call(\"toast_dismiss\", [handle])",
			"opts": [
				["args[0] (title)", "Notification title string (copied into a fixed internal buffer)"],
				["opts.description", "Body description string"],
				["opts.tone", "Tone: neutral / info / success / warning / danger / violet / teal / rose / accent"],
				["opts.duration", "Duration in seconds: 0 (default) means 4s (or 6s when show_timer=true); negative stays until manually dismissed"],
				["opts.action / show_timer", "Optional action button label; when show_timer is true, draws a countdown bar along the bottom"],
				["Returns", "toast returns int handle (>=0); toast_action_clicked(handle) returns bool (consuming: resets after reading true once); toast_dismiss(handle) marks it closed immediately and returns null"],
			],
		},
		"tour": {
			"intro": "tour(id, steps, step_default, opts) draws a spotlight cutout overlay and step-by-step guide cards at a z-level above normal dialogs and popups. step is held in the extension's internal istate: negative hides it, 0..count-1 is the current step. When the user clicks Next/Back/Done or presses Esc, C adjusts step or sets it to -1 (finished). Call it after all target controls (once per frame), pointing steps[i].target to a target control id or passing 0 for a centered card.",
			"code": "view.button(\"Export report###tour_export\")\n# target in steps can be the control's full label string (the extension hashes it with cui_make_id in the current id scope):\nvar steps = [\n    {\"target\": \"Export report###tour_export\", \"title\": \"Export\", \"body\": \"Export to PDF in one click.\", \"placement\": \"bottom\"},\n    {\"target\": 0, \"title\": \"Welcome\", \"body\": \"When target is 0, the card is centered on screen.\"}\n]\nvar topts = {\"next_label\": \"Next\", \"back_label\": \"Back\", \"done_label\": \"Done\"}\n# On the frame an external 'Start tour' button is clicked, add topts[\"set_step\"] = 0\nvar ev = cui_call(\"tour\", [\"intro_tour\", steps, -1, topts])",
			"opts": [
				["args[0] (id) / args[1] (steps)", "Tour id string and array of step dictionaries (count is the array length)"],
				["args[2] (step_default)", "Initial step value when istate is first created: default -1 (closed); pass 0 to open directly on the first step"],
				["step field target", "Supports int cui_id, string (hashed via cui_make_id in current id scope, so a button's full label including ###id works), or target_last=true for the most recent control id; 0 means a centered card"],
				["step fields title / body / placement", "Card title, body description, and card placement relative to target (placement default bottom_start)"],
				["opts.width / padding / block_target", "Card width (default 300), spotlight padding outside cutout (default 6), and block_target=true blocks mouse clicks on controls inside the highlighted area"],
				["opts.next_label / back_label / done_label / count_format", "Button labels (default Next/Back/Done) and step count format string (default \"%d of %d\", first arg step+1, second arg total)"],
				["opts.key / set_step & return value", "istate key defaults to \"tour:\" + id + \":step\" (overridden by opts.key); opts.set_step forces step this frame; return int is this frame's CUI_TOUR_* event: 0=none, 1=next, 2=back, 3=done, 4=skipped; read current step via view.get_ui_state(key)"],
			],
		},
		"veil": {
			"intro": "veil_begin(id, revealed_default, opts) is a container overlay: content is always built normally, and while unrevealed the veil sits on top and intercepts mouse/keyboard input; clicking it reveals the content (with a transition). Note that the C return value is changed (whether a click toggled revealed this frame), not whether it is open, and the container scope is always open, so this extension's handler always pushes the veil scope and returns {\"changed\": ..., \"revealed\": ...} regardless of that return value.",
			"code": "var res = cui_call(\"veil_begin\", [\"salary_veil\", false, {\n    \"label\": \"Salary details hidden\", \"hint\": \"Click to show\", \"toggle\": true, \"radius\": 8\n}])\nview.label(\"Net pay this month: ¥28,500.00\")\ncui_call(\"veil_end\")\nif res[\"revealed\"]:\n    print(\"Currently revealed\")",
			"opts": [
				["args[0] (id) / args[1] (revealed_default)", "veil id and initial revealed bool (default false, i.e. covered)"],
				["opts.label / hint", "Main label in the center while covered and smaller hint text below it (e.g. \"Click to show\")"],
				["opts.toggle", "When true, clicking the content area after revealing covers it again (keyboard activation on the veil also toggles)"],
				["opts.radius / color / width", "Corner radius in px (default 0), veil background color (color value or token string, default muted surface), width cui_size (number/\"fill\"/\"50%\" etc.)"],
				["State key & set_revealed", "revealed is stored in bstate: default key is \"veil:\" + id + \":revealed\" (override with opts.key); use opts.set_revealed to force it this frame"],
				["Return value & pairing", "Returns Dictionary {changed, revealed, state_key}; always pair begin with veil_end (the C bool return is changed, not open state, so never skip end because of it)"],
			],
		},
	}


func _palette_commands() -> Array:
	return [
		{"title": "New File", "icon": "plus", "group": "File", "shortcut": "Ctrl+N"},
		{"title": "Open Project", "icon": "folder", "group": "File", "shortcut": "Ctrl+O"},
		{"title": "Save", "icon": "check", "group": "File", "shortcut": "Ctrl+S"},
		{"title": "Export PDF", "icon": "download", "group": "File", "shortcut": "Ctrl+E"},
		{"title": "Toggle Theme", "icon": "moon", "group": "View", "shortcut": "Ctrl+T"},
		{"title": "Search Files", "icon": "search", "group": "View", "shortcut": "Ctrl+Shift+F"},
		{"title": "Reset Zoom", "icon": "refresh", "group": "View", "shortcut": "Ctrl+0"},
		{"title": "Invite Member", "icon": "users", "group": "Collaboration", "shortcut": "Ctrl+I"},
		{"title": "Settings", "icon": "settings", "group": "System", "shortcut": "Ctrl+,"},
	]


func preview(page_id: String, view) -> void:
	match page_id:
		"alert":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("Reset dismissible alert", {"variant": "outline", "size": "sm", "icon": "refresh"}):
				_alert_gen += 1
			view.secondary("The danger alert with a close button stays hidden after clicking its x until you click Reset to change its id")
			view.row_end()
			view.box_begin({"dir": "column", "width": 560, "gap": 10, "pad_top": 6})
			view.cui_call("alert", ["Maintenance notice", {"tone": "neutral", "description": "Routine workspace maintenance runs tonight at 23:00."}])
			view.cui_call("alert", ["New version available", {"tone": "info", "icon": "info", "description": "v2.4.0 is out with performance improvements and bug fixes."}])
			view.cui_call("alert", ["Saved successfully", {"tone": "success", "description": "All changes have been synced to the server."}])
			view.cui_call("alert", ["Quota running low", {"tone": "warning", "description": "92% of this month's API call quota has been used."}])
			view.cui_call("alert", ["Low disk space###demo_mo_alert_dismiss_" + str(_alert_gen), {"tone": "danger", "description": "Less than 2 GB free; click the x on the right to dismiss this alert.", "dismissible": true}])
			view.box_end()

		"tooltip":
			view.secondary("Hold the mouse over any button or link below; the tooltip appears after about 0.55s on first hover.")
			view.gap(6)
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.button("Save draft###demo_mo_tt_b1", {"variant": "outline"})
			view.cui_call("tooltip", ["Save as draft (shortcut Ctrl+S); does not trigger publishing"])
			view.button("Icon tooltip###demo_mo_tt_b2", {"variant": "primary", "icon": "sparkles"})
			view.cui_call("tooltip", ["A theme-colored primary button; tooltip text is capped at 255 bytes"])
			view.button("Danger action###demo_mo_tt_b3", {"variant": "danger"})
			view.cui_call("tooltip", ["Danger button: confirm carefully before proceeding"])
			view.link("View help link")
			view.cui_call("tooltip", ["tooltip can also be placed right after a link"])
			view.row_end()

		"menu":
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			if view.cui_call("menu_begin", ["File", {"width": 220}]):
				if view.cui_call("menu_item", ["New file", {"icon": "plus", "shortcut": "Ctrl+N"}]):
					_menu_msg = "Selected: New file"
				if view.cui_call("menu_item", ["Open...", {"icon": "folder", "shortcut": "Ctrl+O"}]):
					_menu_msg = "Selected: Open file"
				view.cui_call("menu_separator")
				view.cui_call("menu_label", ["Export format"])
				if view.cui_call("menu_item", ["Export as PDF", {"icon": "download", "shortcut": "Ctrl+E"}]):
					_menu_msg = "Selected: Export as PDF"
				if view.cui_call("menu_item", ["Export as image", {"icon": "image"}]):
					_menu_msg = "Selected: Export as image"
			view.cui_call("menu_end")
			if view.cui_call("menu_begin", ["Edit", {"width": 210, "variant": "outline"}]):
				for key in _menu_checks.keys():
					var on = bool(_menu_checks[key])
					var mopts = {"checked": on, "shortcut": "Alt+" + key.left(1)}
					if view.cui_call("menu_item", [key + "###demo_mo_mchk_" + key, mopts]):
						_menu_checks[key] = not on
						_menu_msg = "Toggled check: " + key
			view.cui_call("menu_end")
			if view.cui_call("menu_begin", ["Actions", {"width": 200, "variant": "primary", "placement": "bottom_end"}]):
				if view.cui_call("menu_item", ["Star project", {"icon": "star"}]):
					_menu_msg = "Starred current project"
				if view.cui_call("menu_item", ["Not available yet", {"icon": "lock", "disabled": true}]):
					_menu_msg = "This should never appear"
				view.cui_call("menu_separator")
				if view.cui_call("menu_item", ["Delete project", {"icon": "trash", "danger": true, "shortcut": "Del"}]):
					_menu_msg = "Selected: Delete project (danger style)"
			view.cui_call("menu_end")
			if view.cui_call("menu_begin", ["More", {"icon": "ellipsis", "icon_only": true, "width": 200, "placement": "bottom_end"}]):
				if view.cui_call("menu_item", ["Copy link", {"icon": "copy"}]):
					_menu_msg = "Link copied"
				if view.cui_call("menu_item", ["Share", {"icon": "external_link"}]):
					_menu_msg = "Share clicked"
			view.cui_call("menu_end")
			view.row_end()
			view.secondary(_menu_msg)

		"menu_item":
			view.row_begin({"width": 580, "gap": 24, "align": "start"})
			view.box_begin({"dir": "column", "width": 310, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 8, "gap": 2})
			view.cui_call("menu_label", ["Text styles (click directly to toggle check)"])
			for item_pair in [["Body Text", "body", 14.0], ["Medium", "medium", 15.0], ["Mono Code", "mono", 14.0]]:
				var label_s = str(item_pair[0])
				var checked_v = bool(_mi_checks.get(label_s, false))
				var iopts = {"checked": checked_v, "font": str(item_pair[1]), "text_size": float(item_pair[2]), "icon": "file"}
				if view.cui_call("menu_item", [label_s, iopts]):
					_mi_checks[label_s] = not checked_v
			view.cui_call("menu_separator")
			view.cui_call("menu_label", ["States and shortcuts"])
			view.cui_call("menu_item", ["Regular item", {"icon": "file", "shortcut": "Ctrl+P"}])
			view.cui_call("menu_item", ["Locked (no permission)", {"icon": "lock", "disabled": true, "shortcut": "Ctrl+L"}])
			view.cui_call("menu_item", ["Delete permanently", {"icon": "trash", "danger": true, "shortcut": "Shift+Del"}])
			view.box_end()
			view.column_begin({"width": 230, "gap": 8})
			view.label("menu_item features")
			view.muted("The left list renders directly inside a regular card without a menu popup.")
			view.muted("Supports icon, shortcut, checked, danger, disabled, font, text_size.")
			view.muted("Selecting an item does not auto-close a popup here; the caller manages state toggles.")
			view.column_end()
			view.row_end()

		"context_menu":
			view.secondary("Right-click any file button below and the menu pops up at the mouse position.")
			view.gap(8)
			var files = [["Report.pdf", "file"], ["Design.png", "image"], ["Documents", "folder"]]
			view.row_begin({"width": 560, "gap": 14})
			for f in files:
				var fname = str(f[0])
				view.button(fname + "###demo_mo_ctx_" + fname, {"icon": str(f[1]), "width": 165, "variant": "outline"})
				if view.cui_call("context_menu_begin", ["demo_mo_ctx_menu_" + fname]):
					view.cui_call("menu_label", [fname])
					if view.cui_call("menu_item", ["Open", {"icon": "folder_open", "shortcut": "Enter"}]):
						_ctx_msg = "Context menu: Open " + fname
					if view.cui_call("menu_item", ["Copy path", {"icon": "copy", "shortcut": "Ctrl+C"}]):
						_ctx_msg = "Context menu: Copy path of " + fname
					if view.cui_call("menu_item", ["Rename", {"icon": "pencil", "shortcut": "F2"}]):
						_ctx_msg = "Context menu: Rename " + fname
					view.cui_call("menu_separator")
					if view.cui_call("menu_item", ["Move to trash", {"icon": "trash", "danger": true}]):
						_ctx_msg = "Context menu: Delete " + fname
				view.cui_call("context_menu_end")
			view.row_end()
			view.gap(6)
			view.secondary(_ctx_msg)

		"menu_bar":
			view.box_begin({"dir": "column", "width": 580, "gap": 10})
			view.cui_call("menu_bar_begin", ["demo_mo_mbar_main", {"no_border": false}])
			if view.cui_call("menu_bar_menu_begin", ["File", {"mnemonic": "F", "width": 210}]):
				if view.cui_call("menu_item", ["New", {"icon": "plus", "shortcut": "Ctrl+N"}]):
					_mbar_msg = "Menu bar: File -> New"
				if view.cui_call("menu_item", ["Open", {"icon": "folder", "shortcut": "Ctrl+O"}]):
					_mbar_msg = "Menu bar: File -> Open"
				view.cui_call("menu_separator")
				if view.cui_call("menu_item", ["Exit", {"icon": "log_out", "shortcut": "Alt+F4"}]):
					_mbar_msg = "Menu bar: File -> Exit"
			view.cui_call("menu_bar_menu_end")
			if view.cui_call("menu_bar_menu_begin", ["Edit", {"mnemonic": "E", "width": 200}]):
				if view.cui_call("menu_item", ["Undo", {"shortcut": "Ctrl+Z"}]):
					_mbar_msg = "Menu bar: Edit -> Undo"
				if view.cui_call("menu_item", ["Redo", {"shortcut": "Ctrl+Y", "disabled": true}]):
					pass
				view.cui_call("menu_label", ["Editing helpers"])
				if view.cui_call("menu_item", ["Word wrap", {"checked": true}]):
					_mbar_msg = "Menu bar: Edit -> Word wrap"
			view.cui_call("menu_bar_menu_end")
			if view.cui_call("menu_bar_menu_begin", ["View", {"width": 200}]):
				if view.cui_call("menu_item", ["Dark mode", {"icon": "moon"}]):
					_mbar_msg = "Menu bar: View -> Dark mode"
				if view.cui_call("menu_item", ["Fullscreen", {"shortcut": "F11"}]):
					_mbar_msg = "Menu bar: View -> Fullscreen"
			view.cui_call("menu_bar_menu_end")
			if view.cui_call("menu_bar_menu_begin", ["Help", {"disabled": false, "width": 180}]):
				if view.cui_call("menu_item", ["Docs", {"icon": "file"}]):
					_mbar_msg = "Menu bar: Help -> Docs"
				if view.cui_call("menu_item", ["About", {"icon": "info"}]):
					_mbar_msg = "Menu bar: Help -> About"
			view.cui_call("menu_bar_menu_end")
			view.cui_call("menu_bar_end")
			view.secondary(_mbar_msg)
			view.muted("Supports clicking, Alt+letter mnemonics, F10, and Left/Right arrow keys; hovering other titles while open switches automatically.")
			view.box_end()

		"popover":
			var pop_id = "demo_mo_pop_basic"
			if view.button("Toggle popover", {"icon": "sparkles", "variant": "primary"}):
				view.cui_call("popover_toggle", [pop_id])
			if not _pop_auto:
				view.cui_call("popover_open", [pop_id])
				_pop_auto = true
			if view.cui_call("popover_begin", [pop_id, {"placement": "bottom_start", "width": 320, "pad": 16, "gap": 10}]):
				view.label("Quick edit info")
				view.muted("This popover floats above the UI without pushing nearby controls around.")
				view.input("demo_mo_pop_input", {"label": "Note name", "placeholder": "Type anything...", "width": 270})
				view.row_begin({"gap": 8})
				if view.button("Apply###demo_mo_pop_apply", {"size": "sm", "variant": "primary"}):
					_pop_msg = "Clicked the Apply button inside the popover"
				if view.button("Close (popover_close)###demo_mo_pop_cls", {"size": "sm", "variant": "outline"}):
					view.cui_call("popover_close", [pop_id])
				view.row_end()
			view.cui_call("popover_end")
			view.gap(10)
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("popover_open", {"variant": "outline", "size": "sm"}):
				view.cui_call("popover_open", [pop_id])
			if view.button("popover_close", {"variant": "outline", "size": "sm"}):
				view.cui_call("popover_close", [pop_id])
			if view.button("popover_toggle", {"variant": "outline", "size": "sm"}):
				view.cui_call("popover_toggle", [pop_id])
			view.row_end()
			var open_now = view.cui_call("popover_is_open", [pop_id])
			view.secondary("popover_is_open = " + str(open_now) + " | " + _pop_msg)

		"popover_placements":
			view.secondary("Click any placement button below to open its popover at that position relative to the button (bottom_start example is open by default).")
			var placements = ["bottom_start", "bottom", "bottom_end", "top_start", "top", "top_end", "right_start", "right", "left_start", "left"]
			for row_i in range(2):
				view.row_begin({"width": 600, "gap": 8})
				for col_i in range(5):
					var pl = str(placements[row_i * 5 + col_i])
					var pid = "demo_mo_pl_" + pl
					view.button(pl, {"width": 110, "size": "sm", "variant": "outline" if pl != "bottom_start" else "secondary"})
					if not _pop_pl_auto and pl == "bottom_start":
						view.cui_call("popover_open", [pid])
					if view.cui_call("popover_begin", [pid, {"placement": pl, "width": 230}]):
						view.label("placement: " + pl)
						view.muted("Anchored to the trigger button; press Esc or click outside to close")
					view.cui_call("popover_end")
				view.row_end()
			_pop_pl_auto = true

		"popover_nested":
			var outer_id = "demo_mo_pop_outer"
			var inner_id = "demo_mo_pop_inner"
			if view.button("Open outer popover", {"variant": "primary", "icon": "folder"}):
				view.cui_call("popover_toggle", [outer_id])
			if not _pop_nest_auto:
				view.cui_call("popover_open", [outer_id])
				_pop_nest_auto = true
			if view.cui_call("popover_begin", [outer_id, {"placement": "bottom_start", "width": 310}]):
				view.label("First-level popover")
				view.muted("The inner popover is declared inside this block, in the outer popover's id scope.")
				if view.button("Open second-level popover###demo_mo_pop_nest_btn", {"variant": "secondary", "size": "sm"}):
					view.cui_call("popover_toggle", [inner_id])
				if view.cui_call("popover_begin", [inner_id, {"placement": "right_start", "width": 230}]):
					view.label("Second-level popover")
					if view.button("Close both popovers", {"variant": "danger", "size": "sm"}):
						view.cui_call("popover_close", [inner_id])
						view.cui_call("popover_close", [outer_id])
				view.cui_call("popover_end")
			view.cui_call("popover_end")
			view.gap(8)
			var o_open = view.cui_call("popover_is_open", [outer_id])
			var i_open = view.cui_call("popover_is_open", [inner_id])
			view.secondary("outer is_open = %s | inner is_open = %s" % [str(o_open), str(i_open)])

		"confirm_popover":
			view.box_begin({"dir": "column", "width": 560, "gap": 14, "align": "start"})
			if view.button("Delete project (danger)###demo_mo_cpop_btn1", {"variant": "danger", "icon": "trash"}):
				view.cui_call("popover_toggle", ["demo_mo_cpop_del"])
			if not _confirm_auto:
				view.cui_call("popover_open", ["demo_mo_cpop_del"])
				_confirm_auto = true
			if view.cui_call("confirm_popover", ["demo_mo_cpop_del", {"title": "Delete this project?", "description": "The 12 files inside this project will also be removed permanently.", "confirm_label": "Delete", "cancel_label": "Keep", "danger": true, "placement": "bottom_start"}]):
				_confirm_msg = "Result: user clicked confirm delete (executed)"
			if view.button("Reset filters###demo_mo_cpop_btn2", {"variant": "outline", "icon": "filter"}):
				view.cui_call("popover_toggle", ["demo_mo_cpop_reset"])
			if view.cui_call("confirm_popover", ["demo_mo_cpop_reset", {"title": "Reset all filters?", "confirm_label": "Reset", "cancel_label": "Cancel", "placement": "bottom_start"}]):
				_confirm_msg = "Result: filters have been reset"
			view.box_end()
			view.secondary(_confirm_msg)

		"hover_card":
			view.secondary("Hover over a button below for a moment and the card opens automatically; moving onto the card keeps it open.")
			view.gap(8)
			view.row_begin({"width": 580, "gap": 16, "align": "start"})
			view.button("Member: Lin Xiao", {"variant": "outline", "icon": "user"})
			if view.cui_call("hover_card_begin", ["demo_mo_hc_user", {"placement": "bottom_start", "width": 280, "delay": 0.35}]):
				view.label("Lin Xiao @linxiao")
				view.muted("Senior product designer · Shanghai")
				view.text("Works on design systems, component guidelines, and brand visuals.", {"size": 12, "width": "fill", "color": "text_secondary"})
				view.badge("Online & collaborating", {"tone": "success", "size": "sm"})
			view.cui_call("hover_card_end")
			view.button("API docs v2.4", {"variant": "outline", "icon": "file"})
			if view.cui_call("hover_card_begin", ["demo_mo_hc_doc", {"placement": "bottom", "width": 270, "delay": 0.15}]):
				view.label("API Reference v2.4")
				view.muted("Default delay lowered to 0.15s for a quicker preview.")
				view.code("GET /api/v2/projects")
			view.cui_call("hover_card_end")
			view.button("Slow preview (0.9s)", {"variant": "ghost"})
			if view.cui_call("hover_card_begin", ["demo_mo_hc_slow", {"placement": "top_start", "width": 250, "delay": 0.9}]):
				view.label("Slow-trigger card")
				view.muted("delay is set to 0.9s, so hover a little longer.")
			view.cui_call("hover_card_end")
			view.row_end()

		"dialog":
			view.row_begin({"width": 560, "gap": 10})
			if view.button("Open / Reset demo###demo_mo_dlg_open", {"variant": "primary", "icon": "folder"}):
				_dlg_pending_open = true
			if view.button("Close programmatically###demo_mo_dlg_close", {"variant": "outline"}):
				_dlg_pending_open = false
			view.row_end()
			view.gap(8)
			var d_opts = {"description": "Edit basic project info. Close with Esc, clicking outside the backdrop, or the top-right x.", "width": 460, "key": "demo_mo_dialog:open"}
			if _dlg_pending_open != null:
				d_opts["set_open"] = _dlg_pending_open
				_dlg_pending_open = null
			if view.cui_call("dialog_begin", ["Project settings###demo_mo_dlg_main", true, d_opts]):
				view.input("demo_mo_dlg_name", {"label": "Project name", "placeholder": "e.g. Website revamp", "width": 380})
				view.text(_dlg_save_msg, {"size": 12, "color": "text_secondary"})
				if view.cui_call("dialog_footer_begin"):
					if view.button("Cancel###demo_mo_dlg_cancel", {"variant": "ghost"}):
						_dlg_pending_open = false
					if view.button("Save###demo_mo_dlg_ok", {"variant": "primary"}):
						_dlg_save_msg = "Project settings saved!"
						_dlg_pending_open = false
				view.cui_call("dialog_footer_end")
			view.cui_call("dialog_end")
			view.gap(6)
			var cur_open = view.get_ui_state("demo_mo_dialog:open", true)
			view.secondary("Current persistent open state (bstate key demo_mo_dialog:open): %s" % str(cur_open))

		"dialog_modes":
			view.row_begin({"width": 560, "gap": 10})
			if view.button("Open / Reset demo###demo_mo_dm_open", {"variant": "primary"}):
				_dlg_mode_pending_open = true
			view.secondary("You can also reopen it here after closing; toggling the options inside the open dialog is recommended")
			view.row_end()
			var dm_drag = view.get_ui_state("demo_mo_dm_drag", true)
			var dm_resz = view.get_ui_state("demo_mo_dm_resz", true)
			var dm_pers = view.get_ui_state("demo_mo_dm_pers", false)
			var dm_noc = view.get_ui_state("demo_mo_dm_noclose", false)
			var d_opts = {
				"description": "Toggle options inside the dialog to try dragging, resizing, and persistent behavior live.",
				"width": 500,
				"key": "demo_mo_dialog_modes:open",
				"draggable": dm_drag,
				"resizable": dm_resz,
				"persistent": dm_pers,
				"no_close_button": dm_noc,
			}
			if _dlg_mode_pending_open != null:
				d_opts["set_open"] = _dlg_mode_pending_open
				_dlg_mode_pending_open = null
			if view.cui_call("dialog_begin", ["Behavior modes playground###demo_mo_dm_main", true, d_opts]):
				dm_drag = view.checkbox("demo_mo_dm_drag", "draggable: hold title bar to drag", true)
				dm_resz = view.checkbox("demo_mo_dm_resz", "resizable: resize from edges or corners", true)
				dm_pers = view.checkbox("demo_mo_dm_pers", "persistent: block Esc and outside click close", false)
				dm_noc = view.checkbox("demo_mo_dm_noclose", "no_close_button: hide top-right x button", false)
				view.secondary("If persistent is on and x is hidden, use the Force close button at the bottom to exit.")
				if view.cui_call("dialog_footer_begin"):
					if view.button("Force close###demo_mo_dm_force", {"variant": "primary"}):
						_dlg_mode_pending_open = false
				view.cui_call("dialog_footer_end")
			view.cui_call("dialog_end")

		"dialog_footer":
			view.secondary("The cards below render right-aligned button rows with dialog_footer_begin/end directly in the page; click buttons to test callbacks.")
			view.box_begin({"dir": "column", "width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 14, "gap": 10})
			view.label("Example 1: Standard confirm / cancel")
			view.muted("The most common two-button footer: secondary cancel on the left, primary confirm on the right.")
			if view.cui_call("dialog_footer_begin"):
				if view.button("Cancel###demo_mo_ft1_c", {"variant": "outline"}):
					_dlg_save_msg = "Clicked Example 1: Cancel"
				if view.button("OK###demo_mo_ft1_o", {"variant": "primary"}):
					_dlg_save_msg = "Clicked Example 1: OK"
			view.cui_call("dialog_footer_end")
			view.box_end()
			view.gap(10)
			view.box_begin({"dir": "column", "width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 14, "gap": 10})
			view.label("Example 2: Multi-step action (three buttons)")
			if view.cui_call("dialog_footer_begin"):
				if view.button("Discard changes###demo_mo_ft2_d", {"variant": "ghost"}):
					_dlg_save_msg = "Clicked Example 2: Discard changes"
				if view.button("Save draft###demo_mo_ft2_s", {"variant": "secondary"}):
					_dlg_save_msg = "Clicked Example 2: Save draft"
				if view.button("Publish now###demo_mo_ft2_p", {"variant": "primary", "icon": "arrow_right"}):
					_dlg_save_msg = "Clicked Example 2: Publish now"
			view.cui_call("dialog_footer_end")
			view.box_end()
			view.gap(10)
			view.box_begin({"dir": "column", "width": 560, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 14, "gap": 10})
			view.label("Example 3: Danger confirmation")
			if view.cui_call("dialog_footer_begin"):
				if view.button("Keep files###demo_mo_ft3_c", {"variant": "outline"}):
					_dlg_save_msg = "Files kept"
				if view.button("Delete permanently###demo_mo_ft3_d", {"variant": "danger", "icon": "trash"}):
					_dlg_save_msg = "Clicked Delete permanently (danger button)"
			view.cui_call("dialog_footer_end")
			view.box_end()
			view.secondary("Last action: " + _dlg_save_msg)

		"sheet":
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			for pair in [["right", "Right"], ["left", "Left"], ["bottom", "Bottom"], ["top", "Top"]]:
				var side_key = str(pair[0])
				if view.button(str(pair[1]), {"size": "sm", "variant": "secondary" if _sheet_side == side_key else "outline"}):
					_sheet_side = side_key
					_sheet_pending_open = true
			if view.button("Open / Reset demo###demo_mo_sh_open", {"size": "sm", "variant": "primary"}):
				_sheet_pending_open = true
			view.row_end()
			view.gap(8)
			var s_opts = {"side": _sheet_side, "size": 340, "description": "Click direction buttons inside to switch the slide-in edge live.", "key": "demo_mo_sheet:open"}
			if _sheet_pending_open != null:
				s_opts["set_open"] = _sheet_pending_open
				_sheet_pending_open = null
			if view.cui_call("sheet_begin", ["Filters & details drawer###demo_mo_sh_main", true, s_opts]):
				view.label("Current side: " + _sheet_side)
				view.row_begin({"width": 280, "gap": 6, "wrap": true})
				for pair2 in [["right", "R"], ["left", "L"], ["bottom", "B"], ["top", "T"]]:
					var sk = str(pair2[0])
					if view.button(str(pair2[1]) + "###demo_mo_sh_in_" + sk, {"size": "sm", "variant": "outline"}):
						_sheet_side = sk
				view.row_end()
				view.input("demo_mo_sh_in1", {"label": "Keyword filter", "placeholder": "Enter filter criteria", "width": 260})
				view.checkbox("demo_mo_sh_cb1", "Unread only", true)
				view.checkbox("demo_mo_sh_cb2", "Include archived items", false)
				if view.cui_call("dialog_footer_begin"):
					if view.button("Cancel###demo_mo_sh_cancel", {"variant": "outline"}):
						_sheet_pending_open = false
					if view.button("Apply filters###demo_mo_sh_ok", {"variant": "primary"}):
						_sheet_pending_open = false
				view.cui_call("dialog_footer_end")
			view.cui_call("sheet_end")
			view.secondary("Clicking the backdrop outside or pressing Esc also closes the sheet; click any direction button above to reopen it.")

		"command_palette":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			var cp_opts = {"key": "demo_mo_cp_open"}
			if view.button("Open / Reset palette###demo_mo_cp_open_btn", {"variant": "primary", "icon": "search"}):
				cp_opts["set_open"] = true
			if view.button("Close palette###demo_mo_cp_close_btn", {"variant": "outline"}):
				cp_opts["set_open"] = false
			view.row_end()
			var cp_res = view.cui_call("command_palette", [true, _palette_commands(), cp_opts])
			var query_now = str(view.cui_call("command_palette_query"))
			if typeof(cp_res) == TYPE_DICTIONARY:
				var ct = str(cp_res.get("chosen_title", ""))
				if ct != "":
					_cp_last_title = ct
				query_now = str(cp_res.get("query", query_now))
			view.secondary("Current query (command_palette_query): \"" + query_now + "\"")
			view.secondary("Last executed command: " + _cp_last_title + " | Use Up/Down to select, Enter to run, Esc to close; close the backdrop first before clicking outside buttons")

		"toast":
			view.row_begin({"width": 580, "gap": 8, "wrap": true})
			if view.button("Neutral###demo_mo_ts_1", {"variant": "outline", "size": "sm"}):
				var h1 = view.cui_call("toast", ["Copied to clipboard", {"description": "Link is ready to paste and share.", "tone": "neutral"}])
				_toast_handles.append(h1)
			if view.button("Success###demo_mo_ts_2", {"variant": "outline", "size": "sm"}):
				var h2 = view.cui_call("toast", ["Saved successfully", {"description": "All changes have been synced to the cloud.", "tone": "success"}])
				_toast_handles.append(h2)
			if view.button("Warning + timer###demo_mo_ts_3", {"variant": "outline", "size": "sm"}):
				var h3 = view.cui_call("toast", ["Certificate expiring soon", {"description": "Expires in 7 days; renew it in time.", "tone": "warning", "duration": 6.0, "show_timer": true}])
				_toast_handles.append(h3)
			if view.button("Persistent + Undo###demo_mo_ts_4", {"variant": "primary", "size": "sm"}):
				var h4 = view.cui_call("toast", ["File moved to trash", {"description": "This notification stays until you click Undo or close it.", "tone": "danger", "duration": -1.0, "action": "Undo", "show_timer": false}])
				_toast_handles.append(h4)
			if view.button("Action button 8s###demo_mo_ts_5", {"variant": "secondary", "size": "sm"}):
				var h5 = view.cui_call("toast", ["New comment received", {"description": "Lin Xiao replied to your design draft.", "tone": "info", "duration": 8.0, "action": "View", "show_timer": true}])
				_toast_handles.append(h5)
			if view.button("Dismiss latest toast", {"variant": "ghost", "size": "sm"}):
				if not _toast_handles.empty():
					view.cui_call("toast_dismiss", [_toast_handles.back()])
					_toast_msg = "Called toast_dismiss to close handle=" + str(_toast_handles.back())
			view.row_end()
			if _toast_handles.size() > 24:
				_toast_handles = _toast_handles.slice(_toast_handles.size() - 24)
			for h in _toast_handles:
				if bool(view.cui_call("toast_action_clicked", [h])):
					_toast_msg = "toast_action_clicked fired! Action button for handle=" + str(h) + " was clicked (run undo/view logic here)"
			view.gap(6)
			view.box_begin({"dir": "column", "width": 560, "bg": "surface_muted", "radius": 8, "pad": 12, "gap": 4})
			view.label("Toast event feedback")
			view.muted("Notifications appear at the bottom-right of the CuiView view (hovering a notification pauses its countdown).")
			view.text(_toast_msg, {"size": 12, "width": "fill"})
			view.box_end()

		"tour":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("Start / Reset tour###demo_mo_tour_start", {"variant": "primary", "icon": "play"}):
				_tour_force_step = 0
			if view.button("End tour###demo_mo_tour_stop", {"variant": "outline"}):
				_tour_force_step = -1
			view.row_end()
			view.gap(14)
			view.label("The three buttons below are the tour's target controls:")
			view.gap(8)
			view.row_begin({"width": 560, "gap": 12})
			view.button("New project###demo_mo_tour_t1", {"icon": "plus", "variant": "primary"})
			view.button("Invite member###demo_mo_tour_t2", {"icon": "users", "variant": "secondary"})
			view.button("Export report###demo_mo_tour_t3", {"icon": "download", "variant": "outline"})
			view.row_end()
			var topts = {"width": 300, "padding": 8, "next_label": "Next", "back_label": "Back", "done_label": "Done", "count_format": "Step %d of %d"}
			if _tour_force_step != -2:
				topts["set_step"] = _tour_force_step
				_tour_force_step = -2
			var steps = [
				{"target": "New project###demo_mo_tour_t1", "title": "1. New project", "body": "Create a new project space here; the spotlight highlights the matching button.", "placement": "bottom"},
				{"target": "Invite member###demo_mo_tour_t2", "title": "2. Invite members", "body": "Invite teammates to collaborate. Click outside the highlight or press Esc to exit the tour.", "placement": "bottom"},
				{"target": 0, "title": "3. Centered info card", "body": "When a step's target is 0, no specific control is highlighted and the card is centered on screen.", "placement": "bottom"},
				{"target": "Export report###demo_mo_tour_t3", "title": "4. Export report", "body": "Finally, export your data to a report file here.", "placement": "top"},
			]
			var ev = int(view.cui_call("tour", ["demo_mo_tour_main", steps, -1, topts]))
			if ev != 0:
				var names = {1: "NEXT", 2: "BACK", 3: "DONE", 4: "SKIPPED"}
				_tour_last_ev = str(names.get(ev, str(ev)))
			var cur_step = view.get_ui_state("tour:demo_mo_tour_main:step", -1)
			view.gap(12)
			view.secondary("Current step (istate, -1 means tour closed): %s | Last event: %s" % [str(cur_step), _tour_last_ev])

		"veil":
			view.secondary("Click the patterned veil to reveal the sensitive content below; the second block enables toggle, so clicking its revealed content hides it again.")
			view.gap(8)
			var v1 = view.cui_call("veil_begin", ["demo_mo_veil_a", false, {"label": "Salary details encrypted", "hint": "Click to reveal", "radius": 10, "width": 480}])
			view.box_begin({"dir": "column", "width": 480, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 16, "gap": 6})
			view.label("December 2026 Payslip")
			view.secondary("Base salary: ¥24,000.00 | Bonus: ¥6,500.00")
			view.secondary("Net total: ¥28,420.00")
			view.box_end()
			view.cui_call("veil_end")
			view.gap(12)
			var v2 = view.cui_call("veil_begin", ["demo_mo_veil_b", false, {"label": "API key protected", "hint": "Click to show key (click content again to re-hide)", "toggle": true, "radius": 10, "width": 480}])
			view.box_begin({"dir": "column", "width": 480, "bg": "surface", "border": 1, "border_color": "border", "radius": 10, "pad": 16, "gap": 6})
			view.label("Production Secret Key")
			view.code("sk-live-9f8e7d6c5b4a3210abcd")
			if view.button("Copy key###demo_mo_veil_copy", {"size": "sm", "variant": "outline"}):
				pass
			view.box_end()
			view.cui_call("veil_end")
			view.gap(8)
			var r1 = v1.get("revealed", false) if typeof(v1) == TYPE_DICTIONARY else false
			var r2 = v2.get("revealed", false) if typeof(v2) == TYPE_DICTIONARY else false
			view.secondary("veil A revealed = %s | veil B revealed = %s (changed in veil_begin's return value means a click toggled it this frame)" % [str(r1), str(r2)])

		_:
			pass
