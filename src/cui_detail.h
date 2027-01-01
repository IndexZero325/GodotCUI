#pragma once

#include <godot_cpp/classes/input_event_with_modifiers.hpp>
#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/string.hpp>
#include <godot_cpp/variant/variant.hpp>

#include <cui.h>

#include <chrono>
#include <deque>
#include <string>

namespace godot {
namespace cui_detail {

int clampi(int v, int lo, int hi);
float clampf(float v, float lo, float hi);
bool has_key(const Dictionary &d, const char *key);
Variant get_val(const Dictionary &d, const char *key);
bool opt_bool(const Dictionary &d, const char *key, bool def);
float opt_float(const Dictionary &d, const char *key, float def);
int opt_int(const Dictionary &d, const char *key, int def);
std::string to_std(const String &s);
String to_godot(const std::string &s);
cui_color to_cui_color(const Color &c);
Color from_cui_color(const cui_color &c);
bool parse_color(const Variant &v, cui_color *out);
bool parse_size(const Variant &v, cui_size *out);
int parse_enum_int(const Variant &v, int def, int lo, int hi);
int parse_font_role(const Variant &v, int def);
int parse_control_size(const Variant &v, int def);
int parse_button_variant(const Variant &v, int def);
int parse_tone(const Variant &v, int def);
int parse_align(const Variant &v, int def);
int parse_justify(const Variant &v, int def);
int parse_dir(const Variant &v, int def);
int parse_direction(const Variant &v, int def);
int parse_text_align(const Variant &v, int def);
// CUI keeps some option strings (tooltips, placeholders, value formats) as raw
// pointers until it paints at cui_end_frame. Strings handed to CUI are therefore
// interned for the whole frame and released at the start of the next one.
struct FrameStrings {
	std::deque<std::string> pool;

	void clear() { pool.clear(); }

	const char *intern(const std::string &s) {
		pool.push_back(s);
		return pool.back().c_str();
	}

	const char *intern(const String &s) { return intern(to_std(s)); }
};
const char *opt_utf8(const Dictionary &d, const char *key, FrameStrings &fs, const char *def = nullptr);
const char *icon_cstr(const String &name, FrameStrings &fs);
const char *icon_opt(const Dictionary &d, const char *key, FrameStrings &fs);
void parse_button_opts(const Dictionary &d, cui_button_opts *o, FrameStrings &fs);
void parse_input_opts(const Dictionary &d, cui_input_opts *o, FrameStrings &fs);
void parse_check_opts(const Dictionary &d, cui_check_opts *o, FrameStrings &fs);
void parse_slider_opts(const Dictionary &d, cui_slider_opts *o, FrameStrings &fs);
void parse_select_opts(const Dictionary &d, cui_select_opts *o, FrameStrings &fs);
void parse_progress_opts(const Dictionary &d, cui_progress_opts *o, FrameStrings &fs);
void parse_badge_opts(const Dictionary &d, cui_badge_opts *o, FrameStrings &fs);
cui_date parse_cui_date(const Dictionary &d);
Dictionary make_date_dict(cui_date d);
void parse_text_opts(const Dictionary &d, cui_text_opts *o);
void parse_box(const Dictionary &d, cui_box *b, FrameStrings &fs);
void parse_scroll_opts(const Dictionary &d, cui_scroll_opts *o, FrameStrings &fs, const cui_color *fade_color);
cui_key map_key(int64_t k);
int map_mods(const Ref<InputEventWithModifiers> &e);
double ms_since(const std::chrono::steady_clock::time_point &a, const std::chrono::steady_clock::time_point &b);

} // namespace cui_detail
} // namespace godot
