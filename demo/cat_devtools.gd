extends RefCounted

func category_name() -> String:
	return "Developer Tools"

func items() -> Array:
	return [
		{"id": "api_explorer", "cat": "Developer Tools", "title": "API Explorer", "method": "api_explorer", "brief": "REST endpoint catalog grouped by tag with parameter details", "methods": ["api_explorer"]},
		{"id": "blame", "cat": "Developer Tools", "title": "Git Blame", "method": "blame", "brief": "Line-level commit attribution with commit block hover details", "methods": ["blame"]},
		{"id": "commit_graph", "cat": "Developer Tools", "title": "Commit Graph", "method": "commit_graph", "brief": "Branch lanes, merge lines, and commit list", "methods": ["commit_graph"]},
		{"id": "event_track", "cat": "Developer Tools", "title": "Event Track", "method": "event_track", "brief": "Timeline track with addable, draggable, and removable markers", "methods": ["event_track"]},
		{"id": "feature_flags", "cat": "Developer Tools", "title": "Feature Flags", "method": "feature_flags", "brief": "Multi-environment toggles, rollout percentages, and filtering", "methods": ["feature_flags"]},
		{"id": "format_bar", "cat": "Developer Tools", "title": "Format Bar", "method": "format_bar", "brief": "Floating bar for color, bold, styles, alignment, and lists", "methods": ["format_bar"]},
		{"id": "graph_view", "cat": "Developer Tools", "title": "Dependency Graph", "method": "graph_view", "brief": "Auto-layered nodes with labeled edges", "methods": ["graph_view"]},
		{"id": "keymap", "cat": "Developer Tools", "title": "Keymap", "method": "keymap", "brief": "Visual keyboard bindings with conflict detection", "methods": ["keymap"]},
		{"id": "pipeline", "cat": "Developer Tools", "title": "CI Pipeline", "method": "pipeline", "brief": "Stage and job status, duration, and selection sync", "methods": ["pipeline"]},
		{"id": "problems", "cat": "Developer Tools", "title": "Problems", "method": "problems", "brief": "Compiler and linter diagnostics grouped with severity filters", "methods": ["problems"]},
		{"id": "query_builder", "cat": "Developer Tools", "title": "Query Builder", "method": "query_builder", "brief": "Nested condition group editing with text and match evaluation", "methods": ["query_builder", "query_match", "query_text", "query_op_name"]},
		{"id": "regex_tester", "cat": "Developer Tools", "title": "Regex Tester", "method": "regex_tester", "brief": "Regex match highlighting, match count, and pure regex_search function", "methods": ["regex_tester", "regex_search"]},
		{"id": "request_bar", "cat": "Developer Tools", "title": "Request Bar", "method": "request_bar", "brief": "Request method, URL input, and Send/Cancel buttons", "methods": ["request_bar"]},
		{"id": "response_status", "cat": "Developer Tools", "title": "Response Status", "method": "response_status", "brief": "Single-line summary of status badge, latency, and payload size", "methods": ["response_status"]},
		{"id": "response_actions", "cat": "Developer Tools", "title": "Response Actions", "method": "response_actions", "brief": "Copy, regenerate, thumbs up/down, and share", "methods": ["response_actions"]},
		{"id": "schedule_picker", "cat": "Developer Tools", "title": "Schedule Picker", "method": "schedule_picker", "brief": "Visual Cron editor with upcoming run preview", "methods": ["schedule_picker"]},
		{"id": "stack_trace", "cat": "Developer Tools", "title": "Stack Trace", "method": "stack_trace", "brief": "Exception stack frames, inline source, and collapsed library frames", "methods": ["stack_trace"]},
		{"id": "test_explorer", "cat": "Developer Tools", "title": "Test Explorer", "method": "test_explorer", "brief": "Test suite tree, result counts, and run buttons", "methods": ["test_explorer"]},
		{"id": "trace_view", "cat": "Developer Tools", "title": "Trace View", "method": "trace_view", "brief": "Multi-lane span timeline with dependency links and markers", "methods": ["trace_view", "trace_sort", "trace_span_rect"]},
		{"id": "cron_tools", "cat": "Developer Tools", "title": "Cron Tools", "method": "cron_describe", "brief": "Cron natural-language description and next run calculation", "methods": ["cron_describe", "cron_next"]},
		{"id": "url_tools", "cat": "Developer Tools", "title": "URL Tools", "method": "url_params", "brief": "URL query parameter parsing and re-encoded serialization", "methods": ["url_params", "url_set_params"]},
	]

func docs() -> Dictionary:
	var d = _docs_part1()
	var d2 = _docs_part2()
	for k in d2.keys():
		d[k] = d2[k]
	return d

func _docs_part1() -> Dictionary:
	return {
		"api_explorer": {
			"intro": "API Explorer displays REST endpoints grouped by tag, with search filtering, method color badges, deprecated markers, and an expanded parameter list (location, type, required asterisk, and description). The selected index is maintained internally by default; opts.selected can set the initial value and is persisted by the wrapper. Clicking Try it returns the endpoint index in try_it.",
			"code": """var eps = [
    {"method": "GET", "path": "/users/{id}", "summary": "Fetch a single user profile", "tag": "Users", "params": [
        {"name": "id", "in": "path", "type": "string", "required": true, "description": "Unique user ID"}
    ]},
    {"method": "POST", "path": "/users", "summary": "Create a new user", "tag": "Users", "params": [
        {"name": "email", "in": "body", "type": "string", "required": true}
    ]},
    {"method": "GET", "path": "/health", "summary": "Health check (legacy)", "tag": "System", "deprecated": true}
]
var r = cui_call("api_explorer", ["api1", eps, {"width": 560, "selected": 0}])
print(r.selected, r.try_it)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (endpoints)", "Endpoint array [{method, path, summary?, tag?, deprecated?, params?}]; each params item is {name, in: \"path\"/\"query\"/\"header\"/\"body\", type, required?, description?}"],
				["opts.width", "Width cui_size (number, \"fill\", etc.), default fill"],
				["opts.height", "Height in points: 0 fits content (default), negative fills, positive sets fixed pixels"],
				["opts.selected", "Initial selected endpoint index (-1 by default for none); state stored in C++ at `<id>:selected`"],
				["Returns", "Dictionary: {selected: current selected index or -1, try_it: endpoint index where Try it was clicked this frame or -1}"],
			],
		},
		"blame": {
			"intro": "blame draws a version attribution gutter for a code snippet, merging adjacent lines from the same commit into one block showing author, short commit hash, and age. Supports syntax highlighting (opts.lang); hovering a block shows the commit summary, and clicking a gutter block returns the commit index. The lines and line_commit arrays correspond one-to-one.",
			"code": """var lines = ["int add(int a, int b) {", "    return a + b;", "}"]
var line_commit = [0, 1, 0]
var commits = [
    {"hash": "a1b2c3d4", "author": "Lin", "summary": "initial implementation", "time": 1735000000},
    {"hash": "e5f60718", "author": "Chen", "summary": "fix overflow check", "time": 1735400000}
]
var r = cui_call("blame", ["bl1", lines, line_commit, commits, {"width": 560, "lang": "c", "now": 1735689600}])
print(r.clicked, r.hovered)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (lines)", "Source code line strings (PackedStringArray also supported)"],
				["args[2] (line_commit)", "Integer array matching the lines length with a commits index per line; missing entries default to 0"],
				["args[3] (commits)", "Commit array [{hash, author, summary, time}], where time is a Unix timestamp in seconds"],
				["opts.width / opts.height", "Width cui_size and height in points (default 360, negative fills)"],
				["opts.lang", "Syntax highlighting language such as \"c\", \"cpp\", \"python\", \"js\"; plain text if omitted"],
				["opts.now / opts.first_line", "Reference Unix time in seconds for age calculation (0 uses system clock); first line number (default 1)"],
				["Returns", "Dictionary: {clicked: commit index clicked this frame or -1, hovered: hovered commit index or -1}"],
			],
		},
		"commit_graph": {
			"intro": "commit_graph draws a version history branch graph: colored branch lanes and edges on the left, with commit messages, authors, dates, and refs labels (such as main and tags) on the right. Pass commits from newest to oldest; parent gives parent row indices in that array (up to 2 parent rows for merge nodes). Supports click, double-click/Enter activation, and Up/Down keyboard selection.",
			"code": """var commits = [
    {"hash": "111aaa", "message": "release: v1.3", "author": "Lin", "date": "1h ago", "refs": "main, tag: v1.3", "parent": [1]},
    {"hash": "222bbb", "message": "merge feature/login", "author": "Chen", "date": "3h ago", "refs": "", "parent": [3, 2]},
    {"hash": "333ccc", "message": "main work", "author": "Lin", "date": "4h ago", "parent": [4]},
    {"hash": "444ddd", "message": "feat: oauth login", "author": "Wang", "date": "5h ago", "parent": [4]},
    {"hash": "555eee", "message": "chore: init repo", "author": "Lin", "date": "2d ago", "parent": []}
]
var r = cui_call("commit_graph", ["cg1", commits, {"width": 560, "height": 230}])
print(r.clicked, r.activated, r.selected)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (commits)", "Commit array [{hash, message, author?, date?, refs?, parent?: [p0, p1]}]; parent holds parent row indices, omitted or -1 for none"],
				["opts.width / opts.height", "Width cui_size and height in points (default 320, negative fills)"],
				["opts.selected", "Initial selected row index (default -1), persisted by the wrapper at `<id>:selected`"],
				["Returns", "Dictionary: {clicked: clicked row or -1, activated: double-clicked/Enter row or -1, hovered: hovered row or -1, selected: current selected row}"]
			],
		},
		"event_track": {
			"intro": "event_track draws a set of time-point dots on a timeline, suitable for marking events, deployments, and incidents. Users can click empty space to add a point (controlled by no_add), drag points to move them, and double-click or press Delete to remove points (controlled by no_remove). The time array is persisted across frames in C++ by the wrapper keyed by id; the returned times and count reflect the latest state.",
			"code": """var r = cui_call("event_track", ["et1", [8, 15, 23, 41, 67, 88], 64, 0, 120, {"width": 560, "step": 1, "format": "%.0f"}])
if r.changed:
    print("times=", r.times, "added=", r.added, "removed=", r.removed)""",
			"opts": [
				["args[0] (id)", "Unique component id string; the time buffer is stored internally in C++ and shared across frames for the same id"],
				["args[1] (times)", "Initial time value array (read only on first creation unless opts.reset=true)"],
				["args[2] (capacity)", "Maximum number of time points (default 64, at least the initial count)"],
				["args[3] / args[4] (min, max)", "Track value range min and max"],
				["opts.width / opts.step", "Width cui_size and snap step (0 disables snapping, default 0)"],
				["opts.units / opts.format / opts.label_step", "Tick units \"number\" or \"hours\" (0/1), label format (default \"%.0f\") and label spacing (0 for auto)"],
				["opts.no_add / no_remove / no_axis", "Disable adding points, disable removing points, and hide the bottom axis"],
				["opts.selected / opts.reset", "Initial selected point index (state key `<id>:selected`); reset=true rebuilds the buffer from args[1]"],
				["Returns", "Dictionary: {changed, added, removed, selected, dragging, count, times: array of all current time values}"],
			],
		},
		"feature_flags": {
			"intro": "feature_flags manages a set of feature toggles across multiple deployment environments (such as dev, staging, and prod) in a table. Each environment gets a column of switches; once enabled, the rollout percentage can be adjusted in a popup panel. The top input filters by key or description. Toggle and rollout data are persisted by the wrapper and updated in place.",
			"code": """var flags = [
    {"key": "new_checkout", "description": "New checkout flow", "on": [true, true, false], "rollout": [100, 50, 0]},
    {"key": "dark_mode_v2", "description": "New dark theme", "on": true, "rollout": 25},
    {"key": "ai_autofill", "description": "AI form autofill", "on": [false, true, true], "rollout": [0, 100, 100]}
]
var r = cui_call("feature_flags", ["ff1", flags, ["Dev", "Staging", "Prod"], {"width": 560}])
print(r.flag, r.env, r.states)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (flags)", "Flag array [{key, description, on: bool or bool array, rollout: int or int array (0..100)}]; changes are persisted on the C++ side"],
				["args[2] (envs)", "Environment name strings ordered to match on/rollout indices, up to 8"],
				["opts.width / opts.height", "Width cui_size and height in points (0 fits content automatically)"],
				["opts.reset", "When true, resets all toggle and rollout states from args[1]"],
				["Returns", "Dictionary: {flag: changed flag index this frame or -1, env: changed environment column or -1, states: snapshot array of current {key, on, rollout} for all flags}"],
			],
		},
		"format_bar": {
			"intro": "format_bar is a floating style toolbar for rich-text selection formatting (pill-shaped floating bar with inline layout), containing a text color grid, bold, underline, link, a text style menu (Header/Title/Subtitle/Normal or custom styles), font size readout, alignment and list popups, delete confirmation, and a more menu button. The format struct is held persistently by the wrapper and modified in place; flags reports actions triggered in the current frame as a bitmask.",
			"code": """var r = cui_call("format_bar", ["fmt1", {"style": 3, "size": 16, "footer_keys": ""}])
if r.changed:
    print("New format: ", r.format)
if r.link_clicked:
    print("Link button clicked")""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (opts)", "Options Dictionary (no separate format argument; format state is persisted internally)"],
				["opts.format / style / size / bold", "Initial format on creation ({color, bold, underline, link, style, size, align, list}) or top-level style/size/bold shortcuts; default style=0, size=44"],
				["opts.styles", "Custom style array [{name, size, preview_size?, font?}]; omit to use the 4 built-in styles"],
				["opts.colors", "Color tone array (such as [\"neutral\", \"rose\", \"danger\", \"accent\"]); omit to use the 8 built-in colors"],
				["opts.footer / footer_keys / delete_question", "Footer text at the bottom of the style menu, right-aligned shortcut hint (\"\" hides it), and delete confirmation question"],
				["opts.no_delete / opts.no_more / opts.reset_format", "Hide delete button and hide \"...\" button; reset_format=true rebuilds format state from initial opts"],
				["Returns", "Dictionary: {flags: int bitmask (CUI_FORMAT_CHANGED=1, LINK=2, DELETE=4, MORE=8), changed, link_clicked, delete_confirmed, more_clicked, format: {color, bold, underline, link, style, size, align, list}}"],
			],
		},
		"graph_view": {
			"intro": "graph_view draws an automatically layered dependency graph (such as module dependencies or a task DAG). Nodes have a title, optional detail subtitle, and theme tone; edges support arrows, midpoint labels, solid/dashed/dotted styles, and width multipliers. Layout flows left to right by default, or top to bottom with top_down=true; supports panning by dragging, zooming, click, and double-click selection.",
			"code": """var nodes = [
    {"label": "API Gateway", "detail": "entry", "tone": "accent"},
    {"label": "Auth Service", "detail": "go", "tone": "info"},
    {"label": "Billing Service", "detail": "rust", "tone": "warning"},
    {"label": "Postgres", "detail": "db", "tone": "success"}
]
var edges = [
    {"from": 0, "to": 1, "label": "auth"},
    {"from": 0, "to": 2, "label": "pay", "style": "dashed"},
    {"from": 1, "to": 3, "tone": "neutral"},
    {"from": 2, "to": 3, "style": "dotted", "weight": 2}
]
var r = cui_call("graph_view", ["gv1", nodes, edges, {"width": 560, "height": 280}])
print(r.clicked, r.selected)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (nodes)", "Node array [{label, detail?, tone?}]; tone accepts a theme tone name or an integer 0..8"],
				["args[2] (edges)", "Edge array [{from, to, weight?, label?, style?, tone?}]; weight is the stroke width multiplier (0 treated as 1) and style is \"solid\"/\"dashed\"/\"dotted\""],
				["opts.width / opts.height", "Width cui_size and height in points (default 360)"],
				["opts.top_down", "When true, layers stack top to bottom; default false lays out left to right"],
				["opts.selected / opts.plain", "Initial selected node index (persistent key `<id>:selected`); plain=true removes the outer background and border"],
				["Returns", "Dictionary: {clicked: clicked node or -1, activated: double-clicked/Enter node or -1, hovered: hovered node or -1, selected: current selected node}"]
			],
		},
		"keymap": {
			"intro": "keymap draws an interactive keyboard displaying shortcut bindings on their keycaps, with modifier toggle buttons (Shift/Ctrl/Alt/Super) and a category legend at the top. Clicking a modifier button or pressing a physical modifier key toggles the displayed modifier combination; duplicate combinations in bindings are counted in conflicts. Returned clicked is a key enum value (CUI_KEY_*).",
			"code": """var bindings = [
    {"key": "s", "mods": "ctrl", "action": "Save File", "category": 0},
    {"key": "k", "mods": "ctrl+shift", "action": "Open Command Palette", "category": 1},
    {"key": "p", "mods": "ctrl", "action": "Quick Open File", "category": 1},
    {"key": "b", "mods": "ctrl", "action": "Toggle Sidebar", "category": 2}
]
var r = cui_call("keymap", ["km1", bindings, {"width": 560, "categories": ["File", "Edit", "View"], "mods": "ctrl"}])
print("clicked key=", r.clicked, "conflicts=", r.conflicts)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (bindings)", "Binding array [{combo?: {mods, key}, key, mods, action, category?}]: key accepts a CUI_KEY_* integer or a name such as \"s\"/\"f5\"/\"enter\"/\"tab\"/\"space\"; mods accepts a bitmask integer (Shift=1, Ctrl=2, Alt=4, Super=8) or a \"ctrl+shift\" string/array"],
				["opts.width", "Overall keyboard width cui_size, default fill"],
				["opts.categories", "Category name strings matching binding.category indices"],
				["opts.mods", "Initial modifier bitmask or string (such as \"ctrl\", \"ctrl+shift\"); subsequent toggle state persisted at `<id>:mods`"],
				["opts.no_function_row", "When true, hides the top F1-F12 function key row"],
				["Returns", "Dictionary: {clicked: clicked key CUI_KEY_* integer this frame (0 CUI_KEY_NONE if none), conflicts: number of duplicate binding combinations}"],
			],
		},
		"pipeline": {
			"intro": "pipeline shows execution status for CI/CD stages and their jobs: passed, failed, running, skipped, canceled, and pending, along with job and total durations. Stage columns are arranged horizontally and automatically switch to vertical on narrow panels. Clicking a job card updates selected and returns its index in clicked; failed jobs with allow_failure=true do not fail the stage.",
			"code": """var stages = ["Build", "Test", "Deploy"]
var jobs = [
    {"name": "compile-linux", "stage": 0, "status": "passed", "duration": 42.5},
    {"name": "compile-win", "stage": 0, "status": "passed", "duration": 55.1},
    {"name": "unit-test", "stage": 1, "status": "failed", "duration": 18.3},
    {"name": "lint", "stage": 1, "status": "skipped", "duration": 0, "allow_failure": true},
    {"name": "deploy-prod", "stage": 2, "status": "pending", "duration": -1}
]
var r = cui_call("pipeline", ["pl1", stages, jobs, {"width": 560}])
print(r.clicked, r.selected)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (stages)", "Stage name strings (PackedStringArray also supported)"],
				["args[2] (jobs)", "Job array [{name, stage: stage index, status, duration, allow_failure?}]; status is \"pending\"/\"running\"/\"passed\"/\"failed\"/\"skipped\"/\"canceled\" or 0..5, duration in seconds (negative means not run)"],
				["opts.width", "Overall width cui_size (default fill)"],
				["opts.selected", "Initial selected job index (default -1), persisted at `<id>:selected` and updated on click"],
				["Returns", "Dictionary: {clicked: job index selected via click/Enter/Space this frame or -1, hovered: hovered job index or -1, selected: current selected job index}"],
			],
		},
		"problems": {
			"intro": "problems is a code-editor-style diagnostics panel that groups compiler errors and warnings by file into indented tree rows, showing severity icons, messages, line/column numbers, and rule source codes. The top toolbar toggles Error/Warning/Info/Hint filters and searches messages by text. Supports virtualized scrolling, keyboard selection, and Enter/double-click activation.",
			"code": """var diags = [
    {"severity": "error", "message": "use of undeclared identifier 'foo'", "file": "src/main.cpp", "line": 42, "column": 11, "source": "clang", "code": "undeclared_var_use"},
    {"severity": "warning", "message": "unused variable 'count'", "file": "src/main.cpp", "line": 18, "column": 9, "source": "gcc", "code": "-Wunused-variable"},
    {"severity": "info", "message": "Consider extracting magic numbers into constants", "file": "src/math.cpp", "line": 7, "column": 3, "source": "clang-tidy"},
    {"severity": "hint", "message": "Consider using nullptr instead of 0", "file": "", "line": 0}
]
var r = cui_call("problems", ["pb1", diags, {"width": 560, "height": 240}])
print(r.selected, r.activated, r.shown)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (diags)", "Diagnostic array [{severity: \"error\"/\"warning\"/\"info\"/\"hint\" or 0..3, message, file?, line?, column?, source?, code?}]; an empty file groups under \"No file\", line/column are 1-based (0 hides them)"],
				["opts.width / opts.height", "Width cui_size and height in points (default 300, negative fills)"],
				["opts.no_toolbar", "When true, hides the severity toggles and filter input at the top"],
				["Returns", "Dictionary: {selected: current selected diagnostic index or -1, activated: index opened this frame (Enter/double-click) or -1, shown: number of diagnostics visible after filtering}"],
			],
		},
		"query_builder": {
			"intro": "query_builder provides a visual condition rule editor: a root condition group (all/and or any/or) with nested subgroups and field rules (field dropdown, operator dropdown, value input/select). This wrapper persists the node array across frames and returns the latest nodes (which can be passed directly to the pure functions query_text and query_match) plus query_op_name for operator names.",
			"code": """var fields = [
    {"name": "Status", "type": "choice", "choices": ["open", "closed", "merged"]},
    {"name": "Title", "type": "text"},
    {"name": "Comments", "type": "number"},
    {"name": "Archived", "type": "bool"}
]
var init_nodes = [
    {"depth": 0, "group": true, "any": false},
    {"depth": 1, "group": false, "field": 0, "op": 0, "value": "open"},
    {"depth": 1, "group": false, "field": 1, "op": 2, "value": "login"}
]
var qr = cui_call("query_builder", ["qb1", fields, init_nodes, {"width": 560, "max_depth": 3}])
var text = cui_call("query_text", [fields, qr.nodes])
var hit = cui_call("query_match", [fields, qr.nodes, ["open", "Fix login failure", "3", "false"]])
print(text, hit, cui_call("query_op_name", ["text", 2]))""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (fields)", "Field definitions [{name, type: \"text\"/\"number\"/\"choice\"/\"bool\" or 0..3, choices?: string array}]"],
				["args[2] (nodes)", "Initial condition node array [{depth, group: bool, any: bool, field, op, value}], applied only on first creation or when opts.reset=true"],
				["opts.width / opts.max_depth / opts.read_only", "Width cui_size, maximum group nesting depth (default 3), and read-only toggle"],
				["opts.capacity / opts.reset", "Maximum node array capacity (default max(64, initial_count*2)); reset=true rebuilds from args[2]"],
				["query_builder returns", "{changed: bool, count: int, nodes: latest node array (can be passed directly to query_text / query_match)}"],
				["query_text(fields, nodes, cap?) -> String", "Formats the condition tree into a readable text expression"],
				["query_match(fields, nodes, values) -> bool", "Given text values for each field of a record (ordered like fields, such as \"1\", \"true\", \"open\"), evaluates whether the record matches the conditions"],
				["query_op_name(type, op) -> String/null", "Returns the English operator name for field type (\"text\"/\"number\"/\"choice\"/\"bool\") at index op (text 0..5: is/is not/contains/does not contain/starts with/ends with; number 0..5: =/!=/>/>=/</<=; choice: is/is not; bool: is true/is false); returns null when out of range"],
			],
		},
		"regex_tester": {
			"intro": "regex_tester provides a regular expression testing interface: a regex input box at the top with icase/multiline/dotall flag toggles, and live highlighting of all matches in the test text below with a match detail list and capture group filtering. Both edit buffers and flags are persisted in C++ by id; the pure regex_search function is also exposed for single-match lookup in logic code.",
			"code": """var r = cui_call("regex_tester", ["rx1", "\\\\b(error|warn)\\\\b", "info: ok\\nerror: db down\\nwarn: retry\\nERROR: timeout", {"width": 560, "height": 140}])
var m = cui_call("regex_search", ["(?<code>[0-9]{3})", 0, "status=404", -1, 0])
print(r.valid, r.matches, m.found, m.start, m.end)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] / args[2] (pattern, text)", "Initial regex string and initial test text (written to buffers only on first creation; user edits in the UI afterwards)"],
				["opts.width / opts.height", "Width cui_size and test text area height (default 180)"],
				["opts.flags", "Initial regex flags: integer bitmask (icase=1, multiline=2, dotall=4) or string/array such as \"icase multiline\"; subsequent toggles persisted at `<id>:flags`"],
				["opts.pattern_cap / opts.text_cap", "Byte capacities of the two edit buffers (default 1024 and 16384, tstate keys `<id>:pattern` and `<id>:text`)"],
				["regex_tester returns", "{valid: bool, matches: int, error: String (empty when valid), pattern, text, flags} reflecting current buffer contents"],
				["regex_search(pattern, flags, text, len=-1, from=0)", "Pure function: returns {result: 1 match/0 no match/-1 invalid pattern/-2 timeout, found, start, end (byte offsets), groups: capture group count, group_starts, group_ends (10-element arrays, 0-based byte offsets, -1 for non-participating groups), group_names (10-element named group name array), error}; len<0 uses the full string length"],
			],
		},
	}

func _docs_part2() -> Dictionary:
	return {
		"request_bar": {
			"intro": "request_bar is an API client-style request row: HTTP method dropdown on the left (GET/POST/PUT/PATCH/DELETE/HEAD/OPTIONS), URL input in the middle (Enter sends directly), and Send button on the right. When opts.loading=true, the button becomes Cancel and Enter does not send. Method selection and URL text are persisted by the wrapper per id and returned with the results.",
			"code": """var r = cui_call("request_bar", ["req1", "get", "https://api.example.com/v1/users?page=1", {"width": 560, "placeholder": "https://..."}])
if r.send:
    print("Sending request: ", r.method, r.url)
if r.cancel:
    print("Request canceled")""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (method)", "Initial request method: integer 0..6 (GET=0, POST=1, PUT=2, PATCH=3, DELETE=4, HEAD=5, OPTIONS=6) or name such as \"get\"/\"post\"; persistent state key `<id>:method`"],
				["args[2] (url)", "Initial URL string (written to buffer only once; persistent tstate key `<id>:url`, readable via view.get_ui_state(`<id>:url`))"],
				["opts.width / opts.loading / opts.placeholder", "Width cui_size, whether a request is in flight (button becomes Cancel), and input placeholder text"],
				["opts.cap / opts.url", "URL buffer byte capacity (default 2048) or initial URL supplied via opts (used when args[2] is omitted)"],
				["Returns", "Dictionary: {send: Send clicked or Enter pressed this frame, cancel: Cancel clicked this frame, changed: method or URL modified this frame, method: current method integer, url: current URL string}"],
			],
		},
		"response_status": {
			"intro": "response_status compactly displays three pieces of HTTP response information on one line: a status badge colored by status code with a small dot (including the standard English reason phrase such as 404 Not Found), request latency (ms under 1 second, otherwise s), and formatted response body size (such as 12.4 KB). Pairs well with request_bar to form a mini API debugger.",
			"code": """cui_call("response_status", [200, 0.042, 15360])
cui_call("response_status", [404, 0.118, 312])
cui_call("response_status", [503, -1, -1])""",
			"opts": [
				["args[0] (status)", "HTTP status code integer: 2xx green, 3xx blue, 4xx amber, 5xx red; <=0 shows a neutral \"No response\" badge"],
				["args[1] (seconds)", "Duration in seconds (e.g. 0.042 displays \"42 ms\"); negative hides duration"],
				["args[2] (bytes)", "Response size in bytes (automatically formatted as KB/MB); negative hides size"],
				["Returns", "bool: returns true on successful draw (false when called outside a build frame)"],
			],
		},
		"response_actions": {
			"intro": "response_actions is an action button row below an AI response or long text: copy (copies opts.copy_text and returns the copy flag), regenerate, thumbs up, thumbs down, and share. Up and down votes toggle exclusively; state is persisted by the wrapper per id via the vote pointer (-1 down / 0 none / 1 up). Copy, regenerate, and share buttons can be hidden individually via options.",
			"code": """var r = cui_call("response_actions", ["ra1", {"copy_text": "This is the response text to copy"}])
if r.copy:
    print("Copy clicked")
if r.vote != 0:
    print("Current vote: ", r.vote)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (opts)", "Options Dictionary"],
				["opts.copy_text", "Text copied when the copy button is clicked; omit or pass null to hide the copy button"],
				["opts.vote", "Initial vote value (1 up / -1 down / 0 none, default 0), persisted at `<id>:vote`"],
				["opts.no_regenerate / opts.no_share", "When true, hides the Regenerate or Share icon button respectively"],
				["Returns", "Dictionary: {flags: bitmask (CUI_RESPONSE_COPY=1, REGENERATE=2, UP=4, DOWN=8, SHARE=16), copy, regenerate, up, down, share: whether each action triggered this frame, vote: updated vote value -1/0/1}"],
			],
		},
		"schedule_picker": {
			"intro": "schedule_picker is a visual Cron expression editor: Minutes/Hourly/Daily/Weekly/Monthly/Custom mode tabs at the top, mode-specific minute step, hour, weekday checkboxes, or custom expression input below, and a list of upcoming trigger times (local time or UTC) at the bottom. The cron string buffer is persisted by the wrapper per id.",
			"code": """var r = cui_call("schedule_picker", ["sp1", "0 9 * * MON-FRI", {"width": 560, "next_count": 3}])
if r.changed:
    print("Cron changed to: ", r.cron, "valid=", r.valid)
print("Next run Unix time: ", r.next)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (cron)", "Initial 5-field Cron expression (minute hour day month weekday), written to persistent tstate buffer `<id>:cron`; can also be read from opts.cron when args[1] is omitted"],
				["opts.width", "Width cui_size, default fill"],
				["opts.now", "Starting Unix timestamp in seconds for computing the next run (0 uses current system time, default 0)"],
				["opts.utc", "When true, shows next run times in UTC; default false (local time zone)"],
				["opts.next_count / opts.cap", "Number of upcoming triggers to list (default 3, 0 hides the list) and cron buffer capacity (default 256, minimum 64)"],
				["Returns", "Dictionary: {changed: whether cron changed this frame, valid: whether the current expression is valid, next: next run Unix timestamp in seconds (0 if none), cron: current expression string in the buffer}"],
			],
		},
		"stack_trace": {
			"intro": "stack_trace displays a list of exception or crash stack frames with title and message in error color at the top. Application frames (external=false) expand to show nearby source context (with line numbers and opts.lang syntax highlighting); consecutive library/runtime frames (external=true) collapse into a clickable \"N library frames\" row. Narrow panels simplify file paths automatically.",
			"code": """var frames = [
    {"function": "handleRequest", "file": "src/server.cpp", "line": 128, "column": 9, "external": false, "source": ["void handleRequest(Req *r) {", "    auto user = loadUser(r->id);", "    user->notify();", "}"], "source_first": 126},
    {"function": "dispatch", "file": "src/router.cpp", "line": 64, "column": 5, "external": false},
    {"function": "std::thread::_State::_M_run", "file": "thread.cc", "line": 101, "external": true},
    {"function": "start_thread", "file": "pthread_create.c", "line": 442, "external": true}
]
var r = cui_call("stack_trace", ["stk1", frames, {"width": 560, "title": "NullPointerException", "message": "user is nullptr", "lang": "cpp"}])
print(r.clicked)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (frames)", "Stack frame array [{function?, file?, line?, column?, external?, source?: source line strings, source_first?: line number of source[0]}]; empty function shows <anonymous>, line/column of 0 are hidden"],
				["opts.width", "Overall width cui_size (default fill)"],
				["opts.title / opts.message", "Top error title (medium-weight red text) and error message description"],
				["opts.lang", "Syntax highlighting language for source snippets (such as \"cpp\", \"python\", \"js\")"],
				["Returns", "Dictionary: {clicked: clicked stack frame index this frame (0..count-1), or -1 if none}"],
			],
		},
		"test_explorer": {
			"intro": "test_explorer is an IDE-style test panel listing test suites (depth=0) and child tests (depth=1, etc.) in a tree. Suite rows automatically aggregate their test status counts; duration, failure reason tooltip icon, and an inline run button appear on the right. The top bar has a Run all button, Passed/Failed/Skipped status filter toggles, and a name search box.",
			"code": """var items = [
    {"name": "AuthSuite", "depth": 0},
    {"name": "test_login_success", "depth": 1, "status": "passed", "duration": 0.012},
    {"name": "test_invalid_token", "depth": 1, "status": "failed", "duration": 0.034, "message": "Expected 401, got 500"},
    {"name": "test_sso_redirect", "depth": 1, "status": "skipped", "duration": -1},
    {"name": "MathSuite", "depth": 0},
    {"name": "test_add", "depth": 1, "status": "passed", "duration": 0.002},
    {"name": "test_div_zero", "depth": 1, "status": "running", "duration": -1}
]
var r = cui_call("test_explorer", ["te1", items, {"width": 560, "height": 280}])
print("run=", r.run, "run_all=", r.run_all, "pass/fail=", r.passed, r.failed)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (items)", "Item array [{name, depth, status, duration?, message?}]: depth 0 is a top-level suite whose own status is ignored when it has child tests; status is \"pending\"/\"running\"/\"passed\"/\"failed\"/\"skipped\"/\"canceled\" or 0..5"],
				["opts.width / opts.height", "Width cui_size and height in points (default 320, negative fills)"],
				["Returns", "Dictionary: {selected: selected item index or -1, activated: item index activated this frame (Enter/double-click) or -1, run: item index whose run button was pressed this frame or -1, run_all: whether Run all was clicked, passed, failed, skipped, total: counts for non-suite tests}"],
			],
		},
		"trace_view": {
			"intro": "trace_view is a multi-lane performance timeline in the style of Chrome Tracing / Perfetto: track names on the left (click to collapse a track to its top row), time ruler above, vertical marker lines, cross-lane dependency curves (links), with drag panning, scroll zooming, marquee measurement (Shift+drag), and span selection. spans must be sorted by (track, depth, start); use the pure trace_sort function first (link from/to indices refer to the sorted order).",
			"code": """var raw = [
    {"name": "http", "start": 0.005, "end": 0.09, "track": 0, "depth": 0},
    {"name": "db_query", "start": 0.02, "end": 0.05, "track": 1, "depth": 0},
    {"name": "render", "start": 0.01, "end": 0.04, "track": 0, "depth": 1}
]
var spans = cui_call("trace_sort", [raw])
var r = cui_call("trace_view", ["tv1", [{"name": "Main Thread"}, {"name": "Database"}], spans, {"width": 560, "height": 220, "markers": [{"name": "GC", "time": 0.06, "tone": "warning"}], "links": [{"from": 0, "to": 2, "tone": "info"}]}])
var rc = cui_call("trace_span_rect", ["tv1", spans[r.selected if r.selected >= 0 else 0]])
print(r.selected, r.hover_time, rc)""",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (tracks)", "Track array [{name, collapsed?}]; collapsed state toggled by clicking is persisted by the wrapper per id"],
				["args[2] (spans)", "span array [{name, start, end, track, depth?, color_key?}]; must be sorted by track/depth/start (use trace_sort or opts.sort_spans=true)"],
				["opts.width / height / row_height", "Width cui_size, overall height (default 320), and row height (default 20)"],
				["opts.markers / opts.links", "markers: [{name, time, tone?}]; links: [{from, to, tone?, width?, dashed?}] (from/to are indices into the passed spans)"],
				["opts.colors / clock_epoch / utc / gutter_width", "Custom span color array; when clock_epoch is non-zero, the ruler shows Unix clock time combined with utc; left track column width (0 auto-selects 150/96)"],
				["opts.selected / view / sort_spans / reset_tracks / reset_view", "Initial selected span index (persisted at `<id>:selected`), initial viewport `{start, end, scroll, mark_start, mark_end}`, whether to sort before calling, and flags to reset persisted state"],
				["Returns", "Dictionary: {selection_changed, view_changed, hovered, hovered_link, hovered_track, has_hover_time, hover_time, selected, trace_id: view cui_id, view: current viewport Dictionary}"],
				["trace_sort(spans) -> Array", "Pure function: returns an array of span Dictionaries sorted by (track, depth, start, -end)"],
				["trace_span_rect(trace, span) -> Dictionary", "Returns the drawn rectangle {x, y, w, h} of a span in the latest layout (all zeros if invisible/collapsed); trace accepts the trace_view id string or returned trace_id integer; when called with only the span argument, uses the most recent component id"],
			],
		},
		"cron_tools": {
			"intro": "cron_describe and cron_next are pure computation helpers for Cron expressions: the former translates a 5-field expression (supporting *, lists, ranges, steps, and JAN-DEC/SUN-SAT names) into a concise English description (such as \"Every weekday at 09:30\", returning an empty string when invalid), and the latter computes the next matching time after a given moment. Neither draws UI, so both can be called anytime in business logic.",
			"code": """var desc = cui_call("cron_describe", ["*/15 9-17 * * MON-FRI"])
var r = cui_call("cron_next", ["0 9 * * MON-FRI", 1735660800, 480])
# r.next is the Unix timestamp of the next weekday at 09:30 (UTC+8, i.e. utc_offset=480)
print(desc, r.ok, r.next)""",
			"opts": [
				["cron_describe(cron) -> String", "Takes a Cron string (requires an existing CuiView context); returns a natural-language English description, or an empty string \"\""],
				["cron_next(cron, after, utc_offset) -> Dictionary", "after is the starting Unix timestamp in seconds (defaults to current system time when omitted); utc_offset is minutes east of UTC (e.g. 480 for UTC+8, default 0)"],
				["cron_next returns", "{ok: whether a next run time was found within the next five years (also false for invalid expressions or no trigger), next: next run Unix timestamp in seconds}"],
			],
		},
		"url_tools": {
			"intro": "url_params and url_set_params synchronize HTTP request URLs and key-value parameter tables in both directions (especially convenient with request_bar): url_params extracts the query string between ? and # and percent-decodes it (converting + to space), while url_set_params re-encodes pairs with enabled=true and non-empty keys back into the URL, preserving the original path and # fragment.",
			"code": """var p = cui_call("url_params", ["https://api.example.com/search?q=hello+world&page=2#top", 64])
# p.pairs == [{key: "q", value: "hello world", enabled: true, ...}, ...]
var s = cui_call("url_set_params", ["https://api.example.com/search#top", [
    {"key": "q", "value": "hello world", "enabled": true},
    {"key": "debug", "value": "1", "enabled": false}
], 2048])
print(s.ok, s.url)""",
			"opts": [
				["url_params(url, cap?) -> Dictionary", "url is the full URL string; cap is the maximum number of pairs to parse (default 64, can also pass {\"cap\": 64})"],
				["url_params returns", "{count: number of pairs actually written, pairs: array of {key, value, enabled: true, secret: false}}"],
				["url_set_params(url, pairs, cap?) -> Dictionary", "url is the original URL (base and fragment preserved); pairs is [{key, value, enabled?}] (enabled defaults to true; only entries with enabled=true and non-empty key are written); cap is output buffer size in bytes (default 2048)"],
				["url_set_params returns", "{ok: whether all encoding succeeded (false when buffer is too small), url: generated new URL string}"],
			],
		},
	}

var _dev_cron_idx = 0
var _dev_url_extra = false
var _dev_resp_idx = 0

func preview(page_id: String, view) -> void:
	match page_id:
		"api_explorer":
			var eps = [
				{"method": "GET", "path": "/users/{id}", "summary": "Fetch a user profile and permissions", "tag": "Users", "params": [
					{"name": "id", "in": "path", "type": "string", "required": true, "description": "Unique user identifier"},
					{"name": "expand", "in": "query", "type": "string", "required": false, "description": "Related fields to include"}
				]},
				{"method": "POST", "path": "/users", "summary": "Create a new user and send an invitation email", "tag": "Users", "params": [
					{"name": "email", "in": "body", "type": "string", "required": true, "description": "Login email"},
					{"name": "X-Request-Id", "in": "header", "type": "string", "required": false}
				]},
				{"method": "PUT", "path": "/orders/{id}", "summary": "Update order status", "tag": "Orders", "params": [
					{"name": "id", "in": "path", "type": "string", "required": true},
					{"name": "status", "in": "body", "type": "string", "required": true}
				]},
				{"method": "GET", "path": "/v1/legacy/list", "summary": "Legacy paginated list endpoint", "tag": "Legacy", "deprecated": true}
			]
			var r = view.cui_call("api_explorer", ["demo_dev_api_main", eps, {"width": 560, "height": 300}])
			view.gap(8)
			view.secondary("Selected endpoint index: %s (expand an endpoint to view parameters and the Try it button)" % str(r.get("selected", -1)))

		"blame":
			var lines = [
				"static int retry_count = 3;",
				"static int timeout_ms = 500;",
				"",
				"int fetch_data(const char *url) {",
				"    int rc = http_get(url, timeout_ms);",
				"    if (rc != 0) return rc;",
				"    return parse_payload(url);",
				"}"
			]
			var line_commit = [0, 0, 1, 2, 3, 1, 2, 2]
			var commits = [
				{"hash": "9f8e7d6c5b", "author": "Lin Xiao", "summary": "chore: tune default timeout", "time": 1735100000},
				{"hash": "4a3b2c1d0e", "author": "Chen Mo", "summary": "refactor: extract retry constant", "time": 1735300000},
				{"hash": "7c6d5e4f3a", "author": "Wang Yuan", "summary": "feat: add fetch_data entry", "time": 1735500000}
			]
			var r = view.cui_call("blame", ["demo_dev_blame_main", lines, line_commit, commits, {"width": 560, "height": 250, "lang": "c", "now": 1735689600}])
			view.gap(6)
			view.secondary("Click a color block on the left to locate its commit: clicked=%s, hovered commit=%s" % [str(r.get("clicked", -1)), str(r.get("hovered", -1))])

		"commit_graph":
			var commits = [
				{"hash": "a91f003", "message": "chore(release): bump v2.4.0", "author": "Lin Xiao", "date": "2 hours ago", "refs": "main, tag: v2.4.0", "parent": [1]},
				{"hash": "b72c881", "message": "Merge branch 'feat/metrics'", "author": "Chen", "date": "5 hours ago", "refs": "", "parent": [2, 3]},
				{"hash": "c30d412", "message": "fix: cache invalidation race", "author": "Lin Xiao", "date": "8 hours ago", "refs": "", "parent": [4]},
				{"hash": "d55e990", "message": "feat: add metrics exporter", "author": "Wang", "date": "1 day ago", "refs": "feat/metrics", "parent": [4]},
				{"hash": "e11b334", "message": "init: project scaffold", "author": "Lin Xiao", "date": "3 days ago", "refs": "", "parent": []}
			]
			var r = view.cui_call("commit_graph", ["demo_dev_cg_main", commits, {"width": 560, "height": 250}])
			view.gap(6)
			view.secondary("Click or double-click a row: clicked=%s activated=%s selected=%s" % [str(r.get("clicked", -1)), str(r.get("activated", -1)), str(r.get("selected", -1))])

		"event_track":
			var r = view.cui_call("event_track", ["demo_dev_ev_main", [6.0, 14.0, 27.5, 39.0, 52.0, 83.0], 64, 0.0, 100.0, {"width": 560, "step": 0.5, "format": "%.1f"}])
			view.gap(10)
			view.code("count=%d  times=%s" % [int(r.get("count", 0)), str(r.get("times", []))])
			view.secondary("Click empty space on the track to add a time point, drag dots to move them (snapping to step=0.5), double-click or select and press Delete to remove.")

		"feature_flags":
			var flags = [
				{"key": "checkout_redesign", "description": "New checkout interaction flow", "on": [true, true, false], "rollout": [100, 50, 0]},
				{"key": "ai_summary_card", "description": "AI summary card entry", "on": [true, true, true], "rollout": 20},
				{"key": "legacy_report_api", "description": "Legacy report API compatibility toggle", "on": [false, false, false], "rollout": 0},
				{"key": "realtime_collab", "description": "Real-time multiplayer cursors", "on": [true, false, false], "rollout": [100, 10, 0]}
			]
			var r = view.cui_call("feature_flags", ["demo_dev_ff_main", flags, ["Dev", "Staging", "Prod"], {"width": 560}])
			view.gap(6)
			view.secondary("Toggle switches take effect immediately; click a rollout percentage to adjust it in a popup. Changed this frame: flag=%s env=%s" % [str(r.get("flag", -1)), str(r.get("env", -1))])

		"format_bar":
			view.box_begin({"width": 560, "pad": 16, "bg": "surface_muted", "radius": 12, "gap": 12})
			var r = view.cui_call("format_bar", ["demo_dev_fmt_main", {"style": 3, "size": 16, "bold": false, "footer_keys": ""}])
			var f = r.get("format", {})
			view.label("Live preview of selected text: CUI Format Bar sample text")
			view.secondary("bold=%s underline=%s style=%s size=%s align=%s list=%s" % [str(f.get("bold", false)), str(f.get("underline", false)), str(f.get("style", 0)), str(f.get("size", 16)), str(f.get("align", 0)), str(f.get("list", 0))])
			view.box_end()

		"graph_view":
			var nodes = [
				{"label": "Web Client", "detail": "React", "tone": "accent"},
				{"label": "API Gateway", "detail": "Kong", "tone": "info"},
				{"label": "Auth", "detail": "Go service", "tone": "success"},
				{"label": "Orders", "detail": "Rust service", "tone": "warning"},
				{"label": "PostgreSQL", "detail": "Primary DB", "tone": "violet"},
				{"label": "Redis", "detail": "Cache", "tone": "rose"}
			]
			var edges = [
				{"from": 0, "to": 1, "label": "HTTPS"},
				{"from": 1, "to": 2, "label": "verify"},
				{"from": 1, "to": 3, "label": "REST", "weight": 1.5},
				{"from": 2, "to": 4, "style": "dashed"},
				{"from": 3, "to": 4},
				{"from": 3, "to": 5, "style": "dotted", "label": "cache"}
			]
			var r = view.cui_call("graph_view", ["demo_dev_gv_main", nodes, edges, {"width": 560, "height": 290}])
			view.gap(6)
			view.secondary("Supports drag panning, scroll zooming, and click selection: clicked=%s activated=%s selected=%s" % [str(r.get("clicked", -1)), str(r.get("activated", -1)), str(r.get("selected", -1))])

		"keymap":
			var bindings = [
				{"key": "s", "mods": "ctrl", "action": "Save", "category": 0},
				{"key": "s", "mods": "ctrl+shift", "action": "Save All", "category": 0},
				{"key": "p", "mods": "ctrl", "action": "Quick Open", "category": 0},
				{"key": "z", "mods": "ctrl", "action": "Undo", "category": 1},
				{"key": "z", "mods": "ctrl+shift", "action": "Redo", "category": 1},
				{"key": "f", "mods": "ctrl", "action": "Find", "category": 1},
				{"key": "b", "mods": "ctrl", "action": "Sidebar", "category": 2},
				{"key": "f5", "mods": 0, "action": "Run and Debug", "category": 2}
			]
			var r = view.cui_call("keymap", ["demo_dev_km_main", bindings, {"width": 560, "categories": ["File", "Edit", "Run"], "mods": "ctrl"}])
			view.gap(6)
			view.secondary("Click top modifier keys to toggle combinations, or click a keycap to inspect its action: clicked key=%s, conflicts=%s" % [str(r.get("clicked", 0)), str(r.get("conflicts", 0))])

		"pipeline":
			var stages = ["Build", "Test", "Package", "Deploy"]
			var jobs = [
				{"name": "linux-gcc", "stage": 0, "status": "passed", "duration": 38.2},
				{"name": "win-msvc", "stage": 0, "status": "passed", "duration": 51.7},
				{"name": "mac-clang", "stage": 0, "status": "running", "duration": 12.4},
				{"name": "unit-tests", "stage": 1, "status": "passed", "duration": 24.0},
				{"name": "integration", "stage": 1, "status": "failed", "duration": 61.3},
				{"name": "e2e-safari", "stage": 1, "status": "skipped", "duration": -1.0, "allow_failure": true},
				{"name": "docker-image", "stage": 2, "status": "pending", "duration": -1.0},
				{"name": "prod-release", "stage": 3, "status": "canceled", "duration": 3.2}
			]
			var r = view.cui_call("pipeline", ["demo_dev_pipe_main", stages, jobs, {"width": 560}])
			view.gap(8)
			view.secondary("Click a job block to select it and view details: clicked=%s hovered=%s selected=%s" % [str(r.get("clicked", -1)), str(r.get("hovered", -1)), str(r.get("selected", -1))])

		"problems":
			var diags = [
				{"severity": "error", "message": "use of undeclared identifier 'retry_limit'", "file": "src/net/http.cpp", "line": 128, "column": 17, "source": "clang", "code": "undeclared_var_use"},
				{"severity": "error", "message": "no matching function for call to 'encode'", "file": "src/net/http.cpp", "line": 145, "column": 8, "source": "clang", "code": "ovl_no_viable_function"},
				{"severity": "warning", "message": "unused variable 'tmp_buf'", "file": "src/net/http.cpp", "line": 31, "column": 11, "source": "gcc", "code": "-Wunused-variable"},
				{"severity": "warning", "message": "implicit conversion loses integer precision", "file": "src/core/math.cpp", "line": 64, "column": 10, "source": "clang", "code": "-Wshorten-64-to-32"},
				{"severity": "info", "message": "Function complexity is too high; consider splitting it", "file": "src/core/math.cpp", "line": 12, "column": 1, "source": "lint"},
				{"severity": "hint", "message": "Use std::move to avoid copying", "file": "src/app/main.cpp", "line": 9, "column": 20}
			]
			var r = view.cui_call("problems", ["demo_dev_pb_main", diags, {"width": 560, "height": 250}])
			view.gap(6)
			view.secondary("Toggle severity filters and search at the top: selected=%s activated=%s shown=%s" % [str(r.get("selected", -1)), str(r.get("activated", -1)), str(r.get("shown", 0))])

		"query_builder":
			var fields = [
				{"name": "Status", "type": "choice", "choices": ["open", "closed", "merged"]},
				{"name": "Title", "type": "text"},
				{"name": "Comments", "type": "number"},
				{"name": "Archived", "type": "bool"}
			]
			var init_nodes = [
				{"depth": 0, "group": true, "any": false},
				{"depth": 1, "group": false, "field": 0, "op": 0, "value": "open"},
				{"depth": 1, "group": false, "field": 1, "op": 2, "value": "login"},
				{"depth": 1, "group": false, "field": 2, "op": 3, "value": "2"}
			]
			var qr = view.cui_call("query_builder", ["demo_dev_qb_main", fields, init_nodes, {"width": 560, "max_depth": 3}])
			var qnodes = qr.get("nodes", [])
			var qtext = view.cui_call("query_text", [fields, qnodes])
			var m_a = view.cui_call("query_match", [fields, qnodes, ["open", "Fix login timeout", "5", "false"]])
			var m_b = view.cui_call("query_match", [fields, qnodes, ["closed", "Fix login timeout", "5", "false"]])
			view.code(qtext if String(qtext).length() > 0 else "(empty query)")
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			view.badge("Record A matches" if m_a else "Record A does not match", {"tone": "success" if m_a else "danger", "size": "sm"})
			view.badge("Record B matches" if m_b else "Record B does not match", {"tone": "success" if m_b else "danger", "size": "sm"})
			view.muted("text op[2] = " + str(view.cui_call("query_op_name", ["text", 2])))
			view.row_end()

		"regex_tester":
			var r = view.cui_call("regex_tester", ["demo_dev_rx_main", "\\b(error|warn)\\b", "10:01 info  server started\n10:02 error  database unreachable\n10:03 warn   retrying (1/3)\n10:04 error  still failing", {"width": 560, "height": 130}])
			var m = view.cui_call("regex_search", ["(?<year>[0-9]{4})-(?<month>[0-9]{2})", 0, "Release date: 2027-03-15", -1, 0])
			view.gap(4)
			view.secondary("Component valid=%s matches=%s; pure regex_search date match found=%s [%s,%s], named group month range=[%s,%s]" % [str(r.get("valid", false)), str(r.get("matches", 0)), str(m.get("found", false)), str(m.get("start", -1)), str(m.get("end", -1)), str(m.get("group_starts", [-1])[2]), str(m.get("group_ends", [-1])[2])])

		"request_bar":
			var r1 = view.cui_call("request_bar", ["demo_dev_req_get", 0, "https://api.example.com/v1/users?page=1&limit=20", {"width": 560}])
			view.gap(10)
			var r2 = view.cui_call("request_bar", ["demo_dev_req_post", "post", "https://api.example.com/v1/orders", {"width": 560, "placeholder": "Enter request URL..."}])
			view.gap(8)
			view.cui_call("response_status", [200 if r1.get("send", false) else 204, 0.084, 1284])
			view.secondary("Press Enter or click Send to trigger requests: GET send=%s method=%s, POST send=%s method=%s" % [str(r1.get("send", false)), str(r1.get("method", 0)), str(r2.get("send", false)), str(r2.get("method", 1))])

		"response_status":
			var statuses = [200, 201, 204, 301, 400, 401, 404, 429, 500, 503, 0]
			var row_status = statuses[_dev_resp_idx % statuses.size()]
			view.row_begin({"width": 560, "gap": 8, "wrap": true})
			for i in range(statuses.size()):
				if view.button(str(statuses[i]) if statuses[i] > 0 else "No response", {"variant": "primary" if i == (_dev_resp_idx % statuses.size()) else "outline", "size": "sm"}):
					_dev_resp_idx = i
			view.row_end()
			view.gap(14)
			view.box_begin({"width": 560, "pad": 16, "bg": "surface", "border": 1, "border_color": "border", "radius": 12, "gap": 10})
			view.cui_call("response_status", [row_status, 0.128, 24576])
			view.cui_call("response_status", [200, 0.042, 1536])
			view.cui_call("response_status", [404, 0.215, 318])
			view.cui_call("response_status", [500, -1, -1])
			view.box_end()

		"response_actions":
			var r1 = view.cui_call("response_actions", ["demo_dev_ra_full", {"copy_text": "CUI is a lightweight immediate-mode C UI library suitable for embedding in a wide range of host applications."}])
			view.gap(10)
			var r2 = view.cui_call("response_actions", ["demo_dev_ra_min", {"vote": 1, "no_regenerate": true, "no_share": true}])
			view.gap(10)
			view.secondary("Full bar vote=%s flags=%s; compact bar (no copy/regenerate/share) vote=%s" % [str(r1.get("vote", 0)), str(r1.get("flags", 0)), str(r2.get("vote", 0))])

		"schedule_picker":
			var r = view.cui_call("schedule_picker", ["demo_dev_sched_main", "0 9 * * MON-FRI", {"width": 560, "next_count": 3}])
			view.gap(8)
			view.code("cron = " + str(r.get("cron", "")))
			view.secondary("valid=%s changed=%s next run Unix time=%s (formatted list shown below)" % [str(r.get("valid", false)), str(r.get("changed", false)), str(r.get("next", 0))])

		"stack_trace":
			var frames = [
				{"function": "render_frame", "file": "src/render/pipeline.cpp", "line": 214, "column": 12, "external": false, "source": ["void render_frame(Scene *s) {", "    for (auto &node : s->nodes) {", "        node->draw();", "    }", "}"], "source_first": 212},
				{"function": "main_loop", "file": "src/app.cpp", "line": 88, "column": 5, "external": false},
				{"function": "std::thread::_State_ptr::_M_destroy", "file": "bits/std_thread.h", "line": 174, "column": 1, "external": true},
				{"function": "__pthread_start", "file": "nptl/pthread_create.c", "line": 442, "column": 1, "external": true},
				{"function": "clone", "file": "sysdeps/unix/sysv/linux/x86_64/clone.S", "line": 100, "column": 1, "external": true}
			]
			var r = view.cui_call("stack_trace", ["demo_dev_stk_main", frames, {"width": 560, "title": "Segmentation Fault", "message": "SIGSEGV: null pointer dereference in render_frame", "lang": "cpp"}])
			view.gap(6)
			view.secondary("Click a frame row to expand source context; consecutive library frames are collapsed. Clicked index = %s" % str(r.get("clicked", -1)))

		"test_explorer":
			var items = [
				{"name": "AuthTests", "depth": 0},
				{"name": "test_password_login", "depth": 1, "status": "passed", "duration": 0.014},
				{"name": "test_oauth_callback", "depth": 1, "status": "failed", "duration": 0.082, "message": "Expected state=ok, actual state=expired"},
				{"name": "test_saml_legacy", "depth": 1, "status": "skipped", "duration": -1.0},
				{"name": "NetTests", "depth": 0},
				{"name": "test_reconnect_backoff", "depth": 1, "status": "passed", "duration": 0.125},
				{"name": "test_dns_timeout", "depth": 1, "status": "pending", "duration": -1.0}
			]
			var r = view.cui_call("test_explorer", ["demo_dev_te_main", items, {"width": 560, "height": 280}])
			view.gap(6)
			view.secondary("passed=%d failed=%d skipped=%d total=%d | Click a row run button run=%s Run all=%s" % [int(r.get("passed", 0)), int(r.get("failed", 0)), int(r.get("skipped", 0)), int(r.get("total", 0)), str(r.get("run", -1)), str(r.get("run_all", false))])

		"trace_view":
			var raw = [
				{"name": "frame 16.6ms", "start": 0.0, "end": 0.0166, "track": 0, "depth": 0},
				{"name": "layout", "start": 0.001, "end": 0.005, "track": 0, "depth": 1},
				{"name": "paint", "start": 0.005, "end": 0.011, "track": 0, "depth": 1},
				{"name": "http_request", "start": 0.0015, "end": 0.014, "track": 1, "depth": 0},
				{"name": "db_query", "start": 0.003, "end": 0.008, "track": 1, "depth": 1},
				{"name": "cache_read", "start": 0.002, "end": 0.003, "track": 2, "depth": 0},
				{"name": "gc_pause", "start": 0.021, "end": 0.027, "track": 0, "depth": 0}
			]
			var ordered_spans = view.cui_call("trace_sort", [raw])
			var links = [
				{"from": _dev_span_index(ordered_spans, "layout"), "to": _dev_span_index(ordered_spans, "paint"), "tone": "accent"},
				{"from": _dev_span_index(ordered_spans, "db_query"), "to": _dev_span_index(ordered_spans, "http_request"), "tone": "info", "dashed": true}
			]
			var tracks = [{"name": "UI Main Thread"}, {"name": "Network Thread"}, {"name": "Cache IO"}]
			var r = view.cui_call("trace_view", ["demo_dev_trace_main", tracks, ordered_spans, {
				"width": 560, "height": 250, "row_height": 20, "gutter_width": 105,
				"markers": [{"name": "Input Event", "time": 0.001, "tone": "accent"}, {"name": "GC", "time": 0.021, "tone": "warning"}],
				"links": links
			}])
			var sel_idx = int(r.get("selected", -1))
			if sel_idx < 0 or sel_idx >= ordered_spans.size():
				sel_idx = 0
			var sp = ordered_spans[sel_idx]
			var rect = view.cui_call("trace_span_rect", ["demo_dev_trace_main", sp])
			view.gap(6)
			view.secondary("Selected span=%s (%s), rect x=%.1f y=%.1f w=%.1f h=%.1f; click a track name to collapse the lane" % [str(sel_idx), str(sp.get("name", "")), float(rect.get("x", 0)), float(rect.get("y", 0)), float(rect.get("w", 0)), float(rect.get("h", 0))])

		"cron_tools":
			var presets = ["*/15 * * * *", "0 9 * * MON-FRI", "0 0 1 JAN *", "30 2 1,15 * *", "bad cron"]
			view.row_begin({"width": 560, "gap": 8, "align": "center"})
			if view.button("Previous Expression###demo_dev_cron_prev", {"variant": "outline", "size": "sm"}):
				_dev_cron_idx = (_dev_cron_idx + presets.size() - 1) % presets.size()
			if view.button("Next Expression###demo_dev_cron_next", {"variant": "outline", "size": "sm"}):
				_dev_cron_idx = (_dev_cron_idx + 1) % presets.size()
			view.code(presets[_dev_cron_idx % presets.size()])
			view.row_end()
			var cur = presets[_dev_cron_idx % presets.size()]
			view.gap(10)
			var desc = view.cui_call("cron_describe", [cur])
			var r = view.cui_call("cron_next", [cur, 1735660800, 480])
			view.box_begin({"width": 560, "pad": 14, "bg": "surface_muted", "radius": 10, "gap": 8})
			view.label("Natural-language description: " + (String(desc) if String(desc).length() > 0 else "(invalid expression; returned an empty string)"))
			view.secondary("Next trigger after base 1735660800 (UTC+8, utc_offset=480): ok=%s, Unix seconds=%s" % [str(r.get("ok", false)), str(r.get("next", 0))])
			view.box_end()
			view.gap(8)
			for sample in ["0 9 * * MON-FRI", "*/10 8-20 * * *", "0 0 * * SUN"]:
				var sd = view.cui_call("cron_describe", [sample])
				view.secondary(sample + "  ->  " + str(sd))

		"url_tools":
			var base_url = "https://api.example.com/v1/items?q=cui+ui&page=2#section-a"
			var p = view.cui_call("url_params", [base_url, 64])
			view.label("url_params result (%s pairs):" % str(p.get("count", 0)))
			view.gap(4)
			var pairs = p.get("pairs", [])
			for pair in pairs:
				view.row_begin({"width": 560, "gap": 8, "align": "center"})
				view.code(str(pair.get("key", "")))
				view.secondary(" = " + str(pair.get("value", "")))
				view.row_end()
			view.gap(10)
			if view.button("Toggle debug=true parameter###demo_dev_url_toggle", {"variant": "outline", "size": "sm"}):
				_dev_url_extra = not _dev_url_extra
			var write_pairs = [
				{"key": "q", "value": "CUI search", "enabled": true},
				{"key": "debug", "value": "true", "enabled": _dev_url_extra},
				{"key": "empty_off", "value": "1", "enabled": false}
			]
			var s = view.cui_call("url_set_params", [base_url, write_pairs, 2048])
			view.gap(6)
			view.code("url_set_params -> " + str(s.get("url", "")))
			view.secondary("Spaces and non-ASCII text are percent-encoded and placed after ? and before the # fragment; debug row enabled=%s, disabled pairs are omitted." % str(_dev_url_extra))

func _dev_span_index(spans: Array, span_name: String) -> int:
	for i in range(spans.size()):
		var d = spans[i]
		if String(d.get("name", "")) == span_name:
			return i
	return 0
