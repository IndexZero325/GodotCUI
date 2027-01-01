#include "cui_view_impl.h"

namespace godot {

void CuiView::image(const Variant &source, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	Impl::ImageEntry *entry = nullptr;
	if (!impl_->ensure_image_entry(source, opts, entry) || !entry || entry->tex == 0) return;

	cui_image_opts o;
	std::memset(&o, 0, sizeof o);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &o.width);
	else o.width = CUI_PX(entry->w);
	if (has_key(opts, "height")) parse_size(get_val(opts, "height"), &o.height);
	else o.height = CUI_PX(entry->h);
	o.radius = opt_float(opts, "radius", 0.0f);
	if (has_key(opts, "tint")) parse_color(get_val(opts, "tint"), &o.tint);
	cui_image_ex(impl_->ui, entry->tex, &o);
}

bool CuiView::image_viewer(const String &id, const Variant &source, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return false;
	Impl::ImageEntry *entry = nullptr;
	if (!impl_->ensure_image_entry(source, opts, entry) || !entry || entry->tex == 0) return false;

	std::string key = to_std(id);
	auto it = impl_->image_views.find(key);
	if (it == impl_->image_views.end()) {
		cui_image_view def = { 0.0f, 0.0f, 0.0f };
		it = impl_->image_views.emplace(key, def).first;
	}
	cui_image_view *view = &it->second;

	cui_image_viewer_opts o;
	std::memset(&o, 0, sizeof o);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &o.width);
	if (has_key(opts, "height")) parse_size(get_val(opts, "height"), &o.height);
	o.max_zoom = opt_float(opts, "max_zoom", 16.0f);
	if (o.max_zoom <= 0.0f) o.max_zoom = 16.0f;
	o.no_toolbar = opt_bool(opts, "no_toolbar", false);
	o.checkerboard = opt_bool(opts, "checkerboard", false);
	return cui_image_viewer_ex(impl_->ui, impl_->strings.intern(id), entry->tex, entry->w, entry->h, view, &o);
}

void CuiView::Impl::clear_image_cache_now() {
	clear_image_cache_pending = false;
	if (ui) {
		for (auto &kv : image_cache) {
			if (kv.second.tex != 0) {
				cui_image_destroy(ui, kv.second.tex);
				kv.second.tex = 0;
			}
		}
	}
	image_cache.clear();
	for (auto &kv : subviewport_slots) {
		kv.second.tex = 0;
		kv.second.source_w = 0;
		kv.second.source_h = 0;
		kv.second.force_refresh = true;
	}
	dirty = true;
}

void CuiView::clear_image_cache() {
	if (!impl_) return;
	if (impl_->building || impl_->in_canvas_paint || cui_end_frame_depth() > 0) {
		impl_->clear_image_cache_pending = true;
		impl_->dirty = true;
		return;
	}
	impl_->clear_image_cache_now();
}

bool CuiView::signature_pad(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return false;
	cui_signature_opts o;
	std::memset(&o, 0, sizeof o);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &o.width);
	else o.width = CUI_FILL;
	o.height = opt_float(opts, "height", 180.0f);
	o.placeholder = opt_utf8(opts, "placeholder", impl_->strings, nullptr);
	if (has_key(opts, "ink")) parse_color(get_val(opts, "ink"), &o.ink);
	return cui_signature_pad_ex(impl_->ui, impl_->strings.intern(id), &o);
}

Dictionary CuiView::get_signature_points(const String &id) const {
	Dictionary d;
	PackedVector2Array pts;
	PackedInt32Array ends;
	int n_strokes = 0;
	if (impl_ && impl_->ui) {
		CharString cs = id.utf8();
		const cui_vec2 *points = nullptr;
		const int *stroke_ends = nullptr;
		int total_pts = cui_signature_points(impl_->ui, cs.get_data(), &points, &stroke_ends, &n_strokes);
		if (total_pts > 0 && points) {
			pts.resize(total_pts);
			for (int i = 0; i < total_pts; i++) {
				pts.set(i, Vector2(points[i].x, points[i].y));
			}
		}
		if (n_strokes > 0 && stroke_ends) {
			int count = n_strokes < 4096 ? n_strokes : 4096;
			ends.resize(count);
			for (int i = 0; i < count; i++) ends.set(i, stroke_ends[i]);
			n_strokes = count;
		} else {
			n_strokes = 0;
		}
	}
	d["points"] = pts;
	d["stroke_ends"] = ends;
	d["stroke_count"] = n_strokes;
	return d;
}

void CuiView::clear_signature(const String &id) {
	if (!impl_ || !impl_->ui) return;
	CharString cs = id.utf8();
	cui_signature_clear(impl_->ui, cs.get_data());
	impl_->dirty = true;
}

void CuiView::emoji(const String &text, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	float sz = clampf(opt_float(opts, "size", 26.0f), 4.0f, 512.0f);
	cui_emoji(impl_->ui, impl_->strings.intern(text), sz);
}

String CuiView::emoji_picker(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return String();
	std::string key = to_std(id);
	auto it = impl_->emoji_pickers.find(key);
	if (it == impl_->emoji_pickers.end()) {
		std::unique_ptr<Impl::EmojiPickerState> st = std::make_unique<Impl::EmojiPickerState>();
		st->recent.resize(1024, 0);
		st->recent[0] = 0;
		st->tone = 0;
		it = impl_->emoji_pickers.emplace(key, std::move(st)).first;
	}
	Impl::EmojiPickerState *st = it->second.get();

	cui_emoji_picker_opts o;
	std::memset(&o, 0, sizeof o);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &o.width);
	o.height = opt_float(opts, "height", 0.0f);
	o.size = opt_float(opts, "size", 0.0f);
	o.recent = st->recent.data();
	o.recent_cap = st->recent.size();
	o.tone = &st->tone;
	o.placeholder = opt_utf8(opts, "placeholder", impl_->strings, nullptr);
	o.empty_text = opt_utf8(opts, "empty_text", impl_->strings, nullptr);
	o.hint = opt_utf8(opts, "hint", impl_->strings, nullptr);
	o.group_names = nullptr;
	o.no_search = opt_bool(opts, "no_search", false);

	const char *res = cui_emoji_picker_ex(impl_->ui, impl_->strings.intern(id), &o);
	return res ? String::utf8(res) : String();
}

bool CuiView::Impl::ensure_image_entry(const Variant &source, const Dictionary &opts, ImageEntry *&out_entry) {
		out_entry = nullptr;
		if (!ui) return false;

		String path;
		bool is_path = false;
		Ref<Image> img;
		if (source.get_type() == Variant::OBJECT) {
			img = source;
			if (img.is_null()) return false;
		} else if (source.get_type() == Variant::STRING || source.get_type() == Variant::STRING_NAME) {
			path = source;
			if (path.is_empty()) return false;
			is_path = true;
		} else {
			return false;
		}

		std::string key;
		if (has_key(opts, "cache_key")) {
			Variant ck = get_val(opts, "cache_key");
			if (ck.get_type() == Variant::STRING || ck.get_type() == Variant::STRING_NAME) {
				String cks = ck;
				if (!cks.is_empty()) key = "k:" + to_std(cks);
			}
		}
		if (key.empty()) {
			if (is_path) key = "p:" + to_std(path);
			else key = "id:" + std::to_string((int64_t)img->get_instance_id());
		}

		bool refresh = opt_bool(opts, "refresh", false);
		auto it = image_cache.find(key);
		if (it != image_cache.end() && it->second.tex != 0 && !refresh) {
			if (is_path || (img->get_width() == it->second.w && img->get_height() == it->second.h)) {
				out_entry = &it->second;
				return true;
			}
		}

		if (is_path) {
			img.instantiate();
			if (img->load(path) != OK || img.is_null()) {
				WARN_PRINT(String("CuiView: failed to load image: ") + path);
				return false;
			}
		}
		int w = img->get_width();
		int h = img->get_height();
		if (w < 1 || h < 1) return false;

		Ref<Image> rgba = img;
		if (rgba->get_format() != Image::FORMAT_RGBA8 || rgba->has_mipmaps()) {
			rgba = img->duplicate();
			if (rgba.is_null()) return false;
			if (rgba->has_mipmaps()) rgba->clear_mipmaps();
			if (rgba->get_format() != Image::FORMAT_RGBA8) rgba->convert(Image::FORMAT_RGBA8);
		}
		w = rgba->get_width();
		h = rgba->get_height();
		if (w < 1 || h < 1) return false;
		PackedByteArray data = rgba->get_data();
		if (data.size() != (int64_t)w * (int64_t)h * 4) return false;

		if (it == image_cache.end()) {
			ImageEntry e;
			e.source_image = rgba;
			e.w = w;
			e.h = h;
			e.tex = cui_image_create(ui, w, h, data.ptr());
			it = image_cache.emplace(key, std::move(e)).first;
		} else {
			ImageEntry &entry = it->second;
			if (entry.tex == 0 || entry.w != w || entry.h != h) {
				if (entry.tex != 0) cui_image_destroy(ui, entry.tex);
				entry.tex = cui_image_create(ui, w, h, data.ptr());
				entry.w = w;
				entry.h = h;
				entry.source_image = rgba;
			} else if (refresh) {
				cui_image_update(ui, entry.tex, 0, 0, w, h, data.ptr(), w * 4);
				entry.source_image = rgba;
			}
		}
		if (it->second.tex == 0) return false;
		out_entry = &it->second;
		return true;
	}

} // namespace godot
