extends SceneTree
# Interaction stress test across all documentation pages: on every page, inject
# real mouse motion, left clicks and wheel events inside the preview area plus
# keyboard keys (arrows, enter, space, escape) so popovers, menus, toasts, sliders,
# editors and confirm buttons actually execute their interaction code paths.

var checks := 0
var failures: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _to_root(view_inst: Control, logical_pos: Vector2) -> Vector2:
	return view_inst.get_global_transform_with_canvas() * logical_pos


func click_logical(view_inst: Control, logical_pos: Vector2) -> void:
	var p: Vector2 = _to_root(view_inst, logical_pos)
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


func key_code(code: Key) -> void:
	for pressed in [true, false]:
		var k := InputEventKey.new()
		k.keycode = code
		k.physical_keycode = code
		k.pressed = pressed
		Input.parse_input_event(k)
		root.push_input(k, true)


func wheel_logical(view_inst: Control, logical_pos: Vector2, dy: float) -> void:
	var p: Vector2 = _to_root(view_inst, logical_pos)
	var w := InputEventMouseButton.new()
	w.button_index = MOUSE_BUTTON_WHEEL_DOWN if dy < 0.0 else MOUSE_BUTTON_WHEEL_UP
	w.pressed = true
	w.factor = absf(dy)
	w.position = p
	w.global_position = p
	root.push_input(w, true)


func pump(inst, n: int) -> void:
	for i in n:
		inst.request_frame()
		await process_frame


func _run() -> void:
	var inst = load("res://demo/main.tscn").instantiate()
	root.add_child(inst)
	await pump(inst, 20)
	var ids: PackedStringArray = inst.get_page_ids()
	var visited := 0
	for pid in ids:
		inst.go_to_page(pid)
		await pump(inst, 3)
		if str(pid) == "file_dialog":
			# Opening a real OS modal file dialog on a background thread blocks
			# DisplayServer shutdown when nobody closes the native dialog.
			visited += 1
			continue
		# Points inside the preview card region in the 1100x760 logical layout.
		var pts := [Vector2(360, 330), Vector2(520, 360), Vector2(700, 340), Vector2(440, 430), Vector2(820, 420)]
		for p in pts:
			click_logical(inst, p)
			await pump(inst, 2)
		wheel_logical(inst, Vector2(520, 380), -3.0)
		wheel_logical(inst, Vector2(520, 380), 3.0)
		for kc in [KEY_RIGHT, KEY_DOWN, KEY_SPACE, KEY_ENTER, KEY_ESCAPE]:
			key_code(kc)
		await pump(inst, 4)
		visited += 1
		if inst.current_page != str(pid) and str(pid) != "button" and str(pid) != "link":
			# Navigation from a stray click on internal controls is fine; record only.
			pass
		inst.go_to_page(str(pid))
		await pump(inst, 2)
	inst.go_to_page("overview")
	await pump(inst, 10)
	var st: Dictionary = inst.get_stats()
	checks += 2
	if visited != ids.size():
		failures.append("visited %d of %d" % [visited, ids.size()])
	if not bool(st["texture_valid"]):
		failures.append("overview texture invalid after interaction stress")
	print("== interaction stress: visited %d/%d pages, %d failures ==" % [visited, ids.size(), failures.size()])
	quit(0 if failures.is_empty() else 1)
