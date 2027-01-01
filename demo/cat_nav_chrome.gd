extends RefCounted

var card_click_count: int = 0
var card_selected_idx: int = 0
var nav_sel: int = 0
var side_sel: int = 0
var crumb_last: int = -1
var stepper_cur: int = 1
var status_last: String = "Ready"
var sr_target: int = -1
var sr_pending: bool = false
var dt_model: Array = [
	{"title": "main.cpp", "icon": "code", "tooltip": "Entry source file", "dirty": false},
	{"title": "cui.h", "icon": "file", "tooltip": "Public header file", "dirty": true},
	{"title": "README.md", "icon": "file_text", "dirty": false},
	{"title": "demo.gd", "icon": "code", "dirty": false},
]

func category_name() -> String:
	return "Navigation and Toolbars"

func items() -> Array:
	return [
		{"id": "card", "cat": "Layout Containers", "title": "Card", "method": "card_begin", "brief": "Content card container with border and muted background", "methods": ["card_begin", "card_end"]},
		{"id": "card_hover", "cat": "Layout Containers", "title": "Hoverable Card", "method": "card_begin", "brief": "Hover-lift card with click and selected border", "methods": ["card_begin", "card_end"]},
		{"id": "accordion", "cat": "Layout Containers", "title": "Accordion", "method": "accordion_begin", "brief": "Collapse/expand panel with height animation", "methods": ["accordion_begin", "accordion_end"]},
		{"id": "split", "cat": "Layout Containers", "title": "Horizontal Split", "method": "split_begin", "brief": "Left-right two panes with draggable divider", "methods": ["split_begin", "split_next", "split_end"]},
		{"id": "split_vertical", "cat": "Layout Containers", "title": "Vertical Split", "method": "split_begin", "brief": "Top-bottom two panes with draggable divider", "methods": ["split_begin", "split_next", "split_end"]},
		{"id": "tabs", "title": "Underline Tabs", "method": "tabs", "brief": "Underline-style tab switcher bar", "methods": ["tabs"]},
		{"id": "tabs_pill", "title": "Pill Tabs", "method": "tabs", "brief": "Pill segmented style with icons and badge labels", "methods": ["tabs"]},
		{"id": "doc_tabs", "title": "Document Tabs", "method": "doc_tabs", "brief": "Editor-style closable tabs with dirty dot and reordering", "methods": ["doc_tabs"]},
		{"id": "tab_bar", "title": "Tab Bar", "method": "tab_bar", "brief": "Mobile bottom navigation bar (icons + numeric badges)", "methods": ["tab_bar"]},
		{"id": "nav_item", "title": "Navigation Item", "method": "nav_item", "brief": "Sidebar item with icon, badge, and sliding highlight", "methods": ["nav_item"]},
		{"id": "nav_section", "title": "Navigation Section", "method": "nav_section", "brief": "Full sidebar navigation organized with section headers", "methods": ["nav_section", "nav_item"]},
		{"id": "breadcrumb", "title": "Breadcrumb", "method": "breadcrumb", "brief": "Hierarchical path links; returns clicked level index", "methods": ["breadcrumb"]},
		{"id": "pagination", "title": "Pagination", "method": "pagination", "brief": "Page buttons, ellipsis, and narrow-container adaptation", "methods": ["pagination"]},
		{"id": "stepper", "title": "Stepper", "method": "stepper", "brief": "Multi-step process progress display with label collapsing", "methods": ["stepper"]},
		{"id": "toolbar", "title": "Plain Toolbar", "method": "toolbar_begin", "brief": "Plain-style horizontal toolbar bar with separators and spacers", "methods": ["toolbar_begin", "toolbar_end", "toolbar_button", "toolbar_separator", "toolbar_spacer"]},
		{"id": "toolbar_grouped", "title": "Grouped Toolbar", "method": "toolbar_begin", "brief": "Raised grouped wells, primary button, and narrow-width overflow menu", "methods": ["toolbar_begin", "toolbar_end", "toolbar_group_begin", "toolbar_group_end", "toolbar_button", "toolbar_primary", "toolbar_separator"]},
		{"id": "toolbar_floating", "title": "Floating Toolbar", "method": "toolbar_begin", "brief": "Floating pill toolbar with border", "methods": ["toolbar_begin", "toolbar_end", "toolbar_group_begin", "toolbar_group_end", "toolbar_button", "toolbar_separator"]},
		{"id": "toolbar_toggle", "title": "Toolbar Toggle Button", "method": "toolbar_button", "brief": "Button inside toolbar that can toggle pressed state and theme color", "methods": ["toolbar_button", "toolbar_begin", "toolbar_end", "toolbar_separator"]},
		{"id": "toolbar_radio", "title": "Toolbar Radio Group", "method": "toolbar_radio", "brief": "Mutually exclusive icon selection group embedded in toolbar", "methods": ["toolbar_radio", "toolbar_begin", "toolbar_end", "toolbar_group_begin", "toolbar_group_end"]},
		{"id": "toolbar_cycle", "title": "Cycle Selector", "method": "toolbar_cycle", "brief": "Small selector that cycles among multiple options on click", "methods": ["toolbar_cycle", "toolbar_begin", "toolbar_end", "toolbar_spacer", "toolbar_button"]},
		{"id": "flyout_mark", "title": "Flyout Marker", "method": "flyout_mark", "brief": "Adds a small expand triangle at the bottom-right corner of the preceding button", "methods": ["flyout_mark", "toolbar_button", "toolbar_begin", "toolbar_end"]},
		{"id": "status_bar", "title": "Status Bar", "method": "status_bar_begin", "brief": "Bottom status bar: text, clickable items, right-aligning spacer", "methods": ["status_bar_begin", "status_bar_end", "status_bar_text", "status_bar_item", "status_bar_spacer"]},
		{"id": "status_bar_progress", "title": "Status Bar Progress", "method": "status_bar_progress", "brief": "Determinate/indeterminate mini progress bars inside status bar", "methods": ["status_bar_progress", "status_bar_begin", "status_bar_end", "status_bar_text"]},
		{"id": "kbd", "title": "Keyboard Keycap", "method": "kbd", "brief": "Shortcut keycap group (splits into multiple keys by spaces)", "methods": ["kbd"]},
		{"id": "scroll_to", "title": "Scroll To Position", "method": "scroll_to", "brief": "Smoothly scrolls the scroll container with specified id to target y", "methods": ["scroll_to"]},
		{"id": "scroll_reveal", "title": "Scroll Reveal", "method": "scroll_reveal", "brief": "Scrolls a specified row into the visible area with minimal scrolling", "methods": ["scroll_reveal"]},
	]

func docs() -> Dictionary:
	return {
		"card": {
			"intro": "General card container (cui_card_begin / cui_card_end) with built-in rounded panel background, 1px border, and padding. Note that cui_card_begin returns clicked (only possibly true when hoverable); the container always opens, so you must pair card_end regardless of return value (or use this wrapper for automatic end-of-frame closing). Suitable for wrapping form groups, info blocks, and list items.",
			"code": "# The container always opens; do not write if begin(...):\nview.cui_call(\"card_begin\", [{\"id\": \"info_card\", \"width\": 520, \"pad\": 20, \"gap\": 10}])\nview.label(\"Account Info\")\nview.secondary(\"Text, buttons, and other widgets can be freely combined inside a card.\")\nview.cui_call(\"card_end\", [])\n# If opts.hoverable is true, receive clicks like this:\nvar clicked = view.cui_call(\"card_begin\", [{\"id\": \"click_card\", \"width\": 520, \"hoverable\": true, \"pad\": 16}])\nview.label(\"Click me\")\nview.cui_call(\"card_end\", [])\nif clicked:\n\tprint(\"Card clicked\")",
			"opts": [
				["args[0] (opts)", "Dictionary, same fields as cui_card_opts"],
				["opts.id", "Card identity id (string) for hoverable interaction and stable targeting; explicit value recommended"],
				["opts.width / opts.height", "cui_size: fixed pixel number, \"fill\"/\"grow\", \"fit\", or \"50%\"; default fit"],
				["opts.min_width / opts.max_width", "Min/max width (float, effective when >0), often used to limit fill width"],
				["opts.pad / pad_x / pad_y", "Padding; pad_x and pad_y fall back to pad when unset or <=0 (default 24)"],
				["opts.gap / dir / align / wrap", "Child gap (default 12), layout direction (\"column\"/\"row\"/\"stack\"/\"grid\"), cross-axis alignment, and line wrapping"],
				["opts.muted / selected", "muted=true uses a muted surface with no border; selected=true uses an accent border"],
				["opts.hoverable", "Enables hover lift shadow and click interaction; begin returning true means clicked this frame"],
				["card_end()", "Closes the card container (internally pop_scope(\"card\"), paired with the auto-close stack of begin)"],
				["Return Value", "card_begin returns bool (clicked); card_end returns whether it closed successfully"],
			],
		},
		"card_hover": {
			"intro": "Cards with hoverable enabled gain focusable keyboard interaction, hover lift with deeper shadow, and return true on click. Combined with selected (accent border) and muted (muted surface without border), you can build option-card selectors or settings cards. Selection logic is maintained by the caller: after click returns true, update your own variable and write it into the selected item selected property.",
			"code": "for i in range(3):\n\tvar clicked = view.cui_call(\"card_begin\", [{\n\t\t\"id\": \"opt_card_%d\" % i, \"width\": 250, \"hoverable\": true,\n\t\t\"selected\": card_selected_idx == i, \"pad\": 14\n\t}])\n\tview.label(\"Option %s\" % [\"A\", \"B\", \"C\"][i])\n\tview.muted(\"Click a card to switch selection\")\n\tview.cui_call(\"card_end\", [])\n\tif clicked:\n\t\tcard_selected_idx = i",
			"opts": [
				["args[0].id", "Strongly recommended to set explicitly when hoverable, to guarantee a stable interaction id"],
				["args[0].hoverable", "true enables click, focus ring, and hover offset"],
				["args[0].selected", "true shows an accent border"],
				["args[0].muted", "true changes to a muted-surface card without border"],
				["Return Value", "bool: whether the card was clicked this frame (can only be true when hoverable=true)"],
			],
		},
		"accordion": {
			"intro": "Accordion/disclosure list (cui_accordion_begin): clicking the title bar or pressing Enter toggles open; content area animates height and opacity and automatically disables internal input when collapsed. The C function returning true only means the content child container is open (when false, the header finishes and closes the outer scope immediately without opening the content container). Therefore content code and accordion_end should both go inside the branch where returned Dictionary body_open == true, matching C if (cui_accordion_begin(...)) { ... cui_accordion_end(); }.",
			"code": "var r1 = view.cui_call(\"accordion_begin\", [\"Account Settings\", true, \"acc1\"])\nif r1[\"body_open\"]:\n\tview.text(\"Put settings items, checkboxes, or any widgets here.\")\n\tview.cui_call(\"accordion_end\", [])\n# r1 fields: open (current expanded state), changed (whether toggled this frame), body_open (whether content container is open)\n# open state persists in int/bool state: view.get_ui_state(\"accordion:acc1\")",
			"opts": [
				["args[0] (title)", "Title text (string), also serves as default state identifier"],
				["args[1] (default_open)", "Default expanded value when first created (bool); toggled automatically by clicks afterwards"],
				["args[2] (state_key)", "Optional state key suffix; uses title when omitted. Full state key is \"accordion:\" + this value, readable via view.get_ui_state(key)"],
				["Return Value (Dictionary)", "{ open: bool latest expanded state, changed: bool whether flipped this frame, body_open: bool whether content container is open }"],
				["Pairing Rule", "When body_open is true, the handler has already called push_scope(\"accordion\"); write content inside if body_open and call accordion_end. If accordion_end is forgotten, the end-of-frame auto-closer still closes it correctly"],
			],
		},
		"split": {
			"intro": "Resizable-ratio two-pane split view (cui_split_begin / split_next / split_end). split_next must be called once between the two panes to close the first pane, draw the divider, and open the second pane. ratio is the first pane share (0..1), persisted by internal float_state and updated in real time while dragging. Default height is fill, so always pass an explicit pixel height for preview or standalone use.",
			"code": "var sr = view.cui_call(\"split_begin\", [\"hsplit1\", 0.4, {\"width\": 560, \"height\": 180, \"min_first\": 120, \"min_second\": 120}])\nview.column_begin({\"width\": \"fill\", \"pad\": 8, \"gap\": 6})\nview.label(\"Left pane (ratio %.2f)\" % sr[\"ratio\"])\nview.muted(\"Drag the center divider to adjust ratio\")\nview.column_end()\nview.cui_call(\"split_next\", [])\nview.column_begin({\"width\": \"fill\", \"pad\": 8, \"gap\": 6})\nview.label(\"Right pane content\")\nview.secondary(\"Persisted ratio key: split:hsplit1:ratio\")\nview.column_end()\nview.cui_call(\"split_end\", [])",
			"opts": [
				["args[0] (id)", "Unique split id (string); drag state is linked by this id"],
				["args[1] (default_ratio)", "Initial first pane ratio (0..1, default 0.5); internal state key is split:<id>:ratio"],
				["args[2].width / height", "cui_size dimensions; width defaults to fill and height defaults to fill (explicit pixel height recommended)"],
				["args[2].min_first / min_second", "Minimum sizes of both panes (pixels), default 120 when unset or <=0"],
				["args[2].vertical", "true switches to top-bottom vertical split (default false is left-right horizontal split)"],
				["Return Value", "split_begin returns {\"ratio\": float, \"changed\": bool}; split_next / split_end return bool"],
			],
		},
		"split_vertical": {
			"intro": "Setting split_opts.vertical to true gives a top-bottom vertical split, commonly used for editor source/terminal or canvas/properties layouts. The divider handle highlights in accent color on hover or drag, with keyboard cursor change hints. Also call split_next between the two panes and finish with split_end.",
			"code": "var sr = view.cui_call(\"split_begin\", [\"vsplit1\", 0.55, {\"vertical\": true, \"width\": 560, \"height\": 240, \"min_first\": 60, \"min_second\": 60}])\nview.label(\"Top pane (drag the horizontal line below)\")\nview.cui_call(\"split_next\", [])\nview.label(\"Bottom pane\")\nview.cui_call(\"split_end\", [])",
			"opts": [
				["args[2].vertical", "Set to true to enable vertical orientation"],
				["args[2].height", "Total height of vertical split; fixed pixels like 240 recommended (avoids fill giving 0 height in an unbounded parent container)"],
				["args[2].min_first / min_second", "Minimum height of top/bottom panes (pixels), default 120; compressed proportionally when space is insufficient"],
				["Return Value", "{\"ratio\": first pane ratio, \"changed\": whether dragging changed ratio this frame}"],
			],
		},
		"tabs": {
			"intro": "Standard underline tab switcher bar (cui_tabs_ex). Note tabs_ex is a single-call widget, not a begin/end container: it only draws the tab bar itself and updates *index; content below the tabs must be drawn by you based on the returned index. Tabs scroll horizontally automatically when too wide, and scroll the newly selected tab into view on switch. Supports left/right arrow key switching.",
			"code": "var r = view.cui_call(\"tabs\", [\"my_tabs\", [\"Overview\", \"Members\", \"Activity\"], 0, {\"variant\": \"underline\"}])\nvar idx = int(r[\"index\"])\nview.box_begin({\"width\": 560, \"pad\": 14})\nview.label(\"Current tab: \" + str(idx))\nview.box_end()\n# r[\"changed\"] indicates whether selected index changed this frame; state key is tabs:<id>:index",
			"opts": [
				["args[0] (id)", "Unique tab bar id (string)"],
				["args[1] (items)", "Tab label array Array or PackedStringArray (internally merges C items+count, up to 32)"],
				["args[2] (default_index)", "Initial selected index, default 0; internal int_state key tabs:<id>:index"],
				["opts.variant", "\"underline\" (default) or \"pill\" (pill style)"],
				["opts.icons", "Optional icon name array corresponding to items; missing entries filled with null"],
				["opts.badges", "Optional text badge array corresponding to items; empty string entries omitted automatically"],
				["opts.full_width", "true stretches to fill parent container width"],
				["opts.size", "\"md\" (default) / \"sm\" / \"lg\" control size"],
				["Return Value", "Dictionary {\"index\": latest index, \"changed\": whether it changed this frame}; does not return container open state"],
			],
		},
		"tabs_pill": {
			"intro": "When variant is set to \"pill\", tabs_ex renders as a capsule-style segmented selector bar, often used for view filtering or mode switching. Combining icons (leading icons), badges (small count badges), and full_width forms a compact tool switcher. Also single-call returning index, without managing a content area.",
			"code": "var r = view.cui_call(\"tabs\", [\"pill_tabs\", [\"All\", \"In Progress\", \"Done\"], 0, {\n\t\"variant\": \"pill\", \"icons\": [\"inbox\", \"clock\", \"circle_check\"],\n\t\"badges\": [\"12\", \"3\", \"9\"], \"size\": \"md\"\n}])\nview.secondary(\"Current filter: \" + str(r[\"index\"]))",
			"opts": [
				["opts.variant", "Set to \"pill\" to use pill segmented look"],
				["opts.icons", "Icon name string array (e.g. \"inbox\"/\"clock\"/\"circle_check\", or icon macro names like \"bold\"/\"code\")"],
				["opts.badges", "Text badge array, e.g. [\"12\", \"3\", \"\"]; empty strings draw no badge"],
				["opts.full_width", "When true, pill style spreads evenly across the entire row"],
				["Return Value", "{\"index\": selected index, \"changed\": whether changed}"],
			],
		},
		"doc_tabs": {
			"intro": "Editor-style document tab bar (cui_doc_tabs_ex), supporting click selection, left close x, middle-click close, dirty dot (turns back to x on hover), drag reordering, and Arrow/Home/End/Delete keyboard navigation. The widget never deletes or moves your tabs array on its own: close, move_from, and move_to are reported in the returned Dictionary for the caller to apply to its own data model.",
			"code": "var r = view.cui_call(\"doc_tabs\", [\"editor_tabs\", doc_tabs_array, 0, {}])\n# doc_tabs_array elements are {title, icon, tooltip, dirty} Dictionaries (plain string titles also accepted)\nif int(r[\"close\"]) >= 0:\n\tdoc_tabs_array.remove_at(int(r[\"close\"]))\nif int(r[\"move_from\"]) >= 0:\n\tvar m = doc_tabs_array[int(r[\"move_from\"])]\n\tdoc_tabs_array.remove_at(int(r[\"move_from\"]))\n\tdoc_tabs_array.insert(int(r[\"move_to\"]), m)\n# Current selected index is in r[\"selected\"] (persisted in int_state: doc_tabs:<id>:selected)",
			"opts": [
				["args[0] (id)", "Unique widget id (string)"],
				["args[1] (tabs)", "Tab array; each Dictionary supports title (can append ##key to distinguish same names), icon, tooltip, dirty, or pass a string directly"],
				["args[2] (default_selected)", "Initial selected index, default 0; internal state key doc_tabs:<id>:selected"],
				["opts.shortcuts", "true enables global shortcuts such as Ctrl+Tab / Ctrl+Shift+Tab / Ctrl+W (off by default in this demo)"],
				["opts.no_close", "true hides close x and disables middle-click/Delete/Ctrl+W closing"],
				["opts.no_reorder", "true disables drag and Shift+Left/Right reordering"],
				["Return Value (Dictionary)", "{ changed: bool whether selection changed, selected: int current selected, close: int requested close index (-1 none), move_from: int, move_to: int requested move (-1 none) }"],
			],
		},
		"tab_bar": {
			"intro": "Mobile/compact UI bottom tab bar (cui_tab_bar_ex); each item centers on a large icon with a small label and red numeric badge (badge>9 shows 9+). Behind the selected item sits a smoothly sliding capsule background. Supports clicking and left/right arrow keys to move focus. Content area is also switched by the caller according to selected.",
			"code": "var items = [\n\t{\"icon\": \"home\", \"label\": \"Home\"},\n\t{\"icon\": \"mail\", \"label\": \"Messages\", \"badge\": 5},\n\t{\"icon\": \"user\", \"label\": \"Profile\"}\n]\nvar r = view.cui_call(\"tab_bar\", [\"mobile_bar\", items, 0, {\"width\": 360}])\n# r[\"selected\"] is the current index; internal state key tab_bar:<id>:selected",
			"opts": [
				["args[0] (id)", "Unique widget id (string)"],
				["args[1] (items)", "Array of {icon, label, badge} Dictionaries, or shorthand plain label strings"],
				["args[2] (default_selected)", "Initial selected index, default 0"],
				["opts.width", "cui_size, default fill"],
				["opts.labels_on_selected_only", "When true, only the selected item shows its text label; the others show icons only"],
				["Return Value", "Dictionary {\"selected\": latest index, \"changed\": whether selection changed this frame}"],
			],
		},
		"nav_item": {
			"intro": "A sidebar navigation item (cui_nav_item_ex); returns true on click but does not modify opts.selected itself. selected is maintained by the app, and selected=true items in the same group share a smoothly sliding rounded highlight block. Use badge to show counts or status text on the right end. Suitable for desktop app left main navigation.",
			"code": "# Store sel_idx in a member variable of the GDScript script\nvar labels = [\"Dashboard\", \"Project List\", \"Messages\"]\nvar icons = [\"dashboard\", \"folder\", \"bell\"]\nfor i in range(labels.size()):\n\tvar clicked = view.cui_call(\"nav_item\", [labels[i], {\n\t\t\"icon\": icons[i], \"selected\": nav_sel == i,\n\t\t\"group\": \"main_side\", \"badge\": \"3\" if i == 2 else \"\"\n\t}])\n\tif clicked:\n\t\tnav_sel = i",
			"opts": [
				["args[0] (label)", "Navigation label; also serves as source of interaction id, should stay unique within the same group"],
				["opts.icon", "Icon name string, e.g. \"home\", \"search\", \"settings\""],
				["opts.badge", "Small text on the right (e.g. \"12\"); omit or pass empty string when not needed"],
				["opts.selected", "true marks the current page: text is bolded and becomes the target of the sliding highlight for the same group"],
				["opts.group", "Group name; items with the same group share sliding highlight; falls into a default common group when omitted"],
				["Return Value", "bool: whether clicked this frame (also supports keyboard focus + Enter)"],
			],
		},
		"nav_section": {
			"intro": "The nav section header (cui_nav_section) inserts a small muted bold header with vertical spacing into a sidebar, organizing multiple nav_items into functional sections. Using different opts.group values on nav_items in different sections makes highlights slide only within their own section.",
			"code": "view.cui_call(\"nav_section\", [\"Workspace\"])\n# Follow with several nav_item calls (same group, e.g. \"grp_work\")\nview.cui_call(\"nav_section\", [\"System\"])\n# Follow with another set of nav_item calls (group \"grp_sys\")",
			"opts": [
				["args[0] (title)", "Group title string"],
				["Return Value", "nav_section returns true; child nav_item returns click bool"],
				["Usage", "Set nav_item opts.group to the group name so selection highlights of different groups do not cross over"],
			],
		},
		"breadcrumb": {
			"intro": "Breadcrumb ancestor path (cui_breadcrumb) shows hierarchy from ancestors to the current page. Earlier ancestor items are clickable, keyboard focusable, and show a focus ring; the final segment is rendered as the current page title in bold foreground color without link interaction. Returns index of clicked ancestor, or -1 when not clicked.",
			"code": "var idx = view.cui_call(\"breadcrumb\", [[\"Dashboard\", \"Projects\", \"GodotCUI\", \"Settings\"]])\nif int(idx) >= 0:\n\tcrumb_last = int(idx) # 0..2 are ancestor indices; last segment is not clickable",
			"opts": [
				["args[0] (items)", "Path text array (Array or PackedStringArray); last segment is fixed as current page"],
				["Return Value", "int: index of the clicked ancestor item (0-based), or -1 if not clicked this frame"],
			],
		},
		"pagination": {
			"intro": "Pagination navigation (cui_pagination); page numbers are 0-based internally and displayed 1-based. All pages are shown when total pages <= 7; above 7, it automatically picks wide or compact variant with ellipsis (ellipsis, current page, and first/last pages) based on measured parent inner width. Page buttons support keyboard focus. Page state is persisted in int_state.",
			"code": "var r = view.cui_call(\"pagination\", [\"pager_main\", 3, 20])\n# args: id, default_page(0-based), page_count\nview.secondary(\"Page %d, changed this frame: %s\" % [int(r[\"page\"]) + 1, str(r[\"changed\"])])",
			"opts": [
				["args[0] (id)", "Unique pagination id (string)"],
				["args[1] (default_page)", "Initial page number (0-based integer); internal state key pagination:<id>:page"],
				["args[2] (page_count)", "Total page count (treated as 1 when <1)"],
				["Return Value", "Dictionary {\"page\": latest 0-based page, \"changed\": whether page changed this frame}"],
				["Compact Mode", "When page_count > 7 and parent inner width is under ~370px, page number buttons are reduced automatically"],
			],
		},
		"stepper": {
			"intro": "Process stepper (cui_stepper) displays an ordered sequence of steps and current position: completed steps draw a solid circle with checkmark, current step draws an outlined circle with highlighted label, upcoming steps are muted hollow circles, and connecting lines between steps indicate completion progress. When the whole row is too narrow, text labels of non-current steps collapse automatically leaving only dots.",
			"code": "var steps = [\"Basic Info\", \"Choose Plan\", \"Payment Confirmation\", \"Done\"]\nview.cui_call(\"stepper\", [steps, stepper_cur])\n# current is the 0-based current step index (read-only display, no click callback)",
			"opts": [
				["args[0] (steps)", "Step name array (Array or PackedStringArray)"],
				["args[1] (current)", "Current step index (0-based): less than it are completed, equal is current, greater are upcoming"],
				["Return Value", "true (display-only widget, no interactive return)"],
			],
		},
		"toolbar": {
			"intro": "The plain toolbar (cui_toolbar_begin/end, style defaults to plain) is a full-width horizontal bar with a thin bottom divider line. Children are arranged left to right; toolbar_separator inserts a vertical divider, and toolbar_spacer pushes following buttons to the right end. When width cannot fit all items, trailing items fold into the \"...\" overflow menu automatically.",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_plain\", {\"style\": \"plain\"}])\nif view.cui_call(\"toolbar_button\", [\"undo\", {\"tooltip\": \"Undo\", \"shortcut\": \"Ctrl Z\"}]):\n\tstatus_last = \"Undo\"\nview.cui_call(\"toolbar_separator\", [])\nview.cui_call(\"toolbar_button\", [\"copy\", {\"label\": \"Copy\", \"tooltip\": \"Copy selected content\"}])\nview.cui_call(\"toolbar_spacer\", [])\nview.cui_call(\"toolbar_button\", [\"settings\", {\"tooltip\": \"Settings\"}])\nview.cui_call(\"toolbar_end\", [])",
			"opts": [
				["toolbar_begin args[0] (id)", "Unique toolbar id (string); pushes an id scope internally"],
				["toolbar_begin opts.style", "\"plain\" (default) / \"grouped\" / \"floating\""],
				["toolbar_begin opts.no_border", "Set to true under plain style to remove the bottom thin line"],
				["toolbar_button args", "(icon, opts): icon is an icon name (pass empty string \"\" or omit for text-only label button); returns bool clicked"],
				["toolbar_button opts", "label (button text; omit to draw icon-only button), tooltip, shortcut, toggle, disabled, tone, flyout"],
				["Pairing", "toolbar_begin and toolbar_end must be paired (the framework also provides end-of-frame auto-close protection)"],
			],
		},
		"toolbar_grouped": {
			"intro": "The grouped toolbar puts buttons into raised rounded wells (groups) resting on a muted capsule tray, suitable for editor main toolbars or format bars. toolbar_group_begin/end delimit each group; under plain/floating styles group_begin/end fall back to plain separators. toolbar_primary is a solid high-contrast primary action button placed at the end (automatically larger and rounded to fit the tray under grouped). Narrow the parent container (a narrow container demo is provided on this page) to observe the overflow \"...\" menu.",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_grp\", {\"style\": \"grouped\"}])\nview.cui_call(\"toolbar_group_begin\", [])\nview.cui_call(\"toolbar_button\", [\"undo\", {\"tooltip\": \"Undo\"}])\nview.cui_call(\"toolbar_button\", [\"redo\", {\"tooltip\": \"Redo\"}])\nview.cui_call(\"toolbar_group_end\", [])\nview.cui_call(\"toolbar_group_begin\", [])\nview.cui_call(\"toolbar_button\", [\"search\", {\"label\": \"Find\"}])\nview.cui_call(\"toolbar_group_end\", [])\nview.cui_call(\"toolbar_primary\", [\"sparkles\", {\"label\": \"Generate\"}])\nview.cui_call(\"toolbar_end\", [])",
			"opts": [
				["toolbar_group_begin / end", "Begin/end a toolbar group (void begin already auto push_scope)"],
				["toolbar_primary(icon, opts)", "Solid primary button; icon falls back to sparkles by default; opts supports label, tooltip, shortcut, disabled, flyout; returns bool"],
				["Grouped width behavior", "Grouped/floating toolbar width shrinks to content instead of filling parent width; overflow measurement references the previous frame width"],
			],
		},
		"toolbar_floating": {
			"intro": "A floating toolbar places buttons inside an independent rounded surface capsule with a border; its width hugs content, making it suitable for floating above canvases, images, or preview content. Separators not placed inside a group span the full top-to-bottom edge of the capsule in floating style (cleaner look). Button and overflow usage is the same as grouped.",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_float\", {\"style\": \"floating\"}])\nview.cui_call(\"toolbar_button\", [\"zoom_in\", {\"tooltip\": \"Zoom in\"}])\nview.cui_call(\"toolbar_button\", [\"zoom_out\", {\"tooltip\": \"Zoom out\"}])\nview.cui_call(\"toolbar_separator\", [])\nview.cui_call(\"toolbar_button\", [\"sun\", {\"label\": \"Fit to canvas\"}])\nview.cui_call(\"toolbar_end\", [])",
			"opts": [
				["style: \"floating\"", "Single bordered capsule surface, width adapts to content"],
				["toolbar_separator()", "Draws a full-height thin line in floating outside a group, and a half-height line inside grouped"],
				["toolbar_spacer()", "Pushes subsequent items away (under floating auto-width usually used in plain or fixed-width parent)"],
			],
		},
		"toolbar_toggle": {
			"intro": "cui_tool_opts.toggle turns a tool button into a toggle button: clicking flips its internally stored bool and shows a pressed background color. tone (such as \"accent\", \"danger\", \"success\") colors the icon and text when on (plain buttons always show tone color). Toggle state is held in this extension bool_state under key \"toolbar_toggle:\" + (opts.toggle_id or label or tooltip), readable via view.get_ui_state(key).",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_fmt\", {\"style\": \"floating\"}])\nview.cui_call(\"toolbar_button\", [\"bold\", {\"tooltip\": \"Bold\", \"shortcut\": \"Ctrl B\", \"toggle\": false, \"toggle_id\": \"fmt_bold\", \"tone\": \"accent\"}])\nview.cui_call(\"toolbar_button\", [\"italic\", {\"tooltip\": \"Italic\", \"toggle\": false, \"toggle_id\": \"fmt_italic\", \"tone\": \"accent\"}])\nview.cui_call(\"toolbar_separator\", [])\nview.cui_call(\"toolbar_button\", [\"trash\", {\"label\": \"Delete\", \"tone\": \"danger\"}])\nview.cui_call(\"toolbar_end\", [])\n# Read bold toggle state: view.get_ui_state(\"toolbar_toggle:fmt_bold\", false)",
			"opts": [
				["opts.toggle", "Initial bool value; providing this key enables toggle mode (omit to leave disabled)"],
				["opts.toggle_id", "Optional custom state key suffix; full key is \"toolbar_toggle:\" + this value (you can also pass this full key to view.get_ui_state)"],
				["opts.tone", "neutral (default)/info/success/warning/danger/violet/teal/rose/accent"],
				["opts.flyout", "When true, automatically draws a small flyout triangle on the button corner"],
				["Return Value", "bool: whether clicked this frame (toggle state is flipped internally by CUI on click)"],
			],
		},
		"toolbar_radio": {
			"intro": "Embedded radio icon group for toolbars (cui_toolbar_radio_ex), styled as small segmented buttons inside a toolbar, with exactly one icon selected and left/right arrow key switching. After clicking an item, internal *index updates and changed=true is returned. In a narrow overflow menu each icon appears as one menu row, taking its label from the corresponding text in opts.labels.",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_rad\", {\"style\": \"grouped\"}])\nview.cui_call(\"toolbar_group_begin\", [])\nvar rr = view.cui_call(\"toolbar_radio\", [\"align_mode\", [\"list\", \"dashboard\", \"chart_bar\"], 0, {\n\t\"labels\": [\"List\", \"Grid\", \"Chart\"]\n}])\nview.cui_call(\"toolbar_group_end\", [])\nview.cui_call(\"toolbar_end\", [])\n# rr = {\"index\": current index, \"changed\": whether switched this frame}; state key toolbar_radio:<id>:index",
			"opts": [
				["args[0] (id)", "Unique radio group id (string)"],
				["args[1] (icons)", "Icon name array (up to 32)"],
				["args[2] (default_index)", "Initial selected index, default 0"],
				["opts.labels", "Names array corresponding to icons, displayed in narrow-width overflow menu"],
				["Return Value", "Dictionary {\"index\": latest index, \"changed\": whether it changed this frame}"],
			],
		},
		"toolbar_cycle": {
			"intro": "The toolbar cycle selector (cui_toolbar_cycle_ex) draws current option text and a small down arrow in a compact button; each click cycles to the next option (e.g. \"1x\" -> \"2x\" -> \"4x\" -> \"1x\"). Widget id stays fixed while text changes, so keyboard focus is not lost.",
			"code": "view.cui_call(\"toolbar_begin\", [\"tb_cyc\", {\"style\": \"plain\"}])\nvar cr = view.cui_call(\"toolbar_cycle\", [\"speed_sel\", [\"1x\", \"2x\", \"4x\", \"8x\"], 0, {\"tooltip\": \"Playback speed\"}])\nview.cui_call(\"toolbar_spacer\", [])\nview.cui_call(\"toolbar_button\", [\"refresh\", {\"label\": \"Refresh\"}])\nview.cui_call(\"toolbar_end\", [])\n# cr = {\"index\": current option index, \"changed\": whether it stepped this frame}",
			"opts": [
				["args[0] (id)", "Selector id; keep constant to preserve focus"],
				["args[1] (items)", "Option text array (widget does not draw when count<=0)"],
				["args[2] (default_index)", "Initial index, default 0; widget resets to 0 automatically when out of range; internal key toolbar_cycle:<id>:index"],
				["opts.tooltip / shortcut / tone", "Tooltip text (shows current value), shortcut hint, text tone"],
				["Return Value", "Dictionary {\"index\": current index, \"changed\": whether index changed this frame}"],
			],
		},
		"flyout_mark": {
			"intro": "flyout_mark overlays a 5px small triangle at the bottom-right corner of the immediately preceding widget (button), inset on the end side, hinting that clicking it expands more options or a submenu. It can be called after any button: call it once after a regular button, or pass opts.flyout=true directly on a toolbar button (internally equivalent to calling flyout_mark once afterwards).",
			"code": "view.row_begin({\"gap\": 12})\nview.button(\"Export\", {\"variant\": \"outline\"})\nview.cui_call(\"flyout_mark\", []) # Add marker to preceding native button\nview.button(\"Insert\", {\"variant\": \"secondary\"})\nview.cui_call(\"flyout_mark\", [])\nview.row_end()\n# Tool buttons can use opts.flyout:\n# view.cui_call(\"toolbar_button\", [\"filter\", {\"label\": \"Filter\", \"flyout\": true}])",
			"opts": [
				["When to Call", "Call immediately after the button call that needs a marker (CUI records ui->last_node as anchor)"],
				["Return Value", "true (pure drawn overlay decoration, does not respond to standalone clicks)"],
			],
		},
		"status_bar": {
			"intro": "Bottom status bar (cui_status_bar_begin/end) is a 22px tall slim row with a thin line on top and no background fill itself (works best at the bottom of a panel or window with background). Children arrange left to right, and status_bar_spacer pushes right-side content to the right end. status_bar_text draws a static message with a tone-colored icon; status_bar_item draws a clickable small item (such as \"Ln 12, Col 4\" or \"UTF-8\") and returns click bool. When too narrow, it automatically shows icons only or omits trailing items.",
			"code": "view.cui_call(\"status_bar_begin\", [\"st_main\", {\"no_border\": false}])\nview.cui_call(\"status_bar_text\", [\"All changes saved\", {\"icon\": \"circle_check\", \"tone\": \"success\"}])\nview.cui_call(\"status_bar_item\", [\"Branch: main\", {\"icon\": \"refresh\", \"tooltip\": \"Current Git branch\"}])\nview.cui_call(\"status_bar_spacer\", [])\nif view.cui_call(\"status_bar_item\", [\"Ln 12, Col 4\", {\"tooltip\": \"Jump to line/column\"}]):\n\tprint(\"Line/column position clicked\")\nview.cui_call(\"status_bar_item\", [\"UTF-8\", {}])\nview.cui_call(\"status_bar_end\", [])",
			"opts": [
				["status_bar_begin args", "(id, opts): opts.no_border=true removes the top thin line"],
				["status_bar_text args", "(text, opts): opts.icon leading icon; opts.tone colors only the icon (text stays fixed secondary color)"],
				["status_bar_item args", "(label, opts): opts.icon, tone (icon color), tooltip, disabled; returns bool clicked"],
				["status_bar_spacer()", "Spacer placeholder that pushes subsequent items to the right edge"],
				["status_bar_item_opts.tone", "neutral (0 defaults to foreground/secondary color)/info/success/warning/danger/violet/teal/rose/accent"],
			],
		},
		"status_bar_progress": {
			"intro": "Small progress indicator inside a status bar (cui_status_progress_opts / cui_status_bar_progress_ex), consisting of an optional text label and a 4px tall rounded progress track with value in 0..1. When indeterminate=true, draws a back-and-forth sliding light band to indicate indeterminate progress (such as indexing files). Also subject to status bar width budget and may be omitted when width is insufficient.",
			"code": "view.cui_call(\"status_bar_begin\", [\"st_prog\", {}])\nview.cui_call(\"status_bar_text\", [\"Building project...\", {\"icon\": \"refresh\"}])\nview.cui_call(\"status_bar_progress\", [0.62, {\"label\": \"Compiling\", \"width\": 80}])\nview.cui_call(\"status_bar_progress\", [0.0, {\"indeterminate\": true, \"width\": 64}])\nview.cui_call(\"status_bar_spacer\", [])\nview.cui_call(\"status_bar_text\", [\"62%\", {}])\nview.cui_call(\"status_bar_end\", [])",
			"opts": [
				["args[0] (value)", "Progress value 0..1 (clamped automatically when out of range), with internal smooth animation"],
				["opts.label", "Optional label string on the left of the progress bar"],
				["opts.indeterminate", "true shows a looping sliding indeterminate progress segment"],
				["opts.width", "Progress track width in pixels, default 64 (takes 64 when <=0)"],
				["Return Value", "true"],
			],
		},
		"kbd": {
			"intro": "Keyboard keycap (cui_kbd) draws small monospace bold keycaps for shortcut hints. Input string is split by spaces: each space-separated word is drawn as its own small keycap with a 3px gap between words. So \"Ctrl K\" draws as two adjacent keycaps [Ctrl][K]. Placed in a row container, it can share the line with descriptive text.",
			"code": "view.row_begin({\"gap\": 8, \"align\": \"center\"})\nview.cui_call(\"kbd\", [\"Ctrl Shift P\"])\nview.secondary(\"Open command palette\")\nview.spacer()\nview.cui_call(\"kbd\", [\"Ctrl S\"])\nview.secondary(\"Save file\")\nview.row_end()",
			"opts": [
				["args[0] (keys)", "Key name string with space-separated multiple keys (e.g. \"Ctrl K\", \"Alt Enter\")"],
				["Layout Note", "Widget is internally a horizontal ROW box (width fit); does not stretch horizontally by default in a column"],
				["Return Value", "true"],
			],
		},
		"scroll_to": {
			"intro": "scroll_to sets the target vertical offset of the CUI scroll region with id scroll_id to the given y (negative values clamped to 0), and the scroll region then animates smoothly to that position. scroll_id must match the string passed to cui_make_id via scroll_begin({\"id\": ...}), and is best called at the same id scope level (do not use different names inside different push_id nesting levels). Call it only when a jump is needed (such as a button click frame); do not call unconditionally every frame to avoid locking the user mouse wheel.",
			"code": "if view.button(\"Back to Top\", {\"size\": \"sm\"}):\n\tview.cui_call(\"scroll_to\", [\"demo_scroll\", 0.0])\nif view.button(\"Jump to 800px\", {\"size\": \"sm\"}):\n\tview.cui_call(\"scroll_to\", [\"demo_scroll\", 800.0])\nview.scroll_begin({\"id\": \"demo_scroll\", \"width\": 520, \"height\": 200})\n# ... multiple lines of content ...\nview.scroll_end()",
			"opts": [
				["args[0] (scroll_id)", "The id string used by the target scroll container in scroll_opts.id"],
				["args[1] (y)", "Target vertical scroll position (pixels, >=0)"],
				["Return Value", "true; only sets target offset; smooth scrolling is completed by CUI in subsequent frames"],
			],
		},
		"scroll_reveal": {
			"intro": "scroll_reveal scrolls a row (or any widget with a known id) in a scroll container into full view with minimal scroll distance: if already fully visible, it does not move at all; if clipped at top or bottom, it scrolls just enough to reveal the clipped edge; if taller than the viewport, its top aligns to the viewport top. Especially suited for keyboard up/down list selection or external buttons jumping to a specific row.",
			"code": "# row accepts three forms:\n# 1) integer cui_id (uint32)\n# 2) string row key: computed with cui_make_id in current id scope (pass \"last\" or empty string for cui_last_id)\n# In this example, called right after the target row button inside a list loop, passing \"last\" to get that row button id:\nview.scroll_begin({\"id\": \"demo_reveal_scroll\", \"width\": 520, \"height\": 200})\nfor i in range(30):\n\tview.button(\"List row %d\" % (i + 1), {\"width\": 480, \"variant\": \"ghost\"})\n\tif i == target_row:\n\t\tview.cui_call(\"scroll_reveal\", [\"demo_reveal_scroll\", \"last\"])\nview.scroll_end()",
			"opts": [
				["args[0] (scroll_id)", "Target scroll container id string (same as opts.id of scroll_begin)"],
				["args[1] (row)", "cui_id in int form; or a string (cui_make_id hash value; \"last\"/\"\" uses ui->last_id)"],
				["Return Value", "true (only adjusts target scroll offset ty by minimal delta)"],
				["Note", "Only takes effect after both the scroll area and the row have layout rectangles from the previous frame; automatically skipped on the first frame before layout"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	match page_id:
		"card":
			view.row_begin({"width": "fill", "gap": 12, "align": "start"})
			view.cui_call("card_begin", [{"id": "demo_nav_chrome_card_a", "width": 260, "pad": 16, "gap": 8}])
			view.label("Standard Card")
			view.muted("Default surface color + 1px border + 24px default padding; pad=16 is set here.")
			view.button("Button Inside Card", {"size": "sm", "variant": "secondary"})
			view.cui_call("card_end", [])
			view.cui_call("card_begin", [{"id": "demo_nav_chrome_card_b", "width": 260, "pad": 16, "muted": true, "gap": 8}])
			view.label("Muted Card (muted)")
			view.muted("With muted=true, border is removed and SURFACE_MUTED background is used.")
			view.cui_call("card_end", [])
			view.row_end()
		"card_hover":
			view.muted("Click any card below to toggle selected state (%d total clicks)" % card_click_count)
			view.row_begin({"width": "fill", "gap": 12, "align": "start"})
			for i in range(3):
				var clicked = view.cui_call("card_begin", [{
					"id": "demo_nav_chrome_hcard_%d" % i, "width": 165, "hoverable": true,
					"selected": card_selected_idx == i, "pad": 14, "gap": 6
				}])
				view.badge("Option %s" % ["A", "B", "C"][i], {"tone": "accent" if card_selected_idx == i else "neutral"})
				view.muted("hoverable=true\nHover lift and shadow")
				view.cui_call("card_end", [])
				if clicked:
					card_selected_idx = i
					card_click_count += 1
			view.row_end()
		"accordion":
			view.box_begin({"width": 560, "gap": 0})
			var r1 = view.cui_call("accordion_begin", ["What is CUI immediate mode?", true, "demo_nav_chrome_acc_1"])
			if r1["body_open"]:
				view.text("CUI rebuilds the widget tree every frame; widgets are identified by id and keep state across frames. Any CUI widgets can also be nested inside an accordion.", {"width": "fill"})
				view.row_begin({"gap": 8})
				view.button("Panel Action A", {"size": "sm"})
				view.button("Panel Action B", {"size": "sm", "variant": "secondary"})
				view.row_end()
				# Nest an inner accordion closed by default to verify body_open=false does not mispair with outer end
				var inner = view.cui_call("accordion_begin", ["Nested Accordion (click to expand)", false, "demo_nav_chrome_acc_inner"])
				if inner["body_open"]:
					view.muted("Inner panel body text")
					view.cui_call("accordion_end", [])
				view.cui_call("accordion_end", [])
			var r2 = view.cui_call("accordion_begin", ["Advanced Rendering Options (off by default)", false, "demo_nav_chrome_acc_2"])
			if r2["body_open"]:
				view.text("More advanced option settings can be placed here.", {"width": "fill"})
				view.cui_call("accordion_end", [])
			var r3 = view.cui_call("accordion_begin", ["Shortcuts and Accessibility", false, "demo_nav_chrome_acc_3"])
			if r3["body_open"]:
				view.text("Supports pressing Tab to focus headers and Enter or Space to expand/collapse.", {"width": "fill"})
				view.cui_call("accordion_end", [])
			view.box_end()
			view.muted("acc_1 open=%s · acc_2 open=%s" % [str(view.get_ui_state("accordion:demo_nav_chrome_acc_1", true)), str(view.get_ui_state("accordion:demo_nav_chrome_acc_2", false))])
		"split":
			var sr = view.cui_call("split_begin", ["demo_nav_chrome_split_h", 0.38, {"width": 560, "height": 170, "min_first": 130, "min_second": 150}])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10, "gap": 4, "bg": "surface_muted"})
			view.label("File Tree (Left Pane)")
			view.muted("Ratio %.2f · Drag the divider to try" % float(sr["ratio"]))
			view.cui_call("nav_item", ["Sample Nav Item", {"icon": "folder", "selected": true}])
			view.box_end()
			view.cui_call("split_next", [])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10, "gap": 6})
			view.label("Editor Area (Right Pane)")
			view.text("Dragging the center divider adjusts left and right pane width ratios in real time; minimum widths are constrained by min_first and min_second.", {"width": "fill"})
			view.box_end()
			view.cui_call("split_end", [])
		"split_vertical":
			var sr = view.cui_call("split_begin", ["demo_nav_chrome_split_v", 0.5, {"vertical": true, "width": 560, "height": 240, "min_first": 60, "min_second": 50}])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10, "bg": "surface_muted"})
			view.label("Top: code preview (%.0f%%)" % (float(sr["ratio"]) * 100.0))
			view.code("view.cui_call(\"split_begin\", ...)")
			view.box_end()
			view.cui_call("split_next", [])
			view.box_begin({"width": "fill", "height": "fill", "pad": 10})
			view.label("Bottom: output console")
			view.muted("[info] Drag the vertical split divider with the mouse to resize top and bottom panes")
			view.box_end()
			view.cui_call("split_end", [])
		"tabs":
			var tabs_demo = view.cui_call("tabs", ["demo_nav_chrome_tabs_ul", ["Overview", "Code", "Issues", "History", "Settings"], 0, {
				"variant": "underline", "icons": ["home", "code", "circle_alert", "clock", "settings"]
			}])
			var ti = int(tabs_demo["index"])
			view.box_begin({"width": 560, "pad": 14, "gap": 6, "bg": "surface"})
			view.label(["Project Overview Panel", "Source Code Browser Panel", "Issues and Defects Panel", "Release History Panel", "Repository Preferences Panel"][ti])
			view.muted("Current index = %d, changed = %s (tabs_ex only draws the tab bar; content area is drawn by app per index)" % [ti, str(tabs_demo["changed"])])
			view.box_end()
		"tabs_pill":
			var tabs_p = view.cui_call("tabs", ["demo_nav_chrome_tabs_pill", ["All", "In Progress", "Done"], 0, {
				"variant": "pill", "icons": ["inbox", "clock", "circle_check"], "badges": ["24", "3", "21"]
			}])
			view.cui_call("tabs", ["demo_nav_chrome_tabs_pill_fw", ["Day", "Week", "Month"], 1, {
				"variant": "pill", "full_width": true
			}])
			view.gap(8)
			view.secondary("First row current filter: %s (pill style can have icons, numeric badges, and full_width)" % str(tabs_p["index"]))
		"doc_tabs":
			view.row_begin({"gap": 8})
			if view.button("Reset Tabs", {"size": "sm", "variant": "outline"}):
				dt_model = [
					{"title": "main.cpp", "icon": "code", "tooltip": "Entry source file", "dirty": false},
					{"title": "cui.h", "icon": "file", "tooltip": "Public header file", "dirty": true},
					{"title": "README.md", "icon": "file_text", "dirty": false},
					{"title": "demo.gd", "icon": "code", "dirty": false},
				]
			view.muted("Click x or middle-click to close; drag tabs to reorder (global shortcuts off in this demo)")
			view.row_end()
			var r = view.cui_call("doc_tabs", ["demo_nav_chrome_dt_main", dt_model, 0, {}])
			if int(r["close"]) >= 0 and int(r["close"]) < dt_model.size() and dt_model.size() > 1:
				dt_model.remove_at(int(r["close"]))
			var mf = int(r["move_from"])
			var mt = int(r["move_to"])
			if mf >= 0 and mf < dt_model.size() and mt >= 0:
				var mv = dt_model[mf]
				dt_model.remove_at(mf)
				dt_model.insert(clampi(mt, 0, dt_model.size()), mv)
			var sel = clampi(int(r["selected"]), 0, maxi(dt_model.size() - 1, 0))
			view.box_begin({"width": 560, "pad": 12, "gap": 4, "bg": "surface"})
			if dt_model.size() > 0:
				view.label("Current document: " + str(dt_model[sel].get("title", "")))
			view.muted("close=%d · move=(%d -> %d) · selected=%d" % [int(r["close"]), mf, mt, sel])
			view.box_end()
		"tab_bar":
			var tb_r = view.cui_call("tab_bar", ["demo_nav_chrome_tabbar_1", [
				{"icon": "home", "label": "Home"},
				{"icon": "search", "label": "Explore"},
				{"icon": "inbox", "label": "Notifications", "badge": 12},
				{"icon": "user", "label": "Profile"}
			], 0, {"width": 420}])
			view.cui_call("tab_bar", ["demo_nav_chrome_tabbar_2", [
				{"icon": "home", "label": "Home"},
				{"icon": "chart_line", "label": "Markets"},
				{"icon": "bookmark", "label": "Saved", "badge": 3},
				{"icon": "settings", "label": "Settings"}
			], 1, {"width": 420, "labels_on_selected_only": true}])
			view.muted("Top: all labels shown; bottom: labels_on_selected_only=true · current selected=%d" % int(tb_r["selected"]))
		"nav_item":
			view.box_begin({"width": 260, "pad": 8, "gap": 2, "bg": "surface_muted", "radius": 12})
			var nav_labels = ["Dashboard", "Project Files", "Team Messages", "Analytics"]
			var nav_icons = ["dashboard", "folder", "inbox", "chart_bar"]
			for i in range(nav_labels.size()):
				var nclicked = view.cui_call("nav_item", [nav_labels[i], {
					"icon": nav_icons[i], "selected": nav_sel == i, "group": "demo_nav_chrome_grp_a",
					"badge": "4" if i == 2 else ""
				}])
				if nclicked:
					nav_sel = i
			view.box_end()
			view.muted("Click sidebar nav items to switch selection (sliding highlight moves within group=\"demo_nav_chrome_grp_a\"), current index=%d" % nav_sel)
		"nav_section":
			view.box_begin({"width": 260, "pad": 8, "gap": 2, "bg": "surface", "border": 1.0, "border_color": "border", "radius": 12})
			view.cui_call("nav_section", ["Main Features"])
			for i in range(2):
				var c1 = view.cui_call("nav_item", [["Home Overview", "Favorites"][i], {"icon": ["home", "star"][i], "selected": side_sel == i, "group": "demo_nav_chrome_grp_main"}])
				if c1:
					side_sel = i
			view.cui_call("nav_section", ["Admin"])
			for j in range(2):
				var idx2 = j + 2
				var c2 = view.cui_call("nav_item", [["Members and Permissions", "System Settings"][j], {"icon": ["users", "settings"][j], "selected": side_sel == idx2, "group": "demo_nav_chrome_grp_admin"}])
				if c2:
					side_sel = idx2
			view.box_end()
			view.muted("The two groups use separate group values, so selection highlights never cross between sections")
		"breadcrumb":
			var b1 = view.cui_call("breadcrumb", [["Dashboard", "Project Management", "GodotCUI", "Extension Settings"]])
			if int(b1) >= 0:
				crumb_last = int(b1)
			view.gap(10)
			view.box_begin({"pad": 10, "bg": "surface_muted", "radius": 8, "width": 420})
			view.cui_call("breadcrumb", [["File System", "Users", "IndexZero", "Documents", "Projects"]])
			view.box_end()
			view.muted("Click ancestor links above to see returned index: last click idx = %d (-1 means not clicked yet; current page at the end is not clickable)" % crumb_last)
		"pagination":
			view.label("Wide pagination (20 pages, 560-wide container)")
			var pg1 = view.cui_call("pagination", ["demo_nav_chrome_pg_wide", 4, 20])
			view.gap(8)
			view.label("Narrow-container adaptive pagination (parent width 280, ellipsis or compact mode comparison)")
			view.box_begin({"width": 280, "pad": 4, "bg": "surface_muted", "radius": 8})
			var pg2 = view.cui_call("pagination", ["demo_nav_chrome_pg_narrow", 6, 24])
			view.box_end()
			view.muted("Pager 1 page: %d / 20 · Pager 2 page: %d / 24 (both stored internally 0-based)" % [int(pg1["page"]) + 1, int(pg2["page"]) + 1])
		"stepper":
			view.cui_call("stepper", [["Account Info", "Shipping Address", "Delivery Method", "Confirm Payment"], stepper_cur])
			view.row_begin({"gap": 8, "align": "center"})
			if view.button("Previous", {"size": "sm", "variant": "outline"}):
				stepper_cur = maxi(0, stepper_cur - 1)
			if view.button("Next", {"size": "sm", "variant": "primary"}):
				stepper_cur = mini(3, stepper_cur + 1)
			view.secondary("current = %d" % stepper_cur)
			view.row_end()
			view.gap(6)
			view.muted("Label adaptive collapsing effect in narrow container:")
			view.box_begin({"width": 290, "pad": 6, "bg": "surface_muted", "radius": 8})
			view.cui_call("stepper", [["Step 1 Details", "Step 2 Verification", "Step 3 Bank Card"], 1])
			view.box_end()
		"toolbar":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_plain", {"style": "plain"}])
			if view.cui_call("toolbar_button", ["undo", {"tooltip": "Undo", "shortcut": "Ctrl Z"}]):
				status_last = "Undo"
			view.cui_call("toolbar_button", ["redo", {"tooltip": "Redo", "shortcut": "Ctrl Y"}])
			view.cui_call("toolbar_separator", [])
			view.cui_call("toolbar_button", ["bold", {"label": "Bold"}])
			view.cui_call("toolbar_button", ["filter", {"label": "Filter", "icon": "filter"}])
			view.cui_call("toolbar_spacer", [])
			view.cui_call("toolbar_button", ["settings", {"tooltip": "Toolbar Settings"}])
			view.cui_call("toolbar_end", [])
			view.muted("Plain toolbar fills parent width (last action: %s). Overflow menu in a narrow container:")
			view.box_begin({"width": 250, "clip": true})
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_over", {"style": "plain"}])
			for i in range(7):
				view.cui_call("toolbar_button", [["copy", "pencil", "trash", "download", "upload", "link", "star"][i], {"label": "Tool%d" % (i + 1), "tooltip": "Tool %d" % (i + 1)}])
			view.cui_call("toolbar_end", [])
			view.box_end()
		"toolbar_grouped":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_grp1", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["undo_2", {"tooltip": "Undo"}])
			view.cui_call("toolbar_button", ["redo", {"tooltip": "Redo"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["search", {"label": "Find"}])
			view.cui_call("toolbar_button", ["filter", {"label": "Filter", "flyout": true}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_primary", ["sparkles", {"label": "Smart Generate"}])
			view.cui_call("toolbar_end", [])
			view.gap(8)
			view.muted("Groups collapse automatically into \"...\" menu in narrow containers:")
			view.box_begin({"width": 300, "clip": true})
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_grp2", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["bold", {"label": "Bold"}])
			view.cui_call("toolbar_button", ["italic", {"label": "Italic"}])
			view.cui_call("toolbar_button", ["underline", {"label": "Underline"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_primary", ["sparkles", {"label": "Run Generation"}])
			view.cui_call("toolbar_end", [])
			view.box_end()
		"toolbar_floating":
			view.box_begin({"width": 560, "height": 120, "pad": 14, "bg": "surface_muted", "radius": 12, "align": "center"})
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_float", {"style": "floating"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["zoom_in", {"tooltip": "Zoom In"}])
			view.cui_call("toolbar_button", ["zoom_out", {"tooltip": "Zoom Out"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_separator", [])
			view.cui_call("toolbar_button", ["sun", {"label": "Actual Size"}])
			view.cui_call("toolbar_button", ["download", {"label": "Export", "flyout": true}])
			view.cui_call("toolbar_end", [])
			view.box_end()
		"toolbar_toggle":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_tog", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			view.cui_call("toolbar_button", ["bold", {"tooltip": "Bold", "shortcut": "Ctrl B", "toggle": false, "toggle_id": "demo_nc_bold", "tone": "accent"}])
			view.cui_call("toolbar_button", ["italic", {"tooltip": "Italic", "shortcut": "Ctrl I", "toggle": true, "toggle_id": "demo_nc_italic", "tone": "accent"}])
			view.cui_call("toolbar_button", ["underline", {"tooltip": "Underline", "toggle": false, "toggle_id": "demo_nc_ul", "tone": "accent"}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_separator", [])
			view.cui_call("toolbar_button", ["lock", {"tooltip": "Lock Editing", "toggle": false, "toggle_id": "demo_nc_lock", "tone": "danger"}])
			view.cui_call("toolbar_end", [])
			var tb_on = str(view.get_ui_state("toolbar_toggle:demo_nc_bold", false))
			var ti_on = str(view.get_ui_state("toolbar_toggle:demo_nc_italic", true))
			var tl_on = str(view.get_ui_state("toolbar_toggle:demo_nc_lock", false))
			view.muted("Persisted toggle states (read via get_ui_state): bold=%s · italic=%s · lock=%s" % [tb_on, ti_on, tl_on])
		"toolbar_radio":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_rad1", {"style": "grouped"}])
			view.cui_call("toolbar_group_begin", [])
			var rr1 = view.cui_call("toolbar_radio", ["demo_nc_radio_view", ["list", "dashboard", "chart_bar"], 0, {"labels": ["List View", "Grid View", "Chart View"]}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_group_begin", [])
			var rr2 = view.cui_call("toolbar_radio", ["demo_nc_radio_align", ["arrow_left", "menu", "arrow_right"], 1, {"labels": ["Left", "Center", "Right"]}])
			view.cui_call("toolbar_group_end", [])
			view.cui_call("toolbar_end", [])
			view.muted("View mode index=%d · Alignment index=%d (internal state key toolbar_radio:<id>:index)" % [int(rr1["index"]), int(rr2["index"])])
		"toolbar_cycle":
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_cyc", {"style": "plain"}])
			var cyc1 = view.cui_call("toolbar_cycle", ["demo_nc_speed", ["1x", "1.5x", "2x", "4x"], 0, {"tooltip": "Playback Speed"}])
			var cyc2 = view.cui_call("toolbar_cycle", ["demo_nc_quality", ["SD", "HD", "UHD"], 1, {"tooltip": "Quality"}])
			view.cui_call("toolbar_spacer", [])
			view.cui_call("toolbar_button", ["refresh", {"label": "Reset Frame Rate"}])
			view.cui_call("toolbar_end", [])
			view.secondary("Speed index=%d (changed=%s) · Quality index=%d" % [int(cyc1["index"]), str(cyc1["changed"]), int(cyc2["index"])])
		"flyout_mark":
			view.row_begin({"gap": 14, "align": "center"})
			view.button("Export As...", {"variant": "outline"})
			view.cui_call("flyout_mark", [])
			view.button("Insert Element", {"variant": "secondary"})
			view.cui_call("flyout_mark", [])
			view.button("More Options")
			view.cui_call("flyout_mark", [])
			view.row_end()
			view.gap(8)
			view.cui_call("toolbar_begin", ["demo_nav_chrome_tb_fly", {"style": "floating"}])
			view.cui_call("toolbar_button", ["filter", {"label": "Filter Criteria", "flyout": true}])
			view.cui_call("toolbar_button", ["sliders", {"tooltip": "More adjustment parameters", "flyout": true}])
			view.cui_call("toolbar_end", [])
			view.muted("The small triangle sits right at the bottom-right corner of the preceding button, indicating it opens a menu or secondary panel")
		"status_bar":
			view.box_begin({"width": 560, "bg": "surface", "pad_x": 0, "pad_y": 0, "gap": 0, "border": 1.0, "border_color": "border", "radius": 10, "clip": true})
			view.box_begin({"width": "fill", "height": 120, "pad": 14})
			view.text("This is the editor body area with status bar right below. Try clicking status items at bottom right:")
			view.muted("Last status bar click: " + status_last)
			view.box_end()
			view.cui_call("status_bar_begin", ["demo_nav_chrome_sb_main", {}])
			view.cui_call("status_bar_text", ["Ready", {"icon": "circle_check", "tone": "success"}])
			view.cui_call("status_bar_item", ["main*", {"tooltip": "Current branch (has uncommitted changes)", "icon": "refresh"}])
			view.cui_call("status_bar_spacer", [])
			if view.cui_call("status_bar_item", ["Ln 24, Col 8", {"tooltip": "Line/column position"}]):
				status_last = "Clicked line/column position Ln 24, Col 8"
			if view.cui_call("status_bar_item", ["UTF-8", {"tooltip": "File Encoding"}]):
				status_last = "Clicked encoding UTF-8"
			view.cui_call("status_bar_text", ["0 Warnings", {"icon": "alert", "tone": "warning"}])
			view.cui_call("status_bar_end", [])
			view.box_end()
		"status_bar_progress":
			view.cui_call("status_bar_begin", ["demo_nav_chrome_sb_prog", {}])
			view.cui_call("status_bar_text", ["Indexing files...", {"icon": "search", "tone": "info"}])
			view.cui_call("status_bar_progress", [0.68, {"label": "Parsing", "width": 90}])
			view.cui_call("status_bar_progress", [0.0, {"indeterminate": true, "width": 70}])
			view.cui_call("status_bar_spacer", [])
			view.cui_call("status_bar_text", ["1240 / 1800", {}])
			view.cui_call("status_bar_end", [])
			view.gap(8)
			view.cui_call("status_bar_begin", ["demo_nav_chrome_sb_done", {}])
			view.cui_call("status_bar_progress", [1.0, {"label": "Export Complete", "width": 100}])
			view.cui_call("status_bar_spacer", [])
			view.cui_call("status_bar_text", ["Done 100%", {"tone": "success", "icon": "check"}])
			view.cui_call("status_bar_end", [])
		"kbd":
			view.box_begin({"width": 540, "gap": 12, "pad": 14, "bg": "surface_muted", "radius": 10})
			view.row_begin({"gap": 10, "align": "center"})
			view.label("Command Palette")
			view.cui_call("kbd", ["Ctrl Shift P"])
			view.spacer()
			view.muted("3 separate keycaps")
			view.row_end()
			view.separator()
			view.row_begin({"gap": 10, "align": "center"})
			view.label("Save File")
			view.cui_call("kbd", ["Ctrl S"])
			view.spacer()
			view.label("Undo")
			view.cui_call("kbd", ["Ctrl Z"])
			view.row_end()
			view.box_end()
			view.muted("Tip: each space-separated segment becomes an independent keycap, or can be written directly as single-line shortcut text")
		"scroll_to":
			view.row_begin({"gap": 8})
			if view.button("Scroll to top (y=0)", {"size": "sm", "variant": "outline"}):
				view.cui_call("scroll_to", ["demo_nav_chrome_st_scroll", 0.0])
			if view.button("Scroll to middle (y=420)", {"size": "sm", "variant": "secondary"}):
				view.cui_call("scroll_to", ["demo_nav_chrome_st_scroll", 420.0])
			if view.button("Scroll to bottom (y=9999)", {"size": "sm", "variant": "primary"}):
				view.cui_call("scroll_to", ["demo_nav_chrome_st_scroll", 9999.0])
			view.row_end()
			view.scroll_begin({"id": "demo_nav_chrome_st_scroll", "width": 540, "height": 190, "pad": 6, "gap": 4, "fade_edges": true})
			for i in range(40):
				view.row_begin({"gap": 10, "width": 480})
				view.badge("%02d" % (i + 1), {"tone": "accent" if i % 5 == 0 else "neutral"})
				view.secondary("Scroll content row %d - mouse wheel can also scroll freely (jump sets target y only on the click frame)" % (i + 1))
				view.row_end()
			view.scroll_end()
		"scroll_reveal":
			view.row_begin({"gap": 6})
			view.muted("Reveal row:")
			for target_i in [0, 5, 12, 20, 29]:
				if view.button("Row %d" % (target_i + 1), {"size": "sm", "variant": "outline"}):
					sr_target = target_i
					sr_pending = true
			view.row_end()
			view.scroll_begin({"id": "demo_nav_chrome_sr_scroll", "width": 540, "height": 190, "pad": 6, "gap": 4})
			for i in range(30):
				view.button("Selectable item row %02d%s" % [i + 1, "  <-- target" if i == sr_target else ""], {"width": 490, "variant": "secondary" if i == sr_target else "ghost"})
				if i == sr_target and sr_pending:
					view.cui_call("scroll_reveal", ["demo_nav_chrome_sr_scroll", "last"])
			view.scroll_end()
			if sr_pending:
				sr_pending = false
			view.muted("Rows already fully visible cause no scrolling; partially clipped rows scroll only the minimal distance")
