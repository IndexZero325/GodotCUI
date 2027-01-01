extends SceneTree
# Loads the documentation-style demo, verifies page catalog completeness, clicks
# left navigation buttons with real mouse events (scrolling the nav rail when a
# target is off-screen), clicks the live primary preview button, toggles the theme
# via the real header theme button, and optionally saves a screenshot.
# Usage:
#   godot --path . -s res://tests/demo_smoke.gd -- --shot=C:/tmp/doc_demo_overview.png

const EXPECTED_COMPONENTS := [
	"column", "row", "box", "scroll", "spacer", "gap", "separator",
	"text", "heading", "label", "secondary", "muted", "code", "link",
	"button", "icon_button", "badge", "progress",
	"checkbox", "toggle", "slider", "select", "input", "textarea", "search",
	"image", "image_viewer", "signature_pad",
	"calendar", "date_picker", "emoji", "emoji_picker", "terminal",
	"dropzone", "file_dialog", "title_bar", "accessibility",
]

var failures: Array = []
var checks := 0
var view_inst: Control = null


func _initialize() -> void:
	_run.call_deferred()


func expect(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("  ok   - " + msg)
	else:
		print("  FAIL - " + msg)
		failures.append(msg)


func wait_frames(n: int = 5) -> void:
	for i in n:
		await process_frame


func _to_root_local(logical_pos: Vector2) -> Vector2:
	return view_inst.get_global_transform_with_canvas() * logical_pos


func click_at(pos: Vector2) -> void:
	# pos is in the 1100x760 CUI logical layout. Viewport.push_input(ev, true) with
	# in_local_coords=true expects root local logical coordinates (skips final_transform).
	var root_local_pos: Vector2 = _to_root_local(pos)
	var mv := InputEventMouseMotion.new()
	mv.position = root_local_pos
	mv.global_position = root_local_pos
	root.push_input(mv, true)
	for pressed in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = pressed
		b.position = root_local_pos
		b.global_position = root_local_pos
		root.push_input(b, true)


func wheel_sidebar(dy: float) -> void:
	var root_local_pos: Vector2 = _to_root_local(Vector2(105, 420))
	var mv := InputEventMouseMotion.new()
	mv.position = root_local_pos
	mv.global_position = root_local_pos
	root.push_input(mv, true)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_WHEEL_DOWN if dy < 0.0 else MOUSE_BUTTON_WHEEL_UP
	ev.pressed = true
	ev.factor = absf(dy)
	ev.position = root_local_pos
	ev.global_position = root_local_pos
	root.push_input(ev, true)


func click_nav_page(inst, pid: String) -> bool:
	var all_ids: PackedStringArray = inst.get_page_ids()
	var target_idx := all_ids.find(pid)
	for attempt in 30:
		if inst.nav_rects.has(pid):
			var r: Rect2 = inst.nav_rects[pid]
			if r.size.x > 10.0 and r.size.y > 8.0 and r.get_center().y > 152.0 and r.get_center().y < 716.0:
				click_at(r.get_center())
				await wait_frames(6)
				if inst.current_page == pid:
					return true
		# Bring the target row into view via real wheel events over the nav rail.
		var min_idx := 9999
		var max_idx := -1
		for k in inst.nav_rects.keys():
			var i := all_ids.find(str(k))
			if i >= 0:
				min_idx = mini(min_idx, i)
				max_idx = maxi(max_idx, i)
		var dy := -4.0
		if max_idx >= 0 and target_idx < min_idx:
			dy = 4.0
		wheel_sidebar(dy)
		wheel_sidebar(dy)
		await wait_frames(4)
		await create_timer(0.35).timeout
	return false


func _run() -> void:
	var shot := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			shot = arg.substr(7)

	var inst = load("res://demo/main.tscn").instantiate()
	view_inst = inst
	root.add_child(inst)
	await wait_frames(30)

	expect(inst.current_page == "overview", "initial current_page is overview")
	var st: Dictionary = inst.get_stats()
	expect(bool(st["texture_valid"]) and int(st["draw_calls"]) > 0, "initial frame texture_valid and draw_calls > 0")
	expect(absf(inst.size.x - 1100.0) < 0.5 and absf(inst.size.y - 760.0) < 0.5, "logical control size is 1100x760 (got %s)" % str(inst.size))

	# Catalog completeness via get_page_ids() and CATALOG member array.
	var ids: PackedStringArray = inst.get_page_ids()
	expect(ids.size() >= 328 and ids[0] == "overview", "get_page_ids has full catalog starting with overview (%d)" % ids.size())
	var all_present := true
	for cid in EXPECTED_COMPONENTS:
		if not ids.has(cid):
			all_present = false
	expect(all_present and EXPECTED_COMPONENTS.size() == 37, "all 37 original component ids still present in catalog")
	var catalog_arr: Array = inst.get("CATALOG")
	var cat_item_count := 0
	for cat in catalog_arr:
		cat_item_count += (cat["items"] as Array).size()
	expect(catalog_arr.size() >= 20 and cat_item_count >= 328 and cat_item_count == ids.size() - 1, "CATALOG holds full component pages (%d groups, %d items)" % [catalog_arr.size(), cat_item_count])
	var ext_methods: PackedStringArray = inst.get_cui_methods()
	expect(ext_methods.size() >= 405, "at least 405 extended CUI methods registered (%d)" % ext_methods.size())
	var spot_methods := ["line_chart", "bar_chart", "table_begin", "tree_begin", "node_editor_begin", "inspector_begin", "markdown", "code_editor", "toast", "segmented", "color_picker", "log_view", "gantt"]
	var spot_ok := true
	for sm in spot_methods:
		if not ext_methods.has(sm) or str(inst.get_method_page(sm)) == "":
			spot_ok = false
	expect(spot_ok, "spot-checked component methods are registered and mapped to doc pages")
	expect(inst.nav_rects.has("overview"), "overview nav button rect recorded in nav_rects")

	# Real mouse navigation clicks on sidebar buttons, including off-screen ones via nav wheel scroll.
	var nav_targets := ["button", "input", "line_chart"]
	for pid in nav_targets:
		var ok_click: bool = await click_nav_page(inst, pid)
		await wait_frames(4)
		var pst: Dictionary = inst.get_stats()
		expect(ok_click and inst.current_page == pid, "real mouse nav click switches to page '%s' (current=%s)" % [pid, str(inst.current_page)])
		expect(bool(pst["texture_valid"]) and int(pst["draw_calls"]) > 0, "page '%s' renders texture_valid and draw_calls > 0" % pid)

	# Directly exercise two representative newly-wrapped component pages.
	for ext_pid in ["line_chart", "segmented"]:
		inst.go_to_page(ext_pid)
		await wait_frames(4)
		var before_cnt: int = int(inst.page_render_counts.get(ext_pid, 0))
		inst.request_frame()
		await wait_frames(4)
		var after_cnt: int = int(inst.page_render_counts.get(ext_pid, 0))
		expect(inst.current_page == ext_pid and before_cnt >= 1 and after_cnt > before_cnt, "extended page '%s' renders live preview (%d -> %d)" % [ext_pid, before_cnt, after_cnt])
		expect(bool(inst.get_stats()["texture_valid"]), "extended page '%s' texture_valid" % ext_pid)

	# Live preview interaction on the button page (real click on primary preview button).
	inst.go_to_page("button")
	await wait_frames(8)
	var pr: Rect2 = inst.preview_rects.get("demo_primary_btn", Rect2())
	expect(pr.size.x > 20.0 and pr.size.y > 10.0, "button page records demo_primary_btn preview rect (%s)" % str(pr))
	var clicks_before: int = int(inst.primary_clicks)
	var event_before: String = str(inst.last_event)
	click_at(pr.get_center())
	await wait_frames(6)
	expect(int(inst.primary_clicks) == clicks_before + 1, "real mouse click on preview primary button increments primary_clicks (%d -> %d)" % [clicks_before, int(inst.primary_clicks)])
	expect(str(inst.last_event) != event_before, "preview button click updates last_event (%s)" % str(inst.last_event))

	# Theme toggle via real mouse click on header theme button.
	var tr: Rect2 = inst.theme_button_rect
	expect(tr.size.x > 10.0 and tr.size.y > 10.0, "theme_button_rect populated (%s)" % str(tr))
	var dark_before: bool = inst.dark_mode
	click_at(tr.get_center())
	await wait_frames(10)
	expect(bool(inst.dark_mode) != dark_before, "real click on theme button toggles dark_mode (%s -> %s)" % [str(dark_before), str(inst.dark_mode)])

	# Return to light overview for a clean screenshot and verify go_to_page API.
	if bool(inst.dark_mode) != dark_before:
		click_at(inst.theme_button_rect.get_center())
		await wait_frames(10)
		expect(bool(inst.dark_mode) == dark_before, "second real theme click restores dark_mode (%s)" % str(inst.dark_mode))
	inst.go_to_page("overview")
	await wait_frames(20)
	expect(inst.current_page == "overview", "go_to_page('overview') returns to overview")

	if shot != "":
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var err := img.save_png(shot) if img != null else ERR_CANT_CREATE
		print("saved %s (err=%d, %dx%d)" % [shot, err, img.get_width() if img != null else 0, img.get_height() if img != null else 0])
		expect(err == OK, "screenshot saved")

	print("== demo smoke: %d failures ==" % failures.size())
	quit(0 if failures.is_empty() else 1)
