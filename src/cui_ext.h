#pragma once

#include "cui_view_impl.h"

#include <godot_cpp/core/method_bind.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_float64_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_int64_array.hpp>
#include <godot_cpp/variant/packed_string_array.hpp>

#include <functional>
#include <memory>
#include <string>
#include <tuple>
#include <vector>

namespace godot {
namespace cui_ext {

// Every extension handler receives (Impl*, CuiView*, args) and returns a Variant.
// Positional args mirror the C signature without `cui_ctx *ui`:
// - adjacent pointer+count pairs collapse into one GDScript Array/Packed*Array
// - `char *buf, size_t cap` becomes a string `id` backed by tstate() (pass `cap` in opts if needed)
// - trailing `const cui_*_opts *` becomes one Dictionary (empty Dictionary = defaults)
// Handlers that draw UI must return early unless ready(im) (or ready_canvas(im) for draw_*).
using ExtHandler = std::function<Variant(CuiView::Impl *, CuiView *, const Array &)>;
using RegItem = std::tuple<std::string, std::string, ExtHandler>; // name, category, handler
using RegList = std::vector<RegItem>;

using RegBuilder = void (*)(RegList &);
void add_registrar(RegBuilder fn);

// Place at file scope in each domain .cpp (fn takes RegList & and appends entries):
// CUI_EXT_REGISTER(build_my_domain)
#define CUI_EXT_REGISTER(fn) namespace { struct CuiExtAutoReg_##fn { CuiExtAutoReg_##fn() { ::godot::cui_ext::add_registrar(&fn); } } s_cui_ext_autoreg_##fn; }

const RegList &get_registry();
void bind_ext_class_methods();

bool ready(CuiView::Impl *im);
bool ready_ui(CuiView::Impl *im);
bool ready_canvas(CuiView::Impl *im);

Variant arg(const Array &a, int i, const Variant &def = Variant());
String sarg(const Array &a, int i, const String &def = String());
std::string stdarg(const Array &a, int i, const char *def = "");
const char *cstr(CuiView::Impl *im, const Array &a, int i, const char *def = "");
int iarg(const Array &a, int i, int def = 0);
float farg(const Array &a, int i, float def = 0.0f);
double dblarg(const Array &a, int i, double def = 0.0);
bool barg(const Array &a, int i, bool def = false);
Dictionary darg(const Array &a, int i);
Array aarg(const Array &a, int i);
int eint(const Variant &v, int def = 0);
inline int named_enum(const Variant &v, int def, std::initializer_list<std::pair<const char *, int>> table) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT || v.get_type() == Variant::BOOL) return (int)(int64_t)v;
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		std::string key = to_std(String(v).to_lower());
		for (const auto &kv : table) {
			if (key == kv.first) return kv.second;
		}
	}
	return def;
}

cui_color acolor(const Variant &v, cui_color def);
cui_size asize(const Variant &v, cui_size def);
cui_vec2 avec2(const Variant &v, cui_vec2 def);
cui_rect arect(const Variant &v, cui_rect def);
cui_corners acorners(const Variant &v, cui_corners def);
Dictionary rect_dict(cui_rect r);
Dictionary size_dict(cui_size s);

const char *cstr_opt(CuiView::Impl *im, const Dictionary &d, const char *key, const char *def = "");
const char *cstr_opt_null(CuiView::Impl *im, const Dictionary &d, const char *key);
const char *icon_opt_ext(CuiView::Impl *im, const Dictionary &d, const char *key);

bool *bstate(CuiView::Impl *im, const String &id, bool def);
float *fstate(CuiView::Impl *im, const String &id, float def);
int *istate(CuiView::Impl *im, const String &id, int def);
char *tstate(CuiView::Impl *im, const String &id, size_t cap, const String &init = String(), size_t *actual_cap = nullptr);
String tstate_str(CuiView::Impl *im, const String &id);

// Arena-backed array builders: survive until the next frame begins (safe for
// CUI options/paint_data pointers read during end_frame). count receives length.
const float *arr_f32(CuiView::Impl *im, const Variant &v, int *count);
const double *arr_f64(CuiView::Impl *im, const Variant &v, int *count);
const int *arr_i32(CuiView::Impl *im, const Variant &v, int *count);
const char *const *arr_str(CuiView::Impl *im, const Variant &v, int *count);
const cui_vec2 *arr_vec2(CuiView::Impl *im, const Variant &v, int *count);
const cui_color *arr_color(CuiView::Impl *im, const Variant &v, int *count);

template <typename T>
T *arena_vec(CuiView::Impl *im, size_t n) {
	auto holder = std::make_shared<std::vector<T>>(n);
	T *p = n > 0 ? holder->data() : nullptr;
	im->arena_blocks.push_back(holder);
	return p;
}

template <typename T>
T *ext_obj(CuiView::Impl *im, const std::string &key, const T &init) {
	auto it = im->ext_structs.find(key);
	if (it == im->ext_structs.end()) {
		auto p = std::make_shared<T>(init);
		it = im->ext_structs.emplace(key, p).first;
	}
	return static_cast<T *>(it->second.get());
}

template <typename T, typename Factory>
T *ext_make(CuiView::Impl *im, const std::string &key, Factory factory) {
	auto it = im->ext_structs.find(key);
	if (it == im->ext_structs.end()) {
		std::shared_ptr<T> p = factory();
		it = im->ext_structs.emplace(key, p).first;
	}
	return static_cast<T *>(it->second.get());
}

void push_scope(CuiView::Impl *im, const std::string &tag, std::function<void(cui_ctx *)> closer);
bool pop_scope(CuiView::Impl *im, const std::string &tag);

Dictionary res_changed(const char *key, const Variant &v, bool changed);
Dictionary res_bool(bool changed, const Variant &extra = Variant(), const char *extra_key = "value");

} // namespace cui_ext
} // namespace godot

// Option field assignment helpers (compiler-checked field names, only overwrite when key present).
#define EXT_F(d, o, field) (o)->field = ::godot::cui_detail::opt_float((d), #field, (o)->field)
#define EXT_I(d, o, field) (o)->field = ::godot::cui_detail::opt_int((d), #field, (o)->field)
#define EXT_B(d, o, field) (o)->field = ::godot::cui_detail::opt_bool((d), #field, (o)->field)
#define EXT_C(d, o, field) (o)->field = ::godot::cui_ext::acolor(::godot::cui_detail::get_val((d), #field), (o)->field)
#define EXT_Z(d, o, field) (o)->field = ::godot::cui_ext::asize(::godot::cui_detail::get_val((d), #field), (o)->field)
#define EXT_S(im, d, o, field) (o)->field = ::godot::cui_ext::cstr_opt((im), (d), #field, (o)->field)
#define EXT_SN(im, d, o, field) do { if (::godot::cui_detail::has_key((d), #field)) (o)->field = ::godot::cui_ext::cstr_opt_null((im), (d), #field); } while (0)
#define EXT_ICON(im, d, o, field) do { if (::godot::cui_detail::has_key((d), #field)) (o)->field = ::godot::cui_ext::icon_opt_ext((im), (d), #field); } while (0)
// Enum field with custom string->int mapping or int passthrough:
// EXT_ENUM(d, o, field, [](const Variant &v, int def) -> int { return named_enum(v, def, {{"a", CUI_A}, {"b", CUI_B}}); })
// or simply EXT_ENUM(d, o, field, ::godot::cui_ext::eint) for raw integer enum values.
#define EXT_ENUM(d, o, field, fn) do { if (::godot::cui_detail::has_key((d), #field)) (o)->field = static_cast<decltype((o)->field)>((fn)(::godot::cui_detail::get_val((d), #field), (int)(o)->field)); } while (0)
#define EXT_V2(d, o, field) (o)->field = ::godot::cui_ext::avec2(::godot::cui_detail::get_val((d), #field), (o)->field)
#define EXT_CORNERS(d, o, field) (o)->field = ::godot::cui_ext::acorners(::godot::cui_detail::get_val((d), #field), (o)->field)
