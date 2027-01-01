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
	uint64_t seq;
};

void subviewport_canvas_paint(cui_ctx *ui, cui_rect r, void *user) {
	SubPaintData *pd = static_cast<SubPaintData *>(user);
	if (!pd || !pd->slot) return;
	CuiView::Impl::SubViewportSlot *s = pd->slot;

	s->last_box_rect = Rect2(r.x, r.y, r.w, r.h);
	s->painted_seq = pd->seq;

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

SubViewport *sv_by_obj_id(uint64_t svid) {
	return Object::cast_to<SubViewport>(ObjectDB::get_instance(svid));
}

void restore_size_override(const CuiView::Impl::SubViewportSlot s) {
	const uint64_t svid = s.sv_id;
	if (svid == 0 || !s.attached || !s.applied_hidpi || s.orig_w <= 0 || s.orig_h <= 0) return;
	bool untouched = false;
	if (SubViewport *sv0 = sv_by_obj_id(svid)) {
		untouched = (s.applied_w <= 0 || (sv0->get_size() == Vector2i(s.applied_w, s.applied_h) &&
			sv0->get_size_2d_override() == Vector2i(s.applied_ov_x, s.applied_ov_y) &&
			sv0->is_size_2d_override_stretch_enabled() == s.applied_ov_st));
	}
	if (!untouched) return;
	if (SubViewport *sv1 = sv_by_obj_id(svid)) sv1->set_size_2d_override(Vector2i(s.orig_ov_w, s.orig_ov_h));
	if (SubViewport *sv2 = sv_by_obj_id(svid)) sv2->set_size_2d_override_stretch(s.orig_ov_stretch);
	if (SubViewport *sv3 = sv_by_obj_id(svid)) sv3->set_size(Vector2i(s.orig_w, s.orig_h));
}

void restore_update_mode(uint64_t svid, int orig_mode) {
	if (svid == 0 || orig_mode < 0) return;
	if (SubViewport *sv = sv_by_obj_id(svid)) {
		if (sv->get_update_mode() == SubViewport::UPDATE_ALWAYS) {
			sv->set_update_mode((SubViewport::UpdateMode)orig_mode);
		}
	}
}

void clear_slot_attach_backup(CuiView::Impl::SubViewportSlot &s) {
	s.orig_w = 0;
	s.orig_h = 0;
	s.orig_ov_w = 0;
	s.orig_ov_h = 0;
	s.orig_ov_stretch = false;
	s.applied_hidpi = false;
	s.applied_w = 0;
	s.applied_h = 0;
	s.applied_ov_x = 0;
	s.applied_ov_y = 0;
	s.applied_ov_st = false;
	s.attached = false;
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
	Impl *const im0 = impl_;
	const uint64_t owner_vid = (uint64_t)get_instance_id();
	const uint64_t owner_gen = im0->generation;
	const std::string key = to_std(id);
	const uint64_t vp_id = viewport ? (uint64_t)viewport->get_instance_id() : 0;

	auto owner_ok = [&]() -> bool {
		CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(owner_vid));
		return cv && cv->impl_ == im0 && im0->generation == owner_gen && im0->ui != nullptr && im0->building;
	};
	auto slot_by_key = [&]() -> CuiView::Impl::Impl::SubViewportSlot * {
		if (!owner_ok()) return nullptr;
		auto it = im0->subviewport_slots.find(key);
		return it == im0->subviewport_slots.end() ? nullptr : &it->second;
	};
	auto fail = [&]() -> Dictionary {
		Dictionary d;
		d["valid"] = false;
		return d;
	};

	Impl::SubViewportSlot *sp = slot_by_key();
	if (!sp) {
		if (!owner_ok()) return fail();
		sp = &im0->subviewport_slots.emplace(key, CuiView::Impl::SubViewportSlot()).first->second;
	}

	if (!viewport) {
		uint64_t old_svid = sp->sv_id;
		if (sp->sv_id != 0 && (sp->attached || sp->orig_update_mode >= 0)) {
			Impl::SubViewportSlot backup = *sp;
			clear_slot_attach_backup(*sp);
			sp->orig_update_mode = -1;
			restore_size_override(backup);
			restore_update_mode(backup.sv_id, backup.orig_update_mode);
		}
		sp = slot_by_key();
		if (!sp) return fail();
		if (sp->sv_id != old_svid) return fail(); // rebound by callback to another viewport
		sp->sv_id = 0;
		sp->orig_update_mode = -1;
		sp->tex = 0;
		sp->source_w = 0;
		sp->source_h = 0;
		sp->hovered = false;
		sp->submit_seq = 0;
		sp->painted_seq = 0;
		sp->draw_rect = Rect2();
		sp->last_box_rect = Rect2();
		sp->force_refresh = true;
		clear_slot_attach_backup(*sp);
		if (im0->focused_sv_key == key) im0->focused_sv_key.clear();
		if (im0->capture_sv_key == key) {
			im0->capture_sv_key.clear();
			im0->sv_capture_mask = 0;
		}
		if (im0->last_hover_sv_key == key) im0->last_hover_sv_key.clear();
		if (owner_ok()) set_process_input(!im0->focused_sv_key.empty());
		return fail();
	}

	bool want_hidpi = opt_bool(opts, "hidpi", true);

	// Bind slot to viewport and capture size/override backup only when hidpi applies it.
	if (sp->sv_id != vp_id) {
		uint64_t old_svid = sp->sv_id;
		int old_um = sp->orig_update_mode;
		if (sp->sv_id != 0 && sp->attached) {
			Impl::SubViewportSlot old_copy = *sp;
			clear_slot_attach_backup(*sp);
			restore_size_override(old_copy);
		}
		if (old_svid != 0) restore_update_mode(old_svid, old_um);
		sp = slot_by_key();
		if (!sp || !owner_ok()) return fail();
		clear_slot_attach_backup(*sp);
		sp->orig_update_mode = -1;
		sp->sv_id = vp_id;
		sp->tex = 0;
		sp->source_w = 0;
		sp->source_h = 0;
		sp->force_refresh = true;
		sp->last_pull_sec = -1000.0;
	}

	if (want_hidpi && !sp->attached) {
		SubViewport *vp0 = sv_by_obj_id(vp_id);
		if (!vp0) return fail();
		Vector2i ov0 = vp0->get_size_2d_override();
		Vector2i sz0 = vp0->get_size();
		bool ovst0 = vp0->is_size_2d_override_stretch_enabled();
		clear_slot_attach_backup(*sp);
		sp->orig_w = sz0.x;
		sp->orig_h = sz0.y;
		sp->orig_ov_w = ov0.x;
		sp->orig_ov_h = ov0.y;
		sp->orig_ov_stretch = ovst0;
		sp->attached = true;
	}

	sp->interactive = opt_bool(opts, "interactive", true);
	sp->auto_refresh = opt_bool(opts, "auto_refresh", true);
	float ri = opt_float(opts, "refresh_interval", 0.0f);
	sp->refresh_interval = std::isfinite(ri) && ri > 0.0f ? ri : 0.0f;
	float rad = opt_float(opts, "radius", 0.0f);
	sp->radius = std::isfinite(rad) && rad > 0.0f ? rad : 0.0f;
	if (has_key(opts, "tint")) {
		cui_color tc = sp->tint;
		if (parse_color(get_val(opts, "tint"), &tc)) sp->tint = tc;
	}
	Variant fv = get_val(opts, "fit");
	if (fv.get_type() == Variant::STRING || fv.get_type() == Variant::STRING_NAME) {
		String f = String(fv).to_lower();
		sp->fit = f == "contain" ? 1 : (f == "cover" ? 2 : 0);
	} else if (fv.get_type() == Variant::INT) {
		sp->fit = std::clamp((int)fv, 0, 2);
	}

	// update_mode backup is managed independently of hidpi size backup.
	bool set_always = opt_bool(opts, "set_update_always", true);
	if (set_always) {
		SubViewport *vp = sv_by_obj_id(vp_id);
		if (!vp) return fail();
		int cur = (int)vp->get_update_mode();
		if (cur != (int)SubViewport::UPDATE_ALWAYS) {
			if (sp->orig_update_mode < 0) sp->orig_update_mode = cur;
			vp->set_update_mode(SubViewport::UPDATE_ALWAYS);
			sp = slot_by_key();
			if (!sp || sp->sv_id != vp_id) return fail();
		}
	} else if (sp->orig_update_mode >= 0) {
		restore_update_mode(vp_id, sp->orig_update_mode);
		sp = slot_by_key();
		if (!sp || sp->sv_id != vp_id) return fail();
		sp->orig_update_mode = -1;
	}

	float cur_scale = im0->scale;
	if (cur_scale <= 0.0f) cur_scale = im0->compute_scale(this);
	if (!std::isfinite(cur_scale) || cur_scale <= 0.0f) cur_scale = 1.0f;

	SubViewport *vp_for_h = sv_by_obj_id(vp_id);
	int cur_vp_h = vp_for_h ? vp_for_h->get_size().y : 240;
	cui_size w = CUI_FILL;
	int def_h = sp->attached && sp->orig_h > 0 ? sp->orig_h : (cur_vp_h > 0 ? cur_vp_h : 240);
	cui_size h = CUI_PX(def_h);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &w);
	if (has_key(opts, "height")) parse_size(get_val(opts, "height"), &h);

	if (want_hidpi) {
		float bw = (w.kind == CUI_SIZE_FIXED) ? w.value
				: (sp->last_box_rect.size.x > 0.0f ? sp->last_box_rect.size.x : (float)sp->orig_w);
		float bh = (h.kind == CUI_SIZE_FIXED) ? h.value
				: (sp->last_box_rect.size.y > 0.0f ? sp->last_box_rect.size.y : (float)sp->orig_h);
		if (std::isfinite(bw) && std::isfinite(bh) && bw > 0.0f && bh > 0.0f) {
			int pw = std::clamp((int)std::round(bw * cur_scale), 16, 8192);
			int ph = std::clamp((int)std::round(bh * cur_scale), 16, 8192);
			Vector2i target(pw, ph);
			SubViewport *vs0 = sv_by_obj_id(vp_id);
			Vector2i old_sz = vs0 ? vs0->get_size() : target;
			if (SubViewport *v1 = sv_by_obj_id(vp_id)) {
				if (v1->get_size() != target) v1->set_size(target);
			}
			sp = slot_by_key();
			if (!sp || sp->sv_id != vp_id) return fail();
			if (SubViewport *v2 = sv_by_obj_id(vp_id)) {
				if (v2->get_size_2d_override() != Vector2i(0, 0)) v2->set_size_2d_override(Vector2i(0, 0));
			}
			sp = slot_by_key();
			if (!sp || sp->sv_id != vp_id) return fail();
			if (SubViewport *v3 = sv_by_obj_id(vp_id)) {
				if (v3->is_size_2d_override_stretch_enabled()) v3->set_size_2d_override_stretch(false);
			}
			sp = slot_by_key();
			if (!sp || sp->sv_id != vp_id) return fail();
			sp->hidpi = true;
			sp->scale = cur_scale;
			sp->applied_hidpi = true;
			sp->applied_w = pw;
			sp->applied_h = ph;
			sp->applied_ov_x = 0;
			sp->applied_ov_y = 0;
			sp->applied_ov_st = false;
			if (old_sz != target) sp->force_refresh = true;
		}
	} else {
		if (sp->applied_hidpi) {
			Impl::SubViewportSlot hcopy = *sp;
			restore_size_override(hcopy);
			sp = slot_by_key();
			if (!sp || sp->sv_id != vp_id) return fail();
			clear_slot_attach_backup(*sp);
			sp->sv_id = vp_id;
			sp->tex = 0;
			sp->source_w = 0;
			sp->source_h = 0;
			sp->force_refresh = true;
		}
		sp->hidpi = false;
		sp->scale = cur_scale;
	}

	sp = slot_by_key();
	if (!sp || sp->sv_id != vp_id) return fail();

	double now = sv_now_seconds();
	bool due = sp->force_refresh || sp->tex == 0 ||
			(sp->auto_refresh && (sp->refresh_interval <= 0.0f || (now - sp->last_pull_sec) >= sp->refresh_interval));
	DisplayServer *ds = DisplayServer::get_singleton();
	bool has_gpu_render = ds && ds->get_name() != String("headless");
	if (due && has_gpu_render) {
		SubViewport *vp = sv_by_obj_id(vp_id);
		Ref<ViewportTexture> vt = vp ? vp->get_texture() : Ref<ViewportTexture>();
		Ref<Image> img = vt.is_valid() ? vt->get_image() : Ref<Image>();
		if (img.is_valid() && img->get_width() > 0 && img->get_height() > 0) {
			Dictionary iopts;
			iopts["cache_key"] = String("subviewport:") + id;
			iopts["refresh"] = true;
			Impl::ImageEntry *entry = nullptr;
			if (im0->ensure_image_entry(img, iopts, entry) && entry && entry->tex != 0) {
				sp = slot_by_key();
				if (!sp || sp->sv_id != vp_id) return fail();
				sp->tex = entry->tex;
				sp->source_w = entry->w;
				sp->source_h = entry->h;
				sp->last_pull_sec = now;
				SubViewport *vp_after = sv_by_obj_id(vp_id);
				Vector2i cur_sv_size = vp_after ? vp_after->get_size() : Vector2i(entry->w, entry->h);
				sp->force_refresh = (entry->w != cur_sv_size.x || entry->h != cur_sv_size.y);
			}
		}
	}

	sp = slot_by_key();
	if (!sp || sp->sv_id != vp_id) return fail();
	sp->last_submit_sec = now;
	sp->submit_seq = im0->build_seq;
	sp->order_seq = ++im0->sv_order_counter;

	if (sp->interactive) {
		cui_canvas_opts co;
		co.focusable = false;
		co.component_input = false;
		SubPaintData pd;
		pd.slot = sp;
		pd.seq = im0->build_seq;
		std::string canvas_id = "cui_subviewport:" + key;
		cui_canvas_ex(im0->ui, im0->strings.intern(canvas_id), w, h,
				&subviewport_canvas_paint, &pd, sizeof pd, &co);
		sp->hovered = cui_last_hovered(im0->ui);
	} else {
		// Passive non-interactive leaf path: preserves fit and non-zero reported geometry without CUI interaction.
		float box_w = (w.kind == CUI_SIZE_FIXED) ? w.value : (sp->last_box_rect.size.x > 0.0f ? sp->last_box_rect.size.x : (float)sp->orig_w);
		float box_h = (h.kind == CUI_SIZE_FIXED) ? h.value : (sp->last_box_rect.size.y > 0.0f ? sp->last_box_rect.size.y : (float)sp->orig_h);
		if (box_w <= 0.0f) box_w = 64.0f;
		if (box_h <= 0.0f) box_h = 64.0f;
		float iw = (float)(sp->source_w > 0 ? sp->source_w : sp->orig_w);
		float ih = (float)(sp->source_h > 0 ? sp->source_h : sp->orig_h);
		if (iw <= 0.0f || ih <= 0.0f) { iw = box_w; ih = box_h; }
		float dw = box_w, dh = box_h;
		if (sp->fit == 1) {
			float fs = std::min(box_w / iw, box_h / ih);
			dw = iw * fs;
			dh = ih * fs;
		}
		if (sp->fit == 1 && (dw < box_w - 0.25f || dh < box_h - 0.25f)) {
			cui_box b;
			std::memset(&b, 0, sizeof b);
			b.dir = CUI_COLUMN;
			b.width = w;
			b.height = h;
			b.align = CUI_ALIGN_CENTER;
			b.justify = CUI_JUSTIFY_CENTER;
			cui_box_begin(im0->ui, &b);
			cui_image_opts io;
			std::memset(&io, 0, sizeof io);
			io.width = CUI_PX(dw);
			io.height = CUI_PX(dh);
			io.radius = sp->radius;
			io.tint = sp->tint;
			cui_image_ex(im0->ui, sp->tex, &io);
			cui_box_end(im0->ui);
		} else {
			cui_image_opts io;
			std::memset(&io, 0, sizeof io);
			io.width = w;
			io.height = h;
			io.radius = sp->radius;
			io.tint = sp->tint;
			cui_image_ex(im0->ui, sp->tex, &io);
		}
		Vector2 prev_pos = sp->last_box_rect.position;
		sp->last_box_rect = Rect2(prev_pos, Vector2(box_w, box_h));
		sp->draw_rect = Rect2(prev_pos.x + (box_w - dw) * 0.5f, prev_pos.y + (box_h - dh) * 0.5f, dw, dh);
		sp->uv_x = 0.0f;
		sp->uv_y = 0.0f;
		sp->uv_w = 1.0f;
		sp->uv_h = 1.0f;
		sp->hovered = false;
	}

	im0->dirty = true;
	if (owner_ok()) set_process_input(!im0->focused_sv_key.empty());

	out["rect"] = sp->last_box_rect;
	out["content_rect"] = sp->draw_rect;
	out["hovered"] = sp->hovered;
	out["focused"] = im0->focused_sv_key == key;
	SubViewport *vp_final = sv_by_obj_id(vp_id);
	out["size"] = vp_final ? vp_final->get_size() : Vector2i(0, 0);
	out["valid"] = sp->tex != 0;
	return out;
}

void CuiView::Impl::subviewport_prepare_frame() {
	Impl *const im0 = this;
	CuiView *vp_init = view_ptr;
	const uint64_t owner_vid = vp_init ? (uint64_t)vp_init->get_instance_id() : 0;
	const uint64_t owner_gen = generation;

	auto owner_ok = [&]() -> bool {
		CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(owner_vid));
		return owner_vid != 0 && cv && cv->impl_ == im0 && im0->generation == owner_gen && im0->ui != nullptr;
	};

	if (subviewport_slots.empty()) {
		if (owner_ok()) im0->view_ptr->set_process_input(false);
		return;
	}
	double now = sv_now_seconds();
	std::vector<std::string> evict_keys;
	std::vector<std::string> detach_keys;

	for (auto &kv : subviewport_slots) {
		SubViewportSlot &s = kv.second;
		bool present = (s.sv_id != 0 && s.submit_seq == build_seq);
		double unsubmitted_for = now - s.last_submit_sec;
		if (!present) {
			if (focused_sv_key == kv.first) focused_sv_key.clear();
			if (capture_sv_key == kv.first) {
				capture_sv_key.clear();
				sv_capture_mask = 0;
			}
			if (last_hover_sv_key == kv.first) last_hover_sv_key.clear();
			if (unsubmitted_for > 2.0) evict_keys.push_back(kv.first);
			else if (unsubmitted_for > 0.5 && (s.attached || s.orig_update_mode >= 0)) detach_keys.push_back(kv.first);
			continue;
		}
		SubViewport *sv = slot_sv(s);
		if (!sv) continue;
		Vector2i cur_sz = sv->get_size();
		bool size_lagging = (s.source_w > 0 && s.source_h > 0 && (s.source_w != cur_sz.x || s.source_h != cur_sz.y));
		if (s.force_refresh || size_lagging || s.tex == 0 ||
				(s.auto_refresh && (s.refresh_interval <= 0.0f || (now - s.last_pull_sec) >= s.refresh_interval))) {
			dirty = true;
		}
	}

	auto find_sp = [&](const std::string &k) -> SubViewportSlot * {
		if (!owner_ok()) return nullptr;
		auto it = im0->subviewport_slots.find(k);
		return it == im0->subviewport_slots.end() ? nullptr : &it->second;
	};

	for (const std::string &k : detach_keys) {
		SubViewportSlot *sp = find_sp(k);
		if (!sp) continue;
		SubViewportSlot copy = *sp;
		clear_slot_attach_backup(*sp);
		sp->orig_update_mode = -1;
		restore_size_override(copy);
		restore_update_mode(copy.sv_id, copy.orig_update_mode);
	}

	for (const std::string &k : evict_keys) {
		SubViewportSlot *sp = find_sp(k);
		if (!sp) continue;
		SubViewportSlot copy = *sp;
		uint64_t svid = copy.sv_id;
		restore_size_override(copy);
		restore_update_mode(svid, copy.orig_update_mode);
		if (!owner_ok()) return;
		auto ci = im0->image_cache.find("k:subviewport:" + k);
		if (ci != im0->image_cache.end()) {
			if (im0->ui && ci->second.tex != 0) cui_image_destroy(im0->ui, ci->second.tex);
			im0->image_cache.erase(ci);
		}
		auto sit = im0->subviewport_slots.find(k);
		if (sit != im0->subviewport_slots.end() && sit->second.sv_id == svid) im0->subviewport_slots.erase(sit);
	}

	if (owner_ok() && im0->view_ptr) im0->view_ptr->set_process_input(!im0->focused_sv_key.empty());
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

	auto find_key_at = [&](const Vector2 &p) -> std::string {
		Rect2 view_bounds(0, 0, view_w, view_h);
		if (!view_bounds.has_point(p)) return std::string();
		std::string best_key;
		uint64_t best_order = 0;
		for (auto &kv : subviewport_slots) {
			const SubViewportSlot &s = kv.second;
			// Hit only slots painted (not culled by CUI clip) in the latest built CUI frame.
			if (!s.interactive || s.sv_id == 0 || s.submit_seq != build_seq || s.painted_seq != build_seq) continue;
			Rect2 r = (s.draw_rect.size.x > 0.0f && s.draw_rect.size.y > 0.0f) ? s.draw_rect : s.last_box_rect;
			if (r.size.x <= 0.0f || r.size.y <= 0.0f || !r.has_point(p)) continue;
			if (best_key.empty() || s.order_seq > best_order) {
				best_key = kv.first;
				best_order = s.order_seq;
			}
		}
		return best_key;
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
			std::string key = find_key_at(p);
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
				std::string key = find_key_at(p);
				SubViewport *sv = key.empty() ? nullptr : lookup(key, &s);
				if (sv && s) {
					focused_sv_key = key;
					v->set_process_input(true);
					capture_sv_key = key;
					sv_capture_mask |= bit;
					if (!v->has_focus()) {
						uint64_t vid = (uint64_t)v->get_instance_id();
						uint64_t gen = generation;
						v->grab_focus();
						CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
						if (!cv || cv->impl_ != this || generation != gen || !ui) return true;
						sv = lookup(key, &s);
						if (!sv || !s || !s->interactive || s->submit_seq != build_seq) return true;
					}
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
		std::string key = find_key_at(p);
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
		std::string key = find_key_at(pg->get_position());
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
		std::string key = find_key_at(mg->get_position());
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
	std::vector<SubViewportSlot> backups;
	if (restore_state) {
		backups.reserve(subviewport_slots.size());
		for (auto &kv : subviewport_slots) backups.push_back(kv.second);
	}
	sv_push_active = false;
	if (view_ptr) view_ptr->set_process_input(false);
	if (cui_end_frame_depth() > 0 && !subviewport_slots.empty()) {
		// Keep map nodes alive for any paint callbacks still queued in this cui_end_frame.
		defer_subviewport_slot_map(subviewport_slots);
	}
	subviewport_slots.clear();
	subviewport_queue.clear();
	focused_sv_key.clear();
	capture_sv_key.clear();
	last_hover_sv_key.clear();
	sv_capture_mask = 0;

	// Restore from value copies after Impl state is already cleared: signal callbacks may reenter
	// clear/stop (map is empty now) or even free this CuiView; do not touch `this` after this loop.
	for (const SubViewportSlot &bk : backups) {
		restore_size_override(bk);
		restore_update_mode(bk.sv_id, bk.orig_update_mode);
	}
}

} // namespace godot
