extends SceneTree
# Tests OS native file drag bridge, file hover state and trackpad scroll phases.
# Run windowed:
#   godot --path . -s res://tests/test_platform_drag_trackpad.gd
# Run headless:
#   godot --headless --path . -s res://tests/test_platform_drag_trackpad.gd

var checks := 0
var failures: Array = []


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("  ok   - " + msg)
	else:
		print("  FAIL - " + msg)
		failures.append(msg)


func wait_frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func make_wheel(button: MouseButton, factor: float, pos: Vector2) -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	ev.factor = factor
	ev.position = pos
	ev.global_position = pos
	return ev


func _run() -> void:
	print("== platform drag & trackpad tests ==")
	var headless := DisplayServer.get_name() == "headless"
	print("display: %s (headless=%s)" % [DisplayServer.get_name(), headless])

	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_factor = 1.0
	await wait_frames(2)

	var v: Control = ClassDB.instantiate("CuiView")
	v.position = Vector2.ZERO
	v.size = Vector2(640, 420)
	root.add_child(v)
	var dz_rect := { "r": Rect2(20, 20, 560, 240) }
	v.set_frame_callback(func():
		v.column_begin({ "pad": 0, "gap": 0 })
		v.dropzone("dz_test", { "accept": "png;txt", "width": 6000, "height": 6000 })
		dz_rect["r"] = v.get_last_rect()
		v.column_end())
	await wait_frames(5)

	# Establish GUI hover (gui.mouse_over) so wheel events reach the view in headless too.
	var hover_mv := InputEventMouseMotion.new()
	hover_mv.position = Vector2(100, 80)
	hover_mv.global_position = Vector2(100, 80)
	root.push_input(hover_mv, true)
	await wait_frames(2)

	check(v.has_method("get_trackpad_scroll_phase") and v.has_method("has_native_file_drag") and v.has_method("is_file_drag_hovering"), "new public helper methods are bound")
	check(v.get_trackpad_scroll_phase() == 0, "trackpad phase starts at 0 (WHEEL)")

	# 1. Plain mouse wheel keeps WHEEL phase. Route via Input.parse_input_event so
	# the engine dispatches through the normal input pipeline in headless as well.
	Input.parse_input_event(make_wheel(MOUSE_BUTTON_WHEEL_DOWN, 1.0, Vector2(100, 80)))
	await wait_frames(1)
	check(v.get_trackpad_scroll_phase() == 0, "factor=1.0 mouse wheel keeps trackpad phase 0")
	await wait_frames(2)
	check(v.get_trackpad_scroll_phase() == 0, "phase still 0 after plain wheel frames")

	# 2. Fractional wheel -> FINGERS(1) -> MOMENTUM(2) -> WHEEL(0).
	Input.parse_input_event(make_wheel(MOUSE_BUTTON_WHEEL_DOWN, 0.25, Vector2(100, 80)))
	await wait_frames(1)
	check(v.get_trackpad_scroll_phase() == 1, "fractional wheel factor=0.25 enters FINGERS phase 1 immediately")
	await create_timer(0.25).timeout
	await wait_frames(2)
	check(v.get_trackpad_scroll_phase() == 2, "phase transitions to MOMENTUM 2 after finger pause (0.25s)")
	await create_timer(0.55).timeout
	await wait_frames(2)
	check(v.get_trackpad_scroll_phase() == 0, "phase settles back to WHEEL 0 after momentum timeout (0.55s)")

	Input.parse_input_event(make_wheel(MOUSE_BUTTON_WHEEL_DOWN, 1.0, Vector2(100, 80)))
	await wait_frames(1)
	check(v.get_trackpad_scroll_phase() == 0, "subsequent normal mouse wheel stays at phase 0 (unpolluted)")
	await wait_frames(3)

	# 3. Pan gesture -> FINGERS(1) -> MOMENTUM(2) -> WHEEL(0).
	var pan := InputEventPanGesture.new()
	pan.position = Vector2(120, 90)
	pan.delta = Vector2(3.0, -2.0)
	Input.parse_input_event(pan)
	await wait_frames(1)
	check(v.get_trackpad_scroll_phase() == 1, "InputEventPanGesture enters FINGERS phase 1 immediately")
	# Poll for MOMENTUM (finger timeout ~140ms) with a bounded deadline so CPU stalls cannot flake.
	var waited_s := 0.0
	while v.get_trackpad_scroll_phase() != 2 and waited_s < 0.6:
		await create_timer(0.03).timeout
		waited_s += 0.03
	check(v.get_trackpad_scroll_phase() == 2, "pan gesture transitions to MOMENTUM phase 2")
	await create_timer(0.55).timeout
	await wait_frames(2)
	check(v.get_trackpad_scroll_phase() == 0, "pan gesture settles back to WHEEL phase 0")

	# 4. File hover state API.
	var hover_pos: Vector2 = (dz_rect["r"] as Rect2).get_center()
	check(not v.is_file_drag_hovering(), "file hover inactive initially")
	v.set_file_hover(true, hover_pos)
	await wait_frames(2)
	check(v.is_file_drag_hovering(), "is_file_drag_hovering() true after set_file_hover(true) across frames")
	v.set_file_hover(false, hover_pos)
	await wait_frames(2)
	check(not v.is_file_drag_hovering(), "is_file_drag_hovering() false after set_file_hover(false)")

	# 5. Native OLE drag bridge state + files_dropped / dropzone bridge.
	if headless:
		check(not v.has_native_file_drag(), "headless mode has_native_file_drag() gracefully false")
	else:
		check(v.has_native_file_drag(), "windowed mode has_native_file_drag() true (OLE RegisterDragDrop active)")

	var drop_state := { "view_files": [], "dz_files": [] }
	v.files_dropped.connect(func(files):
		(drop_state["view_files"] as Array).append(files))
	v.dropzone_files_dropped.connect(func(id, files):
		if id == "dz_test":
			(drop_state["dz_files"] as Array).append(files))

	# Window fallback uses the physical OS cursor position; shift the view temporarily
	# so even an off-window physical cursor lands inside the generous dropzone rect.
	v.position = Vector2(-1500, -1500)
	v.size = Vector2(4000, 4000)
	await wait_frames(5)
	root.emit_signal("files_dropped", PackedStringArray(["C:/drop_test/a.png", "C:/drop_test/b.txt"]))
	await wait_frames(5)
	var vf: Array = drop_state["view_files"]
	var df: Array = drop_state["dz_files"]
	check(vf.size() == 1 and vf[0] == PackedStringArray(["C:/drop_test/a.png", "C:/drop_test/b.txt"]), "Window files_dropped still emits CuiView.files_dropped with OLE bridge registered (got %d)" % vf.size())
	check(df.size() == 1 and (df[0] as PackedStringArray) == PackedStringArray(["C:/drop_test/a.png", "C:/drop_test/b.txt"]), "Window files_dropped still feeds CUI dropzone (got %d)" % df.size())

	# 6. Detach / re-register lifecycle.
	v.queue_free()
	await wait_frames(2)
	var v2: Control = ClassDB.instantiate("CuiView")
	v2.position = Vector2.ZERO
	v2.size = Vector2(320, 200)
	root.add_child(v2)
	v2.set_frame_callback(func():
		v2.label("reborn"))
	await wait_frames(4)
	if headless:
		check(not v2.has_native_file_drag(), "headless re-created view stays false without native HWND")
	else:
		check(v2.has_native_file_drag(), "re-created view re-registers native OLE drag bridge after old view freed")
	v2.queue_free()
	await wait_frames(3)

	print("== %d checks, %d failures ==" % [checks, failures.size()])
	for f in failures:
		print("  FAILED: " + f)
	quit(0 if failures.is_empty() else 1)
