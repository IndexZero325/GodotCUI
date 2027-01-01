#include "cui_view_impl.h"

namespace godot {

int CuiView::Impl::window_id(CuiView *v) const {
		Window *w = v ? v->get_window() : nullptr;
		return w ? w->get_window_id() : 0;
	}

void CuiView::Impl::clear_preedit(CuiView *v) {
		if (!ime_text.is_empty() || ime_selection != Vector2i(0, 0)) {
			ime_text = String();
			ime_selection = Vector2i(0, 0);
			if (v) v->queue_redraw();
		}
	}

void CuiView::Impl::deactivate_ime(CuiView *v) {
		if (ime_active) {
			DisplayServer *ds = DisplayServer::get_singleton();
			if (ds && ds->has_feature(DisplayServer::FEATURE_IME)) {
				ds->window_set_ime_active(false, window_id(v));
			}
			ime_active = false;
		}
		clear_preedit(v);
	}

void CuiView::Impl::set_preedit(CuiView *v, const String &text, const Vector2i &sel) {
		Vector2i s = text.is_empty() ? Vector2i(0, 0) : sel;
		if (text == ime_text && s == ime_selection) return;
		ime_text = text;
		ime_selection = s;
		if (v) v->queue_redraw();
	}

Vector2 CuiView::Impl::caret_to_window_px(CuiView *v) const {
		Viewport *vp = v->get_viewport();
		Transform2D stretch = vp ? vp->get_stretch_transform() : Transform2D();
		Transform2D gt = v->get_global_transform_with_canvas();
		Transform2D local_to_win = stretch * gt;
		Vector2 local(ime_caret.x, ime_caret.y + ime_caret.h * 0.5f);
		Vector2 pos = local_to_win.xform(local);
		Window *win = v->get_window();
		if (win) {
			if (win->is_embedded()) {
				// Recover the popup base origin in logical canvas space (without stretch),
				// then map its offset into the post-stretch window pixel space of pos.
				if (std::fabs(gt.determinant()) > 1e-12f) {
					Transform2D base = v->get_screen_transform() * gt.affine_inverse();
					pos += stretch.basis_xform(base.get_origin());
				}
			}
			pos = win->get_screen_transform().xform(pos);
		}
		return pos;
	}

void CuiView::Impl::update_ime_after_frame(CuiView *v) {
		DisplayServer *ds = DisplayServer::get_singleton();
		if (!ds || !ds->has_feature(DisplayServer::FEATURE_IME)) {
			ime_active = false;
			return;
		}
		bool want = ime_enabled && ime_caret_valid && v->has_focus() && v->is_visible_in_tree() && window_focused;
		if (want) {
			int wid = window_id(v);
			if (!ime_active) {
				ds->window_set_ime_active(true, wid);
				ime_active = true;
			}
			Vector2 p = caret_to_window_px(v);
			ds->window_set_ime_position(Vector2i((int32_t)std::lround(p.x), (int32_t)std::lround(p.y)), wid);
		} else if (ime_active) {
			deactivate_ime(v);
		}
	}

Ref<Font> CuiView::Impl::get_preedit_font() {
		if (preedit_font.is_valid() || preedit_font_tried) return preedit_font;
		preedit_font_tried = true;
		if (!cjk_font_path.is_empty()) {
			Ref<FontFile> ff;
			ff.instantiate();
			if (ff->load_dynamic_font(cjk_font_path) == OK) {
				preedit_font = ff;
				return preedit_font;
			}
		}
		Ref<SystemFont> sf;
		sf.instantiate();
		PackedStringArray names;
		names.push_back("Microsoft YaHei");
		names.push_back("PingFang SC");
		names.push_back("Noto Sans CJK SC");
		names.push_back("Noto Sans SC");
		names.push_back("WenQuanYi Micro Hei");
		names.push_back("sans-serif");
		sf->set_font_names(names);
		sf->set_allow_system_fallback(true);
		preedit_font = sf;
		return preedit_font;
	}

void CuiView::Impl::draw_preedit(CuiView *v) {
		Ref<Font> font = get_preedit_font();
		if (font.is_null()) return;
		float fs = 13.0f * (font_scale > 0.0f ? font_scale : 1.0f);
		if (ui) {
			cui_theme *t = cui_theme_get(ui);
			if (t && t->text_body > 0.0f) fs = t->text_body * (font_scale > 0.0f ? font_scale : 1.0f);
		}
		int fsz = std::max(8, (int)std::lround(fs));
		float asc = font->get_ascent(fsz);
		float desc = font->get_descent(fsz);
		float x = ime_caret.x;
		float y = ime_caret.y;
		float h = std::max(8.0f, ime_caret.h);
		float baseline = y + (h + asc - desc) * 0.5f;

		Color fg = dark_mode ? Color(0.95f, 0.95f, 0.96f, 1.0f) : Color(0.09f, 0.09f, 0.11f, 1.0f);
		Color accent = dark_mode ? Color(0.55f, 0.72f, 1.0f, 1.0f) : Color(0.16f, 0.38f, 0.92f, 1.0f);
		if (ui) {
			fg = from_cui_color(cui_token_color(ui, CUI_TOKEN_FOREGROUND));
			accent = from_cui_color(cui_token_color(ui, CUI_TOKEN_ACCENT));
		}

		String pre = ime_text;
		int n = pre.length();
		int cursor = clampi(ime_selection.x, 0, n);
		int sel_len = std::max(0, ime_selection.y);
		auto prefix_w = [&](int cp) -> float {
			if (cp <= 0) return 0.0f;
			return font->get_string_size(pre.substr(0, cp), HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x;
		};
		float total = font->get_string_size(pre, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x;
		if (sel_len > 0) {
			int s = cursor;
			int e = sel_len > n - cursor ? n : cursor + sel_len;
			float x0 = prefix_w(s);
			float x1 = prefix_w(e);
			Color hl = accent;
			hl.a = 0.25f;
			v->draw_rect(Rect2(x + x0, y + 1.0f, std::max(1.0f, x1 - x0), std::max(1.0f, h - 2.0f)), hl, true);
		}
		float cx = prefix_w(cursor);
		v->draw_string(font, Vector2(x, baseline), pre, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, fg);
		v->draw_line(Vector2(x, baseline + 2.0f), Vector2(x + total, baseline + 2.0f), accent, 1.0f);
		v->draw_line(Vector2(x + cx, y + 2.0f), Vector2(x + cx, y + h - 2.0f), accent, 2.0f);
	}

float CuiView::Impl::compute_scale(CuiView *v) const {
		Viewport *vp = v->get_viewport();
		Transform2D gt = v->get_global_transform_with_canvas();
		Transform2D t = (vp ? vp->get_stretch_transform() : Transform2D()) * gt;
		Vector2 sc = t.get_scale();
		float s = (std::fabs(sc.x) + std::fabs(sc.y)) * 0.5f;
		if (!std::isfinite(s) || !(s > 0.0f)) s = 1.0f;
		return clampf(s, 0.5f, 4.0f);
	}

void CuiView::Impl::update_texture() {
		if (px_w <= 0 || px_h <= 0) return;
		if ((int64_t)pixels.size() != (int64_t)px_w * (int64_t)px_h * 4) return;
		bool size_changed = image.is_null() || image->get_width() != px_w || image->get_height() != px_h;
		if (size_changed) {
			image = Image::create_from_data(px_w, px_h, false, Image::FORMAT_RGBA8, pixels);
			if (image.is_null()) return;
			texture = ImageTexture::create_from_image(image);
			return;
		}
		image->set_data(px_w, px_h, false, Image::FORMAT_RGBA8, pixels);
		if (texture.is_null() || (int)texture->get_size().x != px_w || (int)texture->get_size().y != px_h) {
			texture = ImageTexture::create_from_image(image);
		} else {
			texture->update(image);
		}
	}

bool CuiView::Impl::ensure_pixel_buffer(int w, int h) {
		if (w < 1 || w > 8192 || h < 1 || h > 8192) return false;
		int64_t needed = (int64_t)w * (int64_t)h * 4;
		if ((int64_t)pixels.size() != needed) {
			if (pixels.resize(needed) != 0) return false;
		}
		if ((int64_t)pixels.size() != needed) return false;
		return pixels.ptrw() != nullptr;
	}

void CuiView::Impl::process(CuiView *v, double delta) {
		flush_deferred_cui_teardowns();
		uint64_t pv_id = (uint64_t)v->get_instance_id();
		uint64_t pv_gen = generation;
		auto owner_alive = [&]() -> bool {
			CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(pv_id));
			return cv && cv->impl_ == this && generation == pv_gen;
		};
		flush_pending_accessibility_free();
		if (ui) update_trackpad_phase();
		if (!ui || !v->is_visible_in_tree()) {
			subviewport_queue.clear();
			return;
		}
		if (tick_callback.is_valid()) {
			tick_callback.call(delta);
			if (!owner_alive()) return;
			if (!ui || !v->is_visible_in_tree()) return;
		}
		apply_reduced_motion();
		if (!(delta > 0.0)) delta = 1.0 / 60.0;
		if (delta > 0.25) delta = 0.25;
		Size2 sz = v->get_size();
		if (!std::isfinite(sz.x) || !std::isfinite(sz.y)) return;
		if (sz.x < 1.0f || sz.y < 1.0f) return;

		float fw = sz.x, fh = sz.y;
		float use_scale = compute_scale(v);
		float pw = fw * use_scale, ph = fh * use_scale;
		if (!std::isfinite(pw) || !std::isfinite(ph) || pw > 8192.0f || ph > 8192.0f) {
			double s = std::min(8192.0 / (double)fw, 8192.0 / (double)fh);
			if (std::isfinite(s) && s > 0.0) use_scale = (float)s;
			pw = fw * use_scale;
			ph = fh * use_scale;
		}
		int w = (int)(pw + 0.5f);
		int h = (int)(ph + 0.5f);
		if (w < 1 || h < 1 || w > 8192 || h > 8192) return;
		bool resized = (w != px_w || h != px_h || std::fabs(use_scale - scale) > 0.0005f || fw != view_w || fh != view_h);

		double elapsed = idle_time + delta;
		flush_subviewport_queue();
		if (!owner_alive()) return;
		if (!ui || !v->is_visible_in_tree()) return;
		subviewport_prepare_frame();
		if (!owner_alive()) return;
		if (!ui || !v->is_visible_in_tree()) return;
		if (clear_image_cache_pending) clear_image_cache_now();
		if (!ui || !v->is_visible_in_tree()) return;
		if (!resized && !dirty && !first_frame && !cui_needs_redraw(ui)) {
			bool wake_due = wakeup >= 0.0f && elapsed >= (double)wakeup;
			if (!wake_due) {
				idle_time = elapsed;
				return;
			}
		}

		if (resized) {
			if (w != px_w || h != px_h) {
				if (!ensure_pixel_buffer(w, h)) {
					dirty = true;
					return;
				}
				px_w = w;
				px_h = h;
			}
			scale = use_scale;
			view_w = fw;
			view_h = fh;
			// The pixel buffer may have moved or changed size: start from a full frame.
			cui_sw_set_incremental(sw, true);
		}
		cui_set_viewport(ui, view_w, view_h, scale);

		uint64_t vid = v->get_instance_id();
		uint64_t gen = generation;
		ime_caret_valid = false;
		open_blocks.clear();
		strings.clear();
		arena_blocks.clear();
		ext_scopes.clear();
		cui_begin_frame(ui, (float)elapsed);
		building = true;
		++build_seq;
		if (frame_callback.is_valid()) {
			frame_callback.call();
		} else {
			cui_box b;
			std::memset(&b, 0, sizeof b);
			b.dir = CUI_COLUMN;
			b.pad = 24.0f;
			b.gap = 8.0f;
			cui_column_begin(ui, &b);
			cui_heading(ui, "CuiView", 2);
			cui_secondary(ui, "Set frame_callback to build a CUI interface.");
			cui_box_end(ui);
		}
		// The callback or a signal it emitted may have freed the view (destroying
		// this Impl) or removed it from the tree (stopping the CUI context).
		// Verify the ObjectDB instance before touching `this` or `v` at all.
		CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
		if (!cv || cv->impl_ != this) return;
		if (!ui || generation != gen) {
			building = false;
			return;
		}
		close_ext_scopes();
		while (!open_blocks.empty()) {
			Block b = open_blocks.back();
			open_blocks.pop_back();
			if (b == BLOCK_COLUMN) cui_box_end(ui);
			else if (b == BLOCK_ROW) cui_box_end(ui);
			else if (b == BLOCK_BOX) cui_box_end(ui);
			else if (b == BLOCK_TITLE_BAR) cui_title_bar_end(ui);
			else cui_scroll_end(ui);
		}
		building = false;
		cui_end_frame_depth_enter();
		cui_end_frame(ui);
		cui_end_frame_depth_exit();
		flush_deferred_cui_teardowns();
		CuiView *cv_end = Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
		if (!cv_end || cv_end->impl_ != this) return;
		if (!ui || generation != gen) return;
		if (restart_pending) {
			cui_id f = v->has_focus() ? cui_focused_id(ui) : 0;
			stop(v, false);
			if (f != 0) restart_focus_id = f;
			else if (!v->has_focus()) restart_focus_id = 0;
			start(v);
			return;
		}
		restart_focus_id = 0;

		update_ime_after_frame(v);

		const cui_draw_data *dd = cui_get_draw_data(ui);
		if (dd) {
			// CUI rounds vw * scale to pixels; keep the buffer in lockstep even if
			// a future CUI changes its rounding rule.
			if (dd->width_px != px_w || dd->height_px != px_h) {
				if (dd->width_px < 1 || dd->width_px > 8192 || dd->height_px < 1 || dd->height_px > 8192) return;
				if (!ensure_pixel_buffer(dd->width_px, dd->height_px)) {
					dirty = true;
					return;
				}
				px_w = dd->width_px;
				px_h = dd->height_px;
				cui_sw_set_incremental(sw, true);
			}
			if (px_w > 0 && px_h > 0) {
				auto t0 = std::chrono::steady_clock::now();
				cui_sw_render(sw, dd, pixels.ptrw(), px_w, px_h, px_w * 4, CUI_SW_RGBA);
				auto t1 = std::chrono::steady_clock::now();
				int dx = 0, dy = 0, dw = 0, dh = 0;
				bool damaged = cui_sw_last_damage(sw, &dx, &dy, &dw, &dh);
				if (damaged || texture.is_null()) {
					auto t2 = std::chrono::steady_clock::now();
					update_texture();
					auto t3 = std::chrono::steady_clock::now();
					stat_upload_ms = ms_since(t2, t3);
					v->queue_redraw();
				}
				stat_render_ms = ms_since(t0, t1);
				stat_draw_calls = dd->command_count;
				stat_vertices = dd->vertex_count;
				stat_indices = dd->index_count;
			}
		}
		stat_frames++;
		if (accessibility_enabled) v->queue_accessibility_update();
		wakeup = cui_next_wakeup(ui);
		idle_time = 0.0;
		dirty = false;
		first_frame = false;
	}

void CuiView::Impl::draw(CuiView *v) {
		if (texture.is_valid()) {
			v->draw_texture_rect(texture, Rect2(Vector2(0, 0), v->get_size()), false);
		}
		if (ime_enabled && !ime_text.is_empty() && ime_caret_valid) {
			draw_preedit(v);
		}
	}

} // namespace godot
