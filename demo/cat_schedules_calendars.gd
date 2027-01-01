extends RefCounted

# Schedules and dates domain: all 15 C APIs registered under canonical short names, 11 standalone pages (including date utilities and network/path utilities).
# Visual components can be categorized semantically into "Schedules & Dates", "Images & Media", or "Form Controls".

var _img_built := false
var _img_before: Image
var _img_after: Image
var _resets := {}
var _util_offset := 0
var _crop_aspect := 1.7777778
var _crop_round := false
var _http_method := 0
var _http_status := 200
var _probe_path := "avatar.png"

func category_name() -> String:
	return "Schedules & Dates"

func items() -> Array:
	return [
		{"id": "week_calendar", "cat": "Schedules & Dates", "title": "Week Calendar", "method": "week_calendar", "brief": "Draggable schedule events on a seven-day time grid", "methods": ["week_calendar"]},
		{"id": "month_calendar", "cat": "Schedules & Dates", "title": "Month Calendar", "method": "month_calendar", "brief": "Month calendar with event bars, multi-day selection, and drag-to-move", "methods": ["month_calendar"]},
		{"id": "range_calendar", "cat": "Schedules & Dates", "title": "Range Calendar", "method": "range_calendar", "brief": "Single or dual month grid for picking start and end dates", "methods": ["range_calendar"]},
		{"id": "date_range_picker", "cat": "Schedules & Dates", "title": "Date Range Picker", "method": "date_range_picker", "brief": "Range dropdown with presets and a popup dual-month calendar", "methods": ["date_range_picker"]},
		{"id": "gantt", "cat": "Schedules & Dates", "title": "Gantt Chart", "method": "gantt", "brief": "Task scheduling, progress bars, dependency links, and milestones", "methods": ["gantt"]},
		{"id": "timeline_item", "cat": "Schedules & Dates", "title": "Timeline Item", "method": "timeline_item", "brief": "Event node with icon badge, connector line, and timestamp", "methods": ["timeline_item"]},
		{"id": "date_utils", "cat": "Schedules & Dates", "title": "Date Utilities", "method": "date_today", "brief": "Convert between today's date and days since the 1970 epoch", "methods": ["date_today", "date_to_days", "date_from_days"]},
		{"id": "cropper", "cat": "Images & Media", "title": "Image Cropper", "method": "cropper", "brief": "Draggable, resizable crop box with circular avatar masking", "methods": ["cropper"]},
		{"id": "image_compare", "cat": "Images & Media", "title": "Image Compare", "method": "image_compare", "brief": "Compare before and after images with a draggable divider", "methods": ["image_compare"]},
		{"id": "kv_editor", "cat": "Form Controls", "title": "Key-Value Editor", "method": "kv_editor", "brief": "Key-value table with add/remove, toggles, and secret masking", "methods": ["kv_editor"]},
		{"id": "http_path_utils", "cat": "Schedules & Dates", "title": "HTTP & Path Utilities", "method": "http_method_name", "brief": "HTTP method names, status reason phrases, and path extension filtering", "methods": ["http_method_name", "http_reason", "path_has_extension"]},
	]

func docs() -> Dictionary:
	return {
		"week_calendar": {
			"intro": "The week calendar lays out schedule events across a seven-column weekly time grid and automatically columns overlapping events. Users can drag events to move them in time or across days, and drag the bottom edge of an event to adjust its end time; when keyboard-focused, arrow keys fine-tune the time (Shift+Up/Down adjusts the end time). Drag results are stored in C++ internal state persisted by id, so passing the initial events array every frame does not overwrite dragged positions.",
			"code": "var monday = cui_call(\"date_from_days\", [20000])\nvar evs = [{\"title\": \"Standup\", \"day\": 0, \"start\": 9.5, \"end\": 10.5, \"tone\": \"info\"}]\nvar r = cui_call(\"week_calendar\", [\"wk1\", monday, evs, {\"start_hour\": 8, \"end_hour\": 20}])\nprint(r[\"activated\"], r[\"events\"])",
			"opts": [
				["args[0] (id)", "Unique component id, also used to derive the persistence key <id>:week_cal"],
				["args[1] (week_start)", "Start date of the week (usually Monday): {year, month, day} dictionary or epoch days int"],
				["args[2] (events)", "Event Array: {title, detail?, day(0..6), start(hour float), end(hour float), tone?}; tone supports neutral/info/success/warning/danger/violet/teal/rose/accent or 0..8"],
				["args[3] (opts)", "Optional options dictionary, see below"],
				["opts.start_hour / end_hour", "Start and end hours to display, default 7 / 21 (end_hour must be greater than start_hour)"],
				["opts.hour_height / height", "Pixel height per hour (default 52) and scroll grid height cui_size (default 460)"],
				["opts.read_only / plain", "read_only makes it read-only (events can still be clicked to activate); plain removes outer frame background and border"],
				["opts.reset / opts.sync", "When true on the current frame, re-syncs initial event positions from args[2]; you can also call view.clear_state(\"<id>:week_cal\") outside the draw pass to clear"],
				["Returns", "Dictionary: {activated: int(-1 if none), index: int(same as activated), moved: bool(dragged this frame), changed: bool, events: Array(current event data with latest day/start/end)}"],
			],
		},
		"month_calendar": {
			"intro": "The month calendar displays a full month date grid with event bars per day (all-day events are color bars, single-day timed events show the time on the left). Supports switching months left/right, returning to today, clicking to select a date, and double-clicking a date to request a new event; when movable is enabled, events can be dragged directly to other date cells (dragging is automatically disabled on compact narrow-screen grids). The displayed month, selected date, and event list are persisted across frames by C++ per id.",
			"code": "var r = cui_call(\"month_calendar\", [\"mc1\", {\"year\": 2027, \"month\": 1}, [{\"title\": \"Release\", \"start\": {\"year\": 2027, \"month\": 1, \"day\": 15}, \"all_day\": true, \"tone\": \"accent\"}], {\"cell_height\": 80, \"movable\": true}])\nprint(r[\"month\"], r[\"selected\"])",
			"opts": [
				["args[0] (id)", "Unique component id, derives persistence key <id>:month_cal"],
				["args[1] (month)", "Initial displayed month dictionary {year, month, day} (day is treated as 1 after init; defaults to today if omitted)"],
				["args[2] (events)", "Event Array: {title, start:{year,month,day}, end?(omitted or earlier means single-day), time?(hour float such as 9.5=9:30), all_day?, tone?}; changing the total element count automatically re-syncs"],
				["args[3] (opts)", "Optional options dictionary"],
				["opts.selected", "Initially selected date {year, month, day} (unselected if omitted); selection result is also in the return value selected"],
				["opts.first_weekday / day_names / month_names", "first_weekday 0=Mon..6=Sun; day_names is 7 short names (Monday first), month_names is 12 names (January first)"],
				["opts.cell_height / hour12 / today", "Cell height (default 104, 46 on narrow screens); hour12 uses 12-hour clock; today overrides the \"today\" date"],
				["opts.movable / manual_move", "movable allows dragging events to new dates (default true); by default the handler automatically applies moved_days to persisted event dates, or with manual_move=true the caller handles it"],
				["opts.reset / opts.sync", "When true on the current frame, resets month, selected date, and events back to initial arguments"],
				["Returns", "Dictionary: {event(clicked event index or -1), day_clicked, day_activated, month_changed, moved(moved event index or -1), moved_days, month, selected, changed}"],
			],
		},
		"range_calendar": {
			"intro": "The range calendar shows 1 or 2 months in an inline grid. Users click a start date and then an end date to complete a range selection, with live hover preview of the pending range. Clicking again restarts from a new start point. Range state is stored in C++ (zero date year=0 means not selected yet), and the reset argument restores the initial range.",
			"code": "var r = cui_call(\"range_calendar\", [\"rc1\", {\"start\": {\"year\": 2027, \"month\": 1, \"day\": 5}, \"end\": {\"year\": 2027, \"month\": 1, \"day\": 12}}, 2])\nprint(r[\"start\"], r[\"end\"], r[\"changed\"])",
			"opts": [
				["args[0] (id)", "Unique component id, derives persistence key <id>:range_cal"],
				["args[1] (range)", "Initial range dictionary {start: {year,month,day}, end: {year,month,day}}; year=0 or an empty dictionary means unselected"],
				["args[2] (months)", "Number of side-by-side months: 1 or 2 (default 2, out-of-range values are clamped)"],
				["args[3] (opts)", "Optional extra dictionary; supports {\"reset\": true} or {\"sync\": true} to reset the range on that frame"],
				["Returns", "Dictionary: {changed: bool, range: {start, end}, start: {year,month,day}, end: {year,month,day}}"],
			],
		},
		"date_range_picker": {
			"intro": "The date range picker is a dropdown input with a calendar icon and range text. Clicking opens a popup containing quick presets (today, yesterday, last 7 days, etc.) and a dual/single-month range calendar. The popup closes automatically once a complete range is chosen. Unlike the single-day native date_picker, it manages start/end dates.",
			"code": "var r = cui_call(\"date_range_picker\", [\"drp1\", {\"start\": {\"year\": 2027, \"month\": 3, \"day\": 1}}, {\"label\": \"Report Range\", \"width\": 300, \"no_presets\": false}])\nprint(r[\"start\"], r[\"end\"])",
			"opts": [
				["args[0] (id)", "Unique dropdown id, derives persistence key <id>:range_picker"],
				["args[1] (range)", "Initial range {start: {year,month,day}, end: {year,month,day}}; only one of start or end may be given"],
				["args[2] (opts)", "Options dictionary"],
				["opts.label / placeholder", "Label above the input (hidden if omitted); placeholder text when no range is selected (default Pick a date range)"],
				["opts.width / no_presets", "Input width cui_size (default 280); no_presets=true hides the left preset list"],
				["opts.reset / opts.sync", "Resets the range to the args[1] initial value on that frame"],
				["Returns", "Dictionary: {changed: bool, range: {start, end}, start: {year,month,day}, end: {year,month,day}}"],
			],
		},
		"gantt": {
			"intro": "The Gantt chart has a task and owner list on the left and a horizontally scrollable date timeline on the right, drawing task bars, completion progress, dependency links, milestone diamonds, and a today marker line. Task bars can be dragged as a whole to reschedule, or dragged by their left/right ends to adjust start/end dates; after keyboard focus, arrow keys move tasks (Shift+arrow adjusts duration). C returns the index of the clicked/keyboard-activated task (also returned in read-only mode), and dates modified by dragging are stored in C++ persistent state and returned with the result.",
			"code": "var origin = cui_call(\"date_today\", [])\nvar tasks = [{\"name\": \"Requirements Review\", \"owner\": \"Lin\", \"start\": 0, \"end\": 5, \"progress\": 0.8, \"state\": \"active\"}]\nvar r = cui_call(\"gantt\", [\"gt1\", tasks, origin, 21, {\"day_width\": 24, \"today\": 5}])\nprint(r[\"activated\"])",
			"opts": [
				["args[0] (id)", "Unique component id, derives persistence key <id>:gantt"],
				["args[1] (tasks)", "Task Array: {name, owner?(shows initial-letter avatar), start(day offset relative to origin), end(end offset, length=end-start), progress?(0..1), tone?, depends_on?(-1 for none), milestone?(bool), state?(0..3 or auto/done/active/planned)}"],
				["args[2] (origin)", "Date corresponding to day 0 of the timeline {year, month, day} (also accepts epoch days int)"],
				["args[3] (days)", "Total timeline days (default 28, range 1..3660); if a Dictionary is passed directly here, it is treated as opts and days is read from opts.days"],
				["args[4] (opts)", "Options dictionary"],
				["opts.day_width / row_height / height", "Pixel width per day (default 30), pixel height per row (default 40), component height cui_size"],
				["opts.today", "Today day offset relative to origin, draws a \"today\" vertical line and badge; drawn only when value > 0 (0 means hidden)"],
				["opts.read_only / plain", "read_only disables dragging and keyboard rescheduling (tasks can still be activated); plain removes the outer surface"],
				["opts.reset / opts.sync", "Resets each task's start/end/progress back to the values passed in args[1] on that frame"],
				["Returns", "Dictionary: {activated(activated task index or -1), index, moved(whether rescheduled this frame), changed, origin, days, tasks: Array(each with latest start, end, start_date, end_date, progress, milestone)}"],
			],
		},
		"timeline_item": {
			"intro": "A timeline node draws a single entry in release logs, approval flows, or activity history: an icon circular badge on the left with a connector line below, and a title, right-aligned timestamp, and description text on the right. Calling timeline_item repeatedly builds a vertical timeline; pass last=true on the final node to remove its bottom connector and tighten spacing. This component has no begin/end pairing and is not a standalone framed container.",
			"code": "cui_call(\"timeline_item\", [\"Merged to main\", {\"time\": \"10:30\", \"icon\": \"circle_check\", \"tone\": \"success\", \"description\": \"CI checks passed\"}])\ncui_call(\"timeline_item\", [\"Release v1.4\", {\"time\": \"Just now\", \"icon\": \"zap\", \"tone\": \"accent\", \"last\": true}])",
			"opts": [
				["args[0] (title)", "Node title string"],
				["args[1] (opts)", "Options dictionary"],
				["opts.time / description", "time is muted time text to the right of the title; description is the paragraph below the title"],
				["opts.icon / tone", "icon supports names such as circle_check / clock / zap / calendar / star / sparkles (default dot); tone sets the dot theme color"],
				["opts.last", "Pass true on the last node: hides the bottom connector line and removes bottom spacing"],
				["Returns", "bool (true when drawn normally; nil when called outside a UI build frame)"],
			],
		},
		"date_utils": {
			"intro": "Three pure date algorithm utilities: date_today returns today's date in the local timezone; date_to_days converts year/month/day to days since 1970-01-01 (positive or negative, commonly used for date arithmetic and weekday calculation, with weekday index formula (days + 3) % 7 where Monday is 0); date_from_days performs the inverse conversion. None of these functions depend on UI context or a draw frame, and can be called at any time.",
			"code": "var t = cui_call(\"date_today\", [])\nvar n = cui_call(\"date_to_days\", [t])\nvar next_week = cui_call(\"date_from_days\", [n + 7])\nprint(t, next_week)",
			"opts": [
				["date_today()", "No arguments, returns local today's date {year: int, month: 1..12, day: 1..31}"],
				["date_to_days(date)", "Argument is a {year, month, day} dictionary (returns 0 if year<=0); returns integer days relative to 1970-01-01"],
				["date_from_days(days)", "Argument is integer days; returns a {year, month, day} dictionary"],
			],
		},
		"cropper": {
			"intro": "The image cropper displays the whole image with an adjustable crop box on a dark canvas. Supports dragging the box to move it, dragging edges/corners to resize the selection, or dragging on empty space to reselect. Supports aspect ratio locking (aspect) and circular avatar masking (round, forced 1:1); after keyboard focus, arrow keys move by 1 pixel each press (Shift accelerates to 10 pixels). The image parameter accepts a Godot Image object, an image file path string, or a texture handle int.",
			"code": "var r = cui_call(\"cropper\", [\"crop1\", image_or_path, {\"x\": 40, \"y\": 30, \"w\": 200, \"h\": 150}, {\"aspect\": 1.0, \"height\": 320}])\nprint(r[\"crop\"])",
			"opts": [
				["args[0] (id)", "Unique cropper id, derives persistence key <id>:crop_rect"],
				["args[1] (source)", "Godot Image object, image path string, or raw cui_texture int; Image/path is automatically converted to a texture and cached by object/path, with dimensions taken from the image"],
				["args[2] (crop)", "Initial crop rect {x, y, w, h} (in image pixel coordinates, also accepts Rect2 or [x,y,w,h]); when all 0 or an empty dictionary {}, CUI automatically fits it centered by aspect"],
				["args[3] (opts)", "Options dictionary"],
				["opts.width / height", "Canvas size cui_size (default width adaptive, height 360); note that height here is also a cui_size"],
				["opts.aspect / round / min_size", "aspect crop box width/height ratio (0 for free ratio); round circular mask (forces 1:1); min_size minimum side length in pixels (default 16)"],
				["opts.image_w / opts.image_h", "Only specify image pixel dimensions when source is passed as a raw texture handle int; automatically obtained for Image/path"],
				["opts.reset / opts.sync", "Resets the crop box to the args[2] initial value on that frame; or call view.clear_state(\"<id>:crop_rect\") outside the draw pass"],
				["Returns", "Dictionary: {changed: bool(crop box changed this frame), crop: {x, y, w, h}, image_w: int, image_h: int}"],
			],
		},
		"image_compare": {
			"intro": "Image compare stacks before and after images inside the same frame and uses a draggable white divider handle to reveal differences. Supports dragging the divider with the mouse and fine-tuning by 5% steps with Left/Right arrow keys when focused; images are fill-cropped by width/height without stretching. The divider position is stored in the <id>:compare_pos float state, so passing an initial value every frame does not reset the dragged position.",
			"code": "var r = cui_call(\"image_compare\", [\"cmp1\", before_img, after_img, 0.5, {\"width\": 520, \"height\": 300, \"before_label\": \"Original\", \"after_label\": \"New\"}])\nprint(r[\"pos\"])",
			"opts": [
				["args[0] (id)", "Unique comparer id, position state key is <id>:compare_pos"],
				["args[1] (before) / args[2] (after)", "Left/right (before/after) images: Godot Image, path string, or texture handle int"],
				["args[3] (pos_init)", "Initial divider position 0..1 (default 0.5); an opts dictionary can also be passed directly in this position"],
				["args[4] (opts)", "Options dictionary"],
				["opts.width / height", "width is cui_size (default fill); height is a float in pixels (default 280)"],
				["opts.before_label / after_label", "Top-left and top-right corner badge text (default Before / After)"],
				["opts.aspect", "Image aspect ratio width/height (used for fill cropping, defaults to the component frame when 0)"],
				["opts.reset / opts.sync", "Resets divider position to initial pos_init on that frame (or use view.clear_state(\"<id>:compare_pos\"))"],
				["Returns", "Dictionary: {changed: bool, value: float(current pos), pos: float(0..1)}"],
			],
		},
		"kv_editor": {
			"intro": "The key-value editor edits a set of key-value pairs (typically HTTP headers, URL query params, or environment variables). Each row has an enable checkbox, key input (automatically flags spaces or duplicate key issues), value input, secret lock toggle, and delete button; a blank new row is reserved at the bottom and typing text automatically adds a pair. The C interface modifies the char arrays and count in place, and the wrapper persists the pairs buffer across frames by id in ext_structs, ensuring continuous typing and cursor position are not overwritten by an external static array.",
			"code": "var r = cui_call(\"kv_editor\", [\"kv1\", [{\"key\": \"Accept\", \"value\": \"application/json\"}], 16, {\"width\": 540}])\nfor p in r[\"pairs\"]:\n\tprint(p[\"key\"], p[\"value\"])",
			"opts": [
				["args[0] (id)", "Unique editor id, persistence key is <id>:kv_pairs (stored in ext_structs)"],
				["args[1] (pairs)", "Initial key-value pair Array: {key, value, enabled?(default true), secret?(default false)}; key max 63 bytes, value max 255 bytes"],
				["args[2] (capacity)", "Maximum pair capacity (including new-row space, default max(array length+8, 8), range 1..1024); an opts dictionary can also be passed directly"],
				["args[3] (opts)", "Options dictionary"],
				["opts.key_placeholder / value_placeholder", "Key/value input placeholder text (default Key / Value)"],
				["opts.no_toggles / no_secrets / read_only", "no_toggles hides enable checkboxes; no_secrets hides the secret lock button; read_only is read-only"],
				["opts.width / capacity", "Overall width cui_size (default fill); capacity can also be written inside opts"],
				["opts.reset / opts.sync", "Clears internal edited content and reloads from args[1] on that frame; or call view.clear_state(\"<id>:kv_pairs\") outside the draw pass"],
				["Returns", "Dictionary: {changed: bool, count: int(current valid pair count), capacity: int, pairs: Array(each {key, value, enabled, secret})}"],
			],
		},
		"http_path_utils": {
			"intro": "This page groups the three pure utility functions from the manifest: http_method_name maps the 0..6 CUI_HTTP_* enums to strings such as GET/POST; http_reason maps an HTTP status code (such as 404) to its standard reason phrase (Not Found); path_has_extension checks whether a file path's extension matches a filter string (commonly used for drag-and-drop file filtering). None of them require ui or a draw frame, and they return plain strings or booleans.",
			"code": "var m = cui_call(\"http_method_name\", [0])\nvar rsn = cui_call(\"http_reason\", [404])\nvar ok = cui_call(\"path_has_extension\", [\"cover.png\", \"png;jpg;pdf\"])\nprint(m, rsn, ok)",
			"opts": [
				["http_method_name(method)", "Argument int 0..6 corresponds to CUI_HTTP_GET/POST/PUT/PATCH/DELETE/HEAD/OPTIONS; returns uppercase method name, or \"\" when out of range"],
				["http_reason(status)", "Argument int HTTP status code (e.g. 200, 404, 500); returns English reason phrase, or \"\" when unknown"],
				["path_has_extension(path, accept)", "path is a full path or file name; accept is an extension list (supports ';', ',', space separators and '.' or '*' prefixes such as \"png;jpg\" or \"*.png\"); returns true when accept is empty"],
				["Returns", "String and bool respectively; neither modifies CUI state"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	match page_id:
		"week_calendar":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var wd = (td + 3) % 7
			var monday = view.cui_call("date_from_days", [td - wd])
			var evs := [
				{"title": "Product Standup", "detail": "Room A", "day": 0, "start": 9.5, "end": 10.25, "tone": "info"},
				{"title": "UI Review", "detail": "Design system alignment", "day": 1, "start": 11.0, "end": 12.0, "tone": "violet"},
				{"title": "Release Integration", "detail": "Frontend/backend API", "day": 2, "start": 13.0, "end": 15.5, "tone": "success"},
				{"title": "Architecture Review", "detail": "Draft review", "day": 2, "start": 14.0, "end": 16.0, "tone": "warning"},
				{"title": "Client Demo", "detail": "Online meeting", "day": 3, "start": 10.0, "end": 11.5, "tone": "rose"},
				{"title": "Release Window", "day": 4, "start": 16.0, "end": 17.5, "tone": "accent"},
			]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("Reset Event Positions###sched_wk_reset", {"variant": "outline", "size": "sm"}):
				_resets["week"] = true
			view.secondary("Drag event bars to move across days, drag bottom edge to resize duration")
			view.row_end()
			var opts := {"start_hour": 8.0, "end_hour": 19.0, "hour_height": 40.0, "height": 420, "reset": _take_reset("week")}
			var r = view.cui_call("week_calendar", ["demo_sched_week", monday, evs, opts])
			var last_info := "Click an event to activate; none activated yet"
			if int(r["activated"]) >= 0:
				last_info = "Activated event this frame #%d: %s" % [int(r["activated"]), str(evs[int(r["activated"])]["title"])]
			view.secondary(last_info + " · Event count: %d" % r["events"].size())

		"month_calendar":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var month_dict = {"year": today_d["year"], "month": today_d["month"], "day": 1}
			var d_minus = view.cui_call("date_from_days", [td - 1])
			var d_plus2 = view.cui_call("date_from_days", [td + 2])
			var d_plus3 = view.cui_call("date_from_days", [td + 3])
			var evs := [
				{"title": "Sprint", "start": today_d, "end": d_plus3, "all_day": true, "tone": "accent"},
				{"title": "Retro", "start": d_minus, "all_day": true, "tone": "teal"},
				{"title": "Design Review", "start": today_d, "time": 10.0, "tone": "violet"},
				{"title": "Release", "start": d_plus2, "all_day": true, "tone": "success"},
				{"title": "Community Livestream", "start": d_plus3, "time": 19.5, "tone": "rose"},
			]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("Reset Month###sched_mc_reset", {"variant": "outline", "size": "sm"}):
				_resets["month"] = true
			view.secondary("Drag events across days · Double-click a date to create")
			view.row_end()
			var opts := {"cell_height": 66.0, "first_weekday": 0, "movable": true, "day_names": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"], "reset": _take_reset("month")}
			var r = view.cui_call("month_calendar", ["demo_sched_month", month_dict, evs, opts])
			var sel = r["selected"]
			var mon = r["month"]
			view.secondary("Month: %d-%02d · Selected: %d-%02d-%02d · Moved event: %d (%d days)" % [int(mon["year"]), int(mon["month"]), int(sel["year"]), int(sel["month"]), int(sel["day"]), int(r["moved"]), int(r["moved_days"])])

		"range_calendar":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var s = view.cui_call("date_from_days", [td])
			var e = view.cui_call("date_from_days", [td + 6])
			var ropts := {}
			if _take_reset("rcal"):
				ropts["reset"] = true
			var r = view.cui_call("range_calendar", ["demo_sched_rcal", {"start": s, "end": e}, 2, ropts])
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("Reset to One Week###sched_rc_reset", {"variant": "outline", "size": "sm"}):
				_resets["rcal"] = true
			view.secondary("Start %s ~ End %s" % [_fmt_d(r["start"]), _fmt_d(r["end"])])
			view.row_end()

		"date_range_picker":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var s = view.cui_call("date_from_days", [td - 7])
			var e = view.cui_call("date_from_days", [td])
			var dopts := {"label": "Report Date Range", "placeholder": "Select start and end dates", "width": 320, "no_presets": false}
			dopts["reset"] = _take_reset("drp")
			var r = view.cui_call("date_range_picker", ["demo_sched_drp", {"start": s, "end": e}, dopts])
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("Reset Range###sched_drp_reset", {"variant": "outline", "size": "sm"}):
				_resets["drp"] = true
			view.secondary("Current range: %s to %s" % [_fmt_d(r["start"]), _fmt_d(r["end"])])
			view.row_end()
			view.secondary("Tip: click the input above to open the popup calendar; it closes automatically after picking a preset or two complete dates.")

		"gantt":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var origin = view.cui_call("date_from_days", [td - 4])
			var tasks := [
				{"name": "Requirements", "owner": "Lin Xi", "start": 0, "end": 5, "progress": 1.0, "state": "done"},
				{"name": "Visuals & Prototype", "owner": "Su He", "start": 4, "end": 11, "progress": 0.65, "state": "active", "depends_on": 0},
				{"name": "Core Development", "owner": "Chen Mo", "start": 10, "end": 20, "progress": 0.3, "state": "active", "depends_on": 1},
				{"name": "Regression Testing", "owner": "Zhou Zhou", "start": 20, "end": 26, "progress": 0.0, "state": "planned", "depends_on": 2},
				{"name": "Official Release", "owner": "Lin Xi", "start": 27, "end": 28, "milestone": true, "depends_on": 3},
			]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("Reset Schedule###sched_gantt_reset", {"variant": "outline", "size": "sm"}):
				_resets["gantt"] = true
			view.secondary("Drag task bars to reschedule · Drag ends to adjust start/end")
			view.row_end()
			var opts := {"day_width": 20.0, "row_height": 38.0, "height": 280, "today": 4, "reset": _take_reset("gantt")}
			var r = view.cui_call("gantt", ["demo_sched_gantt", tasks, origin, 32, opts])
			var msg := "Click any task to view activated index (current: %d)" % int(r["activated"])
			if int(r["activated"]) >= 0 and int(r["activated"]) < r["tasks"].size():
				var t = r["tasks"][int(r["activated"])]
				msg = "Task '%s': %s -> %s" % [str(t["name"]), _fmt_d(t["start_date"]), _fmt_d(t["end_date"])]
			view.secondary(msg)

		"timeline_item":
			view.box_begin({"dir": "column", "width": 540, "gap": 2, "pad": 12, "bg": "surface", "border": 1, "border_color": "border", "radius": 12})
			view.cui_call("timeline_item", ["Submit Pull Request", {"time": "Yesterday 16:20", "icon": "send", "tone": "info", "description": "feat/calendar: added week calendar drag and month calendar event bars"}])
			view.cui_call("timeline_item", ["Code Review Approved", {"time": "Yesterday 18:05", "icon": "circle_check", "tone": "success", "description": "Approved by 2 reviewers, all CI pipeline checks green"}])
			view.cui_call("timeline_item", ["Merged into main", {"time": "Today 09:12", "icon": "zap", "tone": "accent", "description": "Generated prerelease build package v2.7.0-rc.3"}])
			view.cui_call("timeline_item", ["Canary Rollout 10%", {"time": "Today 14:00", "icon": "clock", "tone": "warning", "description": "Monitor error rate and crash metrics, full rollout in 2 hours"}])
			view.cui_call("timeline_item", ["Full Release Milestone", {"time": "Planned", "icon": "star", "tone": "violet", "last": true, "description": "Marks the last node once done (no connector line)"}])
			view.box_end()
			view.secondary("Each timeline_item call draws one row; calling them consecutively forms a vertical timeline, pass last: true on the final node.")

		"date_utils":
			var today_d = view.cui_call("date_today", [])
			var td = view.cui_call("date_to_days", [today_d])
			var target_days = td + _util_offset
			var target = view.cui_call("date_from_days", [target_days])
			var roundtrip = view.cui_call("date_to_days", [target])
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("-30 days", {"variant": "outline", "size": "sm"}):
				_util_offset -= 30
			if view.button("-1 day", {"variant": "secondary", "size": "sm"}):
				_util_offset -= 1
			if view.button("Today", {"variant": "primary", "size": "sm"}):
				_util_offset = 0
			if view.button("+1 day", {"variant": "secondary", "size": "sm"}):
				_util_offset += 1
			if view.button("+30 days", {"variant": "outline", "size": "sm"}):
				_util_offset += 30
			view.row_end()
			view.separator()
			view.label("Today (date_today): %s" % _fmt_d(today_d))
			view.label("Today epoch days (date_to_days): %d · This Monday epoch days: %d" % [int(td), int(td - (td + 3) % 7)])
			view.label("Offset by %d days (date_from_days): %s (weekday index Mon=0: %d)" % [_util_offset, _fmt_d(target), (roundtrip + 3) % 7])
			view.code("var t = cui_call(\"date_today\", [])\nvar n = cui_call(\"date_to_days\", [t])\nvar d = cui_call(\"date_from_days\", [n + 7])")

		"cropper":
			_ensure_images()
			var labels := [
				["16:9 Banner", 16.0 / 9.0, false],
				["1:1 Square", 1.0, false],
				["4:3 Classic", 4.0 / 3.0, false],
				["Circle Avatar", 1.0, true],
				["Free Ratio", 0.0, false],
			]
			view.row_begin({"width": 560, "gap": 6, "wrap": true, "align": "center"})
			for item in labels:
				if view.button(str(item[0]), {"variant": "primary" if _crop_round == bool(item[2]) and abs(_crop_aspect - float(item[1])) < 0.01 else "secondary", "size": "sm"}):
					_crop_aspect = float(item[1])
					_crop_round = bool(item[2])
			if view.button("Reset Box###sched_crop_reset", {"variant": "outline", "size": "sm"}):
				_resets["crop"] = true
			view.row_end()
			var opts := {"width": 560, "height": 330, "aspect": _crop_aspect, "round": _crop_round, "reset": _take_reset("crop")}
			var r = view.cui_call("cropper", ["demo_sched_crop", _img_before, {"x": 80, "y": 50, "w": 260, "h": 190}, opts])
			var c = r["crop"]
			view.secondary("Crop rect (px): x=%.1f, y=%.1f, w=%.1f, h=%.1f · Source %dx%d" % [float(c["x"]), float(c["y"]), float(c["w"]), float(c["h"]), int(r["image_w"]), int(r["image_h"])])

		"image_compare":
			_ensure_images()
			var r = view.cui_call("image_compare", ["demo_sched_compare", _img_before, _img_after, 0.5, {"width": 560, "height": 340, "before_label": "Option A · Cool tones", "after_label": "Option B · Warm tones", "aspect": 1.5, "reset": _take_reset("compare")}])
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.label("Divider position: %d%%" % int(round(float(r["pos"]) * 100.0)))
			if view.button("Center###sched_cmp_mid", {"variant": "outline", "size": "sm"}):
				_resets["compare"] = true
			view.secondary("Drag the white handle left/right on the image, or click to focus and press arrow keys")

		"kv_editor":
			var init_pairs := [
				{"key": "Host", "value": "api.example.com", "enabled": true},
				{"key": "Accept", "value": "application/json", "enabled": true},
				{"key": "Authorization", "value": "Bearer sk-live-123456", "enabled": true, "secret": true},
				{"key": "X-Debug", "value": "0", "enabled": false},
			]
			var opts := {"width": 560, "key_placeholder": "Header name", "value_placeholder": "Header value", "reset": _take_reset("kv")}
			var r = view.cui_call("kv_editor", ["demo_sched_kv", init_pairs, 12, opts])
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.badge("Total %d pairs" % int(r["count"]), {"tone": "accent"})
			if view.button("Reset Pairs###sched_kv_reset", {"variant": "outline", "size": "sm"}):
				_resets["kv"] = true
			view.secondary("Lock icon toggles secrets, checkboxes toggle enabled, bottom blank row adds new entries")
			view.row_end()
			var lines := PackedStringArray()
			for p in r["pairs"]:
				if bool(p["enabled"]):
					lines.append(str(p["key"]) + ": " + ("••••••" if bool(p["secret"]) else str(p["value"])))
			view.code("\n".join(lines))

		"http_path_utils":
			view.secondary("HTTP methods and status phrases (http_method_name / http_reason)")
			view.row_begin({"width": 560, "gap": 6, "wrap": true})
			var m_names := ["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"]
			for mi in range(m_names.size()):
				if view.button(m_names[mi], {"variant": "primary" if _http_method == mi else "outline", "size": "sm"}):
					_http_method = mi
			view.row_end()
			view.row_begin({"width": 560, "gap": 6, "wrap": true})
			for code_v in [200, 201, 301, 400, 401, 404, 429, 500, 502, 999]:
				if view.button(str(code_v), {"variant": "secondary" if _http_status == code_v else "ghost", "size": "sm"}):
					_http_status = code_v
			view.row_end()
			var mname = view.cui_call("http_method_name", [_http_method])
			var reason = view.cui_call("http_reason", [_http_status])
			view.code("%s %s/1.1  ->  Status %d %s" % [str(mname), "resource", _http_status, str(reason)])
			view.separator()
			view.secondary("Extension filter (path_has_extension) · accept is \"png;jpg;webp\"")
			view.row_begin({"width": 560, "gap": 6, "wrap": true, "align": "center"})
			for p in ["avatar.png", "banner.jpg", "photo.webp", "report.pdf", "archive.tar.gz", "README"]:
				if view.button(p, {"variant": "secondary" if _probe_path == p else "ghost", "size": "sm"}):
					_probe_path = p
			view.row_end()
			var ok = view.cui_call("path_has_extension", [_probe_path, "png;jpg;webp"])
			view.code("path_has_extension(\"%s\", \"png;jpg;webp\") = %s" % [_probe_path, str(ok)])

func _take_reset(key: String) -> bool:
	var v := bool(_resets.get(key, false))
	_resets[key] = false
	return v

func _fmt_d(d) -> String:
	if d is Dictionary:
		return "%04d-%02d-%02d" % [int(d.get("year", 0)), int(d.get("month", 0)), int(d.get("day", 0))]
	return str(d)

func _ensure_images() -> void:
	if _img_built:
		return
	_img_built = true
	var w := 480
	var h := 320
	_img_before = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_img_after = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var v := float(y) / float(h)
		for x in range(w):
			var u := float(x) / float(w)
			var dx1 := (x - 140.0) / 56.0
			var dy1 := (y - 88.0) / 56.0
			var dx2 := (x - 340.0) / 72.0
			var dy2 := (y - 100.0) / 72.0
			var c1 := Color(0.22 + 0.32 * v, 0.48 + 0.22 * (1.0 - v), 0.90 - 0.2 * v).lerp(Color(0.88, 0.93, 0.97), v * 0.7)
			if dx1 * dx1 + dy1 * dy1 < 1.0:
				c1 = Color(1.0, 0.87, 0.42)
			if v > 0.68 + 0.06 * sin(u * 12.0):
				c1 = Color(0.17, 0.43 + 0.08 * v, 0.38)
			if v > 0.80 + 0.04 * cos(u * 18.0):
				c1 = Color(0.12, 0.30, 0.28)
			_img_before.set_pixel(x, y, c1)
			var c2 := Color(0.78 + 0.16 * v, 0.34 + 0.24 * v, 0.22 + 0.22 * v).lerp(Color(1.0, 0.86, 0.68), v)
			if dx2 * dx2 + dy2 * dy2 < 1.0:
				c2 = Color(1.0, 0.96, 0.82)
			if v > 0.64 + 0.07 * cos(u * 9.0):
				c2 = Color(0.44, 0.21, 0.31)
			if v > 0.80 + 0.05 * sin(u * 15.0):
				c2 = Color(0.26, 0.12, 0.20)
			_img_after.set_pixel(x, y, c2)
