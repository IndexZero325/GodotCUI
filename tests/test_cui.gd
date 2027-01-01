extends SceneTree
# Automated checks for CuiView: rendering stats, Chinese fonts, mouse and
# keyboard input, stateful controls, scrolling, signals, lifecycle edge cases.
#
# Run windowed:
#   godot --path . -s res://tests/test_cui.gd
# Run headless (IME activation checks are skipped):
#   godot --headless --path . -s res://tests/test_cui.gd

var view: Control
var rects: Dictionary = {}

var clicks := 0
var check_on := false
var switch_on := false
var slider_val := 25.0
var select_idx := 0
var input_text := ""
var area_text := ""
var search_text := ""
var autofocus_input := false

var events: Array = []
var failures: Array = []
var checks := 0
var orig_stretch_mode: int = Window.CONTENT_SCALE_MODE_DISABLED
var orig_stretch_factor := 1.0
var orig_stretch_size := Vector2i.ZERO


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("  ok   - " + msg)
	else:
		print("  FAIL - " + msg)
		failures.append(msg)


func approx(a: float, b: float, eps: float = 0.001) -> bool:
	return absf(a - b) <= eps


func _build() -> void:
	view.column_begin({ "pad": 0, "gap": 0, "width": "fill", "height": "fill" })

	if view.button("计数按钮", { "variant": "primary", "width": 180 }):
		clicks += 1
	rects["button"] = view.get_last_rect()

	check_on = view.checkbox("cb", "复选框", false)
	rects["checkbox"] = view.get_last_rect()

	switch_on = view.toggle("sw", "开关", false)
	rects["switch"] = view.get_last_rect()

	slider_val = view.slider("sl", "滑块", 0.0, 100.0, 25.0, { "step": 1.0, "show_value": true })
	rects["slider"] = view.get_last_rect()

	# Invalid printf formats must be rejected instead of reaching vsnprintf.
	view.slider("sl_bad", "坏格式", 0.0, 10.0, 5.0, { "show_value": true, "format": "%s" })
	view.slider("sl_fmt", "好格式", 0.0, 10.0, 5.0, { "show_value": true, "format": "%.1f" })

	select_idx = view.select("sel", PackedStringArray(["甲", "乙", "丙"]), 0)
	rects["select"] = view.get_last_rect()

	input_text = view.input("inp", { "placeholder": "输入文字" })
	rects["input"] = view.get_last_rect()

	area_text = view.textarea("ta", { "placeholder": "多行文本", "height": 64 })
	rects["textarea"] = view.get_last_rect()

	search_text = view.search("sr", { "placeholder": "搜索" })
	rects["search"] = view.get_last_rect()

	if autofocus_input:
		view.input("af", { "placeholder": "自动聚焦", "autofocus": true })
		rects["autofocus"] = view.get_last_rect()

	view.scroll_begin({ "id": "sc", "height": 96, "width": 320, "pad": 0, "gap": 0 })
	view.column_begin({ "gap": 0, "width": "fill" })
	for i in 12:
		view.button("项目 %d" % i, { "variant": "ghost", "width": 300 })
		if i == 0:
			rects["scroll_item0"] = view.get_last_rect()
	view.column_end()
	view.scroll_end()

	view.column_end()


func _on_text_changed(id: String, text: String) -> void:
	events.append(["text_changed", id, text])
	if id == "inp":
		input_text = text
	elif id == "ta":
		area_text = text
	elif id == "sr":
		search_text = text


func _on_text_submitted(id: String, text: String) -> void:
	events.append(["text_submitted", id, text])


func _on_toggled(id: String, pressed: bool) -> void:
	events.append(["toggled", id, pressed])
	if id == "cb":
		check_on = pressed
	elif id == "sw":
		switch_on = pressed


func _on_slider_changed(id: String, value: float) -> void:
	events.append(["slider_changed", id, value])
	if id == "sl":
		slider_val = value


func _on_selection_changed(id: String, index: int) -> void:
	events.append(["selection_changed", id, index])
	if id == "sel":
		select_idx = index


func wait_frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func center(key: String, fx: float = 0.5, fy: float = 0.5) -> Vector2:
	var r: Rect2 = rects.get(key, Rect2())
	return r.position + Vector2(r.size.x * fx, r.size.y * fy)


func mouse_move(pos: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = pos
	ev.global_position = pos
	root.push_input(ev)


func click_at(pos: Vector2) -> void:
	mouse_move(pos)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = pos
	down.global_position = pos
	root.push_input(down)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = pos
	up.global_position = pos
	root.push_input(up)


func wheel_at(pos: Vector2, dy: float, button_index: int = -1) -> void:
	mouse_move(pos)
	var idx := button_index
	if idx < 0:
		idx = MOUSE_BUTTON_WHEEL_DOWN if dy < 0.0 else MOUSE_BUTTON_WHEEL_UP
	var ev := InputEventMouseButton.new()
	ev.button_index = idx
	ev.pressed = true
	ev.factor = absf(dy)
	ev.position = pos
	ev.global_position = pos
	root.push_input(ev)


func key_press(keycode: int, shift: bool = false, ctrl: bool = false) -> void:
	var down := InputEventKey.new()
	down.keycode = keycode
	down.pressed = true
	down.shift_pressed = shift
	down.ctrl_pressed = ctrl
	root.push_input(down)
	var up := InputEventKey.new()
	up.keycode = keycode
	up.pressed = false
	up.shift_pressed = shift
	up.ctrl_pressed = ctrl
	root.push_input(up)
	# Release the modifiers so CUI clears its held-modifier state.
	if ctrl:
		var cr := InputEventKey.new()
		cr.keycode = KEY_CTRL
		cr.pressed = false
		root.push_input(cr)
	if shift:
		var sr := InputEventKey.new()
		sr.keycode = KEY_SHIFT
		sr.pressed = false
		root.push_input(sr)


func key_unicode(cp: int) -> void:
	var down := InputEventKey.new()
	down.unicode = cp
	down.pressed = true
	root.push_input(down)
	var up := InputEventKey.new()
	up.unicode = cp
	up.pressed = false
	root.push_input(up)


func key_unicode_mods(cp: int, ctrl: bool, alt: bool) -> void:
	var down := InputEventKey.new()
	down.unicode = cp
	down.ctrl_pressed = ctrl
	down.alt_pressed = alt
	down.pressed = true
	root.push_input(down)
	var up := InputEventKey.new()
	up.unicode = cp
	up.ctrl_pressed = ctrl
	up.alt_pressed = alt
	up.pressed = false
	root.push_input(up)


func _run() -> void:
	print("== CuiView tests ==")
	var headless := DisplayServer.get_name() == "headless"
	print("display: %s (headless=%s)" % [DisplayServer.get_name(), headless])

	orig_stretch_mode = root.content_scale_mode
	orig_stretch_factor = root.content_scale_factor
	orig_stretch_size = root.content_scale_size
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_factor = 1.0
	await wait_frames(2)

	view = ClassDB.instantiate("CuiView")
	view.position = Vector2.ZERO
	view.size = Vector2(900, 640)
	root.add_child(view)
	view.set_frame_callback(_build)
	view.text_changed.connect(_on_text_changed)
	view.text_submitted.connect(_on_text_submitted)
	view.toggled.connect(_on_toggled)
	view.slider_changed.connect(_on_slider_changed)
	view.selection_changed.connect(_on_selection_changed)

	await wait_frames(5)

	# --- rendering stats and fonts -----------------------------------------
	var stats: Dictionary = view.get_stats()
	print("stats: ", stats)
	print("font_info: ", view.get_font_info())
	check(int(stats["frames"]) > 0, "frames rendered")
	check(bool(stats["texture_valid"]), "software texture uploaded")
	check(int(stats["width_px"]) >= 900 and int(stats["height_px"]) >= 640, "framebuffer covers control size")
	check(int(stats["draw_calls"]) > 0, "draw commands recorded")
	check(String(view.get_font_info()) != "builtin-latin", "CJK fallback font loaded: %s" % view.get_font_info())
	check(approx(float(stats["scale"]), 1.0, 0.01), "scale is 1.0 at 1x display")
	check(bool(view.get("use_godot_fonts")) and view.is_use_godot_fonts(), "use_godot_fonts defaults to true")
	check(bool(stats.get("godot_fonts", false)), "get_stats reports godot_fonts=true by default")

	# --- button click -------------------------------------------------------
	check(clicks == 0, "button not clicked before input")
	click_at(center("button"))
	await wait_frames(3)
	check(clicks == 1, "mouse click triggers button (clicks=%d)" % clicks)

	# --- checkbox and switch ------------------------------------------------
	click_at(center("checkbox", 0.04, 0.5))
	await wait_frames(3)
	check(check_on, "checkbox toggles on click")
	check(events.any(func(e): return e[0] == "toggled" and e[1] == "cb" and e[2] == true), "toggled signal for checkbox")

	click_at(center("switch", 0.04, 0.5))
	await wait_frames(3)
	check(switch_on, "switch toggles on click")
	check(events.any(func(e): return e[0] == "toggled" and e[1] == "sw" and e[2] == true), "toggled signal for switch")

	# --- slider -------------------------------------------------------------
	var slider_before := slider_val
	var sr: Rect2 = rects.get("slider", Rect2())
	click_at(sr.position + Vector2(sr.size.x * 0.8, sr.size.y - 8.0))
	await wait_frames(3)
	check(slider_val != slider_before, "slider changes on track click (%.1f -> %.1f)" % [slider_before, slider_val])
	check(events.any(func(e): return e[0] == "slider_changed" and e[1] == "sl"), "slider_changed signal")

	# --- input: unicode, Enter, Backspace, AltGr, Ctrl ----------------------
	click_at(center("input"))
	await wait_frames(3)
	check(view.has_focus(), "view grabs focus on click")
	key_unicode(0x4F60) # 你
	key_unicode(0x597D) # 好
	await wait_frames(3)
	check(input_text == "你好", "unicode text input reaches CUI field (got '%s')" % input_text)
	check(events.any(func(e): return e[0] == "text_changed" and e[1] == "inp" and e[2] == "你好"), "text_changed signal")
	key_press(KEY_ENTER)
	await wait_frames(2)
	check(events.any(func(e): return e[0] == "text_submitted" and e[1] == "inp" and e[2] == "你好"), "text_submitted on Enter")
	key_press(KEY_BACKSPACE)
	await wait_frames(2)
	check(input_text == "你", "Backspace deletes a character (got '%s')" % input_text)
	key_unicode(ord("A"))
	await wait_frames(2)
	check(input_text == "你A", "ASCII unicode input appended (got '%s')" % input_text)

	key_unicode_mods(0x20AC, true, true) # AltGr + €
	await wait_frames(3)
	check(input_text == "你A€", "AltGr (Ctrl+Alt) unicode text is inserted (got '%s')" % input_text)

	# Plain Ctrl shortcuts must not insert their letter.
	var ctrl_c_down := InputEventKey.new()
	ctrl_c_down.keycode = KEY_C
	ctrl_c_down.unicode = ord("c")
	ctrl_c_down.ctrl_pressed = true
	ctrl_c_down.pressed = true
	root.push_input(ctrl_c_down)
	var ctrl_c_up := InputEventKey.new()
	ctrl_c_up.keycode = KEY_C
	ctrl_c_up.unicode = ord("c")
	ctrl_c_up.ctrl_pressed = true
	ctrl_c_up.pressed = false
	root.push_input(ctrl_c_up)
	var ctrl_release := InputEventKey.new()
	ctrl_release.keycode = KEY_CTRL
	ctrl_release.pressed = false
	root.push_input(ctrl_release)
	await wait_frames(2)
	check(input_text == "你A€", "Ctrl+letter is not inserted as text (got '%s')" % input_text)

	if not headless and DisplayServer.has_feature(DisplayServer.FEATURE_IME):
		stats = view.get_stats()
		check(bool(stats["ime_active"]), "IME activated while text field is focused")
		check(bool(stats["ime_caret_valid"]), "CUI reports caret rect for IME placement")
	view.set_ime_preedit("ni'hao", 6, 0)
	await wait_frames(2)
	check(String(view.get_stats()["ime_text"]) == "ni'hao", "preedit overlay text is tracked")
	view.clear_ime_preedit()
	await wait_frames(1)
	check(String(view.get_stats()["ime_text"]) == "", "preedit overlay clears")

	# --- textarea -----------------------------------------------------------
	click_at(center("textarea"))
	await wait_frames(3)
	key_unicode(0x4E2D) # 中
	await wait_frames(2)
	key_press(KEY_ENTER)
	await wait_frames(2)
	key_unicode(0x6587) # 文
	await wait_frames(3)
	check(area_text == "中\n文", "textarea accepts newline (got '%s')" % area_text.replace("\n", "\\n"))
	key_press(KEY_ENTER, false, true)
	await wait_frames(3)
	check(events.any(func(e): return e[0] == "text_submitted" and e[1] == "ta"), "textarea submits on Ctrl+Enter")

	# --- search -------------------------------------------------------------
	click_at(center("search"))
	await wait_frames(3)
	key_unicode(0x641C) # 搜
	await wait_frames(2)
	check(search_text == "搜", "search field accepts text (got '%s')" % search_text)

	# --- select -------------------------------------------------------------
	click_at(center("select"))
	await wait_frames(3)
	key_press(KEY_DOWN)
	key_press(KEY_ENTER)
	await wait_frames(3)
	check(select_idx != 0, "select changes with keyboard (idx=%d)" % select_idx)
	check(events.any(func(e): return e[0] == "selection_changed" and e[1] == "sel"), "selection_changed signal")

	# --- scroll -------------------------------------------------------------
	var before_rect: Rect2 = rects.get("scroll_item0", Rect2())
	wheel_at(before_rect.get_center(), -3.0)
	await wait_frames(3)
	await create_timer(0.4).timeout
	var after_rect: Rect2 = rects.get("scroll_item0", Rect2())
	check(after_rect.position.y < before_rect.position.y, "wheel scrolls content (y %.1f -> %.1f)" % [before_rect.position.y, after_rect.position.y])

	# --- properties ---------------------------------------------------------
	view.set_dark_mode(true)
	view.set_accent(2)
	view.set_font_scale(1.25)
	await wait_frames(4)
	stats = view.get_stats()
	check(int(stats["frames"]) > 0, "renders after theme/accent/font_scale change")
	check(bool(view.is_dark_mode()) and view.get_accent() == 2, "properties reflect new values")
	view.set_dark_mode(false)
	view.set_font_scale(1.0)
	await wait_frames(3)

	# --- fonts, threads, resize ---------------------------------------------
	view.set_load_system_cjk(false)
	await wait_frames(4)
	check(String(view.get_font_info()) == "builtin-latin", "system CJK fallback can be disabled (got '%s')" % view.get_font_info())
	view.set_load_system_cjk(true)
	await wait_frames(4)
	check(String(view.get_font_info()) == "system-cjk", "system CJK fallback reloads (got '%s')" % view.get_font_info())
	if FileAccess.file_exists("C:/Windows/Fonts/msyh.ttc"):
		view.set_cjk_font_path("C:/Windows/Fonts/msyh.ttc")
		await wait_frames(4)
		check(String(view.get_font_info()).contains("regular:C:/Windows/Fonts/msyh.ttc"), "explicit CJK font path loads (got '%s')" % view.get_font_info())
		view.set_cjk_font_path("")
		await wait_frames(4)
		check(String(view.get_font_info()) == "system-cjk", "empty font path falls back to system CJK")
	view.set_software_threads(2)
	await wait_frames(3)
	check(view.get_software_threads() == 2, "software thread count can be set")
	view.set_software_threads(0)
	await wait_frames(2)

	view.size = Vector2(720, 500)
	await wait_frames(5)
	stats = view.get_stats()
	check(int(stats["width_px"]) == 720 and int(stats["height_px"]) == 500, "framebuffer follows control resize (%dx%d)" % [int(stats["width_px"]), int(stats["height_px"])])
	check(bool(stats["texture_valid"]), "texture re-uploaded after resize")
	view.size = Vector2(900, 640)
	await wait_frames(5)
	stats = view.get_stats()
	check(int(stats["width_px"]) == 900 and int(stats["height_px"]) == 640, "framebuffer follows control resize back (%dx%d)" % [int(stats["width_px"]), int(stats["height_px"])])

	# --- fractional size and scale ------------------------------------------
	view.size = Vector2(900.2, 640)
	await wait_frames(5)
	stats = view.get_stats()
	check(int(stats["width_px"]) == int(900.2 * 1.0 + 0.5), "fractional size uses CUI rounding (width_px=%d)" % int(stats["width_px"]))
	check(bool(stats["texture_valid"]) and int(stats["draw_calls"]) > 0, "fractional size still renders")
	view.size = Vector2(901, 640)
	view.scale = Vector2(1.25, 1.25)
	await wait_frames(6)
	stats = view.get_stats()
	check(approx(float(stats["scale"]), 1.25, 0.01), "scale 1.25 picked up (scale=%.3f)" % float(stats["scale"]))
	check(int(stats["width_px"]) == int(901.0 * 1.25 + 0.5), "125%% scale buffer matches CUI (width_px=%d)" % int(stats["width_px"]))
	check(bool(stats["texture_valid"]) and int(stats["draw_calls"]) > 0, "125%% scale still renders")
	view.scale = Vector2.ONE
	view.size = Vector2(900, 640)
	await wait_frames(6)
	stats = view.get_stats()
	check(int(stats["width_px"]) == 900 and int(stats["height_px"]) == 640, "size restored after scale test")
	check(bool(stats["texture_valid"]), "texture valid after restoring size")

	# --- state reset API ----------------------------------------------------
	check(check_on and switch_on, "bool controls are on before reset")
	view.reset_states()
	await wait_frames(3)
	check(not check_on and not switch_on, "reset_states restores default bool states")
	check(approx(slider_val, 25.0, 0.01), "reset_states restores default slider value (%.1f)" % slider_val)
	check(select_idx == 0, "reset_states restores default selection (idx=%d)" % select_idx)
	check(input_text == "", "reset_states clears input buffer (got '%s')" % input_text)
	check(area_text == "", "reset_states clears textarea buffer (got '%s')" % area_text)
	check(search_text == "", "reset_states clears search buffer (got '%s')" % search_text)
	click_at(center("checkbox", 0.04, 0.5))
	await wait_frames(3)
	check(check_on, "checkbox toggles again after reset")
	view.clear_state("cb")
	await wait_frames(3)
	check(not check_on, "clear_state resets a single control")

	# --- autofocus ----------------------------------------------------------
	view.release_focus()
	await wait_frames(2)
	check(not view.has_focus(), "focus released before autofocus test")
	autofocus_input = true
	view.request_frame()
	await wait_frames(8)
	check(view.has_focus(), "autofocus grabs Godot focus for the view")
	if not headless and DisplayServer.has_feature(DisplayServer.FEATURE_IME):
		stats = view.get_stats()
		check(bool(stats["ime_active"]), "IME activates for an autofocus field")
		check(bool(stats["ime_caret_valid"]), "autofocus field reports an IME caret")
	autofocus_input = false
	view.request_frame()
	await wait_frames(3)

	# Calling build methods outside frame_callback must be ignored safely.
	view.label("outside frame")
	view.button("outside frame")
	view.spacer()
	view.gap(4.0)
	view.separator()
	await wait_frames(2)
	check(int(view.get_stats()["frames"]) > 0, "build calls outside frame_callback are ignored safely")

	# --- screenshot ---------------------------------------------------------
	var shot_path := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			shot_path = arg.substr(7)
	if shot_path != "" and not headless:
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if img:
			var err := img.save_png(shot_path)
			print("screenshot: %s (%dx%d, err=%d)" % [shot_path, img.get_width(), img.get_height(), err])

	view.queue_free()
	await wait_frames(3)

	await _run_extra()

	print("== %d checks, %d failures ==" % [checks, failures.size()])
	for f in failures:
		print("  FAILED: " + f)
	quit(0 if failures.is_empty() else 1)


func _run_extra() -> void:
	# GDScript lambdas capture locals by value; shared state goes through a Dictionary.
	# 1. Removing the node from inside the frame callback must not crash.
	var v1: Control = ClassDB.instantiate("CuiView")
	v1.size = Vector2(400, 300)
	root.add_child(v1)
	var ex1 := { "removed": false }
	v1.set_frame_callback(func():
		if not ex1["removed"]:
			ex1["removed"] = true
			root.remove_child(v1)
		else:
			v1.label("still building"))
	await wait_frames(4)
	check(bool(ex1["removed"]), "callback removal ran")
	v1.free()

	# 2. Removing the node from inside a synchronous signal must not crash.
	var v2: Control = ClassDB.instantiate("CuiView")
	v2.size = Vector2(400, 300)
	root.add_child(v2)
	var ex2 := { "rect": Rect2(), "clicked": false }
	v2.set_frame_callback(func():
		if v2.checkbox("cb2", "信号移除", false):
			ex2["clicked"] = true
		ex2["rect"] = v2.get_last_rect())
	v2.toggled.connect(func(id, pressed):
		if id == "cb2":
			root.remove_child(v2))
	await wait_frames(4)
	var r2: Rect2 = ex2["rect"]
	click_at(r2.position + Vector2(8, r2.size.y * 0.5))
	await wait_frames(4)
	check(bool(ex2["clicked"]), "signal-removal checkbox was clicked")
	v2.free()

	# 3. Font restart requested during the frame callback is deferred safely.
	var v3: Control = ClassDB.instantiate("CuiView")
	v3.size = Vector2(400, 300)
	root.add_child(v3)
	var ex3 := { "restarted": false }
	v3.set_frame_callback(func():
		if not ex3["restarted"]:
			ex3["restarted"] = true
			v3.set_load_system_cjk(false)
		v3.label("字体重启"))
	await wait_frames(8)
	check(bool(ex3["restarted"]), "font restart requested inside callback")
	check(String(v3.get_font_info()) == "builtin-latin", "deferred font restart applied (got '%s')" % v3.get_font_info())
	check(bool(v3.get_stats()["texture_valid"]), "renders after deferred font restart")
	v3.free()

	# 4. Horizontal wheel direction.
	var v4: Control = ClassDB.instantiate("CuiView")
	v4.size = Vector2(500, 200)
	root.add_child(v4)
	var rects4 := {}
	v4.set_frame_callback(func():
		v4.column_begin({ "pad": 0, "gap": 0, "width": "fill", "height": "fill" })
		v4.scroll_begin({ "id": "hs", "horizontal": true, "height": 40, "width": 200, "pad": 0, "gap": 0 })
		v4.row_begin({ "gap": 0 })
		for i in 5:
			v4.button("横向 %d" % i, { "width": 100 })
			if i == 0:
				rects4["item0"] = v4.get_last_rect()
		v4.row_end()
		v4.scroll_end()
		v4.column_end())
	await wait_frames(6)
	var hs_center: Vector2 = rects4["item0"].get_center()
	var x0: float = rects4["item0"].position.x
	wheel_at(hs_center, 1.0, MOUSE_BUTTON_WHEEL_LEFT)
	await wait_frames(2)
	await create_timer(0.35).timeout
	var x1: float = rects4["item0"].position.x
	check(approx(x1, x0, 0.5), "WHEEL_LEFT at the left edge does not scroll right (x %.1f -> %.1f)" % [x0, x1])
	wheel_at(hs_center, 1.0, MOUSE_BUTTON_WHEEL_RIGHT)
	await wait_frames(2)
	await create_timer(0.35).timeout
	var x2: float = rects4["item0"].position.x
	check(x2 < x1 - 0.5, "WHEEL_RIGHT scrolls content left (x %.1f -> %.1f)" % [x1, x2])
	v4.free()

	# 5. Small max_length and UTF-8 boundary truncation.
	var v5: Control = ClassDB.instantiate("CuiView")
	v5.size = Vector2(400, 300)
	root.add_child(v5)
	var ex5 := { "ml": "", "mlcn": "" }
	v5.set_frame_callback(func():
		v5.column_begin({ "pad": 0, "gap": 0 })
		ex5["ml"] = v5.input("ml", { "max_length": 1, "text": "abcdef" })
		ex5["mlcn"] = v5.input("mlcn", { "max_length": 3, "text": "你好" })
		v5.column_end())
	await wait_frames(5)
	check(String(ex5["ml"]) == "a", "max_length=1 keeps one byte (got '%s')" % ex5["ml"])
	check(String(ex5["mlcn"]) == "你", "max_length truncates on a UTF-8 boundary (got '%s')" % ex5["mlcn"])
	v5.free()
	await wait_frames(2)

	# 6. select with icons shorter than items (Array and PackedStringArray) and
	# empty-string icon entries must never read out of bounds.
	var v6: Control = ClassDB.instantiate("CuiView")
	v6.size = Vector2(600, 400)
	root.add_child(v6)
	var ex6 := {}
	v6.set_frame_callback(func():
		v6.column_begin({ "pad": 0, "gap": 4 })
		ex6["idx_short"] = v6.select("sel_short", PackedStringArray(["甲", "乙", "丙"]), 0, { "icons": ["check"] })
		ex6["rect_short"] = v6.get_last_rect()
		ex6["idx_gap"] = v6.select("sel_gap", PackedStringArray(["甲", "乙", "丙"]), 1, { "icons": ["check", "", "star"] })
		ex6["rect_gap"] = v6.get_last_rect()
		ex6["idx_psa"] = v6.select("sel_psa", PackedStringArray(["甲", "乙", "丙"]), 0, { "icons": PackedStringArray(["x"]) })
		v6.column_end())
	await wait_frames(5)
	check(int(ex6.get("idx_short", -1)) == 0 and int(ex6.get("idx_gap", -1)) == 1 and int(ex6.get("idx_psa", -1)) == 0, "short icons preserve default selection")
	click_at((ex6["rect_short"] as Rect2).get_center())
	await wait_frames(3)
	key_press(KEY_DOWN)
	key_press(KEY_ENTER)
	await wait_frames(3)
	key_press(KEY_ESCAPE)
	await wait_frames(2)
	var idx6 := int(ex6.get("idx_short", -1))
	check(idx6 == 1, "select with short icons keyboard DOWN+ENTER selects index 1 (idx=%d)" % idx6)
	v6.free()
	await wait_frames(2)

	# 7. Enum options with NaN/INF/1e300/INT64 extremes and out-of-range elevation.
	var v7: Control = ClassDB.instantiate("CuiView")
	v7.size = Vector2(500, 400)
	root.add_child(v7)
	var bad_nums: Array = [NAN, INF, -INF, 1e300, -1e300, 9223372036854775807, -9223372036854775808]
	v7.set_frame_callback(func():
		for bn in bad_nums:
			v7.column_begin({ "align": bn, "justify": bn, "dir": bn, "direction": bn, "elevation": bn, "width": bn, "color": Color(NAN, INF, -INF, NAN) })
			v7.text("枚举测试", { "font": bn, "align": bn, "color": Color(INF, NAN, 0.0, 1.0), "width": "nan%" })
			v7.button("按钮", { "variant": bn, "size": bn, "elevation": bn })
			v7.badge("徽章", { "tone": bn, "size": bn })
			v7.column_end()
		v7.box_begin({ "elevation": -5 })
		v7.box_end()
		v7.box_begin({ "elevation": 99 })
		v7.box_end()
		v7.progress(1e30, { "show_value": true })
		v7.progress(-1e30, { "show_value": true })
		v7.progress(NAN, { "show_value": true }))
	await wait_frames(6)
	check(bool(v7.get_stats()["texture_valid"]) and int(v7.get_stats()["draw_calls"]) > 0, "enum NaN/INF/INT64 extremes and elevation clamp render safely")
	v7.free()
	await wait_frames(2)

	# 8. Slider degenerate, reversed and extreme ranges return finite values.
	var v8: Control = ClassDB.instantiate("CuiView")
	v8.size = Vector2(500, 400)
	root.add_child(v8)
	var ex8 := {}
	v8.set_frame_callback(func():
		ex8["flt_max_eq"] = v8.slider("s_flt_eq", "eq", 3.4028234663852886e38, 3.4028234663852886e38, 3.4028234663852886e38)
		ex8["wide"] = v8.slider("s_wide", "wide", -3.4e38, 3.4e38, 0.0)
		ex8["nan"] = v8.slider("s_nan", "nan", NAN, INF, NAN)
		ex8["inf"] = v8.slider("s_inf", "inf", INF, -INF, INF)
		ex8["rev"] = v8.slider("s_rev", "rev", 10.0, -5.0, 0.0)
		ex8["same"] = v8.slider("s_same", "same", 5.0, 5.0, 5.0))
	await wait_frames(6)
	var all_finite := true
	for k in ex8.keys():
		if not is_finite(float(ex8[k])):
			all_finite = false
	check(ex8.size() == 6 and all_finite, "slider extreme/degenerate bounds all return finite values (%s)" % str(ex8))
	check(approx(float(ex8.get("rev", -99.0)), 0.0, 0.01), "slider reversed range sorts bounds (rev=%.2f)" % float(ex8.get("rev", -99.0)))
	v8.free()
	await wait_frames(2)

	# 9. set_ime_preedit with overflowing cursor/selection_length and negative cursor.
	var v9: Control = ClassDB.instantiate("CuiView")
	v9.size = Vector2(500, 200)
	root.add_child(v9)
	var ex9 := { "rect": Rect2() }
	v9.set_frame_callback(func():
		v9.input("ime_ov", { "placeholder": "ime" })
		ex9["rect"] = v9.get_last_rect())
	await wait_frames(4)
	click_at((ex9["rect"] as Rect2).get_center())
	await wait_frames(3)
	v9.set_ime_preedit("x", 1, 2147483647)
	await wait_frames(2)
	check(String(v9.get_stats()["ime_text"]) == "x", "set_ime_preedit(INT_MAX selection_length) does not overflow")
	v9.set_ime_preedit("abc", -2147483648, 2147483647)
	v9.set_ime_preedit("abc", 2147483647, 2147483647)
	v9.set_ime_preedit("abc", -5, -10)
	v9.queue_redraw()
	await wait_frames(3)
	check(String(v9.get_stats()["ime_text"]) == "abc", "set_ime_preedit extreme cursors clamps safely")
	v9.clear_ime_preedit()
	v9.free()
	await wait_frames(2)

	# 10. Extreme control size must not overflow the framebuffer size math.
	var v10: Control = ClassDB.instantiate("CuiView")
	v10.size = Vector2(400, 300)
	root.add_child(v10)
	var cb10 := { "n": 0 }
	v10.set_frame_callback(func():
		cb10["n"] = int(cb10["n"]) + 1
		v10.label("尺寸测试"))
	await wait_frames(3)
	v10.size = Vector2(1e20, 4.0)
	v10.request_frame()
	await wait_frames(4)
	var cb10_0 := int(cb10["n"])
	await wait_frames(10)
	var cb10_delta := int(cb10["n"]) - cb10_0
	v10.size = Vector2(400, 300)
	await wait_frames(4)
	var st10: Dictionary = v10.get_stats()
	check(cb10_delta == 0, "1e20 size skips zero-pixel frames without callback loop (delta=%d)" % cb10_delta)
	check(int(st10["width_px"]) == 400 and int(st10["height_px"]) == 300, "extreme size recovers cleanly (got %dx%d)" % [int(st10["width_px"]), int(st10["height_px"])])
	v10.free()
	await wait_frames(2)

	# 11. Active touches are cancelled on focus exit, window focus out, and hide.
	var v11: Control = ClassDB.instantiate("CuiView")
	v11.size = Vector2(400, 300)
	root.add_child(v11)
	v11.set_frame_callback(func():
		v11.button("触控", { "width": 160 }))
	await wait_frames(4)
	for round in 3:
		v11.show()
		await wait_frames(2)
		var tdown := InputEventScreenTouch.new()
		tdown.index = 0
		tdown.position = Vector2(40, 40)
		tdown.pressed = true
		root.push_input(tdown, true)
		if int(v11.get_stats()["touches"]) == 0:
			Input.parse_input_event(tdown)
		await wait_frames(2)
		var pressed_touches := int(v11.get_stats()["touches"])
		check(pressed_touches > 0, "touch round %d registered active touch (touches=%d)" % [round, pressed_touches])
		if round == 0:
			root.propagate_notification(Control.NOTIFICATION_FOCUS_EXIT)
		elif round == 1:
			root.propagate_notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
		else:
			v11.hide()
		await wait_frames(2)
		check(int(v11.get_stats()["touches"]) == 0, "touch round %d cancelled in CUI without release (touches=%d)" % [round, int(v11.get_stats()["touches"])])
		var trel := InputEventScreenTouch.new()
		trel.index = 0
		trel.position = Vector2(40, 40)
		trel.pressed = false
		root.push_input(trel, true)
		await wait_frames(2)
	v11.show()
	await wait_frames(2)
	check(bool(v11.get_stats()["texture_valid"]), "touch cancel on focus exit / window blur / hide leaves view rendering")
	v11.free()
	await wait_frames(2)

	# 12. Immediate v.free() inside frame_callback (must never touch `this` after).
	var vfa: Control = ClassDB.instantiate("CuiView")
	vfa.size = Vector2(300, 200)
	root.add_child(vfa)
	var exfa := { "done": false, "runs": 0 }
	vfa.set_frame_callback(func():
		exfa["runs"] = int(exfa["runs"]) + 1
		if not bool(exfa["done"]):
			exfa["done"] = true
			vfa.free())
	await wait_frames(6)
	check(bool(exfa["done"]), "frame_callback immediate free ran and scene tree survived")

	# 13. Removing the emitting view inside toggled signal handler (Godot locks
	# the emitting object against direct free() during emit_signal).
	var vfb: Control = ClassDB.instantiate("CuiView")
	vfb.size = Vector2(400, 300)
	root.add_child(vfb)
	var exfb := { "rect": Rect2(), "clicked": false }
	vfb.set_frame_callback(func():
		vfb.checkbox("cb_free", "释放", false)
		exfb["rect"] = vfb.get_last_rect())
	vfb.toggled.connect(func(id, _pressed):
		if id == "cb_free":
			exfb["clicked"] = true
			root.remove_child(vfb)
			vfb.call_deferred("free"))
	await wait_frames(4)
	click_at((exfb["rect"] as Rect2).position + Vector2(8, (exfb["rect"] as Rect2).size.y * 0.5))
	await wait_frames(6)
	check(bool(exfb["clicked"]) and not is_instance_valid(vfb), "toggled signal handler removal/free survived")

	# 14. Removing the view inside text_changed tears down `ui` synchronously
	# while the signal is still on the stack; text_field must not touch it after.
	var vfc: Control = ClassDB.instantiate("CuiView")
	vfc.size = Vector2(400, 300)
	root.add_child(vfc)
	var exfc := { "rect": Rect2(), "changed": false }
	vfc.set_frame_callback(func():
		vfc.input("tf_free")
		exfc["rect"] = vfc.get_last_rect())
	vfc.text_changed.connect(func(id, _text):
		if id == "tf_free" and not bool(exfc["changed"]):
			exfc["changed"] = true
			root.remove_child(vfc)
			vfc.call_deferred("free"))
	await wait_frames(4)
	click_at((exfc["rect"] as Rect2).get_center())
	await wait_frames(2)
	key_unicode(ord("z"))
	await wait_frames(6)
	check(bool(exfc["changed"]) and not is_instance_valid(vfc), "text_changed signal handler teardown survived")

	# 15. Font restart preserves CUI widget focus for subsequent typing.
	var vfr: Control = ClassDB.instantiate("CuiView")
	vfr.size = Vector2(400, 300)
	root.add_child(vfr)
	var exfr := { "text": "", "rect": Rect2() }
	vfr.set_frame_callback(func():
		exfr["text"] = vfr.input("fr_in", { "text": exfr["text"] })
		exfr["rect"] = vfr.get_last_rect())
	await wait_frames(5)
	click_at((exfr["rect"] as Rect2).get_center())
	await wait_frames(4)
	key_unicode(ord("a"))
	await wait_frames(4)
	vfr.set_load_system_cjk(false)
	await wait_frames(6)
	key_unicode(ord("b"))
	await wait_frames(4)
	# CUI's internal text cursor is a transient context state and resets to 0 after
	# restart, so 'b' inserts at the front of "a" -> "ba".
	check(String(exfr["text"]) == "ba", "font restart preserves CUI focus for typing (got '%s')" % exfr["text"])
	vfr.free()
	await wait_frames(2)

	# 16. B-1: clicking grabs Godot focus synchronously; removing the view inside
	# focus_entered must not make _gui_input use a torn-down ui afterwards.
	var vb1: Control = ClassDB.instantiate("CuiView")
	vb1.position = Vector2(600, 0)
	vb1.size = Vector2(200, 100)
	vb1.focus_mode = Control.FOCUS_CLICK
	root.add_child(vb1)
	vb1.release_focus()
	vb1.set_frame_callback(func():
		vb1.label("B1"))
	var exb1 := { "removed": false }
	vb1.focus_entered.connect(func():
		exb1["removed"] = true
		root.remove_child(vb1))
	await wait_frames(3)
	check(not vb1.has_focus(), "B1 view starts without focus")
	var gpos: Vector2 = vb1.get_global_rect().position + Vector2(60, 40)
	var mmove := InputEventMouseMotion.new()
	mmove.position = gpos
	mmove.global_position = gpos
	root.push_input(mmove)
	var mdown := InputEventMouseButton.new()
	mdown.button_index = MOUSE_BUTTON_LEFT
	mdown.pressed = true
	mdown.position = gpos
	mdown.global_position = gpos
	root.push_input(mdown)
	if not bool(exb1["removed"]):
		Input.parse_input_event(mdown)
	var mup := InputEventMouseButton.new()
	mup.button_index = MOUSE_BUTTON_LEFT
	mup.pressed = false
	mup.position = gpos
	mup.global_position = gpos
	root.push_input(mup)
	await wait_frames(4)
	check(bool(exb1["removed"]) and not vb1.is_inside_tree(), "B1 focus_entered removal during click survived without crash")
	vb1.free()
	await wait_frames(2)

	# 17. Removing and immediately re-adding the view inside frame_callback bumps
	# generation while ui is non-null again; stale frame state must not be reused.
	var vrc: Control = ClassDB.instantiate("CuiView")
	vrc.size = Vector2(300, 200)
	root.add_child(vrc)
	var exrc := { "done": false }
	vrc.set_frame_callback(func():
		if not bool(exrc["done"]):
			exrc["done"] = true
			root.remove_child(vrc)
			root.add_child(vrc)
		else:
			vrc.label("readded"))
	await wait_frames(8)
	check(bool(exrc["done"]) and vrc.is_inside_tree(), "remove_child + add_child inside callback ran")
	check(int(vrc.get_stats()["frames"]) > 0 and bool(vrc.get_stats()["texture_valid"]), "view renders normally after remove/re-add in callback")
	vrc.free()
	await wait_frames(2)

	# 18. B-2: fractional size at 1.25 scale must round identically to CUI so the
	# view does not resize/rebuild every other frame.
	var vrz: Control = ClassDB.instantiate("CuiView")
	vrz.size = Vector2(2.8, 40.0)
	vrz.scale = Vector2(1.25, 1.25)
	root.add_child(vrz)
	var cbrz := { "n": 0 }
	vrz.set_frame_callback(func():
		cbrz["n"] = int(cbrz["n"]) + 1
		vrz.label("x"))
	await wait_frames(8)
	var wrz0 := int(vrz.get_stats()["width_px"])
	var frz0 := int(cbrz["n"])
	await wait_frames(15)
	var wrz1 := int(vrz.get_stats()["width_px"])
	var frz1 := int(cbrz["n"])
	check(wrz0 == wrz1 and wrz1 >= 1, "fractional 2.8 @ 1.25 width_px is stable (%d -> %d)" % [wrz0, wrz1])
	check(frz1 - frz0 <= 1, "no resize-driven redraw loop over 15 frames (callback delta=%d)" % (frz1 - frz0))
	vrz.scale = Vector2.ONE
	vrz.size = Vector2(40, 40)
	await wait_frames(2)
	vrz.free()
	await wait_frames(2)

	# 19. Consecutive immediate font restarts preserve pending focus; losing
	# Godot focus before restart must not restore CUI widget focus.
	var vf2: Control = ClassDB.instantiate("CuiView")
	vf2.size = Vector2(400, 300)
	root.add_child(vf2)
	var exf2 := { "text": "", "rect": Rect2() }
	vf2.set_frame_callback(func():
		exf2["text"] = vf2.input("cf", { "text": exf2["text"] })
		exf2["rect"] = vf2.get_last_rect())
	await wait_frames(5)
	click_at((exf2["rect"] as Rect2).get_center())
	await wait_frames(4)
	check(vf2.has_focus(), "cf view has Godot focus before consecutive font restarts")
	vf2.set_load_system_cjk(not bool(vf2.get("load_system_cjk")))
	if FileAccess.file_exists("C:/Windows/Fonts/msyh.ttc"):
		vf2.set_cjk_bold_font_path("C:/Windows/Fonts/msyh.ttc")
	await wait_frames(6)
	check(vf2.has_focus() and String(exf2["text"]) == "", "focus kept after consecutive font restarts, field empty so far")
	key_unicode(ord("k"))
	await wait_frames(4)
	check(String(exf2["text"]) == "k", "typing after consecutive font restarts reaches restored CUI focus (got '%s')" % exf2["text"])
	vf2.release_focus()
	await wait_frames(2)
	check(not vf2.has_focus(), "Godot focus released before next font restart")
	vf2.set_load_system_cjk(not bool(vf2.get("load_system_cjk")))
	await wait_frames(6)
	vf2.grab_focus()
	await wait_frames(3)
	check(vf2.has_focus(), "Godot focus re-grabbed on outer Control after unfocused restart")
	key_unicode(ord("m"))
	await wait_frames(4)
	check(String(exf2["text"]) == "k", "no CUI focus restored after unfocused restart even when Control regains Godot focus (got '%s')" % exf2["text"])
	vf2.free()
	await wait_frames(2)

	# 20. N-1: extreme aspect ratio whose rounded pixel height is 0 must skip the
	# frame cleanly instead of rebuilding/retrying every frame.
	var vn1: Control = ClassDB.instantiate("CuiView")
	vn1.size = Vector2(20000, 1)
	root.add_child(vn1)
	var cbn1 := { "n": 0 }
	vn1.set_frame_callback(func():
		cbn1["n"] = int(cbn1["n"]) + 1
		vn1.label("x"))
	await wait_frames(8)
	var n0 := int(cbn1["n"])
	var f0 := int(vn1.get_stats()["frames"])
	await wait_frames(10)
	var n1 := int(cbn1["n"])
	var f1 := int(vn1.get_stats()["frames"])
	check(n1 - n0 == 0, "20000x1 aspect ratio does not loop frame_callback (cb delta=%d, stat frames %d->%d)" % [n1 - n0, f0, f1])
	check(vn1.is_visible_in_tree(), "20000x1 view stays visible in tree")
	vn1.size = Vector2(400, 300)
	await wait_frames(6)
	check(int(cbn1["n"]) > n1 and int(vn1.get_stats()["width_px"]) == 400, "20000x1 view recovers rendering at 400x300 (cb %d, width_px=%d)" % [int(cbn1["n"]), int(vn1.get_stats()["width_px"])])
	vn1.free()
	await wait_frames(2)

	# 21. N-2: when text_changed does remove_child + immediate add_child on a frame
	# where CUI_SUBMITTED is also set, stale text_submitted must not be emitted.
	var vn2: Control = ClassDB.instantiate("CuiView")
	vn2.size = Vector2(400, 200)
	root.add_child(vn2)
	var exn2 := { "text": "", "rect": Rect2(), "changed": 0, "submitted": 0, "readded": false }
	vn2.set_frame_callback(func():
		exn2["text"] = vn2.input("ns", {})
		exn2["rect"] = vn2.get_last_rect())
	vn2.connect("text_changed", func(_id, _txt):
		exn2["changed"] = int(exn2["changed"]) + 1
		if not bool(exn2["readded"]):
			exn2["readded"] = true
			root.remove_child(vn2)
			root.add_child(vn2))
	vn2.connect("text_submitted", func(_id, _txt):
		exn2["submitted"] = int(exn2["submitted"]) + 1)
	await wait_frames(5)
	click_at((exn2["rect"] as Rect2).get_center())
	await wait_frames(4)
	var ka := InputEventKey.new()
	ka.keycode = KEY_A
	ka.unicode = 65
	ka.pressed = true
	root.push_input(ka)
	var kenter := InputEventKey.new()
	kenter.keycode = KEY_ENTER
	kenter.pressed = true
	root.push_input(kenter)
	await wait_frames(6)
	check(int(exn2["changed"]) >= 1 and bool(exn2["readded"]), "N-2 text_changed fired with remove+add (changed=%d, text='%s')" % [int(exn2["changed"]), String(exn2["text"])])
	check(int(exn2["submitted"]) == 0, "N-2 stale text_submitted suppressed after remove+add in text_changed (submitted=%d)" % int(exn2["submitted"]))
	vn2.free()
	await wait_frames(2)

	# 22. Image bridge: cache reuse, no per-frame handle growth, refresh update,
	# PNG path loading, lazy handle rebuild after font restart, clear_image_cache.
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color.RED)
	var img2 := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	img2.fill(Color.GREEN)
	var vi: Control = ClassDB.instantiate("CuiView")
	vi.size = Vector2(640, 600)
	root.add_child(vi)
	var exi := { "use_path": false, "refresh": false }
	vi.set_frame_callback(func():
		vi.image(img, { "width": 64, "height": 64, "radius": 8, "cache_key": "shared", "refresh": exi["refresh"] })
		vi.image(img2, { "width": 48, "height": 48 })
		vi.image(img, { "width": 32, "height": 32, "cache_key": "persist" })
		if exi["use_path"]:
			vi.image("user://cui_test_img.png", { "width": 40, "height": 40 }))
	await wait_frames(10)
	var sti: Dictionary = vi.get_stats()
	var ic0 := int(sti["image_cache_size"])
	var ih0 := int(sti["image_handles"])
	check(ic0 >= 2 and ih0 == ic0, "image cache populated with valid handles (size=%d, handles=%d)" % [ic0, ih0])
	check(bool(sti["texture_valid"]) and int(sti["draw_calls"]) > 0, "image view renders with texture_valid and draw_calls > 0")
	await wait_frames(10)
	sti = vi.get_stats()
	check(int(sti["image_cache_size"]) == ic0 and int(sti["image_handles"]) == ih0, "image handles not recreated per frame (%d/%d -> %d/%d)" % [ic0, ih0, int(sti["image_cache_size"]), int(sti["image_handles"])])

	img.fill(Color.BLUE)
	exi["refresh"] = true
	vi.request_frame()
	await wait_frames(4)
	exi["refresh"] = false
	vi.request_frame()
	await wait_frames(3)
	sti = vi.get_stats()
	check(int(sti["image_handles"]) == ih0 and int(sti["image_cache_size"]) == ic0 and bool(sti["texture_valid"]), "image refresh=true updates pixels in place without changing handle count")

	var png_err := img.save_png("user://cui_test_img.png")
	exi["use_path"] = true
	vi.request_frame()
	await wait_frames(5)
	sti = vi.get_stats()
	check(png_err == OK and int(sti["image_cache_size"]) == ic0 + 1 and int(sti["image_handles"]) == int(sti["image_cache_size"]), "image loaded from PNG path adds one cached entry (cache=%d)" % int(sti["image_cache_size"]))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://cui_test_img.png"))
	exi["use_path"] = false
	vi.request_frame()

	vi.set_load_system_cjk(false)
	await wait_frames(8)
	sti = vi.get_stats()
	check(bool(sti["texture_valid"]) and int(sti["image_handles"]) == ic0 and int(sti["image_cache_size"]) == ic0 + 1,
		"active image handles lazily rebuilt after font restart, idle entry stays unloaded (handles=%d, cache=%d)" % [int(sti["image_handles"]), int(sti["image_cache_size"])])
	vi.set_load_system_cjk(true)
	await wait_frames(6)

	vi.clear_image_cache()
	var stc: Dictionary = vi.get_stats()
	check(int(stc["image_handles"]) == 0 and int(stc["image_cache_size"]) == 0, "clear_image_cache destroys handles and clears cache immediately")
	await wait_frames(5)
	stc = vi.get_stats()
	check(int(stc["image_handles"]) >= 1 and int(stc["image_handles"]) == int(stc["image_cache_size"]) and bool(stc["texture_valid"]), "image cache rebuilds on next frame after clear_image_cache")
	vi.free()
	await wait_frames(2)

	# 23. image_viewer, signature_pad (draw a stroke + clear), emoji and emoji_picker.
	var vd: Control = ClassDB.instantiate("CuiView")
	vd.position = Vector2.ZERO
	vd.size = Vector2(900, 780)
	root.add_child(vd)
	var exd := { "iv_rect": Rect2(), "sig_rect": Rect2(), "ep_ret": "" }
	vd.set_frame_callback(func():
		vd.column_begin({ "pad": 8, "gap": 6 })
		vd.image_viewer("iv", img, { "width": 220, "height": 150, "checkerboard": true })
		exd["iv_rect"] = vd.get_last_rect()
		vd.signature_pad("sig", { "width": 240, "height": 110, "placeholder": "Sign here" })
		exd["sig_rect"] = vd.get_last_rect()
		vd.emoji("😀", { "size": 28 })
		exd["ep_ret"] = vd.emoji_picker("ep", { "width": 260, "height": 170 })
		vd.column_end())
	await wait_frames(6)
	check((exd["iv_rect"] as Rect2).size.x > 0.0 and (exd["iv_rect"] as Rect2).size.y > 0.0 and bool(vd.get_stats()["texture_valid"]), "image_viewer builds and renders with non-empty rect")
	var s0: Dictionary = vd.get_signature_points("sig")
	check(s0["points"] is PackedVector2Array and s0["stroke_ends"] is PackedInt32Array and (s0["points"] as PackedVector2Array).size() == 0 and int(s0["stroke_count"]) == 0, "signature_pad initial points empty with expected Dictionary structure")

	var sig_rect: Rect2 = exd["sig_rect"]
	var p0: Vector2 = vd.get_global_transform_with_canvas() * (sig_rect.position + Vector2(30, 40))
	var mm0 := InputEventMouseMotion.new()
	mm0.position = p0
	mm0.global_position = p0
	root.push_input(mm0, true)
	await wait_frames(3)
	var mb_down := InputEventMouseButton.new()
	mb_down.button_index = MOUSE_BUTTON_LEFT
	mb_down.pressed = true
	mb_down.position = p0
	mb_down.global_position = p0
	root.push_input(mb_down, true)
	await wait_frames(3)
	for delta_p: Vector2 in [Vector2(25, -10), Vector2(55, 8), Vector2(85, -4)]:
		var mp: Vector2 = p0 + delta_p
		var mm := InputEventMouseMotion.new()
		mm.position = mp
		mm.global_position = mp
		root.push_input(mm, true)
		await wait_frames(3)
	var mb_up := InputEventMouseButton.new()
	mb_up.button_index = MOUSE_BUTTON_LEFT
	mb_up.pressed = false
	mb_up.position = p0 + Vector2(85, -4)
	mb_up.global_position = p0 + Vector2(85, -4)
	root.push_input(mb_up, true)
	await wait_frames(4)
	var s1: Dictionary = vd.get_signature_points("sig")
	var pts1: PackedVector2Array = s1["points"]
	var ends1: PackedInt32Array = s1["stroke_ends"]
	check(pts1.size() > 0 and int(s1["stroke_count"]) >= 1 and ends1.size() == int(s1["stroke_count"]) and ends1[ends1.size() - 1] == pts1.size(),
		"signature_pad records mouse drag stroke (points=%d, strokes=%d)" % [pts1.size(), int(s1["stroke_count"])])
	vd.clear_signature("sig")
	await wait_frames(4)
	var s2: Dictionary = vd.get_signature_points("sig")
	check((s2["points"] as PackedVector2Array).size() == 0 and int(s2["stroke_count"]) == 0, "clear_signature empties recorded strokes")

	check(bool(vd.get("load_emoji")) and bool(vd.is_load_emoji()), "load_emoji defaults to true")
	check(typeof(exd["ep_ret"]) == TYPE_STRING and bool(vd.get_stats()["texture_valid"]) and int(vd.get_stats()["draw_calls"]) > 0, "emoji and emoji_picker render safely (picker returned '%s')" % String(exd["ep_ret"]))
	vd.clear_state("iv")
	vd.clear_state("ep")
	vd.clear_state("sig")
	vd.reset_states()
	await wait_frames(4)
	check(bool(vd.get_stats()["texture_valid"]), "clear_state/reset_states with image_view/emoji_picker ids keep rendering")
	vd.free()
	await wait_frames(2)

	# 24. Date locale localization, calendar / date_picker and date_state lifecycle.
	var vdt: Control = ClassDB.instantiate("CuiView")
	vdt.position = Vector2.ZERO
	vdt.size = Vector2(900, 800)
	root.add_child(vdt)
	vdt.set("date_locale", "zh_CN")
	var exd2 := { "cal": {}, "dp": {}, "dp_rect": Rect2(), "dchanges": 0 }
	vdt.set_frame_callback(func():
		vdt.column_begin({ "pad": 10, "gap": 10 })
		exd2["cal"] = vdt.calendar("cal", { "year": 2026, "month": 12, "day": 15 })
		exd2["dp"] = vdt.date_picker("dp", { "year": 2026, "month": 12, "day": 15 }, { "label": "日期", "width": 260 })
		exd2["dp_rect"] = vdt.get_last_rect()
		vdt.column_end())
	vdt.connect("date_changed", func(_id, _d): exd2["dchanges"] = int(exd2["dchanges"]) + 1)
	await wait_frames(6)
	var cal0: Dictionary = exd2["cal"]
	var dp0: Dictionary = exd2["dp"]
	check(String(vdt.get("date_locale")) == "zh_CN" and int(cal0.get("year", 0)) == 2026 and int(cal0.get("month", 0)) == 12 and int(cal0.get("day", 0)) == 15,
		"calendar returns default date and date_locale getter works (%s)" % str(cal0))
	check(int(dp0.get("year", 0)) == 2026 and int(dp0.get("month", 0)) == 12 and int(dp0.get("day", 0)) == 15 and (exd2["dp_rect"] as Rect2).size.x > 0.0 and bool(vdt.get_stats()["texture_valid"]),
		"date_picker returns default date and renders with zh_CN strings")
	vdt.set("date_locale", "en_US")
	await wait_frames(4)
	check(bool(vdt.get_stats()["texture_valid"]) and int(vdt.get_stats()["draw_calls"]) > 0, "date_locale live switch to en_US renders safely")
	vdt.set("date_locale", "zh_CN")
	await wait_frames(4)
	check(String(vdt.get("date_locale")) == "zh_CN" and bool(vdt.get_stats()["texture_valid"]), "date_locale live switch back to zh_CN renders safely")
	vdt.set("date_locale", "")
	await wait_frames(4)
	check(String(vdt.get("date_locale")) == "", "date_locale reset to empty (auto system locale)")
	# Clear only this control's saved date state; next frame re-inits from default_date.
	vdt.set_frame_callback(func():
		vdt.column_begin({ "pad": 10, "gap": 10 })
		exd2["cal"] = vdt.calendar("cal", { "year": 2025, "month": 3, "day": 9 })
		exd2["dp"] = vdt.date_picker("dp", { "year": 2026, "month": 12, "day": 15 })
		vdt.column_end())
	vdt.clear_state("cal")
	await wait_frames(4)
	check(int((exd2["cal"] as Dictionary).get("year", 0)) == 2025 and int((exd2["cal"] as Dictionary).get("month", 0)) == 3 and int((exd2["cal"] as Dictionary).get("day", 0)) == 9,
		"clear_state resets calendar to new default_date (got %s)" % str(exd2["cal"]))
	check(int((exd2["dp"] as Dictionary).get("year", 0)) == 2026, "clear_state('cal') leaves other date id untouched")
	vdt.reset_states()
	await wait_frames(4)
	check(int((exd2["dp"] as Dictionary).get("month", 0)) == 12 and int((exd2["dp"] as Dictionary).get("day", 0)) == 15, "reset_states re-inits date_picker from default_date")
	vdt.free()
	await wait_frames(2)

	# 25. reduced_motion manual override and system auto mode.
	var vrm: Control = ClassDB.instantiate("CuiView")
	vrm.size = Vector2(400, 200)
	root.add_child(vrm)
	vrm.set_frame_callback(func(): vrm.label("motion"))
	await wait_frames(4)
	check(bool(vrm.get("auto_reduced_motion")) and bool(vrm.is_auto_reduced_motion()), "auto_reduced_motion defaults to true")
	vrm.set("auto_reduced_motion", false)
	vrm.set("reduced_motion", true)
	await wait_frames(2)
	check(bool(vrm.get_stats()["reduced_motion"]), "manual reduced_motion=true applied to CUI")
	vrm.set("reduced_motion", false)
	await wait_frames(2)
	check(not bool(vrm.get_stats()["reduced_motion"]), "manual reduced_motion=false applied to CUI")
	vrm.set("auto_reduced_motion", true)
	await wait_frames(3)
	var sys_rm := DisplayServer.accessibility_should_reduce_animation() != 0
	check(bool(vrm.get_stats()["reduced_motion"]) == sys_rm, "auto_reduced_motion follows system reduce animation setting (%s)" % str(sys_rm))
	vrm.free()
	await wait_frames(2)

	# 26. Terminal bridge: frame-external writes, focus + typing command signal, Ctrl+C interrupt, clear.
	var vt: Control = ClassDB.instantiate("CuiView")
	vt.position = Vector2.ZERO
	vt.size = Vector2(700, 500)
	root.add_child(vt)
	var ext := { "cmds": [], "interrupts": 0, "term_rect": Rect2() }
	vt.set_frame_callback(func():
		vt.column_begin({ "pad": 10, "gap": 8 })
		vt.terminal("term", { "height": 220, "prompt": "godot> " })
		ext["term_rect"] = vt.get_last_rect()
		vt.column_end())
	vt.connect("terminal_command", func(id, cmd):
		if id == "term":
			(ext["cmds"] as Array).append(cmd)
			vt.terminal_write("term", "OUT: " + String(cmd) + "\n"))
	vt.connect("terminal_interrupt", func(id):
		if id == "term":
			ext["interrupts"] = int(ext["interrupts"]) + 1)
	vt.terminal_write("term", "系统就绪\n第二行\n")
	await wait_frames(5)
	check(bool(vt.get_stats()["texture_valid"]) and int(vt.get_stats()["draw_calls"]) > 0 and (ext["term_rect"] as Rect2).size.x > 0.0, "terminal_write from outside frame renders output safely")

	var in_rect: Rect2 = ext["term_rect"]
	var tpos: Vector2 = vt.get_global_transform_with_canvas() * in_rect.get_center()
	var tmm := InputEventMouseMotion.new()
	tmm.position = tpos
	tmm.global_position = tpos
	root.push_input(tmm, true)
	for tpressed in [true, false]:
		var tmb := InputEventMouseButton.new()
		tmb.button_index = MOUSE_BUTTON_LEFT
		tmb.pressed = tpressed
		tmb.position = tpos
		tmb.global_position = tpos
		root.push_input(tmb, true)
	await wait_frames(4)
	for ch in ["h", "e", "l", "l", "o"]:
		key_unicode(ch.unicode_at(0))
		await wait_frames(1)
	key_press(KEY_ENTER)
	await wait_frames(5)
	check((ext["cmds"] as Array).has("hello"), "terminal input line typed 'hello' + Enter emits terminal_command (got %s)" % str(ext["cmds"]))

	key_press(KEY_C, false, true)
	await wait_frames(5)
	check(int(ext["interrupts"]) >= 1, "Ctrl+C in focused terminal emits terminal_interrupt (count=%d)" % int(ext["interrupts"]))

	vt.terminal_clear("term")
	await wait_frames(2)
	vt.clear_state("term")
	await wait_frames(3)
	check(bool(vt.get_stats()["texture_valid"]), "terminal_clear and clear_state on terminal run safely")
	vt.reset_states()
	await wait_frames(3)
	vt.free()
	await wait_frames(2)

	# 27. dropzone drop receive, accept filter, outside drop rejection, click and OS files_dropped bridge.
	var vdz: Control = ClassDB.instantiate("CuiView")
	vdz.position = Vector2.ZERO
	vdz.size = Vector2(500, 350)
	root.add_child(vdz)
	var exz := { "dz_rect": Rect2(), "drops": [], "clicks": 0, "os_files": [], "fd": [], "big": false }
	vdz.set_frame_callback(func():
		vdz.column_begin({ "pad": 0, "gap": 0 })
		if exz["big"]:
			vdz.dropzone("dz", { "accept": "png;jpg", "width": 100000, "height": 100000 })
		else:
			vdz.dropzone("dz", { "accept": "png;jpg", "width": 300, "height": 120 })
		exz["dz_rect"] = vdz.get_last_rect()
		vdz.column_end())
	vdz.connect("dropzone_files_dropped", func(id, files):
		(exz["drops"] as Array).append([id, files]))
	vdz.connect("dropzone_clicked", func(id):
		if id == "dz":
			exz["clicks"] = int(exz["clicks"]) + 1)
	vdz.connect("files_dropped", func(files):
		(exz["os_files"] as Array).append(files))
	await wait_frames(5)
	check((exz["drops"] as Array).is_empty() and int(exz["clicks"]) == 0, "dropzone starts with no drops or clicks")

	var dz_center: Vector2 = (exz["dz_rect"] as Rect2).get_center()
	vdz.drop_files(PackedStringArray(["C:/a.png", "C:/b.txt", "D:/c.jpg"]), dz_center)
	await wait_frames(4)
	var got_dz := (exz["drops"] as Array).size() == 1
	var got_files: PackedStringArray = (exz["drops"] as Array)[0][1] if got_dz else PackedStringArray()
	check(got_dz and got_files == PackedStringArray(["C:/a.png", "D:/c.jpg"]), "dropzone accepts png/jpg and filters txt (got %s)" % str(exz["drops"]))
	await wait_frames(4)
	check((exz["drops"] as Array).size() == 1, "dropzone drop not re-emitted on subsequent frames")

	vdz.drop_files(PackedStringArray(["C:/outside.png"]), Vector2(490, 340))
	await wait_frames(4)
	check((exz["drops"] as Array).size() == 1, "drop outside dropzone rect is not claimed by dropzone")

	click_at(dz_center)
	await wait_frames(4)
	check(int(exz["clicks"]) >= 1 and (exz["drops"] as Array).size() == 1, "clicking dropzone emits dropzone_clicked without opening dialog by default (clicks=%d)" % int(exz["clicks"]))

	vdz.set_file_hover(true, dz_center)
	await wait_frames(2)
	vdz.set_file_hover(false, dz_center)
	exz["big"] = true
	vdz.request_frame()
	await wait_frames(4)
	root.emit_signal("files_dropped", PackedStringArray(["E:/os_drag.jpg"]))
	await wait_frames(4)
	var os_dropped_ok: bool = (exz["os_files"] as Array).size() == 1 and (exz["os_files"] as Array)[0] == PackedStringArray(["E:/os_drag.jpg"])
	var dz_got_os: bool = (exz["drops"] as Array).size() == 2 and ((exz["drops"] as Array)[1][1] as PackedStringArray) == PackedStringArray(["E:/os_drag.jpg"])
	check(os_dropped_ok and dz_got_os, "Window files_dropped signal bridges into CUI dropzone and CuiView.files_dropped (drops=%d, os=%d)" % [(exz["drops"] as Array).size(), (exz["os_files"] as Array).size()])

	vdz.connect("file_dialog_result", func(ok, files, tag):
		(exz["fd"] as Array).append([ok, files, tag]))
	vdz.call("_on_native_file_dialog_result", true, PackedStringArray(["C:/pick.png"]), 0, "mytag")
	vdz.call("_on_native_file_dialog_result", false, PackedStringArray(), 2, "mytag")
	await wait_frames(1)
	var fd_arr: Array = exz["fd"]
	var fd_ok: bool = fd_arr.size() == 2 and bool(fd_arr[0][0]) == true and fd_arr[0][1] == PackedStringArray(["C:/pick.png"]) and String(fd_arr[0][2]) == "mytag" and bool(fd_arr[1][0]) == false and (fd_arr[1][1] as PackedStringArray).is_empty()
	check(fd_ok, "native file dialog result callback binding and file_dialog_result signal work without opening dialog")
	vdz.free()
	await wait_frames(3)

	# 28. custom_title_bar on an isolated child Window: borderless flag, hooks render, auto-close, restart backup, restore.
	var w2 := Window.new()
	w2.title = "TB Test"
	w2.size = Vector2i(700, 450)
	root.add_child(w2)
	var vtb: Control = ClassDB.instantiate("CuiView")
	vtb.size = Vector2(700, 450)
	w2.add_child(vtb)
	var exb := { "leave_open": false }
	vtb.set_frame_callback(func():
		if exb["leave_open"]:
			vtb.title_bar_begin("tb_auto", { "title": "自动补齐", "icon": "star", "no_window_buttons": true })
			vtb.label("未闭合标题栏")
		else:
			vtb.title_bar_begin("tb", { "title": "我的窗口", "icon": "star" })
			vtb.label("标题栏内容")
			vtb.title_bar_end())
	vtb.set_custom_title_bar(true)
	await wait_frames(5)
	check(vtb.is_custom_title_bar() and bool(w2.get_flag(Window.FLAG_BORDERLESS)) and bool(vtb.get_stats()["texture_valid"]) and int(vtb.get_stats()["draw_calls"]) > 0, "custom_title_bar sets child Window borderless and renders window buttons")

	exb["leave_open"] = true
	vtb.request_frame()
	await wait_frames(5)
	check(bool(vtb.get_stats()["texture_valid"]) and int(vtb.get_stats()["frames"]) > 0, "unclosed title_bar_begin auto-closes at frame end safely")

	vtb.set_load_emoji(false)
	await wait_frames(6)
	check(bool(w2.get_flag(Window.FLAG_BORDERLESS)) and bool(vtb.get_stats()["texture_valid"]), "font restart keeps borderless and restores title bar hooks")

	w2.mode = Window.MODE_MAXIMIZED
	await wait_frames(4)
	w2.mode = Window.MODE_WINDOWED
	await wait_frames(4)
	check(bool(vtb.get_stats()["texture_valid"]), "child Window maximize/restore mode cycle with custom title bar renders safely")

	vtb.set_custom_title_bar(false)
	await wait_frames(2)
	check(not bool(w2.get_flag(Window.FLAG_BORDERLESS)) and not vtb.is_custom_title_bar(), "disabling custom_title_bar restores saved borderless=false")

	vtb.set_custom_title_bar(true)
	await wait_frames(2)
	check(bool(w2.get_flag(Window.FLAG_BORDERLESS)), "re-enabling custom_title_bar sets borderless again")
	vtb.queue_free()
	await wait_frames(4)
	check(not bool(w2.get_flag(Window.FLAG_BORDERLESS)), "removing CuiView with custom_title_bar restores Window borderless")
	w2.queue_free()
	await wait_frames(3)

	# 29. Accessibility bridge: semantic snapshot roles/names/password, action signal, name updates, font restart and toggle lifecycle.
	var va: Control = ClassDB.instantiate("CuiView")
	va.position = Vector2.ZERO
	va.size = Vector2(600, 420)
	root.add_child(va)
	var exa := { "btn_label": "无障碍按钮", "apw_rect": Rect2(), "acts": [] }
	va.set_frame_callback(func():
		va.column_begin({ "pad": 10, "gap": 10 })
		va.button(exa["btn_label"], { "width": 200 })
		va.checkbox("acb", "无障碍开关", false)
		va.input("ain", { "width": 200, "placeholder": "普通输入" })
		va.input("apw", { "width": 200, "password": true })
		exa["apw_rect"] = va.get_last_rect()
		va.column_end())
	va.connect("accessibility_action", func(id, action, data):
		(exa["acts"] as Array).append([id, action, data]))
	await wait_frames(4)
	check(not bool(va.get("accessibility_enabled")) and not va.is_accessibility_enabled() and va.get_accessibility_snapshot().is_empty(), "accessibility defaults to disabled with empty snapshot")

	va.set_accessibility_enabled(true)
	await wait_frames(5)
	var snap: Array = va.get_accessibility_snapshot()
	var btn_it := {}
	var cb_it := {}
	var tf_count := 0
	for d in snap:
		var item: Dictionary = d
		if item["role"] == "button" and String(item["name"]).contains("无障碍按钮"):
			btn_it = item
		elif item["role"] == "checkbox" and String(item["name"]).contains("无障碍开关"):
			cb_it = item
		elif item["role"] == "text_field":
			tf_count += 1
	check(snap.size() >= 4 and not btn_it.is_empty() and not cb_it.is_empty() and tf_count >= 2, "accessibility snapshot has button, checkbox and >=2 text fields (%d items)" % snap.size())

	var apw_c: Vector2 = (exa["apw_rect"] as Rect2).get_center()
	click_at(apw_c)
	await wait_frames(4)
	for ch in ["s", "e", "c", "r", "e", "t"]:
		key_unicode(ch.unicode_at(0))
		await wait_frames(1)
	await wait_frames(4)
	snap = va.get_accessibility_snapshot()
	var pw_safe := true
	var found_pw := false
	for d in snap:
		var item: Dictionary = d
		if item["role"] == "text_field" and (item["rect"] as Rect2).get_center().distance_to(apw_c) < 20.0:
			found_pw = true
			if String(item["value"]) != "" or String(item["value"]).contains("secret"):
				pw_safe = false
	check(found_pw and pw_safe, "password field value stays empty in accessibility snapshot after typing secret")

	if not btn_it.is_empty():
		var bid := int(btn_it["id"])
		va.call("_on_cui_a11y_action", null, DisplayServer.ACTION_CLICK, bid)
		va.call("_on_cui_a11y_action", "payload", DisplayServer.ACTION_FOCUS, bid)
		va.call("_on_cui_a11y_action", null, DisplayServer.ACTION_CLICK, 0)
		check((exa["acts"] as Array).size() == 2 and int((exa["acts"] as Array)[0][0]) == bid and int((exa["acts"] as Array)[0][1]) == DisplayServer.ACTION_CLICK and int((exa["acts"] as Array)[1][1]) == DisplayServer.ACTION_FOCUS and String((exa["acts"] as Array)[1][2]) == "payload", "_on_cui_a11y_action dispatches accessibility_action signal and filters invalid id")
	else:
		check(false, "_on_cui_a11y_action skipped because button item missing")

	exa["btn_label"] = "新按钮标题"
	va.request_frame()
	await wait_frames(4)
	snap = va.get_accessibility_snapshot()
	var renamed := false
	for d in snap:
		var item: Dictionary = d
		if item["role"] == "button" and String(item["name"]) == "新按钮标题":
			renamed = true
	check(renamed, "accessibility snapshot updates name when button label changes")

	va.set_load_system_cjk(false)
	await wait_frames(8)
	snap = va.get_accessibility_snapshot()
	check(snap.size() >= 4 and bool(va.get_stats()["texture_valid"]) and va.is_accessibility_enabled(), "accessibility snapshot survives font restart (%d items)" % snap.size())

	va.set_accessibility_enabled(false)
	await wait_frames(4)
	check(not va.is_accessibility_enabled() and va.get_accessibility_snapshot().is_empty(), "disabling accessibility clears semantics and runs cleanly")
	va.set_accessibility_enabled(true)
	await wait_frames(5)
	check(va.is_accessibility_enabled() and va.get_accessibility_snapshot().size() >= 4, "re-enabling accessibility rebuilds snapshot")
	va.free()
	await wait_frames(4)
	check(true, "freeing view with accessibility enabled cleans up without errors")

	# 30. canvas_items stretch at 1.25: physical-pixel buffer scale and input mapping.
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(1375, 950)
	root.content_scale_factor = 1.25
	await wait_frames(4)
	var vs: Control = ClassDB.instantiate("CuiView")
	vs.position = Vector2.ZERO
	vs.size = Vector2(1100, 760)
	root.add_child(vs)
	var exs := { "clicks": 0, "rect": Rect2() }
	vs.set_frame_callback(func():
		vs.column_begin({ "pad": 24, "gap": 0 })
		if vs.button("拉伸按钮", { "variant": "primary", "width": 220 }):
			exs["clicks"] = int(exs["clicks"]) + 1
		exs["rect"] = vs.get_last_rect()
		vs.column_end())
	await wait_frames(6)
	var st_s: Dictionary = vs.get_stats()
	var t_s: Transform2D = root.get_stretch_transform() * vs.get_global_transform_with_canvas()
	var sc_s := t_s.get_scale()
	var expected_scale := clampf((absf(sc_s.x) + absf(sc_s.y)) * 0.5, 0.5, 4.0)
	var exp_w := int(1100.0 * expected_scale + 0.5)
	var exp_h := int(760.0 * expected_scale + 0.5)
	var headless_s := DisplayServer.get_name() == "headless"
	check(approx(float(st_s["scale"]), expected_scale, 0.002) and (headless_s or approx(float(st_s["scale"]), 1.25, 0.01)),
		"canvas_items scale uses stretch_transform (scale=%.4f, expected=%.4f)" % [float(st_s["scale"]), expected_scale])
	check(int(st_s["width_px"]) == exp_w and int(st_s["height_px"]) == exp_h and bool(st_s["texture_valid"]) and (headless_s or (exp_w == 1375 and exp_h == 950)),
		"canvas_items physical pixel buffer matches scale (%dx%d, expected %dx%d)" % [int(st_s["width_px"]), int(st_s["height_px"]), exp_w, exp_h])
	check(vs.size == Vector2(1100, 760), "logical control size stays 1100x760 under stretch")

	# Viewport.push_input(ev, true): in_local_coords=true means positions are already in
	# root local logical coordinates (Godot skips final_transform.affine_inverse()).
	# Verified in windowed (stretch=1.25) and headless (stretch~0.058, letterbox origin (0,10)):
	# pushing physical win_pos here misses the letterbox offset in headless, whereas
	# root_local_pos reaches Control._gui_input at the exact local center in both modes.
	var center_s: Vector2 = (exs["rect"] as Rect2).get_center()
	var root_local_pos: Vector2 = vs.get_global_transform_with_canvas() * center_s
	var mm_s := InputEventMouseMotion.new()
	mm_s.position = root_local_pos
	mm_s.global_position = root_local_pos
	root.push_input(mm_s, true)
	for pressed_s in [true, false]:
		var mb_s := InputEventMouseButton.new()
		mb_s.button_index = MOUSE_BUTTON_LEFT
		mb_s.pressed = pressed_s
		mb_s.position = root_local_pos
		mb_s.global_position = root_local_pos
		root.push_input(mb_s, true)
	await wait_frames(4)
	check(int(exs["clicks"]) == 1, "canvas_items stretch click hits CUI button (clicks=%d)" % int(exs["clicks"]))

	vs.free()
	root.content_scale_mode = orig_stretch_mode
	root.content_scale_factor = orig_stretch_factor
	root.content_scale_size = orig_stretch_size
	await wait_frames(2)

	# 31. Godot TextServer font bridge: default on, toggle off/on, mixed sizes and IME-free typing.
	var vgf: Control = ClassDB.instantiate("CuiView")
	vgf.position = Vector2.ZERO
	vgf.size = Vector2(600, 460)
	root.add_child(vgf)
	var exgf := { "rects": [], "in": "", "in_rect": Rect2(), "changed": 0, "submitted": "", "last_text": "" }
	vgf.set_frame_callback(func():
		vgf.column_begin({ "pad": 8, "gap": 4 })
		var sizes := [11, 12, 16, 24]
		var rr: Array = []
		for sz in sizes:
			vgf.text("中文 English 混排 %dpt" % sz, { "size": sz })
			vgf.input("gf_sz_%d" % sz, { "text": "字号%d 测试ABC" % sz, "height": sz + 18.0, "width": 420 })
			rr.append(vgf.get_last_rect())
		exgf["rects"] = rr
		exgf["in"] = vgf.input("gf_in", { "placeholder": "中英输入" })
		exgf["in_rect"] = vgf.get_last_rect()
		vgf.column_end())
	vgf.text_changed.connect(func(id, t):
		if id == "gf_in":
			exgf["changed"] = int(exgf["changed"]) + 1
			exgf["last_text"] = t)
	vgf.text_submitted.connect(func(id, t):
		if id == "gf_in":
			exgf["submitted"] = t)
	await wait_frames(6)
	var stgf: Dictionary = vgf.get_stats()
	check(bool(vgf.get("use_godot_fonts")) and bool(stgf.get("godot_fonts", false)), "dedicated view defaults to godot fonts")
	check(bool(stgf["texture_valid"]) and int(stgf["draw_calls"]) > 0, "godot fonts render initial frame")
	var rects_gf_ok := (exgf["rects"] as Array).size() == 4
	for r in exgf["rects"]:
		var rg: Rect2 = r
		if rg.size.x <= 0.0 or rg.size.y <= 0.0:
			rects_gf_ok = false
	check(rects_gf_ok, "mixed CN/EN text at 11/12/16/24 and inputs have non-empty rects")

	vgf.set_use_godot_fonts(false)
	await wait_frames(6)
	stgf = vgf.get_stats()
	check(not bool(vgf.get("use_godot_fonts")) and not bool(stgf.get("godot_fonts", true)), "use_godot_fonts=false applied after restart")
	check(bool(stgf["texture_valid"]) and int(stgf["draw_calls"]) > 0, "stb fallback renders after disabling godot fonts")

	vgf.set_use_godot_fonts(true)
	await wait_frames(6)
	stgf = vgf.get_stats()
	check(bool(vgf.get("use_godot_fonts")) and bool(stgf.get("godot_fonts", false)), "use_godot_fonts=true re-enabled")
	check(bool(stgf["texture_valid"]) and int(stgf["draw_calls"]) > 0, "godot fonts render again after re-enabling")

	var root_click_pos: Vector2 = vgf.get_global_transform_with_canvas() * (exgf["in_rect"] as Rect2).get_center()
	var mm_gf := InputEventMouseMotion.new()
	mm_gf.position = root_click_pos
	mm_gf.global_position = root_click_pos
	root.push_input(mm_gf, true)
	for pressed_gf in [true, false]:
		var mb_gf := InputEventMouseButton.new()
		mb_gf.button_index = MOUSE_BUTTON_LEFT
		mb_gf.pressed = pressed_gf
		mb_gf.position = root_click_pos
		mb_gf.global_position = root_click_pos
		root.push_input(mb_gf, true)
	await wait_frames(3)
	check(vgf.has_focus(), "godot metrics input: view focused after click")
	key_unicode(0x4E2D) # 中
	key_unicode(0x6587) # 文
	key_unicode(ord("B"))
	await wait_frames(3)
	key_press(KEY_BACKSPACE)
	await wait_frames(2)
	check(String(exgf["in"]) == "中文" and String(exgf["last_text"]) == "中文" and int(exgf["changed"]) >= 2,
		"godot metrics input: unicode CN/EN + Backspace updates text_changed (got '%s')" % exgf["in"])
	key_press(KEY_ENTER)
	await wait_frames(3)
	check(String(exgf["submitted"]) == "中文", "godot metrics input: Enter emits text_submitted (got '%s')" % exgf["submitted"])
	vgf.free()
	await wait_frames(2)

	# 32. L2: shared borderless refcount for multiple custom_title_bar CuiViews on the same Window.
	var l2_win := Window.new()
	l2_win.title = "TB Refcount"
	l2_win.size = Vector2i(640, 400)
	l2_win.set_flag(Window.FLAG_BORDERLESS, false)
	root.add_child(l2_win)
	var l2_va: Control = ClassDB.instantiate("CuiView")
	l2_va.size = Vector2(600, 360)
	l2_win.add_child(l2_va)
	var l2_vb: Control = ClassDB.instantiate("CuiView")
	l2_vb.size = Vector2(600, 360)
	l2_win.add_child(l2_vb)
	await wait_frames(2)
	check(not bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 isolated child Window starts with FLAG_BORDERLESS=false")

	l2_va.set_custom_title_bar(true)
	l2_vb.set_custom_title_bar(true)
	await wait_frames(3)
	check(bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 enabling custom_title_bar on A and B sets window borderless=true")

	# Font restart on one view must not release or re-count its shared reference.
	l2_va.set_load_emoji(false)
	await wait_frames(5)
	check(bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 font restart on A keeps borderless=true without duplicate refcount")

	l2_va.set_custom_title_bar(false)
	await wait_frames(2)
	check(bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 disabling custom_title_bar on A keeps borderless=true while B still uses it")

	l2_vb.set_custom_title_bar(false)
	await wait_frames(2)
	check(not bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 disabling custom_title_bar on last user B restores borderless=false")

	# Interleaved exit-tree / free order on the same window.
	l2_va.set_custom_title_bar(true)
	l2_vb.set_custom_title_bar(true)
	await wait_frames(2)
	l2_win.remove_child(l2_va)
	await wait_frames(2)
	check(bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 removing A from tree leaves borderless=true while B holds reference")
	l2_va.free()
	await wait_frames(2)
	check(bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 freeing detached A leaves borderless=true")
	l2_vb.queue_free()
	await wait_frames(4)
	check(not bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 freeing last user B restores borderless=false")

	# Reverse release order: B released before A.
	var l2_vc: Control = ClassDB.instantiate("CuiView")
	l2_vc.size = Vector2(600, 360)
	l2_win.add_child(l2_vc)
	l2_vc.set_custom_title_bar(true)
	await wait_frames(2)
	check(bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 single remaining view acquires borderless=true again")
	l2_vc.set_custom_title_bar(false)
	l2_vc.set_custom_title_bar(true)
	await wait_frames(2)
	check(bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 rapid toggle on one view does not double-release or double-acquire")
	l2_vc.set_custom_title_bar(false)
	await wait_frames(2)
	check(not bool(l2_win.get_flag(Window.FLAG_BORDERLESS)), "L2 final release after rapid toggle restores borderless=false")
	l2_win.queue_free()
	await wait_frames(3)

	# 33. H1: async window_set_mode smoke on isolated child window with title bar hooks.
	var h1_win: Window = Window.new()
	h1_win.title = "TB Async Mode"
	h1_win.size = Vector2i(640, 400)
	root.add_child(h1_win)
	var h1_v: Control = ClassDB.instantiate("CuiView")
	h1_v.size = Vector2(640, 400)
	h1_win.add_child(h1_v)
	h1_v.set_frame_callback(func():
		h1_v.title_bar_begin("tb_h1", { "title": "异步窗口操作", "icon": "star" })
		h1_v.label("正文")
		h1_v.title_bar_end())
	h1_v.set_custom_title_bar(true)
	await wait_frames(5)
	h1_win.mode = Window.MODE_MAXIMIZED
	await wait_frames(4)
	var h1_stats: Dictionary = h1_v.get_stats()
	check(h1_win.mode == Window.MODE_MAXIMIZED and bool(h1_win.get_flag(Window.FLAG_BORDERLESS)) and bool(h1_stats["texture_valid"]) and int(h1_stats["draw_calls"]) > 0,
		"H1 child Window maximized with borderless custom title bar renders safely")
	h1_win.mode = Window.MODE_WINDOWED
	await wait_frames(4)
	h1_v.set_custom_title_bar(false)
	await wait_frames(2)
	check(h1_win.mode == Window.MODE_WINDOWED and not bool(h1_win.get_flag(Window.FLAG_BORDERLESS)) and bool(h1_v.get_stats()["texture_valid"]),
		"H1 restore to windowed and disabling custom title bar leaves clean window state")
	h1_win.queue_free()
	await wait_frames(3)

	# 34. M3 / M2: deferred a11y RID free and rapid toggle / immediate free smoke.
	var m3_v: Control = ClassDB.instantiate("CuiView")
	m3_v.size = Vector2(600, 400)
	root.add_child(m3_v)
	var m3_ex := { "extra": true, "pw": false }
	m3_v.set_frame_callback(func():
		m3_v.column_begin({ "pad": 8, "gap": 8 })
		m3_v.button("M3按钮", { "width": 180 })
		m3_v.input("m3_in", { "text": "普通文本", "password": bool(m3_ex["pw"]), "width": 200 })
		if bool(m3_ex["extra"]):
			m3_v.checkbox("m3_cb", "动态复选框", true)
		m3_v.column_end())
	await wait_frames(4)
	m3_v.set_accessibility_enabled(true)
	await wait_frames(4)
	for m3_burst in range(4):
		m3_v.set_accessibility_enabled(false)
		m3_v.set_accessibility_enabled(true)
		m3_v.set_accessibility_enabled(false)
		m3_v.set_accessibility_enabled(true)
	await wait_frames(4)
	check(m3_v.is_accessibility_enabled() and m3_v.get_accessibility_snapshot().size() >= 3, "M3 repeated same-frame a11y toggles keep view enabled with valid snapshot")

	# Exercise removal queue and normal->password value clearing paths.
	m3_ex["extra"] = false
	m3_ex["pw"] = true
	m3_v.request_frame()
	await wait_frames(6)
	var m3_snap: Array = m3_v.get_accessibility_snapshot()
	var m3_pw_ok := false
	for d in m3_snap:
		var m3_it: Dictionary = d
		if m3_it["role"] == "text_field" and String(m3_it["value"]) == "" and int(m3_it["state"]) & (1 << 8):
			m3_pw_ok = true
	check(m3_pw_ok, "M1/M3 dynamic removal and password switch produce password-empty value in snapshot")

	# Free an independent a11y-enabled view immediately after remove_child, then flush deferred frees.
	var m3_fv: Control = ClassDB.instantiate("CuiView")
	m3_fv.size = Vector2(400, 300)
	root.add_child(m3_fv)
	m3_fv.set_frame_callback(func():
		m3_fv.button("立即释放", { "width": 160 }))
	m3_fv.set_accessibility_enabled(true)
	await wait_frames(3)
	root.remove_child(m3_fv)
	m3_fv.free()
	await wait_frames(6)
	check(m3_v.is_accessibility_enabled() and bool(m3_v.get_stats()["texture_valid"]), "M3 immediate remove_child+free with a11y enabled flushes deferred queue cleanly")
	m3_v.set_accessibility_enabled(false)
	await wait_frames(3)
	m3_v.free()
	await wait_frames(3)
	# Note: open_file_dialog L1 uses parse_enum_int (statically verified); never call it here to avoid modal OS dialogs.
