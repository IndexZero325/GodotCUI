#include "cui_view_impl.h"

namespace godot {

void CuiView::Impl::gui_input(CuiView *v, const Ref<InputEvent> &event) {
		if (!ui) return;
		if (subviewport_input(v, event)) return;
		Ref<InputEventMouseButton> mb = event;
		if (mb.is_valid()) {
			Vector2 p = mb->get_position();
			MouseButton b = mb->get_button_index();
			bool pressed = mb->is_pressed();
			if (b == MOUSE_BUTTON_WHEEL_UP || b == MOUSE_BUTTON_WHEEL_DOWN || b == MOUSE_BUTTON_WHEEL_LEFT || b == MOUSE_BUTTON_WHEEL_RIGHT) {
				if (pressed) {
					float f = mb->get_factor();
					if (!(f > 0.0f)) f = 1.0f;
					bool smooth_trackpad = (f < 1.0f || std::fabs(f - std::round(f)) > 0.001f) && std::isfinite(f) && f < 64.0f;
					if (smooth_trackpad) {
						if (trackpad_state != 1) cui_input_scroll_phase(ui, CUI_SCROLL_FINGERS);
						trackpad_state = 1;
						trackpad_last_scroll_time = std::chrono::steady_clock::now();
					} else {
						if (trackpad_state != 0) {
							cui_input_scroll_phase(ui, CUI_SCROLL_WHEEL);
							trackpad_state = 0;
						}
					}
					float dx = 0.0f;
					float dy = 0.0f;
					if (b == MOUSE_BUTTON_WHEEL_UP) dy = f;
					else if (b == MOUSE_BUTTON_WHEEL_DOWN) dy = -f;
					else if (b == MOUSE_BUTTON_WHEEL_LEFT) dx = f;
					else dx = -f;
					mouse_inside = true;
					cui_input_mouse_move(ui, p.x, p.y);
					cui_input_scroll(ui, dx, dy);
					dirty = true;
				}
				v->accept_event();
				return;
			}
			mouse_inside = true;
			cui_input_mouse_move(ui, p.x, p.y);
			if (b == MOUSE_BUTTON_LEFT) {
				uint64_t vid = v->get_instance_id();
				uint64_t gen = generation;
				if (pressed && !v->has_focus()) v->grab_focus();
				if (Object::cast_to<CuiView>(ObjectDB::get_instance(vid)) == nullptr) return;
				if (!ui || generation != gen) return;
				if (custom_title_bar && pressed) {
					cui_title_bar_hit hit = cui_title_bar_hit_test(ui, p.x, p.y);
					if (hit == CUI_TITLE_BAR_CAPTION) {
						DisplayServer *ds = DisplayServer::get_singleton();
						Window *win = v->get_window();
						if (ds && win) {
							if (mb->is_double_click()) {
								bool maxed = win->get_mode() == Window::MODE_MAXIMIZED;
								int mode_val = maxed ? (int)DisplayServer::WINDOW_MODE_WINDOWED : (int)DisplayServer::WINDOW_MODE_MAXIMIZED;
								ds->call_deferred("window_set_mode", mode_val, win->get_window_id());
							} else {
								uint64_t drag_vid = vid;
								uint64_t drag_gen = gen;
								ds->window_start_drag(win->get_window_id());
								CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(drag_vid));
								if (!cv || !cv->impl_ || cv->impl_ != this || cv->impl_->generation != drag_gen) return;
								cv->impl_->dirty = true;
								cv->accept_event();
								return;
							}
						}
						dirty = true;
						v->accept_event();
						return;
					}
				}
				cui_input_mouse_button(ui, CUI_MOUSE_LEFT, pressed);
			} else if (b == MOUSE_BUTTON_RIGHT) {
				cui_input_mouse_button(ui, CUI_MOUSE_RIGHT, pressed);
			} else if (b == MOUSE_BUTTON_MIDDLE) {
				cui_input_mouse_button(ui, CUI_MOUSE_MIDDLE, pressed);
			}
			dirty = true;
			v->accept_event();
			return;
		}
		Ref<InputEventMouseMotion> mm = event;
		if (mm.is_valid()) {
			Vector2 p = mm->get_position();
			mouse_inside = true;
			cui_input_mouse_move(ui, p.x, p.y);
			dirty = true;
			v->accept_event();
			return;
		}
		Ref<InputEventPanGesture> pan = event;
		if (pan.is_valid()) {
			Vector2 p = pan->get_position();
			Vector2 d = pan->get_delta();
			if (trackpad_state != 1) cui_input_scroll_phase(ui, CUI_SCROLL_FINGERS);
			trackpad_state = 1;
			trackpad_last_scroll_time = std::chrono::steady_clock::now();
			mouse_inside = true;
			cui_input_mouse_move(ui, p.x, p.y);
			cui_input_scroll(ui, -d.x, -d.y);
			dirty = true;
			v->accept_event();
			return;
		}
		Ref<InputEventMagnifyGesture> mag = event;
		if (mag.is_valid()) {
			Vector2 p = mag->get_position();
			mouse_inside = true;
			cui_input_mouse_move(ui, p.x, p.y);
			cui_input_pinch(ui, mag->get_factor());
			dirty = true;
			v->accept_event();
			return;
		}
		Ref<InputEventScreenTouch> st = event;
		if (st.is_valid()) {
			int idx = st->get_index();
			if (idx >= 0 && idx < CUI_TOUCH_MAX) {
				Vector2 p = st->get_position();
				touch_down[idx] = st->is_pressed();
				cui_input_touch(ui, idx, st->is_pressed(), p.x, p.y);
				dirty = true;
				v->accept_event();
			}
			return;
		}
		Ref<InputEventScreenDrag> sd = event;
		if (sd.is_valid()) {
			int idx = sd->get_index();
			if (idx >= 0 && idx < CUI_TOUCH_MAX) {
				Vector2 p = sd->get_position();
				cui_input_touch_move(ui, idx, p.x, p.y);
				dirty = true;
				v->accept_event();
			}
			return;
		}
		Ref<InputEventKey> k = event;
		if (k.is_valid()) {
			int64_t code = (int64_t)k->get_keycode();
			if (code == 0) code = (int64_t)k->get_physical_keycode();
			int mods = map_mods(k);
			cui_key key = map_key(code);
			bool pressed = k->is_pressed();
			bool is_echo = k->is_echo();
			char32_t uni = k->get_unicode();
			bool ctrl = (mods & CUI_MOD_CTRL) != 0;
			bool alt = (mods & CUI_MOD_ALT) != 0;
			bool super = (mods & CUI_MOD_SUPER) != 0;
			// Windows AltGr arrives as Ctrl+Alt and still produces printable text.
			bool altgr = ctrl && alt && !super;
			bool text_blocked = super || (ctrl && !altgr) || (alt && !altgr);
			if (pressed && !text_blocked && uni >= 32 && uni != 127) {
				String s = String::chr((int64_t)uni);
				CharString cs = s.utf8();
				cui_input_text(ui, cs.get_data());
				dirty = true;
			}
			if (key != CUI_KEY_NONE) {
				cui_input_key(ui, key, pressed, mods);
				(void)is_echo; // Key repeats arrive as additional press events, which CUI expects.
				dirty = true;
				v->accept_event();
			} else if (code == KEY_SHIFT || code == KEY_CTRL || code == KEY_ALT || code == KEY_META) {
				cui_input_key(ui, CUI_KEY_NONE, pressed, mods);
				dirty = true;
			}
			v->accept_event();
			return;
		}
	}

int CuiView::get_trackpad_scroll_phase() const {
	return impl_ ? impl_->trackpad_state : 0;
}

void CuiView::Impl::update_trackpad_phase() {
		if (!ui || trackpad_state == 0) return;
		auto now = std::chrono::steady_clock::now();
		double ms = std::chrono::duration<double, std::milli>(now - trackpad_last_scroll_time).count();
		if (trackpad_state == 1 && ms > 140.0) {
			cui_input_scroll_phase(ui, CUI_SCROLL_MOMENTUM);
			trackpad_state = 2;
			trackpad_last_scroll_time = now;
			dirty = true;
		} else if (trackpad_state == 2 && ms > 450.0) {
			cui_input_scroll_phase(ui, CUI_SCROLL_WHEEL);
			trackpad_state = 0;
			trackpad_last_scroll_time = now;
			dirty = true;
		}
}

void CuiView::Impl::reset_trackpad_phase(bool cancelled) {
		if (ui && trackpad_state != 0) {
			cui_input_scroll_phase(ui, cancelled ? CUI_SCROLL_CANCELLED : CUI_SCROLL_WHEEL);
		}
		trackpad_state = 0;
}

void CuiView::Impl::cancel_touches() {
		for (int f = 0; f < CUI_TOUCH_MAX; f++) {
			if (touch_down[f]) {
				if (ui) cui_input_touch_cancel(ui, f);
				touch_down[f] = false;
			}
		}
	}

void CuiView::Impl::notification(CuiView *v, int what) {
		if (!ui) return;
		switch (what) {
			case Node::NOTIFICATION_ACCESSIBILITY_UPDATE:
				sync_accessibility_in_notification(v);
				break;
			case Node::NOTIFICATION_ACCESSIBILITY_INVALIDATE:
				a11y_map.clear();
				a11y_pending_free.clear();
				break;
			case NOTIFICATION_RESIZED:
				dirty = true;
				break;
			case NOTIFICATION_MOUSE_EXIT: {
				last_hover_sv_key.clear();
				bool was_inside = mouse_inside;
				mouse_inside = false;
				last_cursor_shape = -1;
				cui_input_mouse_leave(ui);
				if (was_inside) {
					DisplayServer *ds = DisplayServer::get_singleton();
					if (ds) ds->cursor_set_shape(DisplayServer::CURSOR_ARROW);
					if (view_ptr) view_ptr->set_default_cursor_shape(Control::CURSOR_ARROW);
				}
				dirty = true;
			} break;
			case NOTIFICATION_FOCUS_ENTER:
				cui_input_focus(ui, window_focused);
				dirty = true;
				break;
			case NOTIFICATION_FOCUS_EXIT:
				if (!sv_push_active) {
					focused_sv_key.clear();
					sv_capture_mask = 0;
					capture_sv_key.clear();
				}
				cancel_touches();
				reset_trackpad_phase(true);
				cui_input_focus(ui, false);
				deactivate_ime(v);
				dirty = true;
				break;
			case NOTIFICATION_WM_WINDOW_FOCUS_IN:
				window_focused = true;
				cui_input_focus(ui, v->has_focus());
				dirty = true;
				break;
			case NOTIFICATION_WM_WINDOW_FOCUS_OUT:
				window_focused = false;
				cancel_touches();
				reset_trackpad_phase(true);
				cui_input_focus(ui, false);
				deactivate_ime(v);
				dirty = true;
				break;
			case NOTIFICATION_VISIBILITY_CHANGED:
				if (!v->is_visible_in_tree()) {
					cancel_touches();
					deactivate_ime(v);
					if (v->has_focus()) {
						uint64_t vid = v->get_instance_id();
						v->release_focus();
						if (Object::cast_to<CuiView>(ObjectDB::get_instance(vid)) == nullptr) return;
						if (!ui) return;
					}
				}
				dirty = true;
				break;
			case NOTIFICATION_OS_IME_UPDATE: {
				if (!ime_enabled || !ime_active || !v->has_focus()) break;
				DisplayServer *ds = DisplayServer::get_singleton();
				if (!ds) break;
				String text = ds->ime_get_text();
				Vector2i sel = ds->ime_get_selection();
				set_preedit(v, text, sel);
			} break;
			default:
				break;
		}
	}

} // namespace godot
