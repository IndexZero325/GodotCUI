#include "cui_detail.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace godot {
namespace cui_detail {
namespace {

struct NamedToken {
	const char *name;
	cui_token token;
};

const NamedToken kTokenNames[] = {
	{ "background", CUI_TOKEN_BACKGROUND },
	{ "surface", CUI_TOKEN_SURFACE },
	{ "surface_raised", CUI_TOKEN_SURFACE_RAISED },
	{ "surface_muted", CUI_TOKEN_SURFACE_MUTED },
	{ "foreground", CUI_TOKEN_FOREGROUND },
	{ "text", CUI_TOKEN_FOREGROUND },
	{ "text_secondary", CUI_TOKEN_TEXT_SECONDARY },
	{ "secondary", CUI_TOKEN_TEXT_SECONDARY },
	{ "text_muted", CUI_TOKEN_TEXT_MUTED },
	{ "muted", CUI_TOKEN_TEXT_MUTED },
	{ "border", CUI_TOKEN_BORDER },
	{ "border_subtle", CUI_TOKEN_BORDER_SUBTLE },
	{ "border_strong", CUI_TOKEN_BORDER_STRONG },
	{ "accent", CUI_TOKEN_ACCENT },
	{ "accent_strong", CUI_TOKEN_ACCENT_STRONG },
	{ "accent_subtle", CUI_TOKEN_ACCENT_SUBTLE },
	{ "accent_foreground", CUI_TOKEN_ACCENT_FOREGROUND },
	{ "success", CUI_TOKEN_SUCCESS },
	{ "warning", CUI_TOKEN_WARNING },
	{ "danger", CUI_TOKEN_DANGER },
	{ "info", CUI_TOKEN_INFO },
	{ "hover", CUI_TOKEN_HOVER },
	{ "scrim", CUI_TOKEN_SCRIM },
	{ "control_on", CUI_TOKEN_CONTROL_ON },
	{ "control_glyph", CUI_TOKEN_CONTROL_GLYPH },
	{ "control_track", CUI_TOKEN_CONTROL_TRACK },
	{ "control_track_hover", CUI_TOKEN_CONTROL_TRACK_HOVER },
	{ "control_thumb", CUI_TOKEN_CONTROL_THUMB },
	{ "control_thumb_on", CUI_TOKEN_CONTROL_THUMB_ON },
};

cui_color token_color(cui_token tok) {
	cui_color c;
	c.a = 0;
	c.r = (uint8_t)tok;
	c.g = 0xC5;
	c.b = 0x1D;
	return c;
}

struct IconEntry {
	const char *name;
	const char *value;
};

const IconEntry kIcons[] = {
	{ "check", CUI_ICON_CHECK },
	{ "x", CUI_ICON_X },
	{ "close", CUI_ICON_X },
	{ "plus", CUI_ICON_PLUS },
	{ "minus", CUI_ICON_MINUS },
	{ "chevron_down", CUI_ICON_CHEVRON_DOWN },
	{ "chevron_up", CUI_ICON_CHEVRON_UP },
	{ "chevron_left", CUI_ICON_CHEVRON_LEFT },
	{ "chevron_right", CUI_ICON_CHEVRON_RIGHT },
	{ "search", CUI_ICON_SEARCH },
	{ "settings", CUI_ICON_SETTINGS },
	{ "user", CUI_ICON_USER },
	{ "users", CUI_ICON_USERS },
	{ "house", CUI_ICON_HOUSE },
	{ "home", CUI_ICON_HOUSE },
	{ "bell", CUI_ICON_BELL },
	{ "mail", CUI_ICON_MAIL },
	{ "calendar", CUI_ICON_CALENDAR },
	{ "clock", CUI_ICON_CLOCK },
	{ "trash", CUI_ICON_TRASH_2 },
	{ "trash_2", CUI_ICON_TRASH_2 },
	{ "pencil", CUI_ICON_PENCIL },
	{ "copy", CUI_ICON_COPY },
	{ "eye", CUI_ICON_EYE },
	{ "eye_off", CUI_ICON_EYE_OFF },
	{ "lock", CUI_ICON_LOCK },
	{ "unlock", CUI_ICON_UNLOCK },
	{ "star", CUI_ICON_STAR },
	{ "heart", CUI_ICON_HEART },
	{ "info", CUI_ICON_INFO },
	{ "alert", CUI_ICON_TRIANGLE_ALERT },
	{ "warning", CUI_ICON_TRIANGLE_ALERT },
	{ "circle_alert", CUI_ICON_CIRCLE_ALERT },
	{ "circle_check", CUI_ICON_CIRCLE_CHECK },
	{ "circle_x", CUI_ICON_CIRCLE_X },
	{ "circle_help", CUI_ICON_CIRCLE_HELP },
	{ "ellipsis", CUI_ICON_ELLIPSIS },
	{ "menu", CUI_ICON_MENU },
	{ "panel_left", CUI_ICON_PANEL_LEFT },
	{ "sun", CUI_ICON_SUN },
	{ "moon", CUI_ICON_MOON },
	{ "monitor", CUI_ICON_MONITOR },
	{ "download", CUI_ICON_DOWNLOAD },
	{ "upload", CUI_ICON_UPLOAD },
	{ "file", CUI_ICON_FILE },
	{ "folder", CUI_ICON_FOLDER },
	{ "folder_open", CUI_ICON_FOLDER_OPEN },
	{ "image", CUI_ICON_IMAGE },
	{ "link", CUI_ICON_LINK },
	{ "external_link", CUI_ICON_EXTERNAL_LINK },
	{ "log_out", CUI_ICON_LOG_OUT },
	{ "log_in", CUI_ICON_LOG_IN },
	{ "arrow_right", CUI_ICON_ARROW_RIGHT },
	{ "arrow_left", CUI_ICON_ARROW_LEFT },
	{ "arrow_up", CUI_ICON_ARROW_UP },
	{ "arrow_down", CUI_ICON_ARROW_DOWN },
	{ "refresh", CUI_ICON_REFRESH_CW },
	{ "refresh_cw", CUI_ICON_REFRESH_CW },
	{ "filter", CUI_ICON_FILTER },
	{ "sliders", CUI_ICON_SLIDERS_HORIZONTAL },
	{ "grip", CUI_ICON_GRIP_VERTICAL },
	{ "dashboard", CUI_ICON_LAYOUT_DASHBOARD },
	{ "chart_bar", CUI_ICON_CHART_BAR },
	{ "chart_line", CUI_ICON_CHART_LINE },
	{ "chart_pie", CUI_ICON_CHART_PIE },
	{ "inbox", CUI_ICON_INBOX },
	{ "send", CUI_ICON_SEND },
	{ "message", CUI_ICON_MESSAGE_SQUARE },
	{ "bookmark", CUI_ICON_BOOKMARK },
	{ "tag", CUI_ICON_TAG },
	{ "zap", CUI_ICON_ZAP },
	{ "sparkles", CUI_ICON_SPARKLES },
	{ "shield", CUI_ICON_SHIELD },
	{ "credit_card", CUI_ICON_CREDIT_CARD },
	{ "globe", CUI_ICON_GLOBE },
	{ "map_pin", CUI_ICON_MAP_PIN },
	{ "phone", CUI_ICON_PHONE },
	{ "play", CUI_ICON_PLAY },
	{ "chevrons_up_down", CUI_ICON_CHEVRONS_UP_DOWN },
	{ "chevrons_left", CUI_ICON_CHEVRONS_LEFT },
	{ "chevrons_right", CUI_ICON_CHEVRONS_RIGHT },
	{ "check_check", CUI_ICON_CHECK_CHECK },
	{ "triangle_alert", CUI_ICON_TRIANGLE_ALERT },
	{ "ellipsis_vertical", CUI_ICON_ELLIPSIS_VERTICAL },
	{ "arrow_up_right", CUI_ICON_ARROW_UP_RIGHT },
	{ "rotate_ccw", CUI_ICON_ROTATE_CCW },
	{ "sliders_horizontal", CUI_ICON_SLIDERS_HORIZONTAL },
	{ "grip_vertical", CUI_ICON_GRIP_VERTICAL },
	{ "layout_dashboard", CUI_ICON_LAYOUT_DASHBOARD },
	{ "message_square", CUI_ICON_MESSAGE_SQUARE },
	{ "pause", CUI_ICON_PAUSE },
	{ "square_terminal", CUI_ICON_SQUARE_TERMINAL },
	{ "code", CUI_ICON_CODE },
	{ "terminal", CUI_ICON_TERMINAL },
	{ "command", CUI_ICON_COMMAND },
	{ "keyboard", CUI_ICON_KEYBOARD },
	{ "save", CUI_ICON_SAVE },
	{ "share_2", CUI_ICON_SHARE_2 },
	{ "cloud", CUI_ICON_CLOUD },
	{ "database", CUI_ICON_DATABASE },
	{ "server", CUI_ICON_SERVER },
	{ "cpu", CUI_ICON_CPU },
	{ "wifi", CUI_ICON_WIFI },
	{ "battery", CUI_ICON_BATTERY },
	{ "volume_2", CUI_ICON_VOLUME_2 },
	{ "volume_x", CUI_ICON_VOLUME_X },
	{ "mic", CUI_ICON_MIC },
	{ "camera", CUI_ICON_CAMERA },
	{ "video", CUI_ICON_VIDEO },
	{ "music", CUI_ICON_MUSIC },
	{ "palette", CUI_ICON_PALETTE },
	{ "type", CUI_ICON_TYPE },
	{ "bold", CUI_ICON_BOLD },
	{ "italic", CUI_ICON_ITALIC },
	{ "underline", CUI_ICON_UNDERLINE },
	{ "align_left", CUI_ICON_ALIGN_LEFT },
	{ "list", CUI_ICON_LIST },
	{ "list_checks", CUI_ICON_LIST_CHECKS },
	{ "grid_3x3", CUI_ICON_GRID_3X3 },
	{ "maximize_2", CUI_ICON_MAXIMIZE_2 },
	{ "minimize_2", CUI_ICON_MINIMIZE_2 },
	{ "move", CUI_ICON_MOVE },
	{ "zoom_in", CUI_ICON_ZOOM_IN },
	{ "zoom_out", CUI_ICON_ZOOM_OUT },
	{ "undo_2", CUI_ICON_UNDO_2 },
	{ "redo_2", CUI_ICON_REDO_2 },
	{ "loader_circle", CUI_ICON_LOADER_CIRCLE },
	{ "circle_dot", CUI_ICON_CIRCLE_DOT },
	{ "dot", CUI_ICON_DOT },
	{ "plus_circle", CUI_ICON_PLUS_CIRCLE },
	{ "package", CUI_ICON_PACKAGE },
	{ "box", CUI_ICON_BOX },
	{ "layers", CUI_ICON_LAYERS },
	{ "git_branch", CUI_ICON_GIT_BRANCH },
	{ "activity", CUI_ICON_ACTIVITY },
	{ "trending_up", CUI_ICON_TRENDING_UP },
	{ "trending_down", CUI_ICON_TRENDING_DOWN },
	{ "dollar_sign", CUI_ICON_DOLLAR_SIGN },
	{ "shopping_cart", CUI_ICON_SHOPPING_CART },
	{ "wallet", CUI_ICON_WALLET },
	{ "briefcase", CUI_ICON_BRIEFCASE },
	{ "building_2", CUI_ICON_BUILDING_2 },
	{ "flag", CUI_ICON_FLAG },
	{ "gift", CUI_ICON_GIFT },
	{ "award", CUI_ICON_AWARD },
	{ "thumbs_up", CUI_ICON_THUMBS_UP },
	{ "thumbs_down", CUI_ICON_THUMBS_DOWN },
	{ "smile", CUI_ICON_SMILE },
	{ "at_sign", CUI_ICON_AT_SIGN },
	{ "hash", CUI_ICON_HASH },
	{ "percent", CUI_ICON_PERCENT },
	{ "paperclip", CUI_ICON_PAPERCLIP },
	{ "printer", CUI_ICON_PRINTER },
	{ "scissors", CUI_ICON_SCISSORS },
	{ "clipboard", CUI_ICON_CLIPBOARD },
	{ "file_text", CUI_ICON_FILE_TEXT },
	{ "notebook_pen", CUI_ICON_NOTEBOOK_PEN },
	{ "square_pen", CUI_ICON_SQUARE_PEN },
	{ "badge_check", CUI_ICON_BADGE_CHECK },
	{ "circle_user", CUI_ICON_CIRCLE_USER },
	{ "user_plus", CUI_ICON_USER_PLUS },
	{ "key_round", CUI_ICON_KEY_ROUND },
	{ "fingerprint", CUI_ICON_FINGERPRINT },
	{ "bug", CUI_ICON_BUG },
	{ "rocket", CUI_ICON_ROCKET },
	{ "target", CUI_ICON_TARGET },
	{ "compass", CUI_ICON_COMPASS },
	{ "history", CUI_ICON_HISTORY },
	{ "archive", CUI_ICON_ARCHIVE },
	{ "circle", CUI_ICON_CIRCLE },
	{ "square_check", CUI_ICON_SQUARE_CHECK },
	{ "square", CUI_ICON_SQUARE },
	{ "skip_back", CUI_ICON_SKIP_BACK },
	{ "skip_forward", CUI_ICON_SKIP_FORWARD },
	{ "shuffle", CUI_ICON_SHUFFLE },
	{ "repeat", CUI_ICON_REPEAT },
	{ "radio", CUI_ICON_RADIO },
	{ "audio_lines", CUI_ICON_AUDIO_LINES },
	{ "zoom", CUI_ICON_ZOOM_IN },
	{ "zoomin", CUI_ICON_ZOOM_IN },
	{ "list_view", CUI_ICON_LIST },
	{ "grid", CUI_ICON_GRID_3X3 },
	{ "code_block", CUI_ICON_SQUARE_TERMINAL },
};

bool is_safe_float_format(const char *fmt) {
	if (!fmt || !*fmt) return false;
	int directives = 0;
	for (const char *p = fmt; *p; ++p) {
		if (*p != '%') continue;
		++p;
		if (*p == '%') continue;
		if (++directives > 1) return false;
		while (*p && std::strchr("-+ #0", *p)) ++p;
		int width = 0;
		int digits = 0;
		while (*p >= '0' && *p <= '9') {
			width = width * 10 + (*p - '0');
			if (++digits > 2) return false;
			++p;
		}
		if (*p == '*' || width > 20) return false;
		if (*p == '.') {
			++p;
			int prec = 0;
			digits = 0;
			while (*p >= '0' && *p <= '9') {
				prec = prec * 10 + (*p - '0');
				if (++digits > 2) return false;
				++p;
			}
			if (*p == '*' || prec > 9) return false;
		}
		if (*p != 'f' && *p != 'F' && *p != 'e' && *p != 'E' && *p != 'g' && *p != 'G') return false;
	}
	return directives == 1;
}

} // namespace

int clampi(int v, int lo, int hi) { return v < lo ? lo : (v > hi ? hi : v); }

float clampf(float v, float lo, float hi) { return v < lo ? lo : (v > hi ? hi : v); }

bool has_key(const Dictionary &d, const char *key) {
	return d.has(StringName(key));
}

Variant get_val(const Dictionary &d, const char *key) {
	return d.get(StringName(key), Variant());
}

bool opt_bool(const Dictionary &d, const char *key, bool def) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::BOOL) return (bool)v;
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return ((double)v) != 0.0;
	return def;
}

float opt_float(const Dictionary &d, const char *key, float def) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::FLOAT || v.get_type() == Variant::INT) {
		double x = (double)v;
		if (!std::isfinite(x)) return def;
		if (x > 1e7) x = 1e7;
		if (x < -1e7) x = -1e7;
		return (float)x;
	}
	return def;
}

int opt_int(const Dictionary &d, const char *key, int def) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::INT) {
		int64_t x = (int64_t)v;
		if (x > INT32_MAX) return INT32_MAX;
		if (x < INT32_MIN) return INT32_MIN;
		return (int)x;
	}
	if (v.get_type() == Variant::FLOAT) {
		double x = (double)v;
		if (!std::isfinite(x)) return def;
		if (x > 2147483647.0) return INT32_MAX;
		if (x < -2147483648.0) return INT32_MIN;
		return (int)x;
	}
	return def;
}

std::string to_std(const String &s) {
	CharString cs = s.utf8();
	return std::string(cs.get_data(), (size_t)cs.length());
}

String to_godot(const std::string &s) {
	return String::utf8(s.c_str(), (int)s.size());
}

cui_color to_cui_color(const Color &c) {
	auto channel = [](float f) -> uint8_t {
		if (!std::isfinite(f)) f = 0.0f;
		return (uint8_t)clampi((int)std::lround(clampf(f, 0.0f, 1.0f) * 255.0f), 0, 255);
	};
	cui_color out;
	out.r = channel(c.r);
	out.g = channel(c.g);
	out.b = channel(c.b);
	out.a = channel(c.a);
	return out;
}

Color from_cui_color(const cui_color &c) {
	return Color((float)c.r / 255.0f, (float)c.g / 255.0f, (float)c.b / 255.0f, (float)c.a / 255.0f);
}

bool parse_color(const Variant &v, cui_color *out) {
	if (v.get_type() == Variant::COLOR) {
		Color c = v;
		*out = to_cui_color(c);
		return true;
	}
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "transparent") {
			out->r = out->g = out->b = out->a = 0;
			return true;
		}
		CharString cs = s.utf8();
		for (const NamedToken &nt : kTokenNames) {
			if (std::strcmp(cs.get_data(), nt.name) == 0) {
				*out = token_color(nt.token);
				return true;
			}
		}
	}
	return false;
}

bool parse_size(const Variant &v, cui_size *out) {
	Variant::Type t = v.get_type();
	if (t == Variant::FLOAT || t == Variant::INT) {
		double x = (double)v;
		if (!std::isfinite(x) || x < 0.0) {
			out->kind = CUI_SIZE_FIT;
			out->value = 0.0f;
		} else {
			out->kind = CUI_SIZE_FIXED;
			out->value = (float)(x > 1e6 ? 1e6 : x);
		}
		return true;
	}
	if (t == Variant::STRING || t == Variant::STRING_NAME) {
		String s = v;
		if (s == "fill" || s == "grow") {
			out->kind = CUI_SIZE_GROW;
			out->value = 1.0f;
			return true;
		}
		if (s == "fit") {
			out->kind = CUI_SIZE_FIT;
			out->value = 0.0f;
			return true;
		}
		if (s.ends_with("%")) {
			double pct = s.left(s.length() - 1).to_float();
			if (!std::isfinite(pct)) pct = 0.0;
			out->kind = CUI_SIZE_PERCENT;
			out->value = clampf((float)pct, 0.0f, 100.0f);
			return true;
		}
	}
	return false;
}

int parse_enum_int(const Variant &v, int def, int lo, int hi) {
	if (v.get_type() == Variant::INT) {
		int64_t x = (int64_t)v;
		if (x < lo) x = lo;
		if (x > hi) x = hi;
		return (int)x;
	}
	if (v.get_type() == Variant::FLOAT) {
		double x = (double)v;
		if (!std::isfinite(x)) return def;
		if (x < (double)lo) x = lo;
		if (x > (double)hi) x = hi;
		return (int)x;
	}
	return def;
}

int parse_font_role(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 4);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "body" || s == "regular") return CUI_FONT_BODY;
		if (s == "medium" || s == "label") return CUI_FONT_MEDIUM;
		if (s == "display" || s == "heading") return CUI_FONT_DISPLAY;
		if (s == "mono" || s == "code") return CUI_FONT_MONO;
		if (s == "icons" || s == "icon") return CUI_FONT_ICONS;
	}
	return def;
}

int parse_control_size(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 2);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "md" || s == "medium") return CUI_SIZE_MD;
		if (s == "sm" || s == "small") return CUI_SIZE_SM;
		if (s == "lg" || s == "large") return CUI_SIZE_LG;
	}
	return def;
}

int parse_button_variant(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 6);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "default") return CUI_BUTTON_DEFAULT;
		if (s == "secondary") return CUI_BUTTON_SECONDARY;
		if (s == "primary") return CUI_BUTTON_PRIMARY;
		if (s == "outline") return CUI_BUTTON_OUTLINE;
		if (s == "ghost") return CUI_BUTTON_GHOST;
		if (s == "danger") return CUI_BUTTON_DANGER;
		if (s == "link") return CUI_BUTTON_LINK;
	}
	return def;
}

int parse_tone(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 8);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "neutral") return CUI_TONE_NEUTRAL;
		if (s == "info") return CUI_TONE_INFO;
		if (s == "success") return CUI_TONE_SUCCESS;
		if (s == "warning") return CUI_TONE_WARNING;
		if (s == "danger") return CUI_TONE_DANGER;
		if (s == "violet") return CUI_TONE_VIOLET;
		if (s == "teal") return CUI_TONE_TEAL;
		if (s == "rose") return CUI_TONE_ROSE;
		if (s == "accent") return CUI_TONE_ACCENT;
	}
	return def;
}

int parse_align(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 5);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "start" || s == "left") return CUI_ALIGN_START;
		if (s == "center") return CUI_ALIGN_CENTER;
		if (s == "end" || s == "right") return CUI_ALIGN_END;
		if (s == "stretch") return CUI_ALIGN_STRETCH;
		if (s == "baseline") return CUI_ALIGN_BASELINE;
		if (s == "default") return CUI_ALIGN_DEFAULT;
	}
	return def;
}

int parse_justify(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 4);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "start" || s == "left") return CUI_JUSTIFY_START;
		if (s == "center") return CUI_JUSTIFY_CENTER;
		if (s == "end" || s == "right") return CUI_JUSTIFY_END;
		if (s == "between") return CUI_JUSTIFY_BETWEEN;
		if (s == "around") return CUI_JUSTIFY_AROUND;
	}
	return def;
}

int parse_dir(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 3);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "column" || s == "col") return CUI_COLUMN;
		if (s == "row") return CUI_ROW;
		if (s == "stack") return CUI_STACK;
		if (s == "grid") return CUI_GRID;
	}
	return def;
}

int parse_direction(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 3);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "inherit" || s == "auto_dir") return CUI_DIRECTION_INHERIT;
		if (s == "ltr") return CUI_DIRECTION_LTR;
		if (s == "rtl") return CUI_DIRECTION_RTL;
		if (s == "auto") return CUI_DIRECTION_AUTO;
	}
	return def;
}

int parse_text_align(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return parse_enum_int(v, def, 0, 4);
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		String s = v;
		if (s == "start") return CUI_TEXT_START;
		if (s == "center") return CUI_TEXT_CENTER;
		if (s == "end") return CUI_TEXT_END;
		if (s == "left") return CUI_TEXT_LEFT;
		if (s == "right") return CUI_TEXT_RIGHT;
	}
	return def;
}

const char *opt_utf8(const Dictionary &d, const char *key, FrameStrings &fs, const char *def) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return def;
	String s = v;
	if (s.is_empty()) return def;
	return fs.intern(s);
}

const char *icon_cstr(const String &name, FrameStrings &fs) {
	if (name.is_empty()) return nullptr;
	CharString raw = name.utf8();
	for (const IconEntry &e : kIcons) {
		if (std::strcmp(raw.get_data(), e.name) == 0) return e.value;
	}
	return fs.intern(name);
}

const char *icon_opt(const Dictionary &d, const char *key, FrameStrings &fs) {
	if (!has_key(d, key)) return nullptr;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	return icon_cstr(String(v), fs);
}

void parse_button_opts(const Dictionary &d, cui_button_opts *o, FrameStrings &fs) {
	std::memset(o, 0, sizeof *o);
	if (has_key(d, "variant")) o->variant = (cui_button_variant)parse_button_variant(get_val(d, "variant"), CUI_BUTTON_DEFAULT);
	if (has_key(d, "size")) o->size = (cui_control_size)parse_control_size(get_val(d, "size"), CUI_SIZE_MD);
	o->icon = icon_opt(d, "icon", fs);
	o->icon_right = icon_opt(d, "icon_right", fs);
	o->tooltip = opt_utf8(d, "tooltip", fs, nullptr);
	o->shortcut = opt_utf8(d, "shortcut", fs, nullptr);
	o->disabled = opt_bool(d, "disabled", false);
	o->loading = opt_bool(d, "loading", false);
	o->full_width = opt_bool(d, "full_width", false);
	o->selected = opt_bool(d, "selected", false);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &o->width);
	if (has_key(d, "color")) parse_color(get_val(d, "color"), &o->color);
}

void parse_input_opts(const Dictionary &d, cui_input_opts *o, FrameStrings &fs) {
	std::memset(o, 0, sizeof *o);
	o->label = opt_utf8(d, "label", fs, nullptr);
	o->placeholder = opt_utf8(d, "placeholder", fs, nullptr);
	o->icon = icon_opt(d, "icon", fs);
	o->hint = opt_utf8(d, "hint", fs, nullptr);
	o->error = opt_utf8(d, "error", fs, nullptr);
	o->prefix = opt_utf8(d, "prefix", fs, nullptr);
	o->suffix = opt_utf8(d, "suffix", fs, nullptr);
	o->badge = opt_utf8(d, "badge", fs, nullptr);
	o->password = opt_bool(d, "password", false);
	o->disabled = opt_bool(d, "disabled", false);
	o->clearable = opt_bool(d, "clearable", false);
	o->read_only = opt_bool(d, "read_only", false);
	o->autofocus = opt_bool(d, "autofocus", false);
	if (has_key(d, "size")) o->size = (cui_control_size)parse_control_size(get_val(d, "size"), CUI_SIZE_MD);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &o->width);
	if (has_key(d, "height")) o->height = opt_float(d, "height", 0.0f);
	if (has_key(d, "badge_tone")) o->badge_tone = (cui_tone)parse_tone(get_val(d, "badge_tone"), CUI_TONE_NEUTRAL);
}

void parse_check_opts(const Dictionary &d, cui_check_opts *o, FrameStrings &fs) {
	std::memset(o, 0, sizeof *o);
	o->description = opt_utf8(d, "description", fs, nullptr);
	o->disabled = opt_bool(d, "disabled", false);
	o->indeterminate = opt_bool(d, "indeterminate", false);
}

void parse_slider_opts(const Dictionary &d, cui_slider_opts *o, FrameStrings &fs) {
	std::memset(o, 0, sizeof *o);
	o->step = opt_float(d, "step", 0.0f);
	o->show_value = opt_bool(d, "show_value", false);
	const char *fmt = opt_utf8(d, "format", fs, nullptr);
	o->format = (fmt && is_safe_float_format(fmt)) ? fmt : nullptr;
	o->disabled = opt_bool(d, "disabled", false);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &o->width);
}

void parse_select_opts(const Dictionary &d, cui_select_opts *o, FrameStrings &fs) {
	std::memset(o, 0, sizeof *o);
	o->label = opt_utf8(d, "label", fs, nullptr);
	o->placeholder = opt_utf8(d, "placeholder", fs, nullptr);
	o->searchable = opt_bool(d, "searchable", false);
	o->disabled = opt_bool(d, "disabled", false);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &o->width);
}

void parse_progress_opts(const Dictionary &d, cui_progress_opts *o, FrameStrings &fs) {
	std::memset(o, 0, sizeof *o);
	o->indeterminate = opt_bool(d, "indeterminate", false);
	if (has_key(d, "tone")) o->tone = (cui_tone)parse_tone(get_val(d, "tone"), CUI_TONE_NEUTRAL);
	o->height = opt_float(d, "height", 0.0f);
	o->label = opt_utf8(d, "label", fs, nullptr);
	o->show_value = opt_bool(d, "show_value", false);
	o->dither = opt_bool(d, "dither", false);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &o->width);
}

void parse_badge_opts(const Dictionary &d, cui_badge_opts *o, FrameStrings &fs) {
	std::memset(o, 0, sizeof *o);
	if (has_key(d, "tone")) o->tone = (cui_tone)parse_tone(get_val(d, "tone"), CUI_TONE_NEUTRAL);
	o->dot = opt_bool(d, "dot", false);
	o->solid = opt_bool(d, "solid", false);
	o->icon = icon_opt(d, "icon", fs);
	if (has_key(d, "size")) o->size = (cui_control_size)parse_control_size(get_val(d, "size"), CUI_SIZE_MD);
}

cui_date parse_cui_date(const Dictionary &d) {
	int y = opt_int(d, "year", 0);
	int m = opt_int(d, "month", 0);
	int day = opt_int(d, "day", 0);
	if (y <= 0 || m < 1 || m > 12 || day < 1 || day > 31) return cui_date_today();
	return cui_date{ y, m, day };
}

Dictionary make_date_dict(cui_date d) {
	Dictionary out;
	out["year"] = d.year;
	out["month"] = d.month;
	out["day"] = d.day;
	return out;
}

void parse_text_opts(const Dictionary &d, cui_text_opts *o) {
	std::memset(o, 0, sizeof *o);
	if (has_key(d, "font")) o->font = parse_font_role(get_val(d, "font"), CUI_FONT_BODY);
	if (has_key(d, "direction")) o->direction = (cui_direction)parse_direction(get_val(d, "direction"), CUI_DIRECTION_INHERIT);
	o->size = opt_float(d, "size", 0.0f);
	if (has_key(d, "color")) parse_color(get_val(d, "color"), &o->color);
	if (has_key(d, "align")) o->align = (cui_text_align)parse_text_align(get_val(d, "align"), CUI_TEXT_START);
	o->nowrap = opt_bool(d, "nowrap", false);
	o->tabular = opt_bool(d, "tabular", false);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &o->width);
	o->line_height = opt_float(d, "line_height", 0.0f);
}

void parse_box(const Dictionary &d, cui_box *b, FrameStrings &fs) {
	std::memset(b, 0, sizeof *b);
	b->id = opt_utf8(d, "id", fs, nullptr);
	if (has_key(d, "dir")) b->dir = (cui_dir)parse_dir(get_val(d, "dir"), CUI_COLUMN);
	if (has_key(d, "direction")) b->direction = (cui_direction)parse_direction(get_val(d, "direction"), CUI_DIRECTION_INHERIT);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &b->width);
	if (has_key(d, "height")) parse_size(get_val(d, "height"), &b->height);
	b->min_width = opt_float(d, "min_width", 0.0f);
	b->max_width = opt_float(d, "max_width", 0.0f);
	b->min_height = opt_float(d, "min_height", 0.0f);
	b->max_height = opt_float(d, "max_height", 0.0f);
	b->pad = opt_float(d, "pad", 0.0f);
	b->pad_x = opt_float(d, "pad_x", 0.0f);
	b->pad_y = opt_float(d, "pad_y", 0.0f);
	b->pad_top = opt_float(d, "pad_top", 0.0f);
	b->pad_right = opt_float(d, "pad_right", 0.0f);
	b->pad_bottom = opt_float(d, "pad_bottom", 0.0f);
	b->pad_left = opt_float(d, "pad_left", 0.0f);
	b->gap = opt_float(d, "gap", 0.0f);
	b->columns = opt_int(d, "columns", 0);
	b->min_column_width = opt_float(d, "min_column_width", 0.0f);
	b->wrap = opt_bool(d, "wrap", false);
	if (has_key(d, "align")) b->align = (cui_align)parse_align(get_val(d, "align"), CUI_ALIGN_DEFAULT);
	if (has_key(d, "justify")) b->justify = (cui_justify)parse_justify(get_val(d, "justify"), CUI_JUSTIFY_START);
	if (has_key(d, "bg")) parse_color(get_val(d, "bg"), &b->bg);
	if (has_key(d, "border_color")) parse_color(get_val(d, "border_color"), &b->border_color);
	b->border = opt_float(d, "border", 0.0f);
	b->radius = opt_float(d, "radius", 0.0f);
	b->radius_tl = opt_float(d, "radius_tl", 0.0f);
	b->radius_tr = opt_float(d, "radius_tr", 0.0f);
	b->radius_br = opt_float(d, "radius_br", 0.0f);
	b->radius_bl = opt_float(d, "radius_bl", 0.0f);
	b->elevation = (cui_elevation)clampi(opt_int(d, "elevation", CUI_ELEVATION_NONE), CUI_ELEVATION_NONE, CUI_ELEVATION_FLOATING);
	b->scroll_x = opt_bool(d, "scroll_x", false);
	b->scroll_y = opt_bool(d, "scroll_y", false);
	b->clip = opt_bool(d, "clip", false);
	b->opacity = opt_float(d, "opacity", 0.0f);
}

void parse_scroll_opts(const Dictionary &d, cui_scroll_opts *o, FrameStrings &fs, const cui_color *fade_color) {
	std::memset(o, 0, sizeof *o);
	o->id = opt_utf8(d, "id", fs, nullptr);
	if (has_key(d, "width")) parse_size(get_val(d, "width"), &o->width);
	if (has_key(d, "height")) parse_size(get_val(d, "height"), &o->height);
	o->horizontal = opt_bool(d, "horizontal", false);
	o->pad = opt_float(d, "pad", 0.0f);
	o->gap = opt_float(d, "gap", 0.0f);
	o->fade_edges = opt_bool(d, "fade_edges", false);
	if (fade_color) o->fade_color = *fade_color;
}

cui_key map_key(int64_t k) {
	switch (k) {
		case KEY_TAB: return CUI_KEY_TAB;
		case KEY_ENTER:
		case KEY_KP_ENTER: return CUI_KEY_ENTER;
		case KEY_ESCAPE: return CUI_KEY_ESCAPE;
		case KEY_BACKSPACE: return CUI_KEY_BACKSPACE;
		case KEY_DELETE: return CUI_KEY_DELETE;
		case KEY_SPACE: return CUI_KEY_SPACE;
		case KEY_LEFT: return CUI_KEY_LEFT;
		case KEY_RIGHT: return CUI_KEY_RIGHT;
		case KEY_UP: return CUI_KEY_UP;
		case KEY_DOWN: return CUI_KEY_DOWN;
		case KEY_HOME: return CUI_KEY_HOME;
		case KEY_END: return CUI_KEY_END;
		case KEY_PAGEUP: return CUI_KEY_PAGE_UP;
		case KEY_PAGEDOWN: return CUI_KEY_PAGE_DOWN;
		case KEY_MINUS: return CUI_KEY_MINUS;
		case KEY_EQUAL: return CUI_KEY_EQUAL;
		case KEY_COMMA: return CUI_KEY_COMMA;
		case KEY_PERIOD: return CUI_KEY_PERIOD;
		case KEY_SLASH: return CUI_KEY_SLASH;
		case KEY_BRACKETLEFT: return CUI_KEY_LEFT_BRACKET;
		case KEY_BRACKETRIGHT: return CUI_KEY_RIGHT_BRACKET;
		case KEY_SEMICOLON: return CUI_KEY_SEMICOLON;
		case KEY_APOSTROPHE: return CUI_KEY_APOSTROPHE;
		case KEY_BACKSLASH: return CUI_KEY_BACKSLASH;
		case KEY_QUOTELEFT: return CUI_KEY_GRAVE;
		default: break;
	}
	if (k >= KEY_A && k <= KEY_Z) return (cui_key)(CUI_KEY_A + (int)(k - KEY_A));
	if (k >= KEY_0 && k <= KEY_9) return (cui_key)(CUI_KEY_0 + (int)(k - KEY_0));
	if (k >= KEY_F1 && k <= KEY_F12) return (cui_key)(CUI_KEY_F1 + (int)(k - KEY_F1));
	return CUI_KEY_NONE;
}

int map_mods(const Ref<InputEventWithModifiers> &e) {
	int m = 0;
	if (e->is_shift_pressed()) m |= CUI_MOD_SHIFT;
	if (e->is_ctrl_pressed()) m |= CUI_MOD_CTRL;
	if (e->is_alt_pressed()) m |= CUI_MOD_ALT;
	if (e->is_meta_pressed()) m |= CUI_MOD_SUPER;
	return m;
}

double ms_since(const std::chrono::steady_clock::time_point &a, const std::chrono::steady_clock::time_point &b) {
	return std::chrono::duration<double, std::milli>(b - a).count();
}

} // namespace cui_detail
} // namespace godot
