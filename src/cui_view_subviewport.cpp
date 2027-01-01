#include "cui_view_impl.h"

#include <algorithm>
#include <chrono>
#include <cmath>

#include <godot_cpp/classes/sub_viewport.hpp>
#include <godot_cpp/classes/viewport_texture.hpp>

namespace godot {

namespace {

double sv_now_seconds() {
	return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

struct SubPaintData {
	CuiView::Impl::SubViewportSlot *slot;
};

void subviewport_canvas_paint(cui_ctx *ui, cui_rect r, void *user) {
	SubPaintData *pd = static_cast<SubPaintData *>(user);
	if (!pd || !pd->slot) return;
	CuiView::Impl::SubViewportSlot *s = pd->slot;

	s->last_box_rect = Rect2(r.x, r.y, r.w, r.h);

	cui_rect dest = r;
	cui_rect uv = { 0.0f, 0.0f, 1.0f, 1.0f };
	SubViewport *sv = Object::cast_to<SubViewport>(ObjectDB::get_instance(s->sv_id));
	Vector2i svs = sv ? sv->get_size() : Vector2i(0, 0);
	float iw = (float)(s->source_w > 0 ? s->source_w : svs.x);
	float ih = (float)(s->source_h > 0 ? s->source_h : svs.y);
	if (iw <= 0.0f || ih <= 0.0f) { iw = r.w > 0 ? r.w : 1.0f; ih = r.h > 0 ? r.h : 1.0f; }

	if (s->fit == 1 && r.w > 0 && r.h > 0) {
		float scale = std::min(r.w / iw, r.h / ih);
		float dw = iw * scale, dh = ih * scale;
		dest = { r.x + (r.w - dw) * 0.5f, r.y + (r.h - dh) * 0.5f, dw, dh };
	} else if (s->fit == 2 && r.w > 0 && r.h > 0) {
		float scale = std::max(r.w / iw, r.h / ih);
		float uw = (r.w / scale) / iw, vh = (r.h / scale) / ih;
		uv = { (1.0f - uw) * 0.5f, (1.0f - vh) * 0.5f, uw, vh };
	}

	if (s->hidpi && s->scale > 0.0f && s->source_w > 0 && s->source_h > 0 && s->fit != 2) {
		float sc = s->scale;
		float dw_px = dest.w * sc, dh_px = dest.h * sc;
		if (std::fabs(dw_px - (float)s->source_w) <= 2.5f && std::fabs(dh_px - (float)s->source_h) <= 2.5f) {
			dest.x = std::floor(dest.x * sc + 0.5f) / sc;
			dest.y = std::floor(dest.y * sc + 0.5f) / sc;
			dest.w = (float)s->source_w / sc;
			dest.h = (float)s->source_h / sc;
		}
	}

	s->draw_rect = Rect2(dest.x, dest.y, dest.w, dest.h);
	s->uv_x = uv.x;
	s->uv_y = uv.y;
	s->uv_w = uv.w;
	s->uv_h = uv.h;

	if (s->tex != 0) {
		cui_corners rad = { s->radius, s->radius, s->radius, s->radius };
		cui_draw_image(ui, s->tex, dest, uv, rad, s->tint);
	}
}

SubViewport *slot_sv(const CuiView::Impl::SubViewportSlot &s) {
	return Object::cast_to<SubViewport>(ObjectDB::get_instance(s.sv_id));
}

void restore_slot_viewport_state(const CuiView::Impl::SubViewportSlot &s, bool restore_size) {
	SubViewport *sv = slot_sv(s);
	if (!sv) return;
	if (restore_size && s.orig_w > 0 && s.orig_h > 0) {
		sv->set_size_2d_override(Vector2i(s.orig_ov_w, s.orig_ov_h));
		sv->set_size_2d_override_stretch(s.orig_ov_stretch);
		sv->set_size(Vector2i(s.orig_w, s.orig_h));
	}
	if (s.orig_update_mode >= 0 && sv->get_update_mode() == SubViewport::UPDATE_ALWAYS) {
		sv->set_update_mode((SubViewport::UpdateMode)s.orig_update_mode);
	}
}

Vector2 map_to_subviewport(const CuiView::Impl::SubViewportSlot &s, SubViewport *sv, const Vector2 &p) {
	Rect2 r = (s.draw_rect.size.x > 0.0f && s.draw_rect.size.y > 0.0f) ? s.draw_rect : s.last_box_rect;
	Vector2i ov = sv->get_size_2d_override();
	Vector2 sz;
	if (ov.x > 0 && ov.y > 0 && sv->is_size_2d_override_stretch_enabled()) {
		sz = Vector2(ov);
	} else {
		sz = Vector2(s.source_w > 0 ? s.source_w : sv->get_size().x,
				s.source_h > 0 ? s.source_h : sv->get_size().y);
	}
	float nx = (p.x - r.position.x) / (r.size.x > 1e-4f ? r.size.x : 1.0f);
	float ny = (p.y - r.position.y) / (r.size.y > 1e-4f ? r.size.y : 1.0f);
	return Vector2((s.uv_x + nx * s.uv_w) * sz.x, (s.uv_y + ny * s.uv_h) * sz.y);
}

void push_mapped_mouse_button(CuiView::Impl *im, SubViewport *sv, const CuiView::Impl::SubViewportSlot &s, const Ref<InputEventMouseButton> &src) {
	if (!im || !sv || src.is_null()) return;
	Ref<InputEventMouseButton> copy = src->duplicate();
	if (copy.is_null()) return;
	Vector2 mp = map_to_subviewport(s, sv, src->get_position());
	copy->set_position(mp);
	copy->set_global_position(mp);
	im->sv_push_to(sv, copy);
}

void push_mapped_motion(CuiView::Impl *im, SubViewport *sv, const CuiView::Impl::SubViewportSlot &s, const Ref<InputEventMouseMotion> &src) {
	if (!im || !sv || src.is_null()) return;
	Ref<InputEventMouseMotion> copy = src->duplicate();
	if (copy.is_null()) return;
	Vector2 mp = map_to_subviewport(s, sv, src->get_position());
	copy->set_position(mp);
	copy->set_global_position(mp);
	im->sv_push_to(sv, copy);
}

bool is_wheel_button(MouseButton b) {
	return b == MOUSE_BUTTON_WHEEL_UP || b == MOUSE_BUTTON_WHEEL_DOWN ||
			b == MOUSE_BUTTON_WHEEL_LEFT || b == MOUSE_BUTTON_WHEEL_RIGHT;
}

} // namespace

void CuiView::Impl::sv_push_to(SubViewport *sv, const Ref<InputEvent> &ev) {
	if (!sv || ev.is_null()) return;
	subviewport_queue.emplace_back((uint64_t)sv->get_instance_id(), ev);
}

void CuiView::Impl::flush_subviewport_queue() {
	if (subviewport_queue.empty()) return;
	std::vector<std::pair<uint64_t, Ref<InputEvent>>> batch;
	batch.swap(subviewport_queue);
	bool prev = sv_push_active;
	sv_push_active = true;
	uint64_t owner_vid = view_ptr ? (uint64_t)view_ptr->get_instance_id() : 0;
	uint64_t gen_snapshot = generation;
	bool alive = true;
	for (auto &item : batch) {
		SubViewport *sv = Object::cast_to<SubViewport>(ObjectDB::get_instance(item.first));
		if (sv) sv->push_input(item.second, true);
		if (Object::cast_to<CuiView>(ObjectDB::get_instance(owner_vid)) == nullptr || generation != gen_snapshot) {
			alive = false;
			break;
		}
	}
	if (alive) sv_push_active = prev;
}

Dictionary CuiView::subviewport(const String &id, SubViewport *viewport, const Dictionary &opts) {
	Dictionary out;
	if (!impl_ || !impl_->ui || !impl_->building || id.is_empty()) {
		out["valid"] = false;
		return out;
	}
	std::string key = to_std(id);
	auto it = impl_->subviewport_slots.find(key);
	if (it == impl_->subviewport_slots.end()) {
		it = impl_->subviewport_slots.emplace(key, CuiView::Impl::SubViewportSlot()).first;
	}
	CuiView::Impl::SubViewportSlot &s = it->second;

	if (!viewport) {
		s.sv_id = 0;
		s.tex = 0;
		s.hovered = false;
		out["valid"] = false;
		return out;
	}

	if (s.sv_id != (uint64_t)viewport->get_instance_id()) {
		if (s.sv_id != 0) restore_slot_viewport_state(s, s.applied_hidpi);
		s.orig_update_mode = -1;
		s.applied_hidpi = false;
		s.orig_w = viewport->get_size().x;
		s.orig_h = viewport->get_size().y;
		Vector2i ov0 = viewport->get_size_2d_override();
		s.orig_ov_w = ov0.x;
		s.orig_ov_h = ov0.y;
		s.orig_ov_stretch = viewport->is_size_2d_override_stretch_enabled();
		s.sv_id = (uint64_t)viewport->get_instance_id();
		s.tex = 0;
		s.force_refresh = true;
		s.last_pull_sec = -1000.0;
	}

	s.interactive = opt_bool(opts, "interactive", true);
	s.auto_refresh = opt_bool(opts, "auto_refresh", true);
	float ri = opt_float(opts, "refresh_interval", 0.0f);
	s.refresh_interval = std::isfinite(ri) && ri > 0.0f ? ri : 0.0f;
	float rad = opt_float(opts, "radius", 0.0f);
	s.radius = std::isfinite(rad) && rad > 0.0f ? rad : 0.0f;
	if (has_key(opts, "tint")) {
		cui_color tc = s.tint;
		if (parse_color(get_val(opts, "tint"), &tc)) s.tint = tc;
	}
	Variant fv = get_val(opts, "fit");
	if (fv.get_type() == Variant::STRING || fv.get_type() == Variant::STRING_NAME) {
		String f = String(fv).to_lower();
		s.fit = f == "contain" ? 1 : (f == "cover" ? 2 : 0);
	} else if (fv.get_type() == Variant::INT) {
		s.fit = std::clamp((int)fv, 0, 2);
	}

	if (opt_bool(opts, "set_update_always", true)) {
		int cur = (int)viewport->get_update_mode();
		if (cur != (int)SubViewport::UPDATE_ALWAYS) {
			if (s.orig_update_mode < 0) s.orig_update_mode = cur;
			viewport->set_update_mode(SubViewport::UPDATE_ALWAYS);
		}
	}

	s.hidpi = opt_bool(opts, "hidpi", true);
	float cur_scale = impl_->scale;
	if (cur_scale <= 0.0f) cur_scale = impl_->compute_scale(this);
	if (!std::isfinite(cur_scale) || cur_scale <= 0.0f) cur_scale = 1.0f;
	s.scale = cur_scale;

	cui_size w = CUI_FILL;
	int def_h = s.orig_h > 0 ? s.orig_h : 240;
	cui_size h = CUI_PX(def_h);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &w);
	if (has_key(opts, "height")) parse_size(get_val(opts, "height"), &h);

	if (s.hidpi) {
		float bw = (w.kind == CUI_SIZE_FIXED) ? w.value
				: (s.last_box_rect.size.x > 0.0f ? s.last_box_rect.size.x : (float)s.orig_w);
		float bh = (h.kind == CUI_SIZE_FIXED) ? h.value
				: (s.last_box_rect.size.y > 0.0f ? s.last_box_rect.size.y : (float)s.orig_h);
		if (std::isfinite(bw) && std::isfinite(bh) && bw > 0.0f && bh > 0.0f) {
			int pw = std::clamp((int)std::round(bw * cur_scale), 16, 8192);
			int ph = std::clamp((int)std::round(bh * cur_scale), 16, 8192);
			Vector2i target(pw, ph);
			Vector2i old_sz = viewport->get_size();
			if (old_sz != target) viewport->set_size(target);
			if (viewport->get_size_2d_override() != Vector2i(0, 0)) viewport->set_size_2d_override(Vector2i(0, 0));
			if (viewport->is_size_2d_override_stretch_enabled()) viewport->set_size_2d_override_stretch(false);
			s.applied_hidpi = true;
			if (old_sz != target) s.force_refresh = true;
		}
	} else if (s.applied_hidpi) {
		restore_slot_viewport_state(s, true);
		s.orig_update_mode = viewport->get_update_mode();
		if (opt_bool(opts, "set_update_always", true) && s.orig_update_mode >= 0 && s.orig_update_mode != (int)SubViewport::UPDATE_ALWAYS) {
			viewport->set_update_mode(SubViewport::UPDATE_ALWAYS);
		}
		s.applied_hidpi = false;
		s.tex = 0;
		s.force_refresh = true;
	}

	double now = sv_now_seconds();
	bool due = s.force_refresh || s.tex == 0 ||
			(s.auto_refresh && (s.refresh_interval <= 0.0f || (now - s.last_pull_sec) >= s.refresh_interval));
	DisplayServer *ds = DisplayServer::get_singleton();
	bool has_gpu_render = ds && ds->get_name() != String("headless");
	if (due && has_gpu_render) {
		Ref<ViewportTexture> vt = viewport->get_texture();
		Ref<Image> img = vt.is_valid() ? vt->get_image() : Ref<Image>();
		if (img.is_valid() && img->get_width() > 0 && img->get_height() > 0) {
			Dictionary iopts;
			iopts["cache_key"] = String("subviewport:") + id;
			iopts["refresh"] = true;
			CuiView::Impl::ImageEntry *entry = nullptr;
			if (impl_->ensure_image_entry(img, iopts, entry) && entry && entry->tex != 0) {
				s.tex = entry->tex;
				s.source_w = entry->w;
				s.source_h = entry->h;
				s.last_pull_sec = now;
				Vector2i cur_sv_size = viewport->get_size();
				s.force_refresh = (entry->w != cur_sv_size.x || entry->h != cur_sv_size.y);
			}
		}
	}

	cui_canvas_opts co;
	co.focusable = false;
	co.component_input = false;
	SubPaintData pd;
	pd.slot = &s;
	std::string canvas_id = "cui_subviewport:" + key;
	cui_canvas_result res = cui_canvas_ex(impl_->ui, impl_->strings.intern(canvas_id), w, h,
			&subviewport_canvas_paint, &pd, sizeof pd, &co);

	s.hovered = res.hovered;
	s.last_submit_sec = now;
	s.submit_seq = impl_->build_seq;
	impl_->dirty = true;
	set_process_input(!impl_->focused_sv_key.empty());

	out["rect"] = s.last_box_rect;
	out["content_rect"] = s.draw_rect;
	out["hovered"] = s.hovered;
	out["focused"] = impl_->focused_sv_key == key;
	out["size"] = viewport->get_size();
	out["valid"] = s.tex != 0;
	return out;
}

void CuiView::Impl::subviewport_prepare_frame() {
	if (subviewport_slots.empty()) {
		if (view_ptr && !focused_sv_key.empty()) {
			focused_sv_key.clear();
			view_ptr->set_process_input(false);
		}
		return;
	}
	double now = sv_now_seconds();
	for (auto &kv : subviewport_slots) {
		SubViewportSlot &s = kv.second;
		bool present = (s.sv_id != 0 && s.submit_seq == build_seq);
		if (!present) {
			if (focused_sv_key == kv.first) focused_sv_key.clear();
			if (capture_sv_key == kv.first) {
				capture_sv_key.clear();
				sv_capture_mask = 0;
			}
			if (last_hover_sv_key == kv.first) last_hover_sv_key.clear();
		}
		if ((now - s.last_submit_sec) > 0.5) {
			if (s.orig_update_mode >= 0) {
				SubViewport *sv_stale = slot_sv(s);
				if (sv_stale && sv_stale->get_update_mode() == SubViewport::UPDATE_ALWAYS) {
					sv_stale->set_update_mode((SubViewport::UpdateMode)s.orig_update_mode);
				}
				s.orig_update_mode = -1;
			}
			continue;
		}
		if (!present) continue;
		SubViewport *sv = slot_sv(s);
		if (!sv) continue;
		Vector2i cur_sz = sv->get_size();
		bool size_lagging = (s.source_w > 0 && s.source_h > 0 && (s.source_w != cur_sz.x || s.source_h != cur_sz.y));
		if (s.force_refresh || size_lagging || s.tex == 0 ||
				(s.auto_refresh && (s.refresh_interval <= 0.0f || (now - s.last_pull_sec) >= s.refresh_interval))) {
			dirty = true;
		}
	}
	if (view_ptr) view_ptr->set_process_input(!focused_sv_key.empty());
}

bool CuiView::Impl::subviewport_input(CuiView *v, const Ref<InputEvent> &event) {
	if (!ui || !v || event.is_null() || subviewport_slots.empty()) return false;

	auto slot_present = [&](const std::string &k) -> bool {
		auto it = subviewport_slots.find(k);
		return it != subviewport_slots.end() && it->second.sv_id != 0 && it->second.submit_seq == build_seq && it->second.interactive;
	};
	if (!focused_sv_key.empty() && !slot_present(focused_sv_key)) {
		focused_sv_key.clear();
		v->set_process_input(false);
	}
	if (!capture_sv_key.empty() && !slot_present(capture_sv_key)) {
		capture_sv_key.clear();
		sv_capture_mask = 0;
	}
	if (!last_hover_sv_key.empty() && !slot_present(last_hover_sv_key)) last_hover_sv_key.clear();

	auto find_key_at = [&](const Vector2 &p, bool prefer_hovered) -> std::string {
		Rect2 view_bounds(0, 0, view_w, view_h);
		if (!view_bounds.has_point(p)) return std::string();
		std::string found;
		for (auto &kv : subviewport_slots) {
			const SubViewportSlot &s = kv.second;
			if (!s.interactive || s.sv_id == 0 || s.submit_seq != build_seq) continue;
			Rect2 r = (s.draw_rect.size.x > 0.0f && s.draw_rect.size.y > 0.0f) ? s.draw_rect : s.last_box_rect;
			if (r.size.x <= 0.0f || r.size.y <= 0.0f || !r.has_point(p)) continue;
			if (s.hovered) return kv.first;
			if (!prefer_hovered || found.empty()) found = kv.first;
		}
		return found;
	};

	auto lookup = [&](const std::string &key, SubViewportSlot **out_s) -> SubViewport * {
		auto it = subviewport_slots.find(key);
		if (it == subviewport_slots.end()) return nullptr;
		SubViewport *sv = slot_sv(it->second);
		if (out_s) *out_s = &it->second;
		return sv;
	};

	Ref<InputEventMouseButton> mb = event;
	if (mb.is_valid()) {
		Vector2 p = mb->get_position();
		MouseButton b = mb->get_button_index();
		uint32_t bit = (uint32_t)b < 32u ? (1u << (uint32_t)b) : 0u;

		if (is_wheel_button(b)) {
			SubViewportSlot *s = nullptr;
			std::string key = find_key_at(p, true);
			SubViewport *sv = key.empty() ? nullptr : lookup(key, &s);
			if (sv && s) {
				push_mapped_mouse_button(this, sv, *s, mb);
				s->force_refresh = true;
				dirty = true;
				v->accept_event();
				return true;
			}
			return false;
		}

		if (mb->is_pressed()) {
			SubViewportSlot *s = nullptr;
			std::string key = find_key_at(p, false);
			SubViewport *sv = key.empty() ? nullptr : lookup(key, &s);
				if (sv && s) {
				focused_sv_key = key;
				v->set_process_input(true);
				capture_sv_key = key;
				sv_capture_mask |= bit;
				if (!v->has_focus()) v->grab_focus();
				if (cui_focused_id(ui) != 0) cui_focus_id(ui, 0);
				if (ime_active) deactivate_ime(v);
				cui_input_mouse_move(ui, p.x, p.y);
				push_mapped_mouse_button(this, sv, *s, mb);
				s->force_refresh = true;
				dirty = true;
				v->accept_event();
				return true;
			}
			focused_sv_key.clear();
			v->set_process_input(false);
			return false;
		}

		if ((sv_capture_mask & bit) != 0) {
			SubViewportSlot *s = nullptr;
			SubViewport *sv = capture_sv_key.empty() ? nullptr : lookup(capture_sv_key, &s);
			sv_capture_mask &= ~bit;
			if (sv_capture_mask == 0) capture_sv_key.clear();
			if (sv && s) {
				push_mapped_mouse_button(this, sv, *s, mb);
				s->force_refresh = true;
				dirty = true;
			}
			v->accept_event();
			return true;
		}
		return false;
	}

	Ref<InputEventMouseMotion> mm = event;
	if (mm.is_valid()) {
		Vector2 p = mm->get_position();
		if (sv_capture_mask != 0 && !capture_sv_key.empty()) {
			SubViewportSlot *s = nullptr;
			SubViewport *sv = lookup(capture_sv_key, &s);
			if (sv && s) {
				push_mapped_motion(this, sv, *s, mm);
				s->force_refresh = true;
				dirty = true;
				v->accept_event();
				return true;
			}
		}
		SubViewportSlot *s = nullptr;
		std::string key = find_key_at(p, false);
		SubViewport *sv = key.empty() ? nullptr : lookup(key, &s);
		if (sv && s) {
			if (!last_hover_sv_key.empty() && last_hover_sv_key != key) {
				SubViewportSlot *old_s = nullptr;
				SubViewport *old_sv = lookup(last_hover_sv_key, &old_s);
				if (old_sv && old_s) push_mapped_motion(this, old_sv, *old_s, mm);
			}
			last_hover_sv_key = key;
			cui_input_mouse_move(ui, p.x, p.y);
			push_mapped_motion(this, sv, *s, mm);
			s->force_refresh = true;
			dirty = true;
			v->accept_event();
			return true;
		}
		if (!last_hover_sv_key.empty()) last_hover_sv_key.clear();
		return false;
	}

	Ref<InputEventPanGesture> pg = event;
	if (pg.is_valid()) {
		SubViewportSlot *s = nullptr;
		std::string key = find_key_at(pg->get_position(), true);
		SubViewport *sv = key.empty() ? nullptr : lookup(key, &s);
		if (sv && s) {
			Ref<InputEventPanGesture> copy = pg->duplicate();
			Vector2 mp = map_to_subviewport(*s, sv, pg->get_position());
			copy->set_position(mp);
			sv_push_to(sv, copy);
			s->force_refresh = true;
			dirty = true;
			v->accept_event();
			return true;
		}
		return false;
	}

	Ref<InputEventMagnifyGesture> mg = event;
	if (mg.is_valid()) {
		SubViewportSlot *s = nullptr;
		std::string key = find_key_at(mg->get_position(), true);
		SubViewport *sv = key.empty() ? nullptr : lookup(key, &s);
		if (sv && s) {
			Ref<InputEventMagnifyGesture> copy = mg->duplicate();
			Vector2 mp = map_to_subviewport(*s, sv, mg->get_position());
			copy->set_position(mp);
			sv_push_to(sv, copy);
			s->force_refresh = true;
			dirty = true;
			v->accept_event();
			return true;
		}
		return false;
	}

	Ref<InputEventKey> k = event;
	if (k.is_valid() && !focused_sv_key.empty()) {
		SubViewportSlot *s = nullptr;
		SubViewport *sv = lookup(focused_sv_key, &s);
		if (sv && s && s->interactive) {
			Ref<InputEventKey> copy = k->duplicate();
			if (copy.is_valid()) {
				sv_push_to(sv, copy);
				s->force_refresh = true;
				dirty = true;
				v->accept_event();
				return true;
			}
		}
	}

	return false;
}

void CuiView::Impl::clear_subviewport_slots(bool restore_state) {
	if (view_ptr) view_ptr->set_process_input(false);
	if (restore_state) {
		for (auto &kv : subviewport_slots) {
			SubViewportSlot &s = kv.second;
			restore_slot_viewport_state(s, s.applied_hidpi);
		}
	}
	subviewport_slots.clear();
	subviewport_queue.clear();
	focused_sv_key.clear();
	capture_sv_key.clear();
	last_hover_sv_key.clear();
	sv_capture_mask = 0;
}

} // namespace godot
