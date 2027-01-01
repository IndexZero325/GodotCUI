extends SceneTree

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


func to_global(v: Control, local_pt: Vector2) -> Vector2:
	return v.get_global_transform_with_canvas() * local_pt


func push_motion(v: Control, local_pt: Vector2) -> void:
	var mv := InputEventMouseMotion.new()
	mv.position = to_global(v, local_pt)
	mv.global_position = mv.position
	mv.button_mask = 0
	root.push_input(mv, true)


func click_pt(v: Control, local_pt: Vector2) -> void:
	push_motion(v, local_pt)
	await wait_frames(2)
	var p := to_global(v, local_pt)
	for pressed in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = pressed
		b.position = p
		b.global_position = p
		root.push_input(b, true)
		await wait_frames(1)
	await wait_frames(3)


func push_key(code: Key, uni: int) -> void:
	for pressed in [true, false]:
		var k := InputEventKey.new()
		k.keycode = code
		k.physical_keycode = code
		k.unicode = uni if pressed else 0
		k.pressed = pressed
		Input.parse_input_event(k)
		await process_frame


func sv_local_to_cui(r: Rect2, sv_size: Vector2, pt: Vector2) -> Vector2:
	var content := r
	return Vector2(content.position.x + pt.x / sv_size.x * content.size.x,
			content.position.y + pt.y / sv_size.y * content.size.y)


func _run() -> void:
	var headless := DisplayServer.get_name() == "headless"
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_factor = 1.0
	await wait_frames(3)

	var sv := SubViewport.new()
	sv.size = Vector2i(400, 240)
	root.add_child(sv)

	var st := {
		"btn_clicks": 0, "wheels": 0, "drag_moves": 0, "releases": 0,
		"interactive": true, "fit": "stretch", "slot_w": 400.0, "show_sv": true,
		"rect": Rect2(), "content_rect": Rect2(), "focused": false, "cui_text": "cui_orig",
		"clicks_pos": [],
	}
	var bg := Control.new()
	bg.size = Vector2(400, 240)
	bg.position = Vector2.ZERO
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	sv.add_child(bg)
	bg.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
				st["wheels"] = int(st["wheels"]) + 1
			elif ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
				st["releases"] = int(st["releases"]) + 1
		elif ev is InputEventMouseMotion:
			if (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
				st["drag_moves"] = int(st["drag_moves"]) + 1
			st["last_pos"] = ev.position
	)

	var btn := Button.new()
	btn.text = "内嵌按钮"
	btn.position = Vector2(20, 20)
	btn.size = Vector2(140, 36)
	bg.add_child(btn)
	btn.pressed.connect(func() -> void:
		st["btn_clicks"] = int(st["btn_clicks"]) + 1
	)

	var le := LineEdit.new()
	le.position = Vector2(20, 70)
	le.size = Vector2(260, 32)
	le.text = ""
	bg.add_child(le)

	var v := CuiView.new()
	root.add_child(v)
	v.position = Vector2(20, 20)
	v.size = Vector2(1000, 700)
	v.set_frame_callback(func() -> void:
		if st["show_sv"]:
			var r := v.subviewport("test_sv_main", sv, {
				"width": st["slot_w"], "height": 240, "fit": st["fit"],
				"interactive": st["interactive"], "radius": 4, "hidpi": st.get("hidpi", true),
			})
			st["rect"] = r["rect"]
			st["content_rect"] = r["content_rect"]
			st["focused"] = r["focused"]
		v.label("下方区域（键盘切回 CUI 验证）")
		st["cui_text"] = v.input("cui_below_input", {"text": st["cui_text"], "width": 260})
	)

	# Let CUI build layout and SubViewport texture pipeline warm up.
	for i in 10:
		v.request_frame()
		await process_frame
	var cb_rect: Rect2 = st["rect"]
	expect(cb_rect.size.x > 100.0 and cb_rect.size.y > 50.0, "subviewport slot laid out inside CUI (%s)" % str(cb_rect))
	expect(sv.get_update_mode() == SubViewport.UPDATE_ALWAYS, "subviewport update_mode switched to UPDATE_ALWAYS")
	expect(sv.get_size_2d_override() == Vector2i(0, 0) and not sv.is_size_2d_override_stretch_enabled(),
		"hidpi renders SubViewport in native 1:1 pixel space without stretch override (got %s)" % str(sv.get_size_2d_override()))
	var xf_scale: Vector2 = (root.get_stretch_transform() * v.get_global_transform_with_canvas()).get_scale()
	var s_avg: float = clampf((absf(xf_scale.x) + absf(xf_scale.y)) * 0.5, 0.5, 4.0)
	var exp_phys := Vector2i(maxi(16, roundi(400.0 * s_avg)), maxi(16, roundi(240.0 * s_avg)))
	expect(sv.size == exp_phys, "hidpi physical SubViewport buffer matches CUI scale (got %s expected %s)" % [str(sv.size), str(exp_phys)])
	if not headless:
		expect(st["content_rect"].size.x > 100.0, "subviewport texture pixel cache valid in window mode")

	# 1. Click inner Godot Button (center of Rect2(20,20,140,36) = (90, 38)).
	var r0: Rect2 = st["content_rect"]
	var p_btn := sv_local_to_cui(r0, Vector2(sv.size), Vector2(90, 38))
	# Focus CUI input first to verify CUI focus yields to subviewport on click.
	await click_pt(v, r0.position + Vector2(r0.size.x * 0.5, 235.0)) # click CUI label area below slot
	var cui_pos_probe := r0.position + Vector2(r0.size.x * 0.5, r0.size.y + 22.0)
	await click_pt(v, cui_pos_probe)
	await click_pt(v, p_btn)
	expect(int(st["btn_clicks"]) == 1, "inner Godot Button receives click via forwarded press/release (clicks=%d)" % int(st["btn_clicks"]))
	expect(not bool(st["focused"]) == false, "slot reports keyboard focus after click (focused=%s)" % str(st["focused"]))

	# 2. Click inner LineEdit and type keys via CuiView -> SubViewport routing.
	var p_le := sv_local_to_cui(r0, Vector2(sv.size), Vector2(110, 86))
	await click_pt(v, p_le)
	expect(sv.gui_get_focus_owner() == le, "clicking LineEdit inside SubViewport gives Godot GUI focus to it")
	var before_cui: String = str(st["cui_text"])
	await push_key(KEY_H, 72)
	await push_key(KEY_I, 105)
	for i in 4:
		v.request_frame()
		await process_frame
	expect(le.text.to_lower() == "hi", "keys forwarded to focused SubViewport LineEdit (got '%s')" % le.text)
	expect(str(st["cui_text"]) == before_cui, "CUI input does not receive characters while subviewport owns keyboard (%s)" % str(st["cui_text"]))

	# 3. Drag outside slot boundary while held -> captured motion + release still delivered.
	var p_drag_start := sv_local_to_cui(r0, Vector2(sv.size), Vector2(40, 170))
	await click_pt(v, p_drag_start)
	# click_pt already pressed and released once; now do explicit press + outside move + release.
	var ps := to_global(v, p_drag_start)
	for pressed in [true, false]:
		if pressed:
			var b := InputEventMouseButton.new()
			b.button_index = MOUSE_BUTTON_LEFT
			b.pressed = true
			b.position = ps
			b.global_position = ps
			root.push_input(b, true)
	await wait_frames(2)
	var moves0: int = int(st["drag_moves"])
	for k in 5:
		var mv := InputEventMouseMotion.new()
		var out_local: Vector2 = p_drag_start + Vector2(30 + k * 25, 40 + k * 10)
		mv.position = to_global(v, out_local)
		mv.global_position = mv.position
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(mv, true)
		await wait_frames(1)
	var b_rel := InputEventMouseButton.new()
	b_rel.button_index = MOUSE_BUTTON_LEFT
	b_rel.pressed = false
	b_rel.position = to_global(v, p_drag_start + Vector2(180, 90))
	b_rel.global_position = b_rel.position
	root.push_input(b_rel, true)
	await wait_frames(3)
	expect(int(st["drag_moves"]) > moves0, "drag motion outside slot bounds captured and forwarded to SubViewport (%d -> %d)" % [moves0, int(st["drag_moves"])])

	# 4. Wheel inside slot forwarded; outer CUI does not double-handle.
	var w_ev := InputEventMouseButton.new()
	w_ev.button_index = MOUSE_BUTTON_WHEEL_DOWN
	w_ev.factor = 1.0
	w_ev.pressed = true
	w_ev.position = to_global(v, p_drag_start)
	w_ev.global_position = w_ev.position
	push_motion(v, p_drag_start)
	await wait_frames(2)
	for w_pressed in [true, false]:
		var w_ev_i := InputEventMouseButton.new()
		w_ev_i.button_index = MOUSE_BUTTON_WHEEL_DOWN
		w_ev_i.factor = 1.0
		w_ev_i.pressed = w_pressed
		w_ev_i.position = to_global(v, p_drag_start)
		w_ev_i.global_position = w_ev_i.position
		root.push_input(w_ev_i, true)
		await wait_frames(1)
	await wait_frames(2)
	expect(int(st["wheels"]) >= 1, "mouse wheel inside subviewport forwarded to inner GUI (wheels=%d)" % int(st["wheels"]))

	# 5. contain fit with hidpi off: original 400x240 content letterboxed in wide 520x240 slot.
	st["fit"] = "contain"
	st["slot_w"] = 520.0
	st["hidpi"] = false
	for i in 8:
		v.request_frame()
		await process_frame
	expect(sv.size == Vector2i(400, 240), "switching hidpi=false restores original SubViewport size (%s)" % str(sv.size))
	# content rect for 400x240 in 520x240 contain: w=400, x offset=60.
	var slot_r: Rect2 = st["rect"]
	var contain_w: float = minf(slot_r.size.x, slot_r.size.y * (400.0 / 240.0))
	var contain_h: float = contain_w * (240.0 / 400.0)
	var expected_cx: float = slot_r.position.x + (slot_r.size.x - contain_w) * 0.5
	var expected_cy: float = slot_r.position.y + (slot_r.size.y - contain_h) * 0.5
	var cr5: Rect2 = st["content_rect"]
	expect(absf(cr5.position.x - expected_cx) < 1.0 and absf(cr5.size.x - contain_w) < 1.0,
		"contain letterbox rect centers content inside slot (got %s expected x=%.2f w=%.2f)" % [str(cr5), expected_cx, contain_w])
	var mapped_btn := Vector2(cr5.position.x + 90.0 / 400.0 * cr5.size.x, cr5.position.y + 38.0 / 240.0 * cr5.size.y)
	var c0: int = int(st["btn_clicks"])
	await click_pt(v, mapped_btn)
	expect(int(st["btn_clicks"]) == c0 + 1, "contain letterbox fit maps click position accurately (clicks %d -> %d)" % [c0, int(st["btn_clicks"])])

	# 6. interactive=false does not forward clicks.
	st["interactive"] = false
	for i in 5:
		v.request_frame()
		await process_frame
	var cr6: Rect2 = st["content_rect"]
	var mapped_btn2 := Vector2(cr6.position.x + (90.0 / 400.0) * cr6.size.x, cr6.position.y + (38.0 / 240.0) * cr6.size.y)
	var c6: int = int(st["btn_clicks"])
	await click_pt(v, mapped_btn2)
	expect(int(st["btn_clicks"]) == c6, "interactive=false disables SubViewport input forwarding")

	# 7. CUI context restart (font provider toggle) keeps slot alive and clickable afterwards (with hidpi re-enabled).
	st["interactive"] = true
	st["hidpi"] = true
	v.use_godot_fonts = not v.use_godot_fonts
	await wait_frames(10)
	for i in 10:
		v.request_frame()
		await process_frame
	var cr7: Rect2 = st["content_rect"]
	var sz7: Vector2 = Vector2(sv.size)
	var mapped_btn7 := Vector2(cr7.position.x + (90.0 / sz7.x) * cr7.size.x, cr7.position.y + (38.0 / sz7.y) * cr7.size.y)
	var c7: int = int(st["btn_clicks"])
	await click_pt(v, mapped_btn7)
	expect(int(st["btn_clicks"]) == c7 + 1, "subviewport slot works after CUI context/font restart (clicks %d -> %d)" % [c7, int(st["btn_clicks"])])
	expect(sv.get_update_mode() == SubViewport.UPDATE_ALWAYS, "active slot keeps SubViewport update mode for CPU readback")

	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_factor = 1.5
	for i in 10:
		v.request_frame()
		await process_frame
	var ov8: Vector2i = sv.get_size_2d_override()
	var xf_scale8: Vector2 = (root.get_stretch_transform() * v.get_global_transform_with_canvas()).get_scale()
	var s_avg8: float = clampf((absf(xf_scale8.x) + absf(xf_scale8.y)) * 0.5, 0.5, 4.0)
	var exp_phys8 := Vector2i(maxi(16, roundi(520.0 * s_avg8)), maxi(16, roundi(240.0 * s_avg8)))
	expect(ov8 == Vector2i(0, 0) and sv.size == exp_phys8 and sv.size != Vector2i(400, 240),
		"hidpi at non-1.0 stretch scale renders SubViewport at box physical pixel size (size=%s expected %s)" % [str(sv.size), str(exp_phys8)])
	var cr8: Rect2 = st["content_rect"]
	var sz8: Vector2 = Vector2(sv.size)
	var mapped8 := Vector2(cr8.position.x + (90.0 / sz8.x) * cr8.size.x, cr8.position.y + (38.0 / sz8.y) * cr8.size.y)
	var c8: int = int(st["btn_clicks"])
	await click_pt(v, mapped8)
	expect(int(st["btn_clicks"]) == c8 + 1, "click mapping stays accurate at non-1.0 display scale (clicks %d -> %d)" % [c8, int(st["btn_clicks"])])
	# 9. Slot size change adapts SubViewport physical buffer and keeps click mapping exact after resize.
	st["slot_w"] = 360.0
	st["fit"] = "stretch"
	for i in 12:
		v.request_frame()
		await process_frame
	var exp_sz9: Vector2i = Vector2i(maxi(16, roundi(360.0 * s_avg8)), maxi(16, roundi(240.0 * s_avg8)))
	expect(sv.size == exp_sz9, "slot width change adapts SubViewport physical size (got %s expected %s)" % [str(sv.size), str(exp_sz9)])
	var cr9: Rect2 = st["content_rect"]
	var sz9: Vector2 = Vector2(sv.size)
	var mapped9 := Vector2(cr9.position.x + (90.0 / sz9.x) * cr9.size.x, cr9.position.y + (38.0 / sz9.y) * cr9.size.y)
	var c9: int = int(st["btn_clicks"])
	await click_pt(v, mapped9)
	expect(int(st["btn_clicks"]) == c9 + 1, "click mapping accurate after slot resize (clicks %d -> %d)" % [c9, int(st["btn_clicks"])])

	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_factor = 1.0
	st["slot_w"] = 400.0
	for i in 10:
		v.request_frame()
		await process_frame

	# 10. Leaving page (slot no longer submitted) immediately stops mouse/keyboard routing to stale SubViewport.
	var le_node := le
	le_node.text = "before"
	le_node.grab_focus()
	await click_pt(v, Vector2(st["content_rect"].position.x + 110.0 * (st["content_rect"].size.x / maxf(1.0, float(sv.size.x))) , st["content_rect"].position.y + 86.0 * (st["content_rect"].size.y / maxf(1.0, float(sv.size.y)))))
	var focused_before_hide: bool = v.is_processing_input()
	st["show_sv"] = false
	for i in 4:
		v.request_frame()
		await process_frame
	var clicks_before_leave: int = int(st["btn_clicks"])
	var text_before_leave: String = le_node.text
	var old_cr: Rect2 = st["content_rect"]
	await click_pt(v, Vector2(old_cr.position.x + (90.0 / maxf(1.0, float(sv.size.x))) * old_cr.size.x, old_cr.position.y + (38.0 / maxf(1.0, float(sv.size.y))) * old_cr.size.y))
	await push_key(KEY_Z, 122)
	await wait_frames(4)
	expect(focused_before_hide and not v.is_processing_input(),
		"leaving page disables CuiView keyboard _input capture immediately (before=%s after=%s)" % [str(focused_before_hide), str(v.is_processing_input())])
	expect(int(st["btn_clicks"]) == clicks_before_leave, "mouse click on old slot rect on new page does not reach hidden SubViewport (%d -> %d)" % [clicks_before_leave, int(st["btn_clicks"])])
	expect(le_node.text == text_before_leave, "keyboard after leaving page does not type into hidden SubViewport (text='%s')" % le_node.text)

	v.queue_free()
	await wait_frames(3)
	expect(sv.get_update_mode() != SubViewport.UPDATE_ALWAYS, "removing CuiView restores original SubViewport update_mode (%d)" % int(sv.get_update_mode()))
	expect(sv.size == Vector2i(400, 240) and sv.get_size_2d_override() == Vector2i(0, 0),
		"removing CuiView restores original SubViewport size and clears hidpi override (size=%s ov=%s)" % [str(sv.size), str(sv.get_size_2d_override())])
	sv.queue_free()
	await wait_frames(3)

	print("== subviewport test: %d checks, %d failures ==" % [checks, failures.size()])
	for f in failures:
		print("  FAILED: " + f)
	quit(0 if failures.is_empty() else 1)
