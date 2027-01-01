extends RefCounted

func category_name() -> String:
	return "Charts and Visualization"

func items() -> Array:
	return [
		{"id": "line_chart", "cat": "Charts and Visualization", "title": "Line Chart", "method": "line_chart", "brief": "Multi-series lines, area fills, and annotations", "methods": ["line_chart"]},
		{"id": "bar_chart", "cat": "Charts and Visualization", "title": "Bar Chart", "method": "bar_chart", "brief": "Grouped and stacked bar comparisons", "methods": ["bar_chart"]},
		{"id": "donut_chart", "cat": "Charts and Visualization", "title": "Donut Chart", "method": "donut_chart", "brief": "Proportion ring chart with legend", "methods": ["donut_chart"]},
		{"id": "sparkline", "cat": "Charts and Visualization", "title": "Sparkline", "method": "sparkline", "brief": "Compact inline trend curves", "methods": ["sparkline"]},
		{"id": "radar_chart", "cat": "Charts and Visualization", "title": "Radar Chart", "method": "radar_chart", "brief": "Multi-dimensional radar polygons", "methods": ["radar_chart"]},
		{"id": "scatter_chart", "cat": "Charts and Visualization", "title": "Scatter and Bubble Chart", "method": "scatter_chart", "brief": "2D scatter distribution with bubble sizes", "methods": ["scatter_chart"]},
		{"id": "candlestick", "cat": "Charts and Visualization", "title": "Candlestick Chart", "method": "candlestick", "brief": "OHLC candles, volume, and moving average overlays", "methods": ["candlestick"]},
		{"id": "dot_chart", "cat": "Charts and Visualization", "title": "Dot Chart", "method": "dot_chart", "brief": "Stacked dot distribution from samples", "methods": ["dot_chart"]},
		{"id": "gauge", "cat": "Charts and Visualization", "title": "Simple Gauge", "method": "gauge", "brief": "Lightweight 0..1 arc gauge", "methods": ["gauge"]},
		{"id": "radial_gauge", "cat": "Charts and Visualization", "title": "Radial Gauge", "method": "radial_gauge", "brief": "Multi-style range gauges with color bands and targets", "methods": ["radial_gauge"]},
		{"id": "activity_rings", "cat": "Charts and Visualization", "title": "Activity Rings", "method": "activity_rings", "brief": "Concentric progress rings with center summary", "methods": ["activity_rings"]},
		{"id": "heatmap", "cat": "Charts and Visualization", "title": "Heatmap", "method": "heatmap", "brief": "Matrix heatmap with five color levels", "methods": ["heatmap"]},
		{"id": "calendar_heatmap", "cat": "Charts and Visualization", "title": "Calendar Heatmap", "method": "calendar_heatmap", "brief": "Weekly grid of daily activity cells", "methods": ["calendar_heatmap"]},
		{"id": "waffle", "cat": "Charts and Visualization", "title": "Waffle Chart", "method": "waffle", "brief": "Percentage breakdown in a cell matrix", "methods": ["waffle"]},
		{"id": "funnel", "cat": "Charts and Visualization", "title": "Funnel Chart", "method": "funnel", "brief": "Stage conversion funnel and retention rates", "methods": ["funnel"]},
		{"id": "sankey", "cat": "Charts and Visualization", "title": "Sankey Diagram", "method": "sankey", "brief": "Flow distribution and node destinations", "methods": ["sankey"]},
		{"id": "bar_list", "cat": "Charts and Visualization", "title": "Bar List", "method": "bar_list", "brief": "Horizontal value rankings with proportion bars", "methods": ["bar_list"]},
		{"id": "split_bar", "cat": "Charts and Visualization", "title": "Split Bar", "method": "split_bar", "brief": "Single stacked share bar with legend", "methods": ["split_bar"]},
		{"id": "pattern_meter", "cat": "Charts and Visualization", "title": "Pattern Meter", "method": "pattern_meter", "brief": "Capacity bar distinguished by dot density", "methods": ["pattern_meter"]},
		{"id": "flame_graph", "cat": "Charts and Visualization", "title": "Flame Graph", "method": "flame_graph", "brief": "Call stack timing flame graph and span tools", "methods": ["flame_graph", "flame_sort", "flame_span_rect"]},
		{"id": "curve_editor", "cat": "Charts and Visualization", "title": "Curve Editor", "method": "curve_editor", "brief": "Draggable keyframes and Bezier curves", "methods": ["curve_editor", "curve_eval"]},
		{"id": "gradient_editor", "cat": "Charts and Visualization", "title": "Gradient Editor", "method": "gradient_editor", "brief": "Color stop position and gradient editing", "methods": ["gradient_editor", "gradient_eval"]},
		{"id": "timeline_editor", "cat": "Charts and Visualization", "title": "Timeline Editor", "method": "timeline_editor", "brief": "Multi-track keyframes, clips, and playhead", "methods": ["timeline_editor"]},
		{"id": "time_histogram", "cat": "Charts and Visualization", "title": "Time Histogram", "method": "time_histogram", "brief": "Time-bucketed bars and range selection", "methods": ["time_histogram"]},
		{"id": "uptime", "cat": "Charts and Visualization", "title": "Uptime", "method": "uptime", "brief": "Daily availability status bars for multiple services", "methods": ["uptime"]},
		{"id": "coverage", "cat": "Charts and Visualization", "title": "Test Coverage", "method": "coverage", "brief": "Tree table of line, branch, and function coverage", "methods": ["coverage"]},
		{"id": "waterfall", "cat": "Charts and Visualization", "title": "Network Waterfall", "method": "waterfall", "brief": "Request phase timing on a waterfall timeline", "methods": ["waterfall"]},
		{"id": "waveform", "cat": "Charts and Visualization", "title": "Waveform", "method": "waveform", "brief": "Peak waveform with draggable playback progress", "methods": ["waveform"]},
	]

func docs() -> Dictionary:
	return {
		"line_chart": {
			"intro": "Line charts draw one or more series of values arranged by index (or over the x_min..x_max range), with built-in crosshair hover tooltips, entrance animations, and a legend. Supports smooth curves (smooth), area fills (area), dithered fills (dither), multi-series stacking (stacked), and vertical, horizontal, and point annotations. All values and strings are copied into frame memory by the wrapper, making them safe for deferred drawing.",
			"code": "var r = cui_call(\"line_chart\", [\"lc1\", [\n    {\"name\": \"Revenue\", \"values\": [12, 18, 15, 24, 30]},\n    {\"name\": \"Expenses\", \"values\": [8, 11, 10, 14, 16], \"color\": \"#f97316\"}\n], {\"width\": 520, \"height\": 200, \"area\": true, \"smooth\": true, \"format\": \"%.0f\"}])",
			"opts": [
				["args[0] (id)", "Unique chart id string; identical ids share hover and entrance animation state"],
				["args[1] (series)", "Series array (Array): each Dictionary contains name (String, optional), values (numeric array), and color (optional color)"],
				["opts.width / opts.height", "Width as cui_size (number, \"fill\", etc.) and height in points (default 220)"],
				["opts.labels / label_count", "X-axis label string array; label_count defaults to the array length, and 0 uses data point indices"],
				["opts.area / smooth / stacked", "area fills below the line; smooth interpolates curves; stacked stacks multiple series"],
				["opts.dither", "Dithered dot fill (implies area=true) that fades downward from the curve"],
				["opts.min / opts.max", "Fixed y-axis range; when min == max, a rounded automatic range is used"],
				["opts.format / no_grid / no_legend", "printf format for values (default \"%.0f\"); hide grid lines; hide legend"],
				["opts.x_min / opts.x_max", "x coordinates of the first and last points (double); when equal, annotation x values are treated as point indices"],
				["opts.annotations", "Annotation array: {kind: \"x\"/\"y\"/\"point\", x, y, label, detail, accent, color}; count is determined automatically"],
				["Returns", "Returns true on successful draw (the underlying C function returns void); returns null when called outside a build frame"],
			],
		},
		"bar_chart": {
			"intro": "Bar charts share cui_chart_opts and the series structure with line charts, drawing each series as grouped bars (default) or stacked bars (stacked=true). Suitable for monthly revenue comparisons, category counts, and histogram-style comparisons. Hover shows crosshairs and value tooltips.",
			"code": "cui_call(\"bar_chart\", [\"bc1\", [\n    {\"name\": \"This Quarter\", \"values\": [30, 45, 38, 60]},\n    {\"name\": \"Last Quarter\", \"values\": [24, 39, 35, 48]}\n], {\"width\": 520, \"height\": 200, \"labels\": [\"Q1\", \"Q2\", \"Q3\", \"Q4\"], \"format\": \"%.0f\"}])",
			"opts": [
				["args[0] (id)", "Unique chart id string"],
				["args[1] (series)", "Series array [{name, values, color?}]; multiple series are automatically grouped side by side"],
				["opts.stacked", "When true, multiple series are stacked within the same bar"],
				["opts.labels / width / height", "X-axis label array, width as cui_size, and height in points"],
				["opts.min / max / format", "Fixed y-axis range and value format"],
				["opts.no_grid / no_legend", "Hide grid or legend"],
				["opts.annotations / x_min / x_max", "Same annotation array and first/last x coordinates as line_chart"],
				["Returns", "Returns true on successful draw"],
			],
		},
		"donut_chart": {
			"intro": "Donut charts render a set of positive shares as ring segments, with an automatic legend of names, percentages, and share bars on the right (or below when space is tight). When format contains %, the center shows the percentage of the largest (or hovered) segment; otherwise it shows the total value. Hovered segments are highlighted with a thicker stroke.",
			"code": "cui_call(\"donut_chart\", [\"dc1\", [42, 28, 18, 12], [\"R&D\", \"Marketing\", \"Operations\", \"Other\"], {\"width\": 520, \"height\": 180, \"format\": \"%.0f%%\"}])",
			"opts": [
				["args[0] (id)", "Unique chart id string"],
				["args[1] (values)", "Non-negative numeric array (Array or PackedFloat32Array); segment count is the array length"],
				["args[2] (labels)", "Label string array (same length as values); pass null to hide the legend"],
				["opts.format", "Center value format, such as \"%.0f\" or \"%.0f%%\" (shows segment share when %% is present)"],
				["opts.height / opts.width", "Ring diameter height (default 180) and overall width as cui_size"],
				["opts.no_legend", "When true, the legend is not drawn"],
				["Returns", "Returns true on successful draw"],
			],
		},
		"sparkline": {
			"intro": "Sparklines are ultra-compact inline curves without axes, legends, or background boxes, commonly used in metric cards, table cells, or below KPI values to show recent trends. Arguments do not include an id (CUI generates one internally), and the color defaults to the theme series_1 token when unspecified.",
			"code": "cui_call(\"sparkline\", [[3.2, 3.8, 3.5, 4.4, 5.1, 4.9, 6.0], 160, 36, \"#22c55e\"])",
			"opts": [
				["args[0] (values)", "Numeric array (Array or PackedFloat32Array); count is taken from the array length"],
				["args[1] (width)", "Width as cui_size: point count, \"fill\", etc. (default 120)"],
				["args[2] (height)", "Height in points (default 32; values <=0 are treated as 32)"],
				["args[3] (color)", "Curve color: Color, token name, \"#rrggbb\", or [r,g,b,a]; defaults to theme series_1"],
				["Returns", "Returns true on successful draw"],
			],
		},
		"radar_chart": {
			"intro": "Radar charts compare one or more series of values across multiple radial axes, suitable for capability assessments, product comparisons, and preference profiles. The last series is typically the current option and is emphasized; hovering an axis shows a value tooltip chip for the nearest series on that axis.",
			"code": "var clicked = cui_call(\"radar_chart\", [\"rc1\", [\n    {\"name\": \"Plan A\", \"values\": [82, 90, 76, 88, 70]},\n    {\"name\": \"Plan B\", \"values\": [70, 78, 88, 72, 84]}\n], [\"Speed\", \"Quality\", \"Battery\", \"Cooling\", \"Price\"], {\"size\": 220, \"max\": 100, \"format\": \"%.0f\"}])",
			"opts": [
				["args[0] (id)", "Unique chart id string"],
				["args[1] (series)", "Series array [{name, values, color?}]; each values array should ideally match the axis count"],
				["args[2] (axes)", "Axis name string array (axis_count is taken from the array length)"],
				["opts.size / max", "Target outer diameter (default 260, shrinks to fit container width) and outer maximum value (0 rounds automatically)"],
				["opts.format / no_legend", "Value format and whether to hide the legend"],
				["Returns", "int: index of the axis clicked this frame (0..axis_count-1), or -1 if none"],
			],
		},
		"scatter_chart": {
			"intro": "Scatter charts plot data point distributions on a 2D plane. When a series provides a sizes array, it becomes a bubble chart with bubble radii scaled relative to the maximum size. Two or more series display a legend, and hovering a point shows its x, y, and bubble size details.",
			"code": "var clicked = cui_call(\"scatter_chart\", [\"sc1\", [\n    {\"name\": \"Product A\", \"points\": [[10, 20], [25, 38], [40, 31], [55, 62]], \"sizes\": [10, 22, 16, 30]},\n    {\"name\": \"Product B\", \"points\": [[15, 30], [30, 24], [48, 50]], \"color\": \"#ec4899\"}\n], {\"width\": 520, \"height\": 240, \"x_label\": \"Price\", \"y_label\": \"Satisfaction\"}])",
			"opts": [
				["args[0] (id)", "Unique chart id string"],
				["args[1] (series)", "Series array: {name, points: array of 2D points (Vector2 / [x,y] / {x,y}), sizes?: numeric array, color?}; points length sets this series count"],
				["opts.width / height", "Canvas width as cui_size and height (default 280)"],
				["opts.x_label / y_label", "Title below the x axis and title above the y axis, also used as tooltip field names"],
				["opts.x_format / y_format", "printf format for coordinate values"],
				["opts.no_legend", "Set to true with multiple series to hide the legend"],
				["Returns", "int: flat index of the clicked point across all series concatenated in order (sum of preceding series sizes plus within-series index), or -1 if none"],
			],
		},
		"candlestick": {
			"intro": "Candlestick charts draw financial OHLC candles with volume bars at the bottom, supporting mouse-wheel zoom, drag panning, keyboard crosshair movement, and up to 4 overlay lines (such as MA5/MA20 moving averages). Trend lines can be overlaid via overlays, and ohlc=true switches to American OHLC bars.",
			"code": "var idx = cui_call(\"candlestick\", [\"cs1\", [\n    {\"open\": 100, \"high\": 106, \"low\": 98, \"close\": 104, \"volume\": 1200},\n    {\"open\": 104, \"high\": 109, \"low\": 102, \"close\": 103, \"volume\": 1500},\n    {\"open\": 103, \"high\": 112, \"low\": 102, \"close\": 110, \"volume\": 2100}\n], {\"width\": 520, \"height\": 240, \"labels\": [\"Mon\", \"Tue\", \"Wed\"], \"overlays\": [{\"name\": \"MA2\", \"values\": [100, 103, 106]}]})",
			"opts": [
				["args[0] (id)", "Unique chart id string"],
				["args[1] (candles)", "Candle array of Dictionaries: {open, high, low, close, volume?}; a volume of 0 draws no volume bar"],
				["opts.width / height", "Width as cui_size and height in points (default 320)"],
				["opts.labels", "Date/time label string array for each candle, used on the time axis and in tooltips"],
				["opts.format / ohlc / no_volume", "Price format (default \"%.2f\"); OHLC bar mode; hide volume bars"],
				["opts.overlays", "Overlay line series array [{name, values, color?}], up to 4 series, with one value per candle"],
				["opts.up / down", "Up and down colors (default to theme success and danger)"],
				["Returns", "int: candle index under the crosshair (pointer or arrow keys), or -1 if none"],
			],
		},
		"dot_chart": {
			"intro": "Dot charts draw each sampled value as vertically stacked dots, creating a dot-matrix histogram or level-meter density. Suitable for load sampling, signal strength, and biological sequence data. Supports hour-based x units (x_units=\"hours\"), custom dot pitch, annotation lines, and hover value readouts.",
			"code": "var r = cui_call(\"dot_chart\", [\"dot1\", [\n    {\"name\": \"Channel A\", \"values\": [2, 5, 8, 4, 10, 7, 3, 6], \"accent\": true},\n    {\"name\": \"Channel B\", \"values\": [1, 2, 3, 5, 4, 3, 2, 2]}\n], null, {\"width\": 520, \"height\": 190, \"unit\": \"MS\", \"pitch\": 8}])",
			"opts": [
				["args[0] (id)", "Unique chart id string"],
				["args[1] (series)", "Dot series array [{name?, values: numeric array, accent?: bool}] (up to 16 series; negative values count as 0)"],
				["args[2] (count)", "Sample count per series; when null or omitted, defaults to the maximum values array length across series"],
				["opts.width / height", "Width as cui_size and plot height (default 200)"],
				["opts.x_min / x_max / x_units / x_step", "First and last sample x values (0..count-1 when equal), \"number\"/\"hours\" units, and label step (0 for automatic)"],
				["opts.min / max / format / unit", "Value range (automatic when min==max), readout format, and unit suffix"],
				["opts.pitch", "Dot center spacing in points (default 6, clamped to 3..40)"],
				["opts.no_grid / no_axis / no_readout", "Hide background dim-dot grid / x labels / pointer value readout"],
				["opts.annotations", "Same annotation array as line_chart"],
				["Returns", "Dictionary: {hovered (hovered sample index or -1), x (sample x coordinate), value (stacked total), clicked (clicked or Enter activated this frame)}"],
			],
		},
		"gauge": {
			"intro": "Gauge is the lightest 0..1 arc gauge in CUI: a rounded thick arc track, value arc, and label below. Values above 0.75 turn warning yellow and above 0.9 turn danger red, with built-in smooth tweening. Note that the internal id is derived from label, so multiple gauges in the same container need distinct labels (or use \"Display Name###unique_id\").",
			"code": "cui_call(\"gauge\", [\"CPU Usage###demo_cpu\", 0.68, 130])\ncui_call(\"gauge\", [\"Memory Pressure###demo_mem\", 0.92, 130])",
			"opts": [
				["args[0] (label)", "Text shown below the gauge, also used as its internal id (avoid duplicates within the same parent container)"],
				["args[1] (value)", "0..1 ratio value (automatically clamped) that drives animation and color thresholds"],
				["args[2] (size)", "Side length in points of the square bounding the gauge (default 140; 140 when <=0)"],
				["Returns", "Returns true on successful draw"],
			],
		},
		"radial_gauge": {
			"intro": "Radial gauges support four visual styles: auto (segments when bands are set, otherwise arc), arc (round-capped arc), segments (segmented indicator), and ring (thin ring starting from the top). Supports color bands, target marker, endpoint value labels, and detail text below.",
			"code": "cui_call(\"radial_gauge\", [\"rg1\", 72, 0, 100, {\n    \"label\": \"Load\", \"unit\": \"%\", \"size\": 200, \"style\": \"arc\",\n    \"bands\": [{\"to\": 60, \"tone\": \"success\"}, {\"to\": 85, \"tone\": \"warning\"}, {\"to\": 100, \"tone\": \"danger\"}],\n    \"show_target\": true, \"target\": 80, \"detail\": \"Peak today 89%\"\n}])",
			"opts": [
				["args[0] (id)", "Unique gauge id string"],
				["args[1] (value)", "Current value (between min and max)"],
				["args[2] / args[3] (min, max)", "Minimum and maximum of the scale"],
				["opts.label / unit / detail", "Label below the value, unit suffix after the value, and secondary detail text at the bottom"],
				["opts.format / size / sweep", "Value format (large numbers abbreviated by default, e.g. 1.8k), width in points (default 200), and arc sweep angle (default 270)"],
				["opts.bands", "Color band array [{to: upper bound, tone: \"success\"/\"warning\"/\"danger\" etc., name?: segment name}], up to 16 entries"],
				["opts.style", "\"auto\" / \"arc\" / \"segments\" / \"ring\" (integers 0..3 also accepted)"],
				["opts.ticks / target / show_target / color", "ticks=-1 hides end ticks; target and show_target draw the target marker; color sets a custom arc color"],
				["Returns", "Returns true on successful draw"],
			],
		},
		"activity_rings": {
			"intro": "Activity rings are inspired by fitness rings, showing completion for up to 8 metrics with concentric rings (value=1 is one full circle, with up to 4 overlapping turns supported). Supports large center text (center), caption text, and a side legend with names and percentages, with elastic entrance animation and hover tooltips.",
			"code": "var clicked = cui_call(\"activity_rings\", [\"ar1\", [\n    {\"label\": \"Move\", \"value\": 0.86, \"color\": \"#ef4444\"},\n    {\"label\": \"Exercise\", \"value\": 0.64, \"color\": \"#22c55e\"},\n    {\"label\": \"Stand\", \"value\": 0.45, \"color\": \"#3b82f6\"}\n], {\"size\": 170, \"center\": \"65%\", \"caption\": \"Daily Goal\", \"legend\": true}])",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (rings)", "Ring array [{label, value (1 = full circle), color?}]; at most the first 8 are used"],
				["opts.size / thickness", "Outer diameter in points (default 150) and thickness of each ring (default size/10, at least 8)"],
				["opts.center / caption", "Large center text and smaller caption below it (caption shows only when center is non-empty and space permits)"],
				["opts.legend", "When true, shows a legend of names and percentages beside the rings"],
				["Returns", "int: index of the ring clicked this frame (legend row clicks also count), or -1 if none"],
			],
		},
		"heatmap": {
			"intro": "Heatmaps map rows x cols matrix values onto five discrete color steps (blending from the base color toward the target color), with each cell drawn as a rounded square. Suitable for weekday-by-hour activity matrices, correlation matrices, or server room loads. Row labels appear on the left and column labels below; overlapping column labels are omitted automatically.",
			"code": "var idx = cui_call(\"heatmap\", [\"hm1\", [\n    1, 3, 5, 2,\n    4, 8, 9, 6,\n    2, 6, 10, 7\n], 3, 4, {\"row_labels\": [\"Mon\", \"Tue\", \"Wed\"], \"col_labels\": [\"Morning\", \"Noon\", \"Evening\", \"Night\"], \"cell\": 34}])",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (values)", "Row-major flattened numeric array (length at least rows*cols; the wrapper pads with 0 if shorter to prevent out-of-bounds access)"],
				["args[2] / args[3] (rows, cols)", "Matrix row and column counts (non-negative integers)"],
				["opts.row_labels / col_labels", "Row label and column label string arrays"],
				["opts.cell", "Cell side length in points (defaults to fitting the width)"],
				["opts.min / max", "Value mapping range (when max<=min, min and max are computed from the full matrix)"],
				["opts.color / format / width", "Target color for the highest step (default accent), value format, and overall width"],
				["Returns", "int: index of the cell clicked this frame (row * cols + col), or -1 if none"],
			],
		},
		"calendar_heatmap": {
			"intro": "Calendar heatmaps follow the GitHub contribution calendar style, placing daily values from start into weekly columns of 7 rows (Monday to Sunday) with five color intensity levels scaled by the maximum. Suitable for commits, workout check-ins, and learning activity.",
			"code": "var idx = cui_call(\"calendar_heatmap\", [\"chm1\", \"2025-01-01\", [0, 2, 1, 5, 3, 0, 4, 2, 7, 1, 3, 6], {\"cell\": 12, \"unit\": \"events\"}])",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (start_date)", "Start date: Dictionary {year, month, day}, array [y, m, d], or string \"YYYY-MM-DD\"; defaults to today if invalid"],
				["args[2] (values)", "Daily value array starting from start"],
				["opts.days", "Optional maximum number of days to draw (defaults to values length and is clamped to a safe length when exceeding it)"],
				["opts.cell / color / format / unit", "Cell side length (default 11), top color of the color scale, and hover tooltip value format and unit"],
				["Returns", "int: index of the day clicked this frame (days since start, 0-based), or -1 if none"],
			],
		},
		"waffle": {
			"intro": "Waffle charts use a columns x rows grid of small squares (default 10x10, 100 cells) to represent proportions, assigning squares by the largest remainder method with a legend of names and shares on the right. Better than pie charts for discrete percentages and highly legible reports.",
			"code": "var idx = cui_call(\"waffle\", [\"wf1\", [\n    {\"label\": \"Done\", \"value\": 58, \"color\": \"#22c55e\"},\n    {\"label\": \"In Progress\", \"value\": 27, \"color\": \"#3b82f6\"},\n    {\"label\": \"Not Started\", \"value\": 15, \"color\": \"#a1a1aa\"}\n], {\"columns\": 10, \"rows\": 10, \"cell\": 18})",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (items)", "Category array [{label, value, color?}]; palette colors are assigned automatically when color is omitted"],
				["opts.cell", "Cell side length in points (default 18)"],
				["opts.columns / rows", "Column and row counts (up to 60 each, default 10x10)"],
				["opts.format", "Tooltip value format"],
				["Returns", "int: index of the category clicked this frame (category of hovered cell or legend row), or -1 if none"],
			],
		},
		"funnel": {
			"intro": "Funnel charts draw horizontal bars that narrow from top to bottom by stage, with stage names on the left and hover tooltips showing current count, ratio to the first stage, and conversion rate from the previous stage. Suitable for signup funnels, sales pipelines, and process pass-rate analysis.",
			"code": "var idx = cui_call(\"funnel\", [\"fn1\", [\n    {\"label\": \"Visit Landing Page\", \"value\": 10000},\n    {\"label\": \"Sign Up\", \"value\": 4200},\n    {\"label\": \"Complete Onboarding\", \"value\": 2600},\n    {\"label\": \"Paid Subscription\", \"value\": 980}\n], {\"width\": 520, \"format\": \"%.0f\"})",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (stages)", "Stage array [{label, value, color?}], drawn top to bottom in array order"],
				["opts.width / height", "Width as cui_size and height (computed from stage count when 0)"],
				["opts.format / color", "Value format and main funnel color (default theme accent)"],
				["Returns", "int: index of the stage clicked this frame, or -1 if none"],
			],
		},
		"sankey": {
			"intro": "Sankey diagrams show flow distribution between nodes: source nodes on the left flow through intermediate nodes that merge or split into destination nodes on the right, with band thickness proportional to value. Links with non-positive values or out-of-bounds indices are filtered out. Clicking a link returns node_count plus the input link index to distinguish nodes from edges.",
			"code": "var hit = cui_call(\"sankey\", [\"sk1\",\n    [\"Search\", \"Direct\", \"Organic\", \"Paid\", \"Churn\"],\n    [\n        {\"from\": 0, \"to\": 2, \"value\": 60}, {\"from\": 1, \"to\": 2, \"value\": 40},\n        {\"from\": 0, \"to\": 4, \"value\": 20}, {\"from\": 2, \"to\": 3, \"value\": 70}\n], {\"width\": 540, \"height\": 260, \"format\": \"%.0f\"})",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (nodes)", "Node name string array (node_count is taken from the array length)"],
				["args[2] (links)", "Flow link array [{from: source index, to: target index, value: flow amount}] (link_count is taken from the array length)"],
				["opts.width / height", "Width as cui_size and height (default 300)"],
				["opts.format / node_width", "Value format and node bar width (default 6)"],
				["opts.node_colors", "Color array per node; null or empty color entries fall back to the palette or neutral gray"],
				["Returns", "int: node index when a node is clicked; node_count plus original links index when a link band is clicked; -1 if none"],
			],
		},
		"bar_list": {
			"intro": "Bar lists render labeled values as horizontal proportion bar rows, sorted descending by value by default (keep_order=true preserves input order). Suitable for top page rankings, keyword sources, or inventory rankings. Bars include formatted values and hover animations.",
			"code": "var idx = cui_call(\"bar_list\", [\"bl1\", [\n    {\"label\": \"/dashboard\", \"value\": 4820},\n    {\"label\": \"/pricing\", \"value\": 3150},\n    {\"label\": \"/docs\", \"value\": 2740}\n], {\"width\": 520, \"max_rows\": 5, \"format\": \"%.0f\"})",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (items)", "Item array [{label, value, color?}]"],
				["opts.width / format", "Width as cui_size (fills by default) and value format"],
				["opts.max_rows", "Show only the top N rows (0 shows all)"],
				["opts.keep_order", "true preserves input order; false (default) sorts by value descending"],
				["opts.color", "Uniform bar color (takes precedence over item.color)"],
				["Returns", "int: index of the clicked row in the original input array (original index even after sorting), or -1 if none"],
			],
		},
		"split_bar": {
			"intro": "Split bars use a single compact rounded horizontal stacked bar to show category shares, with a word-wrapped legend (including values and percentages) below. Suitable for disk partition shares, budget allocation, and top summary strips on cards.",
			"code": "var idx = cui_call(\"split_bar\", [\"sb1\", [\n    {\"label\": \"Code\", \"value\": 45, \"color\": \"#6366f1\"},\n    {\"label\": \"Assets\", \"value\": 35, \"color\": \"#14b8a6\"},\n    {\"label\": \"Docs\", \"value\": 20, \"color\": \"#f59e0b\"}\n], {\"width\": 520, \"height\": 14})",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (items)", "Segment array [{label, value, color?}]"],
				["opts.width / height / format", "Width as cui_size, bar height in points (default 10), and value format"],
				["opts.no_legend", "When true, hides the legend below"],
				["Returns", "int: index of the segment (bar or legend) clicked this frame, or -1 if none"],
			],
		},
		"pattern_meter": {
			"intro": "Pattern meters divide a meter bar into a 2pt dot grid, filling each part with a different dot density (density 0..1). Especially suited for printing, black-and-white reading, or grayscale dashboards. Supports total capacity (shows remaining Free space when total exceeds the sum of parts) and legend hover linking.",
			"code": "var shown = cui_call(\"pattern_meter\", [\"pm1\", [\n    {\"name\": \"Docs\", \"value\": 42, \"color\": \"#6366f1\", \"density\": 1.0},\n    {\"name\": \"Images\", \"value\": 28, \"color\": \"#14b8a6\", \"density\": 0.6},\n    {\"name\": \"Cache\", \"value\": 15, \"color\": \"#f59e0b\", \"density\": 0.3}\n], {\"label\": \"Storage\", \"unit\": \"GB\", \"total\": 128})",
			"opts": [
				["args[0] (id)", "Unique component id string"],
				["args[1] (parts)", "Part array [{name, value, color?, density?}] (up to 32 parts; when density=0, a default density sequence is used)"],
				["opts.total", "Total amount represented by the whole bar; 0 means the sum of the parts (no free segment)"],
				["opts.label / unit / format", "Top label, value unit suffix, and printf format for values (default \"%g\")"],
				["opts.free_label", "Legend name for remaining space (default \"Free\"; pass an empty string to omit this legend entry)"],
				["opts.grayscale / no_legend", "Grayscale foreground distinguished only by density / hide legend"],
				["opts.height / width", "Bar height in points (default 18) and width as cui_size (fills by default)"],
				["Returns", "int: index of the currently highlighted part (hovered part first, then keyboard-selected part), or -1 if none"],
			],
		},
		"flame_graph": {
			"intro": "Flame graphs draw performance profiles in rows by depth with time spans from start to end, supporting wheel zoom, drag pan, click to select, and double-click to zoom into a span. Spans must be sorted by depth and start (use flame_sort first). Viewport and selection state persist per id. flame_span_rect queries the screen rect drawn for a span last frame, and flame_sort returns a new sorted array.",
			"code": "var spans = cui_call(\"flame_sort\", [[\n    {\"name\": \"render\", \"start\": 0.3, \"end\": 0.9, \"depth\": 1},\n    {\"name\": \"main\", \"start\": 0.0, \"end\": 1.0, \"depth\": 0},\n    {\"name\": \"layout\", \"start\": 0.32, \"end\": 0.65, \"depth\": 2}\n]])\nvar r = cui_call(\"flame_graph\", [\"fg1\", spans, {\"width\": 540, \"height\": 200}])\nvar rect = cui_call(\"flame_span_rect\", [r[\"flame_id\"], spans[0]])",
			"opts": [
				["args[0] (id)", "Unique flame graph id string"],
				["args[1] (spans)", "Span array: {name, start, end (seconds), depth (0 is top row), color_key? (uint32 hash key)}; sorting with flame_sort first is recommended"],
				["opts.width / height / row_height", "Width as cui_size, height (0 fits row count up to 360), and row height (default 20)"],
				["opts.min_range / clock_epoch / utc", "Minimum zoomed time span (default 1e-8 seconds), Unix clock epoch (ticks show local clock time when non-zero), and utc toggle"],
				["opts.colors", "Custom span color array (color_count taken from array length); defaults to the six theme colors when unset"],
				["opts.view / opts.selected", "Initial viewport {start, end, scroll} and initial selected index; state subsequently persists automatically under id+':flame_view' and '<id>:selected'"],
				["flame_sort(spans)", "Pure helper: sorts by depth and start (longer spans first at equal starts), returning a new Dictionary array without modifying the input array"],
				["flame_span_rect(flame, span)", "Returns a Rect2 dictionary {x,y,w,h} of the span position drawn in the latest frame (zero when off-screen); flame accepts the flame_id int or id string returned by flame_graph, or pass just one span dictionary to use last_id automatically"],
				["flame_graph return value", "Dictionary: {selection_changed, view_changed, hovered, zoomed, has_hover_time, hover_time, selected, flame_id, view: {start, end, scroll}}"],
			],
		},
		"curve_editor": {
			"intro": "Curve editors provide a fully interactive animation curve editing panel: double-click the plot to add a keyframe, drag keyframes or tangent handles to shape the curve, and edit value or mode in the bottom property bar after selecting a keyframe (smooth auto tangent, free handles, linear, step). Supports arrow-key nudging and Delete to remove. The keyframe array persists in the extension per id and survives across frames; the return value carries keys and count every frame.",
			"code": "var r = cui_call(\"curve_editor\", [\"ce1\", [\n    {\"x\": 0.0, \"y\": 0.1}, {\"x\": 0.3, \"y\": 0.8},\n    {\"x\": 0.7, \"y\": 0.25}, {\"x\": 1.0, \"y\": 0.9}\n], {\"width\": 540, \"height\": 200, \"x_label\": \"Time\", \"y_label\": \"Weight\"})\nvar y_mid = cui_call(\"curve_eval\", [r[\"keys\"], 0.5])",
			"opts": [
				["args[0] (id)", "Unique editor id; the keyframe model is stored in the extension ext_structs and freed automatically on stop/reset"],
				["args[1] (keys)", "Initial keyframe array: {x, y, in_dx?, in_dy?, out_dx?, out_dy?, mode? (\"smooth\"/\"free\"/\"linear\"/\"step\" or 0..3)}; loaded on first creation or when opts.sync=true"],
				["opts.x_min / x_max / y_min / y_max", "Curve display range; defaults to 0..1 when a pair is both 0"],
				["opts.width / height", "Width as cui_size (default fill) and plot height (default 220)"],
				["opts.x_format / y_format / x_label / y_label", "Label formats and readout names (defaults X and Y)"],
				["opts.selected / snap / show_playhead / playhead", "Initial selected keyframe index (persisted at '<id>:selected'); snap dragging to grid; draw playhead line at x=playhead"],
				["opts.capacity / opts.sync", "Maximum keyframe capacity (default max(64, initial keyframe count)); sync=true forces resetting the model from the passed array"],
				["curve_eval(keys, x) arguments and return", "Pure calculation: takes a keyframe array sorted ascending by x plus evaluation position x, returning the exact float curve value at that point (matching the curve drawn by the editor)"],
				["curve_editor return value", "Dictionary: {changed, added, removed, selected, hovered, hover_x, hover_y, count, keys: current latest keyframe array (mode field is an integer enum)}"],
			],
		},
		"gradient_editor": {
			"intro": "Gradient editors show a color stop gradient bar with a stop list and color picker below. Drag stops to adjust pos (0..1), double-click the bar or use the add button to add a stop, drag a stop off the bar to delete it, and edit colors with the built-in picker or hex input after selecting a stop. The stop model persists per id, and the return value carries the latest stop array every frame.",
			"code": "var r = cui_call(\"gradient_editor\", [\"ge1\", [\n    {\"pos\": 0.0, \"color\": \"#3b82f6\"},\n    {\"pos\": 0.5, \"color\": \"#a855f7\"},\n    {\"pos\": 1.0, \"color\": \"#f43f5e\"}\n], {\"width\": 540, \"height\": 30})\nvar c_mid = cui_call(\"gradient_eval\", [r[\"stops\"], 0.25])",
			"opts": [
				["args[0] (id)", "Unique editor id"],
				["args[1] (stops)", "Initial color stop array [{pos: 0..1, color: Color/\"#hex\"/token/[r,g,b,a]}]; loaded on first creation or when opts.sync=true"],
				["opts.width / height", "Width as cui_size (default fill) and color bar height (default 28)"],
				["opts.selected", "Initial selected stop index, persisted at '<id>:selected'"],
				["opts.capacity / opts.sync", "Maximum stop capacity (default 16) and whether to reset the model from the passed array"],
				["gradient_eval(stops, t) arguments and return", "Pure calculation: takes a color stop array (need not be sorted; interpolates sRGB channels including alpha) and t, returning a Godot Color; values outside the range clamp to endpoint colors"],
				["gradient_editor return value", "Dictionary: {changed, added, removed, selected, count, stops: [{pos, color: Color}]}"],
			],
		},
		"timeline_editor": {
			"intro": "Timeline editors are multi-track timelines for animation and video editing: a track list on the left (with group depth, collapse, mute, and lock buttons), keyframe curve tracks and clip tracks on the right, and a top ruler supporting click/drag playhead scrubbing, range selection, and view zoom/pan. Double-click a track to add a keyframe. Track data and playhead persist in the extension model per id.",
			"code": "var r = cui_call(\"timeline_editor\", [\"tle1\", [\n    {\"name\": \"Brightness Curve\", \"keys\": [{\"x\": 0.5, \"y\": 0.3}, {\"x\": 2.5, \"y\": 0.9}, {\"x\": 5.0, \"y\": 0.4}]},\n    {\"name\": \"Shot Clips\", \"clips\": [{\"start\": 0.2, \"end\": 2.4, \"name\": \"Opening\"}, {\"start\": 2.8, \"end\": 5.6, \"name\": \"Climax\"}]}\n], {\"start\": 0, \"end\": 6, \"fps\": 30, \"ruler\": \"seconds\", \"width\": 540, \"height\": 210, \"toggles\": true})",
			"opts": [
				["args[0] (id)", "Unique timeline id; track models persist in the extension ext_structs"],
				["args[1] (tracks)", "Track array: {name, icon?, depth?, collapsed?, muted?, locked?, color?(1..6), keys?: [{x,y,mode?...}], clips?: [{start, end, offset?, name?, selected?}]}; the model rebuilds when track count changes or sync=true"],
				["opts.start / end / fps / ruler", "Total timeline range (defaults to 0..10 seconds when all 0), frame rate (default 30), and ruler style \"frames\"/\"seconds\"/\"timecode\""],
				["opts.time / in / out", "Initial playhead position in seconds (persisted); when opts contains an \"in\" or \"out\" key, playback range markers are enabled and both values are persisted"],
				["opts.view", "Optional initial view {start, end, scroll}; subsequent zoom and scroll positions persist automatically"],
				["opts.width / height / row_height / track_width", "Overall width (default fill), height (default fits tracks up to 360), row height (default 26), and track list width (default 184)"],
				["opts.toggles / free_drag / sync", "Show track mute/lock buttons; disable frame snapping while dragging; force model rebuild"],
				["opts.key_capacity / clip_capacity", "Keyframe capacity per track (default 64) and clip slot capacity (default 32, at least the initial clip count)"],
				["Returns", "Dictionary containing changed, time_changed, scrubbing, play_toggled, selection_changed, view_changed, keys_moved, added_track, added_key, removed_keys, removed_clips, clip_track, clip, toggled, current_track, current_key, hovered_track, hovered_key, plus time, in, out, view, and tracks (latest keys and clips data)"],
			],
		},
		"time_histogram": {
			"intro": "Time histograms draw one or more series of time distributions as bars in equal-duration time buckets, supporting multi-series stacking and horizontal mouse drag to select a time range (highlighting selected buckets; click to clear selection). start and bucket_seconds are in seconds (usually Unix timestamps); labels show local time by default and can use utc=true.",
			"code": "var r = cui_call(\"time_histogram\", [\"th1\", 1735689600.0, 3600.0, 12, [\n    {\"name\": \"Successful Requests\", \"counts\": [4, 8, 12, 9, 15, 22, 18, 11, 7, 5, 3, 2], \"tone\": \"success\"},\n    {\"name\": \"Failed Requests\", \"counts\": [1, 0, 2, 1, 3, 4, 1, 0, 2, 1, 0, 0], \"tone\": \"danger\"}\n], {\"width\": 540, \"height\": 140})",
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (start)", "Start time of the first bucket (double seconds)"],
				["args[2] (bucket_seconds)", "Duration of each bucket in seconds (CUI treats values <=0 as 60)"],
				["args[3] (buckets)", "Number of buckets (integer)"],
				["args[4] (series)", "Series array [{name, counts: numeric array of length >=buckets, tone?: \"success\"/\"danger\" or integer}] (combines series and series_count into this array)"],
				["args[5] (opts)", "Options dictionary: see fields below"],
				["opts.width / height / utc", "Width as cui_size, height in points (default 140), and whether to label times in UTC"],
				["opts.sel_start / opts.sel_end", "Initial selection start/end (default 0 means no selection); state persists in the extension model"],
				["Returns", "Dictionary: {selection_changed (whether selection changed this frame), hovered (hovered bucket index or -1), sel_start, sel_end (current selection range)}"],
			],
		},
		"uptime": {
			"intro": "Uptime draws a row of daily history for each service: the top shows the service name, current status text (Operational/Degraded/Outage/No data), and average availability, and the bottom shows daily status bars (all green, partial yellow, outage red, or no-data gray). Negative values in days indicate no data for that day. Suitable for status pages and monitoring dashboards.",
			"code": "var r = cui_call(\"uptime\", [\"up1\", [\n    {\"name\": \"API Gateway\", \"days\": [1.0, 1.0, 0.98, 1.0, 0.62, 1.0, 1.0, 1.0, 1.0, 0.95, 1.0, 1.0, 1.0, -1]},\n    {\"name\": \"Object Storage\", \"days\": [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]}\n], {\"width\": 540, \"last_day\": \"2025-12-31\"})",
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (services)", "Service array [{name, days: 0..1 float array (negative values mean no data, oldest first)}]"],
				["opts.width", "Overall width as cui_size (fills the parent container by default)"],
				["opts.last_day", "Date corresponding to the last value (Dictionary/array/string), used for tooltip dates; computed from dates when unset"],
				["Returns", "Dictionary: {service (index of the service under the pointer, or -1 if none), day (hovered day index, or -1 if none)}"],
			],
		},
		"coverage": {
			"intro": "Coverage displays line, branch, and function coverage per source file in a sortable tree table, summarizing overall line coverage at the top and coloring numbers red/yellow/green by low/high percentage thresholds. Supports clicking column headers to sort, clicking folders to expand/collapse, and double-clicking or pressing Enter to open a file.",
			"code": "var r = cui_call(\"coverage\", [\"cov1\", [\n    {\"path\": \"src/core\", \"lines\": 500, \"lines_hit\": 470, \"branches\": 120, \"branches_hit\": 100, \"functions\": 40, \"functions_hit\": 38},\n    {\"path\": \"src/net/http.cpp\", \"lines\": 320, \"lines_hit\": 190, \"branches\": 80, \"branches_hit\": 40, \"functions\": 25, \"functions_hit\": 18}\n], {\"width\": 540, \"height\": 220})",
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (files)", "File array: {path (tree built automatically from \"/\" path separators), lines, lines_hit, branches?, branches_hit?, functions?, functions_hit?}; branches of 0 means branches were not measured"],
				["opts.width / height", "Width as cui_size and height in points (0 fits row count; negative values fill available space)"],
				["opts.low / high", "Red/yellow/green threshold percentages for line coverage (default 50 and 80)"],
				["opts.plain", "When true, removes the background box, border, and rounded corners"],
				["Returns", "Dictionary: {activated (index of file opened this frame, or -1 if none), lines (overall line coverage percentage 0..100)}"],
			],
		},
		"waterfall": {
			"intro": "Waterfall charts mimic the browser DevTools Network panel: request paths, methods, and status codes on the left, and a timeline on the right drawing six colored stacked phases per request (queued, DNS, connect, TLS, wait, download). Supports clicking a request to select, double-clicking or Enter to activate, and drawing milestone vertical lines for dom_loaded and loaded.",
			"code": "var r = cui_call(\"waterfall\", [\"wf_net1\", [\n    {\"name\": \"/index.html\", \"method\": \"GET\", \"status\": 200, \"type\": \"fetch\", \"size\": 12400, \"start\": 0.0, \"timing\": [0.02, 0.01, 0.03, 0.02, 0.05, 0.06]},\n    {\"name\": \"/app.js\", \"method\": \"GET\", \"status\": 200, \"type\": \"script\", \"size\": 84000, \"start\": 0.12, \"timing\": [0.01, 0, 0, 0, 0.04, 0.12]}\n], {\"width\": 540, \"height\": 200, \"dom_loaded\": 0.45, \"loaded\": 0.8})",
			"opts": [
				["args[0] (id)", "Unique component id"],
				["args[1] (requests)", "Request array: {name (path or URL), method?, status (0 means in progress or failed), type? (\"fetch\"/\"script\"/\"image\", etc.), size? (bytes), start? (start seconds), timing?: [queued, DNS, connect, TLS, wait, download] in seconds}"],
				["opts.width / height", "Width as cui_size and height in points (default 320; negative values fill)"],
				["opts.selected", "Initial selected request index (default -1); selection persists at '<id>:selected'"],
				["opts.dom_loaded / opts.loaded", "DOMContentLoaded and load milestone times in seconds (0 omits the corresponding vertical line)"],
				["Returns", "Dictionary: {clicked, activated, hovered, selected (current selected request index)}; unmatched indices are -1"],
			],
		},
		"waveform": {
			"intro": "Waveforms draw peak arrays as vertical sound bars. When progress is provided, the played portion is highlighted in the accent color and a playhead line and hover preview position appear, with click/drag seeking and left/right arrow fast-forward and rewind. The wrapper persists progress in a float_state keyed by id, and the return value carries the latest playback progress.",
			"code": "var peaks = []\nfor i in 96:\n    peaks.append(0.25 + 0.7 * abs(sin(i * 0.37)) * abs(cos(i * 0.11)))\nvar r = cui_call(\"waveform\", [\"wave1\", peaks, {\"width\": 540, \"height\": 72, \"bar\": 4, \"gap\": 2, \"color\": \"#6366f1\"}])\n# r[\"progress\"] is the current 0..1 playback progress",
			"opts": [
				["args[0] (id)", "Unique waveform id; progress persists under float_state key '<id>:progress' (also readable via view.get_ui_state(\"<id>:progress\"))"],
				["args[1] (peaks)", "Peak amplitude array (0..1; dozens to hundreds of samples recommended)"],
				["opts.progress", "Initial playback progress 0..1 (only applies when state for this id is first created; default 0.0)"],
				["opts.width / height", "Width as cui_size (fills by default) and height in points (default 40)"],
				["opts.bar / gap / color", "Width of each vertical bar (default 3), gap (default 2), and played portion color (default accent)"],
				["Returns", "Dictionary: {changed: whether progress changed via dragging or keyboard this frame, progress: latest playback progress 0..1}"],
			],
		},
	}

func preview(page_id: String, view) -> void:
	match page_id:
		"line_chart":
			view.cui_call("line_chart", ["demo_charts_lc_main", [
				{"name": "Revenue", "values": [12, 18, 15, 26, 31, 28, 39, 46], "color": "#6366f1"},
				{"name": "Cost", "values": [8, 11, 10, 14, 15, 18, 17, 22], "color": "#14b8a6"}
			], {
				"width": 540, "height": 210, "area": true, "smooth": true, "format": "%.0f",
				"labels": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug"],
				"annotations": [{"kind": "point", "x": 7, "y": 46, "label": "New High 46", "detail": "August Revenue", "accent": true}]
			}])
		"bar_chart":
			view.cui_call("bar_chart", ["demo_charts_bc_main", [
				{"name": "2024", "values": [42, 55, 49, 68]},
				{"name": "2025", "values": [51, 63, 58, 82]}
			], {"width": 540, "height": 210, "labels": ["Q1", "Q2", "Q3", "Q4"], "format": "%.0f units", "stacked": false}])
			var stack_on = view.checkbox("demo_charts_bc_stack", "Stack Bars", false)
			view.cui_call("bar_chart", ["demo_charts_bc_stack_demo", [
				{"name": "Product A", "values": [30, 40, 35]},
				{"name": "Product B", "values": [20, 25, 30]}
			], {"width": 540, "height": 150, "labels": ["May", "Jun", "Jul"], "stacked": stack_on}])
		"donut_chart":
			var r = view.cui_call("donut_chart", ["demo_charts_donut", [45, 27, 18, 10], ["R&D", "Marketing", "Ops", "Admin"], {"width": 520, "height": 185, "format": "%.0f%%"}])
			view.secondary("Return: " + str(r) + " (hover a segment to see highlight and center percentage)")
		"sparkline":
			view.label("Weekly Activity Trend (with inline sparklines)")
			view.cui_call("sparkline", [[12, 18, 15, 22, 28, 25, 34, 31, 40], 180, 38, "#22c55e"])
			view.cui_call("sparkline", [[40, 36, 38, 30, 26, 28, 21, 19, 16], 180, 38, "#ef4444"])
			view.row_begin({"gap": 24, "width": 540, "align": "center"})
			view.label("Order Conversion")
			view.cui_call("sparkline", [[5, 8, 7, 12, 11, 15, 19], "fill", 32, "accent"])
			view.row_end()
		"radar_chart":
			var hit = view.cui_call("radar_chart", ["demo_charts_radar", [
				{"name": "Previous Gen", "values": [68, 74, 62, 80, 55, 70]},
				{"name": "Current Gen", "values": [88, 92, 85, 78, 76, 90]}
			], ["Performance", "Efficiency", "Graphics", "AI Compute", "Network", "Reliability"], {"size": 220, "max": 100, "format": "%.0f"}])
			view.secondary("Click an axis to see return value: axis index = " + str(hit))
		"scatter_chart":
			var clicked = view.cui_call("scatter_chart", ["demo_charts_scatter", [
				{"name": "Group A", "points": [[12, 30], [22, 45], [35, 38], [48, 62], [60, 58]], "sizes": [10, 16, 12, 26, 20], "color": "#6366f1"},
				{"name": "Group B", "points": [[18, 52], [28, 36], [42, 55], [55, 42], [70, 68]], "sizes": [14, 12, 22, 18, 30], "color": "#f59e0b"}
			], {"width": 540, "height": 250, "x_label": "Sample Size", "y_label": "Score", "x_format": "%.0f", "y_format": "%.0f"}])
			view.secondary("Click a scatter point to return its flat index in the combined point sequence: " + str(clicked))
		"candlestick":
			var candles = [
				{"open": 100, "high": 108, "low": 97, "close": 105, "volume": 3200},
				{"open": 105, "high": 112, "low": 102, "close": 110, "volume": 4100},
				{"open": 110, "high": 115, "low": 104, "close": 106, "volume": 3600},
				{"open": 106, "high": 118, "low": 105, "close": 116, "volume": 5200},
				{"open": 116, "high": 121, "low": 111, "close": 113, "volume": 3900},
				{"open": 113, "high": 124, "low": 112, "close": 122, "volume": 6100},
				{"open": 122, "high": 128, "low": 119, "close": 125, "volume": 4800}
			]
			var cur = view.cui_call("candlestick", ["demo_charts_candle", candles, {
				"width": 540, "height": 250,
				"labels": ["12-23", "12-24", "12-25", "12-26", "12-27", "12-30", "12-31"],
				"overlays": [{"name": "MA3", "values": [100, 102.5, 105, 110, 111.6, 117, 120]}],
				"format": "%.2f"
			}])
			view.secondary("Candle index under the crosshair (wheel to zoom, drag to pan): " + str(cur))
		"dot_chart":
			var res = view.cui_call("dot_chart", ["demo_charts_dot", [
				{"name": "Load A", "values": [1, 3, 6, 8, 12, 9, 5, 2, 4, 7, 11, 14, 10, 6, 3], "accent": true},
				{"name": "Load B", "values": [1, 2, 3, 4, 5, 4, 3, 2, 3, 4, 5, 6, 5, 3, 2]}
			], null, {"width": 540, "height": 200, "unit": "MS", "pitch": 8, "format": "%.0f"}])
			view.secondary("Hovered sample: hovered=" + str(res.get("hovered")) + " value=" + str(res.get("value")) + " clicked=" + str(res.get("clicked")))
		"gauge":
			var v = view.slider("demo_charts_gauge_slider", "Drag to adjust gauge value", 0.0, 1.0, 0.62)
			view.row_begin({"gap": 28, "width": 560, "align": "center"})
			view.cui_call("gauge", ["CPU Load###demo_charts_g1", v, 130])
			view.cui_call("gauge", ["Memory Usage###demo_charts_g2", min(v + 0.2, 1.0), 130])
			view.cui_call("gauge", ["Disk IO###demo_charts_g3", max(v - 0.3, 0.0), 130])
			view.row_end()
			view.secondary("Current value: " + ("%.2f" % v) + " (>0.75 turns yellow, >0.9 turns red)")
		"radial_gauge":
			var val = view.slider("demo_charts_rg_slider", "Adjust gauge reading", 0.0, 100.0, 68.0)
			view.cui_call("radial_gauge", ["demo_charts_rg_arc", val, 0, 100, {
				"label": "Core Temperature", "unit": "°C", "size": 200, "style": "arc",
				"bands": [{"to": 55, "tone": "success"}, {"to": 80, "tone": "warning"}, {"to": 100, "tone": "danger"}],
				"show_target": true, "target": 85, "detail": "Threshold 85°C"
			}])
			view.row_begin({"gap": 24, "width": 560, "align": "center"})
			view.cui_call("radial_gauge", ["demo_charts_rg_seg", val, 0, 100, {"style": "segments", "size": 140, "label": "Segments"}])
			view.cui_call("radial_gauge", ["demo_charts_rg_ring", val / 100.0, 0, 1, {"style": "ring", "size": 140, "label": "Ring"}])
			view.row_end()
		"activity_rings":
			var hit = view.cui_call("activity_rings", ["demo_charts_rings", [
				{"label": "Move", "value": 0.88, "color": "#ef4444"},
				{"label": "Exercise", "value": 0.72, "color": "#22c55e"},
				{"label": "Stand", "value": 0.50, "color": "#06b6d4"}
			], {"size": 175, "thickness": 16, "center": "70%", "caption": "Overall Completion", "legend": true}])
			view.secondary("Click a ring or legend row to return its index: " + str(hit))
		"heatmap":
			var vals = []
			for r in 4:
				for c in 8:
					vals.append(float((r * 7 + c * 3) % 13))
			var cell = view.cui_call("heatmap", ["demo_charts_heatmap", vals, 4, 8, {
				"row_labels": ["Mon", "Tue", "Wed", "Thu"],
				"col_labels": ["00", "03", "06", "09", "12", "15", "18", "21"],
				"cell": 36, "color": "#6366f1", "format": "%.0f events"
			}])
			view.secondary("Click a cell to return its index (row*cols+col): " + str(cell))
		"calendar_heatmap":
			var days = []
			for i in 196:
				days.append(float((i * 17 + (i / 7) * 3) % 9))
			var hit = view.cui_call("calendar_heatmap", ["demo_charts_calhm", [2025, 1, 1], days, {"cell": 12, "color": "#16a34a", "unit": "commits"}])
			view.secondary("Activity across 196 days over 28 weeks; click a day to return its index: " + str(hit))
		"waffle":
			var hit = view.cui_call("waffle", ["demo_charts_waffle", [
				{"label": "Tested", "value": 64, "color": "#6366f1"},
				{"label": "In Development", "value": 24, "color": "#14b8a6"},
				{"label": "Backlog", "value": 12, "color": "#f59e0b"}
			], {"columns": 10, "rows": 10, "cell": 20, "format": "%.0f%%"}])
			view.secondary("Click a square or legend row to return the category index: " + str(hit))
		"funnel":
			var hit = view.cui_call("funnel", ["demo_charts_funnel", [
				{"label": "Ad Impressions", "value": 50000},
				{"label": "Landing Page Views", "value": 18500},
				{"label": "Trial Signups", "value": 6200},
				{"label": "Paid Conversions", "value": 1580}
			], {"width": 540, "format": "%.0f"}])
			view.secondary("Click a funnel level to return its stage index: " + str(hit))
		"sankey":
			var hit = view.cui_call("sankey", ["demo_charts_sankey",
				["Organic Search", "Social", "Direct", "Free Tier", "Paid Tier", "Churn"],
				[
					{"from": 0, "to": 3, "value": 520}, {"from": 0, "to": 5, "value": 180},
					{"from": 1, "to": 3, "value": 260}, {"from": 2, "to": 4, "value": 340},
					{"from": 2, "to": 5, "value": 90}, {"from": 3, "to": 4, "value": 380}
				], {"width": 540, "height": 250, "format": "%.0f"}])
			view.secondary("Click a node or flow band: " + str(hit) + " (>=6 indicates a flow band; links index = return value - 6)")
		"bar_list":
			var hit = view.cui_call("bar_list", ["demo_charts_barlist", [
				{"label": "/products", "value": 8432},
				{"label": "/docs/quickstart", "value": 6210},
				{"label": "/pricing", "value": 5120},
				{"label": "/blog/release", "value": 3480}
			], {"width": 540, "format": "%.0f visits", "max_rows": 5}])
			view.secondary("Click a row to return its original array index (not sorted position): " + str(hit))
		"split_bar":
			var hit = view.cui_call("split_bar", ["demo_charts_splitbar", [
				{"label": "Code", "value": 52, "color": "#6366f1"},
				{"label": "Art Assets", "value": 31, "color": "#14b8a6"},
				{"label": "Audio", "value": 17, "color": "#f59e0b"}
			], {"width": 540, "height": 16}])
			view.secondary("Click a segment or legend row to return its index: " + str(hit))
		"pattern_meter":
			var shown = view.cui_call("pattern_meter", ["demo_charts_pm", [
				{"name": "System", "value": 32, "color": "#6366f1", "density": 1.0},
				{"name": "Apps", "value": 48, "color": "#14b8a6", "density": 0.62},
				{"name": "Media", "value": 24, "color": "#f59e0b", "density": 0.34}
			], {"label": "Storage Used", "unit": "GB", "total": 160, "width": 540}])
			view.cui_call("pattern_meter", ["demo_charts_pm_gray", [
				{"name": "User Space", "value": 55}, {"name": "Kernel", "value": 25}, {"name": "Idle", "value": 20}
			], {"label": "Grayscale Mode (dot density only)", "total": 100, "grayscale": true, "width": 540}])
			view.secondary("Currently highlighted part index (hover to inspect part details): " + str(shown))
		"flame_graph":
			var raw_spans = [
				{"name": "idle_wait", "start": 0.62, "end": 1.0, "depth": 1},
				{"name": "main_loop", "start": 0.0, "end": 1.0, "depth": 0},
				{"name": "render_scene", "start": 0.28, "end": 0.60, "depth": 1},
				{"name": "simulate_physics", "start": 0.04, "end": 0.26, "depth": 1},
				{"name": "broadphase", "start": 0.04, "end": 0.12, "depth": 2},
				{"name": "narrowphase", "start": 0.12, "end": 0.25, "depth": 2},
				{"name": "draw_meshes", "start": 0.30, "end": 0.54, "depth": 2}
			]
			var sorted_spans = view.cui_call("flame_sort", [raw_spans])
			var fr = view.cui_call("flame_graph", ["demo_charts_flame", sorted_spans, {"width": 540, "height": 210}])
			var first_rect = view.cui_call("flame_span_rect", [fr.get("flame_id", 0), sorted_spans[0]])
			view.secondary("Selected span: %s, hover: %s, double-click to zoom in / wheel to zoom; main_loop rect: %s" % [str(fr.get("selected")), str(fr.get("hovered")), str(first_rect)])
		"curve_editor":
			var ce = view.cui_call("curve_editor", ["demo_charts_curve", [
				{"x": 0.0, "y": 0.15}, {"x": 0.28, "y": 0.85}, {"x": 0.68, "y": 0.30}, {"x": 1.0, "y": 0.95}
			], {"width": 540, "height": 195, "x_min": 0, "x_max": 1, "y_min": 0, "y_max": 1, "x_label": "Time", "y_label": "Weight", "playhead": 0.5, "show_playhead": true}])
			var keys_now = ce.get("keys", [])
			var mid_y = 0.0
			if keys_now.size() > 0:
				mid_y = view.cui_call("curve_eval", [keys_now, 0.5])
			view.secondary("Keys=%d selected=%d changed=%s; curve_eval(0.5)=%.3f (double-click to add key, Delete to remove)" % [int(ce.get("count", 0)), int(ce.get("selected", -1)), str(ce.get("changed")), float(mid_y)])
		"gradient_editor":
			var ge = view.cui_call("gradient_editor", ["demo_charts_gradient", [
				{"pos": 0.0, "color": "#2563eb"}, {"pos": 0.48, "color": "#9333ea"}, {"pos": 1.0, "color": "#f43f5e"}
			], {"width": 540, "height": 30}])
			var stops_now = ge.get("stops", [])
			var col_mid = view.cui_call("gradient_eval", [stops_now, 0.5]) if stops_now.size() > 0 else Color.BLACK
			var col_hex = col_mid.to_html(false) if col_mid is Color else str(col_mid)
			view.secondary("Stops=%d selected=%d changed=%s; gradient_eval(0.5) = #%s" % [int(ge.get("count", 0)), int(ge.get("selected", 0)), str(ge.get("changed")), str(col_hex)])
		"timeline_editor":
			var tle = view.cui_call("timeline_editor", ["demo_charts_tle", [
				{"name": "Opacity Curve", "color": 1, "keys": [{"x": 0.4, "y": 0.2}, {"x": 2.2, "y": 0.95}, {"x": 4.6, "y": 0.45}]},
				{"name": "Scale Curve", "color": 3, "keys": [{"x": 0.0, "y": 0.5}, {"x": 3.0, "y": 1.0}]},
				{"name": "Shot Clips", "color": 5, "clips": [{"start": 0.2, "end": 2.6, "name": "Wide Shot"}, {"start": 2.9, "end": 5.8, "name": "Close-Up"}]}
			], {"start": 0.0, "end": 6.0, "fps": 30, "ruler": "timecode", "width": 540, "height": 215, "toggles": true, "in": 0.5, "out": 5.0}])
			view.secondary("Playhead time=%.2fs (range %.2f..%.2f), changed=%s, play_toggled=%s" % [float(tle.get("time", 0)), float(tle.get("in", 0)), float(tle.get("out", 0)), str(tle.get("changed")), str(tle.get("play_toggled"))])
		"time_histogram":
			var r = view.cui_call("time_histogram", ["demo_charts_thist", 1735689600.0, 3600.0, 12, [
				{"name": "200 OK", "counts": [4, 8, 14, 19, 26, 34, 31, 22, 18, 11, 7, 5], "tone": "success"},
				{"name": "5xx Errors", "counts": [1, 0, 1, 2, 5, 9, 4, 1, 0, 2, 1, 0], "tone": "danger"}
			], {"width": 540, "height": 150, "utc": true}])
			view.secondary("Drag horizontally over the bars to select a time range: sel=[%.0f, %.0f], changed=%s" % [float(r.get("sel_start", 0)), float(r.get("sel_end", 0)), str(r.get("selection_changed"))])
		"uptime":
			var d1 = []
			var d2 = []
			for i in 45:
				d1.append(0.58 if i == 9 else (0.93 if i == 27 else 1.0))
				d2.append(0.0 if i == 14 or i == 15 else (0.98 if i == 30 else 1.0))
			d2[44] = -1.0
			var up = view.cui_call("uptime", ["demo_charts_uptime", [
				{"name": "Edge CDN", "days": d1},
				{"name": "Orders DB Primary", "days": d2}
			], {"width": 540, "last_day": "2025-12-31"}])
			view.secondary("Hover a day for date and availability details: service=%s day=%s" % [str(up.get("service")), str(up.get("day"))])
		"coverage":
			var cov = view.cui_call("coverage", ["demo_charts_cov", [
				{"path": "src/core/layout.c", "lines": 1240, "lines_hit": 1182, "branches": 410, "branches_hit": 388, "functions": 96, "functions_hit": 94},
				{"path": "src/core/parse.c", "lines": 860, "lines_hit": 690, "branches": 290, "branches_hit": 210, "functions": 64, "functions_hit": 55},
				{"path": "src/net/http_client.cpp", "lines": 540, "lines_hit": 220, "branches": 180, "branches_hit": 62, "functions": 42, "functions_hit": 20},
				{"path": "src/render/gl_backend.cpp", "lines": 980, "lines_hit": 470, "branches": 330, "branches_hit": 170, "functions": 70, "functions_hit": 38}
			], {"width": 540, "height": 200, "low": 50, "high": 80}])
			view.secondary("Overall line coverage: %.1f%% (click column headers to sort; activated=%s)" % [float(cov.get("lines", 0)), str(cov.get("activated"))])
		"waterfall":
			var wf = view.cui_call("waterfall", ["demo_charts_waterfall", [
				{"name": "/index.html", "method": "GET", "status": 200, "type": "fetch", "size": 18200, "start": 0.0, "timing": [0.02, 0.015, 0.04, 0.025, 0.06, 0.05]},
				{"name": "/assets/app.js", "method": "GET", "status": 200, "type": "script", "size": 245000, "start": 0.13, "timing": [0.01, 0.0, 0.0, 0.0, 0.05, 0.14]},
				{"name": "/assets/theme.css", "method": "GET", "status": 200, "type": "stylesheet", "size": 38400, "start": 0.14, "timing": [0.01, 0.0, 0.0, 0.0, 0.04, 0.06]},
				{"name": "/api/v1/profile", "method": "GET", "status": 200, "type": "fetch", "size": 4200, "start": 0.24, "timing": [0.005, 0.0, 0.0, 0.0, 0.12, 0.02]},
				{"name": "/analytics/batch", "method": "POST", "status": 0, "type": "fetch", "size": 0, "start": 0.52, "timing": [0.005, 0.0, 0.0, 0.0, 0.35, 0.0]}
			], {"width": 540, "height": 210, "dom_loaded": 0.36, "loaded": 0.62}])
			view.secondary("Click or double-click a request row for details: selected=%s activated=%s" % [str(wf.get("selected")), str(wf.get("activated"))])
		"waveform":
			var peaks = []
			for i in 110:
				peaks.append(0.18 + 0.8 * abs(sin(i * 0.31)) * (0.5 + 0.5 * abs(cos(i * 0.07))))
			var wf = view.cui_call("waveform", ["demo_charts_wave", peaks, {"width": 540, "height": 72, "bar": 4, "gap": 2, "color": "#6366f1"}])
			view.secondary("Click or drag on the waveform to seek: progress=%.3f changed=%s" % [float(wf.get("progress", 0)), str(wf.get("changed"))])
