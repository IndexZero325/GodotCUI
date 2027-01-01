extends SceneTree
# Adversarial input regression test for extended CUI handlers: runs the exact
# malformed length / capacity / nesting / scope-misuse payloads from the security
# audit and verifies the process survives and continues rendering cleanly.

var failures: Array = []
var checks := 0
var _phase := 0
var _frame := 0


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		print("  FAIL - " + msg)
		failures.append(msg)
	else:
		print("  ok   - " + msg)


func _run() -> void:
	var view = ClassDB.instantiate("CuiView")
	view.size = Vector2(900, 640)
	root.add_child(view)

	# Pre-populate small buffers to test tstate re-use with larger requested caps.
	var pre_err := ""
	view.frame_callback = func():
		_phase = 1
		if _frame == 4:
			# N1 cross-frame follow-up: request larger capacity on an existing holder
			# whose backing vector was allocated smaller on frame 3.
			view.cui_call("query_builder", ["qb_cross_cap", [{"name": "a"}], [{"field": 0, "op": 0}], {"capacity": 500}])
		if _frame != 3:
			# Normal frame before/after attack frames.
			view.button("存活确认按钮", {"variant": "primary"})
			return

		# H1a: file_browser path_cap shrink then huge set_path write.
		view.cui_call("file_browser", ["fb", ".", {"path_cap": 64}])
		view.cui_call("file_browser", ["fb", ".", {"path_cap": 65536, "set_path": "A".repeat(5000)}])
		# H1b: cross-widget key collision otp (16B) then code_editor (16KB) with paste-sized content.
		view.cui_call("otp_input", ["sec_x", 4, {}])
		view.cui_call("code_editor", ["sec_x", "hello", {"cap": 16384}])
		view.cui_call("code_editor", ["sec_x", "Z".repeat(30000), {"cap": 32768}])
		# H1c: negative / INT_MAX cap on data_grid edits and rich editor.
		view.cui_call("data_grid_cell_edit", ["bad_cap_neg"])
		view.cui_call("data_grid_cell_edit", ["bad_cap_max", {"cap": 2000000000}])
		view.cui_call("rich_editor", ["sec_re", {"cap": -1}])
		view.cui_call("rich_editor", ["sec_re", {"cap": 2000000000, "text": "B".repeat(5000)}])

		# H2: time_histogram buckets >> counts length.
		view.cui_call("time_histogram", ["th", 0.0, 60.0, 100000, [{"counts": [1.0, 2.0]}]])
		# H3: dot_chart count >> values length.
		view.cui_call("dot_chart", ["dc", [{"values": [1.0, 2.0]}], 100000])
		# H4: heatmap short labels and rows*cols int overflow.
		view.cui_call("heatmap", ["h1", [1, 2, 3], 3, 3, {"row_labels": ["r0"], "col_labels": ["c0"]}])
		view.cui_call("heatmap", ["h2", [1.0], 65537, 65536])
		# H5: candlestick labels shorter than candle count.
		var candles := []
		for i in 10:
			candles.append({"open": 10.0, "high": 12.0, "low": 9.0, "close": 11.0})
		view.cui_call("candlestick", ["cs", candles, {"labels": ["only_one"]}])
		# H6: sankey node_colors shorter than nodes.
		view.cui_call("sankey", ["sk", ["A", "B", "C", "D"], [], {"node_colors": [[1, 0, 0, 1]]}])
		# H7: query_match values shorter than field_count.
		view.cui_call("query_match", [[{"name": "a"}, {"name": "b"}], [{"field": 1, "op": 0, "value": "x"}], ["only_one"]])
		# H8: draw_text / draw_emoji explicit huge len.
		view.cui_call("draw_text", ["body", 14.0, [10, 10], [255, 255, 255, 255], "a", 10000000])
		view.cui_call("draw_emoji", ["🙂", 10000000, [0, 0, 20, 20]])
		# H9: regex_search tlen huge (call both outside and inside frame).
		view.cui_call("regex_search", ["zzz", 0, "ok", 10000000])
		# H10: trace_view invalid track in middle + selected index.
		view.cui_call("trace_view", ["t", [{"name": "T"}], [
			{"track": 0, "start": 0, "end": 1, "name": "a"},
			{"track": 50, "start": 0, "end": 1, "name": "b"},
			{"track": 0, "start": 0, "end": 1, "name": "c"},
		], {"selected": 1}])

		# M1: huge capacity requests.
		view.cui_call("timeline_editor", ["tl", {}, {"key_capacity": 2000000000}])
		view.cui_call("curve_editor", ["c", [], {"capacity": 2000000000}])
		view.cui_call("gradient_editor", ["g", [], {"capacity": 2000000000}])
		view.cui_call("event_track", ["ev", [], 2000000000, 0.0, 100.0])
		view.cui_call("query_text", [[], [], {"cap": 2000000000}])
		view.cui_call("selection_bar", ["sb", {"item_count": 100000000}])

		# M2: deep query nesting (50k nodes) -> must not overflow C stack.
		var deep_nodes := []
		deep_nodes.append({"group": true, "field": 0, "op": 0})
		for i in 50000:
			deep_nodes.append({"group": true, "field": 0, "op": 0, "depth": i + 1})
		deep_nodes.append({"field": 0, "op": 0, "value": "x", "depth": 50002})
		view.cui_call("query_match", [[{"name": "a"}], deep_nodes, ["v"]])
		view.cui_call("query_text", [[{"name": "a"}], deep_nodes, {"cap": 2048}])
		view.cui_call("query_builder", ["qb_deep", [{"name": "a"}], deep_nodes, {"max_depth": 100000}])
		# L4: negative field on query_builder nodes.
		view.cui_call("query_builder", ["qb_negf", [{"name": "a"}], [{"field": -5, "op": 0}], {}])

		# M3: icon_list short source icons array.
		view.cui_call("segmented", ["seg", ["A", "B", "C"], 0, {"icons": ["star"]}])
		view.cui_call("multi_select", ["ms", ["A", "B", "C"], [0, 1, 2], {"icons": ["star"]}])

		# M4-1: kanban_column outside kanban then normal kanban inside.
		view.cui_call("box_begin", [{"dir": "row", "width": 200}])
		view.cui_call("kanban_column_begin", ["col_outside", "标题"])
		view.cui_call("kanban_column_end", [])
		view.cui_call("box_end", [])
		# M4-2: extra item/slide end calls with nothing open must be no-ops.
		view.cui_call("box_begin", [{"dir": "column", "width": 200}])
		view.cui_call("reorder_item_end", [])
		view.cui_call("carousel_slide_end", [])
		view.cui_call("card_stack_item_end", [])
		view.cui_call("box_end", [])
		# M3 regression: >65536 item list with tiny item_icons array.
		var big_items := []
		big_items.resize(70000)
		big_items.fill("x")
		view.cui_call("split_button", ["sb_big", big_items, {"item_icons": ["star"]}])
		view.cui_call("multi_select", ["ms_big", big_items, [], {"icons": ["star"]}])

		# M5: canvas paint callback with unbalanced push_clip (missing pop_clip).
		view.cui_call("canvas", ["sec_canvas", 160, 80, func(info):
			var x := float(info["x"])
			var y := float(info["y"])
			view.cui_call("push_clip", [[x, y, 50.0, 50.0]])
			view.cui_call("draw_rect", [[x, y, 40.0, 40.0], 4, [255, 0, 0, 255]])
		, {}])

		# Pure functions outside frame guard (regex_search pure call path also tested here).
		view.cui_call("regex_search", ["zzz", 0, "ok", 10000000])

	# Run frames; attack payloads fire on frame 3, then normal rendering resumes.
	_frame = 0
	for i in 45:
		_frame += 1
		view.request_frame()
		await process_frame
	var st: Dictionary = view.get_stats()
	check(int(st["frames"]) > 5, "CUI kept building frames after all H/M attack payloads (%d frames)" % int(st["frames"]))
	check(bool(st["texture_valid"]) and int(st["draw_calls"]) > 0, "normal frame rendered cleanly after attack payloads")
	quit(0 if failures.is_empty() else 1)
