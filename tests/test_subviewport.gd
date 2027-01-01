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

	# 11. Audit P1-5: passing null SubViewport restores previously bridged viewport state immediately.
	var sv_r := SubViewport.new()
	sv_r.size = Vector2i(320, 200)
	root.add_child(sv_r)
	var orig_rm := sv_r.get_update_mode()
	var v2: Control = ClassDB.instantiate("CuiView")
	v2.size = Vector2(700, 400)
	root.add_child(v2)
	var st_r := {"bind": true}
	v2.set_frame_callback(func():
		if st_r["bind"]:
			v2.subviewport("sv_r", sv_r, {"width": 320, "height": 200})
		else:
			v2.subviewport("sv_r", null, {"width": 320, "height": 200}))
	for i in 8:
		v2.request_frame()
		await process_frame
	expect(sv_r.get_update_mode() == SubViewport.UPDATE_ALWAYS, "null-test setup switches SubViewport update_mode")
	st_r["bind"] = false
	for i in 6:
		v2.request_frame()
		await process_frame
	expect(sv_r.get_size() == Vector2i(320, 200) and sv_r.get_update_mode() == orig_rm,
		"subviewport(id, null) restores original size and update_mode immediately (size=%s mode=%d)" % [str(sv_r.size), int(sv_r.get_update_mode())])

	# 12. Audit P1-4: clear_image_cache outside and inside frame_callback never leaves stale SubViewport tex handle.
	var st_clr := {"do_in_build": false, "valid": false}
	v2.set_frame_callback(func():
		var r: Dictionary = v2.subviewport("sv_clr", sv_r, {"width": 320, "height": 200, "auto_refresh": false})
		st_clr["valid"] = r["valid"]
		if st_clr["do_in_build"]:
			st_clr["do_in_build"] = false
			v2.clear_image_cache())
	st_r["bind"] = false
	for i in 6:
		v2.request_frame()
		await process_frame
	v2.clear_image_cache()
	for i in 6:
		v2.request_frame()
		await process_frame
	st_clr["do_in_build"] = true
	for i in 8:
		v2.request_frame()
		await process_frame
	var ok_after_clr: bool = bool(v2.get_stats()["texture_valid"])
	if not headless:
		ok_after_clr = ok_after_clr and bool(st_clr["valid"])
	expect(ok_after_clr, "clear_image_cache outside/inside build keeps subviewport texture cache valid after re-pull")

	# 13. Audit P1-2: interactive=false reports hovered=false (passive non-interactive leaf).
	v2.set_frame_callback(func():
		var r: Dictionary = v2.subviewport("sv_passive", sv_r, {"width": 320, "height": 200, "interactive": false})
		st_clr["hovered"] = r["hovered"])
	for i in 6:
		v2.request_frame()
		await process_frame
	push_motion(v2, Vector2(60, 60))
	for i in 3:
		v2.request_frame()
		await process_frame
	expect(st_clr.get("hovered") == false, "interactive=false slot is passive and does not report CUI interactive hover")
	v2.queue_free()
	sv_r.queue_free()
	await wait_frames(2)

	# 14. Audit P0-1a: tick_callback freeing the CuiView directly inside _process is safe.
	var v3: Control = ClassDB.instantiate("CuiView")
	v3.size = Vector2(300, 200)
	root.add_child(v3)
	v3.set_tick_callback(func(_d: float) -> void:
		v3.free())
	for i in 4:
		await process_frame
	expect(not is_instance_valid(v3), "tick_callback calling view.free() does not cause UAF in process")

	# 15. Audit P0-1b: inner SubViewport button callback freeing CuiView during queue flush is safe.
	var sv4 := SubViewport.new()
	sv4.size = Vector2i(240, 160)
	root.add_child(sv4)
	var b4 := Button.new()
	b4.position = Vector2(10, 10)
	b4.size = Vector2(120, 40)
	sv4.add_child(b4)
	var v4: Control = ClassDB.instantiate("CuiView")
	v4.position = Vector2(20, 20)
	v4.size = Vector2(700, 400)
	root.add_child(v4)
	b4.pressed.connect(func() -> void:
		if is_instance_valid(v4):
			v4.free())
	var st4 := {"cr": Rect2()}
	v4.set_frame_callback(func():
		if not is_instance_valid(v4):
			return
		var r: Dictionary = v4.subviewport("sv4_view", sv4, {"width": 240, "height": 160})
		st4["cr"] = r.get("content_rect", Rect2()))
	for i in 10:
		v4.request_frame()
		await process_frame
	if is_instance_valid(v4):
		var cr4: Rect2 = st4["cr"]
		var sz4: Vector2 = Vector2(sv4.size)
		var pt4 := Vector2(cr4.position.x + (70.0 / sz4.x) * cr4.size.x, cr4.position.y + (30.0 / sz4.y) * cr4.size.y)
		await click_pt(v4, pt4)
	for i in 6:
		await process_frame
	expect(not is_instance_valid(v4), "inner button callback freeing CuiView during push_input flush is reentrancy-safe")
	if is_instance_valid(v4):
		v4.free()
	if is_instance_valid(sv4):
		sv4.queue_free()

	# 16. Audit P0-2: focus_entered removing view during subviewport mouse press grab_focus is safe.
	var sv5 := SubViewport.new()
	sv5.size = Vector2i(200, 120)
	root.add_child(sv5)
	var v5: Control = ClassDB.instantiate("CuiView")
	v5.position = Vector2(30, 30)
	v5.size = Vector2(600, 300)
	root.add_child(v5)
	var st5 := {"cr": Rect2()}
	v5.set_frame_callback(func():
		if not is_instance_valid(v5):
			return
		var r: Dictionary = v5.subviewport("sv5_view", sv5, {"width": 200, "height": 120})
		st5["cr"] = r.get("content_rect", Rect2()))
	v5.focus_entered.connect(func() -> void:
		if is_instance_valid(v5) and v5.get_parent() != null:
			v5.get_parent().remove_child(v5))
	for i in 10:
		v5.request_frame()
		await process_frame
	if is_instance_valid(v5):
		var cr_a16: Rect2 = st5["cr"]
		await click_pt(v5, cr_a16.position + cr_a16.size * 0.5)
	for i in 4:
		await process_frame
	expect(not v5.is_inside_tree(), "focus_entered removing view during SubViewport press grab_focus handled safely")
	v5.free()
	sv5.queue_free()
	await wait_frames(2)

	# 17. Audit P0-3: font restart (deferred) AND direct view.free() inside CUI paint callback do not destroy ctx mid-frame.
	var v6: Control = ClassDB.instantiate("CuiView")
	v6.size = Vector2(500, 300)
	root.add_child(v6)
	var st6 := {"restarted_once": false}
	v6.set_frame_callback(func():
		if not is_instance_valid(v6):
			return
		v6.cui_call("canvas", ["audit_paint_restart", 200, 80, func(_info: Dictionary) -> void:
			if not st6["restarted_once"]:
				st6["restarted_once"] = true
				v6.set_load_emoji(false)
		])
		v6.label("after canvas"))
	for i in 12:
		v6.request_frame()
		await process_frame
	expect(is_instance_valid(v6) and bool(v6.get_stats()["texture_valid"]) and int(v6.get_stats()["frames"]) > 0 and st6["restarted_once"],
		"font restart triggered inside CUI canvas paint callback is deferred safely and view keeps rendering")
	v6.queue_free()
	await wait_frames(2)

	var v7: Control = ClassDB.instantiate("CuiView")
	v7.size = Vector2(500, 300)
	root.add_child(v7)
	v7.set_frame_callback(func():
		if not is_instance_valid(v7):
			return
		v7.cui_call("canvas", ["audit_paint_free", 200, 80, func(_info: Dictionary) -> void:
			if is_instance_valid(v7):
				v7.free()
		])
		v7.label("after canvas free"))
	for i in 8:
		await process_frame
	expect(not is_instance_valid(v7), "direct view.free() inside canvas paint during cui_end_frame is deferred without CUI UAF")


	# 18. Round-2 audit: passive non-interactive fresh slot returns non-zero geometry and never hovered.
	var a2_sv1 := SubViewport.new()
	a2_sv1.size = Vector2i(360, 180)
	root.add_child(a2_sv1)
	var a2_v1: Control = ClassDB.instantiate("CuiView")
	a2_v1.size = Vector2(500, 300)
	root.add_child(a2_v1)
	var a2_st1 := {"r": {}, "detach": false}
	a2_v1.set_frame_callback(func():
		if is_instance_valid(a2_v1):
			if a2_st1["detach"]:
				a2_st1["r"] = a2_v1.subviewport("a2_passive", null)
			else:
				a2_st1["r"] = a2_v1.subviewport("a2_passive", a2_sv1, {"interactive": false, "fit": "contain", "width": 200, "height": 100}))
	for a2_i in 6:
		a2_v1.request_frame()
		await process_frame
	var a2_r1: Dictionary = a2_st1["r"]
	var a2_rect1: Rect2 = a2_r1.get("rect", Rect2())
	var a2_crect1: Rect2 = a2_r1.get("content_rect", Rect2())
	expect(a2_rect1.size.x > 0.0 and a2_rect1.size.y > 0.0 and a2_crect1.size.x > 0.0 and a2_crect1.size.y > 0.0,
		"passive subviewport on fresh slot reports non-zero rect and content_rect")
	expect(not bool(a2_r1.get("hovered", true)), "passive subviewport never reports hovered")
	a2_st1["detach"] = true
	for a2_i in 3:
		a2_v1.request_frame()
		await process_frame
	expect(a2_sv1.size == Vector2i(360, 180), "passive subviewport(id, null) inside frame detaches cleanly and restores size")
	a2_v1.queue_free()
	a2_sv1.queue_free()
	await wait_frames(2)

	# 19. Round-2 audit: hidpi true->false->true re-captures externally changed size and restores that on detach.
	var a2_sv2 := SubViewport.new()
	a2_sv2.size = Vector2i(400, 240)
	root.add_child(a2_sv2)
	var a2_v2: Control = ClassDB.instantiate("CuiView")
	a2_v2.size = Vector2(600, 400)
	root.add_child(a2_v2)
	var a2_hidpi2 := {"on": true, "detach": false}
	a2_v2.set_frame_callback(func():
		if is_instance_valid(a2_v2):
			if a2_hidpi2["detach"]:
				a2_v2.subviewport("a2_hidpi", null)
			else:
				a2_v2.subviewport("a2_hidpi", a2_sv2, {"width": 200, "height": 120, "hidpi": a2_hidpi2["on"]}))
	for a2_i in 5:
		a2_v2.request_frame()
		await process_frame
	a2_hidpi2["on"] = false
	for a2_i in 5:
		a2_v2.request_frame()
		await process_frame
	expect(a2_sv2.size == Vector2i(400, 240), "hidpi=false restores original SubViewport size")
	a2_sv2.size = Vector2i(330, 210)
	a2_hidpi2["on"] = true
	for a2_i in 5:
		a2_v2.request_frame()
		await process_frame
	expect(a2_sv2.size == Vector2i(200, 120), "hidpi=true after toggle applies physical pixel size")
	a2_hidpi2["detach"] = true
	for a2_i in 3:
		a2_v2.request_frame()
		await process_frame
	expect(a2_sv2.size == Vector2i(330, 210), "re-attach after hidpi toggle restores latest external size on detach, got " + str(a2_sv2.size))
	a2_v2.queue_free()
	a2_sv2.queue_free()
	await wait_frames(2)

	# 20. Round-2 audit: size_changed callback removing/queue_free CuiView during hidpi set_size is safe.
	var a2_sv3 := SubViewport.new()
	a2_sv3.size = Vector2i(123, 77)
	root.add_child(a2_sv3)
	var a2_v3: Control = ClassDB.instantiate("CuiView")
	a2_v3.size = Vector2(500, 300)
	root.add_child(a2_v3)
	var a2_freed_once := {"done": false}
	a2_sv3.size_changed.connect(func() -> void:
		if not a2_freed_once["done"] and is_instance_valid(a2_v3) and a2_sv3.size != Vector2i(123, 77):
			a2_freed_once["done"] = true
			a2_v3.get_parent().remove_child(a2_v3)
			a2_v3.queue_free())
	a2_v3.set_frame_callback(func():
		if is_instance_valid(a2_v3):
			a2_v3.subviewport("a2_reenter_free", a2_sv3, {"width": 260, "height": 150, "hidpi": true}))
	for a2_i in 10:
		if not is_instance_valid(a2_v3):
			break
		a2_v3.request_frame()
		await process_frame
	await wait_frames(4)
	expect(a2_freed_once["done"] and not is_instance_valid(a2_v3),
		"removing and queue_free CuiView inside SubViewport.size_changed during hidpi set_size survives without UAF")
	if is_instance_valid(a2_v3):
		a2_v3.free()
	a2_sv3.queue_free()
	await wait_frames(2)

	# 21. Round-2 audit: 0.5s unsubmitted detach restores size and next attach re-captures fresh backup.
	var a2_sv4 := SubViewport.new()
	a2_sv4.size = Vector2i(280, 160)
	root.add_child(a2_sv4)
	var a2_v4: Control = ClassDB.instantiate("CuiView")
	a2_v4.size = Vector2(500, 300)
	root.add_child(a2_v4)
	var a2_show4 := {"on": true, "detach": false}
	a2_v4.set_frame_callback(func():
		if is_instance_valid(a2_v4):
			if a2_show4["detach"]:
				a2_v4.subviewport("a2_timeout", null)
			elif a2_show4["on"]:
				a2_v4.subviewport("a2_timeout", a2_sv4, {"width": 180, "height": 90, "hidpi": true}))
	for a2_i in 5:
		a2_v4.request_frame()
		await process_frame
	a2_show4["on"] = false
	await create_timer(0.75).timeout
	for a2_i in 3:
		a2_v4.request_frame()
		await process_frame
	expect(a2_sv4.size == Vector2i(280, 160), "off-page >0.5s auto-detaches and restores SubViewport size, got " + str(a2_sv4.size))
	a2_sv4.size = Vector2i(290, 170)
	a2_show4["on"] = true
	for a2_i in 5:
		a2_v4.request_frame()
		await process_frame
	a2_show4["detach"] = true
	for a2_i in 3:
		a2_v4.request_frame()
		await process_frame
	expect(a2_sv4.size == Vector2i(290, 170), "re-attach after timeout re-captures external size for restore, got " + str(a2_sv4.size))
	a2_v4.queue_free()
	a2_sv4.queue_free()
	await wait_frames(2)

	print("== subviewport test: %d checks, %d failures ==" % [checks, failures.size()])
	for f in failures:
		print("  FAILED: " + f)
	quit(0 if failures.is_empty() else 1)
