extends RefCounted

# Motion, decor, and canvas domain: of the 25 listed C APIs, canvas/canvas_ex are registered by the core and the other 23 are wrapped with short names.
# 22 pages total: canvas overview + 13 individual draw primitive pages + push_clip/pop_clip clipping page + 7 text motion/decor pages.

var _demo_image: Image = null
var _tw_restart := 0
var _reveal_idx := 0
var _spot_beam := true
var _lc_no_glide := false

const REVEAL_TEXTS := [
	"CUI distills complex visual effects into a single declarative call, giving desktop UIs both speed and expressive power.",
	"Every word arrives on its own beat, rising softly into place before settling down.",
	"Immediate-mode UIs can have delicate rhythm too: words fade in and float up one by one on first appearance or text change.",
]

func category_name() -> String:
	return "Motion, Decor & Canvas"

func items() -> Array:
	return [
		{"id": "canvas", "cat": "Motion, Decor & Canvas", "title": "Custom Canvas", "method": "canvas", "brief": "Canvas that hosts a paint callback and returns interaction info", "methods": ["canvas", "canvas_ex"]},
		{"id": "draw_rect", "cat": "Motion, Decor & Canvas", "title": "Rounded Rect", "method": "draw_rect", "brief": "Solid-filled rounded rectangles with independent corner radii", "methods": ["draw_rect"]},
		{"id": "draw_rect_border", "cat": "Motion, Decor & Canvas", "title": "Bordered Rect", "method": "draw_rect_border", "brief": "Rounded rectangle drawing both fill and border", "methods": ["draw_rect_border"]},
		{"id": "draw_rect_gradient", "cat": "Motion, Decor & Canvas", "title": "Gradient Rect", "method": "draw_rect_gradient", "brief": "Vertical two-color gradient rounded rectangle", "methods": ["draw_rect_gradient"]},
		{"id": "draw_shadow", "cat": "Motion, Decor & Canvas", "title": "Soft Shadow", "method": "draw_shadow", "brief": "Gaussian-softened shadow with spread and offset control", "methods": ["draw_shadow"]},
		{"id": "draw_circle", "cat": "Motion, Decor & Canvas", "title": "Circle", "method": "draw_circle", "brief": "Solid dots, ring nodes, and decorative circles", "methods": ["draw_circle"]},
		{"id": "draw_arc", "cat": "Motion, Decor & Canvas", "title": "Arc", "method": "draw_arc", "brief": "Arc with start/end angles in radians and custom thickness", "methods": ["draw_arc"]},
		{"id": "draw_line", "cat": "Motion, Decor & Canvas", "title": "Line", "method": "draw_line", "brief": "Anti-aliased line segment between two points", "methods": ["draw_line"]},
		{"id": "draw_polyline", "cat": "Motion, Decor & Canvas", "title": "Polyline", "method": "draw_polyline", "brief": "Open or closed polylines and curves", "methods": ["draw_polyline"]},
		{"id": "draw_polygon", "cat": "Motion, Decor & Canvas", "title": "Convex Polygon", "method": "draw_polygon", "brief": "Solid convex polygon with anti-aliased edges", "methods": ["draw_polygon"]},
		{"id": "draw_text", "cat": "Motion, Decor & Canvas", "title": "Canvas Text", "method": "draw_text", "brief": "Draw single-line text at a given window point", "methods": ["draw_text"]},
		{"id": "draw_icon", "cat": "Motion, Decor & Canvas", "title": "Canvas Icon", "method": "draw_icon", "brief": "Draw a centered Lucide icon inside a rect", "methods": ["draw_icon"]},
		{"id": "draw_emoji", "cat": "Motion, Decor & Canvas", "title": "Canvas Emoji", "method": "draw_emoji", "brief": "Draw color or font Emoji inside a rect", "methods": ["draw_emoji"]},
		{"id": "draw_image", "cat": "Motion, Decor & Canvas", "title": "Canvas Image", "method": "draw_image", "brief": "Draw a texture handle or Image with UV sub-region cropping", "methods": ["draw_image"]},
		{"id": "push_clip", "cat": "Motion, Decor & Canvas", "title": "Clip Region", "method": "push_clip", "brief": "Paired push/pop calls limit the visible drawing region", "methods": ["push_clip", "pop_clip"]},
		{"id": "gradient_text", "cat": "Motion, Decor & Canvas", "title": "Gradient Text", "method": "gradient_text", "brief": "Two-color left-to-right gradient text with optional drift", "methods": ["gradient_text"]},
		{"id": "shimmer_text", "cat": "Motion, Decor & Canvas", "title": "Shimmer Text", "method": "shimmer_text", "brief": "Text with a sweeping highlight for loading and thinking states", "methods": ["shimmer_text"]},
		{"id": "typewriter", "cat": "Motion, Decor & Canvas", "title": "Typewriter", "method": "typewriter", "brief": "Streaming-friendly typewriter effect with optional blinking caret", "methods": ["typewriter"]},
		{"id": "text_reveal", "cat": "Motion, Decor & Canvas", "title": "Text Reveal", "method": "text_reveal", "brief": "Entrance animation where words fade in and float up in sequence", "methods": ["text_reveal"]},
		{"id": "word_rotate", "cat": "Motion, Decor & Canvas", "title": "Word Rotate", "method": "word_rotate", "brief": "Timed phrase cycling with smooth adaptive width", "methods": ["word_rotate"]},
		{"id": "spotlight", "cat": "Motion, Decor & Canvas", "title": "Spotlight Card", "method": "spotlight_begin", "brief": "Container with pointer-following glow and animated border beam", "methods": ["spotlight_begin", "spotlight_end"]},
		{"id": "live_cursors", "cat": "Motion, Decor & Canvas", "title": "Live Cursors", "method": "live_cursors", "brief": "Multiplayer cursors with name tags and smooth bubble gliding", "methods": ["live_cursors"]},
	]

func docs() -> Dictionary:
	return {
		"canvas": {
			"intro": "canvas occupies a rectangle of the given size in the layout and invokes a GDScript callback during the post-layout paint phase of cui_end_frame, letting you draw freely with draw_* primitives. canvas and canvas_ex are already registered by the core (this page only references them in methods and does not re-register them); canvas_ex opts support focusable and component_input. The return value includes the canvas rect, hover/press/click states, and mouse coordinates relative to the canvas.",
			"code": "var paint = func(info):\n    # info = {x, y, w, h, id}, in window logical points\n    view.cui_call(\"draw_rect\", [[info[\"x\"] + 12, info[\"y\"] + 12, info[\"w\"] - 24, info[\"h\"] - 24], 12, \"#6366f1\"])\nvar r = view.cui_call(\"canvas\", [\"my_canvas\", 480, 180, paint, {\"focusable\": true}])\nif r[\"clicked\"]:\n    print(\"clicked at \", r[\"mouse\"])",
			"opts": [
				["args[0] (id)", "Unique canvas id string; the core caches the paint Callable by it"],
				["args[1] (width) / args[2] (height)", "cui_size: pixel number, \"fill\", \"fit\", \"50%\", or {kind, value}"],
				["args[3] (paint_callable)", "Callable taking 1 Dictionary: {x, y, w, h, id} (window logical points); runs in the paint phase"],
				["args[4] (opts.focusable)", "bool; whether to join the Tab focus chain; Enter/Space triggers click when focused"],
				["args[4] (opts.component_input)", "bool; requires focusable; enables component keyboard routing mode"],
				["Return value", "Dictionary: {rect: {x,y,w,h}, hovered: bool, pressed: bool, clicked: bool, mouse: {x,y}} (rect and mouse are based on the previous frame layout)"],
			],
		},
		"draw_rect": {
			"intro": "draw_rect draws a solid-color rounded rectangle and is the most basic custom drawing primitive. The four corners can take a single shared radius or be specified individually. It uses the ready_canvas guard (valid during building or inside a canvas paint callback) and window top-left logical point coordinates; it is strongly recommended to call it inside a canvas paint callback positioned relative to info.x / info.y, where CUI has already set the clip region to the canvas rect automatically.",
			"code": "var paint = func(info):\n    view.cui_call(\"draw_rect\", [[info[\"x\"] + 16, info[\"y\"] + 16, 140, 72], 14, \"#6366f1\"])\n    view.cui_call(\"draw_rect\", [[info[\"x\"] + 172, info[\"y\"] + 16, 140, 72], {\"tl\": 20, \"tr\": 4, \"br\": 20, \"bl\": 4}, \"accent\"])\nview.cui_call(\"canvas\", [\"rect_demo\", 360, 110, paint])",
			"opts": [
				["args[0] (r)", "cui_rect: Rect2, [x, y, w, h], or {x, y, w, h} (window logical points)"],
				["args[1] (radius)", "cui_corners: single number (default 0), [tl, tr, br, bl], or {tl, tr, br, bl}"],
				["args[2] (fill)", "cui_color: Color, \"#rrggbb\", color token (\"accent\", \"surface\", etc.), or [r,g,b,(a)] 0..1 array; default \"accent\""],
				["Usage and return value", "ready_canvas (building or canvas paint callback); returns true. Recommended for use in canvas paint callbacks"],
			],
		},
		"draw_rect_border": {
			"intro": "draw_rect_border draws fill, corner rounding, and inner border in one call, suitable for custom input boxes, selection outlines, label backplates, and grid cells. When border_width <= 0 or the border is transparent, it falls back to a plain filled draw_rect; non-integer hairlines are guaranteed at least 1 physical pixel wide. Call it inside a canvas paint callback using window logical point coordinates.",
			"code": "var paint = func(info):\n    view.cui_call(\"draw_rect_border\", [[info[\"x\"] + 20, info[\"y\"] + 20, 180, 80], 12, \"surface\", \"accent\", 2.0])\nview.cui_call(\"canvas\", [\"rect_border_demo\", 400, 120, paint])",
			"opts": [
				["args[0] (r)", "Rectangle region (Rect2 / [x,y,w,h] / Dictionary), in window logical points"],
				["args[1] (radius)", "Corner radius number or per-corner Dictionary/Array, default 0"],
				["args[2] (fill)", "Fill color, default \"surface\""],
				["args[3] (border)", "Border color, default \"accent\""],
				["args[4] (border_width)", "Border width (logical points), default 1.0; no border is drawn when <= 0"],
				["Return value", "true (returns an empty Variant when the ready_canvas guard fails)"],
			],
		},
		"draw_rect_gradient": {
			"intro": "draw_rect_gradient draws a rounded rectangle smoothly interpolated from a top color to a bottom color (vertical interpolation), commonly used for button highlights, banner backgrounds, progress tracks, and ambient background blocks. For horizontal gradients or multi-stop ramps, combine multiple narrow rects or layer draws as shown on the draw_text/gradient_text pages. Recommended for use in canvas paint callbacks.",
			"code": "var paint = func(info):\n    view.cui_call(\"draw_rect_gradient\", [[info[\"x\"] + 20, info[\"y\"] + 16, 240, 96], 16, \"#6366f1\", \"#312e81\"])\nview.cui_call(\"canvas\", [\"rect_grad_demo\", 320, 130, paint])",
			"opts": [
				["args[0] (r)", "Rectangle region (window logical points)"],
				["args[1] (radius)", "Corner radius parameter (number / Array / Dictionary), default 0"],
				["args[2] (top)", "Top color, default \"accent\""],
				["args[3] (bottom)", "Bottom color, default \"accent_strong\""],
				["Return value", "true"],
			],
		},
		"draw_shadow": {
			"intro": "draw_shadow renders a soft outer shadow using an SDF Gaussian approximation, supporting blur radius blur, outward spread, and offset. Draw order matters: call draw_shadow first, then draw_rect / draw_rect_gradient to fill the card body at the same position, and the shadow will show naturally around the card. Recommended for use in canvas paint callbacks.",
			"code": "var paint = func(info):\n    var r = [info[\"x\"] + 50, info[\"y\"] + 40, 220, 110]\n    view.cui_call(\"draw_shadow\", [r, 16, 22, 2, [0, 6], Color(0, 0, 0, 0.3)])\n    view.cui_call(\"draw_rect\", [r, 16, \"surface_raised\"])\nview.cui_call(\"canvas\", [\"shadow_demo\", 360, 190, paint])",
			"opts": [
				["args[0] (r)", "Base shadow rectangle (usually matching the card body rect), in window logical points"],
				["args[1] (radius)", "Shadow corner radius, default 0"],
				["args[2] (blur)", "Blur radius, default 12 (internally uses blur*0.5 as sigma)"],
				["args[3] (spread)", "Outward expansion in pixels, default 0; negative values shrink the shadow"],
				["args[4] (offset)", "2D offset [dx, dy] / Vector2, default [0, 4]"],
				["args[5] (color)", "Shadow color (prefer Color with alpha or [r,g,b,a] 0..1), default {0,0,0,64}"],
				["Return value", "true"],
			],
		},
		"draw_circle": {
			"intro": "draw_circle draws a solid circle of radius radius at center (internally an SDF rounded rect with radius equal to corner radius). Commonly used for status indicators, node anchors, scatter points, and particles; combine with push_clip or overlapping circles to form rings, crescents, and other shapes. Recommended for use inside canvas paint callbacks.",
			"code": "var paint = func(info):\n    var cx = info[\"x\"] + 80.0\n    var cy = info[\"y\"] + 60.0\n    view.cui_call(\"draw_circle\", [[cx, cy], 28, \"accent\"])\n    view.cui_call(\"draw_circle\", [[cx, cy], 14, \"surface\"])\nview.cui_call(\"canvas\", [\"circle_demo\", 320, 120, paint])",
			"opts": [
				["args[0] (center)", "Center coordinates: Vector2 or [x, y] (window logical points)"],
				["args[1] (radius)", "Radius (logical points), default 20"],
				["args[2] (color)", "Fill color: token / hex / Color / 0..1 array, default \"accent\""],
				["Return value", "true"],
			],
		},
		"draw_arc": {
			"intro": "draw_arc draws an arc centered at center with radius from angle a0 to a1 in radians (0 points to 3 o'clock; screen y points down so positive angles go clockwise), and TAU / 2*PI denotes a full circle. Segment count adapts to arc length (8..256) and line width is set by thickness. Ideal for gauges, progress rings, and loading indicators; recommended for canvas paint callbacks.",
			"code": "var paint = func(info):\n    var c = [info[\"x\"] + 80, info[\"y\"] + 80]\n    view.cui_call(\"draw_arc\", [c, 52, 0, TAU, 10, \"border\"])\n    view.cui_call(\"draw_arc\", [c, 52, -PI * 0.5, PI * 1.1, 10, \"accent\"])\nview.cui_call(\"canvas\", [\"arc_demo\", 360, 170, paint])",
			"opts": [
				["args[0] (center)", "Center [x, y] or Vector2 (window logical points)"],
				["args[1] (radius)", "Radius, default 30"],
				["args[2] (a0) / args[3] (a1)", "Start and end angles in radians (default 0 to 2π); nothing is drawn when the span is 0"],
				["args[4] (thickness)", "Arc line thickness, default 4"],
				["args[5] (color)", "Line color, default \"accent\""],
				["Return value", "true"],
			],
		},
		"draw_line": {
			"intro": "draw_line draws an anti-aliased line segment of the given thickness and color between points a and b (internally a 2-point open polyline). Suitable for axes, tick marks, connectors, and grid dividers. Recommended inside a canvas paint callback after converting local coordinates with info.x / info.y.",
			"code": "var paint = func(info):\n    var x = info[\"x\"]\n    var y = info[\"y\"]\n    for i in range(6):\n        view.cui_call(\"draw_line\", [[x + 20 + i * 40, y + 20], [x + 20 + i * 40, y + 140], 1.5, \"border\"])\nview.cui_call(\"canvas\", [\"line_demo\", 300, 170, paint])",
			"opts": [
				["args[0] (a) / args[1] (b)", "Start and end points of the segment, Vector2 or [x, y] (window logical points)"],
				["args[2] (thickness)", "Line width (logical points), default 1.5"],
				["args[3] (color)", "Line color, default \"accent\""],
				["Return value", "true"],
			],
		},
		"draw_polyline": {
			"intro": "draw_polyline connects a list of vertices in order to draw an anti-aliased polyline; when closed is true, the last point is connected back to the first automatically. Nothing is drawn with fewer than 2 points or a fully transparent color. Points are stored in arena memory and accept plain Array (elements as Vector2 / [x,y]) or PackedVector2Array. Recommended for use in canvas paint callbacks.",
			"code": "var paint = func(info):\n    var x = info[\"x\"]\n    var y = info[\"y\"]\n    var pts = [[x + 20, y + 100], [x + 70, y + 40], [x + 120, y + 90], [x + 180, y + 30], [x + 240, y + 80]]\n    view.cui_call(\"draw_polyline\", [pts, 3.0, \"#14b8a6\", false])\nview.cui_call(\"canvas\", [\"polyline_demo\", 320, 140, paint])",
			"opts": [
				["args[0] (points)", "Point Array or PackedVector2Array (merges C points + count)"],
				["args[1] (thickness)", "Line width, default 2.0"],
				["args[2] (color)", "Color, default \"accent\""],
				["args[3] (closed)", "bool, default false; true connects the last point back to the first"],
				["Return value", "true"],
			],
		},
		"draw_polygon": {
			"intro": "draw_polygon fills a convex polygon (marked convex in the C comments); vertices form a convex hull in order and edges are anti-aliased via fan-out triangles. Requires at least 3 vertices; for concave shapes like stars, split them into multiple convex polygons (such as two overlapping triangles) or stroke with draw_polyline. Coordinates are window logical points; recommended inside canvas paint callbacks.",
			"code": "var paint = func(info):\n    var cx = info[\"x\"] + 90.0\n    var cy = info[\"y\"] + 80.0\n    var hex = []\n    for i in range(6):\n        var a = i * TAU / 6.0\n        hex.append([cx + cos(a) * 55.0, cy + sin(a) * 55.0])\n    view.cui_call(\"draw_polygon\", [hex, \"#8b5cf6\"])\nview.cui_call(\"canvas\", [\"polygon_demo\", 360, 170, paint])",
			"opts": [
				["args[0] (points)", "Convex polygon vertex list (Array or PackedVector2Array), >= 3 points"],
				["args[1] (color)", "Fill color, default \"accent\""],
				["Return value", "true"],
			],
		},
		"draw_text": {
			"intro": "draw_text draws single-line text directly at a position (no wrapping, no layout node created), and pos is the top-left of the text line box rather than the baseline. It uses window logical point coordinates and is best called inside a canvas paint callback. font accepts font role strings (\"body\", \"medium\", \"display\", \"mono\", \"icons\") or integers 0..4; len is the UTF-8 byte count, defaulting to -1 for automatic strlen by CUI.",
			"code": "var paint = func(info):\n    var p = [info[\"x\"] + 20, info[\"y\"] + 20]\n    view.cui_call(\"draw_text\", [\"display\", 26, p, \"foreground\", \"Hello CUI Canvas\"])\n    view.cui_call(\"draw_text\", [\"mono\", 14, [p[0], p[1] + 42], \"muted\", \"len = -1 -> strlen (UTF-8 bytes)\"])\nview.cui_call(\"canvas\", [\"text_draw_demo\", 420, 110, paint])",
			"opts": [
				["args[0] (font)", "cui_font: integer 0=body, 1=medium, 2=display, 3=mono, 4=icons, or string \"body\"/\"medium\"/\"display\"/\"mono\"/\"icons\""],
				["args[1] (size)", "Font size (logical points), default 14"],
				["args[2] (pos)", "Top-left of the text line box [x, y] / Vector2 (window logical points; baseline is computed from font ascent)"],
				["args[3] (color)", "Text color, supports tokens (\"foreground\", \"accent\", \"muted\", etc.), default \"foreground\""],
				["args[4] (text)", "UTF-8 string to draw (single line)"],
				["args[5] (len)", "UTF-8 byte length (not code point count!); default -1 uses strlen; note that passing 0 draws nothing as an empty length"],
				["Return value", "true"],
			],
		},
		"draw_icon": {
			"intro": "draw_icon draws a centered icon inside rect r using the built-in Lucide icon font (CUI_FONT_ICONS). icon accepts either a raw UTF-8 icon glyph string or a common English name (such as \"star\", \"heart\", \"zap\", \"sparkles\", \"check\", which the handler maps to a glyph via icon_cstr). Recommended for use in canvas paint callbacks.",
			"code": "var paint = func(info):\n    var names = [\"star\", \"heart\", \"zap\", \"sparkles\", \"shield\"]\n    for i in range(names.size()):\n        view.cui_call(\"draw_icon\", [names[i], [info[\"x\"] + 20 + i * 64, info[\"y\"] + 24, 44, 44], 28, \"accent\"])\nview.cui_call(\"canvas\", [\"icon_draw_demo\", 380, 96, paint])",
			"opts": [
				["args[0] (icon)", "Lucide icon name (\"star\"/\"heart\"/\"zap\"/\"sparkles\", etc., default \"star\") or raw icon glyph string"],
				["args[1] (r)", "Rectangle region to place the icon (window logical points)"],
				["args[2] (size)", "Icon font size, default 20"],
				["args[3] (color)", "Icon color, default \"accent\""],
				["Return value", "true"],
			],
		},
		"draw_emoji": {
			"intro": "draw_emoji draws a UTF-8 emoji inside rect r (preferring the loaded Emoji font or the platform draw hook), in window logical point coordinates. len is the UTF-8 byte length, defaulting to -1 for automatic strlen. Unlike the layout component emoji, it takes no layout size and writes straight into the current draw list, so it is best used inside a canvas paint callback.",
			"code": "var paint = func(info):\n    var em = [\"😀\", \"🚀\", \"🎨\", \"⭐\"]\n    for i in range(em.size()):\n        view.cui_call(\"draw_emoji\", [em[i], -1, [info[\"x\"] + 20 + i * 70, info[\"y\"] + 16, 48, 48]])\nview.cui_call(\"canvas\", [\"emoji_draw_demo\", 360, 90, paint])",
			"opts": [
				["args[0] (utf8)", "UTF-8 string for a single emoji or short text"],
				["args[1] (len)", "UTF-8 byte length, default -1 (automatic strlen); placed 2nd to match the C signature parameter order"],
				["args[2] (r)", "Target rect to draw into (window logical points), default [0,0,32,32]"],
				["Return value", "true"],
			],
		},
		"draw_image": {
			"intro": "draw_image draws a texture into target rect r with a UV sub-region, supporting corner radii and multiplicative color tint. The 1st argument accepts either an integer cui_texture handle (uintptr_t), an image file path string, or a Godot Image object; the latter two are turned into cached textures automatically via the internal ensure_image_entry of CuiView. Recommended for use inside canvas paint callbacks.",
			"code": "var paint = func(info):\n    var r1 = [info[\"x\"] + 16, info[\"y\"] + 16, 150, 100]\n    view.cui_call(\"draw_image\", [_demo_image, r1, [0, 0, 1, 1], 12])\n    view.cui_call(\"draw_image\", [_demo_image, [info[\"x\"] + 182, info[\"y\"] + 16, 150, 100], [0.2, 0.15, 0.6, 0.6], 12, \"#ffd2a8\"])\nview.cui_call(\"canvas\", [\"image_draw_demo\", 380, 140, paint])",
			"opts": [
				["args[0] (tex / source)", "Integer texture handle cui_texture (uintptr_t), image path String, or Godot Image object"],
				["args[1] (r)", "Target rectangle (window logical points)"],
				["args[2] (uv)", "UV region {x,y,w,h} or [u, v, uw, vh] (0..1 ratios), default [0, 0, 1, 1]"],
				["args[3] (radius)", "Corner radius number or four-corner struct, default 0"],
				["args[4] (tint)", "Multiplicative tint (defaults to opaque white to keep original colors; accepts \"#rrggbb\" or a token)"],
				["args[5] (image_opts)", "Optional Dictionary: {cache_key, refresh}, passed to ensure_image_entry only when loading textures from a path/Image"],
				["Return value", "bool: true when the texture is valid and draw_image is submitted, otherwise false"],
			],
		},
		"push_clip": {
			"intro": "push_clip clips the visible range of subsequent draw_* calls to the given rect (intersected with the current clip rect and aligned outward to physical pixels), and pop_clip pops the most recent push. Both handlers use the ready_canvas guard, and push registers an auto-closer via push_scope(im, \"clip\", ...). Note: automatic closing at end of frame happens before the building phase ends; if you call push_clip inside a canvas paint callback, you must manually pair it with pop_clip in the same callback without omitting it.",
			"code": "var paint = func(info):\n    view.cui_call(\"push_clip\", [[info[\"x\"] + 20, info[\"y\"] + 20, 160, 90]])\n    for i in range(8):\n        view.cui_call(\"draw_rect\", [[info[\"x\"] + i * 36, info[\"y\"] + 20, 22, 90], 0, \"accent\" if i % 2 == 0 else \"#14b8a6\"])\n    view.cui_call(\"pop_clip\", [])\nview.cui_call(\"canvas\", [\"clip_demo\", 360, 130, paint])",
			"opts": [
				["push_clip args[0] (r)", "Clip rectangle (window logical points), returns true"],
				["pop_clip args", "No arguments (pass []); calls pop_scope(im, \"clip\") first and only calls cui_pop_clip and returns true when the stack top matches clip; returns false otherwise (avoiding popping the own clip of the canvas)"],
				["Pairing rule", "Strictly LIFO; pops missed during building are auto-closed by close_ext_scopes, but paint callbacks must call pop_clip manually"],
				["Nested clipping", "Successive push_clip regions intersect with outer ones automatically; max depth is 64, beyond which the parent clip is kept"],
			],
		},
		"gradient_text": {
			"intro": "gradient_text renders a text string with a left-to-right two-color gradient, with optional animate to slowly drift the gradient position over time. The default start color is the theme accent (or text color under neutral emphasis), and the default end color is from mixed 60% toward the text foreground color. It creates a text node in the layout (guarded by ready) and respects reduced motion (stays static when reduced motion is enabled).",
			"code": "view.cui_call(\"gradient_text\", [\"Design in motion\", {\"size\": 34, \"font\": \"display\", \"from\": \"#6366f1\", \"to\": \"#ec4899\", \"animate\": true}])",
			"opts": [
				["args[0] (text)", "Text to display (UTF-8 supported)"],
				["opts.font", "Font role: \"body\" (0, default), \"medium\" (1), \"display\" (2), \"mono\" (3), or integer"],
				["opts.size", "Font size (logical points); 0 uses the theme body font size"],
				["opts.from / opts.to", "Left and right colors (Color / hex / token); from defaults to theme accent, to defaults to from mixed with foreground"],
				["opts.animate", "bool, default false; when true the gradient phase drifts over time (off under reduced motion)"],
				["opts.width", "Optional text layout width (cui_size), default fit width"],
				["Return value", "true (returns an empty Variant outside the building phase)"],
			],
		},
		"shimmer_text": {
			"intro": "shimmer_text draws text with a periodic sweeping highlight, typically used for AI \"Thinking...\" status, skeleton titles, or in-progress step labels. The base text color defaults to the theme muted text color (TEXT_MUTED) and can be set via opts.color; speed controls sweeps per second (default 0.6), and it falls back to static text automatically when system reduced motion is enabled.",
			"code": "view.cui_call(\"shimmer_text\", [\"Thinking, organizing context and tool results...\", {\"size\": 22, \"speed\": 0.7}])",
			"opts": [
				["args[0] (text)", "Text to display"],
				["opts.font / opts.size / opts.color / opts.width", "Font role (default body), font size (default theme text_body), color (default theme muted text color), layout width"],
				["opts.nowrap", "bool, default false; true keeps text on one line without wrapping"],
				["opts.speed", "Highlight sweeps per second, default 0.6"],
				["opts.delay / opts.caret", "Fields belong to shared cui_text_fx_opts (shimmer does not use delay/caret)"],
				["Return value", "true"],
			],
		},
		"typewriter": {
			"intro": "typewriter reveals text character by character at the configured characters per second (stepping by UTF-8 code point without splitting multi-byte characters) and returns whether typing is finished. If new text extends the old text as a prefix (streaming token append), typing continues from the already shown position instead of restarting; other text changes restart from scratch. Enable caret to show a blinking cursor while typing.",
			"code": "var done = view.cui_call(\"typewriter\", [\"reply_stream_1\", \"Generating your answer: CUI typewriter component natively supports streaming text appends.\", {\"size\": 18, \"speed\": 32, \"caret\": true}])\nprint(\"typewriter complete: \", done)",
			"opts": [
				["args[0] (id)", "Unique component id (internal animation state is stored by id; changing id forces a replay)"],
				["args[1] (text)", "Full target text; for streaming growth just pass the accumulated longer string"],
				["opts.speed", "Characters typed per second, default 45; automatically speeds up when more than 120 bytes behind"],
				["opts.delay", "Delay in seconds before starting, default 0"],
				["opts.caret", "bool, default false; draws a blinking caret at the end while typing is unfinished"],
				["opts.font / opts.size / opts.color / opts.width / opts.nowrap", "Font (default body), font size (default text_body), color (default foreground), and wrap control"],
				["Return value", "bool: true means all text is shown; false means still typing or in initial delay"],
			],
		},
		"text_reveal": {
			"intro": "text_reveal makes words (counted by space separation) fade in and float into place in sequence: it plays once on first display, then replays automatically whenever the text content hash changes. The stagger interval is controlled by opts.speed (default speed 0 means a 0.045 s offset per word; when speed is passed the interval is 1/speed seconds), each word animates for 0.55 s, and delay shifts the overall start later.",
			"code": "view.cui_call(\"text_reveal\", [\"intro_banner_1\", \"Design systems feel alive when motion has rhythm.\", {\"size\": 24, \"speed\": 14}])",
			"opts": [
				["args[0] (id)", "Unique component id; animation state is tracked by id"],
				["args[1] (text)", "Full text; changing the text content automatically retriggers word-by-word reveal"],
				["opts.speed", "Word reveal rate per second (default interval 0.045s, about 22 words/s; higher speed means shorter intervals between words)"],
				["opts.delay", "Overall delay in seconds, default 0"],
				["opts.font / opts.size / opts.color / opts.width / opts.nowrap", "Font, font size, color (default foreground), layout width, and single-line setting"],
				["Return value", "true"],
			],
		},
		"word_rotate": {
			"intro": "word_rotate shows one entry from a phrase list at a time; every interval seconds the next phrase scrolls up and replaces the current one, while the node width follows the new phrase width smoothly with a spring animation, forming a looping word carousel (such as \"Build faster / smarter / together\"). The default color is the theme accent.",
			"code": "view.cui_call(\"word_rotate\", [\"hero_rotator\", [\"Design\", \"Build\", \"Polish\", \"Ship\"], 1.6, {\"size\": 28, \"font\": \"display\", \"color\": \"accent\"}])",
			"opts": [
				["args[0] (id)", "Unique component id; index and spring state are stored by id"],
				["args[1] (words)", "Phrase string Array or PackedStringArray; an empty array only keeps placeholder height"],
				["args[2] (interval)", "Interval in seconds between rotations, default 2.4; values <= 0 are treated as 2.4 internally"],
				["opts.font / opts.size / opts.color", "Font (default body), font size (default text_body), color (default theme accent)"],
				["opts.width / opts.nowrap", "Text fx layout parameters (rotator width follows the current word width by default)"],
				["Return value", "true"],
			],
		},
		"spotlight": {
			"intro": "spotlight_begin / spotlight_end define a spotlight card container: as the pointer moves over the card, a soft glow follows it and lights up the nearest border segment; when beam is true, a light beam also travels continuously along the outer border of the card. begin returns void and always opens a container, so the handler always uses push_scope(\"spotlight\") for automatic pairing; spotlight_end can also be called explicitly (pops scope first, then ends).",
			"code": "view.cui_call(\"spotlight_begin\", [\"sp_card\", {\"width\": 480, \"pad\": 22, \"gap\": 8, \"beam\": true}])\nview.heading(\"Move your mouse here\", 3)\nview.secondary(\"A soft glow follows the pointer and lights up the border.\")\nview.cui_call(\"spotlight_end\", [])",
			"opts": [
				["spotlight_begin args[0] (id)", "Unique card id; hover interpolation and pointer position state are stored by id"],
				["opts.width / opts.height", "Card size cui_size; width defaults to fill when unspecified, height fits content when unspecified"],
				["opts.pad / opts.gap", "Padding (default 20) and child gap (default 10); values <= 0 use the defaults"],
				["opts.color", "Glow and border light color, default theme accent (emphasis)"],
				["opts.beam", "bool, default false; true enables a continuous border beam (off under reduced motion)"],
				["spotlight_end", "No arguments (pass []); returns true on normal close and false without a matching begin"],
				["Return value", "spotlight_begin returns true; child components are called normally between begin and end"],
			],
		},
		"live_cursors": {
			"intro": "live_cursors draws a set of collaborator cursors above the last submitted component (usually a canvas, document, or node editor): colored arrows, name flags, and optional chat bubbles that glide smoothly with springs when positions change. It only draws, taking no mouse input and stealing no focus; drawing is clipped to the anchor component. x and y default to point coordinates relative to the top-left of that component; if opts passes view {x, y, zoom}, coordinates are mapped with canvas pan and zoom.",
			"code": "view.cui_call(\"canvas\", [\"board_bg\", 520, 220, paint_bg])\nvar users = [\n    {\"name\": \"Mina\", \"color\": \"#6366f1\", \"x\": 120, \"y\": 80, \"says\": \"Add a bit more corner radius here\"},\n    {\"name\": \"Lin Xiao\", \"tone\": \"teal\", \"x\": 340, \"y\": 120},\n]\nview.cui_call(\"live_cursors\", [\"board_cursors\", users, {\"no_glide\": false}])",
			"opts": [
				["args[0] (id)", "Unique cursor group id; internal animation state is hashed by each user name + group id, so name must stay stable"],
				["args[1] (users)", "Array of user Dictionaries (merges users + count; returns early for an empty array)"],
				["users[i].name / color / tone", "Name tag text and stable identity; color prefers color (Color/hex/token), otherwise tone (neutral/info/success/warning/danger/violet/teal/rose/accent), defaulting to a name-hash palette color"],
				["users[i].x / users[i].y", "Pointer position (logical points relative to the previous component top-left; canvas coordinates when opts.view is set)"],
				["users[i].says", "Optional bubble text string; null or omitted means no bubble"],
				["users[i].away / speaking / avatar", "away=true hides the pointer; speaking and avatar are shared struct fields (cursor drawing itself draws no avatar)"],
				["opts.no_glide", "bool, default false; when true positions jump directly without smooth gliding"],
				["opts.view", "Optional Dictionary {x, y, zoom}; when provided, coordinates are mapped by view.x/y offset and zoom scale (the C function copies this struct internally)"],
				["Return value", "true (outside building or for empty arrays, handled by guard/internal logic)"],
			],
		},
	}

func _get_demo_image() -> Image:
	if _demo_image != null:
		return _demo_image
	_demo_image = Image.create(320, 240, false, Image.FORMAT_RGBA8)
	for y in range(240):
		var v = float(y) / 239.0
		for x in range(320):
			var u = float(x) / 319.0
			var c = Color(0.16 + 0.55 * u, 0.2 + 0.35 * (1.0 - v), 0.55 + 0.4 * v, 1.0)
			var wave = 150.0 + 32.0 * sin(u * 8.0)
			if float(y) > wave:
				c = Color(0.1 + 0.14 * u, 0.16 + 0.12 * u, 0.3 + 0.25 * v, 1.0)
			elif float(y) > wave - 3.0:
				c = Color(0.95, 0.78, 0.4, 1.0)
			_demo_image.set_pixel(x, y, c)
	return _demo_image

func _demo_canvas(view, id: String, h: float, paint: Callable, opts: Dictionary = {}) -> Dictionary:
	return view.cui_call("canvas", [id, 560, h, paint, opts])

func preview(page_id: String, view) -> void:
	match page_id:
		"canvas":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var w = float(info["w"])
				var h = float(info["h"])
				var t = Time.get_ticks_msec() / 1000.0
				view.cui_call("draw_rect_gradient", [[x, y, w, h], 12, "#1e1b4b", "#312e81"])
				for i in range(14):
					var px = x + 24.0 + i * (w - 48.0) / 13.0
					var py = y + h * 0.5 + sin(t * 1.8 + i * 0.55) * 52.0
					view.cui_call("draw_circle", [[px, py], 6.0, Color(0.55, 0.6, 1.0, 0.35)])
				var pts = []
				for i in range(40):
					var u = float(i) / 39.0
					pts.append([x + 20.0 + u * (w - 40.0), y + h * 0.55 + sin(u * 10.0 + t * 2.5) * 36.0])
				view.cui_call("draw_polyline", [pts, 3.0, "#a5b4fc", false])
				view.cui_call("draw_text", ["display", 22, [x + 22, y + 16], "#ffffff", "CUI Custom Canvas"])
			var r = _demo_canvas(view, "demo_mdc_canvas_main", 210, paint, {"focusable": true})
			view.secondary("Click the canvas (Tab to focus) - hovered=" + str(r["hovered"]) + " clicked=" + str(r["clicked"]) + " mouse=(" + str(snappedf(float(r["mouse"]["x"]), 0.1)) + ", " + str(snappedf(float(r["mouse"]["y"]), 0.1)) + ")")
			view.column_end()

		"draw_rect":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect", [[x + 16, y + 18, 120, 84], 0, "accent"])
				view.cui_call("draw_rect", [[x + 152, y + 18, 120, 84], 18, "#8b5cf6"])
				view.cui_call("draw_rect", [[x + 288, y + 18, 120, 84], {"tl": 28, "tr": 6, "br": 28, "bl": 6}, "info"])
				view.cui_call("draw_rect", [[x + 424, y + 18, 120, 84], 42, Color(0.2, 0.83, 0.6, 0.45)])
			_demo_canvas(view, "demo_mdc_rect_main", 124, paint)
			view.muted("Left to right: square corners, uniform 18 radius, per-corner {tl,tr,br,bl}, and a translucent capsule.")
			view.column_end()

		"draw_rect_border":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect_border", [[x + 20, y + 20, 160, 90], 12, "surface_raised", "border_strong", 1])
				view.cui_call("draw_rect_border", [[x + 200, y + 20, 160, 90], 12, "accent_subtle", "accent", 2.5])
				view.cui_call("draw_rect_border", [[x + 380, y + 20, 160, 90], 45, "transparent", "#f43f5e", 3])
			_demo_canvas(view, "demo_mdc_rect_border_main", 132, paint)
			view.muted("Thin-bordered input box, accent selection box, and transparent-fill capsule (border widths 1 / 2.5 / 3).")
			view.column_end()

		"draw_rect_gradient":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect_gradient", [[x + 16, y + 16, 256, 120], 14, "#6366f1", "#1e1b4b"])
				view.cui_call("draw_rect_gradient", [[x + 288, y + 16, 256, 120], 14, "#f59e0b", "#ef4444"])
			_demo_canvas(view, "demo_mdc_rect_grad_main", 156, paint)
			view.muted("cui_draw_rect_gradient is a vertical (top -> bottom) two-color gradient.")
			view.column_end()

		"draw_shadow":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var cards = [
					{"dx": 20.0, "blur": 8.0, "spread": 0.0, "off": [0, 3], "title": "Resting"},
					{"dx": 204.0, "blur": 24.0, "spread": 2.0, "off": [0, 10], "title": "Raised"},
					{"dx": 388.0, "blur": 44.0, "spread": 6.0, "off": [0, 18], "title": "Floating"},
				]
				for c in cards:
					var r = [x + c["dx"], y + 40, 152, 96]
					view.cui_call("draw_shadow", [r, 16, c["blur"], c["spread"], c["off"], Color(0.05, 0.05, 0.2, 0.32)])
					view.cui_call("draw_rect", [r, 16, "surface_raised"])
					view.cui_call("draw_text", ["medium", 15, [x + c["dx"] + 20, y + 76], "foreground", c["title"]])
			_demo_canvas(view, "demo_mdc_shadow_main", 186, paint)
			view.muted("Draw draw_shadow before the card body fill to get three levels of elevation.")
			view.column_end()

		"draw_circle":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				for i in range(7):
					var rr = 30.0 - i * 3.2
					view.cui_call("draw_circle", [[x + 70 + i * 72, y + 80], rr, Color(0.39 + i * 0.07, 0.4, 0.96 - i * 0.09, 1.0)])
				view.cui_call("draw_circle", [[x + 510, y + 80], 32, "accent"])
				view.cui_call("draw_circle", [[x + 510, y + 80], 22, "surface"])
			_demo_canvas(view, "demo_mdc_circle_main", 160, paint)
			view.muted("A grid of dots and a ring (donut) formed by overlapping two concentric circles.")
			view.column_end()

		"draw_arc":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var p = 0.5 + 0.45 * sin(Time.get_ticks_msec() / 1100.0)
				view.cui_call("draw_arc", [[x + 90, y + 85], 58, 0, TAU, 12, "border"])
				view.cui_call("draw_arc", [[x + 90, y + 85], 58, -PI * 0.5, -PI * 0.5 + TAU * p, 12, "accent"])
				view.cui_call("draw_arc", [[x + 260, y + 85], 52, PI * 0.15, PI * 0.85, 6, "#f59e0b"])
				view.cui_call("draw_arc", [[x + 420, y + 85], 58, 0, TAU, 10, "#14b8a6"])
				view.cui_call("draw_text", ["medium", 18, [x + 62, y + 73], "foreground", str(int(p * 100)) + "%"])
			_demo_canvas(view, "demo_mdc_arc_main", 176, paint)
			view.muted("Left: animated progress ring; middle: partial arc; right: full ring (a1-a0 = TAU).")
			view.column_end()

		"draw_line":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				for i in range(11):
					view.cui_call("draw_line", [[x + 20 + i * 26, y + 16], [x + 20 + i * 26, y + 156], 1, "border_subtle"])
				view.cui_call("draw_line", [[x + 20, y + 150], [x + 520, y + 26], 4.0, "accent"])
				view.cui_call("draw_line", [[x + 20, y + 26], [x + 520, y + 150], 1.5, "#f43f5e"])
			_demo_canvas(view, "demo_mdc_line_main", 176, paint)
			view.muted("Vertical reference grid with two diagonal lines of different widths (4.0 / 1.5).")
			view.column_end()

		"draw_polyline":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var pts = []
				for i in range(48):
					var u = float(i) / 47.0
					pts.append([x + 20.0 + u * 340.0, y + 90.0 + sin(u * 12.0 + Time.get_ticks_msec() / 600.0) * 44.0])
				view.cui_call("draw_polyline", [pts, 3.0, "#38bdf8", false])
				var closed_pts = [[x + 420, y + 40], [x + 500, y + 60], [x + 530, y + 120], [x + 470, y + 150], [x + 410, y + 120]]
				view.cui_call("draw_polyline", [closed_pts, 2.5, "#a3e635", true])
			_demo_canvas(view, "demo_mdc_polyline_main", 190, paint)
			view.muted("Left: open animated curve with closed=false; right: closed polygon outline with closed=true.")
			view.column_end()

		"draw_polygon":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var hex = []
				for i in range(6):
					var a = i * TAU / 6.0 - PI * 0.5
					hex.append([x + 100.0 + cos(a) * 64.0, y + 95.0 + sin(a) * 64.0])
				view.cui_call("draw_polygon", [hex, "#7c3aed"])
				var cx = x + 300.0
				var cy = y + 95.0
				var up_tri = []
				var down_tri = []
				for i in range(3):
					var a1 = -PI * 0.5 + i * TAU / 3.0
					var a2 = PI * 0.5 + i * TAU / 3.0
					up_tri.append([cx + cos(a1) * 64.0, cy + sin(a1) * 64.0])
					down_tri.append([cx + cos(a2) * 64.0, cy + sin(a2) * 64.0])
				view.cui_call("draw_polygon", [up_tri, Color(0.2, 0.83, 0.6, 0.8)])
				view.cui_call("draw_polygon", [down_tri, Color(0.98, 0.45, 0.09, 0.8)])
			_demo_canvas(view, "demo_mdc_polygon_main", 194, paint)
			view.muted("One convex hexagon plus two overlapping translucent convex triangles forming a six-pointed star (concave split into convex).")
			view.column_end()

		"draw_text":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_text", ["display", 28, [x + 20, y + 16], "foreground", "Display Heading 28pt"])
				view.cui_call("draw_text", ["medium", 18, [x + 20, y + 62], "accent", "Medium Accent Body - UTF-8 Auto Length"])
				view.cui_call("draw_text", ["mono", 15, [x + 20, y + 100], "muted", "mono 14: pos=(x+20, y+100), len=-1"])
				view.cui_call("draw_text", ["body", 16, [x + 20, y + 132], "info", "body Default Role - Color Token \"info\""])
			_demo_canvas(view, "demo_mdc_draw_text_main", 172, paint)
			view.muted("pos is the top-left of the line box; len is in bytes, with -1 for automatic strlen.")
			view.column_end()

		"draw_icon":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var icons = ["star", "heart", "zap", "sparkles", "check", "shield"]
				for i in range(icons.size()):
					var r = [x + 16 + i * 88, y + 24, 56, 56]
					view.cui_call("draw_rect", [r, 12, "surface_muted"])
					view.cui_call("draw_icon", [icons[i], r, 28, "accent" if i % 2 == 0 else "foreground"])
			_demo_canvas(view, "demo_mdc_draw_icon_main", 108, paint)
			view.muted("Built-in icon names (star / heart / zap / sparkles / check / shield) map automatically to Lucide glyphs.")
			view.column_end()

		"draw_emoji":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var emojis = ["😀", "🚀", "🎨", "⭐", "🔥"]
				for i in range(emojis.size()):
					var r = [x + 24 + i * 104, y + 20, 56, 56]
					view.cui_call("draw_emoji", [emojis[i], -1, r])
					view.cui_call("draw_emoji", [emojis[i], -1, [x + 24 + i * 104, y + 86, 28, 28]])
			_demo_canvas(view, "demo_mdc_draw_emoji_main", 140, paint)
			view.muted("Note the positional argument order (utf8, len, r): the 2nd argument is byte length (-1 for auto).")
			view.column_end()

		"draw_image":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var img = _get_demo_image()
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				var r1 = [x + 16, y + 16, 256, 156]
				var r2 = [x + 292, y + 16, 256, 156]
				view.cui_call("draw_shadow", [r1, 14, 18, 0, [0, 6], Color(0, 0, 0, 0.3)])
				view.cui_call("draw_image", [img, r1, [0, 0, 1, 1], 14])
				view.cui_call("draw_image", [img, r2, [0.22, 0.12, 0.55, 0.55], 14, "#ffd8be"])
			_demo_canvas(view, "demo_mdc_draw_image_main", 192, paint)
			view.muted("Left: full UV [0,0,1,1]; right: zoomed UV [0.22,0.12,0.55,0.55] + warm tint.")
			view.column_end()

		"push_clip":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			var paint = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect", [[x + 16, y + 16, 528, 148], 12, "surface_muted"])
				var t = Time.get_ticks_msec() / 1000.0
				var clip_r = [x + 40, y + 36, 240, 108]
				view.cui_call("push_clip", [clip_r])
				view.cui_call("draw_rect_border", [clip_r, 0, "transparent", "accent", 2])
				for i in range(-2, 16):
					var bx = x + 40 + fmod(i * 28.0 + t * 60.0, 560.0) - 28.0
					view.cui_call("draw_rect", [[bx, y + 36, 14, 108], 0, Color(0.39, 0.4, 0.96, 0.55)])
				view.cui_call("pop_clip", [])
				view.cui_call("push_clip", [[x + 320, y + 56, 120, 68]])
				view.cui_call("draw_circle", [[x + 380, y + 90], 64, "#f43f5e"])
				view.cui_call("pop_clip", [])
				view.cui_call("draw_rect_border", [[x + 320, y + 56, 120, 68], 0, "transparent", "foreground", 1])
			_demo_canvas(view, "demo_mdc_clip_main", 184, paint)
			view.muted("Stripes in the left box are limited by push_clip; the large circle on the right is clipped to the window shape; both manually pop_clip inside the callback.")
			view.column_end()

		"gradient_text":
			view.column_begin({"width": 560, "gap": 14, "align": "start"})
			view.cui_call("gradient_text", ["Motion makes UI feel alive", {"size": 32, "font": "display", "from": "#6366f1", "to": "#ec4899", "animate": true}])
			view.cui_call("gradient_text", ["Static Two-Color Gradient", {"size": 24, "font": "medium", "from": "#0ea5e9", "to": "#14b8a6"}])
			view.cui_call("gradient_text", ["Default Theme Gradient (no from / to)", {"size": 20}])
			view.muted("With animate=true the gradient phase drifts over time; it stays static when reduced motion is enabled in the system.")
			view.column_end()

		"shimmer_text":
			view.column_begin({"width": 560, "gap": 14, "align": "start"})
			view.cui_call("shimmer_text", ["Thinking... Analyzing context and retrieval results", {"size": 22}])
			view.cui_call("shimmer_text", ["Syncing cloud workspace and collaborator cursor positions...", {"size": 18, "speed": 0.9, "color": "#818cf8"}])
			view.cui_call("shimmer_text", ["Highlight sweep over the default muted text color", {"size": 16, "speed": 0.5}])
			view.muted("speed is sweeps per second (default 0.6); ideal for model inference, syncing, and queueing states.")
			view.column_end()

		"typewriter":
			view.column_begin({"width": 560, "gap": 12, "align": "start"})
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("Replay", {"size": "sm", "variant": "outline"}):
				_tw_restart += 1
			if view.button("Toggle Streamed Append", {"size": "sm", "variant": "secondary"}):
				_tw_restart += 2
			view.secondary("Clicking a button changes the id to replay")
			view.row_end()
			var full_text = "As streaming tokens keep arriving, the typewriter continues from its previous progress without flickering or restarting."
			if _tw_restart % 2 == 1:
				full_text += " (Appended new second-half content while keeping the prefix unchanged!)"
			var d1 = view.cui_call("typewriter", ["demo_mdc_tw_stream_" + str(int(_tw_restart / 2)), full_text, {"size": 18, "speed": 36, "caret": true, "width": 540}])
			var d2 = view.cui_call("typewriter", ["demo_mdc_tw_fixed_" + str(_tw_restart), "Hello from CUI typewriter! ", {"size": 20, "speed": 24, "caret": false, "delay": 0.3}])
			view.muted("Main stream line done=" + str(d1) + " | second line done=" + str(d2))
			view.column_end()

		"text_reveal":
			view.column_begin({"width": 560, "gap": 12, "align": "start"})
			if view.button("Change Text to Replay", {"size": "sm", "variant": "outline"}):
				_reveal_idx = (_reveal_idx + 1) % REVEAL_TEXTS.size()
			view.cui_call("text_reveal", ["demo_mdc_reveal_main", REVEAL_TEXTS[_reveal_idx], {"size": 22, "speed": 10, "width": 540}])
			view.cui_call("text_reveal", ["demo_mdc_reveal_en", "Words rise softly into place one after another.", {"size": 19, "delay": 0.2, "color": "accent", "width": 540}])
			view.muted("Words are split by spaces; text with fewer spaces reveals in space-delimited chunks in sequence. Changing text replays automatically.")
			view.column_end()

		"word_rotate":
			view.column_begin({"width": 560, "gap": 14, "align": "start"})
			view.row_begin({"width": 560, "gap": 12, "align": "center"})
			view.heading("Bring to your team", 2)
			view.cui_call("word_rotate", ["demo_mdc_wr_main", ["Agile workflows", "Clearer design", "Better tools", "Faster delivery"], 1.8, {"size": 28, "font": "display", "color": "accent"}])
			view.row_end()
			view.cui_call("word_rotate", ["demo_mdc_wr_en", ["Build", "Prototype", "Ship", "Iterate"], 1.5, {"size": 20, "font": "mono", "color": "#14b8a6"}])
			view.muted("Word width changes transition smoothly via a spring; interval controls rotation seconds.")
			view.column_end()

		"spotlight":
			view.column_begin({"width": 560, "gap": 12, "align": "start"})
			if view.button("Toggle Border Beam (current: " + str(_spot_beam) + ")", {"size": "sm", "variant": "outline"}):
				_spot_beam = not _spot_beam
			view.cui_call("spotlight_begin", ["demo_mdc_spot_main", {"width": 560, "pad": 22, "gap": 8, "beam": _spot_beam, "color": "#818cf8"}])
			view.heading("Spotlight Card", 3)
			view.secondary("Move the mouse anywhere over the card: the glow follows the pointer and lights up the nearest edge.")
			view.row_begin({"width": 520, "gap": 10})
			view.button("Primary Action", {"size": "sm", "variant": "primary"})
			view.button("Secondary Action", {"size": "sm", "variant": "outline"})
			view.row_end()
			view.cui_call("spotlight_end", [])
			view.muted("Child components are submitted normally between spotlight_begin and spotlight_end; scopes auto-close if end is not called manually.")
			view.column_end()

		"live_cursors":
			view.column_begin({"width": 560, "gap": 10, "align": "start"})
			view.row_begin({"width": 560, "gap": 10, "align": "center"})
			if view.button("Toggle Smooth Glide (no_glide: " + str(_lc_no_glide) + ")", {"size": "sm", "variant": "outline"}):
				_lc_no_glide = not _lc_no_glide
			view.muted("no_glide=false: spring-smoothed gliding toward moving targets; no_glide=true: follows target directly with no easing (cursor targets are moving continuously)")
			view.row_end()
			var paint_bg = func(info):
				var x = float(info["x"])
				var y = float(info["y"])
				view.cui_call("draw_rect", [[x, y, info["w"], info["h"]], 12, "surface_muted"])
				for i in range(1, 12):
					view.cui_call("draw_line", [[x + i * 48, y], [x + i * 48, y + info["h"]], 1, "border_subtle"])
				for j in range(1, 5):
					view.cui_call("draw_line", [[x, y + j * 48], [x + info["w"], y + j * 48], 1, "border_subtle"])
			_demo_canvas(view, "demo_mdc_lc_board", 240, paint_bg)
			var t = Time.get_ticks_msec() / 1000.0
			var users = [
				{"name": "Mina", "color": "#6366f1", "x": 160.0 + cos(t * 0.9) * 95.0, "y": 95.0 + sin(t * 1.2) * 48.0, "says": "This motion curve feels smooth!"},
				{"name": "Lin Xiao", "tone": "teal", "x": 360.0 + sin(t * 0.7) * 110.0, "y": 130.0 + cos(t * 1.1) * 45.0},
				{"name": "Alex", "color": "#f59e0b", "x": 260.0 + cos(t * 0.5 + 1.0) * 180.0, "y": 170.0 + sin(t * 0.8) * 30.0, "says": "I agree"},
			]
			view.cui_call("live_cursors", ["demo_mdc_lc_main", users, {"no_glide": _lc_no_glide}])
			view.column_end()
