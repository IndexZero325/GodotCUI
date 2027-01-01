extends RefCounted

# Nodes and docking domain: all 37 C APIs registered under canonical short names across 19 standalone pages.
# Viewport pan/zoom and board card rects are persisted across frames by C++ handlers via ext_make keyed by id;
# Node positions (float*) persist via fstate (key prefix nbd_node_pos:<editor_id>:<node_id>);
# Panel open state persists via bstate (key dock_open:<open_key or title>);
# Link label_edit buffers persist via tstate (key nbd_lbl:<board_id>:<link_id>).

var _graphs := {}
var _boards := {}
var _dock_clicks := ""
var _dock_panel_force_open := false
var _dock_saved_text := ""
var _dock_io_msg := "No save/load operation performed yet"
var _ds_main_force_open := false
var _ds_main_shortcuts := true

func category_name() -> String:
	return "Nodes & Docking"

func items() -> Array:
	return [
		{"id": "node_editor", "cat": "Nodes & Docking", "title": "Node Editor", "method": "node_editor_begin", "brief": "Node graph container with grid, pan/zoom, and minimap", "methods": ["node_editor_begin", "node_editor_end"]},
		{"id": "node_card", "cat": "Nodes & Docking", "title": "Node Card", "method": "node_begin", "brief": "Draggable, selectable node card with position persisted across frames", "methods": ["node_begin", "node_end"]},
		{"id": "node_pins", "cat": "Nodes & Docking", "title": "Input & Output Pins", "method": "node_input", "brief": "Left and right pin rows with type colors and connection constraints", "methods": ["node_input", "node_output"]},
		{"id": "node_content", "cat": "Nodes & Docking", "title": "Node Content", "method": "node_content_begin", "brief": "Embed regular controls like sliders inside a node, scaled with the view", "methods": ["node_content_begin", "node_content_end"]},
		{"id": "node_links", "cat": "Nodes & Docking", "title": "Node Links", "method": "node_link", "brief": "Bezier links connecting output pins to input pins", "methods": ["node_link"]},
		{"id": "node_events", "cat": "Nodes & Docking", "title": "Node Graph Events", "method": "node_link_created", "brief": "Poll link creation, removal, and node deletion events and update graph data", "methods": ["node_link_created", "node_link_removed", "node_deleted"]},
		{"id": "board_canvas", "cat": "Nodes & Docking", "title": "Freeform Board", "method": "board_begin", "brief": "Card board canvas with infinite pan/zoom, minimap, and grid snapping", "methods": ["board_begin", "board_end", "board_selected"]},
		{"id": "board_item", "cat": "Nodes & Docking", "title": "Board Card", "method": "board_item_begin", "brief": "Movable, resizable freeform cards with tones, corner radius, and locking", "methods": ["board_item_begin", "board_item_end"]},
		{"id": "board_link", "cat": "Nodes & Docking", "title": "Board Link Styles", "method": "board_link", "brief": "Curve, straight, or elbow paths, dashed styles, arrow caps, and label pills", "methods": ["board_link"]},
		{"id": "board_events", "cat": "Nodes & Docking", "title": "Board Create/Delete Events", "method": "board_link_created", "brief": "Handle board link creation, link removal, and card deletion events", "methods": ["board_link_created", "board_link_removed", "board_item_deleted"]},
		{"id": "board_drop_activate", "cat": "Nodes & Docking", "title": "Link Drop & Activation", "method": "board_link_dropped", "brief": "Drop a dragged link on empty space to create a card, plus double-click activation", "methods": ["board_link_dropped", "board_activated"]},
		{"id": "board_label_edit", "cat": "Nodes & Docking", "title": "Link Label Editing", "method": "board_label_changed", "brief": "In-place link label editing with commit event callbacks", "methods": ["board_label_changed"]},
		{"id": "board_context_menu", "cat": "Nodes & Docking", "title": "Board Context Menu", "method": "board_menu_begin", "brief": "Context menu opened over a card, link, or empty canvas area", "methods": ["board_menu_begin", "board_menu_end"]},
		{"id": "canvas_controls", "cat": "Nodes & Docking", "title": "Canvas Controls", "method": "canvas_controls", "brief": "Floating rail over an editor/board with zoom, fit, and custom toggle controls", "methods": ["canvas_controls"]},
		{"id": "dock_icon_bar", "cat": "Nodes & Docking", "title": "Dock Icon Bar", "method": "dock_begin", "brief": "macOS-style magnifying icon dock (distinct from dockspace layout)", "methods": ["dock_begin", "dock_end", "dock_separator"]},
		{"id": "dock_item", "cat": "Nodes & Docking", "title": "Dock Icon Item", "method": "dock_item", "brief": "Colored icon with running indicator dot and numeric badge", "methods": ["dock_item"]},
		{"id": "dockspace", "cat": "Nodes & Docking", "title": "Dockspace Workspace", "method": "dockspace_begin", "brief": "IDE-style dockspace workspace with draggable splits and tabbed docking", "methods": ["dockspace_begin", "dockspace_end"]},
		{"id": "dock_panel", "cat": "Nodes & Docking", "title": "Dock Panel", "method": "dock_panel_begin", "brief": "Dockable panel tab with icon, dirty dot, close button, and reopen control", "methods": ["dock_panel_begin", "dock_panel_end"]},
		{"id": "dock_layout_io", "cat": "Nodes & Docking", "title": "Layout Save & Load", "method": "dock_save", "brief": "Serialize dockspace layout to text and restore preset layouts with one click", "methods": ["dock_save", "dock_load"]},
	]

func docs() -> Dictionary:
	return {
		"node_editor": {
			"intro": "node_editor is an infinite canvas container for node graphs, supporting wheel zoom, middle-mouse or Space+left-button pan, rubber-band selection on empty space, Delete to remove, and F to fit all nodes. Viewport pan/zoom is stored in a C++ cui_node_view created per editor id via ext_make and persists across frames. Build child nodes only when begin returns open=true, paired with node_editor_end.",
			"code": 'var r = cui_call("node_editor_begin", ["graph", {"zoom": 1.0}, {"width": 560, "height": 380, "minimap": true}])\nif r["open"]:\n\t# Build node_begin / node_link ... here\n\tcui_call("node_editor_end", [])\nprint(r["view"])',
			"opts": [
				["args[0] (id)", "Unique string id for the editor; also keys the persistent cui_node_view"],
				["args[1] (view)", "Optional Dictionary {x, y, zoom} or [x, y, zoom], used as the initial viewport only on first creation (zoom defaults to 1.0)"],
				["opts.width / opts.height", "Canvas size as cui_size: pixel numbers or \"fill\"; defaults to fill width and 440 height"],
				["opts.min_zoom / opts.max_zoom", "Zoom range, default 0.25 .. 2.0"],
				["opts.no_grid / opts.minimap / opts.plain", "no_grid disables the background grid; minimap shows a minimap in the bottom-right corner; plain removes background and border"],
				["opts.zoom / opts.view_id", "zoom sets the initial zoom on first creation; view_id lets multiple components share one persistent cui_node_view"],
				["Returns", "Dictionary: {open: bool, view: {x, y, zoom}}; when open is true, an auto-closing scope has already been pushed"],
			],
		},
		"node_card": {
			"intro": "node_begin creates a node card inside the editor and updates its *x,*y position in place during dragging. Counterintuitively, its bool return value reports whether the card is selected, while the card container is always opened (even when unselected, or as a fallback placeholder box outside an editor), so you must call node_end regardless of the return value. This wrapper persists x/y via fstate and returns {selected, x, y}.",
			"code": 'var ed = cui_call("node_editor_begin", ["g1", {}, {"width": 560, "height": 380}])\nif ed["open"]:\n\tvar n = cui_call("node_begin", [1, 40, 40, "Material Node", {"width": 200, "icon": "sparkles"}])\n\tcui_call("node_output", [11, "Color", {"type": 1}])\n\tcui_call("node_end", [])\n\tcui_call("node_editor_end", [])\nprint(n["selected"], n["x"], n["y"])',
			"opts": [
				["args[0] (node_id)", "Integer node id, unique within the editor"],
				["args[1] / args[2] (x, y)", "Initial canvas coordinates (written to fstate on first creation, then drag updates persist across frames)"],
				["args[3] (title)", "Card title string"],
				["opts.width / opts.icon", "Card width (default 184); icon name to the left of the title (e.g. \"sparkles\", \"settings\")"],
				["State keys", "nbd_node_pos:<editor_id>:<node_id>:x and :y (float_state, resettable with clear_state)"],
				["Returns", "Dictionary: {selected: bool, x: float, y: float}; begin always requires a matching node_end"],
			],
		},
		"node_pins": {
			"intro": "node_input and node_output add a left input pin row or right output pin row to the current node card. Type 0 pins can connect to any pin; non-zero types take a color from the palette and connect only to pins of the same type. The bool return value reports whether the pin is currently connected.",
			"code": 'var linked_in = cui_call("node_input", [1001, "Texture Color", {"type": 1}])\nvar linked_out = cui_call("node_output", [1002, "Output", {"type": 1}])\nprint(linked_in, linked_out)',
			"opts": [
				["args[0] (pin_id)", "Integer pin id, unique across the entire editor"],
				["args[1] (label)", "Caption text shown next to the pin"],
				["opts.type", "Integer pin type: 0 is a wildcard that connects to any pin; non-zero values determine color and restrict connections to the same type"],
				["Returns", "bool: whether this pin is currently connected (connection state is highlighted accordingly)"],
			],
		},
		"node_content": {
			"intro": "node_content_begin / node_content_end open a regular control area inside a node card where you can place sliders, checkboxes, buttons, or labels. Inner controls lay out at 100% and scale with the view, staying sharpest at 100% zoom or below. Must be called between node_begin and node_end.",
			"code": 'var nc = cui_call("node_content_begin", [])\ncui_call("slider", ["factor", "Factor", 0, 1, 0.5, {}])\ncui_call("node_content_end", [])',
			"opts": [
				["args", "No arguments (call between node_begin and node_end)"],
				["Pairing rule", "begin always returns true and pushes a scope; it must be paired with node_content_end"],
				["Returns", "bool: node_content_begin returns true when opened; end returns true when a matching scope is closed"],
			],
		},
		"node_links": {
			"intro": "node_link draws a curve from an output pin to an input pin; from_pin must be an output pin id and to_pin an input pin id. Returning true means the link is currently selected. The caller owns the link array and updates it from node_link_created / node_link_removed events.",
			"code": 'for l in links:\n\tvar selected = cui_call("node_link", [l["id"], l["from"], l["to"]])\n\tif selected:\n\t\tprint("Selected link ", l["id"])',
			"opts": [
				["args[0] (link_id)", "Integer link id, unique within the editor"],
				["args[1] (from_pin)", "Source: pin_id of the output pin"],
				["args[2] (to_pin)", "Target: pin_id of the input pin"],
				["Returns", "bool: whether the link is selected on this frame"],
			],
		},
		"node_events": {
			"intro": "The node editor follows a model where you own the data model and CUI reports intent: dragging a new link, tearing a link off an input, or pressing Delete does not mutate your arrays directly; instead, CUI queues events. The three query functions consume one event per call and return {found, ...}; drain the current frame's events in a bounded for i in range(16) loop right after node_editor_begin. This preview page maintains real node and link arrays, and deleting a node removes its links too.",
			"code": 'if cui_call("node_editor_begin", ["g", {}, {}])["open"]:\n\tfor i in range(16):\n\t\tvar e = cui_call("node_link_created", [])\n\t\tif not e["found"]: break\n\t\tprint("New link: ", e["from"], " -> ", e["to"])\n\tprint(cui_call("node_link_removed", []), cui_call("node_deleted", []))\n\tcui_call("node_editor_end", [])',
			"opts": [
				["args", "None of the three event functions take extra arguments (omit out pointers)"],
				["When to call", "Anywhere after node_editor_begin and before node_editor_end within the same frame (while building); each call polls one event, so loop to drain"],
				["node_link_created return", "Dictionary {found: bool, from: int, to: int} (from is the output pin, to is the input pin)"],
				["node_link_removed return", "Dictionary {found: bool, id: int, link_id: int}"],
				["node_deleted return", "Dictionary {found: bool, id: int, node_id: int}"],
			],
		},
		"board_canvas": {
			"intro": "board is a freeform card board canvas suited to mind maps, concept maps, and whiteboard apps. Unlike node_editor, board events (deletion, links, etc.) must be polled between board_begin and board_end, and boards cannot be nested. board_selected queries inside a board whether a given item_id is selected.",
			"code": 'var b = cui_call("board_begin", ["map", {"zoom": 1.0}, {"width": 560, "height": 420, "minimap": true, "snap": 20}])\nif b["open"]:\n\t# Poll board_item_deleted and other events here before drawing cards and links\n\tvar sel = cui_call("board_selected", [1])\n\tcui_call("board_end", [])\nprint(b["view"])',
			"opts": [
				["args[0] (id)", "Unique string id of the board (shared with board_menu_begin for the context menu)"],
				["args[1] (view)", "Optional initial {x, y, zoom}; internally persisted per board id via ext_make for cross-frame reads/writes"],
				["opts.width / opts.height", "Canvas size as cui_size, default fill width and 480 height"],
				["opts.min_zoom / opts.max_zoom / opts.snap", "Zoom range defaults to 0.1..4; snap is the grid step applied when dropping cards (0 disables)"],
				["opts.no_grid / minimap / drag_selects", "Grid toggle, bottom-right minimap, and drag_selects: when true, dragging empty space rubber-band selects (Shift+drag pans)"],
				["opts.read_only / opts.no_connect", "read_only allows only pan, zoom, and selection; no_connect hides link handles and prevents dragging links from the board"],
				["board_selected return", "board_selected(args[0]=item_id) returns bool: whether that card is selected"],
			],
		},
		"board_item": {
			"intro": "board_item_begin places a movable, resizable freeform card at a canvas-space rect. CUI rewrites the rect pointer in place during moves and resizes, so this wrapper persists the rect via ext_make keyed by (current board id + item_id) and hands the latest rect back to GDScript in the rect field of the return value. Build content and call board_item_end only when in_view is true (the card intersects the current viewport).",
			"code": 'var it = cui_call("board_item_begin", [10, {"x": 40, "y": 30, "w": 160, "h": 0}, {"tone": "info", "radius": 10}])\nif it["in_view"]:\n\tcui_call("label", ["Draggable Card"])\n\tcui_call("board_item_end", [])\n# it["rect"] is the latest {x, y, w, h} rect',
			"opts": [
				["args[0] (item_id)", "Integer card id (unique within the board)"],
				["args[1] (rect)", "Initial rect: Dictionary {x,y,w,h}, array [x,y,w,h], or Rect2; read only when the persistent object is first created, then kept across frames (width 0 defaults to 160, height 0 auto-fits content)"],
				["opts.fill / opts.tone / opts.border", "fill sets a custom background color; without fill, tone applies a light tint (default neutral surface); border sets a custom border color"],
				["opts.border_width / radius / pad", "Border width defaults to 1 (negative for none), corner radius defaults to the theme radius (negative for pill corners), padding defaults to 12"],
				["opts.min_width / min_height", "Minimum size when resizing, default 64 x 32"],
				["opts.fixed_size / locked", "fixed_size disables resizing; locked fixes both position and size and prevents deletion (still selectable)"],
				["Returns", "Dictionary {in_view: bool, rect: {x, y, w, h}}; pair with board_item_end only when in_view is true"],
			],
		},
		"board_link": {
			"intro": "board_link draws a link between two board cards (rendered beneath the cards) and returns whether the link is currently selected. It supports curve, straight, and orthogonal elbow paths; solid, dashed, and dotted styles; arrow or dot start/end caps; and either a static label pill or a click-to-edit label_edit label.",
			"code": 'var l = cui_call("board_link", [1, 10, 20, {"path": "curve", "end_cap": "arrow", "label_edit": "Depends on", "tone": "accent"}])\nprint(l["selected"], l["label"])',
			"opts": [
				["args[0..2]", "link_id (integer), from_item (source card id), to_item (target card id)"],
				["opts.path", "Path style: \"curve\" (default, smooth curve), \"straight\" (line), \"elbow\" (rounded right-angle polyline)"],
				["opts.dash", "Line style: \"solid\" (default), \"dashed\", \"dotted\""],
				["opts.start_cap / end_cap", "Cap style: \"none\" (default), \"arrow\" (filled arrow), \"dot\" (circle); start_cap is at the from end"],
				["opts.label / label_edit / label_cap", "label is static text; label_edit is the initial text of an in-place editable label (backed by a persistent tstate buffer at key nbd_lbl:<board>:<link>, default capacity label_cap=256); label_edit overrides label when provided"],
				["opts.width / color / tone", "Line width defaults to 1.5 (points at 100%); color sets a custom color, otherwise a non-neutral tone determines the color"],
				["Returns", "Dictionary {selected: bool, label: String}, where label is the current label text (including any edits)"],
			],
		},
		"board_events": {
			"intro": "The board hands user edit intents to the application through an event queue: dragging a link from a handle onto another card produces board_link_created (the same card pair is not reported twice), tearing off a link or pressing Delete produces board_link_removed, and deleting a card produces board_item_deleted (deleting a card also removes its links, and locked cards cannot be deleted). These event functions read the current board internally, so poll them after board_begin and before board_end.",
			"code": 'if cui_call("board_begin", ["map", {}, {}])["open"]:\n\tfor i in range(16):\n\t\tvar e = cui_call("board_link_created", [])\n\t\tif not e["found"]: break\n\t\t# e["from"] and e["to"] are the item_id values of the two cards\n\tcui_call("board_end", [])',
			"opts": [
				["args", "No arguments required"],
				["board_link_created return", "{found: bool, from: int, to: int}, where from/to are item_id values"],
				["board_link_removed return", "{found: bool, id: int, link_id: int}, where link_id is the removed link id"],
				["board_item_deleted return", "{found: bool, id: int, item_id: int}, where item_id is the deleted card id"],
				["Note", "Drain events between board_begin..board_end; do not call board_item_begin for a deleted card again on the same frame"],
			],
		},
		"board_drop_activate": {
			"intro": "board_link_dropped fires when the user drags a link from a card handle and releases it over empty canvas space, providing the source item_id and canvas coordinates (x, y), typically used to spawn a new card at the drop point and connect it automatically. board_activated fires when a card is double-clicked or Enter is pressed (item_id is the card id, x/y is its center), and on empty-canvas double-click item_id is -1 with (x,y) giving the click point. Both are reported on the next frame and must be drained inside the board.",
			"code": 'for i in range(16):\n\tvar d = cui_call("board_link_dropped", [])\n\tif not d["found"]: break\n\tprint("Drop point: ", d["x"], d["y"], " source card: ", d["from"])\nfor i in range(16):\n\tvar a = cui_call("board_activated", [])\n\tif not a["found"]: break\n\tprint(a["item_id"], a["x"], a["y"])',
			"opts": [
				["board_link_dropped return", "{found: bool, from: int, from_item: int, x: float, y: float} (x,y is the canvas point)"],
				["board_activated return", "{found: bool, item_id: int, id: int, x: float, y: float}; item_id=-1 indicates empty canvas double-click"],
				["Preview interactions", "Implemented in this preview: drop a handle on empty space to create and connect a card, double-click empty space to create a card, double-click an existing card to count activations"],
			],
		},
		"board_label_edit": {
			"intro": "When opts for board_link includes label_edit, a label pill is rendered at the link midpoint: click to edit, Enter or clicking elsewhere commits the change, and Esc discards it. Committed edits are reported on the next frame through board_label_changed (one per call), and this wrapper also returns the edited text in label so you can sync your data model immediately.",
			"code": 'if cui_call("board_begin", ["map", {}, {}])["open"]:\n\tfor i in range(16):\n\t\tvar e = cui_call("board_label_changed", [])\n\t\tif not e["found"]: break\n\t\tprint(e["link_id"], e["label"])\n\tcui_call("board_link", [1, 1, 2, {"label_edit": "Click to edit label"}])\ncui_call("board_end", [])',
			"opts": [
				["Prerequisite", "opts for board_link must set label_edit (C++ uses persistent tstate buffer nbd_lbl:<board_id>:<link_id>)"],
				["args", "No arguments; poll after board_begin"],
				["Returns", "Dictionary {found: bool, id: int, link_id: int, label: String}; label is the latest committed text"],
			],
		},
		"board_context_menu": {
			"intro": "board_menu_begin is called after board_end and queries the context menu for a board id (opened by right-clicking a card, link, or empty canvas, or by pressing Shift+F10 on the current target). Returning open=true means the menu is open, and it also reports the target item (-1 if none), link (-1 if none), and canvas coordinates (x, y). You can freely use menu_item, menu_separator, and other controls inside the menu, ending with board_menu_end. If your board never calls board_menu_begin, it never opens a context menu.",
			"code": 'cui_call("board_end", [])\nvar m = cui_call("board_menu_begin", ["map"])\nif m["open"]:\n\tif cui_call("menu_item", ["Delete", {"icon": "trash", "danger": true}]):\n\t\tprint("Delete item=", m["item"], " link=", m["link"])\n\tcui_call("board_menu_end", [])',
			"opts": [
				["args[0] (id)", "Board id matching board_begin; must be called after board_end"],
				["Returns", "Dictionary {open: bool, item: int, link: int, x: float, y: float}; item/link both -1 means the target is empty canvas"],
				["board_menu_end", "No arguments; call only when board_menu_begin returned open=true (called manually or auto-closed at frame end)"],
			],
		},
		"canvas_controls": {
			"intro": "canvas_controls is a zoom control rail floating along the edge of the previous component (for example a just-closed node editor or board), offering zoom in, a percentage readout (click to reset to 100%), zoom out, fit-to-view, and custom toggle buttons. It drives the same cui_node_view directly (this wrapper shares the most recent node_editor / board view by default, or specify opts.view_id). Must be called immediately after node_editor_end / board_end.",
			"code": 'var ed = cui_call("node_editor_begin", ["g", {}, {"width": 560, "height": 380}])\nif ed["open"]:\n\tcui_call("node_editor_end", [])\nvar cc = cui_call("canvas_controls", ["zoom_rail", {}, {"content": {"x": 0, "y": 0, "w": 500, "h": 300}}])\nprint(cc["flags"], cc["view"]["zoom"])',
			"opts": [
				["args[0] (id) / args[1] (view)", "Rail's own id; pass {} for args[1] to share the most recent canvas view, or pass {id: editor_id} to target a specific view"],
				["opts.view_id", "Explicitly specifies the persistent view key to drive (defaults to the id of the latest node_editor_begin / board_begin)"],
				["opts.steps", "Custom ascending zoom preset array (Array or PackedFloat32Array); empty or omitted uses built-in 0.25..4 presets"],
				["opts.content", "Bounding box {x,y,w,h} of content in canvas coordinates, used by the fit button to compute zoom and centering"],
				["opts.toggles", "Custom toggle array of {icon, label, on, key} items; on is persisted internally in bstate at key nbd_tgl:<id>:<key>"],
				["opts.no_fit / opts.start_side", "no_fit hides the fit button; start_side places the rail on the left (starting edge) instead of the right"],
				["Returns", "Dictionary {flags: int, zoomed: bool, fit: bool, toggled: bool, toggles: Array, view: {x,y,zoom}}; flags corresponds to CUI_CANVAS_ZOOMED=1 / FIT=2 / TOGGLED=4"],
			],
		},
		"dock_icon_bar": {
			"intro": "Here dock refers to the familiar macOS-style magnifying icon bar at the bottom of the screen (a row of rounded icons that enlarge as the pointer approaches), completely different from the IDE dockspace layout with split panels. Icons can be grouped with separators via dock_separator.",
			"code": 'cui_call("dock_begin", ["dock1", {"size": 48, "magnify": 1.6}])\nif cui_call("dock_item", ["home", "Home", {}]):\n\tprint("Clicked Home")\ncui_call("dock_separator", [])\ncui_call("dock_item", ["settings", "Settings", {"running": true}])\ncui_call("dock_end", [])',
			"opts": [
				["args[0] (id) / opts.size", "dock_begin: id string; opts.size is the base icon edge length, default 46 (shrinks automatically on narrow screens)"],
				["opts.magnify", "Maximum magnification of the icon directly under the pointer, default 1.55"],
				["dock_end / dock_separator", "Both take no arguments; dock_begin always opens a container and must be paired with dock_end"],
			],
		},
		"dock_item": {
			"intro": "dock_item adds an icon item between dock_begin..dock_end and shows a text tooltip label on hover. It supports color for a custom background, running to draw a small dot beneath the icon, and badge for a numeric badge in the top-right corner (values over 99 display as 99+). Returns true on the frame the icon is clicked.",
			"code": 'var hit = cui_call("dock_item", ["message", "Messages", {"color": "#3b82f6", "running": true, "badge": 108}])\nif hit:\n\tprint("Message icon clicked")',
			"opts": [
				["args[0] (icon)", "Icon name (e.g. \"house\", \"folder\", \"settings\", \"message\")"],
				["args[1] (label)", "Hover tooltip text"],
				["opts.color", "Icon background color (Color, #rrggbb, token string, or [r,g,b,a])"],
				["opts.running / opts.badge", "running=true shows a running dot at the bottom; badge is an integer badge where 0 hides it"],
				["Returns", "bool: returns true on the frame the icon is clicked"],
			],
		},
		"dockspace": {
			"intro": "dockspace is an IDE-style workspace container that arranges dock_panel submissions each frame into a draggable ratio-split tree whose leaves hold panels as document tabs. Supported interactions include dragging a tab to the left/right/top/bottom edge of a target panel to split, onto a tab bar to merge into a tab group, or to the outer edge of the workspace to dock globally, plus dragging dividers to resize, Ctrl+Tab/Ctrl+Shift+Tab to switch tabs and Ctrl+W to close (when shortcuts is enabled), reopening closed panels, and restoring layout snapshots via dock_save/dock_load. layout takes effect only on first run; use dock_load for later layout changes. Panels must be submitted between dockspace_begin and dockspace_end, and only the currently visible tab builds content.",
			"code": 'cui_call("dockspace_begin", ["main_ds", {"layout": "dock1 h0.25([Scene],[Viewport])", "width": 600, "height": 380}])\nvar p = cui_call("dock_panel_begin", ["Scene", true, {}])\nif p["build"]:\n\t# Panel content...\n\tcui_call("dock_panel_end", [])\ncui_call("dockspace_end", [])',
			"opts": [
				["args[0] (id)", "Workspace id (global id, unaffected by push_id)"],
				["opts.layout", "Initial layout string for the first run (dock_save format), e.g. \"dock1 h0.3([Scene],[*Viewport])\""],
				["opts.width / opts.height", "Workspace size as cui_size, default fill"],
				["opts.min_panel_width / min_panel_height", "Minimum split pane width/height, default 120 / 96"],
				["opts.shortcuts", "When true, Ctrl+Tab / Ctrl+Shift+Tab / Ctrl+W act on the currently focused leaf"],
				["Returns", "dockspace_begin returns bool true and pushes a scope, paired with dockspace_end"],
			],
		},
		"dock_panel": {
			"intro": "dock_panel_begin submits a dockable panel tab. title is the panel identity (supports the \"Display Name###id\" form, where the panel name after ### is used, up to 63 bytes and unique within the workspace), and clicking x on a tab writes open=false. A build return value of true means the tab is currently visible and its content should be built, and only then do you pair it with dock_panel_end. This wrapper stores open in bstate at key dock_open:<open_key> and reopens a closed panel via opts.set_open=true.",
			"code": 'var p = cui_call("dock_panel_begin", ["Console Log###Console", true, {"icon": "terminal", "open_key": "Console"}])\nif p["build"]:\n\t# Build console content\n\tcui_call("dock_panel_end", [])\n# p["open"] reflects the latest open state after the user clicks x',
			"opts": [
				["args[0] (title) / args[1] (open)", "Panel title string; initial open bool (written to bstate only on first creation, then maintained internally)"],
				["opts.icon / opts.dirty", "Tab icon name; when dirty=true, an unsaved dot is shown on the tab instead of the close x"],
				["opts.open_key", "Optional override for the bstate key suffix (defaults to the full title)"],
				["opts.set_open", "Optional bool: forces the internal open state before this call (used by a View menu to reopen closed panels)"],
				["opts.closable", "Default true; when false, the open pointer is not passed to CUI and the panel shows no close button"],
				["Returns", "Dictionary {build: bool, open: bool}; call dock_panel_end only when build is true"],
			],
		},
		"dock_layout_io": {
			"intro": "cui_dock_save exports the current dockspace layout of a given dockspace as one compact text line: h means a horizontal side-by-side split, v means vertical stacking, the following number is the ratio of the first child, [..] is the tab list, * marks the selected tab, and - marks a closed panel. dock_load replaces the layout from text and updates each panel's open state on the next frame; on invalid format it returns false without changing the existing layout. dock_save returns {ok, text, length}.",
			"code": 'var s = cui_call("dock_save", ["main_ds"])\nprint(s["ok"], s["text"], s["length"])\nvar ok = cui_call("dock_load", ["main_ds", "dock1 h0.3([Scene],[*Viewport,-Console])"])',
			"opts": [
				["dock_save args[0] (id)", "Target dockspace id; returns {ok: bool, text: String, length: int} (internally allocates a 65536-byte buffer and slices by the returned length)"],
				["dock_load args", "args[0] is the dockspace id and args[1] is the layout text (internally kept alive via im->strings.intern)"],
				["dock_load return", "bool: true if parsed and replaced successfully; false if the text format is invalid, leaving layout unchanged"],
			],
		},
	}

# ---------------- Preview data and helper drawing ----------------

func _remove_link_by_id(links: Array, lid: int) -> void:
	for i in range(links.size() - 1, -1, -1):
		if int(links[i]["id"]) == lid:
			links.remove_at(i)

func _remove_node_by_id(nodes: Array, links: Array, nid: int) -> void:
	var in_pin := -1
	var out_pin := -1
	for i in range(nodes.size() - 1, -1, -1):
		if int(nodes[i]["id"]) == nid:
			in_pin = int(nodes[i]["in"])
			out_pin = int(nodes[i]["out"])
			nodes.remove_at(i)
	for i in range(links.size() - 1, -1, -1):
		var fp = int(links[i]["from"])
		var tp = int(links[i]["to"])
		if fp == in_pin or tp == in_pin or fp == out_pin or tp == out_pin:
			links.remove_at(i)

func _remove_board_item(items: Array, links: Array, item_id: int) -> void:
	for i in range(items.size() - 1, -1, -1):
		if int(items[i]["id"]) == item_id:
			items.remove_at(i)
	for i in range(links.size() - 1, -1, -1):
		if int(links[i]["from"]) == item_id or int(links[i]["to"]) == item_id:
			links.remove_at(i)

func _add_board_item(st: Dictionary, x: float, y: float, title: String = "") -> int:
	var nid = int(st["next_item"])
	st["next_item"] = nid + 1
	var tones = ["info", "violet", "success", "warning", "teal", "rose"]
	var tone = tones[nid % tones.size()]
	st["items"].append({
		"id": nid, "rect": {"x": x, "y": y, "w": 144.0, "h": 0.0},
		"title": title if not title.is_empty() else ("New Card %d" % nid),
		"opts": {"tone": tone}, "extra": "",
	})
	return nid

func _add_board_link(st: Dictionary, from_id: int, to_id: int) -> void:
	if from_id == to_id:
		return
	for l in st["links"]:
		if int(l["from"]) == from_id and int(l["to"]) == to_id:
			return
	var lid = int(st["next_link"])
	st["next_link"] = lid + 1
	st["links"].append({"id": lid, "from": from_id, "to": to_id, "opts": {}})

func _get_graph(tag: String, preset: String) -> Dictionary:
	if _graphs.has(tag):
		return _graphs[tag]
	var nodes = []
	var links = []
	if preset == "typed":
		nodes = [
			{"id": 1, "x": 26.0, "y": 36.0, "title": "Color Texture", "icon": "image", "in": 11, "out": 12, "tin": 0, "tout": 1, "w": 184.0, "in_l": "Input", "out_l": "Color(1)"},
			{"id": 2, "x": 26.0, "y": 210.0, "title": "Value Source", "icon": "sliders", "in": 21, "out": 22, "tin": 0, "tout": 2, "w": 184.0, "in_l": "Input", "out_l": "Value(2)"},
			{"id": 3, "x": 290.0, "y": 36.0, "title": "Shader", "icon": "sparkles", "in": 31, "out": 32, "tin": 1, "tout": 3, "w": 184.0, "in_l": "Color(1)", "out_l": "Material(3)"},
			{"id": 4, "x": 290.0, "y": 210.0, "title": "Math Node", "icon": "zap", "in": 41, "out": 42, "tin": 2, "tout": 2, "w": 184.0, "in_l": "Value(2)", "out_l": "Value(2)"},
		]
		links = [{"id": 1, "from": 12, "to": 31}, {"id": 2, "from": 22, "to": 41}]
	elif preset == "wide":
		nodes = [
			{"id": 1, "x": 24.0, "y": 36.0, "title": "Wide Input Node", "icon": "dashboard", "in": 11, "out": 12, "tin": 1, "tout": 1, "w": 214.0, "in_l": "Texture", "out_l": "Signal"},
			{"id": 2, "x": 290.0, "y": 60.0, "title": "Main Processor", "icon": "settings", "in": 21, "out": 22, "tin": 1, "tout": 2, "w": 214.0, "in_l": "Input Signal", "out_l": "Result"},
			{"id": 3, "x": 290.0, "y": 220.0, "title": "Compact Node", "icon": "star", "in": 31, "out": 32, "tin": 2, "tout": 0, "w": 160.0, "in_l": "Input", "out_l": "Output"},
		]
		links = [{"id": 1, "from": 12, "to": 21}, {"id": 2, "from": 12, "to": 31}, {"id": 3, "from": 22, "to": 41}]
	else:
		nodes = [
			{"id": 1, "x": 28.0, "y": 36.0, "title": "Input Source", "icon": "image", "in": 11, "out": 12, "tin": 0, "tout": 1, "w": 180.0, "in_l": "Input", "out_l": "Color"},
			{"id": 2, "x": 278.0, "y": 36.0, "title": "Filter", "icon": "filter", "in": 21, "out": 22, "tin": 1, "tout": 1, "w": 180.0, "in_l": "Color", "out_l": "Filtered"},
			{"id": 3, "x": 278.0, "y": 200.0, "title": "Output Preview", "icon": "monitor", "in": 31, "out": 32, "tin": 1, "tout": 0, "w": 180.0, "in_l": "Color", "out_l": "Pass Through"},
		]
		links = [{"id": 1, "from": 12, "to": 21}, {"id": 2, "from": 22, "to": 31}]
	# Fix initial links for the wide-card preset: outputs 12/22 connect to inputs 21/31 (31 is the input of the second card)
	if preset == "wide":
		links = [{"id": 1, "from": 12, "to": 21}, {"id": 2, "from": 22, "to": 31}]
	var st = {"nodes": nodes, "links": links, "next_link": 100, "next_node": 10, "log": "No events yet"}
	_graphs[tag] = st
	return st

func _reset_graph_full(view, tag: String) -> void:
	_graphs.erase(tag)
	var prefix = "nbd_node_pos:demo_nbd_ne_" + tag + ":"
	for nid in range(1, 24):
		view.clear_state(prefix + str(nid) + ":x")
		view.clear_state(prefix + str(nid) + ":y")

func _graph_frame(view, tag: String, preset: String, mode: String, ed_opts: Dictionary, use_cc: bool = false, cc_opts: Dictionary = {}) -> Dictionary:
	var st = _get_graph(tag, preset)
	var eo = {"width": 580, "height": 360}
	for k in ed_opts:
		eo[k] = ed_opts[k]
	if use_cc and st.has("cc_grid_on"):
		eo["no_grid"] = not bool(st["cc_grid_on"])
	var eb = view.cui_call("node_editor_begin", ["demo_nbd_ne_" + tag, {}, eo])
	var connected_pins := 0
	var sel_nodes = []
	var sel_links = []
	var last_view = eb["view"]
	if eb["open"]:
		for i in range(16):
			var e = view.cui_call("node_link_created", [])
			if not e["found"]:
				break
			var dup = false
			for l in st["links"]:
				if int(l["from"]) == int(e["from"]) and int(l["to"]) == int(e["to"]):
					dup = true
			if not dup:
				st["links"].append({"id": st["next_link"], "from": e["from"], "to": e["to"]})
				st["next_link"] = int(st["next_link"]) + 1
				st["log"] = "Link created: %d -> %d" % [e["from"], e["to"]]
		for i in range(16):
			var e = view.cui_call("node_link_removed", [])
			if not e["found"]:
				break
			_remove_link_by_id(st["links"], int(e["id"]))
			st["log"] = "Link removed #%d" % int(e["id"])
		for i in range(16):
			var e = view.cui_call("node_deleted", [])
			if not e["found"]:
				break
			_remove_node_by_id(st["nodes"], st["links"], int(e["id"]))
			st["log"] = "Node deleted #%d (along with its links)" % int(e["id"])

		for n in st["nodes"]:
			var nb = view.cui_call("node_begin", [n["id"], n["x"], n["y"], n["title"], {"width": n["w"], "icon": n["icon"]}])
			n["x"] = nb["x"]
			n["y"] = nb["y"]
			if nb["selected"]:
				sel_nodes.append(n["id"])
			if view.cui_call("node_input", [n["in"], n["in_l"], {"type": n["tin"]}]):
				connected_pins += 1
			if mode == "content":
				var cb = view.cui_call("node_content_begin", [])
				if cb:
					view.slider("demo_nbd_cs_" + tag + "_" + str(n["id"]), "Factor", 0.0, 1.0, 0.5 + 0.1 * float(int(n["id"]) % 3), {"width": 148})
					view.checkbox("demo_nbd_cck_" + tag + "_" + str(n["id"]), "Enabled", true)
					view.cui_call("node_content_end", [])
			if view.cui_call("node_output", [n["out"], n["out_l"], {"type": n["tout"]}]):
				connected_pins += 1
			# Note: node_begin returns selected rather than container open state, so node_end must be called regardless of selected
			view.cui_call("node_end", [])

		for l in st["links"]:
			var lsel = view.cui_call("node_link", [l["id"], l["from"], l["to"]])
			if lsel:
				sel_links.append(l["id"])
		view.cui_call("node_editor_end", [])

	if use_cc:
		var minx := 100000.0
		var miny := 100000.0
		var maxx := -100000.0
		var maxy := -100000.0
		for n in st["nodes"]:
			minx = minf(minx, float(n["x"]))
			miny = minf(miny, float(n["y"]))
			maxx = maxf(maxx, float(n["x"]) + float(n["w"]))
			maxy = maxf(maxy, float(n["y"]) + 140.0)
		if st["nodes"].is_empty():
			minx = 0.0
			miny = 0.0
			maxx = 400.0
			maxy = 260.0
		var cco = {"content": {"x": minx, "y": miny, "w": maxx - minx, "h": maxy - miny}}
		for k in cc_opts:
			cco[k] = cc_opts[k]
		var cc = view.cui_call("canvas_controls", ["demo_nbd_cc_" + tag, {}, cco])
		if cc["toggles"].size() > 0:
			st["cc_grid_on"] = cc["toggles"][0]
		last_view = cc["view"]
		return {"nodes": st["nodes"].size(), "links": st["links"].size(), "sel_nodes": sel_nodes, "sel_links": sel_links, "connected": connected_pins, "view": last_view, "log": st["log"], "cc": cc}

	return {"nodes": st["nodes"].size(), "links": st["links"].size(), "sel_nodes": sel_nodes, "sel_links": sel_links, "connected": connected_pins, "view": last_view, "log": st["log"]}

func _get_board(tag: String, preset: String) -> Dictionary:
	if _boards.has(tag):
		return _boards[tag]
	var items = [
		{"id": 1, "rect": {"x": 28.0, "y": 30.0, "w": 156.0, "h": 0.0}, "title": "Idea Note A", "opts": {"tone": "info"}, "extra": "Drag me or resize from edges"},
		{"id": 2, "rect": {"x": 250.0, "y": 110.0, "w": 156.0, "h": 0.0}, "title": "Related Note B", "opts": {"tone": "violet"}, "extra": "Try double-click or right-click"},
		{"id": 3, "rect": {"x": 430.0, "y": 34.0, "w": 136.0, "h": 0.0}, "title": "Target Note", "opts": {"tone": "success"}, "extra": ""},
	]
	var links = [
		{"id": 1, "from": 1, "to": 2, "label": "Inspires", "opts": {}},
		{"id": 2, "from": 2, "to": 3, "label": "Achieves", "opts": {}},
	]
	if preset == "links":
		links = [
			{"id": 1, "from": 1, "to": 2, "label": "Curve Arrow", "opts": {"path": "curve", "dash": "solid", "end_cap": "arrow", "tone": "accent", "width": 2.0}},
			{"id": 2, "from": 2, "to": 3, "label": "Orthogonal Dashed", "opts": {"path": "elbow", "dash": "dashed", "start_cap": "dot", "end_cap": "arrow", "tone": "success"}},
		]
		var l3 = {"id": 3, "from": 1, "to": 3, "label": "Dotted Direct", "opts": {"path": "straight", "dash": "dotted", "end_cap": "dot", "tone": "warning"}}
		# Reposition the third card so all three line styles are clearly visible
		links.append(l3)
	if preset == "items":
		items[0]["opts"] = {"tone": "violet", "radius": -1.0, "pad": 16.0}
		items[0]["title"] = "Pill Radius Card"
		items[1]["opts"] = {"tone": "warning", "fixed_size": true, "border_width": 2.0}
		items[1]["title"] = "Fixed Size Card"
		items[1]["extra"] = "Movable only, cannot be resized"
		items[2]["opts"] = {"tone": "neutral", "locked": true}
		items[2]["title"] = "Locked Card"
		items[2]["extra"] = "Position and size are both locked"
	if preset == "label":
		links = [
			{"id": 1, "from": 1, "to": 2, "label": "Click to edit me", "opts": {"end_cap": "arrow", "tone": "accent"}},
			{"id": 2, "from": 2, "to": 3, "label": "Double-click works too", "opts": {"end_cap": "arrow", "tone": "violet"}},
		]
	var st = {"items": items, "links": links, "next_item": 20, "next_link": 20, "log": "Tip: drag handles to link, Delete to remove, right-click empty space", "act_count": {}}
	_boards[tag] = st
	return st

func _board_frame(view, tag: String, preset: String, mode: String, board_opts: Dictionary, link_over: Dictionary = {}, use_menu: bool = false) -> Dictionary:
	var st = _get_board(tag, preset)
	var bo = {"width": 580, "height": 340}
	for k in board_opts:
		bo[k] = board_opts[k]
	var bb = view.cui_call("board_begin", ["demo_nbd_bd_" + tag, {}, bo])
	var sel_items = []
	var sel_links = []
	var label_texts = []
	var rects = []
	if bb["open"]:
		# Board events must be drained between board_begin and board_end
		for i in range(16):
			var e = view.cui_call("board_item_deleted", [])
			if not e["found"]:
				break
			_remove_board_item(st["items"], st["links"], int(e["item_id"]))
			st["log"] = "Event: deleted card #%d" % int(e["item_id"])
		for i in range(16):
			var e = view.cui_call("board_link_removed", [])
			if not e["found"]:
				break
			_remove_link_by_id(st["links"], int(e["id"]))
			st["log"] = "Event: removed link #%d" % int(e["id"])
		for i in range(16):
			var e = view.cui_call("board_link_created", [])
			if not e["found"]:
				break
			_add_board_link(st, int(e["from"]), int(e["to"]))
			st["log"] = "Event: created link %d -> %d" % [int(e["from"]), int(e["to"])]
		if mode == "drop":
			for i in range(16):
				var d = view.cui_call("board_link_dropped", [])
				if not d["found"]:
					break
				var nid = _add_board_item(st, float(d["x"]) - 70.0, float(d["y"]) - 24.0)
				_add_board_link(st, int(d["from"]), nid)
				st["log"] = "Link drop (%.0f, %.0f) -> new card #%d" % [d["x"], d["y"], nid]
			for i in range(16):
				var a = view.cui_call("board_activated", [])
				if not a["found"]:
					break
				if int(a["item_id"]) < 0:
					var nid2 = _add_board_item(st, float(a["x"]) - 70.0, float(a["y"]) - 24.0, "New on Double-Click %d" % int(st["next_item"]))
					st["log"] = "Double-clicked empty space (%.0f, %.0f) -> new card #%d" % [a["x"], a["y"], nid2]
				else:
					var cnt = int(st["act_count"].get(str(a["item_id"]), 0)) + 1
					st["act_count"][str(a["item_id"])] = cnt
					st["log"] = "Activated card #%d (%d times)" % [int(a["item_id"]), cnt]
		if mode == "label":
			for i in range(16):
				var lc = view.cui_call("board_label_changed", [])
				if not lc["found"]:
					break
				for l in st["links"]:
					if int(l["id"]) == int(lc["link_id"]):
						l["label"] = lc["label"]
				st["log"] = "Label changed: link #%d -> \"%s\"" % [int(lc["link_id"]), str(lc["label"])]

		for it in st["items"]:
			var io = {}
			for k in it["opts"]:
				io[k] = it["opts"][k]
			var ib = view.cui_call("board_item_begin", [it["id"], it["rect"], io])
			it["rect"] = ib["rect"]
			if view.cui_call("board_selected", [it["id"]]):
				sel_items.append(it["id"])
			if ib["in_view"]:
				view.label(it["title"])
				if not String(it["extra"]).is_empty():
					view.muted(it["extra"])
				rects.append("#%d (%.0f,%.0f)" % [int(it["id"]), float(it["rect"]["x"]), float(it["rect"]["y"])])
				view.cui_call("board_item_end", [])

		for l in st["links"]:
			var lo = {"end_cap": "arrow", "tone": "neutral"}
			for k in l.get("opts", {}):
				lo[k] = l["opts"][k]
			for k in link_over:
				lo[k] = link_over[k]
			if mode == "label":
				lo["label_edit"] = l["label"]
			elif not String(l.get("label", "")).is_empty():
				lo["label"] = l["label"]
			var lr = view.cui_call("board_link", [l["id"], l["from"], l["to"], lo])
			if lr["selected"]:
				sel_links.append(l["id"])
			if not String(lr["label"]).is_empty():
				label_texts.append("#%d: %s" % [int(l["id"]), str(lr["label"])])
		view.cui_call("board_end", [])

	if use_menu:
		var m = view.cui_call("board_menu_begin", ["demo_nbd_bd_" + tag])
		if m["open"]:
			st["last_target"] = "item=%d link=%d (%.0f,%.0f)" % [m["item"], m["link"], m["x"], m["y"]]
			if int(m["item"]) >= 0:
				if view.cui_call("menu_item", ["Delete This Card (id=%d)" % m["item"], {"icon": "trash", "danger": true}]):
					_remove_board_item(st["items"], st["links"], int(m["item"]))
			if int(m["link"]) >= 0:
				if view.cui_call("menu_item", ["Delete This Link (id=%d)" % m["link"], {"icon": "x", "danger": true}]):
					_remove_link_by_id(st["links"], int(m["link"]))
			if int(m["item"]) < 0 and int(m["link"]) < 0:
				if view.cui_call("menu_item", ["New Card Here", {"icon": "plus"}]):
					_add_board_item(st, float(m["x"]), float(m["y"]))
			view.cui_call("menu_separator", [])
			if view.cui_call("menu_item", ["Inspect Target Info", {"icon": "info"}]):
				st["log"] = "Menu target: item=%d link=%d pos(%.0f, %.0f)" % [int(m["item"]), int(m["link"]), m["x"], m["y"]]
			view.cui_call("board_menu_end", [])

	return {"items": st["items"].size(), "links": st["links"].size(), "sel_items": sel_items, "sel_links": sel_links, "label_texts": label_texts, "rects": rects, "log": st["log"], "view": bb["view"]}

func _ds_panel_defs() -> Array:
	return [
		{"title": "Scene Tree###Scene", "key": "Scene", "icon": "folder"},
		{"title": "Viewport###Viewport", "key": "Viewport", "icon": "monitor"},
		{"title": "Assets###Assets", "key": "Assets", "icon": "image"},
		{"title": "Console###Console", "key": "Console", "icon": "terminal"},
		{"title": "Inspector###Inspector", "key": "Inspector", "icon": "sliders"},
	]

func _draw_ds_panels(view, ds_tag: String, force_open: bool = false, dirty_demo: bool = false, closable_all: bool = true) -> void:
	for p in _ds_panel_defs():
		var popts = {"icon": p["icon"], "open_key": ds_tag + ":" + str(p["key"])}
		if not closable_all and p["key"] == "Viewport":
			popts["closable"] = false
		if dirty_demo and p["key"] == "Inspector":
			popts["dirty"] = true
		if force_open:
			popts["set_open"] = true
		var pr = view.cui_call("dock_panel_begin", [p["title"], true, popts])
		if pr["build"]:
			view.label(str(p["title"]).split("###")[0])
			var tag: String = ds_tag + ":" + str(p["key"])
			if p["key"] == "Scene":
				view.muted("Scene Hierarchy")
				for node_line in ["▼ Main Scene", "   ▸ Camera", "   ▸ Directional Light", "   ▸ Player Character"]:
					view.text(str(node_line), {"size": 13, "width": "fill", "color": "text_secondary"})
			elif p["key"] == "Viewport":
				view.box_begin({"dir": "column", "width": "fill", "height": 120, "bg": "surface_muted", "pad": 10, "gap": 6, "radius": 6})
				view.secondary("3D Main Viewport Preview")
				view.muted("Drag other panel tabs to the four edges of this area or the window to split or merge-dock; drag dividers to resize.")
				view.box_end()
			elif p["key"] == "Assets":
				view.muted("Asset Folders (click to filter by type)")
				view.row_begin({"width": "fill", "gap": 4, "wrap": true})
				for folder in ["models/", "textures/", "audio/", "shaders/"]:
					view.badge(str(folder), {"tone": "info", "size": "sm"})
				view.row_end()
				view.text("models/hero.glb\ntextures/albedo_01.png\naudio/theme_loop.ogg", {"size": 12, "font": "mono", "width": "fill"})
			elif p["key"] == "Console":
				view.text("[INFO] Editor ready\n[INFO] Scene loaded\n[LOG] Render frame rate 60 FPS\n[WARN] 2 unused assets\n[INFO] Build succeeded", {"size": 12, "font": "mono", "width": "fill"})
			elif p["key"] == "Inspector":
				view.slider("demo_nbd_insp_s_" + ds_tag, "Exposure", -2.0, 2.0, 0.0, {"size": "sm"})
				view.slider("demo_nbd_insp_e_" + ds_tag, "Metallic", 0.0, 1.0, 0.35, {"size": "sm"})
				view.checkbox("demo_nbd_insp_c_" + ds_tag, "Cast Shadows", true, {"size": "sm"})
			view.cui_call("dock_panel_end", [])

func preview(page_id: String, view) -> void:
	view.column_begin({"width": 620, "gap": 10, "align": "start"})
	match page_id:
		"node_editor":
			var r = _graph_frame(view, "main", "default", "basic", {"width": 580, "height": 360, "minimap": true})
			view.row_begin({"width": 580, "gap": 12, "align": "center"})
			view.badge("Nodes %d" % int(r["nodes"]), {"tone": "accent"})
			view.badge("Links %d" % int(r["links"]), {"tone": "success"})
			view.muted("Zoom %.2f · Selected nodes %s" % [float(r["view"]["zoom"]), str(r["sel_nodes"])])
			view.row_end()
			view.muted("Scroll to zoom, middle-mouse or Space+drag to pan, drag pins to link, select and press Delete to remove, F to fit view.")
		"node_card":
			var r = _graph_frame(view, "card", "wide", "card", {"width": 580, "height": 350, "plain": false})
			view.secondary("Drag any card to see its coordinates update (selected and x/y are reported live):")
			for n in _get_graph("card", "wide")["nodes"]:
				view.muted("#%d %s: (%.1f, %.1f) width=%.0f" % [int(n["id"]), str(n["title"]), float(n["x"]), float(n["y"]), float(n["w"])])
			view.muted("Note: node_begin returns selected state rather than container open state, so node_end above is paired whether selected or not.")
		"node_pins":
			var r = _graph_frame(view, "pins", "typed", "pins", {"width": 580, "height": 360, "minimap": true})
			view.label("Only pins of the same color can connect (Color(1) pairs with Color(1), Value(2) with Value(2))")
			view.muted("Currently connected pins: %d / 8 · Links: %d" % [int(r["connected"]), int(r["links"])])
		"node_content":
			var r = _graph_frame(view, "content", "default", "content", {"width": 580, "height": 380, "minimap": true})
			view.muted("Each node card embeds a slider and checkbox that scale with the view; links: " + str(r["links"]))
		"node_links":
			var r = _graph_frame(view, "links", "wide", "links", {"width": 580, "height": 350, "minimap": false})
			view.secondary("Click a link to select it (selected links highlight and draw above); selected link ids: " + str(r["sel_links"]))
			view.muted("Total links: " + str(r["links"]) + "; node_link returns whether the link is selected each call.")
		"node_events":
			var r = _graph_frame(view, "events", "default", "events", {"width": 580, "height": 330, "minimap": true})
			if view.button("Reset Default Nodes & Links", {"variant": "secondary", "size": "sm"}):
				_reset_graph_full(view, "events")
			view.label("Last event: " + str(r["log"]))
			view.muted("After draining this frame's events with a bounded for i in range(16) loop, the data below is the real model: " + str(r["nodes"]) + " nodes, " + str(r["links"]) + " links.")
		"board_canvas":
			var r = _board_frame(view, "canvas", "default", "plain", {"width": 580, "height": 340, "minimap": true, "snap": 16})
			view.label("Selected card ids: " + str(r["sel_items"]) + " (queried live via board_selected)")
			view.muted("Grid snapping snap=16 is enabled; drag empty space to pan, Shift+drag to rubber-band select, scroll to zoom, F to fit all.")
		"board_item":
			var r = _board_frame(view, "items", "items", "items", {"width": 580, "height": 330, "snap": 10})
			view.secondary("Live card positions (from the persistent rect returned by board_item_begin):")
			view.muted("  ·  ".join(PackedStringArray(r["rects"])))
			view.muted("The three cards demonstrate pill corners, fixed_size (resizing disabled), and locked (position and size locked).")
		"board_link":
			var r = _board_frame(view, "links", "links", "links", {"width": 580, "height": 340}, {"end_cap": "arrow"})
			view.label("Style demo: curve arrow (solid) / orthogonal dashed (dot start) / straight dotted")
			view.muted("Click a link to check selected; selected links: " + str(r["sel_links"]) + " · Labels: " + str(r["label_texts"]))
		"board_events":
			var r = _board_frame(view, "events", "default", "events", {"width": 580, "height": 330, "minimap": false})
			view.label("Last event: " + str(r["log"]))
			view.muted("Real model size: %d cards, %d links (drag card edge handles to connect, select and press Delete to remove)" % [int(r["items"]), int(r["links"])])
		"board_drop_activate":
			var r = _board_frame(view, "drop", "default", "drop", {"width": 580, "height": 350, "minimap": true})
			view.secondary("Try: 1) drag a handle from a card and release on empty space to auto-create and link a card; 2) double-click empty space to create a card; 3) double-click an existing card to count.")
			view.label("Last activity: " + str(r["log"]))
			view.muted("Cards: " + str(r["items"]) + " · Links: " + str(r["links"]))
		"board_label_edit":
			var r = _board_frame(view, "label", "label", "label", {"width": 580, "height": 300}, {})
			view.label("Click a link's midpoint pill to edit in place; Enter to commit / Esc to cancel")
			view.label("Last label event: " + str(r["log"]))
			view.muted("Current label texts: " + "  |  ".join(PackedStringArray(r["label_texts"])))
		"board_context_menu":
			var r = _board_frame(view, "ctxmenu", "default", "plain", {"width": 580, "height": 330}, {}, true)
			view.secondary("Right-click a card, link, or empty canvas (or press Shift+F10 after selecting) to open the context menu")
			view.muted("Cards: " + str(r["items"]) + " · Links: " + str(r["links"]) + " · " + str(r["log"]))
		"canvas_controls":
			var r = _graph_frame(view, "cc", "default", "basic", {"width": 580, "height": 340, "minimap": false}, true, {
				"steps": [0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0],
				"toggles": [{"icon": "grip", "label": "Show Background Grid", "on": true, "key": "grid"}],
			})
			var cc = r["cc"]
			view.secondary("The control rail floats on the right edge of the editor: custom zoom presets, with a live toggle controlling grid visibility.")
			view.muted("flags=" + str(cc["flags"]) + " · zoomed=" + str(cc["zoomed"]) + " · zoom=%.3f" % float(cc["view"]["zoom"]))
		"dock_icon_bar":
			view.label("App bottom icon dock (hover icons to try magnification):")
			view.gap(28)
			view.cui_call("dock_begin", ["demo_nbd_dock_main", {"size": 50, "magnify": 1.65}])
			for item in [["house", "Home"], ["folder", "Files"], ["search", "Search"], ["star", "Favorites"]]:
				if view.cui_call("dock_item", [item[0], item[1], {}]):
					_dock_clicks = "Clicked: " + str(item[1])
			view.cui_call("dock_separator", [])
			for item in [["image", "Photos"], ["mail", "Mail"], ["settings", "Settings"]]:
				if view.cui_call("dock_item", [item[0], item[1], {}]):
					_dock_clicks = "Clicked: " + str(item[1])
			view.cui_call("dock_end", [])
			view.gap(8)
			view.secondary(_dock_clicks if not _dock_clicks.is_empty() else "No icon clicked yet (click any icon to try)")
			view.muted("dock is the bottom magnifying icon bar; dockspace is the IDE split docking workspace — do not confuse the two.")
		"dock_item":
			view.label("Icon items with custom colors, running dots, and badges:")
			view.gap(28)
			view.cui_call("dock_begin", ["demo_nbd_dock_badges", {"size": 46, "magnify": 1.5}])
			var specs = [
				{"icon": "message", "label": "Messages (108 -> 99+)", "opts": {"color": "#3b82f6", "running": true, "badge": 108}},
				{"icon": "mail", "label": "Mail (5)", "opts": {"color": "#22c55e", "badge": 5}},
				{"icon": "bell", "label": "Notifications (12)", "opts": {"color": "#f59e0b", "running": true, "badge": 12}},
				{"icon": "house", "label": "Home (Running)", "opts": {"color": "#8b5cf6", "running": true}},
				{"icon": "trash", "label": "Trash", "opts": {}},
			]
			var hit_idx := -1
			for i in specs.size():
				if view.cui_call("dock_item", [specs[i]["icon"], specs[i]["label"], specs[i]["opts"]]):
					hit_idx = i
			view.cui_call("dock_end", [])
			if hit_idx >= 0:
				_dock_clicks = "Just clicked: " + str(specs[hit_idx]["label"])
			view.gap(8)
			view.secondary(_dock_clicks if not _dock_clicks.is_empty() else "Click a colored icon above to check its return value (bool)")
		"dockspace":
			view.column_begin({"width": 620, "gap": 10, "align": "start"})
			view.text("Workspace (IDE): drag tabs to the left/right/top/bottom edges of other panels to split, onto a tab bar to group, or to the outer window edge to dock globally; drag dividers to resize.", {"width": "fill", "size": 13, "color": "text_secondary"})
			view.row_begin({"width": "fill", "gap": 8, "wrap": true})
			if view.button("Classic Three-Column Layout", {"variant": "primary", "size": "sm"}):
				view.cui_call("dock_load", ["demo_nbd_ds_main", "dock1 h0.22([*Scene],h0.68([*Viewport,Assets],[*Inspector,Console]))"])
			if view.button("Two-Column Layout", {"variant": "outline", "size": "sm"}):
				view.cui_call("dock_load", ["demo_nbd_ds_main", "dock1 h0.45([*Scene,*Viewport,Inspector],[*Assets,Console])"])
			if view.button("Top-Bottom Viewport Layout", {"variant": "outline", "size": "sm"}):
				view.cui_call("dock_load", ["demo_nbd_ds_main", "dock1 v0.72([*Viewport,Scene],h0.5([*Console],[*Inspector,Assets]))"])
			if view.button("Reopen Closed Panels", {"variant": "outline", "size": "sm"}):
				_ds_main_force_open = true
			if view.checkbox("demo_ds_shortcuts_cb", "Shortcuts Ctrl+Tab / Ctrl+W", _ds_main_shortcuts):
				_ds_main_shortcuts = not _ds_main_shortcuts
			view.row_end()
			view.cui_call("dockspace_begin", ["demo_nbd_ds_main", {
				"layout": "dock1 h0.22([*Scene],h0.68([*Viewport,Assets],[*Inspector,Console]))",
				"width": 620, "height": 380, "min_panel_width": 90, "min_panel_height": 90, "shortcuts": _ds_main_shortcuts,
			}])
			_draw_ds_panels(view, "main_ds", _ds_main_force_open)
			view.cui_call("dockspace_end", [])
			_ds_main_force_open = false
			var live_ds = view.cui_call("dock_save", ["demo_nbd_ds_main"])
			view.muted("Live serialized layout (updates as you drag tabs/dividers; restore it with dock_load):")
			view.code(str(live_ds["text"]))
			view.muted("Panels use the name after ### (Scene / Viewport / Assets / Inspector / Console) as their docking identity and display an English tab label. Shortcuts take effect inside the workspace only when enabled.")
			view.column_end()
		"dock_panel":
			view.row_begin({"width": 600, "gap": 10, "align": "center"})
			if view.button("Reopen All Panels", {"variant": "secondary", "size": "sm"}):
				_dock_panel_force_open = true
			view.muted("Inspector shows a dirty dot; Viewport has closable=false so it cannot be closed.")
			view.row_end()
			view.cui_call("dockspace_begin", ["demo_nbd_ds_panel", {
				"layout": "dock1 h0.5([*Scene,Assets,Inspector],[*Viewport,Console])", "width": 600, "height": 320,
			}])
			_draw_ds_panels(view, "pnl_ds", _dock_panel_force_open, true, false)
			view.cui_call("dockspace_end", [])
			_dock_panel_force_open = false
			view.muted("The close button writes open=false persisted in C++ bstate (dock_open:<open_key>); the button above restores it via opts.set_open.")
		"dock_layout_io":
			var ds_id = "demo_nbd_ds_io"
			view.row_begin({"width": 600, "gap": 8, "wrap": true})
			if view.button("Save Layout Snapshot", {"variant": "primary", "size": "sm"}):
				_dock_saved_text = str(view.cui_call("dock_save", [ds_id])["text"])
				_dock_io_msg = "Layout snapshot saved"
			if view.button("Restore Saved Snapshot", {"variant": "secondary", "size": "sm"}):
				if not _dock_saved_text.is_empty():
					var ok = view.cui_call("dock_load", [ds_id, _dock_saved_text])
					_dock_io_msg = "Restore layout returned: " + str(ok)
			if view.button("Left-Right Preset", {"variant": "secondary", "size": "sm"}):
				var ok1 = view.cui_call("dock_load", [ds_id, "dock1 h0.28([*Scene,Assets],[*Viewport,Console,Inspector])"])
				_dock_io_msg = "Load left-right preset returned: " + str(ok1)
			if view.button("Top-Bottom Preset", {"variant": "secondary", "size": "sm"}):
				var ok2 = view.cui_call("dock_load", [ds_id, "dock1 v0.62([*Viewport,Scene],[*Console,Assets,Inspector])"])
				_dock_io_msg = "Load top-bottom preset returned: " + str(ok2)
			if view.button("Test Invalid Text", {"variant": "outline", "size": "sm"}):
				var ok3 = view.cui_call("dock_load", [ds_id, "this is not a dock layout"])
				_dock_io_msg = "Invalid text returned (expected false and unchanged layout): " + str(ok3)
			view.row_end()
			view.cui_call("dockspace_begin", [ds_id, {
				"layout": "dock1 h0.5([*Scene,Assets],[*Viewport,Console,Inspector])", "width": 600, "height": 280,
			}])
			_draw_ds_panels(view, "io_ds")
			view.cui_call("dockspace_end", [])
			var live = view.cui_call("dock_save", [ds_id])
			view.secondary(_dock_io_msg)
			view.muted("Current live layout (dock_save returned length=" + str(live["length"]) + "):")
			view.code(str(live["text"]))
	view.column_end()
