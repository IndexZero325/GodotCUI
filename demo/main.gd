extends CuiView
## Component library documentation showcase: overview page + dedicated pages for all CUI components.
## Each page includes a breadcrumb, intro, live interactive preview, sample code, opts reference, and previous/next navigation.

const ACCENTS := ["Neutral", "Purple", "Blue", "Green", "Amber", "Orange", "Coral", "Rose"]
const FONT_SCALE_VALUES := [0.85, 1.0, 1.15, 1.3]
const FONT_SCALE_LABELS := ["85%", "100%", "115%", "130%"]
const NAV_W := 216.0
const NAV_VIEW_TOP := 152.0
const NAV_VIEW_BOTTOM := 704.0

const EXT_CATALOG_SCRIPTS: Array[String] = [
	"res://demo/cat_forms.gd",
	"res://demo/cat_menus_overlays.gd",
	"res://demo/cat_nav_chrome.gd",
	"res://demo/cat_feedback_misc.gd",
	"res://demo/cat_data_tables_trees.gd",
	"res://demo/cat_charts.gd",
	"res://demo/cat_text_editors.gd",
	"res://demo/cat_devtools.gd",
	"res://demo/cat_nodes_board_dock.gd",
	"res://demo/cat_inspector_props_log.gd",
	"res://demo/cat_ai_chat_media.gd",
	"res://demo/cat_motion_decor_custom.gd",
	"res://demo/cat_schedules_calendars.gd",
]

var CATALOG: Array = [
	{
		"category": "Layout",
		"items": [
			{"id": "column", "title": "Column", "method": "column_begin", "brief": "Stacks child components vertically"},
			{"id": "row", "title": "Row", "method": "row_begin", "brief": "Horizontal layout with wrapping"},
			{"id": "box", "title": "Box", "method": "box_begin", "brief": "Direction, background, radius, and shadow cards"},
			{"id": "scroll", "title": "Scroll", "method": "scroll_begin", "brief": "Vertical and horizontal scroll containers"},
			{"id": "spacer", "title": "Spacer", "method": "spacer", "brief": "Absorbs remaining main-axis space"},
			{"id": "gap", "title": "Gap", "method": "gap", "brief": "Precise local spacing control"},
			{"id": "separator", "title": "Separator", "method": "separator", "brief": "Horizontal or vertical content divider"},
		],
	},
	{
		"category": "Typography",
		"items": [
			{"id": "text", "title": "Text", "method": "text", "brief": "Font family, size, color, and alignment"},
			{"id": "heading", "title": "Heading", "method": "heading", "brief": "Heading levels 1..4"},
			{"id": "label", "title": "Label", "method": "label", "brief": "Medium-weight label text"},
			{"id": "secondary", "title": "Secondary", "method": "secondary", "brief": "Secondary descriptive text"},
			{"id": "muted", "title": "Muted", "method": "muted", "brief": "Small muted auxiliary text"},
			{"id": "code", "title": "Code", "method": "code", "brief": "Monospace inline pill style"},
			{"id": "link", "title": "Link", "method": "link", "brief": "Clickable link text"},
		],
	},
	{
		"category": "Actions & Feedback",
		"items": [
			{"id": "button", "title": "Button", "method": "button", "brief": "Variants, sizes, icons, and states"},
			{"id": "icon_button", "title": "Icon button", "method": "icon_button", "brief": "Compact icon-only action button"},
			{"id": "badge", "title": "Badge", "method": "badge", "brief": "Tones, status dot, and solid tag"},
			{"id": "progress", "title": "Progress", "method": "progress", "brief": "Determinate and indeterminate progress feedback"},
		],
	},
	{
		"category": "Form Controls",
		"items": [
			{"id": "checkbox", "title": "Checkbox", "method": "checkbox", "brief": "Checked, indeterminate, and description states"},
			{"id": "toggle", "title": "Toggle", "method": "toggle", "brief": "Instantly switches boolean state"},
			{"id": "slider", "title": "Slider", "method": "slider", "brief": "Continuous or stepped values with formatting"},
			{"id": "select", "title": "Select", "method": "select", "brief": "Basic, icon, and searchable dropdowns"},
			{"id": "input", "title": "Input", "method": "input", "brief": "Prefix/suffix, password, error states, and more"},
			{"id": "textarea", "title": "Textarea", "method": "textarea", "brief": "Multi-line editing and Ctrl+Enter"},
			{"id": "search", "title": "Search", "method": "search", "brief": "Built-in search icon and clear button"},
		],
	},
	{
		"category": "Images & Media",
		"items": [
			{"id": "image", "title": "Image", "method": "image", "brief": "Corner radius, size, and tint color"},
			{"id": "image_viewer", "title": "Image viewer", "method": "image_viewer", "brief": "Zoom, pan, and checkerboard background"},
			{"id": "subviewport", "title": "SubViewport", "method": "subviewport", "brief": "Embed a Godot SubViewport into CUI layout with direct interaction"},
			{"id": "signature_pad", "title": "Signature pad", "method": "signature_pad", "brief": "Capture and read handwritten strokes"},
		],
	},
	{
		"category": "Date, Emoji & Terminal",
		"items": [
			{"id": "calendar", "title": "Calendar", "method": "calendar", "brief": "Month view with Chinese and English locales"},
			{"id": "date_picker", "title": "Date picker", "method": "date_picker", "brief": "Pick a date from a popup calendar"},
			{"id": "emoji", "title": "Emoji", "method": "emoji", "brief": "System color emoji rendering"},
			{"id": "emoji_picker", "title": "Emoji picker", "method": "emoji_picker", "brief": "Search, skin tones, and recently used"},
			{"id": "terminal", "title": "Terminal", "method": "terminal", "brief": "ANSI output and command interaction"},
		],
	},
	{
		"category": "System Integration",
		"items": [
			{"id": "dropzone", "title": "Dropzone", "method": "dropzone", "brief": "Drag-and-drop receiving, filtering, and simulated drops"},
			{"id": "file_dialog", "title": "File dialog", "method": "open_file_dialog", "brief": "Native OS open and save dialogs"},
			{"id": "title_bar", "title": "Title bar", "method": "title_bar_begin", "brief": "Pure CUI title bar container for custom buttons"},
			{"id": "accessibility", "title": "Accessibility", "method": "get_accessibility_snapshot", "brief": "Semantic snapshots and AccessKit bridge"},
		],
	},
]

const DOCS := {
	"column": {
		"intro": "column_begin / column_end create a vertical layout container whose children are arranged top to bottom. Columns stretch children along the cross axis by default (STRETCH); override with align: start / center / end and control main-axis alignment and distribution with justify. All begin/end calls must be paired inside frame_callback; any missing end is safely closed automatically at the end of the frame.",
		"code": "column_begin({ \"width\": \"fill\", \"gap\": 12, \"pad\": 16, \"align\": \"start\" })\nheading(\"Panel Title\", 3)\ntext(\"First paragraph of description text\", { \"width\": \"fill\" })\nrow_begin({ \"gap\": 8 })\nbutton(\"OK\", { \"variant\": \"primary\" })\nbutton(\"Cancel\", { \"variant\": \"ghost\" })\nrow_end()\ncolumn_end()",
		"opts": [
			["width / height", "Size rules: point number, \"fill\" to fill, \"fit\" for content, or \"50%\" of parent"],
			["gap / pad", "Child spacing and padding (in points); supports pad_x / pad_y / pad_top for specific sides"],
			["align", "Cross-axis alignment: \"start\" / \"center\" / \"end\" / \"stretch\" / \"baseline\""],
			["justify", "Main-axis distribution: \"start\" / \"center\" / \"end\" / \"between\" / \"around\""],
			["columns", "Column count for multi-column grid layout; use with min_column_width"],
			["method: column_end", "Closes the block opened by column_begin; unclosed blocks are auto-closed at frame end"],
		],
	},
	"row": {
		"intro": "row_begin / row_end create a horizontal layout container whose children are arranged left to right (or along direction). Rows vertically center children on the cross axis by default, making them ideal for toolbars, button groups, and form rows. With wrap enabled, overflowing children wrap to the next line automatically; justify: \"between\" creates a space-between toolbar.",
		"code": "row_begin({ \"width\": \"fill\", \"gap\": 10, \"align\": \"center\", \"wrap\": true })\nbadge(\"Healthy\", { \"tone\": \"success\", \"dot\": true })\nspacer()\nbutton(\"Refresh\", { \"variant\": \"outline\", \"icon\": \"refresh\" })\nbutton(\"New\", { \"variant\": \"primary\", \"icon\": \"plus\" })\nrow_end()",
		"opts": [
			["width / height", "Row width and height; when height is fixed, align controls vertical alignment of children"],
			["align", "Vertical cross-axis alignment: defaults to center; can be start / end / stretch / baseline"],
			["justify", "Horizontal main-axis alignment: start / center / end / between / around"],
			["wrap", "When true, children exceeding container width wrap to the next line; great for tag clouds and button groups"],
			["gap / pad", "Horizontal spacing is set by gap; inner padding is set by pad or pad_x / pad_y"],
		],
	},
	"box": {
		"intro": "box_begin / box_end is the most general layout container. Use dir to choose row or column direction, with support for background color, border, corner radius, shadow elevation, and opacity. It is the building block for cards, preview panels, colored tag backdrops, and floating surfaces. bg and border_color accept either semantic token strings or Godot Color values.",
		"code": "box_begin({\n  \"dir\": \"column\", \"bg\": \"surface\", \"border\": 1.0,\n  \"border_color\": \"border\", \"radius\": 12, \"elevation\": 2,\n  \"pad\": 18, \"gap\": 8, \"width\": \"fill\"\n})\nheading(\"Card Title\", 3)\nsecondary(\"Card container with a thin border and soft shadow\")\nbox_end()",
		"opts": [
			["dir", "Box main-axis direction: \"row\" or \"column\" (column_begin is equivalent to dir=column)"],
			["bg / border_color", "Background and border colors: token strings (such as \"surface\", \"border\", \"accent\") or Color"],
			["border / radius", "Numeric border width (e.g. 1.0) and corner radius; use radius_tl/tr/br/bl to set individual corners"],
			["elevation", "Shadow elevation level 0..3; higher values cast stronger shadows, suitable for overlays and featured cards"],
			["clip / opacity", "When clip is true, child content outside the corner radius is clipped; opacity sets overall opacity 0..1"],
			["min/max size", "min_width / max_width / min_height / max_height constrain the box size bounds"],
		],
	},
	"scroll": {
		"intro": "scroll_begin / scroll_end create a scroll region with smooth scrolling and floating scrollbars, saving scroll position per id. It scrolls vertically by default; set horizontal: true for horizontal scrolling. Scrollbars appear automatically when child content exceeds the viewport, with mouse wheel and trackpad support. Both the right content area and the left sidebar on this page use it, with a separate scroll id per doc page (page_scroll_<id>) so each page remembers its position and new pages start at the top.",
		"code": "scroll_begin({ \"id\": \"list_scroll\", \"height\": 200, \"width\": \"fill\", \"pad\": 8, \"gap\": 6 })\ncolumn_begin({ \"width\": \"fill\", \"gap\": 6 })\nfor i in 20:\n    button(\"Item %d\" % i, { \"variant\": \"ghost\", \"width\": \"fill\" })\ncolumn_end()\nscroll_end()",
		"opts": [
			["id", "Unique identifier for the scroll region; the same id preserves scroll offset across frames while different pages stay independent"],
			["horizontal", "When true, scrolls horizontally (requires an inner row or fixed-width content wider than the viewport)"],
			["width / height", "Viewport size of the scroll area: typically width: \"fill\" and height set to fixed points or \"fill\""],
			["pad / gap", "Inner padding and child spacing of the scroll container"],
			["fade_edges / fade_color", "Enable edge fade masks; fade_color sets the color token blended into the mask edges"],
		],
	},
	"spacer": {
		"intro": "spacer() is a parameterless flexible spacer node that absorbs remaining space along the parent container's main axis. Inside a row it expands horizontally, pushing content on either side to the left and right edges; inside a column it expands vertically, separating top and bottom content (the parent needs definite spare height). Typical uses include splitting toolbar sections and aligning bottom action bars.",
		"code": "row_begin({ \"width\": \"fill\", \"align\": \"center\" })\nlabel(\"Left Title\")\nspacer()  # Absorbs all remaining width in the middle\nbutton(\"Right Action\", { \"variant\": \"primary\" })\nrow_end()",
		"opts": [
			["args (none)", "spacer() takes no opts or size arguments and automatically fills remaining space along the parent's main axis"],
			["Layout context", "Behaves as flexible horizontal width inside row_begin and flexible vertical height inside column_begin"],
			["Related methods", "Use gap(size) for fixed spacing; give the parent container height: \"fill\" or a fixed height to distribute spare height"],
		],
	},
	"gap": {
		"intro": "gap(size) inserts a fixed-size spacer node to add precise extra spacing between two adjacent components. It picks the spacing direction from the parent container: a horizontal gap of width size in a row, and a vertical gap of height size in a column. Compared to changing the container's gap property, it is ideal for fine-tuning local spacing between specific neighbors.",
		"code": "row_begin({ \"align\": \"center\" })\nbutton(\"Compact\")\ngap(4)\nbutton(\"4px gap\")\ngap(24)\nbutton(\"24px extra before me\")\nrow_end()",
		"opts": [
			["arg size (float)", "Spacer size in points: width inside a row, height inside a column"],
			["Vs. container gap", "A container's opts gap applies uniformly to all adjacent children, while gap(size) inserts a one-off gap at one position"],
			["Usage tip", "Use gap(8) for small sub-group spacing and gap(32) to separate larger functional groups"],
		],
	},
	"separator": {
		"intro": "separator() draws a thin divider using the theme border color, adapting its orientation to the parent container: a horizontal line spanning full width in a column, and a 1px vertical line spanning full height in a row. Commonly used to divide document sections, form groups, dropdowns, or toolbars with consistent visual separation and zero arguments.",
		"code": "column_begin({ \"width\": \"fill\", \"gap\": 10 })\nlabel(\"Basic Info\")\nseparator()\ntext(\"Username and email settings...\", { \"width\": \"fill\" })\nrow_begin({ \"gap\": 10, \"align\": \"center\", \"height\": 32 })\nlabel(\"Left Pane\")\nseparator()\nlabel(\"Right Pane (vertical divider)\")\nrow_end()\ncolumn_end()",
		"opts": [
			["args (none)", "separator() takes no opts; color uses the theme BORDER token and switches with light/dark themes"],
			["Adaptive direction", "Width fill and thickness 1px inside a column parent; width 1px and height fill inside a row parent"],
			["Usage tip", "Pair with container gap for breathing room so lines do not touch text; set a fixed row height when used inside a row"],
		],
	},
	"text": {
		"intro": "text(text, opts) is the most flexible body text component, supporting four font roles (body / medium / display / mono), custom font size, color tokens or Color, line height, alignment, and tabular figures. Wrapping is enabled by default: with width: \"fill\" paragraphs wrap naturally within the container width. With nowrap: true text truncates to an ellipsis on one line, with full text available on hover.",
		"code": "text(\"A paragraph of body text with automatic word wrapping enabled.\", { \"font\": \"body\", \"size\": 14, \"width\": \"fill\", \"line_height\": 1.5 })\ntext(\"Accent colored title text\", { \"font\": \"medium\", \"size\": 18, \"color\": \"accent\" })\ntext(\"001,234.50\", { \"tabular\": true, \"align\": \"end\", \"width\": \"fill\" })\ntext(\"This text is constrained to a fixed width...\", { \"width\": 180, \"nowrap\": true })",
		"opts": [
			["font", "Font role: \"body\" / \"medium\" / \"display\" / \"mono\""],
			["size / line_height", "Font size in points (defaults to theme body size) and line-height multiplier (e.g. 1.5)"],
			["color", "Text color: semantic token (such as \"accent\", \"text_secondary\") or Godot Color"],
			["align", "Text alignment: \"start\" / \"left\" / \"center\" / \"right\" / \"end\""],
			["width / nowrap", "Same width rules as containers; when nowrap is true text stays on one line, ellipsizes overflow, and shows full text on hover"],
			["tabular", "Enable tabular figures for aligned numbers, ideal for live values, timers, and tables"],
		],
	},
	"heading": {
		"intro": "heading(text, level) renders headings at levels 1..4 using the theme's heading font size and line height, automatically using the display font role at level >= 3 or larger sizes. It fits page titles, section titles, and card subtitles. Note that level is a positional argument, not an opts dictionary.",
		"code": "heading(\"Level 1 Page Title\", 1)\nheading(\"Level 2 Section Title\", 2)\nheading(\"Level 3 Subsection Title\", 3)\nheading(\"Level 4 Card Title\", 4)",
		"opts": [
			["arg level (int)", "Heading level 1..4 (default 2); out-of-range values are clamped by CUI to 1..4"],
			["Style source", "Font size, font role, and line height come from the active CUI theme and scale with global font_scale"],
			["Hierarchy tip", "Use one level-1 heading as each doc page header; use label or level-3 headings for preview/code/opts sections"],
		],
	},
	"label": {
		"intro": "label(text) outputs body-sized text at medium weight (MEDIUM), commonly used for subsection titles, field names, group headings, and short phrases needing slightly more emphasis than body text. It takes no opts dictionary, has a minimal API, and sizes with the parent's default alignment rules. Use text() when you need custom color, size, or alignment.",
		"code": "column_begin({ \"gap\": 8, \"width\": \"fill\" })\nlabel(\"Account Info (medium-weight label)\")\nseparator()\nrow_begin({ \"gap\": 12, \"align\": \"center\" })\nlabel(\"Email Address\")\nsecondary(\"name@example.com\")\nrow_end()\ncolumn_end()",
		"opts": [
			["arg text (String)", "Text to display, with fallback font support for non-Latin scripts"],
			["Style details", "Always uses CUI_FONT_MEDIUM and theme body size with FOREGROUND foreground color"],
			["Related components", "Use secondary() for softer color, muted() for small helper text, and text() for custom styling options"],
		],
	},
	"secondary": {
		"intro": "secondary(text) renders descriptive text in the secondary color (TEXT_SECONDARY), suited for subtitles under headings, field help text, and metadata where you want clear hierarchy without shrinking font size. Contrast adapts automatically to coordinated values in both light and dark themes.",
		"code": "heading(\"Profile\", 2)\nsecondary(\"This information is visible to your team members and can be changed anytime.\")\nrow_begin({ \"gap\": 8 })\nlabel(\"Synced\")\nsecondary(\"· 2 minutes ago\")\nrow_end()",
		"opts": [
			["arg text (String)", "Description text to display; does not accept an opts dictionary"],
			["Color semantics", "Uses the theme TEXT_SECONDARY token automatically: softer than primary text while staying readable"],
			["Vs. muted", "secondary stays near body size for body-level subtitles; muted is smaller and lower emphasis"],
		],
	},
	"muted": {
		"intro": "muted(text) renders small low-emphasis text (TEXT_MUTED plus a smaller font size), ideal for footnotes, timestamps, shortcut annotations, copyright notices, subtle hints, and secondary status bar metrics. Its low visual weight on neutral backgrounds keeps primary actions and information prominent.",
		"code": "row_begin({ \"gap\": 12, \"align\": \"center\" })\nlabel(\"Save Changes\")\nmuted(\"Shortcut Ctrl+S · Autosave enabled\")\nrow_end()",
		"opts": [
			["arg text (String)", "Auxiliary helper text; takes no opts parameter"],
			["Visual hierarchy", "Uses the TEXT_MUTED token and a smaller font size for unobtrusive supporting information"],
			["Bottom status bar", "Runtime metrics and last-event messages in this demo's bottom status bar all use muted()"],
		],
	},
	"code": {
		"intro": "code(text) renders inline code as a small rounded pill in the MONO monospace font. It is a single-line, non-stretching component (self_align does not stretch with the parent), suited for marking method names, variables, and short snippets next to text or buttons. For multi-line code blocks, wrap a font: \"mono\", width: \"fill\" text inside a bordered box (as used in the sample code block below on this page).",
		"code": "row_begin({ \"gap\": 8, \"align\": \"center\", \"wrap\": true })\ntext(\"Call\")\ncode(\"CuiView::button()\")\ntext(\"with an opts dictionary, e.g.\")\ncode(\"{\\\"variant\\\": \\\"primary\\\"}\")\nrow_end()",
		"opts": [
			["arg text (String)", "Inline code string; rendered on a single line without wrapping"],
			["Style details", "MONO font + ACTIVE rounded background + 6x2 padding; width fits the text content"],
			["Multi-line code block", "Wrap text(code_str, {\"font\": \"mono\", \"size\": 12, \"width\": \"fill\"}) inside box_begin with bg/border/radius/pad"],
		],
	},
	"link": {
		"intro": "link(text) renders link text in the theme accent color with an underline on hover, returning true when clicked. Compared with button(variant=\"link\"), it is lighter and sits directly inline in text flow, making it ideal for reference links or navigation entry points in docs. Business actions on click are handled entirely by script code checking its return value.",
		"code": "row_begin({ \"gap\": 6, \"align\": \"center\" })\ntext(\"Need help? See\")\nif link(\"FAQ and Troubleshooting\"):\n    last_event = \"User clicked the FAQ link\"\nrow_end()",
		"opts": [
			["Returns bool", "Returns true on frames when clicked, false otherwise"],
			["arg text (String)", "Link label; takes no opts parameter"],
			["Interaction feedback", "Built-in pointing-hand cursor, hover feedback, and focusable state (CUI_IF_FOCUSABLE)"],
		],
	},
}

const DOCS_B := {
	"button": {
		"intro": "button(text, opts) is the most common action component and returns true on the frame it is clicked. It offers 7 visual variants, three sizes (sm/md/lg), left and right icons, shortcut hints, a loading spinner, disabled and selected states. A button's internal CUI id is derived from its text (use the \"Visible text###unique_id\" suffix to distinguish same-label buttons without changing the visible text).",
		"code": "if button(\"Save\", { \"variant\": \"primary\", \"icon\": \"check\", \"shortcut\": \"Ctrl S\" }):\n    save_document()\nbutton(\"Delete\", { \"variant\": \"danger\", \"icon\": \"trash\" })\nbutton(\"Loading...\", { \"variant\": \"secondary\", \"loading\": true })\nbutton(\"Full-width outline\", { \"variant\": \"outline\", \"width\": \"fill\" })",
		"opts": [
			["variant", "\"default\" / \"secondary\" / \"primary\" / \"outline\" / \"ghost\" / \"danger\" / \"link\""],
			["size", "Button size presets: \"sm\" compact / \"md\" default / \"lg\" roomy"],
			["icon / icon_right", "Left and right icon names (such as \"sparkles\", \"arrow_right\")"],
			["shortcut / tooltip", "Shortcut hint text at the trailing edge (e.g. \"Ctrl S\") and tooltip text shown on hover"],
			["loading / disabled", "loading shows a spinner and ignores clicks; disabled blocks interaction and reduces opacity"],
			["selected / full_width", "selected shows selected highlight; full_width is equivalent to filling parent width"],
			["width / color / tooltip", "width accepts a number, \"fill\", or \"fit\"; color sets custom foreground color; tooltip is hover text"],
			["signal: toggled etc.", "Buttons report clicks via a true return value; focused buttons also trigger with Enter/Space"],
		],
	},
	"icon_button": {
		"intro": "icon_button(icon, opts) is a square icon button whose width equals its control height; opts are identical to button (usually without text). It suits compact toolbar actions like refresh, settings, close, and favorite. Its internal id is computed from icon and tooltip together, so give distinct tooltips to multiple buttons using the same icon in the same container.",
		"code": "row_begin({ \"gap\": 8, \"align\": \"center\" })\nif icon_button(\"heart\", { \"variant\": \"ghost\", \"tooltip\": \"Like\" }):\n    likes += 1\nicon_button(\"settings\", { \"variant\": \"outline\", \"tooltip\": \"Settings\" })\nicon_button(\"trash\", { \"variant\": \"ghost\", \"tooltip\": \"Delete\" })\nrow_end()",
		"opts": [
			["icon (first arg)", "Built-in friendly icon names: check / x / plus / search / settings / heart / star / sun / moon, etc."],
			["variant", "Same 7 variants as button; defaults to ghost when variant is omitted"],
			["size", "\"sm\" / \"md\" / \"lg\"; controls the button's square side length"],
			["tooltip", "Hover text; also feeds into the internal id, so use distinct values within a button group"],
			["selected / disabled", "selected shows active highlight (common for toggle icon buttons); disabled turns off interaction"],
		],
	},
	"badge": {
		"intro": "badge(text, opts) is a compact status or category tag with 9 semantic tones (neutral, info, success, warning, danger, violet, teal, rose, accent). dot adds a small status dot before the text, solid switches to a high-contrast filled background, and icon adds a small icon. It is not clickable and suits status labels, counts, tags, and version badges.",
		"code": "row_begin({ \"gap\": 8, \"wrap\": true })\nbadge(\"Running\", { \"tone\": \"success\", \"dot\": true })\nbadge(\"New Feature\", { \"tone\": \"accent\", \"solid\": true })\nbadge(\"v2.4.0\", { \"tone\": \"info\", \"icon\": \"sparkles\" })\nbadge(\"Critical\", { \"tone\": \"danger\", \"size\": \"sm\" })\nrow_end()",
		"opts": [
			["tone", "neutral / info / success / warning / danger / violet / teal / rose / accent"],
			["dot", "When true, shows a colored dot before the text, commonly used for online/offline/alert status"],
			["solid", "When true, uses a solid high-saturation background with inverted text color"],
			["icon", "Shows a built-in icon before the text (can be combined with dot)"],
			["size", "Badge size: \"sm\" height 20 / default \"md\" height 22 / \"lg\" height 26 points"],
		],
	},
	"progress": {
		"intro": "progress(value, opts) draws a progress bar for values in 0..1 (clamped automatically out of range). It supports a title label with show_value percentage on the right, semantic tone colors, custom height, pixel-style dither texture, and a back-and-forth indeterminate animation for tasks of unknown duration. value is typically driven by a state variable or slider.",
		"code": "progress(0.65, { \"label\": \"Downloading assets\", \"show_value\": true, \"tone\": \"accent\" })\nprogress(0.0, { \"indeterminate\": true, \"label\": \"Connecting to server...\", \"tone\": \"info\" })\nprogress(1.0, { \"tone\": \"success\", \"height\": 6.0 })",
		"opts": [
			["indeterminate", "When true, ignores value and plays an indeterminate progress animation, suited for waiting states"],
			["tone", "Progress bar color semantics: neutral / accent / info / success / warning / danger, etc."],
			["label / show_value", "Progress caption on the left; show_value displays the current percentage on the right"],
			["height / width", "Track height in points (defaults to theme height) and overall width (e.g. \"fill\")"],
			["dither", "Enables an ordered-dither fill texture for a retro or pixel-art progress effect"],
		],
	},
	"checkbox": {
		"intro": "checkbox(id, label, default_value, opts) is a stateful checkbox that returns the current checked boolean and emits toggled on change. default_value applies only when the id is first created; afterwards CuiView persists state internally by id. It supports indeterminate state (ideal for select-all or partially selected groups), helper description text, and disabled state.",
		"code": "var enabled := checkbox(\"opt_feature\", \"Enable live preview\", true, {\n    \"description\": \"Re-renders the view immediately when parameters change\"\n})\ncheckbox(\"opt_all\", \"Partially selected (indeterminate)\", false, { \"indeterminate\": true })\ncheckbox(\"opt_lock\", \"Locked option\", true, { \"disabled\": true })",
		"opts": [
			["description", "Secondary helper text below or beside the checkbox explaining the option"],
			["indeterminate", "Shows a half-checked dash indicator without changing the returned bool value itself"],
			["disabled", "Disables mouse/keyboard interaction and reduces visual opacity"],
			["default_value (arg)", "3rd positional argument: applies only on first creation of this id; use clear_state(id) to reset"],
			["signal: toggled", "Emits toggled(id, pressed) when state changes"],
		],
	},
	"toggle": {
		"intro": "toggle(id, label, default_value, opts) is a sliding switch for boolean settings that take effect immediately (such as notifications, dark mode, or autosave). Usage, return value, and state persistence match checkbox; visually it is a track with a round thumb, supporting description text and disabled state.",
		"code": "var notify_on := toggle(\"set_notify\", \"Push notifications\", true, {\n    \"description\": \"Receive desktop and sound alerts when enabled\"\n})\ntoggle(\"set_offline\", \"Offline mode (disabled)\", false, { \"disabled\": true })",
		"opts": [
			["description", "Supplementary helper text shown below the toggle"],
			["disabled", "Prevents toggling and dims the control"],
			["default_value (arg)", "Initial boolean state when the id is first created; maintained across frames by internal bool_state"],
			["signal: toggled", "Emits toggled(id, pressed) after switching; return value is the latest state"],
		],
	},
	"slider": {
		"intro": "slider(id, label, min_value, max_value, default_value, opts) is a numeric slider returning the current float value and emitting slider_changed(id, value) while dragged. It supports step increments, live value display via show_value, and a custom single-float format (only one %f / %e / %g conversion is allowed, such as \"%.1f\" or \"%.2f\"). Reversed or degenerate bounds are normalized automatically, keeping the return value finite and within [min, max].",
		"code": "var vol := slider(\"audio_vol\", \"Volume\", 0.0, 100.0, 65.0, {\n    \"step\": 1.0, \"show_value\": true, \"width\": \"fill\"\n})\nvar opacity := slider(\"fx_alpha\", \"Opacity\", 0.0, 1.0, 0.8, {\n    \"step\": 0.05, \"show_value\": true, \"format\": \"%.2f\"\n})",
		"opts": [
			["step", "Snap step size while dragging; 0 means continuous with no stepping"],
			["show_value", "Displays the current numeric value to the right of the slider"],
			["format", "printf float format accepting a single %f / %e / %g (precision <= 9); invalid formats fall back to \"%.0f\""],
			["width / disabled", "Slider width (e.g. \"fill\") and disabled flag"],
			["signal: slider_changed", "Emits slider_changed(id, value) when the value changes; returns current float value"],
		],
	},
	"select": {
		"intro": "select(id, items, default_index, opts) is a dropdown selector returning the selected index int and emitting selection_changed(id, index) on change. It supports a field label, placeholder text, searchable filtering, an icons array parallel to items, and disabled state. The popup list is drawn inside the CUI canvas as an overlay, so leave enough space below it.",
		"code": "var idx := select(\"quality\", PackedStringArray([\"Low\", \"Medium\", \"High\"]), 1, {\n    \"label\": \"Render Quality\", \"width\": 220\n})\nselect(\"city\", cities, 0, { \"searchable\": true, \"placeholder\": \"Search cities...\" })\nselect(\"align\", labels, 0, { \"icons\": [\"star\", \"heart\", \"sun\"] })",
		"opts": [
			["label / placeholder", "Field label above the control and placeholder text when nothing is selected"],
			["searchable", "Adds a search input at the top of the popup to filter options by text"],
			["icons", "Icon name array parallel to items (Array or PackedStringArray); empty strings are allowed as placeholders"],
			["width / disabled", "Dropdown width (e.g. 240 or \"fill\") and disabled state"],
			["signal: selection_changed", "Emits selection_changed(id, index) when selection changes; returns the selected index"],
		],
	},
	"input": {
		"intro": "input(id, opts) is a full-featured single-line input supporting a field label, leading icon, bottom hint, error message, prefix/suffix, badge, password masking, one-click clear, read-only, and disabled states. Text content is stored in a CuiView buffer keyed by id (opts text is only the initial value when the buffer is first created), with built-in Godot IME support including CJK input and preedit cursor positioning.",
		"code": "var name := input(\"user_name\", {\n    \"label\": \"Username\", \"placeholder\": \"Enter username...\", \"icon\": \"user\",\n    \"hint\": \"Supports IME input\", \"clearable\": true, \"width\": \"fill\"\n})\nvar pwd := input(\"user_pwd\", { \"password\": true, \"label\": \"Password\", \"icon\": \"lock\" })\nvar email := input(\"user_email\", { \"error\": \"Invalid email format\" })",
		"opts": [
			["label / placeholder / hint", "Field label, empty-state placeholder, and muted help text at the bottom"],
			["icon / prefix / suffix", "Leading icon, fixed text prefix (e.g. \"https://\"), and suffix (e.g. \".com\")"],
			["error", "When non-empty, switches to a red error border and shows error text below (takes precedence over hint)"],
			["badge / badge_tone", "Embedded badge text and badge tone inside the input (e.g. \"NEW\" with tone \"accent\")"],
			["password / clearable", "password masks characters (and keeps value empty in accessibility snapshots); clearable shows a clear button"],
			["max_length / text", "Max UTF-8 byte length (1..1048576, applied on buffer creation); initial text"],
			["read_only / disabled / autofocus / size", "Read-only, disabled, request Godot focus to activate IME, and size preset \"sm\"/\"md\"/\"lg\""],
			["width / height", "Input width and explicit height (height in points)"],
			["Signals text_changed / text_submitted", "Emit text_changed(id, text) on edits and text_submitted(id, text) on Enter"],
		],
	},
	"textarea": {
		"intro": "textarea(id, opts) is a multi-line text editor sharing most opts and the internal text buffer mechanism with input, suited for bios, notes, log annotations, and code snippets. Height is specified in points (negative fills available height), with CJK line wrapping and internal scrolling. Press Ctrl+Enter to emit text_submitted; plain Enter inserts a newline.",
		"code": "var bio := textarea(\"profile_bio\", {\n    \"label\": \"Bio\", \"placeholder\": \"Tell us about yourself...\",\n    \"text\": \"Multi-line editing example in CUI.\\nSupports wrapping and scrolling.\",\n    \"height\": 120, \"width\": \"fill\", \"hint\": \"Press Ctrl+Enter to submit\"\n})",
		"opts": [
			["height / width", "Textarea height in points (negative fills available space) and width"],
			["label / placeholder / hint / error", "Same label, placeholder, hint, and error text options as input"],
			["text / max_length", "Initial text and maximum UTF-8 byte length"],
			["disabled / read_only", "Disable editing or set to read-only viewing"],
			["signal: text_submitted", "Emits text_submitted(id, text) on Ctrl+Enter; regular typing emits text_changed"],
		],
	},
	"search": {
		"intro": "search(id, opts) is a dedicated search field with the same opts as input, except CUI forces a leading magnifier icon and a trailing clear button (so icon / clearable have no effect). When placeholder is empty it defaults to \"Search\". The component filter box at the top of the left sidebar in this demo is a live search driving the list.",
		"code": "var query := search(\"doc_search\", {\n    \"label\": \"Search Docs\", \"placeholder\": \"Type a component name or keyword...\",\n    \"width\": \"fill\"\n})\n# query returns the latest text every frame and can directly filter the list\nvar results := catalog_items.filter(func(s): return s.contains(query))",
		"opts": [
			["placeholder / label / hint", "Defaults to placeholder \"Search\"; label field title and hint helper text are supported"],
			["icon / clearable (fixed)", "Search icon and clear button are forced on by CUI; passing these keys does not change appearance"],
			["width / height / size", "Width, height in points, and size preset"],
			["disabled / read_only / max_length", "Disabled, read-only, and max byte length limits"],
			["signal: text_changed", "Emits text_changed(id, text) immediately on each input change"],
		],
	},
}

const DOCS_C := {
	"subviewport": {
		"intro": "subviewport(id, viewport, opts) draws any Godot SubViewport into the CUI software draw list as a native leaf component (participating in CUI layout, scrolling, clipping, corner radius, and rounded backgrounds) and forwards mouse movement, clicks, drags (with capture continuing outside the slot), wheel, trackpad gestures, and keyboard events into the SubViewport in real time. It reuses the CUI image texture handle pool keyed by cache_key to update pixels in place, and wakes CUI frame refreshes while actively submitted so animated content updates without external Timer nodes or custom _process hooks.",
		"code": "var sv := SubViewport.new()\nsv.size = Vector2i(640, 360)\nadd_child(sv)\n# Add any Godot 3D or UI nodes into sv...\nvar r = subviewport(\"my_view\", sv, { \"width\": 640, \"height\": 360, \"radius\": 10 })\n# r returns {rect, content_rect, hovered, focused, size, valid}",
		"opts": [
			["args[1] (viewport)", "Godot SubViewport object; component switches update_mode to UPDATE_ALWAYS by default so CPU readback gets fresh frames (restored automatically on removal/stop)"],
			["width / height", "Width and height in CUI layout (cui_size rules); defaults to width = \"fill\" and height = SubViewport pixel height"],
			["fit", "\"stretch\" (default stretch to fill) / \"contain\" (fit whole view with letterboxing) / \"cover\" (crop to fill); mouse and drag coordinates map precisely via the same rect and UV"],
			["interactive", "bool, default true: forwards mouse/keyboard/wheel to the SubViewport and consumes matching CUI wheel/key input; false draws a non-interactive image leaf with no CUI interaction or focus stealing, letting mouse and wheel pass through to underlying CUI"],
			["auto_refresh / refresh_interval", "auto_refresh defaults to true, driving CUI frame updates to refresh pixels while on page; refresh_interval (seconds) > 0 throttles readback to save resources"],
			["radius / tint", "Image corner radius in points (default 0) and tint (Color or color token), handled natively by the CUI software rasterizer"],
			["hidpi", "bool, default true: sizes the SubViewport pixel buffer to CUI slot logical size x scale factor and disables size_2d_override stretching for crisp 1:1 physical pixel rendering of textures and fonts; false keeps original SubViewport pixel size. Original size is restored when toggled or released"],
			["Focus rules", "Clicking inside an interactive slot gives keyboard input to the SubViewport and clears CUI text focus; clicking outside or view focus loss returns keyboard input to CUI"],
			["Return value", "Dictionary: {rect, content_rect, hovered (clip-aware in CUI), focused, size, valid}"],
		],
	},
	"image": {
		"intro": "image(source, opts) draws a static image from a Godot Image object or a res:// / user:// path string. Images are converted to RGBA8 internally and their texture handles cached, reusing handles across frames for the same source (or cache_key) without rebuilding per frame. Supports corner radius, custom display size, and tint color.",
		"code": "image(demo_img, { \"width\": 360, \"height\": 225, \"radius\": 12 })\nimage(demo_img, { \"width\": 180, \"height\": 112, \"radius\": 16, \"tint\": Color(1.0, 0.8, 0.9) })\n# Refresh pixels in place after modifying the Image:\n# image(demo_img, { \"refresh\": true })",
		"opts": [
			["width / height", "Display size (number / \"fill\" / \"fit\", etc.); defaults to point size matching image pixel dimensions"],
			["radius", "Corner radius in points, default 0"],
			["tint", "Tint color (Color or color token); image is untinted when omitted"],
			["cache_key / refresh", "Non-empty cache_key shares cache entries across different Image instances; refresh updates texture pixels in place"],
			["clear_image_cache()", "Explicitly destroys and clears cached image texture handles; handle lifetime is tied to the CUI context"],
			["Lifecycle", "Old handles are released automatically on font restarts (such as toggling use_godot_fonts) and lazily rebuilt next frame from the cached Image"],
		],
	},
	"image_viewer": {
		"intro": "image_viewer(id, source, opts) is a zoomable, pannable image viewer with a built-in floating zoom toolbar. It supports wheel zoom, drag-to-pan, and double-click to toggle between fit-to-window and 100%. Zoom and pan offset are stored per id in CuiView and survive font restarts; the checkerboard background is ideal for inspecting transparent assets.",
		"code": "image_viewer(\"asset_preview\", demo_img, {\n    \"width\": \"fill\", \"height\": 320,\n    \"checkerboard\": true, \"max_zoom\": 12.0,\n    \"no_toolbar\": false\n})",
		"opts": [
			["width / height", "Viewport width and height of the viewer; height defaults to 360 and width to available width"],
			["max_zoom", "Maximum zoom factor, default 16 (falls back to 16 when <= 0)"],
			["no_toolbar", "When true, hides the floating bottom zoom toolbar (gesture zoom and pan still work)"],
			["checkerboard", "When true, draws a checkerboard backdrop for inspecting transparent pixels or cutout edges"],
			["cache_key / refresh", "Image cache key and in-place pixel update, same semantics as image()"],
			["Gestures", "Wheel or pinch to zoom · drag to pan · double-click toggles fit view and 100%"],
		],
	},
	"signature_pad": {
		"intro": "signature_pad(id, opts) is a handwriting signature pad: hold and drag the left mouse button on the surface to draw smooth strokes, returning true on frames when strokes change. Stroke data is read via get_signature_points(id), which returns points (all logical coordinate points), stroke_ends (cumulative end index per stroke), and stroke_count, useful for playback or exporting point sets. clear_signature(id) clears the signature.",
		"code": "signature_pad(\"user_sign\", { \"width\": \"fill\", \"height\": 200, \"placeholder\": \"Sign here\", \"ink\": Color(0.15, 0.25, 0.85) })\nvar data := get_signature_points(\"user_sign\")\nprint(\"Strokes: \", data[\"stroke_count\"], \" Total points: \", (data[\"points\"] as PackedVector2Array).size())\nif button(\"Clear signature\"):\n    clear_signature(\"user_sign\")",
		"opts": [
			["width / height", "Signature pad width (default \"fill\") and height in points (default 180)"],
			["placeholder", "Hint text shown when empty (default \"Sign here\")"],
			["ink", "Stroke color as Color or color token (defaults to FOREGROUND)"],
			["get_signature_points", "Returns {\"points\": PackedVector2Array, \"stroke_ends\": PackedInt32Array, \"stroke_count\": int}"],
			["clear_signature(id)", "Clears all strokes on the given signature pad and requests a redraw"],
		],
	},
	"calendar": {
		"intro": "calendar(id, default_date, opts) is an embedded month-view calendar returning the selected date dictionary {\"year\", \"month\", \"day\"}. When the user picks a new date it updates internal date_state before emitting date_changed, keeping the selected date across frames and font restarts (the browsed month view is transient and resets to the selected date's month). The date_locale property controls English or Chinese month, weekday, and Today labels. Note calendar does not update last_id, so get_last_rect() after it still returns the previous control's rect.",
		"code": "# In _ready: date_locale = \"zh\" (Chinese, week starts on Monday)\nvar today := calendar(\"meeting_cal\", { \"year\": 2027, \"month\": 1, \"day\": 1 }, {})\ndate_changed.connect(func(id, d):\n    print(\"Selected date: %d-%02d-%02d\" % [d[\"year\"], d[\"month\"], d[\"day\"]])\n)",
		"opts": [
			["opts (reserved)", "The opts dictionary of CUI calendar is currently reserved; pass {}"],
			["default_date (arg)", "Default date on first sight of this id {\"year\": int, \"month\": 1..12, \"day\": int}; invalid values fall back to today"],
			["Property date_locale", "\"\" follows the system locale automatically; values starting with \"zh\" use Chinese labels and Monday-first weeks, others (such as \"en\") use English"],
			["signal: date_changed", "Emits date_changed(id, date) when the user picks a date, after date_state is updated"],
			["clear_state(id)", "Clears date_state for this id and reinitializes from the new default_date next frame"],
		],
	},
	"date_picker": {
		"intro": "date_picker(id, default_date, opts) is a date picker trigger field styled like a form input: clicking it opens an embedded calendar popup to pick a date. It returns the latest date dictionary and emits date_changed, with date state persisted per id. Ideal for booking times, date range filters, and scheduling forms with limited space.",
		"code": "var start_d := date_picker(\"trip_start\", { \"year\": 2027, \"month\": 5, \"day\": 1 }, {\n    \"label\": \"Departure Date\", \"width\": 260\n})\ndate_picker(\"trip_end\", { \"year\": 2027, \"month\": 5, \"day\": 7 }, {\n    \"label\": \"Return Date\", \"placeholder\": \"Pick a return date\"\n})",
		"opts": [
			["label", "Field label above the picker field; hidden when omitted"],
			["placeholder", "Placeholder hint text (defaults to CUI \"Pick a date\")"],
			["width", "Trigger field width; fills available width by default, or pass fixed points such as 260"],
			["default_date (arg)", "Default date dictionary on first initialization; date_locale also applies to the popup calendar"],
			["signal: date_changed", "Emits date_changed(id, date) when the date changes"],
		],
	},
	"emoji": {
		"intro": "emoji(text, opts) draws color emoji glyphs (either a single emoji character or a composite emoji sequence). When load_emoji is enabled (default true), the wrapper calls Godot TextServer (FreeType + HarfBuzz) through CUI's platform.draw_emoji hook to render the system color emoji font (seguiemj.ttf on Windows), with full support for COLR v1 gradients, v0 layers, composite glyphs, and skin tone/ZWJ sequences, then caches them as RGBA bitmaps in the CUI atlas.",
		"code": "row_begin({ \"gap\": 14, \"align\": \"center\" })\nemoji(\"\\u{1F600}\", { \"size\": 28 })\nemoji(\"\\u{1F389}\", { \"size\": 40 })\nemoji(\"\\u{1F680}\", { \"size\": 56 })\nrow_end()",
		"opts": [
			["size", "Emoji side length in points, default 26, internally clamped to 4..512"],
			["Property load_emoji", "Default true; set false and restart context to skip mounting the color emoji platform hook (falls back to CUI's built-in rasterizer if system emoji font loading fails)"],
			["Icon and text paths", "Icon font and text use separate font chains; the emoji component, emoji_picker, and canvas draw_emoji all share the color RGBA pipeline"],
		],
	},
	"emoji_picker": {
		"intro": "emoji_picker(id, opts) is a full emoji selection panel with category tabs, recently used history, skin tone switching, search box, and bottom preview hint. On a frame where the user selects an emoji it returns that emoji's UTF-8 string, and otherwise \"\" (the return value is copied into a Godot String and safe to keep across frames). Recent history and skin tone are saved per id inside CuiView.",
		"code": "var picked := emoji_picker(\"chat_emoji_picker\", {\n    \"width\": 360, \"height\": 260, \"size\": 24,\n    \"placeholder\": \"Search emoji\", \"hint\": \"Click an emoji to insert\"\n})\nif picked != \"\":\n    message_text += picked",
		"opts": [
			["width / height / size", "Panel width (default max 360), grid height in points (0 uses default 280), and cell emoji size (default 26)"],
			["placeholder / empty_text", "Search box placeholder (default \"Search emoji\") and no-results message (default \"No emoji found\")"],
			["hint", "Default hint text in the bottom preview area (default \"Pick an emoji\")"],
			["no_search", "When true, hides the top search input row"],
			["State persistence", "Recent-use buffer (1024 bytes) and skin tone are saved per id across frames; clear_state(id) resets them"],
		],
	},
	"terminal": {
		"intro": "terminal(id, opts) provides an embedded terminal with an ANSI color output buffer, command prompt, and command history. Each id owns a separate fixed-capacity buffer (256 KiB text ring + 8192 line entries) preserved across font restarts. Pressing Enter in the input line emits terminal_command(id, command), and handlers can safely call terminal_write to write output back; pressing Ctrl+C with an empty selection emits terminal_interrupt. Note CUI terminal positions characters on a fixed monospace grid one code point per cell, so ASCII monospace output aligns best and wide CJK text is better shown in regular text components.",
		"code": "terminal(\"repl_term\", { \"height\": 280, \"prompt\": \"cui$ \", \"size\": 13 })\nterminal_command.connect(func(id, cmd):\n    if cmd.strip_edges() == \"clear\":\n        terminal_clear(id)\n    else:\n        terminal_write(id, \"Executed: \" + cmd + \"\\n\")\n)\nterminal_write(\"repl_term\", \"\\u001b[32mReady\\u001b[0m\\n\")  # ANSI color codes; ASCII output recommended",
		"opts": [
			["width / height", "Terminal size; width fills by default and height defaults to 320 points (negative fills available height)"],
			["size / prompt", "Terminal font size in points (default 13) and prompt string (default \"$ \")"],
			["no_input", "When true, hides the bottom input line for use as a read-only output log view"],
			["terminal_write / terminal_clear", "Append output (supports \\n \\t and ANSI color escapes, callable outside frames or in signals) and clear the buffer"],
			["Monospace grid", "Text is drawn in single-cell monospace units (1 cell per code point), so ASCII output aligns cleanest"],
			["Signals", "terminal_command(id, command) and terminal_interrupt(id)"],
		],
	},
	"dropzone": {
		"intro": "dropzone(id, opts) is a file drop target accepting files dragged from the OS: on non-embedded Windows windows, a native OLE IDropTarget bridge handles DragEnter/Over/Leave hover highlights and exact drop positions automatically (you can also call drop_files manually). accept filters extensions separated by semicolons (e.g. \"png;jpg;pdf\"). Accepted files are delivered via the returned PackedStringArray and the dropzone_files_dropped signal without repeating across frames. open_on_click defaults to false, so clicking only emits dropzone_clicked.",
		"code": "var files := dropzone(\"asset_drop\", {\n    \"accept\": \"png;jpg;pdf\", \"title\": \"Drop asset files here\",\n    \"description\": \"Only PNG / JPG / PDF accepted\", \"height\": 160\n})\n# Simulate a drop manually (local_pos in view logical coordinates picks the target dropzone):\ndrop_files(PackedStringArray([\"C:/demo/a.png\"]), Vector2(560, 320))",
		"opts": [
			["accept", "Allowed file extensions separated by semicolons (e.g. \"png;jpg;pdf\"); accepts all types when omitted"],
			["title / description / icon", "Main title, subtitle description, and top icon name (defaults to upload icon)"],
			["height / compact", "Height in points (default 168); compact: true switches to a single-row compact mode (height 64)"],
			["open_on_click / dialog_opts", "When open_on_click is true, clicking uses call_deferred to open the native dialog (never synchronously inside a frame); dialog_opts passes dialog opts"],
			["set_file_hover(hover, pos) / queries", "System drag hover on Windows is driven automatically by the native OLE bridge; this method is for manual simulation/forwarding. has_native_file_drag() checks bridge activation and is_file_drag_hovering() checks current hover"],
			["Signals and callbacks", "dropzone_files_dropped(id, files), dropzone_clicked(id), and the view's own files_dropped(files)"],
		],
	},
	"file_dialog": {
		"intro": "open_file_dialog(opts) opens an OS native file dialog through Godot DisplayServer and asynchronously emits file_dialog_result(ok, files, tag) when finished. mode supports open_file / open_files / open_dir / open_any / save_file (or integer 0..4), and tag is passed back verbatim to distinguish concurrent requests. An async guard call_deferred-opens the dialog outside the current frame even when called inside frame_callback, so it never blocks or re-enters the active UI frame. Unsupported platforms emit file_dialog_error(tag) and return false.",
		"code": "open_file_dialog({\n    \"mode\": \"open_files\",          # open_file / open_files / open_dir / open_any / save_file\n    \"title\": \"Select Asset Images\",\n    \"filters\": [\"*.png;*.jpg\", \"*.pdf\"],\n    \"tag\": \"import_assets\"\n})\nfile_dialog_result.connect(func(ok, files, tag):\n    if ok:\n        print(tag, \" selected: \", files)\n)",
		"opts": [
			["mode", "\"open_file\" (default) / \"open_files\" / \"open_dir\" / \"open_any\" / \"save_file\" or 0..4"],
			["title / current_directory / filename", "Dialog title, initial directory path, and initial filename (commonly used for Save As)"],
			["filters / show_hidden", "Filter array such as [\"*.png;*.jpg\", \"*.pdf\"]; whether hidden files are shown"],
			["tag", "Custom request tag string returned verbatim with file_dialog_result(ok, files, tag)"],
			["Signals file_dialog_result / file_dialog_error", "Emits the result on dialog close (ok=false means cancel); emits file_dialog_error(tag) when unsupported or failed"],
			["Testing note", "Clicking for real opens an OS modal window, so automated tests must not click trigger buttons (this demo's smoke test only verifies page navigation)"],
		],
	},
	"title_bar": {
		"intro": "title_bar_begin(id, opts) / title_bar_end() is a pure CUI title bar layout container: it only draws the title bar background, border, icon, and title text inside CUI and hosts any custom buttons, badges, or inputs you place inside it. It does not change the owning Window's FLAG_BORDERLESS, does not start native window dragging, and does not manage OS minimize / maximize / close buttons (the legacy custom_title_bar property is kept only for compatibility and touches no native window state). For window buttons or dragging, use ordinary CUI buttons calling Godot's Window / DisplayServer APIs in their callbacks for full control.",
		"code": "view.title_bar_begin(\"app_tb\", { \"title\": \"My Workspace\", \"icon\": \"sparkles\" })\nview.spacer()\nif view.button(\"Refresh\", { \"variant\": \"ghost\", \"size\": \"sm\", \"icon\": \"zap\" }):\n    print(\"Custom button clicked\")  # Pure GDScript callback\nview.title_bar_end()\nview.label(\"Body content\")\n# For native window dragging, call the Godot API inside your own button callback:\n# DisplayServer.window_start_drag(get_window().get_window_id())",
		"opts": [
			["title / icon", "Title text and leading icon name (optional; icon is a short CUI icon name such as \"sparkles\")"],
			["no_border", "bool, default false: when true, removes the bottom border line of the title bar"],
			["no_window_buttons", "bool; pure CUI mode never registers system window button hooks anyway, so true just explicitly states no window buttons"],
			["Custom content", "Place any CUI controls between title_bar_begin and title_bar_end (use spacer() to push right-side buttons to the far end)"],
			["Pure CUI scope", "Does not modify Window.FLAG_BORDERLESS, start native dragging, intercept double-click maximize, or handle minimize/maximize/close system messages; call Godot Window / DisplayServer APIs in your own callbacks if needed"],
			["Auto close", "Unclosed title_bar_begin calls are closed automatically at frame end (safety guard)"],
		],
	},
	"accessibility": {
		"intro": "With accessibility_enabled on, CuiView enables CUI semantic collection and syncs semantic children at frame completion through Godot 4.7's native accessibility system (Windows AccessKit): button maps to button role, checkbox to checkbox, and input/textarea to text field roles, pushing role, name, value (always empty for password fields to protect privacy), bounds, and click/focus actions. Scripts can also call get_accessibility_snapshot() anytime for a passive semantic snapshot of the last completed frame. Snapshots work even without a screen reader running.",
		"code": "accessibility_enabled = true\n# Read the semantic snapshot after at least one completed frame:\nfor item in get_accessibility_snapshot():\n    print(item[\"role\"], \" | \", item[\"name\"], \" | \", item[\"value\"], \" | \", item[\"rect\"])\naccessibility_action.connect(func(id, action, data):\n    last_event = \"Received accessibility action %d\" % action\n)",
		"opts": [
			["Property accessibility_enabled", "Default false; when enabled pushes AccessKit nodes and collects semantic snapshots, automatically restored after font restarts"],
			["get_accessibility_snapshot()", "Returns Array[Dictionary] with id, role, name, value, state, and rect (logical points) per entry"],
			["Role mapping", "\"button\" -> ROLE_BUTTON, \"checkbox\" -> ROLE_CHECK_BOX, \"text_field\" -> single/multi-line text box role"],
			["Password privacy", "Inputs with password: true always report an empty string \"\" as value in snapshots and AccessKit"],
			["signal: accessibility_action", "Emitted with accessibility_action(id, action, data) when a screen reader triggers ACTION_CLICK / ACTION_FOCUS; bridge requests CUI focus first"],
		],
	},
}

const IMG_TINTS := [
	{"name": "Original", "color": Color(1, 1, 1, 0)},
	{"name": "Warm filter", "color": Color(1.0, 0.78, 0.62, 1.0)},
	{"name": "Cool filter", "color": Color(0.62, 0.85, 1.0, 1.0)},
	{"name": "Soft pink filter", "color": Color(1.0, 0.68, 0.88, 1.0)},
]

var current_page: String = "overview"
var last_event: String = "Welcome to the CUI component docs. Pick a component on the left to start exploring"
var nav_rects: Dictionary = {}
var theme_button_rect: Rect2 = Rect2()
var preview_rects: Dictionary = {}
var primary_clicks: int = 0

var docs: Dictionary = {}
var _ext_preview_map: Dictionary = {}
var _method_first_page: Dictionary = {}
var page_render_counts: Dictionary = {}
var demo_img: Image
var nav_filter: String = ""
var link_clicks: int = 0
var heart_likes: int = 0
var img_tint_idx: int = 0
var _sv_demo: SubViewport = null
var _sv_interactive := true
var _sv_fit := "contain"
var _sv_state := {}
var _sv_last_info := {}
var _tb_clicks := {}
var _tb_no_border := false
var viewer_checkerboard: bool = true
var viewer_no_toolbar: bool = false
var sig_ink_mode: int = 0
var cal_date: Dictionary = {"year": 2027, "month": 1, "day": 1}
var dp_date_a: Dictionary = {"year": 2027, "month": 5, "day": 1}
var dp_date_b: Dictionary = {"year": 2027, "month": 5, "day": 7}
var picked_emoji: String = "🎉"
var drop_events: Array[String] = []
var dialog_status: String = "No native dialog opened yet (click a button above to try a real OS dialog)"
var term_cmd_count: int = 0

var _drop_rect: Rect2 = Rect2(340, 280, 400, 170)
var _pending_drop: Dictionary = {}
var a11y_snapshot_cache: Array = []
var _a11y_sync_val: bool = false
var _hdr_fonts_sync_val: bool = true


func _ready() -> void:
	date_locale = "en"
	docs = DOCS.duplicate()
	for k in DOCS_B.keys():
		docs[k] = DOCS_B[k]
	for k in DOCS_C.keys():
		docs[k] = DOCS_C[k]
	_load_ext_catalogs()
	demo_img = _make_demo_image()
	frame_callback = _build_ui

	text_submitted.connect(_on_text_submitted)
	toggled.connect(_on_toggled)
	slider_changed.connect(_on_slider_changed)
	selection_changed.connect(_on_selection_changed)
	date_changed.connect(_on_date_changed)
	terminal_command.connect(_on_terminal_command)
	terminal_interrupt.connect(_on_terminal_interrupt)
	dropzone_files_dropped.connect(_on_dropzone_files_dropped)
	dropzone_clicked.connect(_on_dropzone_clicked)
	file_dialog_result.connect(_on_file_dialog_result)
	file_dialog_error.connect(_on_file_dialog_error)
	accessibility_action.connect(_on_accessibility_action)

	terminal_write("term_main", "\u001b[36mCUI Embedded Terminal Ready\u001b[0m  -  type 'help' for demo commands (hello, stats, clear)\n")

	var a11y_timer := Timer.new()
	a11y_timer.wait_time = 0.25
	a11y_timer.timeout.connect(_refresh_a11y_cache)
	add_child(a11y_timer)
	a11y_timer.start()
	tick_callback = _on_anim_tick


const ANIMATED_PREVIEW_PAGES := {
	"now_playing": true, "voice_wave": true, "voice_note": true, "voice_session": true, "voice_orb": true,
	"canvas": true, "push_clip": true, "live_cursors": true, "draw_arc": true, "draw_polyline": true,
	"gradient_text": true, "shimmer_text": true, "typewriter": true, "word_rotate": true,
}


func _on_anim_tick(_delta: float) -> void:
	if ANIMATED_PREVIEW_PAGES.has(current_page) and is_visible_in_tree():
		request_frame()



func _load_ext_catalogs() -> void:
	var cat_index := {}
	for ci in CATALOG.size():
		cat_index[str(CATALOG[ci]["category"])] = ci
	for path in EXT_CATALOG_SCRIPTS:
		var script_res = load(path)
		if script_res == null:
			push_error("Missing component catalog script: " + path)
			continue
		var inst = script_res.new()
		var default_cat := str(inst.category_name())
		var new_docs: Dictionary = inst.docs()
		for raw_it in inst.items():
			var it: Dictionary = raw_it.duplicate(true)
			var pid := str(it.get("id", ""))
			if pid.is_empty() or docs.has(pid) or not new_docs.has(pid):
				continue
			if not it.has("title"):
				it["title"] = pid
			if not it.has("method"):
				it["method"] = pid
			if not it.has("brief"):
				it["brief"] = ""
			docs[pid] = new_docs[pid]
			var cname := str(it.get("cat", default_cat))
			if not cat_index.has(cname):
				cat_index[cname] = CATALOG.size()
				CATALOG.append({"category": cname, "items": []})
			CATALOG[int(cat_index[cname])]["items"].append(it)
			_ext_preview_map[pid] = inst
			var mlist: Array = it.get("methods", [])
			for m in mlist:
				var ms := str(m)
				if not _method_first_page.has(ms):
					_method_first_page[ms] = pid


func get_method_page(method: String) -> String:
	return str(_method_first_page.get(method, ""))


func _refresh_a11y_cache() -> void:
	if accessibility_enabled and current_page == "accessibility":
		a11y_snapshot_cache = get_accessibility_snapshot()
		request_frame()


func get_page_ids() -> PackedStringArray:
	var ids := PackedStringArray(["overview"])
	for cat in CATALOG:
		for item in cat["items"]:
			ids.append(str(item["id"]))
	return ids


func go_to_page(page_id: String) -> void:
	if page_id != "overview" and not docs.has(page_id):
		return
	current_page = page_id
	if current_page != "accessibility" and accessibility_enabled:
		accessibility_enabled = false
		clear_state("a11y_page_switch")
		a11y_snapshot_cache = []
	request_frame()


func _flat_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for cat in CATALOG:
		for item in cat["items"]:
			out.append(str(item["id"]))
	return out


func _category_of(page_id: String) -> String:
	for cat in CATALOG:
		for item in cat["items"]:
			if item["id"] == page_id:
				return str(cat["category"])
	return "Docs Overview"


func _item_of(page_id: String) -> Dictionary:
	for cat in CATALOG:
		for item in cat["items"]:
			if item["id"] == page_id:
				return item
	return {}


func _item_title(page_id: String) -> String:
	var it := _item_of(page_id)
	return str(it.get("title", page_id))


# ---------- Signal handlers ----------

func _on_text_submitted(id: String, text: String) -> void:
	last_event = "text_submitted: %s submitted \"%s\"" % [id, text]
	request_frame()


func _on_toggled(id: String, pressed: bool) -> void:
	if id == "a11y_page_switch":
		accessibility_enabled = pressed
		_a11y_sync_val = pressed
		if not pressed:
			a11y_snapshot_cache = []
	elif id == "hdr_godot_fonts":
		use_godot_fonts = pressed
		_hdr_fonts_sync_val = pressed
		last_event = "Switched use_godot_fonts = %s" % pressed
		request_frame()
		return
	last_event = "toggled: %s -> %s" % [id, "on" if pressed else "off"]
	request_frame()


func _on_slider_changed(id: String, value: float) -> void:
	last_event = "slider_changed: %s = %.2f" % [id, value]


func _on_selection_changed(id: String, index: int) -> void:
	if id == "hdr_accent" or id == "hdr_font_scale":
		return
	last_event = "selection_changed: %s selected index %d" % [id, index]
	request_frame()


func _on_date_changed(id: String, date: Dictionary) -> void:
	last_event = "date_changed: %s -> %d-%02d-%02d" % [id, int(date.get("year", 0)), int(date.get("month", 0)), int(date.get("day", 0))]
	request_frame()


func _on_terminal_command(id: String, command: String) -> void:
	if id != "term_main":
		return
	term_cmd_count += 1
	last_event = "terminal_command: received command \"%s\"" % command
	var cmd := command.strip_edges()
	match cmd:
		"help":
			terminal_write(id, "\u001b[33mAvailable demo commands:\u001b[0m\n  help   Show this help message\n  hello  Print a greeting from CUI\n  stats  Print current render statistics\n  clear  Clear terminal buffer\n  (ASCII commands echo below; non-ASCII input is logged in the status bar)\n")
		"hello":
			terminal_write(id, "\u001b[32mHello from CUI!\u001b[0m Written via terminal_write() inside terminal_command signal.\n")
		"stats":
			var st := get_stats()
			terminal_write(id, "Buffer %dx%d px | scale=%.2f | draw_calls=%d | render=%.2fms\n" % [int(st["width_px"]), int(st["height_px"]), float(st["scale"]), int(st["draw_calls"]), float(st["render_ms"])])
		"clear":
			terminal_clear(id)
		"":
			pass
		_:
			if _is_ascii(cmd):
				terminal_write(id, "\u001b[35mcui:\u001b[0m command \"%s\" (#%d) received. Type 'help' for help.\n" % [cmd, term_cmd_count])
			else:
				terminal_write(id, "\u001b[33mcui:\u001b[0m non-ASCII command (#%d) received; see last_event in the status bar.\n" % term_cmd_count)
	request_frame()


func _is_ascii(s: String) -> bool:
	for b in s.to_utf8_buffer():
		if b >= 128:
			return false
	return true


func _on_terminal_interrupt(id: String) -> void:
	if id == "term_main":
		terminal_write(id, "\u001b[31m^C interrupt:\u001b[0m received terminal_interrupt signal\n")
	last_event = "terminal_interrupt: user pressed Ctrl+C"
	request_frame()


func _on_dropzone_files_dropped(id: String, files: PackedStringArray) -> void:
	var names: Array[String] = []
	for f in files:
		names.append(f.get_file())
	drop_events.push_front("Accepted %d file(s): %s" % [files.size(), ", ".join(names)])
	while drop_events.size() > 6:
		drop_events.pop_back()
	last_event = "dropzone_files_dropped: received %d file(s)" % files.size()
	request_frame()


func _on_dropzone_clicked(id: String) -> void:
	drop_events.push_front("Clicked dropzone %s (open_on_click=false, no dialog opened)" % id)
	while drop_events.size() > 6:
		drop_events.pop_back()
	last_event = "dropzone_clicked: user clicked the dropzone"
	request_frame()


func _on_file_dialog_result(ok: bool, files: PackedStringArray, tag: String) -> void:
	if ok:
		dialog_status = "file_dialog_result(ok=true, tag=%s):\n%s" % [tag, "\n".join(files)]
	else:
		dialog_status = "file_dialog_result(ok=false, tag=%s): user cancelled or closed the dialog" % tag
	last_event = "Native file dialog returned: %s" % ("OK" if ok else "Cancelled")
	request_frame()


func _on_file_dialog_error(tag: String) -> void:
	dialog_status = "Platform does not support native file dialogs or call failed (file_dialog_error, tag=%s)" % tag
	last_event = "file_dialog_error: " + tag
	request_frame()


func _on_accessibility_action(id: int, action: int, _data: Variant) -> void:
	last_event = "accessibility_action: cui_id=%d action=%d" % [id, action]
	request_frame()


# ---------- Procedural sample image ----------

func _make_demo_image() -> Image:
	var w := 640
	var h := 400
	var data := PackedByteArray()
	data.resize(w * h * 4)
	for y in h:
		var fy := float(y) / float(h)
		for x in w:
			var fx := float(x) / float(w)
			var r := lerpf(0.20, 0.99, minf(fy * 1.45, 1.0))
			var g := lerpf(0.22, 0.71, minf(fy * 1.45, 1.0))
			var b := lerpf(0.46, 0.43, minf(fy * 1.45, 1.0))
			# Stars
			if y < 150:
				var hsh := (x * 73856093) ^ (y * 19349663)
				if (hsh & 1023) == 7:
					r = 0.95
					g = 0.95
					b = 1.0
			# Sun glow and disc
			var dx := (float(x) - 455.0) / w
			var dy := (float(y) - 128.0) / h
			var dist := sqrt(dx * dx + dy * dy)
			if dist < 0.115:
				var glow := (1.0 - dist / 0.115) * 0.28
				r = minf(1.0, r + glow)
				g = minf(1.0, g + glow * 0.8)
			if dist < 0.068:
				r = 1.0
				g = 0.93
				b = 0.74
			# Three distant mountain ridges
			var ridge1 := 0.58 + 0.075 * sin(fx * 11.0) + 0.04 * sin(fx * 27.0 + 1.3)
			if fy > ridge1:
				r = lerpf(0.53, 0.36, fy)
				g = lerpf(0.36, 0.25, fy)
				b = lerpf(0.58, 0.46, fy)
			var ridge2 := 0.70 + 0.06 * sin(fx * 15.0 + 2.1) + 0.03 * sin(fx * 39.0)
			if fy > ridge2:
				r = lerpf(0.28, 0.20, fy)
				g = lerpf(0.26, 0.22, fy)
				b = lerpf(0.50, 0.38, fy)
			var ridge3 := 0.83 + 0.04 * sin(fx * 19.0 + 4.0) + 0.018 * sin(fx * 51.0)
			if fy > ridge3:
				r = 0.11
				g = 0.19
				b = 0.29
			var i := (y * w + x) * 4
			data[i] = clampi(int(r * 255.0), 0, 255)
			data[i + 1] = clampi(int(g * 255.0), 0, 255)
			data[i + 2] = clampi(int(b * 255.0), 0, 255)
			data[i + 3] = 255
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)


# ---------- Main UI frame ----------

func _build_ui() -> void:
	nav_rects.clear()
	preview_rects.clear()
	if not _pending_drop.is_empty():
		var paths: PackedStringArray = _pending_drop.get("paths", PackedStringArray())
		var pos: Vector2 = _pending_drop.get("pos", Vector2(560, 320))
		_pending_drop = {}
		drop_files(paths, pos)

	column_begin({"pad": 0, "gap": 0, "width": "fill", "height": "fill"})
	_build_header()
	row_begin({"width": "fill", "height": "fill", "gap": 0, "align": "stretch"})
	_build_sidebar()
	scroll_begin({"id": "page_scroll_" + current_page, "width": "fill", "height": "fill", "pad": 22, "gap": 12})
	column_begin({"width": "fill", "gap": 12})
	if current_page == "overview":
		_build_overview()
	else:
		_build_doc_page(current_page)
	column_end()
	scroll_end()
	row_end()
	separator()
	row_begin({"width": "fill", "height": 28, "pad_x": 16, "gap": 10, "align": "center"})
	muted("Last event: " + last_event)
	spacer()
	var st := get_stats()
	muted("%d×%d px · scale %.2f · render %.2f ms · %s" % [int(st["width_px"]), int(st["height_px"]), float(st["scale"]), float(st["render_ms"]), "Godot fonts" if use_godot_fonts else "CUI built-in font"])
	row_end()
	column_end()


func _build_header() -> void:
	box_begin({"dir": "row", "width": "fill", "height": 58, "pad_x": 18, "gap": 8, "align": "center", "bg": "surface"})
	column_begin({"gap": 1, "width": 320})
	heading("CUI Component Docs", 2)
	secondary("Godot 4.7 GDExtension")
	column_end()
	spacer()
	if button("Light Theme" if dark_mode else "Dark Theme", {
		"variant": "outline", "size": "sm", "width": 116,
		"icon": "moon" if dark_mode else "sun",
		"tooltip": "Toggle dark_mode (light / dark theme)",
	}):
		dark_mode = not dark_mode
		last_event = "Theme toggled: dark_mode = %s" % dark_mode
	theme_button_rect = get_last_rect()

	muted("Accent")
	var acc_idx := select("hdr_accent", PackedStringArray(ACCENTS), accent, {"width": 96})
	if acc_idx != accent:
		accent = acc_idx
		last_event = "Accent changed: accent = %d (%s)" % [acc_idx, ACCENTS[acc_idx]]

	muted("Font size")
	var fs_idx := select("hdr_font_scale", PackedStringArray(FONT_SCALE_LABELS), FONT_SCALE_VALUES.find(font_scale), {"width": 88})
	if fs_idx >= 0 and fs_idx < FONT_SCALE_VALUES.size() and not is_equal_approx(float(FONT_SCALE_VALUES[fs_idx]), font_scale):
		font_scale = float(FONT_SCALE_VALUES[fs_idx])
		last_event = "font_scale changed = %.2f" % font_scale

	if use_godot_fonts != _hdr_fonts_sync_val:
		clear_state("hdr_godot_fonts")
		_hdr_fonts_sync_val = use_godot_fonts
	toggle("hdr_godot_fonts", "Godot fonts", use_godot_fonts)
	box_end()
	separator()


func _build_sidebar() -> void:
	box_begin({"dir": "column", "width": NAV_W, "height": "fill", "bg": "surface", "pad": 12, "gap": 8, "border": 1.0, "border_color": "border"})
	nav_filter = search("nav_filter", {"placeholder": "Filter components...", "width": "fill"})
	var ov_sel := current_page == "overview"
	if button("Overview", {"variant": "secondary" if ov_sel else "ghost", "size": "sm", "width": "fill", "icon": "sparkles", "selected": ov_sel}):
		go_to_page("overview")
	var r_ov := get_last_rect()
	if r_ov.size.y > 0.0 and r_ov.position.y >= NAV_VIEW_TOP - 40.0 and r_ov.end.y <= NAV_VIEW_BOTTOM:
		nav_rects["overview"] = r_ov

	scroll_begin({"id": "nav_scroll", "width": "fill", "height": "fill", "pad": 2, "gap": 4})
	column_begin({"width": "fill", "gap": 3})
	var q := nav_filter.strip_edges().to_lower()
	var first_group := true
	for cat in CATALOG:
		var matched: Array = []
		for item in cat["items"]:
			if q == "":
				matched.append(item)
			else:
				var hay := (str(item["id"]) + " " + str(item["title"]) + " " + str(item["method"]) + " " + str(cat["category"])).to_lower()
				if hay.contains(q):
					matched.append(item)
		if matched.is_empty():
			continue
		if not first_group:
			gap(8)
		first_group = false
		text(str(cat["category"]), {"size": 11, "font": "medium", "color": "text_muted", "width": "fill"})
		for item in matched:
			var pid := str(item["id"])
			var sel := current_page == pid
			if button(str(item["title"]), {
				"variant": "secondary" if sel else "ghost",
				"size": "sm", "width": "fill", "selected": sel,
				"tooltip": str(item["brief"]),
			}):
				go_to_page(pid)
			var r := get_last_rect()
			if r.size.y > 0.0 and r.position.y >= NAV_VIEW_TOP and r.end.y <= NAV_VIEW_BOTTOM:
				nav_rects[pid] = r
	if not q.is_empty() and _has_no_match(q):
		muted("No components matching \"%s\"" % nav_filter)
	column_end()
	scroll_end()
	box_end()


func _has_no_match(q: String) -> bool:
	for cat in CATALOG:
		for item in cat["items"]:
			var hay := (str(item["id"]) + " " + str(item["title"]) + " " + str(item["method"]) + " " + str(cat["category"])).to_lower()
			if hay.contains(q):
				return false
	return true

# ---------- Overview and doc page frame ----------

func _kv_row(k: String, v: String, kw: float = 148.0) -> void:
	row_begin({"width": "fill", "gap": 10, "align": "start"})
	box_begin({"width": kw, "dir": "column", "gap": 0, "clip": true})
	muted(k)
	box_end()
	text(v, {"width": "fill", "size": 13})
	row_end()


func _build_overview() -> void:
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 12, "pad": 18, "gap": 8, "width": "fill"})
	row_begin({"gap": 8, "align": "center", "wrap": true})
	badge("Component Library", {"tone": "accent", "dot": true})
	badge("%d component pages + overview" % (get_page_ids().size() - 1), {"tone": "info"})
	badge("Godot 4.7 GDExtension", {"tone": "success"})
	row_end()
	heading("CUI Component Library & Live Previews", 1)
	text("CUI is a lightweight immediate-mode UI library written in C, wrapped in this project as Godot's CuiView control via GDExtension. It is organized into %d categories and %d dedicated component pages (plus this overview page, covering %d extension methods): filter live by English title or method name on the left, and explore interactive previews, clean GDScript call examples, and opts parameter references on the right." % [CATALOG.size(), get_page_ids().size() - 1, get_cui_methods().size()], {"width": "fill", "size": 14, "line_height": 1.55, "color": "text_secondary"})
	row_begin({"gap": 10, "wrap": true, "align": "center"})
	if button("Start with Button ->", {"variant": "primary", "icon": "sparkles"}):
		go_to_page("button")
	if button("Browse Form Controls", {"variant": "outline"}):
		go_to_page("input")
	if button("Try Embedded Terminal", {"variant": "outline"}):
		go_to_page("terminal")
	secondary("Use the top-right controls anytime to switch theme, 8 accent colors, Godot font rendering, and global font scale.")
	row_end()
	box_end()

	row_begin({"width": "fill", "gap": 16, "align": "start"})
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 16, "gap": 8, "width": 408})
	heading("Library Highlights", 3)
	_feature_row("Software rendering", "CUI rasterizes in software into an RGBA buffer drawn via ImageTexture for consistency across rendering backends")
	_feature_row("CJK support", "Loads system CJK fallback fonts such as Microsoft YaHei by default; custom TTF/TTC/OTF paths are also supported")
	_feature_row("Godot IME", "IME candidate windows follow the CUI caret, with preedit text overlaid by Godot")
	_feature_row("Godot font interop", "use_godot_fonts is enabled by default: TextServer FreeType hinted bitmaps and metrics combined with CUI layout")
	_feature_row("1.25 crisp stretch", "Under canvas_items at 1.25, logical 1100x760 maps to physical 1375x950 with exact 1:1 pixel alignment")
	_feature_row("State & signals", "Widget state persists per id across frames; signals like toggled / text_changed drive application logic")
	box_end()

	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 16, "gap": 8, "width": 408})
	heading("Live Runtime Info (get_stats)", 3)
	var st := get_stats()
	_kv_row("Physical texture size", "%d x %d px (logical %.0fx%.0f)" % [int(st["width_px"]), int(st["height_px"]), size.x, size.y], 128)
	_kv_row("Software scale", "%.3f (includes stretch_transform)" % float(st["scale"]), 128)
	_kv_row("Frame timing", "render %.2f ms · upload %.2f ms" % [float(st["render_ms"]), float(st["upload_ms"])], 128)
	_kv_row("Draws and frames", "%d draw_calls · frame %d" % [int(st["draw_calls"]), int(st["frames"])], 128)
	_kv_row("Font backend", "use_godot_fonts=%s · context godot_fonts=%s" % [str(use_godot_fonts), str(st["godot_fonts"])], 128)
	_kv_row("Theme & accent", "%s · accent %d (%s) · font_scale %.2f" % ["Dark" if dark_mode else "Light", accent, ACCENTS[clampi(accent, 0, ACCENTS.size() - 1)], font_scale], 128)
	_kv_row("Images & a11y", "image cache %d items · %d live handles · a11y %s" % [int(st.get("image_cache_size", 0)), int(st.get("image_handles", 0)), "on" if accessibility_enabled else "off"], 128)
	box_begin({"dir": "column", "width": "fill", "gap": 2, "clip": true})
	text("font_info: " + get_font_info(), {"font": "mono", "size": 11, "width": "fill", "color": "text_secondary"})
	box_end()
	box_end()
	row_end()

	heading("Categories (%d groups · %d component pages)" % [CATALOG.size(), get_page_ids().size() - 1], 2)
	row_begin({"width": "fill", "gap": 14, "wrap": true, "align": "start"})
	for ci in CATALOG.size():
		var cat: Dictionary = CATALOG[ci]
		var items: Array = cat["items"]
		box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 14, "gap": 8, "width": 404})
		row_begin({"width": "fill", "align": "center", "gap": 8})
		heading(str(cat["category"]), 3)
		spacer()
		badge("%d components" % items.size(), {"size": "sm", "tone": "neutral"})
		row_end()
		var names: Array[String] = []
		for ni in mini(items.size(), 8):
			names.append(str(items[ni]["method"]))
		var names_txt := ", ".join(names) + (" etc. (%d items)" % items.size() if items.size() > 8 else "")
		text("Includes: " + names_txt, {"width": "fill", "size": 12, "color": "text_secondary"})
		row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
		if button("Open Category ->###ov_cat_%d" % ci, {"variant": "primary" if ci == 0 else "outline", "size": "sm", "icon_right": "arrow_right"}):
			go_to_page(str(items[0]["id"]))
		for qi in mini(2, items.size()):
			var qit: Dictionary = items[qi]
			if button("Go to %s###ov_q_%s" % [str(qit["id"]), str(qit["id"])], {"variant": "ghost", "size": "sm"}):
				go_to_page(str(qit["id"]))
		row_end()
		box_end()
	row_end()


func _feature_row(tag: String, desc: String) -> void:
	row_begin({"width": "fill", "gap": 10, "align": "start"})
	box_begin({"dir": "column", "width": 112, "gap": 0})
	label(tag)
	box_end()
	text(desc, {"width": "fill", "size": 12, "color": "text_secondary"})
	row_end()


func _build_doc_page(page_id: String) -> void:
	var item := _item_of(page_id)
	if item.is_empty() or not docs.has(page_id):
		current_page = "overview"
		return
	var doc: Dictionary = docs[page_id]
	var flat := _flat_ids()
	var idx := flat.find(page_id)

	row_begin({"width": "fill", "gap": 10, "align": "center"})
	badge(_category_of(page_id), {"tone": "accent"})
	code("CuiView::%s()" % str(item["method"]))
	spacer()
	muted("Component %d / %d" % [idx + 1, flat.size()])
	row_end()

	heading(str(item["title"]), 1)
	text(str(doc["intro"]), {"width": "fill", "max_width": 840, "size": 14, "line_height": 1.5, "color": "text_secondary"})

	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 18, "gap": 10, "width": "fill", "max_width": 840})
	row_begin({"width": "fill", "align": "center", "gap": 8})
	label("Live Preview")
	spacer()
	muted("Click, type, or drag directly · control state persists across pages by id")
	row_end()
	separator()
	_render_preview(page_id)
	box_end()

	label("Example Call (GDScript)")
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad": 14, "gap": 6, "width": "fill", "max_width": 840})
	text(str(doc["code"]), {"font": "mono", "size": 12, "width": "fill", "line_height": 1.45})
	box_end()

	label("Parameters / opts Reference & Related APIs")
	box_begin({"dir": "column", "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "pad_x": 16, "pad_y": 10, "gap": 8, "width": "fill", "max_width": 840})
	var rows: Array = doc["opts"]
	for i in rows.size():
		var pair: Array = rows[i]
		var key := str(pair[0])
		row_begin({"width": "fill", "gap": 14, "align": "start"})
		box_begin({"dir": "column", "width": 196, "gap": 0, "clip": true})
		if key.length() <= 20:
			code(key)
		else:
			text(key, {"font": "mono", "size": 11, "width": "fill"})
		box_end()
		text(str(pair[1]), {"width": "fill", "size": 13})
		row_end()
		if i < rows.size() - 1:
			separator()
	box_end()

	separator()
	row_begin({"width": "fill", "gap": 12, "align": "center"})
	if button("<- Previous###doc_prev", {"variant": "outline", "width": 124}):
		var prev_id := flat[(idx - 1 + flat.size()) % flat.size()]
		go_to_page(prev_id)
	secondary("%s" % _item_title(flat[(idx - 1 + flat.size()) % flat.size()]))
	spacer()
	secondary("Next: %s" % _item_title(flat[(idx + 1) % flat.size()]))
	if button("Next ->###doc_next", {"variant": "primary", "width": 124}):
		var next_id := flat[(idx + 1) % flat.size()]
		go_to_page(next_id)
	row_end()


func _render_preview(page_id: String) -> void:
	page_render_counts[page_id] = int(page_render_counts.get(page_id, 0)) + 1
	if _ext_preview_map.has(page_id):
		_ext_preview_map[page_id].preview(page_id, self)
		return
	match page_id:
		"column": _prev_column()
		"row": _prev_row()
		"box": _prev_box()
		"scroll": _prev_scroll()
		"spacer": _prev_spacer()
		"gap": _prev_gap()
		"separator": _prev_separator()
		"text": _prev_text()
		"heading": _prev_heading()
		"label": _prev_label()
		"secondary": _prev_secondary()
		"muted": _prev_muted()
		"code": _prev_code()
		"link": _prev_link()
		"button": _prev_button()
		"icon_button": _prev_icon_button()
		"badge": _prev_badge()
		"progress": _prev_progress()
		"checkbox": _prev_checkbox()
		"toggle": _prev_toggle()
		"slider": _prev_slider()
		"select": _prev_select()
		"input": _prev_input()
		"textarea": _prev_textarea()
		"search": _prev_search()
		"image": _prev_image()
		"image_viewer": _prev_image_viewer()
		"subviewport": _prev_subviewport()
		"signature_pad": _prev_signature_pad()
		"calendar": _prev_calendar()
		"date_picker": _prev_date_picker()
		"emoji": _prev_emoji()
		"emoji_picker": _prev_emoji_picker()
		"terminal": _prev_terminal()
		"dropzone": _prev_dropzone()
		"file_dialog": _prev_file_dialog()
		"title_bar": _prev_title_bar()
		"accessibility": _prev_accessibility()

# ---------- Layout container previews ----------

func _prev_column() -> void:
	row_begin({"width": "fill", "gap": 16, "align": "start"})
	box_begin({"dir": "column", "width": 250, "gap": 8, "pad": 12, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8})
	label("gap: 8 · vertical stack")
	button("First Item", {"variant": "secondary", "width": "fill"})
	button("Second Item", {"variant": "secondary", "width": "fill"})
	button("Third Item (Full Width)", {"variant": "primary", "width": "fill"})
	box_end()
	column_begin({"width": "fill", "gap": 8})
	label("Flexible column inside outer column (width: \"fill\")")
	text("A column container stacks children from top to bottom. All remaining width on the right is allocated to this column, and text with width: fill wraps to fit the column width.", {"width": "fill", "color": "text_secondary"})
	column_begin({"width": "fill", "gap": 4, "align": "center", "pad": 8, "bg": "background", "radius": 6})
	label("align: \"center\" centers children")
	row_begin({"gap": 6})
	badge("A", {"tone": "accent"})
	badge("B", {"tone": "info"})
	badge("C", {"tone": "success"})
	row_end()
	column_end()
	column_end()
	row_end()


func _prev_row() -> void:
	label("align: \"center\" + justify: \"between\" (space between)")
	row_begin({"width": "fill", "align": "center", "justify": "between", "pad": 10, "bg": "background", "radius": 8, "border": 1.0, "border_color": "border"})
	label("Brand Title")
	badge("v1.0 Stable", {"tone": "success", "dot": true})
	row_begin({"gap": 8})
	button("Docs", {"variant": "ghost", "size": "sm"})
	button("Download", {"variant": "primary", "size": "sm"})
	row_end()
	row_end()
	label("wrap: true automatic wrapping (watch tags flow across lines)")
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	for i in 12:
		badge("Tag %d · auto width" % (i + 1), {"tone": "info" if i % 3 == 0 else ("accent" if i % 3 == 1 else "neutral")})
	row_end()


func _prev_box() -> void:
	row_begin({"width": "fill", "gap": 14, "align": "start", "wrap": true})
	for e in 4:
		box_begin({"dir": "column", "width": 188, "bg": "surface", "border": 1.0, "border_color": "border", "radius": 10, "elevation": e, "pad": 14, "gap": 6})
		label("elevation = %d" % e)
		muted("Shadow elevation %d" % e)
		box_end()
	row_end()
	box_begin({"dir": "row", "width": "fill", "gap": 12, "align": "center", "pad": 14, "bg": "accent_subtle", "border": 1.0, "border_color": "accent", "radius": 12})
	box_begin({"dir": "column", "width": 48, "height": 48, "bg": "accent", "radius": 24, "align": "center", "justify": "center"})
	text("C", {"font": "display", "size": 22, "color": "accent_foreground"})
	box_end()
	column_begin({"width": "fill", "gap": 4})
	label("dir: \"row\" horizontal card · bg: accent_subtle · radius: 12")
	secondary("Rounded borders and semantic backgrounds make it easy to compose info cards and avatar rows.")
	column_end()
	box_end()


func _prev_scroll() -> void:
	box_begin({"dir": "column", "width": 780, "gap": 8, "clip": true})
	label("Vertical scroll (width 780 / height 160, position saved per id)")
	scroll_begin({"id": "demo_scroll_v", "height": 160, "width": "fill", "pad": 8, "gap": 6})
	column_begin({"width": "fill", "gap": 6})
	for i in 16:
		row_begin({"width": "fill", "gap": 10, "align": "center", "pad": 6, "bg": "background", "radius": 6})
		badge("#%02d" % (i + 1), {"size": "sm", "tone": "info"})
		label("Vertical list item row %d" % (i + 1))
		spacer()
		muted("Scroll with mouse wheel")
		row_end()
	column_end()
	scroll_end()
	label("Horizontal scroll (horizontal: true, height 76)")
	scroll_begin({"id": "demo_scroll_h", "height": 76, "width": "fill", "horizontal": true, "pad": 6, "gap": 10})
	row_begin({"width": 1100, "gap": 10})
	for i in 10:
		box_begin({"dir": "column", "width": 130, "height": 58, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8, "pad": 8, "align": "center", "justify": "center"})
		label("Horizontal card %d" % (i + 1))
		muted("width: 1100")
		box_end()
	row_end()
	scroll_end()
	box_end()


func _prev_spacer() -> void:
	label("Push content to opposite ends in a row")
	row_begin({"width": "fill", "align": "center", "pad": 10, "bg": "background", "radius": 8})
	button("Fixed Left", {"variant": "outline", "size": "sm"})
	spacer()
	badge("Spaced out by spacer() in the middle", {"tone": "accent", "dot": true})
	spacer()
	button("Fixed Right", {"variant": "primary", "size": "sm"})
	row_end()
	label("Push top and bottom apart in a fixed-height column (box height: 130)")
	box_begin({"dir": "column", "height": 130, "width": "fill", "pad": 10, "bg": "background", "radius": 8})
	secondary("Top content: near the top edge")
	spacer()
	secondary("Bottom content: spacer() absorbs the vertical space in between")
	box_end()


func _prev_gap() -> void:
	label("Inside row: precise spacing with gap(4), gap(20), gap(40)")
	row_begin({"width": "fill", "align": "center", "pad": 10, "bg": "background", "radius": 8})
	badge("Start", {"tone": "neutral"})
	gap(4)
	badge("+4px", {"tone": "info"})
	gap(20)
	badge("+20px", {"tone": "accent"})
	gap(40)
	badge("+40px", {"tone": "success"})
	row_end()
	label("Inside column: gap(size) becomes vertical spacing automatically")
	column_begin({"width": "fill", "gap": 0, "pad": 8, "bg": "background", "radius": 8})
	text("First row (gap 0)")
	gap(12)
	text("gap(12) called above")
	gap(24)
	text("gap(24) called above")
	column_end()


func _prev_separator() -> void:
	column_begin({"width": "fill", "gap": 10})
	label("Section 1: Account and Sign-in")
	text("Manage your password, two-factor authentication, and signed-in devices.", {"color": "text_secondary", "width": "fill"})
	separator()
	label("Section 2: Notification Preferences")
	text("Configure email, desktop pop-up, and sound alert rules.", {"color": "text_secondary", "width": "fill"})
	separator()
	row_begin({"width": "fill", "height": 36, "gap": 12, "align": "center", "justify": "center"})
	label("Left Inline Section")
	separator()
	label("Middle Section (vertical divider)")
	separator()
	label("Right Inline Section")
	row_end()
	column_end()


# ---------- Typography previews ----------

func _prev_text() -> void:
	text("This is body font text with width: \"fill\" and line_height: 1.55, so long paragraphs wrap naturally to the container width with comfortable reading line spacing. CUI renders Latin letters and CJK characters together through system font fallback.", {"font": "body", "size": 14, "width": "fill", "line_height": 1.55})
	row_begin({"width": "fill", "gap": 24, "wrap": true, "align": "center"})
	text("display 28pt", {"font": "display", "size": 28})
	text("medium 18pt accent color", {"font": "medium", "size": 18, "color": "accent"})
	text("mono 13pt: const x = 1", {"font": "mono", "size": 13})
	row_end()
	column_begin({"width": "fill", "gap": 6})
	text("Centered align: \"center\" · supports semantic color token \"success\"", {"align": "center", "color": "success", "width": "fill"})
	text("Right-aligned tabular numbers align: \"end\" tabular: true ->  009,876.50", {"align": "end", "tabular": true, "width": "fill", "font": "mono"})
	text("Single-line nowrap ellipsis demo: this text exceeds the 240-point width limit, so its tail is truncated with an ellipsis and the full text appears in a tooltip on hover.", {"width": 240, "nowrap": true, "color": "text_secondary"})
	column_end()


func _prev_heading() -> void:
	heading("Level 1 · Page Title (heading level 1)", 1)
	heading("Level 2 · Section Heading (heading level 2)", 2)
	heading("Level 3 · Subsection Heading (heading level 3)", 3)
	heading("Level 4 · Card Title (heading level 4)", 4)
	secondary("Above are heading(text, 1..4) calls; font size and font role come from the active theme and scale with font_scale.")


func _prev_label() -> void:
	label("label() uses MEDIUM weight, suited for field names and subsection titles")
	row_begin({"width": "fill", "gap": 12, "align": "center", "pad": 10, "bg": "background", "radius": 8})
	label("Workspace Name")
	input("label_demo_input", {"text": "GodotCUI Design Guidelines", "width": 260, "clearable": true})
	secondary("An input field for comparison on the right")
	row_end()
	row_begin({"gap": 20, "wrap": true})
	label("Regular Label One")
	label("Regular Label Two")
	secondary("Comparison: secondary() uses a softer color")
	row_end()


func _prev_secondary() -> void:
	column_begin({"width": "fill", "gap": 8})
	heading("Typical Uses of Secondary Text", 3)
	secondary("This is a page subtitle describing purpose and scope, colored with the TEXT_SECONDARY token.")
	row_begin({"gap": 8, "align": "center", "wrap": true})
	label("Project Status")
	secondary("· Updated 5 minutes ago · Owner: Client Engineering")
	row_end()
	secondary("Compare dark and light themes: after clicking the theme button in the top-right corner, secondary text color adapts contrast automatically.")
	column_end()


func _prev_muted() -> void:
	column_begin({"width": "fill", "gap": 6})
	label("Below is low-emphasis helper text (muted)")
	muted("Tip: press Ctrl+S to save quickly; all changes sync to your cloud drafts automatically.")
	muted("Version v2.4.0 · Built 2027-01-01 09:30 · See overview for font info")
	row_begin({"gap": 6, "align": "center"})
	label("Shortcut Note")
	muted("Alt + F4")
	secondary("vs. secondary comparison")
	row_end()
	column_end()


func _prev_code() -> void:
	row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
	text("Inline code inside prose: ")
	code("CuiView")
	text("inherits from Godot's")
	code("Control")
	text(", and calling")
	code("button(\"OK\", {\"variant\": \"primary\"})")
	text("creates a primary button.")
	row_end()
	column_begin({"width": "fill", "gap": 10, "pad": 10, "bg": "background", "radius": 8})
	row_begin({"gap": 8, "align": "center", "wrap": true})
	code("opts")
	code("default_date")
	code("accessibility_enabled")
	code("font_scale")
	code("mono font style")
	row_end()
	text("For multi-line code blocks use the box + mono text pattern below (code() is a non-wrapping inline pill).", {"font": "mono", "size": 12, "color": "text_secondary", "width": "fill"})
	column_end()


func _prev_link() -> void:
	var n := link_clicks
	row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
	text("Inline text link example: read the")
	if link("CUI User Guide"):
		link_clicks += 1
		last_event = "Clicked the CUI User Guide link"
	text("and the")
	if link("GDExtension Docs"):
		link_clicks += 1
		last_event = "Clicked the GDExtension Docs link"
	text("to learn more, or")
	if link("jump straight to the Button page"):
		link_clicks += 1
		last_event = "Navigated to the button page via link"
		go_to_page("button")
	text(".")
	row_end()
	secondary("Links clicked %d times on this page · last_event: %s" % [link_clicks, last_event])

# ---------- Action and feedback previews ----------

func _prev_button() -> void:
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if button("Primary Button", {"variant": "primary", "icon": "sparkles", "shortcut": "Ctrl P", "tooltip": "Smoke test click target"}):
		primary_clicks += 1
		last_event = "Primary button clicked (%d times total)" % primary_clicks
	preview_rects["demo_primary_btn"] = get_last_rect()
	if button("Default", {"variant": "default"}):
		last_event = "Clicked the default variant"
		preview_rects["demo_default_btn"] = get_last_rect()
	if button("Outline", {"variant": "outline"}):
		last_event = "Clicked the outline variant"
	if button("Danger", {"variant": "danger", "icon": "trash"}):
		last_event = "Clicked the danger variant"
	row_end()

	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if button("Secondary", {"variant": "secondary", "icon_right": "arrow_right"}):
		last_event = "Clicked the secondary variant"
	if button("Ghost", {"variant": "ghost"}):
		last_event = "Clicked the ghost variant"
	if button("Link", {"variant": "link"}):
		last_event = "Clicked the link variant button"
	button("Selected", {"variant": "secondary", "selected": true, "icon": "check"})
	row_end()

	label("Size presets")
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	button("Small sm", {"size": "sm", "variant": "outline"})
	button("Default md", {"size": "md", "variant": "outline"})
	button("Large lg", {"size": "lg", "variant": "outline"})
	row_end()

	label("Icons, shortcuts, loading, and disabled states")
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	button("Left Icon", {"icon": "star", "variant": "secondary"})
	button("Right Arrow", {"icon_right": "arrow_right", "variant": "primary"})
	button("Shortcut", {"shortcut": "Ctrl S", "variant": "outline", "tooltip": "Save document"})
	button("Loading", {"loading": true, "variant": "secondary"})
	button("Disabled", {"disabled": true, "variant": "primary"})
	row_end()

	secondary("Primary button click count primary_clicks = %d (try clicking Primary Button above)" % primary_clicks)


func _prev_icon_button() -> void:
	label("Common icon buttons (variant: ghost / secondary / outline)")
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if icon_button("heart", {"variant": "secondary", "tooltip": "Like"}):
		heart_likes += 1
		last_event = "icon_button liked x%d" % heart_likes
	icon_button("star", {"variant": "ghost", "tooltip": "Favorite"})
	icon_button("settings", {"variant": "outline", "tooltip": "Settings"})
	icon_button("bell", {"variant": "ghost", "tooltip": "Notifications"})
	icon_button("copy", {"variant": "secondary", "tooltip": "Copy"})
	icon_button("search", {"variant": "ghost", "tooltip": "Search"})
	icon_button("refresh", {"variant": "outline", "tooltip": "Refresh"})
	icon_button("trash", {"variant": "danger", "tooltip": "Delete"})
	row_end()

	label("Sizes, selected state, and disabled state (distinct tooltips keep ids unique)")
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	icon_button("plus", {"size": "sm", "tooltip": "sm add"})
	icon_button("plus", {"size": "md", "tooltip": "md add"})
	icon_button("plus", {"size": "lg", "tooltip": "lg add"})
	icon_button("check", {"selected": true, "tooltip": "Enabled"})
	icon_button("lock", {"disabled": true, "tooltip": "Locked"})
	icon_button("pencil", {"variant": "primary", "tooltip": "Edit"})
	row_end()
	secondary("Total likes: %d" % heart_likes)


func _prev_badge() -> void:
	label("9 semantic tones")
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	for t in ["neutral", "info", "success", "warning", "danger", "violet", "teal", "rose", "accent"]:
		badge(t, {"tone": t})
	row_end()
	label("dot status indicators and solid style")
	row_begin({"width": "fill", "gap": 8, "wrap": true, "align": "center"})
	badge("Online Service", {"tone": "success", "dot": true})
	badge("Queued", {"tone": "warning", "dot": true})
	badge("Disconnected", {"tone": "danger", "dot": true})
	badge("NEW", {"tone": "accent", "solid": true})
	badge("PRO", {"tone": "violet", "solid": true})
	badge("Stable", {"tone": "success", "solid": true})
	row_end()
	label("icon, size variants, and inline text")
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	badge("Small sm", {"size": "sm", "tone": "info", "icon": "info"})
	badge("Default md", {"tone": "neutral", "icon": "star"})
	badge("Large lg", {"size": "lg", "tone": "accent", "icon": "sparkles"})
	text("Version tag in body text: ", {"size": 13})
	badge("v4.7.2", {"size": "sm", "tone": "success"})
	row_end()


func _prev_progress() -> void:
	var pv: float = slider("prog_demo_slider", "Drag to adjust progress", 0.0, 100.0, 65.0, {"step": 1.0, "show_value": true, "width": "fill"})
	progress(pv / 100.0, {"label": "Task progress (tone: accent)", "show_value": true, "tone": "accent", "width": "fill"})
	row_begin({"width": "fill", "gap": 16, "wrap": true})
	column_begin({"width": "fill", "gap": 8})
	progress(pv / 100.0, {"label": "success", "tone": "success", "show_value": true})
	progress(pv / 100.0, {"label": "warning", "tone": "warning", "show_value": true})
	progress(pv / 100.0, {"label": "danger · dither", "tone": "danger", "dither": true, "height": 12.0})
	column_end()
	column_begin({"width": "fill", "gap": 8})
	progress(pv / 100.0, {"label": "info · height 14", "tone": "info", "height": 14.0})
	progress(0.0, {"label": "indeterminate animation", "indeterminate": true, "tone": "accent"})
	muted("When indeterminate is true, value is ignored and a looping animation indicates waiting.")
	column_end()
	row_end()
	secondary("Current progress = %.1f%% (normalized 0..1 input: %.2f)" % [pv, pv / 100.0])


# ---------- Form control previews ----------

func _prev_checkbox() -> void:
	var cb1 := checkbox("cb_page_normal", "Enable desktop notifications", true)
	var cb2 := checkbox("cb_page_desc", "Receive product update emails", true, {"description": "At most one per month, never marketing spam"})
	var cb3 := checkbox("cb_page_indet", "Some items selected (indeterminate)", false, {"indeterminate": true})
	checkbox("cb_page_dis1", "Disabled unchecked", false, {"disabled": true})
	checkbox("cb_page_dis2", "Disabled checked", true, {"disabled": true})
	var sel: Array[String] = []
	if cb1: sel.append("Desktop notifications")
	if cb2: sel.append("Update emails")
	secondary("Selected items: %s · indeterminate example bool = %s (indeterminate only affects the visual marker)" % [", ".join(sel) if sel.size() > 0 else "None", str(cb3)])


func _prev_toggle() -> void:
	var t1 := toggle("toggle_page_1", "Sync dark theme (sample toggle)", true)
	var t2 := toggle("toggle_page_2", "Autosave drafts", true, {"description": "Automatically save unsubmitted changes every 30 seconds; toggling takes effect immediately"})
	toggle("toggle_page_3", "Locked by policy", false, {"disabled": true})
	toggle("toggle_page_4", "Disabled but kept on", true, {"disabled": true})
	secondary("Return values: sample toggle = %s, autosave = %s" % ["on" if t1 else "off", "on" if t2 else "off"])


func _prev_slider() -> void:
	var s1 := slider("slider_page_vol", "Volume (step: 1)", 0.0, 100.0, 60.0, {"step": 1.0, "show_value": true, "width": "fill"})
	var s2 := slider("slider_page_op", "Opacity (format: \"%.2f\")", 0.0, 1.0, 0.75, {"step": 0.05, "show_value": true, "format": "%.2f", "width": "fill"})
	var s3 := slider("slider_page_step", "Angle (step: 15)", 0.0, 360.0, 90.0, {"step": 15.0, "show_value": true, "width": "fill"})
	slider("slider_page_dis", "Disabled slider", 0.0, 10.0, 3.0, {"show_value": true, "disabled": true, "width": "fill"})
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	badge("Volume %d" % int(round(s1)), {"tone": "accent"})
	badge("Opacity %.2f" % s2, {"tone": "info"})
	badge("Angle %d°" % int(round(s3)), {"tone": "success"})
	row_end()


func _prev_select() -> void:
	row_begin({"width": "fill", "gap": 20, "align": "start"})
	column_begin({"width": 340, "gap": 10})
	var i1 := select("select_page_basic", PackedStringArray(["Low (performance first)", "Medium (balanced)", "High (best quality)"]), 1, {"label": "Quality preset (basic)", "width": "fill"})
	var i2 := select("select_page_icons", PackedStringArray(["Light mode", "Dark mode", "Favorites", "Following"]), 0, {"label": "With icons array", "icons": ["sun", "moon", "star", "heart"], "width": "fill"})
	column_end()
	column_begin({"width": 340, "gap": 10})
	var cities := PackedStringArray(["Beijing", "Shanghai", "Shenzhen", "Hangzhou", "Chengdu", "Guangzhou", "Nanjing"])
	var i3 := select("select_page_search", cities, 0, {"label": "searchable dropdown", "searchable": true, "placeholder": "Search cities...", "width": "fill"})
	select("select_page_dis", PackedStringArray(["Unavailable A", "Unavailable B"]), 0, {"label": "Disabled dropdown", "disabled": true, "width": "fill"})
	label("Current selection indices: quality %d · icon %d · city %d" % [i1, i2, i3])
	column_end()
	row_end()
	secondary("Clicking a dropdown opens a list inside the CUI canvas; select returns the current 0-based selected index.")


func _prev_input() -> void:
	row_begin({"width": "fill", "gap": 20, "align": "start"})
	column_begin({"width": 360, "gap": 10})
	var name_v := input("input_page_main", {"label": "Basic username input", "placeholder": "Type text...", "icon": "user", "hint": "Supports Godot IME input and clearable one-click clear", "clearable": true, "width": "fill", "text": "CUI Developer"})
	preview_rects["input_main"] = get_last_rect()
	input("input_page_pre", {"label": "prefix / suffix / badge", "placeholder": "0.00", "prefix": "¥", "suffix": "CNY", "badge": "RMB", "badge_tone": "accent", "width": "fill"})
	var pwd_v := input("input_page_pwd", {"label": "Password mode", "placeholder": "Enter password", "icon": "lock", "password": true, "clearable": true, "width": "fill"})
	column_end()
	column_begin({"width": 360, "gap": 10})
	input("input_page_err", {"label": "Error state", "text": "not-an-email", "icon": "warning", "error": "Invalid email format, check the @ symbol", "width": "fill"})
	input("input_page_dis", {"label": "Disabled state", "text": "Read-only and non-editable", "disabled": true, "width": "fill"})
	var max_v := input("input_page_max", {"label": "read_only + max_length", "text": "Max 24 bytes", "read_only": true, "max_length": 24, "hint": "read_only text can be focused and copied but not edited", "width": "fill"})
	column_end()
	row_end()
	secondary("Live values: username \"%s\" · password length %d chars (never echoed) · read-only text length %d" % [name_v, pwd_v.length(), max_v.length()])


func _prev_textarea() -> void:
	var bio := textarea("textarea_page_main", {
		"label": "Bio (height: 120)",
		"placeholder": "Write a short introduction...",
		"text": "CUI textarea supports multi-line input, automatic wrapping, and internal scrolling.\nPress plain Enter for a newline, or Ctrl+Enter to emit text_submitted.",
		"height": 120, "width": "fill", "hint": "Tip: type text and scroll to check caret position",
	})
	textarea("textarea_page_ro", {"label": "Read-only textarea (read_only: true)", "text": "This text demonstrates a read-only textarea with height set to 68 points.", "height": 68, "width": "fill", "read_only": true})
	secondary("Main textarea length: %d characters (press Ctrl+Enter to trigger text_submitted and update last_event)" % bio.length())


func _prev_search() -> void:
	var sq := search("search_page_main", {"label": "Search Component Catalog", "placeholder": "Type a keyword to filter below, e.g. button / form...", "width": "fill"})
	var all_names := PackedStringArray()
	for pid in _flat_ids():
		all_names.append("%s (%s)" % [pid, _item_title(pid)])
	var matches: Array[String] = []
	var q := sq.strip_edges().to_lower()
	for s in all_names:
		if q == "" or s.to_lower().contains(q):
			matches.append(s)
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	secondary("%d matching components: " % matches.size())
	for i in mini(matches.size(), 6):
		badge(matches[i], {"size": "sm", "tone": "info"})
	if matches.size() > 6:
		muted("...and %d items total" % matches.size())
	row_end()
	search("search_page_compact", {"placeholder": "Compact width: 300", "width": 300, "hint": "CUI forces the search icon and clear button"})

# ---------- Image and media previews ----------

func _ensure_sv_demo() -> SubViewport:
	if is_instance_valid(_sv_demo):
		return _sv_demo
	_sv_state = {"clicks": 0, "hover_pos": Vector2.ZERO, "slider": 35.0, "glow": false, "dots": []}
	var sv := SubViewport.new()
	sv.size = Vector2i(640, 360)
	sv.transparent_bg = false
	add_child(sv)
	_sv_demo = sv

	var bg := ColorRect.new()
	bg.color = Color("#eef2ff")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sv.add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	sv.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var title := Label.new()
	title.text = "Native Godot Controls · Running Inside SubViewport"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#1e293b"))
	vb.add_child(title)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	vb.add_child(hb)

	var btn := Button.new()
	btn.text = "Godot Button: clicked 0 times"
	btn.custom_minimum_size = Vector2(190, 36)
	var st := _sv_state
	btn.pressed.connect(func() -> void:
		st["clicks"] = int(st["clicks"]) + 1
		btn.text = "Godot Button: clicked %d times" % int(st["clicks"])
		last_event = "Godot button inside SubViewport clicked: %d times" % int(st["clicks"])
	)
	hb.add_child(btn)

	var cb := CheckBox.new()
	cb.text = "Toggle background color"
	cb.add_theme_color_override("font_color", Color("#1e293b"))
	cb.add_theme_color_override("font_checked_color", Color("#1e293b"))
	cb.toggled.connect(func(on: bool) -> void:
		st["glow"] = on
		bg.color = Color("#dcfce7") if on else Color("#eef2ff")
	)
	hb.add_child(cb)

	var le := LineEdit.new()
	le.placeholder_text = "Click here to type (try keyboard and IME)..."
	le.custom_minimum_size = Vector2(0, 36)
	le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	le.text_changed.connect(func(t: String) -> void:
		last_event = "LineEdit inside SubViewport input: %s" % t
	)
	vb.add_child(le)

	var hb2 := HBoxContainer.new()
	hb2.add_theme_constant_override("separation", 12)
	vb.add_child(hb2)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 100.0
	sl.value = 35.0
	sl.custom_minimum_size = Vector2(260, 32)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sl_label := Label.new()
	sl_label.text = "Slider 35%"
	sl_label.add_theme_color_override("font_color", Color("#1e293b"))
	sl.value_changed.connect(func(v: float) -> void:
		st["slider"] = v
		sl_label.text = "Slider %d%%" % int(round(v))
	)
	hb2.add_child(sl)
	hb2.add_child(sl_label)

	var pad := ColorRect.new()
	pad.color = Color("#1e293b")
	pad.custom_minimum_size = Vector2(0, 168)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pad.mouse_default_cursor_shape = Control.CURSOR_CROSS
	pad.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			st["dots"].append(ev.position)
			pad.queue_redraw()
		elif ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			st["dots"].append(ev.position)
			pad.queue_redraw()
	)
	pad.draw.connect(func() -> void:
		pad.draw_string(ThemeDB.fallback_font, Vector2(12, 24), "Hold and drag left mouse button to draw on this dark canvas (received via Godot Control._gui_input)", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93c5fd"))
		var pts: Array = st["dots"]
		if pts.size() > 1:
			pad.draw_polyline(PackedVector2Array(pts), Color("#38bdf8"), 3.0, true)
	)
	vb.add_child(pad)
	return sv


func _prev_subviewport() -> void:
	column_begin({"width": "fill", "gap": 10, "align": "start"})
	row_begin({"width": "fill", "gap": 8, "align": "center", "wrap": true})
	if button("Interactive forwarding: %s" % ("On" if _sv_interactive else "Off"), {"variant": "primary" if _sv_interactive else "outline", "size": "sm"}):
		_sv_interactive = not _sv_interactive
		last_event = "subviewport interactive = %s" % str(_sv_interactive)
	for f in ["contain", "stretch", "cover"]:
		var sel: bool = _sv_fit == f
		if button("fit: %s" % f, {"variant": "primary" if sel else "outline", "size": "sm"}):
			_sv_fit = f
	row_end()
	text("Click buttons below, toggle the checkbox, type into the input, drag the slider, and doodle on the dark canvas directly. Click anywhere outside the slot to return keyboard focus to CUI (verify with the search box above).", {"width": "fill", "size": 13, "color": "text_secondary"})
	var sv := _ensure_sv_demo()
	var r := subviewport("demo_sv_main", sv, {"width": 640, "height": 360, "fit": _sv_fit, "radius": 10, "interactive": _sv_interactive})
	_sv_last_info = r
	muted("hovered=%s focused=%s rect=%s size=%s · click the search box above to return keyboard focus to CUI when focus is inside the slot" % [str(r["hovered"]), str(r["focused"]), str(r["rect"].size), str(r["size"])])
	column_end()


func _prev_image() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	muted("Switch tint color: ")
	for i in IMG_TINTS.size():
		var is_sel := img_tint_idx == i
		if button(str(IMG_TINTS[i]["name"]), {"variant": "primary" if is_sel else "outline", "size": "sm", "selected": is_sel}):
			img_tint_idx = i
			last_event = "image tint changed: %s" % str(IMG_TINTS[i]["name"])
	row_end()

	var img_opts := {"width": 400, "height": 250, "radius": 12}
	if img_tint_idx > 0:
		img_opts["tint"] = IMG_TINTS[img_tint_idx]["color"]
	row_begin({"width": "fill", "gap": 16, "align": "start", "wrap": true})
	column_begin({"width": 400, "gap": 6})
	label("Sample landscape (640x400 procedural) · radius: 12")
	image(demo_img, img_opts)
	muted("Current tint: %s" % str(IMG_TINTS[img_tint_idx]["name"]))
	column_end()
	column_begin({"width": 220, "gap": 10})
	label("Small rounded avatars / cards")
	row_begin({"gap": 12, "align": "center"})
	image(demo_img, {"width": 110, "height": 110, "radius": 55})
	image(demo_img, {"width": 88, "height": 88, "radius": 12})
	row_end()
	secondary("Circular avatar radius: 55 and small card radius: 12. All image calls share the same cached handle.")
	var st := get_stats()
	muted("%d cache entries · %d live texture handles" % [int(st["image_cache_size"]), int(st["image_handles"])])
	column_end()
	row_end()


func _prev_image_viewer() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	if button("Checkerboard: %s" % ("On" if viewer_checkerboard else "Off"), {"variant": "secondary" if viewer_checkerboard else "outline", "size": "sm", "selected": viewer_checkerboard}):
		viewer_checkerboard = not viewer_checkerboard
		last_event = "image_viewer checkerboard = %s" % viewer_checkerboard
	if button("Toolbar: %s" % ("Hidden" if viewer_no_toolbar else "Visible"), {"variant": "secondary" if not viewer_no_toolbar else "outline", "size": "sm", "selected": not viewer_no_toolbar}):
		viewer_no_toolbar = not viewer_no_toolbar
	if button("Clear & Rebuild Image Cache", {"variant": "outline", "size": "sm", "icon": "refresh"}):
		clear_image_cache()
		last_event = "Called clear_image_cache(); texture handles rebuild next frame"
	secondary("Wheel to zoom · drag to pan · double-click for fit/100%")
	row_end()
	if image_viewer("img_viewer_main", demo_img, {"width": "fill", "height": 280, "max_zoom": 12.0, "checkerboard": viewer_checkerboard, "no_toolbar": viewer_no_toolbar}):
		last_event = "image_viewer zoom/pan view updated"
	secondary("Tip: viewer view state survives font restarts when toggling use_godot_fonts, and image handles rebuild lazily.")


func _prev_signature_pad() -> void:
	var opts := {"width": "fill", "height": 190, "placeholder": "Hold and drag the left mouse button here to sign..."}
	if sig_ink_mode == 1:
		opts["ink"] = Color(0.15, 0.28, 0.9)
	elif sig_ink_mode == 2:
		opts["ink"] = Color(0.85, 0.2, 0.25)
	if signature_pad("sig_page_main", opts):
		last_event = "signature_pad drawing strokes..."
	var data := get_signature_points("sig_page_main")
	var pts: PackedVector2Array = data["points"]
	var stroke_ends: PackedInt32Array = data["stroke_ends"]
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	muted("Ink color: ")
	for i in 3:
		var nm: String = ["Default Foreground", "Indigo", "Vermilion"][i]
		if button(nm, {"size": "sm", "variant": "primary" if sig_ink_mode == i else "outline"}):
			sig_ink_mode = i
	spacer()
	if button("Clear Signature (clear_signature)", {"variant": "outline", "icon": "trash"}):
		clear_signature("sig_page_main")
		last_event = "Called clear_signature(\"sig_page_main\") to clear signature"
	row_end()
	secondary("Live stroke data: stroke_count = %d strokes · points = %d points · last stroke_ends = %d" % [int(data["stroke_count"]), pts.size(), stroke_ends[stroke_ends.size() - 1] if stroke_ends.size() > 0 else 0])


# ---------- Date, emoji, and terminal previews ----------

func _prev_calendar() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center"})
	muted("date_locale switch: ")
	var cur_zh := date_locale.begins_with("zh") or (date_locale == "" and OS.get_locale().begins_with("zh"))
	if button("Chinese (zh)", {"variant": "primary" if cur_zh else "outline", "size": "sm"}):
		date_locale = "zh"
		last_event = "date_locale switched to \"zh\""
	if button("English (en)", {"variant": "primary" if not cur_zh else "outline", "size": "sm"}):
		date_locale = "en"
		last_event = "date_locale switched to \"en\""
	spacer()
	secondary("Current date_locale = \"%s\"" % date_locale)
	row_end()

	row_begin({"width": "fill", "gap": 24, "align": "start"})
	box_begin({"dir": "column", "width": 320, "gap": 0, "pad": 12, "bg": "background", "border": 1.0, "border_color": "border", "radius": 10})
	cal_date = calendar("cal_page_main", {"year": 2027, "month": 1, "day": 1}, {})
	box_end()
	column_begin({"width": "fill", "gap": 8})
	label("Currently selected date dictionary")
	code("{year: %d, month: %d, day: %d}" % [int(cal_date["year"]), int(cal_date["month"]), int(cal_date["day"])])
	text("calendar returns the selected date on each call; clicking a date above updates internal date_state immediately and emits date_changed(id, date). The Chinese/English buttons modify the date_locale property directly without restarting the CUI context.", {"width": "fill", "color": "text_secondary"})
	secondary("Note: calendar does not update last_id, so do not call get_last_rect() immediately after it.")
	column_end()
	row_end()


func _prev_date_picker() -> void:
	row_begin({"width": "fill", "gap": 24, "align": "start"})
	column_begin({"width": 300, "gap": 6})
	dp_date_a = date_picker("dp_page_start", {"year": 2027, "month": 5, "day": 1}, {"label": "Departure Date (label + width)", "placeholder": "Select departure date", "width": "fill"})
	muted("Click the field to open the embedded calendar")
	column_end()
	column_begin({"width": 300, "gap": 6})
	dp_date_b = date_picker("dp_page_end", {"year": 2027, "month": 5, "day": 7}, {"label": "Return Date (follows date_locale)", "placeholder": "Select return date", "width": "fill"})
	muted("Popup text also switches when date_locale changes")
	column_end()
	row_end()
	separator()
	_kv_row("Departure date dp_date_a", "%04d-%02d-%02d" % [int(dp_date_a["year"]), int(dp_date_a["month"]), int(dp_date_a["day"])])
	_kv_row("Return date dp_date_b", "%04d-%02d-%02d" % [int(dp_date_b["year"]), int(dp_date_b["month"]), int(dp_date_b["day"])])
	_kv_row("Current date_locale", "\"%s\" (switch it on the calendar page and return here to check)" % date_locale)


func _prev_emoji() -> void:
	label("Color emoji at different sizes")
	row_begin({"width": "fill", "gap": 22, "align": "end", "wrap": true})
	for item in [["😀", 24], ["🎉", 32], ["🚀", 44], ["🔥", 56], ["✨", 68], ["🌈", 80]]:
		column_begin({"gap": 4, "align": "center"})
		emoji(str(item[0]), {"size": int(item[1])})
		muted("size %d" % int(item[1]))
		column_end()
	row_end()
	label("More color emoji combinations")
	row_begin({"width": "fill", "gap": 14, "wrap": true, "align": "center"})
	for e in ["🎨", "🎮", "🎧", "📱", "💻", "🔔", "🌏", "🍀", "🐱", "🍰", "☕", "🏆", "❤️", "💡", "⭐"]:
		emoji(e, {"size": 34})
	row_end()
	row_begin({"width": "fill", "gap": 10, "align": "center"})
	emoji("🎉", {"size": 30})
	text("Color emoji rendering: load_emoji defaults to true, rendered directly by Godot TextServer using the system color font (Windows seguiemj.ttf, COLR v1 gradients).", {"width": "fill"})
	row_end()


func _prev_emoji_picker() -> void:
	row_begin({"width": "fill", "gap": 24, "align": "start"})
	column_begin({"width": 380, "gap": 6})
	var picked := emoji_picker("emoji_picker_main", {"width": 380, "height": 250, "size": 24, "placeholder": "Search emoji...", "empty_text": "No matching emoji found", "hint": "Click any emoji above to select"})
	if picked != "":
		picked_emoji = picked
		last_event = "emoji_picker selected %s" % picked
	column_end()
	column_begin({"width": "fill", "gap": 10, "align": "start"})
	label("Live echo of selected emoji")
	box_begin({"dir": "column", "width": 120, "height": 110, "bg": "background", "border": 1.0, "border_color": "border", "radius": 12, "align": "center", "justify": "center"})
	emoji(picked_emoji, {"size": 64})
	box_end()
	label("Selection (left) in Unicode code point")
	code("U+%05X · %d bytes" % [picked_emoji.unicode_at(0), picked_emoji.to_utf8_buffer().size()])
	secondary("emoji_picker returns a UTF-8 string on the frame an emoji is picked, and an empty string otherwise. Try switching skin tones or opening the Recent tab.")
	column_end()
	row_end()


func _prev_terminal() -> void:
	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	if button("Write Sample Output", {"variant": "primary", "size": "sm", "icon": "plus"}):
		terminal_write("term_main", "\u001b[32m[OK]\u001b[0m Build finished -> bin/libcui_godot.dll (%.2f MB)\n\u001b[90m     10 files compiled, 0 warnings, 0 errors. ANSI colors & tabs supported.\u001b[0m\n" % (5.2 + float(term_cmd_count % 5) * 0.1))
		last_event = "Button called terminal_write to write sample output"
	if button("Clear Terminal", {"variant": "outline", "size": "sm", "icon": "trash"}):
		terminal_clear("term_main")
		last_event = "Button called terminal_clear to clear terminal buffer"
	spacer()
	muted("Type help / hello / stats / clear in the terminal and press Enter")
	row_end()
	terminal("term_main", {"width": "fill", "height": 250, "size": 13, "prompt": "cui$ "})
	secondary("Commands run: %d · click the terminal to focus, type help / hello / stats / clear and press Enter · Ctrl+C interrupts · non-ASCII commands show in the status bar" % term_cmd_count)


# ---------- System integration previews ----------

func _prev_dropzone() -> void:
	var files := dropzone("dropzone_page_main", {
		"accept": "png;jpg;jpeg;pdf;txt",
		"title": "Drag files here, or click the dropzone",
		"description": "accept = \"png;jpg;jpeg;pdf;txt\"; extensions outside this list are filtered out",
		"height": 150, "width": "fill", "open_on_click": false,
	})
	_drop_rect = get_last_rect()
	preview_rects["dropzone"] = _drop_rect
	if not files.is_empty():
		last_event = "dropzone returned %d file(s) this frame" % files.size()

	row_begin({"width": "fill", "gap": 10, "align": "center", "wrap": true})
	if button("Inject Simulated Files", {"variant": "primary", "size": "sm", "icon": "sparkles", "tooltip": "Drop 3 mixed-extension paths at the dropzone center"}):
		_inject_simulated_drop(PackedStringArray(["C:/Users/demo/Pictures/sunset.png", "C:/Users/demo/Docs/spec.pdf", "C:/Users/demo/tools/setup.exe"]))
	if button("Inject Unsupported Type (.zip)", {"variant": "outline", "size": "sm"}):
		_inject_simulated_drop(PackedStringArray(["C:/Users/demo/archive.zip"]))
	spacer()
	secondary("drop_files(paths, local_pos) uses view logical coordinates")
	row_end()

	box_begin({"dir": "column", "width": "fill", "gap": 4, "pad": 10, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8})
	label("Dropzone event log (dropzone_files_dropped / dropzone_clicked)")
	if drop_events.is_empty():
		muted("No events yet: drag files directly from your OS file manager, or click Inject Simulated Files above.")
	for i in mini(drop_events.size(), 5):
		text("• " + drop_events[i], {"font": "mono", "size": 12, "width": "fill"})
	box_end()


func _inject_simulated_drop(paths: PackedStringArray) -> void:
	var center := Vector2(520, 330)
	if _drop_rect.size.x > 0.0 and _drop_rect.size.y > 0.0:
		center = _drop_rect.get_center()
	_pending_drop = {"paths": paths, "pos": center}
	last_event = "Requested simulated drop of %d file(s) at (%d, %d)" % [paths.size(), int(center.x), int(center.y)]
	request_frame()


func _prev_file_dialog() -> void:
	row_begin({"width": "fill", "gap": 10, "wrap": true, "align": "center"})
	if button("Open File (open_file)", {"variant": "primary", "icon": "search"}):
		open_file_dialog({"mode": "open_file", "title": "Select a File", "filters": ["*.png;*.jpg", "*.pdf", "*.*"], "tag": "demo_open_one"})
		last_event = "Requested native dialog (open_file)"
	if button("Open Multiple (open_files)", {"variant": "outline"}):
		open_file_dialog({"mode": "open_files", "title": "Select Multiple Images", "filters": ["*.png;*.jpg;*.jpeg"], "tag": "demo_open_multi"})
		last_event = "Requested native dialog (open_files)"
	if button("Select Directory (open_dir)", {"variant": "outline"}):
		open_file_dialog({"mode": "open_dir", "title": "Select Project Directory", "tag": "demo_open_dir"})
		last_event = "Requested native dialog (open_dir)"
	if button("Save As (save_file)", {"variant": "secondary"}):
		open_file_dialog({"mode": "save_file", "title": "Export Document As", "filename": "cui_export.txt", "filters": ["*.txt"], "tag": "demo_save"})
		last_event = "Requested native dialog (save_file)"
	row_end()

	box_begin({"dir": "column", "width": "fill", "gap": 6, "pad": 12, "bg": "background", "border": 1.0, "border_color": "border", "radius": 8})
	label("file_dialog_result live echo")
	text(dialog_status, {"font": "mono", "size": 12, "width": "fill"})
	box_end()
	muted("Note: the buttons above open real OS modal dialogs for manual testing; automated tests never click them. Cancelling still invokes the callback with ok=false.")


func _prev_title_bar() -> void:
	column_begin({"width": "fill", "gap": 12, "align": "start"})
	label("Live preview (pure CUI title bar component; does not touch the OS window)")
	box_begin({"dir": "column", "width": "fill", "gap": 0, "bg": "surface", "border": 1.0, "border_color": "border_strong", "radius": 10})
	title_bar_begin("doc_titlebar_main", {"title": "GodotCUI Workspace", "icon": "sparkles"})
	badge("Custom Area", {"tone": "accent", "size": "sm"})
	spacer()
	if button("New", {"variant": "ghost", "size": "sm", "icon": "plus"}):
		_tb_clicks["new"] = int(_tb_clicks.get("new", 0)) + 1
		last_event = "Title bar New button clicked %d times" % int(_tb_clicks["new"])
		request_frame()
	if icon_button("search", {"variant": "ghost", "size": "sm", "tooltip": "Search"}):
		_tb_clicks["search"] = int(_tb_clicks.get("search", 0)) + 1
		last_event = "Title bar search icon button clicked %d times" % int(_tb_clicks["search"])
		request_frame()
	if icon_button("settings", {"variant": "ghost", "size": "sm", "tooltip": "Settings"}):
		_tb_clicks["settings"] = int(_tb_clicks.get("settings", 0)) + 1
		last_event = "Title bar settings icon button clicked %d times" % int(_tb_clicks["settings"])
		request_frame()
	title_bar_end()
	box_begin({"dir": "column", "width": "fill", "gap": 8, "pad": 18, "bg": "background"})
	heading("Title Bar Container title_bar_begin", 3)
	text("title_bar_begin only draws the CUI title bar container and the controls you put inside it: it does not change the owning Window's FLAG_BORDERLESS, does not start native window dragging, and does not manage OS minimize / maximize / close buttons. Try clicking New and the two icon buttons in the title bar above -- all are ordinary CUI control callbacks.", {"width": "fill", "size": 13, "color": "text_secondary"})
	muted("Cumulative in-page button clicks: %s" % str(_tb_clicks))
	box_end()
	box_end()

	if button("Toggle no_border (current: %s)" % str(_tb_no_border), {"variant": "outline", "size": "sm"}):
		_tb_no_border = not _tb_no_border
		request_frame()
	box_begin({"dir": "column", "width": "fill", "gap": 0, "bg": "surface", "border": 1.0, "border_color": "border", "radius": 8})
	title_bar_begin("doc_titlebar_flat", {"title": "Minimal Panel Title Bar · no_border Toggle Demo", "icon": "star", "no_border": _tb_no_border, "no_window_buttons": true})
	spacer()
	if button("Custom Right Button", {"variant": "outline", "size": "sm"}):
		_tb_clicks["custom"] = int(_tb_clicks.get("custom", 0)) + 1
		last_event = "Minimal title bar right button clicked %d times" % int(_tb_clicks["custom"])
		request_frame()
	title_bar_end()
	box_end()
	text("If you do want window dragging, double-click maximize, or minimize/maximize/close buttons: call Godot native APIs from ordinary button callbacks, such as get_window().get_window_id() together with DisplayServer.window_start_drag(...) and DisplayServer.window_set_mode(...), letting your app decide whether to use native window behavior.", {"width": "fill", "size": 13, "color": "text_secondary"})
	column_end()


func _prev_accessibility() -> void:
	if accessibility_enabled != _a11y_sync_val:
		clear_state("a11y_page_switch")
		_a11y_sync_val = accessibility_enabled
	toggle("a11y_page_switch", "Enable accessibility_enabled (semantic bridge)", accessibility_enabled, {"description": "When enabled, the buttons, checkbox, and inputs below appear in semantic snapshots and the AccessKit tree (the CUI toggle itself does not export semantics)"})

	row_begin({"width": "fill", "gap": 12, "align": "center", "wrap": true})
	if button("Sample Button A (role button)", {"variant": "primary"}):
		last_event = "Clicked accessibility demo button A"
	if button("Sample Button B", {"variant": "outline"}):
		last_event = "Clicked accessibility demo button B"
	checkbox("a11y_demo_cb", "Sample checkbox (role checkbox)", true)
	row_end()
	row_begin({"width": "fill", "gap": 12, "align": "center", "wrap": true})
	input("a11y_demo_input", {"placeholder": "Sample text input (text_field)", "text": "Text readable by screen readers", "width": 280})
	input("a11y_demo_pwd", {"placeholder": "Password input (value always empty)", "password": true, "width": 280})
	secondary("Password values are always empty strings in snapshots")
	row_end()

	var snap: Array = a11y_snapshot_cache if accessibility_enabled else []
	var n_btn := 0
	var n_cb := 0
	var n_tf := 0
	for it in snap:
		match str(it.get("role", "")):
			"button": n_btn += 1
			"checkbox": n_cb += 1
			"text_field": n_tf += 1
	row_begin({"width": "fill", "gap": 8, "wrap": true})
	badge("Snapshot: %d items" % snap.size(), {"tone": "accent"})
	badge("button: %d" % n_btn, {"tone": "info"})
	badge("checkbox: %d" % n_cb, {"tone": "success"})
	badge("text_field: %d" % n_tf, {"tone": "warning"})
	if accessibility_enabled and snap.is_empty():
		muted("Snapshot cache updates every 0.25s via timer, please wait...")
	elif not accessibility_enabled:
		muted("Currently off; turn on the toggle above and wait a frame to see semantic entries.")
	row_end()

	if accessibility_enabled:
		scroll_begin({"id": "a11y_snap_scroll", "height": 200, "width": "fill", "pad": 8, "gap": 4})
		column_begin({"width": "fill", "gap": 4})
		for it in snap:
			var r: Rect2 = it.get("rect", Rect2())
			var val := str(it.get("value", ""))
			if val.length() > 22:
				val = val.substr(0, 22) + "..."
			var line := "%s | name=\"%s\" | value=\"%s\" | rect(%d,%d %dx%d)" % [str(it.get("role", "")), str(it.get("name", "")), val, int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)]
			text(line, {"font": "mono", "size": 11, "width": "fill"})
		column_end()
		scroll_end()
	secondary("Note: when enabled, CuiView attaches semantic children under its own accessibility element during NOTIFICATION_ACCESSIBILITY_UPDATE and pushes role/name/value/bounds/actions; screen reader click/focus actions emit accessibility_action.")
