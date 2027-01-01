#include "cui_ext.h"

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/object.hpp>
#include <godot_cpp/godot.hpp>
#include <godot_cpp/variant/rect2.hpp>
#include <godot_cpp/variant/vector2.hpp>

#include <cstring>

namespace godot {

namespace {

struct CanvasUserData {
	uint64_t vid = 0;
	uint64_t gen = 0;
	char key[512] = {};
};

std::string bounded_key(const char *s, size_t cap) {
	if (!s) return std::string();
	size_t n = 0;
	while (n < cap && s[n] != '\0') n++;
	return std::string(s, n);
}

class CuiExtMethodBind : public MethodBind {
	std::string mname;

public:
	explicit CuiExtMethodBind(const std::string &p_mname, const StringName &sn) : mname(p_mname) {
		_set_vararg(true);
		_set_returns(true);
		_generate_argument_types(1);
		set_argument_count(0);
		set_instance_class(CuiView::get_class_static());
		set_name(sn);
	}

	Variant call(GDExtensionClassInstancePtr p_instance, const GDExtensionConstVariantPtr *p_args, GDExtensionInt p_argument_count, GDExtensionCallError &r_error) const override {
		r_error.error = GDEXTENSION_CALL_OK;
		CuiView *cv = reinterpret_cast<CuiView *>(p_instance);
		if (!cv) {
			r_error.error = GDEXTENSION_CALL_ERROR_INSTANCE_IS_NULL;
			return Variant();
		}
		Array args;
		for (int i = 0; i < p_argument_count; i++) {
			args.push_back(*reinterpret_cast<const Variant *>(p_args[i]));
		}
		return cv->cui_call(String::utf8(mname.c_str()), args);
	}

	void ptrcall(GDExtensionClassInstancePtr, const GDExtensionConstTypePtr *, GDExtensionTypePtr) const override {
		ERR_FAIL();
	}

	GDExtensionClassMethodArgumentMetadata get_argument_metadata(int) const override {
		return GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE;
	}

protected:
	GDExtensionVariantType gen_argument_type(int) const override { return GDEXTENSION_VARIANT_TYPE_NIL; }
	PropertyInfo gen_argument_type_info(int) const override {
		return make_property_info(Variant::Type::NIL, StringName(), PROPERTY_HINT_NONE, "", PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_NIL_IS_VARIANT);
	}
};

void register_methodbind_with_godot(MethodBind *p_method) {
	LocalVector<GDExtensionVariantPtr> def_args;
	const LocalVector<Variant> &def_args_val = p_method->get_default_arguments();
	def_args.resize(def_args_val.size());
	for (size_t i = 0; i < def_args_val.size(); i++) {
		def_args[i] = (GDExtensionVariantPtr)&def_args_val[i];
	}

	LocalVector<PropertyInfo> info_list = p_method->get_arguments_info_list();
	LocalVector<GDExtensionClassMethodArgumentMetadata> meta_list = p_method->get_arguments_metadata_list();
	LocalVector<GDExtensionPropertyInfo> gd_info;
	gd_info.resize(info_list.size());
	for (size_t i = 0; i < info_list.size(); i++) {
		const PropertyInfo &info = info_list[i];
		gd_info[i] = GDExtensionPropertyInfo{
				static_cast<GDExtensionVariantType>(info.type),
				info.name._native_ptr(),
				info.class_name._native_ptr(),
				info.hint,
				info.hint_string._native_ptr(),
				info.usage,
		};
	}

	GDExtensionPropertyInfo *ret_info = gd_info.ptr();
	GDExtensionClassMethodArgumentMetadata *ret_meta = meta_list.ptr();
	GDExtensionPropertyInfo *arg_info = gd_info.size() > 1 ? gd_info.ptr() + 1 : nullptr;
	GDExtensionClassMethodArgumentMetadata *arg_meta = meta_list.size() > 1 ? meta_list.ptr() + 1 : nullptr;

	StringName cls_name = CuiView::get_class_static();
	StringName name = p_method->get_name();
	GDExtensionClassMethodInfo mi = {
		name._native_ptr(),
		p_method,
		MethodBind::bind_call,
		MethodBind::bind_ptrcall,
		p_method->get_hint_flags(),
		(GDExtensionBool)p_method->has_return(),
		ret_info,
		*ret_meta,
		(uint32_t)p_method->get_argument_count(),
		arg_info,
		arg_meta,
		(uint32_t)p_method->get_default_argument_count(),
		def_args.size() ? def_args.ptr() : nullptr,
	};
	gdextension_interface::classdb_register_extension_class_method(gdextension_interface::library, cls_name._native_ptr(), &mi);
}

template <typename T>
const T *store_vec(CuiView::Impl *im, const std::vector<T> &vals) {
	T *dst = cui_ext::arena_vec<T>(im, vals.size());
	if (dst && !vals.empty()) std::memcpy(dst, vals.data(), sizeof(T) * vals.size());
	return dst;
}

} // namespace

namespace cui_ext {

namespace {
std::vector<RegBuilder> &reg_builders() {
	static std::vector<RegBuilder> b;
	return b;
}
void core_build(RegList &out);
} // namespace

void add_registrar(RegBuilder fn) { reg_builders().push_back(fn); }

const RegList &get_registry() {
	static RegList reg = [] {
		RegList r;
		core_build(r);
		auto &bs = reg_builders();
		for (RegBuilder b : bs) {
			if (b) b(r);
		}
		return r;
	}();
	return reg;
}

void bind_ext_class_methods() {
	for (const auto &item : get_registry()) {
		const std::string &mname = std::get<0>(item);
		String gd_name = String::utf8(mname.c_str());
		StringName sn = StringName(gd_name);
		if (ClassDB::get_method(StringName("CuiView"), sn) != nullptr) {
			gd_name = String("ui_") + gd_name;
			sn = StringName(gd_name);
			if (ClassDB::get_method(StringName("CuiView"), sn) != nullptr) continue;
		}
		auto *bind = new CuiExtMethodBind(mname, sn);
		register_methodbind_with_godot(bind);
	}
}

bool ready(CuiView::Impl *im) { return im && im->ui && im->building; }
bool ready_ui(CuiView::Impl *im) { return im && im->ui != nullptr; }
bool ready_canvas(CuiView::Impl *im) { return im && im->ui && (im->building || im->in_canvas_paint); }

Variant arg(const Array &a, int i, const Variant &def) {
	return (i >= 0 && i < a.size()) ? a[i] : def;
}

String sarg(const Array &a, int i, const String &def) {
	Variant v = arg(a, i, def);
	return v.get_type() == Variant::NIL ? def : String(v);
}

std::string stdarg(const Array &a, int i, const char *def) {
	String s = sarg(a, i, String::utf8(def ? def : ""));
	return to_std(s);
}

const char *cstr(CuiView::Impl *im, const Array &a, int i, const char *def) {
	if (!im) return def ? def : "";
	return im->strings.intern(stdarg(a, i, def ? def : ""));
}

int iarg(const Array &a, int i, int def) { return (int)(int64_t)arg(a, i, def); }
float farg(const Array &a, int i, float def) { return (float)(double)arg(a, i, def); }
double dblarg(const Array &a, int i, double def) { return (double)arg(a, i, def); }
bool barg(const Array &a, int i, bool def) { return (bool)arg(a, i, def); }
Dictionary darg(const Array &a, int i) {
	Variant v = arg(a, i, Dictionary());
	return v.get_type() == Variant::DICTIONARY ? Dictionary(v) : Dictionary();
}
Array aarg(const Array &a, int i) {
	Variant v = arg(a, i, Array());
	return v.get_type() == Variant::ARRAY ? Array(v) : Array();
}
int eint(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return (int)(int64_t)v;
	if (v.get_type() == Variant::BOOL) return (bool)v ? 1 : 0;
	return def;
}

cui_color acolor(const Variant &v, cui_color def) {
	cui_color out = def;
	if (parse_color(v, &out)) return out;
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s.begins_with("#")) {
			Color c = Color(s);
			return to_cui_color(c);
		}
	}
	if (v.get_type() == Variant::ARRAY) {
		Array arr = v;
		if (arr.size() >= 3) {
			Color c = arr.size() >= 4 ? Color((float)arr[0], (float)arr[1], (float)arr[2], (float)arr[3]) : Color((float)arr[0], (float)arr[1], (float)arr[2], 1.0f);
			return to_cui_color(c);
		}
	}
	return def;
}

cui_size asize(const Variant &v, cui_size def) {
	cui_size out = def;
	if (parse_size(v, &out)) return out;
	if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		out.kind = (cui_size_kind)(int)d.get("kind", (int)CUI_SIZE_FIXED);
		out.value = (float)(double)d.get("value", 0.0);
		return out;
	}
	return def;
}

cui_vec2 avec2(const Variant &v, cui_vec2 def) {
	cui_vec2 out = def;
	if (v.get_type() == Variant::VECTOR2) {
		Vector2 p = v;
		out.x = p.x;
		out.y = p.y;
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		if (a.size() >= 2) {
			out.x = (float)(double)a[0];
			out.y = (float)(double)a[1];
		}
	} else if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		out.x = (float)(double)d.get("x", def.x);
		out.y = (float)(double)d.get("y", def.y);
	}
	return out;
}

cui_rect arect(const Variant &v, cui_rect def) {
	cui_rect out = def;
	if (v.get_type() == Variant::RECT2) {
		Rect2 r = v;
		out.x = r.position.x;
		out.y = r.position.y;
		out.w = r.size.width;
		out.h = r.size.height;
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		if (a.size() >= 4) {
			out.x = (float)(double)a[0];
			out.y = (float)(double)a[1];
			out.w = (float)(double)a[2];
			out.h = (float)(double)a[3];
		}
	} else if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		out.x = (float)(double)d.get("x", def.x);
		out.y = (float)(double)d.get("y", def.y);
		out.w = (float)(double)d.get("w", def.w);
		out.h = (float)(double)d.get("h", def.h);
	}
	return out;
}

cui_corners acorners(const Variant &v, cui_corners def) {
	cui_corners out = def;
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) {
		float r = (float)(double)v;
		out.tl = out.tr = out.br = out.bl = r;
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		if (a.size() >= 4) {
			out.tl = (float)(double)a[0];
			out.tr = (float)(double)a[1];
			out.br = (float)(double)a[2];
			out.bl = (float)(double)a[3];
		}
	} else if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		out.tl = (float)(double)d.get("tl", def.tl);
		out.tr = (float)(double)d.get("tr", def.tr);
		out.br = (float)(double)d.get("br", def.br);
		out.bl = (float)(double)d.get("bl", def.bl);
	}
	return out;
}

Dictionary rect_dict(cui_rect r) {
	Dictionary d;
	d["x"] = r.x;
	d["y"] = r.y;
	d["w"] = r.w;
	d["h"] = r.h;
	return d;
}

Dictionary size_dict(cui_size s) {
	Dictionary d;
	d["kind"] = (int)s.kind;
	d["value"] = s.value;
	return d;
}

const char *cstr_opt(CuiView::Impl *im, const Dictionary &d, const char *key, const char *def) {
	if (!im || !has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	String s = v;
	return im->strings.intern(to_std(s));
}

const char *cstr_opt_null(CuiView::Impl *im, const Dictionary &d, const char *key) {
	if (!im || !has_key(d, key)) return nullptr;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	String s = v;
	return im->strings.intern(to_std(s));
}

const char *icon_opt_ext(CuiView::Impl *im, const Dictionary &d, const char *key) {
	if (!im || !has_key(d, key)) return nullptr;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	return icon_cstr(String(v), im->strings);
}

bool *bstate(CuiView::Impl *im, const String &id, bool def) {
	auto key = to_std(id);
	auto it = im->bool_state.find(key);
	if (it == im->bool_state.end()) {
		it = im->bool_state.emplace(key, def).first;
	}
	return &it->second;
}

float *fstate(CuiView::Impl *im, const String &id, float def) {
	auto key = to_std(id);
	auto it = im->float_state.find(key);
	if (it == im->float_state.end()) {
		it = im->float_state.emplace(key, def).first;
	}
	return &it->second;
}

int *istate(CuiView::Impl *im, const String &id, int def) {
	auto key = to_std(id);
	auto it = im->int_state.find(key);
	if (it == im->int_state.end()) {
		it = im->int_state.emplace(key, def).first;
	}
	return &it->second;
}

char *tstate(CuiView::Impl *im, const String &id, size_t cap, const String &init, size_t *actual_cap) {
	if (cap < 2) cap = 2;
	if (cap > 4 * 1024 * 1024) cap = 4 * 1024 * 1024;
	auto key = to_std(id);
	auto it = im->text_state.find(key);
	if (it == im->text_state.end() || it->second.empty()) {
		std::vector<char> v(cap, 0);
		CharString cs = init.utf8();
		const char *p = cs.get_data();
		size_t n = p ? std::strlen(p) : 0;
		if (n >= cap) n = cap - 1;
		if (n > 0) std::memcpy(v.data(), p, n);
		v[n] = 0;
		it = im->text_state.insert_or_assign(key, std::move(v)).first;
	}
	if (actual_cap) *actual_cap = it->second.size();
	return it->second.data();
}

String tstate_str(CuiView::Impl *im, const String &id) {
	if (!im) return String();
	auto it = im->text_state.find(to_std(id));
	if (it == im->text_state.end() || it->second.empty()) return String();
	size_t n = 0;
	while (n < it->second.size() && it->second[n] != '\0') n++;
	return String::utf8(it->second.data(), (int)n);
}

const float *arr_f32(CuiView::Impl *im, const Variant &v, int *count) {
	std::vector<float> vals;
	if (v.get_type() == Variant::PACKED_FLOAT32_ARRAY) {
		PackedFloat32Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back(a[i]);
	} else if (v.get_type() == Variant::PACKED_FLOAT64_ARRAY) {
		PackedFloat64Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back((float)a[i]);
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back((float)(double)a[i]);
	}
	if (count) *count = (int)vals.size();
	return store_vec(im, vals);
}

const double *arr_f64(CuiView::Impl *im, const Variant &v, int *count) {
	std::vector<double> vals;
	if (v.get_type() == Variant::PACKED_FLOAT64_ARRAY) {
		PackedFloat64Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back(a[i]);
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back((double)a[i]);
	}
	if (count) *count = (int)vals.size();
	return store_vec(im, vals);
}

const int *arr_i32(CuiView::Impl *im, const Variant &v, int *count) {
	std::vector<int> vals;
	if (v.get_type() == Variant::PACKED_INT32_ARRAY) {
		PackedInt32Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back(a[i]);
	} else if (v.get_type() == Variant::PACKED_INT64_ARRAY) {
		PackedInt64Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back((int)a[i]);
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back((int)(int64_t)a[i]);
	}
	if (count) *count = (int)vals.size();
	return store_vec(im, vals);
}

const char *const *arr_str(CuiView::Impl *im, const Variant &v, int *count) {
	std::vector<const char *> ptrs;
	if (v.get_type() == Variant::PACKED_STRING_ARRAY) {
		PackedStringArray a = v;
		for (int i = 0; i < a.size(); i++) ptrs.push_back(im->strings.intern(to_std(a[i])));
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) ptrs.push_back(im->strings.intern(to_std(String(a[i]))));
	}
	if (count) *count = (int)ptrs.size();
	if (ptrs.empty()) return nullptr;
	const char **dst = arena_vec<const char *>(im, ptrs.size());
	std::memcpy(dst, ptrs.data(), sizeof(const char *) * ptrs.size());
	return dst;
}

const cui_vec2 *arr_vec2(CuiView::Impl *im, const Variant &v, int *count) {
	std::vector<cui_vec2> vals;
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) {
			cui_vec2 z = { 0.0f, 0.0f };
			vals.push_back(avec2(a[i], z));
		}
	} else if (v.get_type() == Variant::PACKED_VECTOR2_ARRAY) {
		PackedVector2Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back(cui_vec2{ a[i].x, a[i].y });
	}
	if (count) *count = (int)vals.size();
	return store_vec(im, vals);
}

const cui_color *arr_color(CuiView::Impl *im, const Variant &v, int *count) {
	std::vector<cui_color> vals;
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back(acolor(a[i], cui_color{ 255, 255, 255, 255 }));
	} else if (v.get_type() == Variant::PACKED_COLOR_ARRAY) {
		PackedColorArray a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back(to_cui_color(a[i]));
	}
	if (count) *count = (int)vals.size();
	return store_vec(im, vals);
}

void push_scope(CuiView::Impl *im, const std::string &tag, std::function<void(cui_ctx *)> closer) {
	if (!im) return;
	im->ext_scopes.emplace_back(tag, std::move(closer));
}

bool pop_scope(CuiView::Impl *im, const std::string &tag) {
	if (!im || im->ext_scopes.empty()) return false;
	if (im->ext_scopes.back().first != tag) return false;
	im->ext_scopes.pop_back();
	return true;
}

Dictionary res_changed(const char *key, const Variant &v, bool changed) {
	Dictionary d;
	d[key] = v;
	d["changed"] = changed;
	return d;
}

Dictionary res_bool(bool changed, const Variant &extra, const char *extra_key) {
	Dictionary d;
	d["changed"] = changed;
	if (extra.get_type() != Variant::NIL) d[extra_key] = extra;
	return d;
}

namespace {
void core_build(RegList &out) {
	const std::string cat = "自定义绘制";
	ExtHandler canvas_fn = [](CuiView::Impl *im, CuiView *view, const Array &a) -> Variant {
		if (!ready(im) || !view) return Variant();
		String id = sarg(a, 0, "canvas");
		std::string key = to_std(id);
		Dictionary d = darg(a, 4);
		cui_canvas_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, focusable);
		EXT_B(d, &o, component_input);

		std::string cb_key = key;
		if (key.size() >= sizeof(CanvasUserData::key)) {
			uint64_t h = 14695981039346656037ull;
			for (unsigned char c : key) {
				h ^= c;
				h *= 1099511628211ull;
			}
			char hex[17];
			std::snprintf(hex, sizeof(hex), "%016llx", (unsigned long long)h);
			cb_key = hex;
		}

		Variant cbv = arg(a, 3, Variant());
		if (cbv.get_type() == Variant::CALLABLE) {
			Callable cb = cbv;
			if (cb.is_valid()) im->canvas_cbs[cb_key] = cb;
		}
		auto it = im->canvas_cbs.find(cb_key);
		bool has_cb = it != im->canvas_cbs.end() && it->second.is_valid();

		CanvasUserData cu;
		cu.vid = view->get_instance_id();
		cu.gen = im->generation;
		std::strncpy(cu.key, cb_key.c_str(), sizeof(cu.key) - 1);
		cu.key[sizeof(cu.key) - 1] = '\0';

		cui_size w = asize(arg(a, 1, 240), cui_size{ CUI_SIZE_FIXED, 240.0f });
		cui_size h = asize(arg(a, 2, 120), cui_size{ CUI_SIZE_FIXED, 120.0f });
		cui_canvas_result r = cui_canvas_ex(im->ui, im->strings.intern(key), w, h,
				has_cb ? &CuiView::Impl::cb_ext_canvas_paint : nullptr,
				has_cb ? (const void *)&cu : nullptr,
				has_cb ? (size_t)sizeof(cu) : (size_t)0, &o);
		Dictionary out;
		out["rect"] = rect_dict(r.rect);
		out["hovered"] = r.hovered;
		out["pressed"] = r.pressed;
		out["clicked"] = r.clicked;
		Dictionary m;
		m["x"] = r.mouse.x;
		m["y"] = r.mouse.y;
		out["mouse"] = m;
		return out;
	};
	out.emplace_back("canvas", cat, canvas_fn);
	out.emplace_back("canvas_ex", cat, canvas_fn);

	out.emplace_back("push_id", "工具", [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_push_id(im->ui, cstr(im, a, 0, "scope"));
		return Variant();
	});
	out.emplace_back("pop_id", "工具", [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		cui_pop_id(im->ui);
		return Variant();
	});
	out.emplace_back("last_rect", "工具", [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		return rect_dict(cui_last_rect(im->ui));
	});
	out.emplace_back("last_hovered", "工具", [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		return cui_last_hovered(im->ui);
	});
}
} // namespace

void register_core_ext(RegList &out) { core_build(out); }

} // namespace cui_ext

void CuiView::Impl::load_ext_methods() {
	if (ext_methods_loaded) return;
	ext_methods_loaded = true;
	for (const auto &item : cui_ext::get_registry()) {
		const std::string &n = std::get<0>(item);
		if (ext_methods.count(n)) continue;
		ext_methods.emplace(n, std::get<2>(item));
		ext_order.emplace_back(n, std::get<1>(item));
	}
}

void CuiView::Impl::close_ext_scopes() {
	while (!ext_scopes.empty()) {
		auto fn = ext_scopes.back().second;
		ext_scopes.pop_back();
		if (fn && ui) fn(ui);
	}
}

void CuiView::Impl::cb_ext_canvas_paint(cui_ctx *u, cui_rect r, void *user) {
	if (!user || !u) return;
	CanvasUserData *cu = static_cast<CanvasUserData *>(user);
	CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(cu->vid));
	if (!cv || !cv->impl_) return;
	Impl *im = cv->impl_;
	if (im->ui != u || im->generation != cu->gen) return;
	std::string key = bounded_key(cu->key, sizeof(cu->key));
	auto it = im->canvas_cbs.find(key);
	if (it == im->canvas_cbs.end() || !it->second.is_valid()) return;
	Callable cb = it->second;
	bool prev = im->in_canvas_paint;
	im->in_canvas_paint = true;
	Dictionary rd = cui_ext::rect_dict(r);
	rd["id"] = String::utf8(key.c_str());
	size_t scope_base = im->ext_scopes.size();
	cb.call(rd);
	CuiView *cv2 = Object::cast_to<CuiView>(ObjectDB::get_instance(cu->vid));
	if (cv2 && cv2->impl_ == im && im->generation == cu->gen) {
		while (im->ext_scopes.size() > scope_base && im->ui) {
			auto closer = im->ext_scopes.back().second;
			im->ext_scopes.pop_back();
			if (closer) closer(im->ui);
		}
		im->in_canvas_paint = prev;
	}
}

Variant CuiView::cui_call(const String &method, const Array &args) {
	if (!impl_) return Variant();
	impl_->load_ext_methods();
	std::string key = to_std(method);
	auto it = impl_->ext_methods.find(key);
	if (it == impl_->ext_methods.end() && key.rfind("cui_", 0) == 0) {
		std::string sub = key.substr(4);
		it = impl_->ext_methods.find(sub);
		if (it == impl_->ext_methods.end() && sub.size() > 3 && sub.compare(sub.size() - 3, 3, "_ex") == 0) {
			it = impl_->ext_methods.find(sub.substr(0, sub.size() - 3));
		}
	}
	if (it == impl_->ext_methods.end() && key.size() > 3 && key.compare(key.size() - 3, 3, "_ex") == 0) {
		it = impl_->ext_methods.find(key.substr(0, key.size() - 3));
	}
	if (it == impl_->ext_methods.end()) return Variant();
	return it->second(impl_, this, args);
}

PackedStringArray CuiView::get_cui_methods() const {
	PackedStringArray out;
	if (!impl_) return out;
	const_cast<Impl *>(impl_)->load_ext_methods();
	for (const auto &kv : impl_->ext_order) {
		out.append(String::utf8(kv.first.c_str()));
	}
	return out;
}

Variant CuiView::get_ui_state(const String &id, const Variant &def) const {
	if (!impl_) return def;
	std::string key = to_std(id);
	auto bi = impl_->bool_state.find(key);
	if (bi != impl_->bool_state.end()) return bi->second;
	auto fi = impl_->float_state.find(key);
	if (fi != impl_->float_state.end()) return fi->second;
	auto ii = impl_->int_state.find(key);
	if (ii != impl_->int_state.end()) return ii->second;
	auto ti = impl_->text_state.find(key);
	if (ti != impl_->text_state.end()) return cui_ext::tstate_str(impl_, id);
	return def;
}

} // namespace godot
