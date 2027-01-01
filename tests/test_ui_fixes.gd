extends SceneTree

# Regression coverage for the reported batch of UI/demo issues:
# icon name resolution, code_editor CJK cell width vs caret, cursor flicker inside
# buttons, theme_switcher id collision & system mode, zh ymd date rendering, and
# CUI-native continuous animation progress on the listed demo pages.

var checks := 0
var failures: Array = []


func _initialize() -> void:
	_run.call_deferred()


func expect(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("  ok   - " + msg)
	else:
		print("  FAIL - " + msg)
		failures.append(msg)


func wait_frames(n: int = 4) -> void:
	for i in n:
		await process_frame


func push_mouse(v: Control, local_pt: Vector2) -> void:
	var mv := InputEventMouseMotion.new()
	var p: Vector2 = v.get_global_transform_with_canvas() * local_pt
	mv.position = p
	mv.global_position = p
	root.push_input(mv, true)


func click_local(v: Control, local_pt: Vector2) -> void:
	var p: Vector2 = v.get_global_transform_with_canvas() * local_pt
	var mv := InputEventMouseMotion.new()
	mv.position = p
	mv.global_position = p
	root.push_input(mv, true)
	for pressed in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = pressed
		b.position = p
		b.global_position = p
		root.push_input(b, true)
	await wait_frames(3)


func make_view(sz: Vector2 = Vector2(720, 480)) -> CuiView:
	var v := CuiView.new()
	root.add_child(v)
	v.position = Vector2(20, 20)
	v.size = sz
	return v


func _run() -> void:
	# 1. Icon names resolve to real font glyphs (shared dict avoids lambda value-capture).
	var vi := make_view()
	var st_icon := {"mode": 0, "verts": {}}
	vi.set_frame_callback(func() -> void:
		var m: int = int(st_icon["mode"])
		var paint := func(_info):
			var r = [40.0, 40.0, 48.0, 48.0]
			if m == 1:
				vi.cui_call("draw_icon", ["list", r, 32, "foreground"])
			elif m == 2:
				vi.cui_call("draw_icon", ["zoom", r, 32, "foreground"])
			elif m == 3:
				vi.cui_call("draw_icon", ["zoom_in", r, 32, "foreground"])
			elif m == 4:
				vi.cui_call("draw_icon", ["zoom_out", r, 32, "foreground"])
			elif m == 5:
				vi.cui_call("draw_icon", ["star", r, 32, "foreground"])
		vi.cui_call("canvas", ["icon_probe", 300, 120, paint])
	)
	await wait_frames(4)
	for m in [0, 1, 2, 3, 4, 5]:
		st_icon["mode"] = m
		vi.request_frame()
		await wait_frames(3)
		(st_icon["verts"] as Dictionary)[m] = int(vi.get_stats()["vertices"])
	var vmap: Dictionary = st_icon["verts"]
	expect(int(vmap[1]) >= int(vmap[0]) + 4, "icon 'list' emits glyph quad geometry (verts=%s baseline=%s)" % [str(vmap[1]), str(vmap[0])])
	expect(int(vmap[2]) >= int(vmap[0]) + 4 and int(vmap[3]) >= int(vmap[0]) + 4 and int(vmap[4]) >= int(vmap[0]) + 4, "icons 'zoom'/'zoom_in'/'zoom_out' emit glyph geometry (verts=%s/%s/%s vs star %s)" % [str(vmap[2]), str(vmap[3]), str(vmap[4]), str(vmap[5])])
	vi.queue_free()
	await wait_frames(3)

	# 2. code_editor CJK wide characters advance caret column by 2 grid cells.
	var vc := make_view()
	var st_ed := {"res": {}}
	vc.set_frame_callback(func() -> void:
		st_ed["res"] = vc.cui_call("code_editor", ["ed_cjk_test", {
			"text": "中文ab\n第二行中文", "width": 420, "height": 150, "cap": 4096,
		}])
	)
	await wait_frames(4)
	vc.cui_call("code_editor_select", ["ed_cjk_test", 0, 6]) # after two CJK chars (6 UTF-8 bytes)
	await wait_frames(4)
	var ed_res: Dictionary = st_ed["res"]
	expect(int(ed_res.get("column", 0)) == 5, "code_editor caret after two CJK chars has display column 5 (got column=%s cursor=%s)" % [str(ed_res.get("column")), str(ed_res.get("cursor"))])
	vc.cui_call("code_editor_goto", ["ed_cjk_test", 1, 7]) # 1-based display col 7 = after 中文ab
	await wait_frames(4)
	ed_res = st_ed["res"]
	expect(int(ed_res.get("cursor", 0)) == 8 and int(ed_res.get("column", 0)) == 7, "code_editor goto line 1 col 7 lands after CJK pair at byte 8 (got column=%s cursor=%s)" % [str(ed_res.get("column")), str(ed_res.get("cursor"))])
	vc.cui_call("code_editor_goto", ["ed_cjk_test", 2, 7]) # line 2 after 3 CJK chars (6 cells)
	await wait_frames(4)
	ed_res = st_ed["res"]
	expect(int(ed_res.get("line", 0)) == 2 and int(ed_res.get("column", 0)) == 7, "code_editor line 2 CJK column mapping (got line=%s col=%s)" % [str(ed_res.get("line")), str(ed_res.get("column"))])
	vc.queue_free()
	await wait_frames(3)

	# 3. Cursor stays hand inside a button while moving and reverts outside.
	var vm := make_view()
	var st_btn := {"r": Rect2()}
	vm.set_frame_callback(func() -> void:
		vm.button("光标稳定测试按钮", {"width": 220, "height": 52})
		st_btn["r"] = vm.get_last_rect()
	)
	await wait_frames(4)
	var btn_r: Rect2 = st_btn["r"]
	expect(btn_r.size.x > 100.0, "button rect captured for cursor test (%s)" % str(btn_r))
	var all_hand := true
	for frac in [Vector2(0.15, 0.5), Vector2(0.35, 0.3), Vector2(0.6, 0.7), Vector2(0.85, 0.5), Vector2(0.5, 0.2)]:
		push_mouse(vm, btn_r.position + btn_r.size * frac)
		await wait_frames(3)
		if vm.get_default_cursor_shape() != Control.CURSOR_POINTING_HAND:
			all_hand = false
	expect(all_hand, "default cursor shape stays CURSOR_POINTING_HAND across button interior motion")
	push_mouse(vm, Vector2(5, 5) if not btn_r.has_point(Vector2(5, 5)) else Vector2(vm.size.x - 10, vm.size.y - 10))
	await wait_frames(4)
	expect(vm.get_default_cursor_shape() == Control.CURSOR_ARROW, "cursor returns to arrow outside button")
	vm.queue_free()
	await wait_frames(3)

	# 4. theme_switcher distinct IDs + mode 2 follows system.
	var vt := make_view()
	var st_ts := {"ra": Rect2(), "rb": Rect2(), "r1": {}, "r2": {}}
	vt.set_frame_callback(func() -> void:
		vt.row_begin({"width": "fill"})
		st_ts["r1"] = vt.cui_call("theme_switcher", [0, true, "ts_fix_a"])
		st_ts["ra"] = vt.get_last_rect()
		vt.row_end()
		vt.row_begin({"width": "fill"})
		st_ts["r2"] = vt.cui_call("theme_switcher", [0, false, "ts_fix_b"])
		st_ts["rb"] = vt.get_last_rect()
		vt.row_end()
	)
	await wait_frames(4)
	var ra: Rect2 = st_ts["ra"]
	var rb: Rect2 = st_ts["rb"]
	expect(not ra.intersects(rb) and absf(ra.position.y - rb.position.y) > 8.0, "two theme_switchers occupy separate non-overlapping rects (%s vs %s)" % [str(ra), str(rb)])
	# CUI syncs non-2 modes to the shared context theme by design; the real bug was node id overlap.
	# Click the 3rd segment (mode=2, follow system) of the 3-segment first switcher directly.
	await click_local(vt, Vector2(ra.position.x + ra.size.x * (5.0 / 6.0), ra.get_center().y))
	var r1_after: Dictionary = st_ts["r1"]
	var ra_after: Rect2 = st_ts["ra"]
	var rb_after: Rect2 = st_ts["rb"]
	expect(int(r1_after.get("mode", -1)) == 2 and not ra_after.intersects(rb_after) and bool(vt.get_stats()["texture_valid"]), "clicking 3rd system segment enters mode=2 with no switcher overlap (r1=%s r2=%s rects=%s/%s)" % [str(r1_after.get("mode")), str((st_ts["r2"] as Dictionary).get("mode")), str(ra_after), str(rb_after)])
	vt.queue_free()
	await wait_frames(3)

	var vs := make_view()
	var st_sys := {"r": {}}
	vs.set_frame_callback(func() -> void:
		st_sys["r"] = vs.cui_call("theme_switcher", [2, true, "ts_fix_sys"])
	)
	await wait_frames(4)
	var sys_res: Dictionary = st_sys["r"]
	expect(int(sys_res.get("mode", -1)) == 2 and vs.is_dark_mode() == DisplayServer.is_dark_mode(), "theme_switcher mode=2 follows system dark mode (%s == %s)" % [str(vs.is_dark_mode()), str(DisplayServer.is_dark_mode())])
	vs.queue_free()
	await wait_frames(3)

	# 5. Chinese calendar locale renders cleanly.
	var vc_zh := make_view()
	vc_zh.date_locale = "zh"
	vc_zh.set_frame_callback(func() -> void:
		vc_zh.calendar("cal_zh_fix", {"year": 2027, "month": 1, "day": 5}, {"width": 280})
		vc_zh.date_picker("dp_zh_fix", {"year": 2027, "month": 1, "day": 5}, {"width": 240})
	)
	await wait_frames(5)
	var st_zh: Dictionary = vc_zh.get_stats()
	expect(bool(st_zh["texture_valid"]) and int(st_zh["draw_calls"]) > 0 and vc_zh.get_date_locale() == "zh", "zh calendar and date_picker render with ymd locale")
	vc_zh.queue_free()
	await wait_frames(3)

	# 5b. dockspace_begin applies opts.layout / width / height (args[1] opts dictionary).
	var vd := make_view(Vector2(1000, 620))
	var st_ds := {"rect": Rect2(), "col_rect": Rect2()}
	vd.set_frame_callback(func() -> void:
		vd.column_begin({"width": 840, "gap": 8})
		vd.cui_call("dockspace_begin", ["ds_fix_a", {"layout": "dock1 h0.25([*Scene],[*Viewport])", "width": 780, "height": 280, "min_panel_width": 60}])
		for t in ["Scene", "Viewport"]:
			var pr: Dictionary = vd.cui_call("dock_panel_begin", [t, true, {}])
			if pr.get("build", false):
				vd.label("body " + t)
				vd.cui_call("dock_panel_end", [])
		vd.cui_call("dockspace_end", [])
		st_ds["rect"] = vd.get_last_rect()
		vd.cui_call("dockspace_begin", ["ds_fix_b", {"layout": "dock1 v0.5([*A],[*B])", "width": 400, "height": 200, "min_panel_width": 40, "min_panel_height": 40}])
		for t2 in ["A", "B"]:
			var pr2: Dictionary = vd.cui_call("dock_panel_begin", [t2, true, {}])
			if pr2.get("build", false):
				vd.label("body " + t2)
				vd.cui_call("dock_panel_end", [])
		vd.cui_call("dockspace_end", [])
		st_ds["col_rect"] = vd.get_last_rect()
		vd.column_end()
	)
	for i in 8:
		vd.request_frame()
		await process_frame
	var save_a: String = str(vd.cui_call("dock_save", ["ds_fix_a"])["text"])
	var save_b: String = str(vd.cui_call("dock_save", ["ds_fix_b"])["text"])
	expect(save_a.begins_with("dock1 h0.25(") and save_a.contains("Scene") and save_a.contains("Viewport") and save_a != "dock1 [*Scene,Viewport]", "dockspace initial layout split preserved: " + save_a)
	expect(absf(st_ds["rect"].size.x - 780.0) < 2.0 and absf(st_ds["rect"].size.y - 280.0) < 2.0, "dockspace opts.width/height honored: " + str(st_ds["rect"].size))
	expect(save_b.begins_with("dock1 v0.5(") and st_ds["col_rect"].size.x > 100.0, "dockspace inside column_begin keeps vertical split and non-zero size: " + save_b + " rect=" + str(st_ds["col_rect"].size))
	vd.cui_call("dock_load", ["ds_fix_a", "dock1 h0.4([*Scene],[*Viewport])"])
	for i in 4:
		vd.request_frame()
		await process_frame
	var save_after: String = str(vd.cui_call("dock_save", ["ds_fix_a"])["text"])
	expect(save_after.begins_with("dock1 h0.4("), "dock_load preset layout stays split across frames: " + save_after)
	vd.queue_free()
	await wait_frames(3)

	# 6. Demo previews advance via Godot per-frame tick_callback driving CUI process.
	var scene: PackedScene = load("res://demo/main.tscn")
	var demo := scene.instantiate()
	root.add_child(demo)
	await wait_frames(8)
	for item in [["now_playing", "_np_pos"], ["voice_wave", "_wave_prog"], ["voice_note", "_vn_pos1"], ["canvas", ""], ["push_clip", ""], ["live_cursors", ""], ["voice_session", "_vs_said_prog"]]:
		var pid: String = item[0]
		demo.go_to_page(pid)
		await wait_frames(4)
		var c0: int = int(demo.page_render_counts.get(pid, 0))
		var p0: float = float(demo._ext_preview_map[pid].get(item[1])) if str(item[1]) != "" else 0.0
		await create_timer(0.5).timeout
		var c1: int = int(demo.page_render_counts.get(pid, 0))
		var p1: float = float(demo._ext_preview_map[pid].get(item[1])) if str(item[1]) != "" else 0.0
		var ok_prog: bool = str(item[1]) != "" and absf(p1 - p0) > 0.0005
		if str(item[1]) == "":
			ok_prog = c1 >= c0 + 5
		expect(c1 > c0 and ok_prog, "animated preview '%s' advances via Godot process frames (%d->%d, progress %0.4f->%0.4f)" % [pid, c0, c1, p0, p1])
	demo.queue_free()
	await wait_frames(6)

	print("== ui fixes test: %d checks, %d failures ==" % [checks, failures.size()])
	for f in failures:
		print("  FAILED: " + f)
	quit(0 if failures.is_empty() else 1)
