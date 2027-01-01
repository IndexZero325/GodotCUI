#include "cui_view_impl.h"

namespace godot {

bool CuiView::checkbox(const String &id, const String &label_text, bool default_value, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return default_value;
	std::string key = to_std(id);
	bool v = default_value;
	auto it = impl_->bool_state.find(key);
	if (it == impl_->bool_state.end()) {
		impl_->bool_state[key] = default_value;
	} else {
		v = it->second;
	}
	cui_check_opts o;
	parse_check_opts(opts, &o, impl_->strings);
	const char *id_cs = impl_->strings.intern(id);
	cui_push_id(impl_->ui, id_cs);
	bool changed = cui_checkbox_ex(impl_->ui, impl_->strings.intern(label_text), &v, &o);
	cui_pop_id(impl_->ui);
	impl_->bool_state[key] = v;
	if (changed) emit_signal("toggled", id, v);
	return v;
}

bool CuiView::toggle(const String &id, const String &label_text, bool default_value, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return default_value;
	std::string key = to_std(id);
	bool v = default_value;
	auto it = impl_->bool_state.find(key);
	if (it == impl_->bool_state.end()) {
		impl_->bool_state[key] = default_value;
	} else {
		v = it->second;
	}
	cui_check_opts o;
	parse_check_opts(opts, &o, impl_->strings);
	const char *id_cs = impl_->strings.intern(id);
	cui_push_id(impl_->ui, id_cs);
	bool changed = cui_switch_ex(impl_->ui, impl_->strings.intern(label_text), &v, &o);
	cui_pop_id(impl_->ui);
	impl_->bool_state[key] = v;
	if (changed) emit_signal("toggled", id, v);
	return v;
}

float CuiView::slider(const String &id, const String &label_text, float min_value, float max_value, float default_value, const Dictionary &opts) {
	float safe_def = std::isfinite(default_value) ? default_value : 0.0f;
	if (!impl_ || !impl_->ui || !impl_->building) return safe_def;
	double dmin = std::isfinite(min_value) ? (double)min_value : 0.0;
	double dmax = std::isfinite(max_value) ? (double)max_value : 1.0;
	dmin = std::clamp(dmin, -1e30, 1e30);
	dmax = std::clamp(dmax, -1e30, 1e30);
	if (dmin > dmax) std::swap(dmin, dmax);
	float fmin = (float)dmin;
	float fmax = (float)dmax;
	if (fmax <= fmin) {
		fmax = std::nextafter(fmin, std::numeric_limits<float>::infinity());
	}
	double span = (double)fmax - (double)fmin;
	if (!std::isfinite(span) || span <= 0.0) {
		fmin = 0.0f;
		fmax = 1.0f;
	}
	float def = clampf(safe_def, fmin, fmax);
	std::string key = to_std(id);
	float v = def;
	auto it = impl_->float_state.find(key);
	if (it == impl_->float_state.end()) {
		impl_->float_state[key] = def;
	} else {
		v = it->second;
	}
	if (!std::isfinite(v)) v = def;
	v = clampf(v, fmin, fmax);
	cui_slider_opts o;
	parse_slider_opts(opts, &o, impl_->strings);
	const char *id_cs = impl_->strings.intern(id);
	cui_push_id(impl_->ui, id_cs);
	bool changed = cui_slider_ex(impl_->ui, impl_->strings.intern(label_text), &v, fmin, fmax, &o);
	cui_pop_id(impl_->ui);
	if (!std::isfinite(v)) v = def;
	v = clampf(v, fmin, fmax);
	impl_->float_state[key] = v;
	if (changed) emit_signal("slider_changed", id, v);
	return v;
}

int CuiView::select(const String &id, const PackedStringArray &items, int default_index, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return default_index;
	int n = items.size();
	if (n <= 0) return default_index;
	std::string key = to_std(id);
	int idx = clampi(default_index, 0, n - 1);
	auto it = impl_->int_state.find(key);
	if (it == impl_->int_state.end()) {
		impl_->int_state[key] = idx;
	} else {
		idx = clampi(it->second, 0, n - 1);
	}
	std::vector<const char *> ptrs((size_t)n);
	for (int i = 0; i < n; i++) ptrs[(size_t)i] = impl_->strings.intern(items[i]);
	cui_select_opts o;
	parse_select_opts(opts, &o, impl_->strings);
	std::vector<const char *> icons;
	if (has_key(opts, "icons")) {
		Variant iv = get_val(opts, "icons");
		bool is_arr = (iv.get_type() == Variant::ARRAY);
		bool is_psa = (iv.get_type() == Variant::PACKED_STRING_ARRAY);
		if (is_arr || is_psa) {
			Array arr;
			PackedStringArray psa;
			int count = 0;
			if (is_arr) {
				arr = iv;
				count = (int)arr.size();
			} else {
				psa = iv;
				count = (int)psa.size();
			}
			if (count != n) {
				WARN_PRINT_ONCE(String("CuiView: select icons count differs from items count; padding with empty icons or truncating extras."));
			}
			icons.assign((size_t)n, nullptr);
			int m = std::min(count, n);
			for (int i = 0; i < m; i++) {
				String name = is_arr ? String(arr[i]) : psa[i];
				icons[(size_t)i] = icon_cstr(name, impl_->strings);
			}
		}
	}
	if (!icons.empty()) o.icons = icons.data();
	const char *id_cs = impl_->strings.intern(id);
	bool changed = cui_select_ex(impl_->ui, id_cs, ptrs.data(), n, &idx, &o);
	impl_->int_state[key] = idx;
	if (changed) emit_signal("selection_changed", id, idx);
	return idx;
}

String CuiView::input(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return String();
	return impl_->text_field(0, id, opts, this);
}

String CuiView::textarea(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return String();
	return impl_->text_field(1, id, opts, this);
}

String CuiView::search(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return String();
	return impl_->text_field(2, id, opts, this);
}

String CuiView::Impl::text_field(int kind, const String &id, const Dictionary &opts, CuiView *v) {
		std::string key = to_std(id);
		auto it = text_state.find(key);
		bool created = false;
		if (it == text_state.end()) {
			int cap = 1024;
			if (kind == 1) cap = 4096;
			if (has_key(opts, "max_length")) {
				int ml = opt_int(opts, "max_length", 0);
				if (ml > 0) {
					if (ml > 1048576) ml = 1048576;
					int64_t wanted = (int64_t)ml + 1;
					if (wanted < 2) wanted = 2;
					cap = (int)wanted;
				}
			}
			std::vector<char> buf((size_t)cap, 0);
			if (has_key(opts, "text")) {
				String init = get_val(opts, "text");
				CharString cs = init.utf8();
				size_t n = std::min((size_t)cs.length(), buf.size() - 1);
				while (n > 0 && ((unsigned char)cs.get_data()[n] & 0xC0) == 0x80) n--;
				if (n > 0) std::memcpy(buf.data(), cs.get_data(), n);
				buf[n] = 0;
			}
			it = text_state.emplace(key, std::move(buf)).first;
			created = true;
		}
		cui_input_opts o;
		parse_input_opts(opts, &o, strings);
		if (o.autofocus && !v->has_focus() && v->is_inside_tree()) {
			v->call_deferred("grab_focus");
		}
		const char *id_cs = strings.intern(id);
		int flags = 0;
		if (kind == 1) {
			flags = cui_textarea_ex(ui, id_cs, it->second.data(), it->second.size(), &o);
		} else if (kind == 2) {
			flags = cui_search_ex(ui, id_cs, it->second.data(), it->second.size(), &o);
		} else {
			flags = cui_input_ex(ui, id_cs, it->second.data(), it->second.size(), &o);
		}
		String value = String::utf8(it->second.data());
		auto lt = last_text.find(key);
		if (lt == last_text.end()) {
			last_text[key] = value;
		} else if (lt->second != value) {
			lt->second = value;
			if (!created) {
				uint64_t vid = v->get_instance_id();
				uint64_t gen = generation;
				v->emit_signal("text_changed", id, value);
				CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
				if (!cv) return value;
				if (!ui || generation != gen) return value;
				if (flags & CUI_SUBMITTED) v->emit_signal("text_submitted", id, value);
				return value;
			}
		}
		if (flags & CUI_SUBMITTED) {
			uint64_t vid = v->get_instance_id();
			v->emit_signal("text_submitted", id, value);
			(void)Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
		}
		return value;
	}

} // namespace godot
