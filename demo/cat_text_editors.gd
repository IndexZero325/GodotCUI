extends RefCounted

const CAT_NAME := "Text and Code Editing"

const CE_SAMPLE := "int main() {\n    // CUI code editor cursor alignment test\n    int value = draw_scene(3); // mixed variables and comments\n    if (value > 0) {\n        draw_line(value, 12); // draw scene lines\n    }\n    return value; // return result\n}\n"
const CB_SAMPLE := "// CUI syntax highlighted block\n#include <stdio.h>\n\nint fib(int n) {\n    if (n < 2) return n;\n    return fib(n - 1) + fib(n - 2);\n}\n"
const MD_DEFAULT := "## CUI Markdown Rendering\n\nSupports **bold**, *italic*, `inline code`, [links](https://example.com/cui), and tables.\n\n### Release Checklist (try clicking the checkboxes)\n\n- [ ] Update docs and screenshots\n- [x] Finish core editor wrapper\n- [ ] Run smoke tests\n\n| Component | Status |\n| :--- | :---: |\n| Code Editor | Wrapped |\n| Diff View | Wrapped |\n\n```cpp\nauto r = cui_code_editor(ui, \"src\", buf, cap, .lang = \"cpp\");\n```\n"
const RICH_DEFAULT := "<h2>Rich Text Document</h2><p>This is a <strong>WYSIWYG</strong> rich text editor supporting <em>italic</em>, <u>underline</u>, and toolbar formatting.</p><ul><li>Two-way sync with HTML semantic strings</li><li>Switchable HTML source mode</li></ul><p><a href=\"https://example.com\">Sample link</a> (Ctrl+click open event)</p>"
const DIFF_OLD := "int main() {\n    int count = 10;\n    for (int i = 0; i < count; i++) {\n        printf(\"item %d\\n\", i);\n    }\n    return 0;\n}\n\nvoid unused_helper() {\n    // legacy\n}\n"
const DIFF_NEW := "int main() {\n    const int count = 20;\n    for (int i = 0; i < count; i++) {\n        printf(\"entry %d\\n\", i);\n    }\n    return 0;\n}\n\nvoid print_summary(int total) {\n    printf(\"total=%d\\n\", total);\n}\n"

const JSON_PRESETS := [
	"{\n  \"name\": \"CUI\",\n  \"version\": \"2.4.0\",\n  \"enabled\": true,\n  \"limits\": { \"max_nodes\": 4096, \"depth\": 12 },\n  \"items\": [\n    { \"id\": 1, \"label\": \"code\" },\n    { \"id\": 2, \"label\": \"markdown\" }\n  ],\n  \"note\": null\n}",
	"{\n  \"user\": { \"id\": 42, \"name\": \"Ada\", \"roles\": [\"admin\", \"author\"] },\n  \"stats\": { \"posts\": 18, \"score\": 99.5, \"active\": true },\n  \"tags\": [\"cui\", \"godot\", \"gdextension\"]\n}"
]

var _md_text: String = MD_DEFAULT
var _md_last_link: String = ""
var _rich_last_link: String = ""
var _diff_pending_jump: int = -1
var _diff_current: int = -1
var _diff_changes: int = 3
var _json_idx: int = 0
var _hex_sample: PackedByteArray = PackedByteArray()


func category_name() -> String:
	return CAT_NAME


func items() -> Array:
	return [
		{
			"id": "code_block",
			"cat": CAT_NAME,
			"title": "Code Block",
			"method": "code_block",
			"brief": "Read-only syntax-highlighted code block with line numbers, header bar, and copy button",
			"methods": ["code_block"],
		},
		{
			"id": "code_editor",
			"cat": CAT_NAME,
			"title": "Code Editor",
			"method": "code_editor",
			"brief": "Editable multiline code with find bar, goto/selection control, and byte-range highlight marks",
			"methods": ["code_editor", "code_editor_find", "code_editor_goto", "code_editor_select"],
		},
		{
			"id": "markdown",
			"cat": CAT_NAME,
			"title": "Markdown View",
			"method": "markdown",
			"brief": "Natively renders headings, lists, task checkboxes, tables, code fences, and links",
			"methods": ["markdown", "markdown_apply_task"],
		},
		{
			"id": "rich_editor",
			"cat": CAT_NAME,
			"title": "Rich Text Editor",
			"method": "rich_editor",
			"brief": "WYSIWYG rich text and HTML source editing backed by an HTML buffer",
			"methods": ["rich_editor"],
		},
		{
			"id": "diff_view",
			"cat": CAT_NAME,
			"title": "Diff View",
			"method": "diff_view",
			"brief": "Side-by-side or inline text diff with word-level markers and folded-row queries",
			"methods": ["diff_view", "diff_view_rows"],
		},
		{
			"id": "diff_compute",
			"cat": CAT_NAME,
			"title": "Diff Compute",
			"method": "diff_compute",
			"brief": "Myers line-level diff hunks and stats computed without a UI frame",
			"methods": ["diff_compute"],
		},
		{
			"id": "diff_words",
			"cat": CAT_NAME,
			"title": "Word Diff",
			"method": "diff_words",
			"brief": "Computes word-level byte diff ranges between two lines of text",
			"methods": ["diff_words"],
		},
		{
			"id": "hex_view",
			"cat": CAT_NAME,
			"title": "Hex Viewer",
			"method": "hex_view",
			"brief": "Hex byte browsing, offset goto, range coloring, and in-place byte editing",
			"methods": ["hex_view", "hex_view_goto"],
		},
		{
			"id": "json_view",
			"cat": CAT_NAME,
			"title": "JSON Viewer",
			"method": "json_view",
			"brief": "Collapsible JSON tree with type coloring and selected node path/value queries",
			"methods": ["json_view", "json_view_selected_path", "json_view_selected_value"],
		},
		{
			"id": "textf",
			"cat": CAT_NAME,
			"title": "Formatted Text",
			"method": "textf",
			"brief": "Outputs text through a safe %s wrapper to prevent format string injection",
			"methods": ["textf"],
		},
	]


func docs() -> Dictionary:
	return {
		"code_block": {
			"intro": "code_block(id, code, opts) renders a read-only syntax-highlighted code block with a built-in file header bar, line number column, language badge, and one-click copy button. It highlights C/C++, JS/TS, Python, Rust, Go, JSON, Shell, SQL, HTML/XML, and more, with horizontal scrolling for long lines. Code text is passed safely via the frame string pool and internal copies, making it suitable for script snippets, error context, or config content.",
			"code": 'var opts = {"lang": "cpp", "title": "main.cpp", "line_numbers": true, "highlight_from": 3, "highlight_to": 4, "max_height": 220, "size": 13}\nview.cui_call("code_block", ["cb_demo", "int main() {\\n    return 0;\\n}", opts])',
			"opts": [
				["args[0] (id)", "Unique string id that determines horizontal/vertical scroll and copy button state"],
				["args[1] (code)", "Code string to display (UTF-8)"],
				["opts.lang", "Language name: c / cpp / js / ts / python / rust / go / json / shell / sql / html / xml / text; passing it shows the top header bar by default"],
				["opts.title", "File name text in the header bar (shows lang when title is omitted; header bar is not drawn if both are empty and header is absent)"],
				["opts.no_header", "Boolean: when true, hides the header bar even if lang/title is set"],
				["opts.line_numbers", "Boolean: shows the left line number column (default false)"],
				["opts.highlight_from / highlight_to", "1-based highlighted line range; giving only highlight_from highlights just that line, and highlight_to defaults to highlight_from"],
				["opts.max_height", "Maximum height in points (active when >0); scrolls vertically inside when exceeded"],
				["opts.size", "Code font size in points, default 13"],
				["Return value", "bool: returns true when called successfully within a build frame"],
			],
		},
		"code_editor": {
			"intro": "code_editor(id, opts) is a multiline code editor with a line number gutter, syntax highlighting, bracket matching, undo/redo, Ctrl+F find, and Ctrl+G go-to-line. The text buffer is persisted per id by the C++ tstate (default 16384 bytes; opts.cap adjustable up to 1MB), and opts.text only applies when the buffer is first allocated. East Asian wide characters (CJK, fullwidth punctuation, etc.) count as 2 monospace cells, so cursor, selection, find highlights, click hit-testing, and goto columns all match the drawn text grid. code_editor_goto / code_editor_select / code_editor_find are control commands that take effect on the next frame when called with the same id scope as the editor.",
			"code": 'var opts = {"lang": "cpp", "text": "int main() {\\n    return 0;\\n}\\n", "height": 260, "cap": 16384}\nvar r = view.cui_call("code_editor", ["ed_demo", opts])\nif r.get("changed", false):\n    print(r["text"])\nview.cui_call("code_editor_goto", ["ed_demo", 2, 5])\nview.cui_call("code_editor_select", ["ed_demo", 0, 3])\nview.cui_call("code_editor_find", ["ed_demo", "main"])  # pass null to close the find bar',
			"opts": [
				["args[0] (id)", "Unique editor id; also used as the tstate buffer key (get_ui_state(id) and clear_state(id) operate on this text directly). Do not mix with an input/textarea sharing the same id"],
				["opts.text", "Initial code text when the buffer is first created (applies only once; to change externally later, call clear_state(id) first)"],
				["opts.cap", "Buffer capacity in bytes, default 16384, range 2..1048576 (1MB); already-created ids are not resized"],
				["opts.lang", "Language name (same as code_block); \"text\" disables syntax coloring"],
				["opts.width / opts.height", "Width rule (default fill) and height in points (default 320; negative height fills available space)"],
				["opts.size / opts.tab_size / opts.use_tabs", "Font size (default 13), Tab width in columns (default 4, max 16), and whether to indent with tab characters"],
				["opts.read_only / opts.no_line_numbers / opts.autofocus / opts.placeholder", "Read-only (copy/find still allowed), hide line numbers, autofocus on first frame, empty-text placeholder hint"],
				["opts.marks", "Highlight byte-range array: Dictionary {start, end, color} or [start, end, color]; must be sorted by start ascending; color 0=accent, 1..6=palette colors; ensure ranges match the text to avoid out-of-bounds"],
				["Return Dictionary", "changed / refused (edit rejected over cap) / focused / cursor / anchor (byte offsets) / line / column (1-based) / line_count / length / bracket / bracket_match / find_matches / find_index / text (current full text) / cap"],
				["code_editor_find(id, query)", "When query is a string, opens the find bar and jumps to the next match; pass null to close the find bar; returns bool"],
				["code_editor_goto(id, line, col)", "Line and column are both 1-based; moves cursor, focuses, and scrolls there next frame; returns true"],
				["code_editor_select(id, anchor, cursor)", "Selects anchor..cursor by byte offset, focuses and scrolls; returns true"],
			],
		},
		"markdown": {
			"intro": "markdown(id, text, opts) parses Markdown text into a native CUI widget tree without holding a long-term copy of the text. It supports headings, paragraphs, bold/italic, strikethrough, inline code, links, nested lists, task checkboxes, quotes, fenced code blocks, dividers, and pipe tables. When a task checkbox is clicked, the returned task_offset >= 0 and markdown_apply_task can write the checked state back into a string copy. Links are not opened automatically by CUI; the app script reads the link field and handles them.",
			"code": 'var md = "# Heading\\n\\n- [ ] Todo\\n- [x] Done"\nvar r = view.cui_call("markdown", ["md_demo", md, {"width": "fill", "compact": false}])\nif int(r.get("task_offset", -1)) >= 0:\n    var ar = view.cui_call("markdown_apply_task", [md, r])\n    if ar.get("applied", false):\n        md = ar["text"]  # save back to your variable',
			"opts": [
				["args[0] (id)", "Unique Markdown view id, used for collapse/internal scroll and layout caching"],
				["args[1] (text)", "Markdown source string; interned into the frame string pool internally so references are safe during drawing"],
				["opts.width / opts.fit_content", "Width rule (default fill); when fit_content is true, shrinks to content width (good for chat bubbles)"],
				["opts.size / opts.color", "Body font size in points (default theme body size) and body color (acolor supports Color/token/hex; links also use this color once set)"],
				["opts.streaming / opts.compact", "streaming avoids style flicker for text still being streamed; compact uses smaller headings and tighter spacing"],
				["opts.length", "Byte count to render; omitted or <=0 uses full strlen; an explicit value is clamped to the actual byte length to prevent overrun"],
				["markdown Return Value", "Dictionary: link (clicked link URL string this frame or null, copied to Godot String) / hovered_link (hovered link or null) / task_offset (byte offset inside toggled box, or -1) / task_line (1-based line number) / task_checked (target checked state after toggle) / task_toggled / height (latest layout height)"],
				["markdown_apply_task(text, result_dict)", "Pure string transform: applies task_offset/task_checked from result_dict (markdown return value) to text and returns {applied, changed, text}; does not mutate the original string, caller must store the new text"],
				["markdown_apply_task(text, offset, checked)", "Also accepts byte offset and checked bool directly; when offset is invalid, out of bounds, or not targeting [ ]/[x], applied=false and text is returned unchanged"],
			],
		},
		"rich_editor": {
			"intro": "rich_editor(id, opts) is a WYSIWYG HTML rich text editor with a toolbar for block style, bold, italic, underline, strikethrough, inline code, color, links, lists, alignment, dividers, and undo/redo, plus a switchable HTML source view. HTML content lives in a fixed-capacity tstate buffer allocated by id (default 16KB); modifying the buffer externally or calling clear_state(id) triggers re-parsing automatically.",
			"code": 'var r = view.cui_call("rich_editor", ["re_demo", {"html": "<p>Hello <strong>CUI</strong></p>", "height": 320, "width": 560}])\nif r.get("changed", false):\n    save_to_disk(r["html"])\nprint("Blocks:", r["block_count"], "Words:", r["word_count"])',
			"opts": [
				["args[0] (id)", "Unique editor id and tstate HTML buffer key (clear_state(id) resets back to opts.html/opts.text)"],
				["opts.html / opts.text", "Initial HTML string when the buffer is first created (html takes precedence over text)"],
				["opts.cap", "HTML byte buffer capacity, default 16384, max 1048576; once full, edits are rejected and reported as refused"],
				["opts.width / opts.height / opts.size", "Width (default fill), height in points (positive values active, default 360), base body font size (default 14)"],
				["opts.read_only / opts.no_toolbar", "Read-only mode and hiding the built-in formatting toolbar"],
				["opts.show_source / opts.no_source_toggle", "Start in HTML source mode initially / hide the visual-to-source toggle button"],
				["opts.autofocus / opts.placeholder", "Autofocus on first frame and empty-document placeholder text"],
				["opts.font_regular / font_bold / font_italic / font_bold_italic / font_mono", "Optional font role integer overrides (CUI_FONT_*: body=0, medium=1, display=2, mono=3; 0 means built-in default per field)"],
				["Return Dictionary", "changed / refused / focused / source_mode / has_unsupported (contains tags or attributes not preserved) / block_count / word_count / char_count / html_length / clicked_link (Ctrl+clicked link URL string or null) / html (latest HTML string, same as text) / cap"],
			],
		},
		"diff_view": {
			"intro": "diff_view(id, old_text, new_text, opts) shows the Myers line-level diff of two texts side by side (split) or in a single inline column (inline), marking word-level changes inside modified lines. The view caches internal copies of both texts and only re-diffs when text changes; when width drops below split_min_width it automatically falls back to inline mode. diff_view_rows queries the actual built row list after folding.",
			"code": 'var r = view.cui_call("diff_view", ["dv_demo", before_src, after_src, {"mode": "split", "language": "cpp", "height": 260, "old_title": "a.cpp", "new_title": "b.cpp"}])\nvar rows_info = view.cui_call("diff_view_rows", ["dv_demo", 0, 20])\nprint("Added:", r["added"], "Removed:", r["removed"], "Total rows:", rows_info["total"])',
			"opts": [
				["args[0..2]", "id (string), old_text (old text), new_text (new text)"],
				["opts.mode", "\"split\" (0, default) or \"inline\" (1); integer enum values are also accepted directly"],
				["opts.language / opts.old_title / opts.new_title", "Syntax highlight language name and side titles (when titles are given, shows top file bar and +/- stats)"],
				["opts.current", "Initially selected change hunk index (0-based, -1 for none); only applies on first istate creation; persistent state key is id + \":current\""],
				["opts.goto_change", "One-shot jump command: sets the internal current pointer to this value on this frame to scroll to that hunk (good for button triggers; do not pass the same value every frame)"],
				["opts.context / opts.no_fold", "Context lines kept around each hunk (default 3, active when >0); when no_fold is true, long unchanged runs are not folded"],
				["opts.ignore_eol / opts.split_min_width", "Ignore CRLF/LF and trailing newline differences; minimum width threshold for side-by-side (default 560)"],
				["opts.width / opts.height / opts.size", "Width rule (default fill), height (positive points or negative fill, default content height capped at 420), font size (default 12)"],
				["diff_view Return Value", "Dictionary: added / removed (line counts), changes (hunk count), current (currently selected hunk or -1), current_changed, mode (actual displayed 0/1) and mode_name, folds / hidden, recomputed, approximate"],
				["diff_view_rows(id, first, cap)", "Must be called in the same id scope as diff_view; returns {total, count, rows}, where total is the total row count from the C API and rows is an array of up to cap Dictionaries within [first, first+min(cap, total-first))"],
				["row fields", "kind (0 same / 1 removed / 2 added / 3 changed / 4 fold), kind_name, old_line / new_line (0-based or -1), change (owning hunk or -1), hidden (unchanged rows hidden by a fold row)"],
			],
		},
		"diff_compute": {
			"intro": "diff_compute(old_text, new_text, ...) is a pure computation function independent of the CUI context or UI frame. It runs Myers line-level diff directly on two texts and returns change hunk coordinates and stats. Suitable for code review backends, file comparison tools, or driving custom list UIs from algorithm results. All line coordinates are 0-based; a pure insertion hunk has old_count 0 and inserts before line old_start.",
			"code": 'var r = view.cui_call("diff_compute", ["a\\nb\\nc\\n", "a\\nB\\nc\\nd\\n", {"cap": 128, "ignore_eol": false}])\nprint("Total hunks:", r["count"], "+", r["added"], "-", r["removed"])\nfor h in r["hunks"]:\n    print(h["old_start"], h["old_count"], h["new_start"], h["new_count"])',
			"opts": [
				["args[0] / args[1]", "old_text and new_text strings (lines end at \\n in UTF-8 bytes)"],
				["args[2] (int or Dictionary)", "Pass an integer for flags (1 = CUI_DIFF_IGNORE_EOL to ignore newline differences), with args[3] as cap; or pass a Dictionary {flags, ignore_eol, cap, old_len, new_len}"],
				["opts.cap", "Local hunk output buffer capacity, default 256, clamped to 1..32768; only limits how many entries the returned hunks array can hold"],
				["opts.old_len / opts.new_len", "Optional explicit byte lengths (default to full string length, clamped not to exceed string byte length)"],
				["Return Dictionary", "count (total hunks returned by C; still the total even when greater than cap, -1 on allocation failure), written (entries actually written to hunks = min(count, cap)), hunks ([{old_start, old_count, new_start, new_count}]), stats ({added, removed, hunks, old_lines, new_lines, approximate}) plus top-level added/removed/old_lines/new_lines/approximate"],
			],
		},
		"diff_words": {
			"intro": "diff_words(old_line, new_line, ...) is a pure algorithm function that computes word-level diff byte ranges between two versions of a line, the exact core logic diff_view uses to draw inline highlight markers on modified lines. It returns old_ranges and new_ranges as two arrays of {start, length} ranges with coordinates relative to the start byte of the line. When the two lines differ too much to share common context or exceed 2000 bytes, it returns ok=false, meaning whole-line highlight is sufficient.",
			"code": 'var r = view.cui_call("diff_words", ["return count + 1;", "return count + total;", 64])\nif r["ok"]:\n    print("Old line ranges:", r["old_ranges"], "New line ranges:", r["new_ranges"])',
			"opts": [
				["args[0] / args[1]", "Single-line strings old_line and new_line (no newline character needed)"],
				["args[2] (int or Dictionary)", "Integer is cap (max capacity of output range array, default 64, range 0..1024); or Dictionary {cap, old_len, new_len} where length -1 means up to NUL terminator"],
				["Return Dictionary", "ok (false means the lines differ too much or exceed 2000 bytes and word-level marking is unsuitable), old_count / new_count (range counts), old_ranges / new_ranges (arrays of {start, length}, start is 0-based byte offset)"],
				["Range usage tip", "Slicing the string's UTF-8 byte array by [start, start+length) retrieves exact substrings safely; do not apply byte offsets as character indices in the middle of multi-byte characters"],
			],
		},
		"hex_view": {
			"intro": "hex_view(id, bytes, opts) displays offset addresses, a hex byte matrix, and a printable ASCII column in a classic three-pane layout, with mouse drag selection, Shift extend selection, keyboard movement, Ctrl+C copy, and tinted range highlights. bytes accepts PackedByteArray, int arrays, or hex strings (such as \"48 65 6c\" or \"0x48 0x65\"); incoming bytes are copied to arena memory first for drawing safety. With opts.editable enabled, a persistent byte buffer across frames is used and hex characters can be typed directly to overwrite bytes.",
			"code": 'var opts = {"width": 560, "height": 220, "base": "0x401000", "bytes_per_row": 16, "editable": true, "ranges": [{"offset": 0, "length": 4, "tone": "accent", "label": "Magic"}]}\nvar r = view.cui_call("hex_view", ["hx_demo", "43 55 49 00 01 02 ff", opts])\nif r.get("edited", false):\n    print("New bytes:", r["bytes"])\nview.cui_call("hex_view_goto", ["hx_demo", 32])',
			"opts": [
				["args[0] (id)", "Unique viewer id; selection state and editable bytes are stored in ext_structs under key id + \":hex_state\" (clear_state(id) outside a frame also clears it)"],
				["args[1] (bytes)", "PackedByteArray, PackedInt32Array, int Array (low 8 bits of each item), or hex string (spaces/commas and 0x prefix supported)"],
				["opts.width / opts.height", "Width (default fill) and height in points (positive values active, default up to 320 based on row height)"],
				["opts.base", "Address base corresponding to byte 0; accepts an integer or hex string like \"0x401000\""],
				["opts.bytes_per_row", "Bytes per row: 8, 16 (default), or 32; when the container is too narrow, CUI automatically lays out to fit the number of columns"],
				["opts.ranges", "Background highlight range array: [{offset, length, tone, label}]; tone supports neutral/info/success/warning/danger/violet/teal/rose/accent or an integer, label is an optional hover tooltip"],
				["opts.no_ascii / opts.no_header / opts.size", "Hide ASCII column, hide column header (00 01..0F), and font size (default 12)"],
				["opts.editable / opts.edit (bool)", "When true, copies bytes into a writable persistent buffer across frames (opts.edit true does the same); typing 0-9/A-F overwrites selected bytes; opts.reset_bytes: true re-syncs from the bytes argument"],
				["opts.selection / opts.internal_selection", "selection: {start, length, cursor} only applies on first selection init; when internal_selection: true, no external sel is passed and CUI manages selection internally"],
				["Return Dictionary", "selection ({start, length, cursor}) / selection_changed / edited (bytes overwritten this frame) / edit_offset / edit_length / hovered (hovered byte offset or -1) / copied / size; additionally returns \"bytes\" (latest PackedByteArray copy) when editable"],
				["hex_view_goto(id, offset)", "Next frame moves cursor to byte offset, sets selection, and scrolls it into view (clamped if out of bounds); returns true"],
			],
		},
		"json_view": {
			"intro": "json_view(id, json, opts) renders a JSON string as a collapsible tree with type coloring and item counts. Clicking keys expands/collapses object or array nodes, and clicking a leaf or node label selects it. Returns bool indicating whether the JSON is valid (parse error location is shown directly inside the widget when invalid). selected_path and selected_value return copied Godot Strings safe to store or use across frames.",
			"code": 'var ok = view.cui_call("json_view", ["jv_demo", "{\\"user\\":{\\"name\\":\\"Ada\\"}}", {"expand_depth": 2, "max_height": 240}])\nvar path = view.cui_call("json_view_selected_path", ["jv_demo"])\nvar val = view.cui_call("json_view_selected_value", ["jv_demo"])\nprint(ok, path, val)',
			"opts": [
				["args[0] (id)", "Unique JSON viewer id; collapse and selection states are stored internally by CUI per id"],
				["args[1] (json)", "JSON text string (UTF-8); parsed on every call"],
				["opts.expand_depth", "Initial expand depth (active when >0, default 2); only applied when the viewer initializes its collapse state for the first time"],
				["opts.max_height", "Max content height in points; scrolls when exceeded; 0 means expand everything (default)"],
				["opts.max_nodes", "Maximum number of JSON value nodes allowed in the document (default 4096); larger documents are rejected as too large"],
				["opts.plain", "When true, skips background, border, and corner radius so it blends into the underlying container"],
				["json_view Return Value", "bool: true means valid JSON rendered successfully, false means invalid or over limit (error message shown inside the widget)"],
				["json_view_selected_path(id)", "Returns selected node path string (e.g. items[2].name, special keys as [\"...\"], root as \"\"); returns \"\" when nothing is selected yet"],
				["json_view_selected_value(id)", "Returns selected value string: unquoted decoded text for strings, literal text for numbers/bools/null, JSON text for objects/arrays; returns \"\" when nothing is selected"],
				["Call timing and scope", "Call selected_* in the same id scope as json_view; calling before json_view returns last frame's selection, calling after reflects this frame's selection"],
			],
		},
		"textf": {
			"intro": "textf(text) corresponds to the C library variadic formatted text function cui_textf. In the GDScript wrapper we always call it as cui_textf(ui, \"%s\", text), so whether the text contains %s, %d, or lots of percent signs, it is always drawn literally and never treated as a format specifier causing out-of-bounds argument reads. It draws with default body styling, great for quickly composing status readouts or log lines.",
			"code": 'view.cui_call("textf", ["Render time 2.4ms (100%) text with %s %d is also safe"])\n# For custom font size, color, or width, use native view.text(text, opts) instead',
			"opts": [
				["args[0] (text)", "Full text string to output; does not support or accept an opts dictionary"],
				["Format safety note", "The C++ handler ignores format specifier semantics inside user strings and always passes them to cui_textf with a fixed \"%s\" template, preventing format injection and crashes"],
				["Style note", "Equivalent to the default body appearance of cui_text_ex(ui, text, NULL); for font/size/color/width parameters use view.text(text, opts)"],
				["Return value", "Returns true when called successfully within a build frame"],
			],
		},
	}


func preview(page_id: String, view) -> void:
	match page_id:
		"code_block":
			var ln = view.checkbox("demo_te_cb_ln", "Show line numbers", true)
			var hl = view.checkbox("demo_te_cb_hl", "Highlight fib recursive return line", true)
			var cb_opts = {
				"lang": "cpp", "title": "fib.cpp", "line_numbers": ln,
				"highlight_from": 6 if hl else 0, "highlight_to": 6 if hl else 0,
				"max_height": 230, "size": 13,
			}
			view.cui_call("code_block", ["demo_te_code_block", CB_SAMPLE, cb_opts])
			view.muted("Use the top-right copy button to copy code; extra-wide lines scroll horizontally.")

		"code_editor":
			var cur_text = str(view.get_ui_state("demo_te_code_editor", CE_SAMPLE))
			view.row_begin({"width": 560, "gap": 6, "align": "center", "wrap": true})
			if view.button("Go to line 3###te_ce_goto", {"variant": "outline", "size": "sm"}):
				view.cui_call("code_editor_goto", ["demo_te_code_editor", 3, 5])
			if view.button("Select draw###te_ce_sel", {"variant": "outline", "size": "sm"}):
				var idx = cur_text.find("draw")
				if idx >= 0:
					var b0 = cur_text.substr(0, idx).to_utf8_buffer().size()
					view.cui_call("code_editor_select", ["demo_te_code_editor", b0, b0 + 4])
			view.row_end()
			view.row_begin({"width": 560, "gap": 6, "align": "center"})
			var q = view.input("demo_te_ce_q", {"text": "draw", "placeholder": "Search keyword", "width": 240})
			if view.button("Find###te_ce_find", {"variant": "secondary", "size": "sm"}):
				view.cui_call("code_editor_find", ["demo_te_code_editor", q])
			if view.button("Close find bar###te_ce_find_close", {"variant": "ghost", "size": "sm"}):
				view.cui_call("code_editor_find", ["demo_te_code_editor", null])
			view.row_end()
			var marks: Array = []
			if q != "":
				var from_c = 0
				while from_c <= cur_text.length():
					var p = cur_text.find(q, from_c)
					if p < 0:
						break
					var b_start = cur_text.substr(0, p).to_utf8_buffer().size()
					marks.append({"start": b_start, "end": b_start + q.to_utf8_buffer().size(), "color": 1})
					from_c = p + maxi(q.length(), 1)
			var r = view.cui_call("code_editor", ["demo_te_code_editor", {
				"lang": "cpp", "text": CE_SAMPLE, "height": 220, "width": 560,
				"cap": 16384, "marks": marks, "placeholder": "Enter code...",
			}])
			view.muted("Line %d Col %d · %d lines total · bytes %d/%d · matches %d (current #%d)" % [
				int(r.get("line", 0)), int(r.get("column", 0)), int(r.get("line_count", 0)),
				int(r.get("length", 0)), int(r.get("cap", 0)), int(r.get("find_matches", 0)),
				int(r.get("find_index", 0)),
			])

		"markdown":
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			var compact = view.checkbox("demo_te_md_compact", "Compact mode", false)
			if view.button("Reset Markdown###te_md_reset", {"variant": "outline", "size": "sm"}):
				_md_text = MD_DEFAULT
			view.row_end()
			var r = view.cui_call("markdown", ["demo_te_markdown", _md_text, {"width": "fill", "compact": compact}])
			if int(r.get("task_offset", -1)) >= 0:
				var ar = view.cui_call("markdown_apply_task", [_md_text, r])
				if bool(ar.get("applied", false)):
					_md_text = str(ar["text"])
			if r.get("link") != null:
				_md_last_link = str(r["link"])
			var link_msg = _md_last_link if _md_last_link != "" else "(Click a link in the body or toggle a task checkbox)"
			view.muted("Layout height %.0f · last clicked link: %s" % [float(r.get("height", 0.0)), link_msg])

		"rich_editor":
			if view.button("Reset to initial HTML###te_re_reset", {"variant": "outline", "size": "sm"}):
				view.clear_state("demo_te_rich_editor")
			var r = view.cui_call("rich_editor", ["demo_te_rich_editor", {
				"html": RICH_DEFAULT, "height": 250, "width": 560,
				"placeholder": "Enter rich text...",
			}])
			if r.get("clicked_link") != null:
				_rich_last_link = str(r["clicked_link"])
			view.muted("Blocks %d · words %d · chars %d · HTML bytes %d · source mode %s · extended tags %s" % [
				int(r.get("block_count", 0)), int(r.get("word_count", 0)), int(r.get("char_count", 0)),
				int(r.get("html_length", 0)), str(r.get("source_mode", false)), str(r.get("has_unsupported", false)),
			])
			if _rich_last_link != "":
				view.muted("Last activated link: " + _rich_last_link)

		"diff_view":
			view.row_begin({"width": 560, "gap": 10, "align": "center", "wrap": true})
			var split_on = view.checkbox("demo_te_dv_split", "Side-by-side mode", true)
			var no_fold = view.checkbox("demo_te_dv_nofold", "No folding", false)
			if view.button("Previous###te_dv_prev", {"variant": "outline", "size": "sm"}):
				_diff_pending_jump = maxi(0, _diff_current - 1)
			if view.button("Next###te_dv_next", {"variant": "outline", "size": "sm"}):
				_diff_pending_jump = _diff_current + 1
			view.row_end()
			var opts = {
				"mode": "split" if split_on else "inline", "language": "cpp",
				"old_title": "main_old.cpp", "new_title": "main_new.cpp",
				"height": 220, "width": 560, "context": 1, "no_fold": no_fold,
			}
			if _diff_pending_jump >= 0:
				opts["goto_change"] = _diff_pending_jump
			var r = view.cui_call("diff_view", ["demo_te_diff_view", DIFF_OLD, DIFF_NEW, opts])
			_diff_pending_jump = -1
			_diff_current = int(r.get("current", -1))
			_diff_changes = int(r.get("changes", 0))
			var ri = view.cui_call("diff_view_rows", ["demo_te_diff_view", 0, 4])
			var first_desc = "No rows yet"
			var rarr: Array = ri.get("rows", [])
			if rarr.size() > 0:
				first_desc = "%s(old=%d,new=%d)" % [str(rarr[0].get("kind_name")), int(rarr[0].get("old_line")), int(rarr[0].get("new_line"))]
			view.muted("+%d -%d · hunks %d · selected %d · folded rows %d · mode %s · total rows %d" % [
				int(r.get("added", 0)), int(r.get("removed", 0)), _diff_changes, _diff_current,
				int(r.get("folds", 0)), str(r.get("mode_name", "")), int(ri.get("total", 0)),
			])
			view.muted("First row sample: " + first_desc)

		"diff_compute":
			view.row_begin({"width": 560, "gap": 10})
			var old_t = view.textarea("demo_te_dc_old", {"label": "Old text", "text": "apple\nbanana\ncherry\n", "height": 84, "width": 275})
			var new_t = view.textarea("demo_te_dc_new", {"label": "New text", "text": "apple\nblueberry\ncherry\nfig\n", "height": 84, "width": 275})
			view.row_end()
			var ig = view.checkbox("demo_te_dc_eol", "Ignore EOL differences (CUI_DIFF_IGNORE_EOL)", false)
			var r = view.cui_call("diff_compute", [old_t, new_t, {"cap": 64, "ignore_eol": ig}])
			view.secondary("Total hunks %d (%d returned in array) · +%d -%d · old lines %d new lines %d · approximate %s" % [
				int(r.get("count", 0)), int(r.get("written", 0)), int(r.get("added", 0)),
				int(r.get("removed", 0)), int(r.get("old_lines", 0)), int(r.get("new_lines", 0)),
				str(r.get("approximate", false)),
			])
			var hs: Array = r.get("hunks", [])
			for h in hs:
				view.text("old[%d, +%d)  ->  new[%d, +%d)" % [int(h["old_start"]), int(h["old_count"]), int(h["new_start"]), int(h["new_count"])], {"font": "mono", "size": 12})

		"diff_words":
			var ol = view.input("demo_te_dw_old", {"label": "Old line (old_line)", "text": "return result + 1;", "width": 560})
			var nl = view.input("demo_te_dw_new", {"label": "New line (new_line)", "text": "return result + total;", "width": 560})
			var r = view.cui_call("diff_words", [ol, nl, {"cap": 64}])
			if bool(r.get("ok", false)):
				view.muted("Word diff computed: %d old-line ranges, %d new-line ranges (pills are diff fragments)" % [int(r["old_count"]), int(r["new_count"])])
				_draw_word_segments(view, "Old line: ", ol, r["old_ranges"])
				_draw_word_segments(view, "New line: ", nl, r["new_ranges"])
			else:
				view.muted("ok=false: too few common parts or over 2000 bytes; whole-line highlight is recommended.")

		"hex_view":
			view.row_begin({"width": 560, "gap": 8, "align": "center", "wrap": true})
			if view.button("Jump to 0x00###te_hx_g0", {"variant": "outline", "size": "sm"}):
				view.cui_call("hex_view_goto", ["demo_te_hex_view", 0])
			if view.button("Jump to 0x40###te_hx_g40", {"variant": "outline", "size": "sm"}):
				view.cui_call("hex_view_goto", ["demo_te_hex_view", 64])
			if view.button("Jump to 0x80###te_hx_g80", {"variant": "outline", "size": "sm"}):
				view.cui_call("hex_view_goto", ["demo_te_hex_view", 128])
			view.muted("Click to select; type 0-9/A-F to edit bytes directly")
			view.row_end()
			var ranges = [
				{"offset": 0, "length": 8, "tone": "accent", "label": "File header magic area"},
				{"offset": 64, "length": 16, "tone": "warning", "label": "Key data segment"},
			]
			var r = view.cui_call("hex_view", ["demo_te_hex_view", _get_hex_sample(), {
				"width": 560, "height": 225, "base": "0x401000", "bytes_per_row": 16,
				"ranges": ranges, "editable": true,
			}])
			var sel: Dictionary = r.get("selection", {})
			var edited_bytes: PackedByteArray = r.get("bytes", PackedByteArray())
			var preview_hex = ""
			for i in mini(8, edited_bytes.size()):
				preview_hex += "%02X " % int(edited_bytes[i])
			view.muted("Selection start 0x%X · length %d · cursor 0x%X · bytes overwritten this frame %s · first 8 bytes: %s" % [
				int(sel.get("start", 0)), int(sel.get("length", 0)), int(sel.get("cursor", 0)),
				str(r.get("edited", false)), preview_hex,
			])

		"json_view":
			view.row_begin({"width": 560, "gap": 8, "align": "center", "wrap": true})
			if view.button("Config JSON###te_jv_p0", {"variant": "secondary" if _json_idx == 0 else "outline", "size": "sm"}):
				_json_idx = 0
			if view.button("API response JSON###te_jv_p1", {"variant": "secondary" if _json_idx == 1 else "outline", "size": "sm"}):
				_json_idx = 1
			var plain = view.checkbox("demo_te_jv_plain", "plain (no border)", false)
			view.row_end()
			var ok = view.cui_call("json_view", ["demo_te_json_view", JSON_PRESETS[_json_idx], {
				"expand_depth": 2, "max_height": 235, "plain": plain,
			}])
			var path_s = view.cui_call("json_view_selected_path", ["demo_te_json_view"])
			var val_s = view.cui_call("json_view_selected_value", ["demo_te_json_view"])
			view.text("valid=%s · path = %s" % [str(ok), str(path_s) if str(path_s) != "" else "(empty: nothing selected or root)"], {"font": "mono", "size": 12, "width": 560})
			view.text("value = %s" % (str(val_s).substr(0, 120) if str(val_s) != "" else "(empty)"), {"font": "mono", "size": 12, "width": 560})

		"textf":
			var s = view.input("demo_te_tf_in", {
				"label": "Enter text with %s / %d / 100% to test safety",
				"text": "Completion 100% · template %s and %d shown literally",
				"width": 560, "clearable": true,
			})
			view.label("textf default style output:")
			view.cui_call("textf", [s])
			view.label("Compared with text widget (supports color and size):")
			view.text(s, {"color": "accent", "size": 15, "width": 560})
			view.muted("Internally always calls cui_textf(ui, \"%s\", text), so percent format specifiers in user input are never executed.")


func _draw_word_segments(view, prefix: String, line: String, ranges_v) -> void:
	var b = line.to_utf8_buffer()
	var ranges: Array = []
	if ranges_v is Array:
		ranges = (ranges_v as Array).duplicate()
	ranges.sort_custom(func(a, b2): return int(a["start"]) < int(b2["start"]))
	view.row_begin({"width": 560, "gap": 1, "align": "center", "wrap": true})
	view.label(prefix)
	var pos = 0
	for rd in ranges:
		var st = clampi(int(rd.get("start", 0)), 0, b.size())
		var en = clampi(st + maxi(int(rd.get("length", 0)), 0), st, b.size())
		if st > pos:
			view.text(b.slice(pos, st).get_string_from_utf8(), {"font": "mono", "size": 13})
		if en > st:
			view.code(b.slice(st, en).get_string_from_utf8())
		pos = maxi(pos, en)
	if pos < b.size():
		view.text(b.slice(pos, b.size()).get_string_from_utf8(), {"font": "mono", "size": 13})
	view.row_end()


func _get_hex_sample() -> PackedByteArray:
	if _hex_sample.size() == 0:
		var header := "CUI Hex View Demo! "
		for i in header.length():
			_hex_sample.append(header.unicode_at(i) & 0xFF)
		while _hex_sample.size() < 192:
			_hex_sample.append((_hex_sample.size() * 37 + 11) & 0xFF)
	return _hex_sample
