extends RefCounted

var tb_selected = 0
var ts_sort_col = -1
var ts_sort_desc = false
var ts_sel = 1
var ts_reveal = -1

var fs_path_text = "."
var fs_cached_path = ""
var fs_result = {"count": 0, "entries": []}

var li_selected = 1
var demo_tree_selected = "src"
var tt_event_msg = "Try right-clicking, double-clicking, using arrow keys, or dragging rows"
var ttm_action = "No action performed from the context menu yet"

var tm_root = 0
var tm_nodes = [
	{"parent": -1, "first_child": 1, "next_sibling": 3, "open": true},
	{"parent": 0, "first_child": -1, "next_sibling": 2},
	{"parent": 0, "first_child": -1, "next_sibling": -1},
	{"parent": -1, "first_child": 4, "next_sibling": -1, "open": true},
	{"parent": 3, "first_child": -1, "next_sibling": 5},
	{"parent": 3, "first_child": -1, "next_sibling": -1},
]
var tm_labels = ["Dir A", "File A1", "File A2", "Dir B", "File B1", "File B2"]

var ts_tree_root = 0
var ts_tree_nodes = [
	{"parent": -1, "first_child": 1, "next_sibling": -1, "open": true},
	{"parent": 0, "first_child": -1, "next_sibling": 2},
	{"parent": 0, "first_child": -1, "next_sibling": 3},
	{"parent": 0, "first_child": -1, "next_sibling": 4},
	{"parent": 0, "first_child": -1, "next_sibling": 5},
	{"parent": 0, "first_child": -1, "next_sibling": -1},
]
var ts_fruits = ["(Root)", "Banana", "Apple", "Cherry", "Date", "Fig"]
var ts_fruit_keys = [0.0, 2.0, 1.0, 5.0, 3.0, 4.0]

var kb_cols = [
	{"title": "To Do", "dot": "#8b93ff", "limit": 0, "cards": [
		{"id": 101, "title": "Design table keyboard navigation", "tag": "UX"},
		{"id": 102, "title": "Design tree-table drag indicator", "tag": "Visual"},
	]},
	{"title": "In Progress", "dot": "#f0b44c", "limit": 3, "cards": [
		{"id": 103, "title": "Integrate 1M-row virtual list test", "tag": "Perf"},
	]},
	{"title": "Done", "dot": "#46c98b", "limit": 0, "cards": [
		{"id": 104, "title": "Basic Table wrapper", "tag": "Milestone"},
	]},
]
var kb_next_id = 200
var kb_info = "Drag cards across columns, or click + at the top-right of a column to add a card"

var reorder_items = ["Inline data grid cell editing", "Tree-table lazy loading and sorting", "Kanban cross-column drag animation", "Breadcrumb dropdown menu", "File browser virtual scrolling"]
var reorder_order = [0, 1, 2, 3, 4]

var cs_cards = [
	{"title": "Aurora theme design", "desc": "Dark glassmorphism with soft accent colors"},
	{"title": "Responsive mobile layout", "desc": "Columns collapse by priority on narrow screens"},
	{"title": "1M-row virtual scrolling", "desc": "Only rows in the visible window are built"},
	{"title": "Keyboard accessibility focus ring", "desc": "Full arrow-key and shortcut support"},
]
var cs_info = "Hold and fling the top card left or right; fling direction affects the next card promotion animation"

var pb_main_segs = ["Users", "indexzero", "Projects", "GodotCUI", "src"]
var pb_info = "Click a middle segment to jump, or click empty space / press Ctrl+L to type a path"
var pb_menu_segs = ["Workspace", "Godot Project", "addons", "cui"]
var pb_menu_info = "Click the chevron arrow between segments to open the sibling directory menu"

var fp_save_mode = false
var fp_info = "Click a button above to open the embedded CUI file dialog (supports real disk navigation)"
var fb_info = "Double-click a folder to enter; select a file to show its full path below"

const TREE_COLS = [
	{"title": "Name", "width": 220},
	{"title": "Size", "width": 100, "align": "right"},
	{"title": "Type", "width": 130},
	{"title": "Modified", "width": 130},
]
const TT_NAMES = ["My Project", "scenes", "scripts", "player.gd", "enemy.gd", "assets", "icon.svg", "main.tscn"]
const TT_ICONS = ["folder", "folder", "folder", "file", "file", "folder", "image", "file"]
const TT_SIZES = ["—", "—", "—", "4.2 KB", "6.8 KB", "—", "1.3 KB", "2.1 KB"]
const TT_TYPES = ["Folder", "Folder", "Folder", "GDScript", "GDScript", "Folder", "SVG Vector", "Scene File"]
const TT_DATES = ["Today 10:20", "Today 09:15", "Yesterday 18:42", "Today 10:11", "Today 09:58", "Mon 14:00", "Last Wed", "Today 08:30"]


func category_name() -> String:
	return "Data, Lists & Tables"


func items() -> Array:
	return [
		{"id": "table", "title": "Basic Table", "method": "table_begin", "brief": "Striped, compact rows with aligned columns", "methods": ["table_begin", "table_end", "table_row", "table_cell_text", "table_cell_textf"]},
		{"id": "table_sort", "title": "Sortable Table", "method": "table_begin", "brief": "Clickable sortable headers and scroll-to-row", "methods": ["table_reveal_row", "table_row", "table_cell_text", "table_begin", "table_end"]},
		{"id": "table_group_row", "title": "Table Group Row", "method": "table_group_row", "brief": "Collapsible group header row with arrow", "methods": ["table_group_row"]},
		{"id": "table_cell_custom", "title": "Custom Table Cell", "method": "table_cell", "brief": "Embed progress bars, badges, and buttons in cells", "methods": ["table_cell"]},
		{"id": "data_grid", "title": "Data Grid", "method": "data_grid_begin", "brief": "Virtualized data grid for large datasets with multi-select", "methods": ["data_grid_begin", "data_grid_row", "data_grid_cell_text", "data_grid_end"]},
		{"id": "data_grid_cell_custom", "title": "Custom Grid Cell", "method": "data_grid_cell", "brief": "Compose child widgets freely inside grid cells", "methods": ["data_grid_cell", "data_grid_row", "data_grid_begin", "data_grid_end"]},
		{"id": "data_grid_cell_edit", "title": "Editable Grid Cell", "method": "data_grid_cell_edit", "brief": "Double-click or press Enter to edit and commit text", "methods": ["data_grid_cell_edit", "data_grid_edit"]},
		{"id": "virtual_list", "title": "Virtual List", "method": "virtual_list_begin", "brief": "Fixed-height list of 100k+ rows built only for visible range", "methods": ["virtual_list_begin", "virtual_list_end"]},
		{"id": "list_item", "title": "List Item", "method": "list_item", "brief": "Rows with icon, subtitle, trailing text, and avatar", "methods": ["list_item"]},
		{"id": "tree", "title": "Tree View", "method": "tree_begin", "brief": "Recursive expandable folder tree with click queries", "methods": ["tree_begin", "tree_end", "tree_clicked"]},
		{"id": "tree_cell", "title": "Tree Cell", "method": "tree_cell", "brief": "Indented collapsible tree cell inside table cells", "methods": ["tree_cell"]},
		{"id": "tree_table", "title": "Tree Table", "method": "tree_table_begin", "brief": "Multi-column tree table with expand, selection, and drag-move", "methods": ["tree_table_begin", "tree_table_row", "tree_table_name", "tree_table_depth", "tree_table_end"]},
		{"id": "tree_table_menu", "title": "Tree Table Context Menu", "method": "tree_table_menu_begin", "brief": "Context popup menu for tree table nodes", "methods": ["tree_table_menu_begin", "tree_table_menu_end"]},
		{"id": "tree_move", "title": "Tree Move", "method": "tree_move", "brief": "Sibling-chain relinking that moves nodes with subtrees", "methods": ["tree_move"]},
		{"id": "tree_sort", "title": "Tree Sort", "method": "tree_sort", "brief": "Stable merge sort for each sibling chain", "methods": ["tree_sort"]},
		{"id": "kanban", "title": "Kanban", "method": "kanban_begin", "brief": "Cross-column card drag and WIP limit counter", "methods": ["kanban_begin", "kanban_end", "kanban_column_begin", "kanban_column_end", "kanban_card_begin", "kanban_card_end"]},
		{"id": "reorder", "title": "Drag Reorder", "method": "reorder_begin", "brief": "Drag rows to smoothly swap order and update index array", "methods": ["reorder_begin", "reorder_end", "reorder_item_begin", "reorder_item_end"]},
		{"id": "carousel", "title": "Carousel", "method": "carousel_begin", "brief": "Carousel with swipe, arrows, and dot pagination", "methods": ["carousel_begin", "carousel_end", "carousel_slide_begin", "carousel_slide_end"]},
		{"id": "card_stack", "title": "Card Stack", "method": "card_stack_begin", "brief": "Fling the top card left or right to promote the next", "methods": ["card_stack_begin", "card_stack_end", "card_stack_item_begin", "card_stack_item_end"]},
		{"id": "filter_bar", "title": "Filter Bar", "method": "filter_bar", "brief": "Search box plus multi-field bitmask filter pills", "methods": ["filter_bar"]},
		{"id": "path_bar", "title": "Path Breadcrumb", "method": "path_bar", "brief": "Clickable, editable path bar with Ctrl+L support", "methods": ["path_bar"]},
		{"id": "path_bar_menu", "title": "Path Bar Menu", "method": "path_bar_menu_begin", "brief": "Sibling directory dropdown next to breadcrumb separators", "methods": ["path_bar_menu_begin", "path_bar_menu_end"]},
		{"id": "file_browser", "title": "File Browser", "method": "file_browser", "brief": "File browser with places bar, sorting, and back/forward", "methods": ["file_browser"]},
		{"id": "file_picker", "title": "File Picker", "method": "file_picker", "brief": "Embedded CUI open, save-as, and folder picker dialogs", "methods": ["file_picker"]},
		{"id": "fs_list", "title": "Directory Listing", "method": "fs_list", "brief": "Read local directory entry names, types, and sizes", "methods": ["fs_list"]},
		{"id": "treemap", "title": "Treemap", "method": "treemap", "brief": "Treemap laid out by proportional value area", "methods": ["treemap"]},
	]


func docs() -> Dictionary:
	return {
		"table": {
			"intro": "table_begin / table_end build lightweight data tables with fixed or fill column widths, left/center/right alignment, zebra striping, compact rows, row selection, and scroll-to-row. Cells can be filled quickly with table_cell_text or populated with any child widget after table_cell. Passing a sort dictionary enables clickable sort headers: clicking a header updates the persistent sort state in CUI and returns it from table_end.",
			"code": "var cols = [{\"title\": \"Name\", \"width\": 160}, {\"title\": \"Elapsed\", \"width\": 100, \"align\": \"right\"}]\nview.cui_call(\"table_begin\", [\"people_tbl\", cols, {\"striped\": true, \"compact\": true}])\nfor r in range(3):\n    view.cui_call(\"table_row\", [false])\n    view.cui_call(\"table_cell_text\", [\"Item \" + str(r)])\n    view.cui_call(\"table_cell_textf\", [\"%.1f ms\" % (r * 1.5)])\nview.cui_call(\"table_end\", [])",
			"opts": [
				["args[0] (id)", "Unique table string id; preserves sort, scroll, and focus state across frames"],
				["args[1] (columns)", "Array of Dictionaries: title, width (number or \"fill\", default fill), align (start/center/right), sortable, descending_first"],
				["opts.height", "cui_size: with a fixed height the table body scrolls vertically; otherwise it grows with content"],
				["opts.striped / compact", "striped enables alternating row backgrounds; compact sets minimum row height to 36 (default 44)"],
				["opts.selectable / plain", "selectable rows can be focused by keyboard and show a pointer cursor; plain removes outer background and rounded corners"],
				["opts.sort", "Dictionary or true enables sort state: {column: -1, descending: false, clearable: false}; state key id+\":sort\""],
				["table_row(selected)", "Starts the next row and returns whether it was clicked this frame; next row or table_end automatically closes the previous row"],
				["table_cell / table_cell_text / table_cell_textf", "table_cell() opens a cell container for child widgets; table_cell_text(text) sets text directly; table_cell_textf(text) safely wraps a preformatted string as \"%s\""],
				["table_begin / table_end return values", "table_begin returns bool; table_end returns the {column, descending, clearable} sort state Dictionary"],
			],
		},
		"table_sort": {
			"intro": "Pass a sort dictionary in table_begin opts and set sortable: true on columns to enable header click sorting. Clicking again toggles ascending/descending; with clearable: true a third click clears sorting. With a fixed table height, table_reveal_row(row) scrolls the given data row into view with minimal scrolling. Row indices count table_row call order only and exclude group rows.",
			"code": "view.cui_call(\"table_begin\", [\"sort_tbl\", cols, {\"height\": 200, \"sort\": {\"column\": -1, \"clearable\": true}}])\nview.cui_call(\"table_reveal_row\", [5])\nfor r in range(rows.size()):\n    if view.cui_call(\"table_row\", [r == sel]):\n        sel = r\n    view.cui_call(\"table_cell_text\", [str(rows[r][0])])\nvar sort = view.cui_call(\"table_end\", [])",
			"opts": [
				["opts.sort.column", "Current sorted column index (-1 for unsorted); updates automatically when a header is clicked and is also returned in the table_end dictionary"],
				["opts.sort.descending", "Whether sorting is currently descending; set descending_first: true on a column to make the first click sort descending"],
				["opts.sort.clearable", "When true, sort cycle is ascending -> descending -> unsorted (column=-1)"],
				["table_reveal_row(row)", "Call between table_begin and table_end; only takes effect when opts.height is set on the table"],
				["table_row return value", "bool: whether the row was clicked this frame (can be combined with the selected argument to draw highlight)"],
			],
		},
		"table_group_row": {
			"intro": "table_group_row(open_init, opts) inserts a collapsible group header row into the current table. The first cell automatically gets an expand arrow; call table_cell_text or table_cell as usual afterwards to fill the group title and summary values. Clicking, Enter, Space, or Left/Right arrow keys toggle *open. Detail table_row entries are drawn only when the group open is true.",
			"code": "var g = view.cui_call(\"table_group_row\", [true, {\"id\": \"east\"}])\nview.cui_call(\"table_cell_text\", [\"East Region (3 items)\"])\nview.cui_call(\"table_cell_text\", [\"Summary\"])\nif bool(g[\"open\"]):\n    view.cui_call(\"table_row\", [false])\n    view.cui_call(\"table_cell_text\", [\"Shanghai\"])\n    view.cui_call(\"table_cell_text\", [\"Detail\"])",
			"opts": [
				["args[0] (open_init)", "Initial expanded bool when the group is first seen (default true)"],
				["opts.id", "Group state identifier string, mapped to bool_state key \"table_group:\" + opts.id; pass a distinct value per group"],
				["opts.disabled", "Disables toggling and focus, and grays out the arrow"],
				["opts.set_open", "One-shot forced write of the open state (for external expand/collapse buttons)"],
				["Return value", "Dictionary: {open: whether currently expanded, changed: whether open changed this frame} (the C function itself returns changed)"],
			],
		},
		"table_cell_custom": {
			"intro": "table_cell() only opens the next cell container of the current row (internally a horizontally centered row); it has no built-in text. You can then place any widgets such as badge, progress, button, or input inside it until the next table_cell or table_end automatically closes the previous cell. Ideal for action, progress, and status badge columns.",
			"code": "view.cui_call(\"table_row\", [false])\nview.cui_call(\"table_cell_text\", [\"Service A\"])\nview.cui_call(\"table_cell\", [])\nview.progress(0.72, {\"width\": 130})\nview.cui_call(\"table_cell\", [])\nif view.button(\"Restart###svc_a\", {\"size\": \"sm\"}):\n    print(\"Restart service A\")",
			"opts": [
				["table_cell()", "Takes no arguments; opens the next table cell. Do not call it twice for the same cell"],
				["Cell child widgets", "After calling table_cell, directly call native or extension methods such as view.progress / view.badge / view.button"],
				["Column width constraints", "Cell width is determined by the column width and overflowing content is clipped; give inner widgets a sensible fixed width"],
			],
		},
		"data_grid": {
			"intro": "data_grid_begin is a virtualized data grid for massive datasets: fixed sticky header, drag-resizable columns, automatic hiding of low-priority columns on narrow screens by column priority, checkbox row selection (Ctrl/Shift/Ctrl+A/Esc), keyboard cursor navigation, and header sorting. Call data_grid_row and populate cells only for the [first, last) visible range, then close with data_grid_end.",
			"code": "var g = view.cui_call(\"data_grid_begin\", [\"big_grid\", cols, 100000, {\"width\": 580, \"height\": 260, \"selected\": true, \"striped\": true}])\nfor r in range(int(g[\"first\"]), int(g[\"last\"])):\n    view.cui_call(\"data_grid_row\", [r])\n    view.cui_call(\"data_grid_cell_text\", [\"Row \" + str(r)])\n    view.cui_call(\"data_grid_cell_text\", [str(r * 3)])\nvar info = view.cui_call(\"data_grid_end\", [])\nprint(info[\"selected\"]) # per-row checked bool array",
			"opts": [
				["args", "[id, columns array, row_count, opts]; column fields are title/width (default 150)/align/sortable/fixed/priority/descending_first"],
				["opts.width / opts.height / row_height", "Grid width and height (cui_size, default fill) and row height (default 40)"],
				["opts.selected", "Pass true to enable the checkbox column with an internally allocated persistent bool array, or pass an initial bool array; state key id+\":dg_selected\""],
				["opts.hide_checkboxes", "Hides the left checkbox column when selected is set, while keeping click and shortcut selection"],
				["opts.sort / cursor / anchor", "sort works like table; cursor/anchor are the keyboard cursor and Shift anchor rows (persisted internally under id+\":cursor\" / id+\":anchor\")"],
				["opts.set_cursor / set_selected", "set_cursor programmatically scrolls to a given row; read the selection state from the selected array returned by data_grid_end"],
				["Return value", "data_grid_begin returns {open, first, last, cursor, anchor}; data_grid_end returns {selected (Array or null), cursor, anchor, sort}; data_grid_row returns whether the row was clicked"],
			],
		},
		"data_grid_cell_custom": {
			"intro": "Call data_grid_cell() inside a visible row to open the next grid cell container, then place badges, labels, progress bars, buttons, etc. inside the same cell; call data_grid_cell() again to advance to the next column. Hidden columns (triggered by priority) also receive their corresponding cell calls, so the column loop count always matches the column definitions.",
			"code": "for r in range(int(g[\"first\"]), int(g[\"last\"])):\n    view.cui_call(\"data_grid_row\", [r])\n    view.cui_call(\"data_grid_cell\", [])\n    view.badge(\"High Priority\", {\"tone\": \"warning\"})\n    view.label(\"Task \" + str(r))\n    view.cui_call(\"data_grid_cell_text\", [\"Numeric\"])",
			"opts": [
				["data_grid_cell()", "Opens the next cell of the current row and returns immediately; subsequent child widgets render inside it until the next cell/row/end"],
				["data_grid_cell_text(text)", "Internally calls data_grid_cell once, then places single-line ellipsized text (right-aligned columns automatically enable tabular numbers)"],
			],
		},
		"data_grid_cell_edit": {
			"intro": "data_grid_cell_edit(buf_id, opts) is a complete editable text cell: double-click the cell or press Enter on the keyboard cursor row to start editing; Enter or clicking elsewhere commits, and Esc reverts. data_grid_edit(buf_id, opts) does not create a new cell; instead it puts the same editor inside the currently open data_grid_cell (ideal after an avatar or prefix badge).",
			"code": "view.cui_call(\"data_grid_row\", [r])\nview.cui_call(\"data_grid_cell_text\", [\"Read-only\"])\nvar e = view.cui_call(\"data_grid_cell_edit\", [\"cell_name_\" + str(r), {\"text\": \"Initial name\"}])\nview.cui_call(\"data_grid_cell\", [])\nview.badge(\"Tag\", {\"size\": \"sm\"})\nvar e2 = view.cui_call(\"data_grid_edit\", [\"cell_note_\" + str(r), {\"text\": \"Note\"}])",
			"opts": [
				["args[0] (buf_id)", "Unique identifier string for the text buffer; the tstate buffer key is buf_id (also readable via get_ui_state)"],
				["opts.text / opts.cap", "Initial text and byte capacity cap (default 1024) when the buffer is first created"],
				["Return value", "Dictionary: {committed / changed: true when a commit completed with changes (or Enter was pressed), text: current text}; reverting with Esc does not set committed"],
			],
		},
		"virtual_list": {
			"intro": "virtual_list_begin opens a scroll viewport for a fixed-height row virtual list and returns the {first, last} visible range (including a small buffer above and below). Only build content with height strictly equal to row_height for rows in that range; CUI generates top and bottom spacers automatically, so even 100k to 1M rows only need a few dozen nodes.",
			"code": "var v = view.cui_call(\"virtual_list_begin\", [\"vlist_main\", 100000, 36.0, 260])\nfor i in range(int(v[\"first\"]), int(v[\"last\"])):\n    view.box_begin({\"dir\": \"row\", \"height\": 36, \"width\": \"fill\", \"align\": \"center\", \"pad_x\": 12})\n    view.label(\"Row %d\" % i)\n    view.box_end()\nview.cui_call(\"virtual_list_end\", [])",
			"opts": [
				["args[0..3]", "In order: id string, total row count, row_height (default 36), and visible height (cui_size, e.g. 260 numeric points)"],
				["Return value / pairing", "virtual_list_begin returns {first, last}; virtual_list_end closes the list (it can also be omitted and auto-closed at end of frame)"],
				["Row content height", "Each row content height should match row_height (wrap in a box_begin with fixed height); otherwise fixed spacers will cause offset drift"],
			],
		},
		"list_item": {
			"intro": "list_item(title, opts) draws a clickable compact list row, supporting a leading icon or avatar (pass a name in avatar for a circular initial avatar), a subtitle below the main title, muted trailing text on the right, and a selected background. Returns true if clicked this frame.",
			"code": "if view.cui_call(\"list_item\", [\"design_spec.pdf\", {\"icon\": \"file\", \"subtitle\": \"2.4 MB · modified yesterday\", \"trailing\": \"PDF\", \"selected\": sel == 0}]):\n    sel = 0\nview.cui_call(\"list_item\", [\"Lin Xiao\", {\"avatar\": \"Lin Xiao\", \"subtitle\": \"Product Designer\", \"trailing\": \"Online\"}])",
			"opts": [
				["args[0] (title)", "Main list item title (also used to generate internal id; do not duplicate within the same parent container)"],
				["opts.icon / avatar", "Leading icon name (e.g. file, folder, user) or avatar name (avatar replaces icon when non-empty)"],
				["opts.subtitle / trailing", "Second-line subtitle (row height becomes 52 when set) and right-aligned muted small text"],
				["opts.selected", "Highlight background for selected state"],
				["Return value", "bool: whether clicked this frame"],
			],
		},
		"tree": {
			"intro": "tree_begin(label, open_init, opts) is a classic indented tree node: a chevron on the left, folder/file icon, and text. It opens a child container and returns true only when is_open is true; call tree_end after rendering children only when it returns true. Never call tree_end when it returns false. tree_clicked() right after tree_begin returns whether that row was clicked.",
			"code": "if view.cui_call(\"tree_begin\", [\"src\", true, {}]):\n    # leaf:true nodes return false, do not open a child container, never call tree_end\n    view.cui_call(\"tree_begin\", [\"main.cpp\", true, {\"leaf\": true}])\n    if view.cui_call(\"tree_begin\", [\"sub\", false, {}]):\n        view.cui_call(\"tree_end\", [])\n    view.cui_call(\"tree_end\", [])",
			"opts": [
				["args[0..2]", "label display text, open_init initial expanded bool (default true), opts Dictionary"],
				["opts.icon / leaf / selected", "Custom leading icon (defaults to folder/file icon based on open state); leaf nodes have no arrow and do not change open; selected highlights the row"],
				["open state storage", "Default bool_state key \"tree_open:\" + label, overridable with opts.state_key; opts.set_open forces a value"],
				["Return value and pairing rules", "Returns current is_open (whether the child container is open). Call tree_end once only when true; do not call tree_end for leaf or collapsed nodes returning false"],
				["tree_clicked()", "Call immediately after tree_begin; returns whether this node was clicked this frame (a child tree_begin overwrites this flag)"],
			],
		},
		"tree_cell": {
			"intro": "tree_cell(label, depth, has_children, open_init, icon, opts) draws a tree cell with indentation, collapse arrow, and icon inside a table or grid cell. Clicking the arrow toggles the internal persistent open and returns changed. It is a self-contained component and needs no paired end; use it after table_cell() or data_grid_cell().",
			"code": "view.cui_call(\"table_row\", [false])\nview.cui_call(\"table_cell\", [])\nvar r = view.cui_call(\"tree_cell\", [\"src\", 0, true, true, \"folder\", {\"state_key\": \"tc_src\"}])\nview.cui_call(\"table_cell_text\", [\"—\"])\nvar is_open = bool(view.get_ui_state(\"tc_src\", true))",
			"opts": [
				["args[0..4]", "label text, depth indentation level (18 points per level), has_children whether to show chevron, open_init initial expanded bool, icon name (empty string for no icon)"],
				["opts.state_key / set_open", "Persistence key for open (default \"tree_cell:\" + label) and one-shot forced open value"],
				["Return value", "Dictionary: {changed: whether clicking the arrow toggled it this frame, open: current open value}; can also be read with get_ui_state(state_key, initial)"],
			],
		},
		"tree_table": {
			"intro": "tree_table_begin builds a multi-column tree table on top of the data grid. Nodes are linked by indices (parent / first_child / next_sibling / flags), and C++ persists the node array per table id so CUI_TREE_OPEN and CUI_TREE_SELECTED flags survive across frames. Loop tree_table_row until it returns -1, using tree_table_name for the first cell of each row and data_grid_cell_text for the remaining columns. Supports keyboard expand/navigation, drag-and-drop (draggable), and right-click menus via tree_table_menu_begin.",
			"code": "var nodes = [{\"parent\": -1, \"first_child\": 1, \"next_sibling\": -1, \"open\": true},\n             {\"parent\": 0, \"first_child\": -1, \"next_sibling\": -1}]\nview.cui_call(\"tree_table_begin\", [\"files_tt\", cols, nodes, {\"width\": 580, \"height\": 240, \"guides\": true}])\nvar n = view.cui_call(\"tree_table_row\", [])\nwhile int(n) >= 0:\n    view.cui_call(\"tree_table_name\", [names[int(n)], icons[int(n)]])\n    view.cui_call(\"data_grid_cell_text\", [\"1 KB\"])\n    n = view.cui_call(\"tree_table_row\", [])\nvar ev = view.cui_call(\"tree_table_end\", [])",
			"opts": [
				["args", "[id, columns (same grid_column as data_grid), nodes array, opts]; node fields parent/first_child/next_sibling/flags or convenience bools open/selected/has_children/loading"],
				["opts.width / height / row_height", "Tree table width, height, and row height (default row height 32)"],
				["opts.root", "Head node index of the top-level sibling chain (default 0); opts.set_root modifies the internal persistent root"],
				["opts.guides / draggable", "guides draws thin vertical indent guide lines; draggable enables row dragging and returns dropped/drop_target/drop_where from end"],
				["opts.sort / cursor", "sort enables header sort state; cursor is the keyboard-focused node index"],
				["CUI_TREE_* constants", "HAS_CHILDREN=1(1<<0), OPEN=2(1<<1), SELECTED=4(1<<2), LOADING=8(1<<3); for lazy loading, read these nodes when ev.load is non-empty and fill in child nodes (changing node array size or reset_nodes:true re-imports the passed array)"],
				["tree_table_row / depth / name", "tree_table_row returns the node index of the next visible row or -1; tree_table_name(label, icon) renders the first cell (already includes cell internally); tree_table_depth() returns current row depth (0 at top level)"],
				["tree_table_end return value", "Dictionary: activated, expanded, collapsed, load/load_count (Array/int), selection_changed, sort_changed, dropped/drop_count (Array/int), drop_target, drop_where, plus root, cursor, sort"],
			],
		},
		"tree_table_menu": {
			"intro": "tree_table_menu_begin(id, ...) must be called every frame after the corresponding tree_table_end. When it returns true, the context menu popup layer is already open; place menu item buttons inside it and finally call tree_table_menu_end. The right-clicked node index is stored in int_state under key id+\":menu_node\"; read it with view.get_ui_state.",
			"code": "view.cui_call(\"tree_table_begin\", [\"menu_tt\", cols, nodes, {\"width\": 580, \"height\": 220}])\n# ... row and cell loop ...\nview.cui_call(\"tree_table_end\", [])\nif view.cui_call(\"tree_table_menu_begin\", [\"menu_tt\"]):\n    var node = int(view.get_ui_state(\"menu_tt:menu_node\", -1))\n    if view.button(\"Rename###tt_rename\", {\"variant\": \"ghost\"}):\n        print(\"Rename node \", node)\n    view.cui_call(\"tree_table_menu_end\", [])",
			"opts": [
				["args[0] (id)", "Must match the table id of the preceding tree_table_begin exactly"],
				["Menu target lookup", "Node index is stored in istate key \"<id>:menu_node\"; retrieve it via view.get_ui_state(\"<id>:menu_node\", -1)"],
				["Pairing rules", "Call tree_table_menu_end only when begin returns true; when false no container was opened, so end must not be called"],
			],
		},
		"tree_move": {
			"intro": "tree_move moves nodes together with their subtrees to before, inside (as last child of), or after target, preserving the given order and relinking parent/first_child/next_sibling. In pure-array mode pass an Array of node Dictionaries; it returns the new top-level head node root and the new node array. It also supports a persistent mode with a tree_table id string as the first argument, directly modifying that tree table internal nodes (ideal for handling drag-drop events).",
			"code": "# Pure-array mode: move indices [1, 2] before node 3 (where: \"before\" / \"inside\" / \"after\" or 0/1/2)\nvar r = view.cui_call(\"tree_move\", [nodes, root_idx, [1, 2], 3, \"before\"])\nnodes = r[\"nodes\"]\nroot_idx = int(r[\"root\"])\n# Persistent mode (for tree_table drag-drop events):\n# view.cui_call(\"tree_move\", [\"my_tt_id\", root_idx, ev[\"dropped\"], ev[\"drop_target\"], ev[\"drop_where\"]])",
			"opts": [
				["args positional arguments", "[nodes array or tree table id string, root, move index array, target node, where position]"],
				["where", "0 / \"before\" (before target), 1 / \"inside\" (as last child of target, default), 2 / \"after\" (after target)"],
				["Return value", "Dictionary: {root: new top-level first node index, nodes: moved node Dictionary array}; persistent mode also updates root and nodes in the tree table internal holder"],
				["Safety constraints", "No move is performed and input is returned unchanged if target lies within a moved node or its subtree, move contains duplicate/out-of-range indices, or target is out of range"],
			],
		},
		"tree_sort": {
			"intro": "tree_sort performs a stable merge sort on every sibling chain of the tree and relinks next_sibling. Because C callbacks cannot directly bind GDScript Callables, this wrapper uses static comparators: pass a numeric key array or string key array matching node indices, or \"index\" / \"flags\" mode, with optional descending order.",
			"code": "# Sort by name string for each node index (keys[0] corresponds to node 0)\nvar r = view.cui_call(\"tree_sort\", [nodes, root_idx, keys_array, false])\nnodes = r[\"nodes\"]\nroot_idx = int(r[\"root\"])\n# Built-in modes: \"index\" by node index, \"flags\" by flag bits; tree table id string can also sort internal nodes directly",
			"opts": [
				["args[0..3]", "[nodes array or tree table id, root top-level head index, keys or mode, descending bool]; pass null/omit root in persistent mode to use internal root"],
				["keys_or_mode (arg2)", "Numeric array (compared by value), string array (compared lexicographically), \"index\" (default by index), or \"flags\" (by integer flags)"],
				["descending (arg3)", "true for descending, false for ascending (default false); equal keys keep their original relative order (stable sort)"],
				["Return value", "Dictionary: {root: new top-level first node index, nodes: sorted node Dictionary array}"],
			],
		},
		"kanban": {
			"intro": "kanban consists of columns and draggable cards. The C side only reports drop targets and does not modify your data structures directly: when kanban_end returns dropped as true, move the card in your own array according to card/from_column/to_column/to_index. The bool return value of kanban_column_begin indicates whether the \"+\" button at the top-right was clicked (the column container itself always opens and must be paired with column_end); kanban_card_begin return value is whether the card was clicked (also always pair with card_end).",
			"code": "view.cui_call(\"kanban_begin\", [\"board\"])\nfor c in range(cols.size()):\n    var add = view.cui_call(\"kanban_column_begin\", [cols[c][\"title\"], cols[c][\"cards\"].size(), {\"width\": 220}])\n    if add:\n        add_new_card(c)\n    for card in cols[c][\"cards\"]:\n        if view.cui_call(\"kanban_card_begin\", [card[\"id\"]]):\n            print(\"Clicked card \", card[\"id\"])\n        view.label(card[\"title\"])\n        view.cui_call(\"kanban_card_end\", [])\n    view.cui_call(\"kanban_column_end\", [])\nvar ev = view.cui_call(\"kanban_end\", [])\nif ev[\"dropped\"]:\n    # First take and remove the card from from_column, then insert it at to_index in to_column\n    pass",
			"opts": [
				["kanban_begin(id) / kanban_end", "Begin/end kanban; end returns {dropped, card, from_column, to_column, to_index} (dropped=false when no drag was dropped)"],
				["kanban_column_begin(title, card_count, opts)", "opts: dot color (e.g. \"#f0b44c\" or token), limit WIP limit (count turns red when exceeded, 0 for unlimited), width column width (default 280); returns whether \"+\" was clicked"],
				["kanban_card_begin(card_id)", "card_id is a unique integer card id; returns whether clicked this frame (releasing after a drag is not a click); also supports Space to pick up, arrow keys to move, Enter to drop, Esc to cancel"],
				["to_index semantics", "Position index in the target column excluding the dragged card itself; remove the card from the source column first, then insert into target column at to_index"],
			],
		},
		"reorder": {
			"intro": "In a reorder list, press and drag any row to reorder; other rows shift smoothly out of the way. The order array stores the display order of your item indices, persisted by C++ under id and rewritten in place on drop commit. reorder_begin directly returns the latest order array; GDScript calls reorder_item_begin(pos) by position pos and draws item order[pos] in the row.",
			"code": "order = view.cui_call(\"reorder_begin\", [\"my_reorder\", order])\nfor pos in range(order.size()):\n    view.cui_call(\"reorder_item_begin\", [pos])\n    view.label(items[int(order[pos])])\n    view.cui_call(\"reorder_item_end\", [])\nvar changed = view.cui_call(\"reorder_end\", [])",
			"opts": [
				["reorder_begin(id, order_array)", "Returns the current (latest after drop commit) Array of integer index order; order is persisted internally and reinitialized from the passed array when its length changes"],
				["reorder_item_begin(position)", "position is the display position 0..count-1 (C internally reads order[position] as the row id)"],
				["reorder_end()", "Returns bool: whether order changed due to a drag drop this frame (C limits to at most 256 items)"],
			],
		},
		"carousel": {
			"intro": "carousel is a carousel widget supporting drag swipe, trackpad horizontal scrolling, left/right arrows, bottom pagination dots, and Left/Right keyboard keys. Between carousel_begin and carousel_end, call carousel_slide_begin / carousel_slide_end for every slide (every slide is built, and CUI arranges them by offset inside the clipped viewport).",
			"code": "view.cui_call(\"carousel_begin\", [\"tour_car\", 4, 0, {\"height\": 200, \"loop\": true}])\nfor k in range(4):\n    view.cui_call(\"carousel_slide_begin\", [])\n    view.heading(\"Slide %d\" % (k + 1), 2)\n    view.label(\"Drag or click the side arrows to switch\")\n    view.cui_call(\"carousel_slide_end\", [])\nview.cui_call(\"carousel_end\", [])",
			"opts": [
				["args", "[id, count slide count, index_init initial slide index, opts]; current slide index is persisted in int_state key id+\":index\""],
				["opts.height", "Carousel viewport height in points (default 220)"],
				["opts.auto_advance", "Auto-advance interval in seconds (0 disables; timer pauses on hover)"],
				["opts.gap / no_arrows / no_dots / loop", "Gap between slides (default 12), hide hover arrows, hide bottom dots, loop around ends"],
				["opts.set_index", "One-shot set of current slide index (e.g. external button jumping to a specific slide)"],
			],
		},
		"card_stack": {
			"intro": "card_stack is an interactive stack of cards. The top card can be held and flung left or right (or via Left/Right arrow keys), while the remaining cards scale by depth and shift down behind it. CUI draws the top card last at each frame end. A non-zero return from end indicates the fling direction of the top card (-1 left / +1 right), at which point the caller should remove or rotate its top card data.",
			"code": "view.cui_call(\"card_stack_begin\", [\"deck\", cards.size(), {\"width\": 320, \"height\": 220, \"visible\": 3}])\nfor depth in range(cards.size()):\n    view.cui_call(\"card_stack_item_begin\", [depth]) # 0 is the top card\n    view.heading(cards[depth], 3)\n    view.cui_call(\"card_stack_item_end\", [])\nvar dir = view.cui_call(\"card_stack_end\", [])\nif int(dir) != 0:\n    cards.pop_front() # or rotate to the back for an endless deck",
			"opts": [
				["args", "[id, count card count, opts]; build by calling item_begin/end in order for depth 0..count-1"],
				["opts.width / height / visible", "Deck width (default 320), card height (default 320), and visible depth count (default 3; deeper cards are hidden and non-interactive)"],
				["card_stack_end return value", "int: direction the top card left: -1 (left) / +1 (right) / 0 (no fling this frame)"],
			],
		},
		"filter_bar": {
			"intro": "filter_bar renders a search input, several clickable filter pills with multi-select options, and a \"+ Filter\" add menu. selected[i] is the uint32 bitmask of checked options for field i (up to 32 options, one bit each), persisted by C++ under id; filter your own list using the masks.",
			"code": "var fields = [{\"name\": \"Status\", \"icon\": \"circle_check\", \"options\": [\"In Progress\", \"Done\"]},\n              {\"name\": \"Assignee\", \"icon\": \"user\", \"options\": [\"Xiao Lin\", \"Mina\"]}]\nvar r = view.cui_call(\"filter_bar\", [\"task_filter\", fields, [0, 0], \"\"])\nprint(r[\"selected\"], r[\"search\"], r[\"changed\"])",
			"opts": [
				["args", "[id, fields array, selected initial mask array, search initial text]"],
				["fields[i] field", "name field name, icon icon name, options option string array (up to 32 items)"],
				["Persistent state keys", "Mask array is stored in an internal holder (key id+\":filter_sel\", reset when initial array length/field count changes); search text key is id+\":filter_search\" (tstate, readable with get_ui_state)"],
				["Return value", "Dictionary: {changed: whether filter or search changed this frame, selected: current uint32 mask int array per field, search: current search text}; clearing the search box and the Clear all button work automatically"],
			],
		},
		"path_bar": {
			"intro": "path_bar is a breadcrumb for file or scene paths; middle segments automatically collapse into a \"...\" menu when width is insufficient. Clicking a segment returns its clicked index (clicking the last segment enters text input mode by default); clicking empty space or pressing Ctrl+L switches to a path input box, where Enter submits the submitted string and Esc or clicking outside cancels. With menus: true, combine with path_bar_menu_begin to support separator dropdown menus.",
			"code": "var r = view.cui_call(\"path_bar\", [\"crumb\", [\"Users\", \"dev\", \"Projects\", \"app\"], {\"icon\": \"folder\", \"width\": 560}])\nif int(r[\"clicked\"]) >= 0:\n    print(\"Clicked segment \", r[\"clicked\"])\nif r[\"submitted\"] != null:\n    print(\"Submitted path: \", r[\"submitted\"])",
			"opts": [
				["args", "[id, segments string array, opts]"],
				["opts.icon", "Small icon name shown before the first segment (e.g. folder, folder_open)"],
				["opts.text / placeholder", "Initial input text when entering edit mode (default joins segments with \"/\") and placeholder hint"],
				["opts.size / width", "Widget size preset \"sm\"/\"md\"/\"lg\" (default md) and width (default fill)"],
				["opts.menus / no_edit", "menus: true renders clickable dropdown arrows at separator positions (requires path_bar_menu_begin); no_edit disables text edit mode"],
				["Return value", "Dictionary: {clicked: clicked non-last segment index (or segment index chosen in \"...\" menu), otherwise -1, submitted: path string submitted with Enter or null, editing: whether currently in text input state}"],
			],
		},
		"path_bar_menu": {
			"intro": "When path_bar enables opts.menus, clicking the chevron between segments requests a menu of child directories for the segment preceding that separator. Call path_bar_menu_begin(id) every frame after path_bar; when it returns true, populate menu items and call path_bar_menu_end at the end. The index of the preceding segment is stored in id+\":menu_segment\".",
			"code": "var r = view.cui_call(\"path_bar\", [\"crumb_m\", segs, {\"menus\": true, \"width\": 560}])\nif view.cui_call(\"path_bar_menu_begin\", [\"crumb_m\"]):\n    var seg = int(view.get_ui_state(\"crumb_m:menu_segment\", 0))\n    if view.button(\"Child Dir A###pbm_0\", {\"variant\": \"ghost\"}):\n        # Navigate to segs[0..seg] and append the selected child directory\n        pass\n    view.cui_call(\"path_bar_menu_end\", [])",
			"opts": [
				["args[0] (id)", "Must match the id of the preceding path_bar (C finds path_bar state by id internally)"],
				["Separator index lookup", "Key id+\":menu_segment\" (read via view.get_ui_state); means the menu lists children of segment index segment"],
				["path_bar_menu_end", "Call only when path_bar_menu_begin returns true"],
			],
		},
		"file_browser": {
			"intro": "file_browser is a complete embedded local file browser: back/forward/up toolbar, editable path_bar, places sidebar, and a file list sorted by name/modified date/size (only visible rows are built). Double-click or Enter enters folders or selects files. path is persisted in a C++ tstate buffer and updates automatically with navigation.",
			"code": "var r = view.cui_call(\"file_browser\", [\"fb_main\", \".\", {\"width\": 600, \"height\": 320}])\nif r[\"picked\"] != null:\n    print(\"Double-clicked file: \", r[\"picked\"])\nview.label(\"Current directory: \" + str(r[\"path\"]))",
			"opts": [
				["args", "[id, initial_path initial directory string (default \".\"), opts]"],
				["Path state and capacity", "path buffer tstate key is id+\":path\" (cap set by opts.path_cap, default 1024); opts.set_path can proactively navigate to a directory"],
				["opts.width / height", "Browser width and height (default width fill, height 380)"],
				["opts.filter / folders_only / hidden", "Filename filter pattern such as \"*.png;*.jpg\", show folders only, show hidden files"],
				["opts.no_places / places / max_entries", "Hide the left places sidebar; custom places path array; maximum entries (default 20000)"],
				["Return value", "Dictionary: {path: current directory path string, picked: full path of file double-clicked/Enter-selected or null, selected: full path of current selection or null, navigated: whether directory changed this frame, error: directory read failed}; picked/selected pointers in C result are immediately copied to GDScript Strings"],
			],
		},
		"file_picker": {
			"intro": "file_picker is an open/save/folder modal dialog drawn inside the CUI canvas (not a native OS dialog). The open pointer is maintained persistently by C++ bstate: on confirming selection or canceling/Esc, *open automatically becomes false; only on the confirming frame does it return confirmed=true and write the chosen full path into the out buffer.",
			"code": "# Pass opts[\"set_open\"] = true on the button click frame to open the dialog\nvar opts = {\"title\": \"Select Image\", \"filter\": \"*.png;*.jpg\", \"filter_label\": \"Images\"}\nif view.button(\"Open File Picker...###fp_btn\"):\n    opts[\"set_open\"] = true\nvar r = view.cui_call(\"file_picker\", [\"my_picker\", false, \"\", opts])\nif bool(r[\"confirmed\"]):\n    print(\"Selected path: \", r[\"path\"])",
			"opts": [
				["args", "[id, open_init initial open bool, out_init initial text for result path, opts]"],
				["opts.set_open", "On a frame passing {\"set_open\": true}, force the dialog open state to true (on frames without it, keep the open/closed state maintained by CUI)"],
				["opts.title / save / folders", "Dialog title; save: true shows filename input and Save button; folders: true selects folders only"],
				["opts.start / name", "Initial directory to open and initial filename in save mode"],
				["opts.filter / filter_label", "File filter pattern (e.g. \"*.png;*.jpg\") and bottom filter description text"],
				["State keys and return value", "open key id+\":picker_open\", out buffer key id+\":picker_out\" (cap set by opts.out_cap, default 1024); returns {confirmed/changed: true on the frame selection is confirmed, open: current open state, path: latest output path text}"],
			],
		},
		"fs_list": {
			"intro": "fs_list is a direct utility wrapper around CUI local directory listing function cui_fs_list. It reads the given directory (excluding . and ..) and returns entry name, whether it is a directory, byte size, and Unix modification time. The name pointer in the C struct points to a temporary buffer; the wrapper immediately converts it to a GDScript String, so returned data can be safely kept across frames.",
			"code": "var r = view.cui_call(\"fs_list\", [\".\", 512, false, 65536])\n# r.count >= 0 means success (-1 means directory missing or unreadable); r.entries is the entry array\nfor e in r[\"entries\"]:\n    print(e[\"name\"], \" dir=\", e[\"dir\"], \" size=\", e[\"size\"])",
			"opts": [
				["args", "[path directory path, cap max entries to read (default 512), hidden include hidden files (default false), names_cap name buffer bytes (default 65536)]; C user/out/names pointers are managed internally by the wrapper"],
				["Return value", "Dictionary: {count: number of entries read (-1 on failure), entries: Array of {name: String, dir: bool, size: int, modified: int}}"],
				["Usage frequency tip", "Disk reads have IO cost; call and cache results on path changes or refresh button clicks rather than listing unconditionally every frame"],
			],
		},
		"treemap": {
			"intro": "treemap computes nested areas proportional to each item value of the total and draws a treemap. Rectangles are ordered from largest to smallest; hovering shows value and share tooltips, and clicking a rectangle selects/deselects it (clicking the same rectangle again clears selection). Colors default to the theme series palette, or specify color per item.",
			"code": "var items = [{\"label\": \"Engine Core\", \"value\": 42}, {\"label\": \"Renderer\", \"value\": 28}, {\"label\": \"Editor\", \"value\": 18}]\nvar r = view.cui_call(\"treemap\", [\"disk_tm\", items, {\"width\": 560, \"height\": 260, \"format\": \"%.0f GB\", \"selectable\": true}])\nprint(\"Clicked rect: \", r[\"clicked\"], \" selected: \", r[\"selected\"])",
			"opts": [
				["args", "[id, items array, opts]; item fields: label caption, value magnitude, color optional color (\"#rrggbb\", Color, or theme token)"],
				["opts.width / height / format", "Width (default fill), height in points (default 300), and value printf format (e.g. \"%.0f GB\", default compact number)"],
				["opts.selectable / selected", "Pass selectable: true or an initial selected index to enable persistent click selection (key id+\":tm_selected\", default -1); opts.set_selected can override externally"],
				["Return value", "Dictionary: {clicked: original index of rectangle pressed this frame (-1 if not on a rectangle or no click), selected: currently selected original index (-1 if selection disabled or none)}. Note that the layout internally orders by descending value, but returned indices are original indices into items"],
			],
		},
	}


func _render_tree_node(view, label: String, open_def: bool, opts: Dictionary, kids: Array) -> void:
	var is_open = view.cui_call("tree_begin", [label, open_def, opts])
	if view.cui_call("tree_clicked", []):
		demo_tree_selected = label
	if bool(is_open):
		for k in kids:
			var kd: Dictionary = k
			_render_tree_node(view, str(kd["label"]), bool(kd.get("open", true)), kd.get("opts", {}), kd.get("kids", []))
		view.cui_call("tree_end", [])


func preview(page_id: String, view) -> void:
	match page_id:
		"table":
			var cols = [
				{"title": "Member", "width": 140},
				{"title": "Role", "width": 130},
				{"title": "Status", "width": 120},
				{"title": "Latency", "width": 120, "align": "right"},
			]
			var data = [
				["Lin Xiao", "Product Lead", "Online", 12.4],
				["Mina Chen", "Frontend Engineer", "Online", 8.9],
				["Zhou Jie", "Backend Engineer", "In Meeting", 24.1],
				["Alex Wu", "QA Engineer", "Offline", 31.5],
				["Chen Mo", "UX Designer", "Online", 10.2],
			]
			view.cui_call("table_begin", ["demo_dtt_table_main", cols, {"striped": true, "compact": true, "selectable": true}])
			for r in range(data.size()):
				if view.cui_call("table_row", [r == tb_selected]):
					tb_selected = r
				view.cui_call("table_cell_text", [str(data[r][0])])
				view.cui_call("table_cell_text", [str(data[r][1])])
				view.cui_call("table_cell_text", [str(data[r][2])])
				view.cui_call("table_cell_textf", ["%.1f ms" % data[r][3]])
			view.cui_call("table_end", [])
			view.secondary("Click any row to toggle selection · selected row index: %d (right column formatted by table_cell_textf)" % tb_selected)

		"table_sort":
			var base_rows = [
				["Alpha Build", 96, 128],
				["Beta Build", 82, 256],
				["Gamma Build", 99, 64],
				["Delta Build", 71, 512],
				["Sigma Build", 88, 192],
				["Omega Build", 64, 1024],
				["Kappa Build", 91, 384],
				["Theta Build", 77, 768],
				["Zeta Build", 85, 96],
				["Eta Build", 93, 48],
				["Iota Build", 69, 640],
				["Rho Build", 80, 320],
			]
			view.row_begin({"width": "fill", "gap": 8, "align": "center"})
			if view.button("Reveal Row 10###dtt_ts_reveal", {"size": "sm", "variant": "outline"}):
				ts_reveal = 9
			if view.button("Clear Sort###dtt_ts_clear", {"size": "sm", "variant": "ghost"}):
				ts_sort_col = -1
			view.row_end()
			var rows_sorted = base_rows.duplicate(true)
			if ts_sort_col >= 0:
				rows_sorted.sort_custom(func(a, b):
					var va = float(a[ts_sort_col])
					var vb = float(b[ts_sort_col])
					if ts_sort_desc:
						return va > vb
					return va < vb
				)
			var cols = [
				{"title": "Build Name", "width": 200, "sortable": true},
				{"title": "Score", "width": 140, "align": "right", "sortable": true, "descending_first": true},
				{"title": "Artifact Size (KB)", "width": 170, "align": "right", "sortable": true, "descending_first": true},
			]
			view.cui_call("table_begin", ["demo_dtt_table_sort", cols, {
				"height": 210, "striped": true, "selectable": true,
				"sort": {"column": ts_sort_col, "descending": ts_sort_desc, "clearable": true},
			}])
			if ts_reveal >= 0:
				view.cui_call("table_reveal_row", [ts_reveal])
				ts_reveal = -1
			for r in range(rows_sorted.size()):
				if view.cui_call("table_row", [r == ts_sel]):
					ts_sel = r
				view.cui_call("table_cell_text", [str(rows_sorted[r][0])])
				view.cui_call("table_cell_text", [str(rows_sorted[r][1])])
				view.cui_call("table_cell_text", [str(rows_sorted[r][2])])
			var ts_end = view.cui_call("table_end", [])
			if not ts_end.is_empty():
				ts_sort_col = int(ts_end["column"])
				ts_sort_desc = bool(ts_end["descending"])
			view.secondary("Click headers to cycle asc/desc/none sort · current sort column %d, descending %s, selected row %d" % [ts_sort_col, str(ts_sort_desc), ts_sel])

		"table_group_row":
			var gcols = [
				{"title": "Region / Node", "width": 240},
				{"title": "Instances", "width": 140, "align": "right"},
				{"title": "Avg Load", "width": 160, "align": "right"},
			]
			view.cui_call("table_begin", ["demo_dtt_table_grp", gcols, {"striped": true, "selectable": true}])
			var ga = view.cui_call("table_group_row", [true, {"id": "demo_dtt_east"}])
			view.cui_call("table_cell_text", ["East Region (click arrow or row to collapse)"])
			view.cui_call("table_cell_text", ["12"])
			view.cui_call("table_cell_text", ["42%"])
			if bool(ga["open"]):
				for n in ["Shanghai-01", "Shanghai-02", "Hangzhou-01"]:
					view.cui_call("table_row", [false])
					view.cui_call("table_cell_text", [n])
					view.cui_call("table_cell_text", ["4"])
					view.cui_call("table_cell_text", ["38%"])
			var gb = view.cui_call("table_group_row", [false, {"id": "demo_dtt_west"}])
			view.cui_call("table_cell_text", ["West Region (collapsed by default)"])
			view.cui_call("table_cell_text", ["8"])
			view.cui_call("table_cell_text", ["27%"])
			if bool(gb["open"]):
				for n in ["Chengdu-01", "Xi'an-02"]:
					view.cui_call("table_row", [false])
					view.cui_call("table_cell_text", [n])
					view.cui_call("table_cell_text", ["4"])
					view.cui_call("table_cell_text", ["25%"])
			view.cui_call("table_end", [])
			view.secondary("East group changed=%s · West group changed=%s (open persisted across frames by bstate)" % [str(ga["changed"]), str(gb["changed"])])

		"table_cell_custom":
			var ccols = [
				{"title": "Service", "width": 130},
				{"title": "Uptime", "width": 170},
				{"title": "Status", "width": 120},
				{"title": "Action", "width": 140},
			]
			var sdata = [
				["Gateway", 0.99, "Running", "success", "success"],
				["Auth Center", 0.86, "High Load", "warning", "warning"],
				["Search Cluster", 0.62, "Alert", "danger", "danger"],
			]
			view.cui_call("table_begin", ["demo_dtt_table_cc", ccols, {}])
			for r in range(sdata.size()):
				view.cui_call("table_row", [false])
				view.cui_call("table_cell_text", [str(sdata[r][0])])
				view.cui_call("table_cell", [])
				view.progress(sdata[r][1], {"width": 140, "height": 6.0})
				view.cui_call("table_cell", [])
				view.badge(sdata[r][2], {"tone": sdata[r][3], "dot": true, "size": "sm"})
				view.cui_call("table_cell", [])
				if view.button("Restart###dtt_cc_restart_%d" % r, {"size": "sm", "variant": "outline"}):
					tb_selected = r
			view.cui_call("table_end", [])
			view.secondary("Columns 2-4 of each row are native widgets placed after table_cell (last restarted row %d)" % tb_selected)

		"data_grid":
			var gcols = [
				{"title": "Name", "width": 150, "sortable": true},
				{"title": "Department", "width": 120},
				{"title": "Perf Score", "width": 100, "align": "right", "sortable": true, "descending_first": true},
				{"title": "Email Note (hidden by priority on narrow screens)", "width": 190, "priority": 1},
			]
			var names = ["Lin Xiao", "Mina Chen", "Zhou Jie", "Alex Wu", "Chen Mo", "Sara Li", "Zhao Yiming", "Wang Ke"]
			var depts = ["Product", "R&D", "Design", "QA"]
			var g = view.cui_call("data_grid_begin", ["demo_dtt_dg_main", gcols, 5000, {
				"width": 600, "height": 250, "row_height": 36, "striped": true, "selected": true,
				"sort": {"column": -1, "clearable": true},
			}])
			for r in range(int(g["first"]), int(g["last"])):
				view.cui_call("data_grid_row", [r])
				view.cui_call("data_grid_cell_text", ["%s #%d" % [names[r % names.size()], r]])
				view.cui_call("data_grid_cell_text", [str(depts[r % depts.size()])])
				view.cui_call("data_grid_cell_text", [str(60 + (r * 7) % 40)])
				view.cui_call("data_grid_cell_text", ["user%d@example.com" % r])
			var gend = view.cui_call("data_grid_end", [])
			var sel_arr = gend.get("selected", [])
			var n_sel = 0
			if sel_arr is Array:
				for v in sel_arr:
					if bool(v):
						n_sel += 1
			view.secondary("Total 5,000 rows, only visible [%d, %d) built · %d checked · keyboard cursor row %d (column resize and checkboxes supported)" % [int(g["first"]), int(g["last"]), n_sel, int(gend.get("cursor", -1))])

		"data_grid_cell_custom":
			var ccols = [
				{"title": "Task", "width": 220},
				{"title": "Progress", "width": 160},
				{"title": "Assignee & Action", "width": 200},
			]
			var tags = ["Hotfix", "Feature", "Optimization", "Docs"]
			var tones = ["danger", "accent", "success", "info"]
			var g = view.cui_call("data_grid_begin", ["demo_dtt_dg_custom", ccols, 200, {
				"width": 600, "height": 250, "row_height": 40, "striped": true,
			}])
			for r in range(int(g["first"]), int(g["last"])):
				view.cui_call("data_grid_row", [r])
				view.cui_call("data_grid_cell", [])
				view.badge(tags[r % 4], {"tone": tones[r % 4], "size": "sm"})
				view.label("Item %d" % (r + 1))
				view.cui_call("data_grid_cell", [])
				view.progress(float((r * 17) % 100) / 100.0, {"width": 130})
				view.cui_call("data_grid_cell", [])
				view.label("User%d" % (r % 6))
				if view.button("View###dtt_dgc_%d" % r, {"size": "sm", "variant": "ghost"}):
					li_selected = r
			view.cui_call("data_grid_end", [])
			view.secondary("Cells 1 and 3 of each row are opened with data_grid_cell, containing badge+text and text+button combos (last viewed #%d)" % li_selected)

		"data_grid_cell_edit":
			var ecols = [
				{"title": "Read-only ID", "width": 130},
				{"title": "Task Name (standalone edit cell)", "width": 250},
				{"title": "Prefix Badge + Inline Edit", "width": 200},
			]
			var e_init_names = ["Refactor column resize drag", "Add cell commit tests", "Clean up keyboard cursor logic", "Optimize row draw batching", "Write usage docs", "Fix narrow-screen column hiding", "Add sort arrow tooltip", "Check theme color contrast", "Reduce first-frame layout time", "Clean up example code"]
			var g = view.cui_call("data_grid_begin", ["demo_dtt_dg_edit", ecols, 10, {
				"width": 600, "height": 240, "row_height": 38, "striped": true,
			}])
			var last_text = ""
			for r in range(int(g["first"]), int(g["last"])):
				view.cui_call("data_grid_row", [r])
				view.cui_call("data_grid_cell_text", ["TASK-%03d" % (r + 1)])
				var e1 = view.cui_call("data_grid_cell_edit", ["demo_dtt_dg_cell_name_%d" % r, {"text": e_init_names[r % e_init_names.size()], "cap": 256}])
				view.cui_call("data_grid_cell", [])
				view.badge("Ed", {"size": "sm", "tone": "accent"})
				var e2 = view.cui_call("data_grid_edit", ["demo_dtt_dg_inline_role_%d" % r, {"text": "High-priority note %d" % (r + 1), "cap": 256}])
				if bool(e1["committed"]):
					last_text = "Row %d name committed: %s" % [r, str(e1["text"])]
				if bool(e2["committed"]):
					last_text = "Row %d note committed: %s" % [r, str(e2["text"])]
			view.cui_call("data_grid_end", [])
			view.secondary("Double-click a cell or press Enter on the selected row to edit; Enter commits, Esc cancels. " + (last_text if last_text != "" else "(Latest committed content appears here after editing)"))

		"virtual_list":
			var vl = view.cui_call("virtual_list_begin", ["demo_dtt_vlist", 100000, 36.0, 240])
			for i in range(int(vl["first"]), int(vl["last"])):
				view.box_begin({"dir": "row", "height": 36, "width": "fill", "align": "center", "pad_x": 12, "gap": 12, "bg": "surface_muted" if (i % 2 == 0) else "surface"})
				view.code("#%06d" % i)
				view.label("Virtual list data item %d" % (i + 1))
				view.spacer()
				view.muted("Fixed row height 36px")
				view.box_end()
			view.cui_call("virtual_list_end", [])
			view.secondary("Total 100,000 rows; visible [%d, %d) builds only %d rows this frame" % [int(vl["first"]), int(vl["last"]), int(vl["last"]) - int(vl["first"])])

		"list_item":
			var items_data = [
				{"title": "Interaction Design Spec v3.2", "opts": {"icon": "file", "subtitle": "PDF Document · 4.8 MB", "trailing": "Yesterday"}},
				{"title": "Lin Xiao (Product)", "opts": {"avatar": "Lin Xiao", "subtitle": "Reviewing quarterly roadmap", "trailing": "2m ago"}},
				{"title": "Render Performance Initiative", "opts": {"icon": "star", "subtitle": "14 subtasks included", "trailing": "12"}},
				{"title": "Archived Legacy Backlog", "opts": {"icon": "folder", "subtitle": "Archived · Read-only", "trailing": "128 items"}},
				{"title": "System Notification Channels", "opts": {"icon": "settings", "subtitle": "Email, Webhook, and desktop push", "trailing": "Settings"}},
			]
			for i in range(items_data.size()):
				var o: Dictionary = items_data[i]["opts"].duplicate()
				o["selected"] = i == li_selected
				if view.cui_call("list_item", [items_data[i]["title"], o]):
					li_selected = i
			view.secondary("Click a list row to update external selected index · selected item #%d (selected background drawn by CUI)" % li_selected)

		"tree":
			var root_kids = [
				{"label": "components", "open": true, "opts": {"icon": "folder"}, "kids": [
					{"label": "button.cpp", "opts": {"leaf": true}, "kids": []},
					{"label": "data_grid.cpp", "opts": {"leaf": true}, "kids": []},
					{"label": "table.cpp", "opts": {"leaf": true}, "kids": []},
				]},
				{"label": "assets", "open": false, "opts": {}, "kids": [
					{"label": "logo.svg", "opts": {"leaf": true}, "kids": []},
				]},
			]
			var root_opts = {"selected": demo_tree_selected == "src"}
			_render_tree_node(view, "src", true, root_opts, root_kids)
			var other_kids = [
				{"label": "cui.h", "opts": {"leaf": true}, "kids": []},
				{"label": "cui.c", "opts": {"leaf": true}, "kids": []},
			]
			_render_tree_node(view, "third_party/cui", false, {"selected": demo_tree_selected == "third_party/cui"}, other_kids)
			view.secondary("Click any row to select (tree_clicked), click folder row or chevron to expand/collapse · selected: %s" % demo_tree_selected)

		"tree_cell":
			var tccols = [{"title": "Path / File", "width": 300}, {"title": "Size", "width": 120, "align": "right"}, {"title": "Description", "width": 140}]
			var trows = [
				{"label": "src", "depth": 0, "hc": true, "icon": "folder", "key": "demo_dtt_tc_src", "size": "—", "desc": "Source directory", "children": [
					{"label": "core", "depth": 1, "hc": true, "icon": "folder", "key": "demo_dtt_tc_core", "size": "—", "desc": "Core module", "children": [
						{"label": "layout.cpp", "depth": 2, "hc": false, "icon": "file", "key": "demo_dtt_tc_layout", "size": "88 KB", "desc": "Layout implementation"},
					]},
					{"label": "widgets", "depth": 1, "hc": true, "icon": "folder", "key": "demo_dtt_tc_widgets", "size": "—", "desc": "Widget module"},
				]},
				{"label": "README.md", "depth": 0, "hc": false, "icon": "file", "key": "demo_dtt_tc_readme", "size": "6 KB", "desc": "Project readme"},
			]
			view.cui_call("table_begin", ["demo_dtt_tree_cell_tbl", tccols, {"striped": true, "compact": true}])
			_draw_tc_rows(view, trows)
			view.cui_call("table_end", [])
			view.secondary("Click chevron in a cell to toggle tree_cell open; child rows are drawn based on view.get_ui_state(state_key)")

		"tree_table":
			var tt_id = "demo_dtt_tt_main"
			view.cui_call("tree_table_begin", [tt_id, TREE_COLS, _tt_demo_nodes(), {"width": 600, "height": 250, "guides": true, "draggable": true}])
			var n = view.cui_call("tree_table_row", [])
			var shown_depth = 0
			while int(n) >= 0:
				var ni = int(n)
				shown_depth = int(view.cui_call("tree_table_depth", []))
				view.cui_call("tree_table_name", [TT_NAMES[ni], TT_ICONS[ni]])
				view.cui_call("data_grid_cell_text", [TT_SIZES[ni]])
				view.cui_call("data_grid_cell_text", [TT_TYPES[ni]])
				view.cui_call("data_grid_cell_text", [TT_DATES[ni]])
				n = view.cui_call("tree_table_row", [])
			var ev = view.cui_call("tree_table_end", [])
			if int(ev.get("drop_count", 0)) > 0 and int(ev["drop_target"]) >= 0:
				view.cui_call("tree_move", [tt_id, int(ev.get("root", 0)), ev["dropped"], int(ev["drop_target"]), int(ev["drop_where"])])
				tt_event_msg = "Drag-moved %d node(s) to drop_target %d (drop_where %d)" % [int(ev["drop_count"]), int(ev["drop_target"]), int(ev["drop_where"])]
			elif int(ev["activated"]) >= 0:
				tt_event_msg = "Activated (double-click/Enter) node: %s" % TT_NAMES[int(ev["activated"])]
			elif int(ev["expanded"]) >= 0:
				tt_event_msg = "Expanded node: %s" % TT_NAMES[int(ev["expanded"])]
			elif int(ev["collapsed"]) >= 0:
				tt_event_msg = "Collapsed node: %s" % TT_NAMES[int(ev["collapsed"])]
			view.secondary(tt_event_msg + " (last rendered depth=%d)" % shown_depth)

		"tree_table_menu":
			var tid = "demo_dtt_ttm"
			view.cui_call("tree_table_begin", [tid, TREE_COLS, _tt_demo_nodes(), {"width": 600, "height": 230, "guides": true}])
			var n = view.cui_call("tree_table_row", [])
			while int(n) >= 0:
				var ni = int(n)
				view.cui_call("tree_table_name", [TT_NAMES[ni], TT_ICONS[ni]])
				view.cui_call("data_grid_cell_text", [TT_SIZES[ni]])
				view.cui_call("data_grid_cell_text", [TT_TYPES[ni]])
				view.cui_call("data_grid_cell_text", [TT_DATES[ni]])
				n = view.cui_call("tree_table_row", [])
			view.cui_call("tree_table_end", [])
			if view.cui_call("tree_table_menu_begin", [tid]):
				var node_idx = int(view.get_ui_state(tid + ":menu_node", -1))
				view.label("Node: %s (#%d)" % [TT_NAMES[node_idx] if node_idx >= 0 and node_idx < TT_NAMES.size() else "?", node_idx])
				if view.button("Mark as Selected###dtt_ttm_sel", {"variant": "ghost", "width": "fill"}):
					ttm_action = "Menu action: mark selected node #%d" % node_idx
				if view.button("View Node Details###dtt_ttm_info", {"variant": "ghost", "width": "fill"}):
					ttm_action = "Menu action: view #%d (%s)" % [node_idx, TT_NAMES[node_idx] if node_idx >= 0 and node_idx < TT_NAMES.size() else "?"]
				if view.button("Close Menu###dtt_ttm_close", {"variant": "ghost", "width": "fill"}):
					ttm_action = "Closed by manual click"
				view.cui_call("tree_table_menu_end", [])
			view.secondary("Right-click any row in the tree table above to open the menu · " + ttm_action)

		"tree_move":
			view.row_begin({"width": "fill", "gap": 8, "wrap": true})
			if view.button("Move A1, A2 before B###dtt_tm_b1", {"size": "sm"}):
				var r1 = view.cui_call("tree_move", [tm_nodes, tm_root, [1, 2], 3, "before"])
				tm_nodes = r1["nodes"]
				tm_root = int(r1["root"])
			if view.button("Move B inside A###dtt_tm_b2", {"size": "sm"}):
				var r2 = view.cui_call("tree_move", [tm_nodes, tm_root, [3], 0, "inside"])
				tm_nodes = r2["nodes"]
				tm_root = int(r2["root"])
			if view.button("Move B1 after A1###dtt_tm_b3", {"size": "sm"}):
				var r3 = view.cui_call("tree_move", [tm_nodes, tm_root, [4], 1, "after"])
				tm_nodes = r3["nodes"]
				tm_root = int(r3["root"])
			if view.button("Reset Tree###dtt_tm_reset", {"size": "sm", "variant": "outline"}):
				tm_nodes = [
					{"parent": -1, "first_child": 1, "next_sibling": 3, "open": true},
					{"parent": 0, "first_child": -1, "next_sibling": 2},
					{"parent": 0, "first_child": -1, "next_sibling": -1},
					{"parent": -1, "first_child": 4, "next_sibling": -1, "open": true},
					{"parent": 3, "first_child": -1, "next_sibling": 5},
					{"parent": 3, "first_child": -1, "next_sibling": -1},
				]
				tm_root = 0
			view.row_end()
			var lcols = [{"title": "Node", "width": 140}, {"title": "parent", "width": 90, "align": "right"}, {"title": "first_child", "width": 110, "align": "right"}, {"title": "next_sibling", "width": 120, "align": "right"}]
			view.cui_call("table_begin", ["demo_dtt_tree_move_tbl", lcols, {"compact": true, "striped": true}])
			for i in range(tm_nodes.size()):
				var nd: Dictionary = tm_nodes[i]
				view.cui_call("table_row", [false])
				view.cui_call("table_cell_text", ["[%d] %s" % [i, tm_labels[i]]])
				view.cui_call("table_cell_text", [str(nd["parent"])])
				view.cui_call("table_cell_text", [str(nd["first_child"])])
				view.cui_call("table_cell_text", [str(nd["next_sibling"])])
			view.cui_call("table_end", [])
			view.secondary("Current top-level sibling chain head root = %d (move buttons rewrite chain pointers live)" % tm_root)

		"tree_sort":
			view.row_begin({"width": "fill", "gap": 8, "wrap": true})
			if view.button("Sort Name Asc###dtt_ts_a", {"size": "sm"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, ts_fruits, false])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			if view.button("Sort Name Desc###dtt_ts_b", {"size": "sm"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, ts_fruits, true])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			if view.button("Sort by Numeric Key (interleaved odd/even)###dtt_ts_c", {"size": "sm"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, ts_fruit_keys, false])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			if view.button("Restore Index Order###dtt_ts_d", {"size": "sm", "variant": "outline"}):
				var r = view.cui_call("tree_sort", [ts_tree_nodes, ts_tree_root, "index", false])
				ts_tree_nodes = r["nodes"]
				ts_tree_root = int(r["root"])
			view.row_end()
			# Walk root's first_child and next_sibling chain to show sorted result
			var chain_labels = []
			var nd0: Dictionary = ts_tree_nodes[ts_tree_root]
			var first_child_idx = int(nd0["first_child"])
			var cur = first_child_idx
			var guard = 0
			while cur >= 0 and cur < ts_tree_nodes.size() and guard < ts_tree_nodes.size():
				chain_labels.append(ts_fruits[cur])
				cur = int(Dictionary(ts_tree_nodes[cur])["next_sibling"])
				guard += 1
			for idx in range(chain_labels.size()):
				view.cui_call("list_item", ["%d. %s" % [idx + 1, chain_labels[idx]], {"icon": "chevron_right", "trailing": "Sibling #%d" % (idx + 1)}])
			view.secondary("Current root first_child = %d (stable merge sort only changes next_sibling links without moving array elements)" % first_child_idx)

		"kanban":
			view.cui_call("kanban_begin", ["demo_dtt_kanban"])
			for c in range(kb_cols.size()):
				var col: Dictionary = kb_cols[c]
				var cards: Array = col["cards"]
				var add = view.cui_call("kanban_column_begin", [col["title"], cards.size(), {
					"dot": col["dot"], "limit": int(col["limit"]), "width": 205,
				}])
				if add:
					cards.append({"id": kb_next_id, "title": "New Card #%d" % kb_next_id, "tag": "New"})
					kb_next_id += 1
				for card in cards:
					var cd: Dictionary = card
					var clicked = view.cui_call("kanban_card_begin", [int(cd["id"])])
					view.label(str(cd["title"]))
					view.badge(str(cd["tag"]), {"tone": "accent", "size": "sm"})
					view.cui_call("kanban_card_end", [])
					if clicked:
						kb_info = "Clicked card #%d: %s" % [int(cd["id"]), str(cd["title"])]
				view.cui_call("kanban_column_end", [])
			var kev = view.cui_call("kanban_end", [])
			if bool(kev["dropped"]):
				var cid = int(kev["card"])
				var fc = int(kev["from_column"])
				var tc = int(kev["to_column"])
				if fc >= 0 and fc < kb_cols.size() and tc >= 0 and tc < kb_cols.size():
					var src_cards: Array = kb_cols[fc]["cards"]
					var removed = null
					for idx in range(src_cards.size()):
						if int(Dictionary(src_cards[idx])["id"]) == cid:
							removed = src_cards[idx]
							src_cards.remove_at(idx)
							break
					if removed != null:
						var dst_cards: Array = kb_cols[tc]["cards"]
						var ti = clampi(int(kev["to_index"]), 0, dst_cards.size())
						dst_cards.insert(ti, removed)
						kb_info = "Moved card #%d: column %d -> column %d position %d" % [cid, fc, tc, ti]
			view.secondary(kb_info)

		"reorder":
			reorder_order = view.cui_call("reorder_begin", ["demo_dtt_reorder", reorder_order])
			for pos in range(reorder_order.size()):
				var item_idx = int(reorder_order[pos])
				view.cui_call("reorder_item_begin", [pos])
				view.label(str(reorder_items[item_idx]))
				view.muted("Item ID %d · position %d" % [item_idx, pos])
				view.cui_call("reorder_item_end", [])
			var r_changed = view.cui_call("reorder_end", [])
			var seq = PackedStringArray()
			for v in reorder_order:
				seq.append(str(int(v)))
			view.secondary("Item indices in current display order: [" + ", ".join(seq) + "]" + (" · reordered this frame!" if bool(r_changed) else " · hold and drag any row up or down"))

		"carousel":
			var slide_info = [
				["Data Tables & Tree Tables", "Sorting, row selection, custom cells, and draggable tree nodes"],
				["High-Performance Virtualization", "100k-row data grids and 1M-row virtual lists build only the visible window"],
				["Kanban & Card Stacks", "Gesture cross-column drag, smooth yielding, and spring snap animations"],
				["Theme Adaptive", "All colors come from CUI semantic tokens and adapt automatically to light/dark themes"],
			]
			view.cui_call("carousel_begin", ["demo_dtt_carousel", 4, 0, {"height": 190, "loop": true, "gap": 14}])
			for k in range(4):
				view.cui_call("carousel_slide_begin", [])
				view.box_begin({"dir": "column", "width": "fill", "height": 190, "bg": "surface_muted", "border": 1.0, "border_color": "border", "radius": 12, "pad": 24, "gap": 10, "justify": "center"})
				view.badge("Slide %d / 4" % (k + 1), {"tone": "accent", "size": "sm"})
				view.heading(slide_info[k][0], 2)
				view.secondary(slide_info[k][1])
				if view.button("Learn More###dtt_car_btn_%d" % k, {"size": "sm", "variant": "primary"}):
					cs_info = "Clicked button on carousel slide %d" % (k + 1)
				view.box_end()
				view.cui_call("carousel_slide_end", [])
			view.cui_call("carousel_end", [])
			view.secondary("Current slide index (0-based): %d · hover for left/right arrows, or drag to swipe / click dots" % int(view.get_ui_state("demo_dtt_carousel:index", 0)))

		"card_stack":
			view.cui_call("card_stack_begin", ["demo_dtt_card_stack", cs_cards.size(), {"width": 330, "height": 210, "visible": 3}])
			for depth in range(cs_cards.size()):
				view.cui_call("card_stack_item_begin", [depth])
				view.column_begin({"width": "fill", "pad": 20, "gap": 10})
				view.badge("Proposal %d · depth %d" % [depth + 1, depth], {"tone": "accent" if depth == 0 else "neutral", "size": "sm"})
				view.heading(str(cs_cards[depth]["title"]), 3)
				view.secondary(str(cs_cards[depth]["desc"]))
				view.muted("Drag left/right or focus and press arrow keys to fling")
				view.column_end()
				view.cui_call("card_stack_item_end", [])
			var dir = int(view.cui_call("card_stack_end", []))
			if dir != 0 and cs_cards.size() > 1:
				var top_card = cs_cards.pop_front()
				cs_cards.push_back(top_card)
				cs_info = ("Top card flung left (-1)" if dir < 0 else "Top card flung right (+1)") + ", next card promoted to top"
			view.secondary(cs_info)

		"filter_bar":
			var fields = [
				{"name": "Status", "icon": "circle_check", "options": ["In Progress", "Done", "Blocked"]},
				{"name": "Assignee", "icon": "user", "options": ["Xiao Lin", "Mina", "Zhou Jie"]},
				{"name": "Priority", "icon": "star", "options": ["High", "Normal", "Low"]},
			]
			var fr = view.cui_call("filter_bar", ["demo_dtt_filter_bar", fields, [0, 0, 0], ""])
			var sels: Array = fr["selected"]
			var tasks = [
				["Integrate CUI table sorting", 0, 0, 0],
				["Finish mobile layout adaptation", 1, 1, 0],
				["Investigate tree table crash", 2, 2, 2],
				["Write virtual list docs", 0, 2, 1],
				["Optimize kanban drag FPS", 0, 1, 0],
				["Design file browser icons", 1, 0, 1],
			]
			var shown = 0
			for t in tasks:
				var ok = true
				for f in range(3):
					var mask = int(sels[f]) if f < sels.size() else 0
					if mask != 0 and (mask & (1 << int(t[f + 1]))) == 0:
						ok = false
				var q = str(fr["search"])
				if ok and q != "" and not str(t[0]).contains(q):
					ok = false
				if ok:
					shown += 1
					view.cui_call("list_item", [str(t[0]), {"icon": "circle_check", "subtitle": "Status: %s · Assignee: %s" % [fields[0]["options"][int(t[1])], fields[1]["options"][int(t[2])]], "trailing": fields[2]["options"][int(t[3])]}])
			view.secondary("Bitmask selected = %s · search \"%s\" · matched %d / %d sample tasks" % [str(sels), str(fr["search"]), shown, tasks.size()])

		"path_bar":
			var pr = view.cui_call("path_bar", ["demo_dtt_pb_main", pb_main_segs, {"icon": "folder", "menus": false, "width": 600}])
			if int(pr["clicked"]) >= 0 and int(pr["clicked"]) < pb_main_segs.size():
				pb_main_segs.resize(int(pr["clicked"]) + 1)
				pb_info = "Breadcrumb jumped to segment %d: %s" % [int(pr["clicked"]), pb_main_segs[pb_main_segs.size() - 1]]
			if pr["submitted"] != null:
				var parts = str(pr["submitted"]).replace("\\", "/").split("/", false)
				var new_segs = []
				for p in parts:
					new_segs.append(str(p))
				if new_segs.size() > 0:
					pb_main_segs = new_segs
				pb_info = "Submitted new path text: " + str(pr["submitted"])
			view.secondary(pb_info + " · currently editing: " + str(pr["editing"]))

		"path_bar_menu":
			var prm = view.cui_call("path_bar", ["demo_dtt_pb_menu", pb_menu_segs, {"icon": "folder_open", "menus": true, "width": 600}])
			if int(prm["clicked"]) >= 0 and int(prm["clicked"]) < pb_menu_segs.size():
				pb_menu_segs.resize(int(prm["clicked"]) + 1)
				pb_menu_info = "Clicked segment to jump to: " + str(pb_menu_segs[pb_menu_segs.size() - 1])
			if view.cui_call("path_bar_menu_begin", ["demo_dtt_pb_menu"]):
				var seg = int(view.get_ui_state("demo_dtt_pb_menu:menu_segment", 0))
				var siblings_pool = ["addons", "src", "scenes", "scripts", "docs", "tests"]
				view.label("Child directories of segment #%d" % seg)
				for k in range(siblings_pool.size()):
					if view.button(str(siblings_pool[k]) + "###dtt_pbm_item_%d" % k, {"variant": "ghost", "width": "fill"}):
						var next_segs = []
						for j in range(mini(seg + 1, pb_menu_segs.size())):
							next_segs.append(pb_menu_segs[j])
						next_segs.append(str(siblings_pool[k]))
						pb_menu_segs = next_segs
						pb_menu_info = "Navigated via separator menu to: " + "/".join(PackedStringArray(next_segs))
				view.cui_call("path_bar_menu_end", [])
			view.secondary(pb_menu_info + " · click chevron between segments to expand child menu")

		"file_browser":
			var fbr = view.cui_call("file_browser", ["demo_dtt_file_browser", ".", {"width": 640, "height": 320}])
			if fbr["picked"] != null:
				fb_info = "Double-clicked file: " + str(fbr["picked"])
			elif bool(fbr["navigated"]):
				fb_info = "Navigated to directory: " + str(fbr["path"])
			view.secondary(fb_info + " · error=" + str(fbr["error"]))
			view.muted("selected = " + str(fbr["selected"]))

		"file_picker":
			view.row_begin({"width": "fill", "gap": 10})
			var open_click = false
			if view.button("Open File...###dtt_fp_open", {"variant": "primary"}):
				fp_save_mode = false
				open_click = true
			if view.button("Save As...###dtt_fp_save", {"variant": "outline"}):
				fp_save_mode = true
				open_click = true
			view.row_end()
			var popts = {"title": "Save File" if fp_save_mode else "Select File to Open", "save": fp_save_mode, "name": "cui_export.txt" if fp_save_mode else "", "start": ".", "filter": "*.txt;*.gd;*.json;*.png;*.jpg", "filter_label": "Common Docs/Assets"}
			if open_click:
				popts["set_open"] = true
			var fpr = view.cui_call("file_picker", ["demo_dtt_file_picker", false, "", popts])
			if bool(fpr["confirmed"]):
				fp_info = "Dialog confirmed, selected path: " + str(fpr["path"])
			view.secondary(fp_info)
			view.muted("Current open = %s · path buffer = %s" % [str(fpr["open"]), str(fpr["path"])])

		"fs_list":
			view.row_begin({"width": "fill", "gap": 8, "align": "center"})
			fs_path_text = view.input("demo_dtt_fs_path_input", {"text": ".", "width": 320, "placeholder": "Enter directory path, e.g. . or E:/Projects"})
			var reload = view.button("Read Directory###dtt_fs_reload", {"size": "sm", "variant": "outline"})
			view.row_end()
			if reload or fs_cached_path != fs_path_text:
				fs_cached_path = fs_path_text
				fs_result = view.cui_call("fs_list", [fs_path_text, 512, false, 65536])
			var entries: Array = fs_result.get("entries", [])
			view.secondary("cui_fs_list returned count = %d (-1 means invalid path); showing first %d entries:" % [int(fs_result.get("count", -1)), mini(entries.size(), 15)])
			var fcols = [{"title": "Name", "width": 260}, {"title": "Type", "width": 90}, {"title": "Size (B)", "width": 140, "align": "right"}]
			view.cui_call("table_begin", ["demo_dtt_fs_table", fcols, {"compact": true, "striped": true}])
			for i in range(mini(entries.size(), 15)):
				var e: Dictionary = entries[i]
				view.cui_call("table_row", [false])
				view.cui_call("table_cell_text", [str(e["name"])])
				view.cui_call("table_cell_text", ["Directory" if bool(e["dir"]) else "File"])
				view.cui_call("table_cell_text", ["—" if bool(e["dir"]) else str(e["size"])])
			view.cui_call("table_end", [])

		"treemap":
			var titems = [
				{"label": "src Core Source", "value": 420, "color": "#5b7cfa"},
				{"label": "Third-party Deps", "value": 260, "color": "#46c98b"},
				{"label": "Demo & Docs", "value": 160, "color": "#f0b44c"},
				{"label": "Test Suite", "value": 120, "color": "#e56d8c"},
				{"label": "Build Scripts", "value": 60, "color": "#46b8c9"},
				{"label": "Resources", "value": 40, "color": "#a77cf7"},
			]
			var tm = view.cui_call("treemap", ["demo_dtt_treemap", titems, {"width": 600, "height": 280, "format": "%.0f MB", "selectable": true}])
			var sel_idx = int(tm["selected"])
			var sel_name = titems[sel_idx]["label"] if sel_idx >= 0 and sel_idx < titems.size() else "None (click a rectangle to select, click again to deselect)"
			view.secondary("Selected rectangle: %s · original index clicked this frame = %d" % [str(sel_name), int(tm["clicked"])])


func _tt_demo_nodes() -> Array:
	return [
		{"parent": -1, "first_child": 1, "next_sibling": 5, "open": true},
		{"parent": 0, "first_child": 3, "next_sibling": 2, "open": true},
		{"parent": 0, "first_child": -1, "next_sibling": -1},
		{"parent": 1, "first_child": -1, "next_sibling": 4},
		{"parent": 1, "first_child": -1, "next_sibling": -1},
		{"parent": -1, "first_child": 6, "next_sibling": -1, "open": true},
		{"parent": 5, "first_child": -1, "next_sibling": 7},
		{"parent": 5, "first_child": -1, "next_sibling": -1},
	]


func _draw_tc_rows(view, rows: Array) -> void:
	for row in rows:
		var r: Dictionary = row
		view.cui_call("table_row", [false])
		view.cui_call("table_cell", [])
		var key = str(r["key"])
		view.cui_call("tree_cell", [str(r["label"]), int(r["depth"]), bool(r["hc"]), true, str(r["icon"]), {"state_key": key}])
		view.cui_call("table_cell_text", [str(r["size"])])
		view.cui_call("table_cell_text", [str(r["desc"])])
		if bool(r["hc"]) and bool(view.get_ui_state(key, true)) and r.has("children"):
			_draw_tc_rows(view, r["children"])
