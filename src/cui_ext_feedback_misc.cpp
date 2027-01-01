#include "cui_ext.h"

#include <cstring>
#include <memory>

namespace godot {
namespace cui_ext {

namespace {

struct BoolArrayHolder {
	std::unique_ptr<bool[]> data;
	explicit BoolArrayHolder(size_t n) : data(n ? new bool[n]() : nullptr) {}
};

bool *arena_bools(CuiView::Impl *im, size_t n) {
	auto holder = std::make_shared<BoolArrayHolder>(n);
	im->arena_blocks.push_back(holder);
	return holder->data.get();
}

cui_color zero_color() { return cui_color{ 0, 0, 0, 0 }; }

int tone_enum(const Variant &v, int def) { return ::godot::cui_detail::parse_tone(v, def); }
int csize_enum(const Variant &v, int def) { return ::godot::cui_detail::parse_control_size(v, def); }
int talign_enum(const Variant &v, int def) { return ::godot::cui_detail::parse_text_align(v, def); }
int font_enum(const Variant &v, int def) { return ::godot::cui_detail::parse_font_role(v, def); }

int loader_style_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "dots", CUI_LOADER_DOTS }, { "bars", CUI_LOADER_BARS }, { "pulse", CUI_LOADER_PULSE },
		{ "orbit", CUI_LOADER_ORBIT }, { "grid", CUI_LOADER_GRID },
	});
}

int spinner_style_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "arc", CUI_SPINNER_ARC }, { "comet", CUI_SPINNER_COMET }, { "dot_matrix", CUI_SPINNER_DOT_MATRIX },
		{ "fill_drain", CUI_SPINNER_FILL_DRAIN }, { "radar", CUI_SPINNER_RADAR }, { "ripple", CUI_SPINNER_RIPPLE },
		{ "upload", CUI_SPINNER_UPLOAD }, { "download", CUI_SPINNER_DOWNLOAD }, { "transfer", CUI_SPINNER_TRANSFER },
		{ "orbit", CUI_SPINNER_ORBIT }, { "bounce", CUI_SPINNER_BOUNCE }, { "scan", CUI_SPINNER_SCAN },
		{ "pulse", CUI_SPINNER_PULSE }, { "spiral", CUI_SPINNER_SPIRAL }, { "plasma", CUI_SPINNER_PLASMA },
	});
}

int tag_status_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "pending", CUI_TAG_PENDING }, { "in_progress", CUI_TAG_IN_PROGRESS }, { "submitted", CUI_TAG_SUBMITTED },
		{ "in_review", CUI_TAG_IN_REVIEW }, { "success", CUI_TAG_SUCCESS }, { "failed", CUI_TAG_FAILED },
		{ "expired", CUI_TAG_EXPIRED }, { "custom", CUI_TAG_CUSTOM },
	});
}

int status_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "idle", CUI_STATUS_IDLE }, { "busy", CUI_STATUS_BUSY }, { "running", CUI_STATUS_BUSY },
		{ "success", CUI_STATUS_SUCCESS }, { "error", CUI_STATUS_ERROR },
	});
}

int placement_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "bottom_start", CUI_PLACE_BOTTOM_START }, { "bottom", CUI_PLACE_BOTTOM }, { "bottom_end", CUI_PLACE_BOTTOM_END },
		{ "top_start", CUI_PLACE_TOP_START }, { "top", CUI_PLACE_TOP }, { "top_end", CUI_PLACE_TOP_END },
		{ "right_start", CUI_PLACE_RIGHT_START }, { "left_start", CUI_PLACE_LEFT_START },
		{ "right", CUI_PLACE_RIGHT }, { "left", CUI_PLACE_LEFT },
	});
}

cui_texture tex_from_variant(CuiView::Impl *im, const Variant &v, const Dictionary &opts) {
	if (!im || v.get_type() == Variant::NIL) return 0;
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return (cui_texture)(uint64_t)(int64_t)v;
	CuiView::Impl::ImageEntry *entry = nullptr;
	if (im->ensure_image_entry(v, opts, entry) && entry) return entry->tex;
	return 0;
}

cui_texture tex_opt(CuiView::Impl *im, const Dictionary &d, const char *key) {
	if (!has_key(d, key)) return 0;
	return tex_from_variant(im, get_val(d, key), d);
}

const char *icon_field(CuiView::Impl *im, const Dictionary &d, const char *key) {
	if (!has_key(d, key)) return nullptr;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	return ::godot::cui_detail::icon_cstr(String(v), im->strings);
}

cui_swipe_action *parse_swipe_actions(CuiView::Impl *im, const Array &arr, int &out_count) {
	int n = arr.size();
	cui_swipe_action *out = arena_vec<cui_swipe_action>(im, (size_t)n);
	for (int i = 0; i < n; i++) {
		std::memset(&out[i], 0, sizeof(cui_swipe_action));
		Variant ev = arr[i];
		if (ev.get_type() == Variant::DICTIONARY) {
			Dictionary ed = ev;
			out[i].icon = icon_field(im, ed, "icon");
			String label = ed.get("label", "");
			out[i].label = im->strings.intern(to_std(label));
			if (has_key(ed, "tone")) out[i].tone = (cui_tone)tone_enum(get_val(ed, "tone"), CUI_TONE_NEUTRAL);
		} else {
			String label = String(ev);
			out[i].label = im->strings.intern(to_std(label));
		}
	}
	out_count = n;
	return out;
}

void build_feedback_misc(RegList &out) {
	const std::string cat = "反馈与展示";

	out.emplace_back("avatar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_avatar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, size);
		EXT_SN(im, d, &o, status);
		EXT_B(d, &o, square);
		o.image = tex_opt(im, d, "image");
		if (!o.image) o.image = tex_opt(im, d, "avatar");
		cui_avatar_ex(im->ui, cstr(im, a, 0, ""), &o);
		return true;
	});

	out.emplace_back("avatar_group", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		const char *const *names = arr_str(im, arg(a, 0, Array()), &n);
		cui_avatar_group(im->ui, names, n, iarg(a, 1, 4), farg(a, 2, 32.0f));
		return true;
	});

	out.emplace_back("banner", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_banner_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, tone, tone_enum);
		EXT_ICON(im, d, &o, icon);
		EXT_SN(im, d, &o, action);
		EXT_B(d, &o, dismissible);
		String text = sarg(a, 0, "");
		String key = arg(a, 1).get_type() == Variant::STRING ? sarg(a, 1) : (String("banner:open:") + text);
		bool def_open = has_key(d, "open") ? opt_bool(d, "open", true) : (arg(a, 1).get_type() == Variant::BOOL ? barg(a, 1, true) : true);
		bool *op = bstate(im, key, def_open);
		if (has_key(d, "open")) *op = opt_bool(d, "open", *op);
		bool action = cui_banner_ex(im->ui, cstr(im, a, 0, ""), op, &o);
		Dictionary r;
		r["action"] = action;
		r["clicked"] = action;
		r["open"] = *op;
		r["key"] = key;
		return r;
	});

	out.emplace_back("checklist", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "checklist");
		Array steps = aarg(a, 1);
		int n = steps.size();
		cui_check_step *arr = arena_vec<cui_check_step>(im, (size_t)n);
		std::vector<String> keys;
		for (int i = 0; i < n; i++) {
			std::memset(&arr[i], 0, sizeof(cui_check_step));
			Dictionary sd = steps[i].get_type() == Variant::DICTIONARY ? Dictionary(steps[i]) : Dictionary();
			arr[i].title = im->strings.intern(to_std(String(sd.get("title", "Step " + String::num_int64(i + 1)))));
			arr[i].description = has_key(sd, "description") ? cstr_opt_null(im, sd, "description") : nullptr;
			arr[i].action = has_key(sd, "action") ? cstr_opt_null(im, sd, "action") : nullptr;
			String skey = id + ":step:" + String::num_int64(i);
			bool *bp = bstate(im, skey, opt_bool(sd, "done", false));
			arr[i].done = *bp;
			keys.push_back(skey);
		}
		Dictionary d = darg(a, 2);
		cui_checklist_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, title);
		EXT_SN(im, d, &o, description);
		int action = cui_checklist_ex(im->ui, cstr(im, a, 0, "checklist"), arr, n, &o);
		Array done_arr;
		int done_count = 0;
		for (int i = 0; i < n; i++) {
			*bstate(im, keys[i], arr[i].done) = arr[i].done;
			done_arr.push_back(arr[i].done);
			if (arr[i].done) done_count++;
		}
		Dictionary r;
		r["action"] = action;
		r["index"] = action;
		r["done"] = done_arr;
		r["done_count"] = done_count;
		return r;
	});

	out.emplace_back("countdown", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_countdown_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, hide_days);
		EXT_B(d, &o, compact);
		cui_countdown_ex(im->ui, cstr(im, a, 0, "countdown"), dblarg(a, 1, 0.0), &o);
		return true;
	});

	out.emplace_back("counter", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_counter_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, format);
		EXT_F(d, &o, size);
		EXT_ENUM(d, &o, font, font_enum);
		EXT_C(d, &o, color);
		EXT_B(d, &o, group_thousands);
		cui_counter_ex(im->ui, cstr(im, a, 0, "counter"), dblarg(a, 1, 0.0), &o);
		return true;
	});

	out.emplace_back("dot_display", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_dot_display_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, pitch);
		EXT_C(d, &o, color);
		EXT_B(d, &o, accent);
		EXT_B(d, &o, no_dim);
		EXT_B(d, &o, marquee);
		EXT_ENUM(d, &o, align, talign_enum);
		EXT_Z(d, &o, width);
		cui_dot_display_ex(im->ui, cstr(im, a, 0, ""), &o);
		return true;
	});

	out.emplace_back("empty_state", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_empty_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ICON(im, d, &o, icon);
		EXT_SN(im, d, &o, description);
		EXT_SN(im, d, &o, action);
		return cui_empty_state_ex(im->ui, cstr(im, a, 0, "No data"), &o);
	});

	out.emplace_back("expandable_card_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_expandable_card_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, description);
		EXT_ICON(im, d, &o, icon);
		EXT_SN(im, d, &o, badge);
		EXT_ENUM(d, &o, badge_tone, tone_enum);
		String title = sarg(a, 0, "");
		String key = has_key(d, "state_key") ? String(d.get("state_key", "")) : (String("ec:open:") + title);
		bool def_open = arg(a, 1).get_type() == Variant::BOOL ? barg(a, 1, false) : opt_bool(d, "open", false);
		bool *op = bstate(im, key, def_open);
		if (has_key(d, "open")) *op = opt_bool(d, "open", *op);
		bool open_body = cui_expandable_card_begin(im->ui, cstr(im, a, 0, ""), op, &o);
		if (open_body) {
			push_scope(im, "expandable_card", [](cui_ctx *u) { cui_expandable_card_end(u); });
		}
		return open_body;
	});

	out.emplace_back("expandable_card_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "expandable_card")) cui_expandable_card_end(im->ui);
		return true;
	});

	out.emplace_back("expandable_text", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_expandable_text_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_I(d, &o, lines);
		EXT_F(d, &o, size);
		EXT_C(d, &o, color);
		EXT_C(d, &o, fade_to);
		return cui_expandable_text_ex(im->ui, cstr(im, a, 0, "text"), cstr(im, a, 1, ""), &o);
	});

	out.emplace_back("icon", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		const char *ic = ::godot::cui_detail::icon_cstr(sarg(a, 0, "info"), im->strings);
		float size = farg(a, 1, 16.0f);
		cui_color col = acolor(arg(a, 2, Variant()), zero_color());
		cui_icon(im->ui, ic, size, col);
		return true;
	});

	out.emplace_back("level_meter", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		const float *src = arr_f32(im, arg(a, 1, Array()), &n);
		int cap = n < 8 ? 8 : n;
		float *buf = arena_vec<float>(im, (size_t)cap);
		for (int i = 0; i < cap; i++) buf[i] = (src && i < n) ? src[i] : 0.0f;
		Dictionary d = darg(a, 2);
		cui_level_meter_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, min_db);
		EXT_F(d, &o, max_db);
		EXT_F(d, &o, length);
		EXT_F(d, &o, thickness);
		EXT_B(d, &o, horizontal);
		EXT_B(d, &o, scale);
		EXT_B(d, &o, segmented);
		EXT_F(d, &o, hold);
		EXT_F(d, &o, decay);
		return cui_level_meter_ex(im->ui, cstr(im, a, 0, "meter"), buf, n, &o);
	});

	out.emplace_back("loader", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 0);
		cui_loader_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, style, loader_style_enum);
		EXT_F(d, &o, size);
		EXT_C(d, &o, color);
		cui_loader_ex(im->ui, &o);
		return true;
	});

	out.emplace_back("meter", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_meter(im->ui, cstr(im, a, 0, ""), farg(a, 1, 0.0f), farg(a, 2, 100.0f), cstr(im, a, 3, ""));
		return true;
	});

	out.emplace_back("metric", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_metric_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, delta);
		EXT_SN(im, d, &o, delta_label);
		if (has_key(d, "spark")) {
			int sc = 0;
			const float *sp = arr_f32(im, get_val(d, "spark"), &sc);
			o.spark = sp;
			o.spark_count = sc;
		}
		EXT_ICON(im, d, &o, icon);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, lower_is_better);
		EXT_C(d, &o, color);
		cui_metric_ex(im->ui, cstr(im, a, 0, ""), cstr(im, a, 1, ""), &o);
		return true;
	});

	out.emplace_back("presence", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array users = aarg(a, 1);
		int n = users.size();
		cui_presence_user *arr = arena_vec<cui_presence_user>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			std::memset(&arr[i], 0, sizeof(cui_presence_user));
			Variant uv = users[i];
			if (uv.get_type() == Variant::DICTIONARY) {
				Dictionary ud = uv;
				arr[i].name = im->strings.intern(to_std(String(ud.get("name", "User"))));
				if (has_key(ud, "color")) arr[i].color = acolor(get_val(ud, "color"), zero_color());
				arr[i].avatar = tex_opt(im, ud, "avatar");
				if (!arr[i].avatar) arr[i].avatar = tex_opt(im, ud, "image");
				arr[i].idle = opt_bool(ud, "idle", false);
			} else {
				arr[i].name = im->strings.intern(to_std(String(uv)));
			}
		}
		cui_presence(im->ui, cstr(im, a, 0, "presence"), arr, n, iarg(a, 2, 5), farg(a, 3, 30.0f));
		return true;
	});

	out.emplace_back("presence_pill", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array users = aarg(a, 1);
		int n = users.size();
		cui_live_user *arr = arena_vec<cui_live_user>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			std::memset(&arr[i], 0, sizeof(cui_live_user));
			Dictionary ud = users[i].get_type() == Variant::DICTIONARY ? Dictionary(users[i]) : Dictionary();
			arr[i].name = im->strings.intern(to_std(String(ud.get("name", "User"))));
			if (has_key(ud, "color")) arr[i].color = acolor(get_val(ud, "color"), zero_color());
			if (has_key(ud, "tone")) arr[i].tone = (cui_tone)tone_enum(get_val(ud, "tone"), CUI_TONE_NEUTRAL);
			arr[i].x = opt_float(ud, "x", 0.0f);
			arr[i].y = opt_float(ud, "y", 0.0f);
			arr[i].says = has_key(ud, "says") ? cstr_opt_null(im, ud, "says") : nullptr;
			arr[i].speaking = opt_bool(ud, "speaking", false);
			arr[i].away = opt_bool(ud, "away", false);
			arr[i].avatar = tex_opt(im, ud, "avatar");
			if (!arr[i].avatar) arr[i].avatar = tex_opt(im, ud, "image");
		}
		Dictionary d = darg(a, 2);
		cui_presence_pill_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, size);
		EXT_I(d, &o, max_visible);
		cui_presence_pill_ex(im->ui, cstr(im, a, 0, "pill"), arr, n, &o);
		return true;
	});

	out.emplace_back("progress_ring", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_progress_ring(im->ui, cstr(im, a, 0, "ring"), farg(a, 1, 0.0f), farg(a, 2, 96.0f));
		return true;
	});

	out.emplace_back("readout", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_readout_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, unit);
		EXT_SN(im, d, &o, detail);
		EXT_ENUM(d, &o, size, csize_enum);
		EXT_ENUM(d, &o, tone, tone_enum);
		EXT_B(d, &o, accent);
		EXT_ENUM(d, &o, align, talign_enum);
		EXT_Z(d, &o, width);
		cui_readout_ex(im->ui, cstr(im, a, 0, ""), cstr(im, a, 1, ""), &o);
		return true;
	});

	out.emplace_back("result_card", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 3);
		cui_texture tex = tex_from_variant(im, arg(a, 1, Variant()), d);
		if (!tex) tex = tex_opt(im, d, "image");
		cui_result_card_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, caption);
		EXT_SN(im, d, &o, badge);
		EXT_ENUM(d, &o, badge_tone, tone_enum);
		EXT_I(d, &o, image_w);
		EXT_I(d, &o, image_h);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, aspect);
		return cui_result_card_ex(im->ui, cstr(im, a, 0, "card"), tex, cstr(im, a, 2, ""), &o);
	});

	out.emplace_back("selection_bar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "selbar");
		Array actions = aarg(a, 2);
		int acount = actions.size();
		cui_selection_action *acts = arena_vec<cui_selection_action>(im, (size_t)acount);
		for (int i = 0; i < acount; i++) {
			std::memset(&acts[i], 0, sizeof(cui_selection_action));
			Dictionary ad = actions[i].get_type() == Variant::DICTIONARY ? Dictionary(actions[i]) : Dictionary();
			acts[i].icon = icon_field(im, ad, "icon");
			acts[i].label = im->strings.intern(to_std(String(ad.get("label", ""))));
			if (has_key(ad, "tone")) acts[i].tone = (cui_tone)tone_enum(get_val(ad, "tone"), CUI_TONE_NEUTRAL);
		}
		Dictionary d = darg(a, 3);
		cui_selection_bar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, count_format);
		EXT_B(d, &o, no_escape);
		if (has_key(d, "anchor")) o.anchor = (cui_id)(int64_t)get_val(d, "anchor");

		bool *flags = nullptr;
		int item_count = 0;
		Variant selv = d.get("selected", Variant());
		Array init_arr = selv.get_type() == Variant::ARRAY ? Array(selv) : Array();
		item_count = opt_int(d, "item_count", init_arr.size());
		if (init_arr.size() > item_count) item_count = init_arr.size();
		if (item_count < 0) item_count = 0;
		if (item_count > 65536) item_count = 65536;
		std::vector<String> keys;
		if (item_count > 0) {
			flags = arena_bools(im, (size_t)item_count);
			for (int i = 0; i < item_count; i++) {
				String k = id + ":sel:" + String::num_int64(i);
				bool defv = i < init_arr.size() ? (bool)init_arr[i] : false;
				bool *bp = bstate(im, k, defv);
				if (i < init_arr.size() && has_key(d, "controlled")) *bp = defv;
				flags[i] = *bp;
				keys.push_back(k);
			}
			o.selected = flags;
			o.item_count = item_count;
		}
		int count = iarg(a, 1, 0);
		int ret = cui_selection_bar_ex(im->ui, cstr(im, a, 0, "selbar"), count, acts, acount, &o);
		Array cur;
		int selected_count = 0;
		if (item_count > 0) {
			for (int i = 0; i < item_count; i++) {
				*bstate(im, keys[i], flags[i]) = flags[i];
				cur.push_back(flags[i]);
				if (flags[i]) selected_count++;
			}
		}
		Dictionary r;
		r["action"] = ret;
		r["result"] = ret;
		r["cleared"] = (ret == CUI_SELECTION_CLEARED);
		r["count"] = item_count > 0 ? selected_count : count;
		r["selected"] = cur;
		return r;
	});

	out.emplace_back("selection_ring", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d;
		cui_color col = zero_color();
		if (arg(a, 0).get_type() == Variant::DICTIONARY) {
			d = darg(a, 0);
			col = acolor(d.get("color", Variant()), zero_color());
		} else {
			col = acolor(arg(a, 0, Variant()), zero_color());
			d = darg(a, 1);
			if (has_key(d, "color")) col = acolor(get_val(d, "color"), col);
		}
		cui_selection_ring_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, name);
		EXT_F(d, &o, radius);
		cui_selection_ring_ex(im->ui, col, &o);
		return true;
	});

	out.emplace_back("skeleton", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_size w = asize(arg(a, 0, String("fill")), cui_size{ CUI_SIZE_GROW, 1.0f });
		cui_skeleton(im->ui, w, farg(a, 1, 14.0f));
		return true;
	});

	out.emplace_back("skeleton_group_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 0);
		cui_skeleton_group_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, dither);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, gap);
		cui_skeleton_group_begin_ex(im->ui, &o);
		push_scope(im, "skeleton_group", [](cui_ctx *u) { cui_skeleton_group_end(u); });
		return true;
	});

	out.emplace_back("skeleton_group_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "skeleton_group")) cui_skeleton_group_end(im->ui);
		return true;
	});

	out.emplace_back("spinner", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_spinner_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, style, spinner_style_enum);
		EXT_C(d, &o, color);
		EXT_C(d, &o, track);
		cui_spinner_ex(im->ui, farg(a, 0, 20.0f), &o);
		return true;
	});

	out.emplace_back("status_spinner", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_status_spinner_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, size);
		EXT_C(d, &o, color);
		EXT_B(d, &o, keep);
		cui_status s = (cui_status)status_enum(arg(a, 1, String("busy")), CUI_STATUS_BUSY);
		return cui_status_spinner_ex(im->ui, cstr(im, a, 0, "status"), s, &o);
	});

	out.emplace_back("status_tag", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_status_tag_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, size, csize_enum);
		EXT_B(d, &o, removable);
		EXT_ICON(im, d, &o, icon);
		EXT_ENUM(d, &o, tone, tone_enum);
		EXT_SN(im, d, &o, id);
		cui_tag_status st = (cui_tag_status)tag_status_enum(arg(a, 1, String("pending")), CUI_TAG_PENDING);
		return cui_status_tag_ex(im->ui, cstr(im, a, 0, ""), st, &o);
	});

	out.emplace_back("swipe_item_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int ln = 0, rn = 0;
		cui_swipe_action *left = parse_swipe_actions(im, aarg(a, 1), ln);
		cui_swipe_action *right = parse_swipe_actions(im, aarg(a, 2), rn);
		cui_swipe_item_begin(im->ui, cstr(im, a, 0, "row"), left, ln, right, rn);
		push_scope(im, "swipe_item", [](cui_ctx *u) { (void)cui_swipe_item_end(u); });
		return true;
	});

	out.emplace_back("swipe_item_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return -1;
		if (!pop_scope(im, "swipe_item")) return -1;
		return (int)cui_swipe_item_end(im->ui);
	});

	out.emplace_back("theme_switcher", cat, [](CuiView::Impl *im, CuiView *v, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		bool with_system = barg(a, 1, true);
		String key = a.size() > 2 ? sarg(a, 2, "theme_switcher:mode") : String("theme_switcher:mode");
		int def_mode = iarg(a, 0, im->dark_mode ? 1 : 0);
		int *mode = istate(im, key, def_mode);
		CharString key_utf8 = key.utf8();
		cui_push_id(im->ui, key_utf8.get_data());
		bool changed = cui_theme_switcher(im->ui, mode, with_system);
		cui_pop_id(im->ui);
		if (*mode == 2 && with_system) {
			DisplayServer *ds = DisplayServer::get_singleton();
			bool sys_dark = ds ? ds->is_dark_mode() : im->dark_mode;
			if (cui_get_theme_mode(im->ui) != (sys_dark ? CUI_THEME_DARK : CUI_THEME_LIGHT)) {
				cui_set_theme(im->ui, sys_dark ? CUI_THEME_DARK : CUI_THEME_LIGHT);
			}
			if (v) v->set_dark_mode(sys_dark);
			im->dark_mode = sys_dark;
			im->dirty = true;
		} else {
			bool dark = cui_get_theme_mode(im->ui) == CUI_THEME_DARK;
			if (v) v->set_dark_mode(dark);
			im->dark_mode = dark;
			im->dirty = true;
		}
		Dictionary r = res_changed("mode", *mode, changed);
		r["value"] = *mode;
		return r;
	});

	out.emplace_back("theme_toggle", cat, [](CuiView::Impl *im, CuiView *v, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		bool clicked = cui_theme_toggle(im->ui);
		bool dark = cui_get_theme_mode(im->ui) == CUI_THEME_DARK;
		im->dark_mode = dark;
		if (v) v->set_dark_mode(dark);
		return clicked;
	});

	out.emplace_back("ticker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array items = aarg(a, 1);
		int n = items.size();
		cui_ticker_item *arr = arena_vec<cui_ticker_item>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			std::memset(&arr[i], 0, sizeof(cui_ticker_item));
			Dictionary td = items[i].get_type() == Variant::DICTIONARY ? Dictionary(items[i]) : Dictionary();
			arr[i].label = im->strings.intern(to_std(String(td.get("label", ""))));
			arr[i].value = has_key(td, "value") ? cstr_opt_null(im, td, "value") : nullptr;
			arr[i].delta = opt_float(td, "delta", 0.0f);
			arr[i].lower_is_better = opt_bool(td, "lower_is_better", false);
		}
		Dictionary d = darg(a, 2);
		cui_ticker_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, speed);
		EXT_F(d, &o, height);
		cui_ticker_ex(im->ui, cstr(im, a, 0, "ticker"), arr, n, &o);
		return true;
	});

	out.emplace_back("toc", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return -1;
		Array items = aarg(a, 1);
		int n = items.size();
		cui_toc_item *arr = arena_vec<cui_toc_item>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			std::memset(&arr[i], 0, sizeof(cui_toc_item));
			Dictionary td = items[i].get_type() == Variant::DICTIONARY ? Dictionary(items[i]) : Dictionary();
			arr[i].title = im->strings.intern(to_std(String(td.get("title", ""))));
			arr[i].anchor = im->strings.intern(to_std(String(td.get("anchor", ""))));
			arr[i].level = opt_int(td, "level", 0);
		}
		return (int)cui_toc(im->ui, cstr(im, a, 0, "scroll"), arr, n);
	});

	out.emplace_back("toc_anchor", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_toc_anchor(im->ui, cstr(im, a, 0, "anchor"));
		return true;
	});

	out.emplace_back("user_menu_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant(false);
		Dictionary d = darg(a, 1);
		cui_user_menu_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, detail);
		EXT_SN(im, d, &o, status);
		EXT_B(d, &o, compact);
		EXT_ENUM(d, &o, placement, placement_enum);
		EXT_F(d, &o, width);
		o.avatar = tex_opt(im, d, "avatar");
		if (!o.avatar) o.avatar = tex_opt(im, d, "image");
		bool open = cui_user_menu_begin(im->ui, cstr(im, a, 0, "User"), &o);
		if (open) push_scope(im, "user_menu", [](cui_ctx *u) { cui_user_menu_end(u); });
		return open;
	});

	out.emplace_back("user_menu_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "user_menu")) cui_user_menu_end(im->ui);
		return true;
	});
}
} // namespace

CUI_EXT_REGISTER(build_feedback_misc)

} // namespace cui_ext
} // namespace godot
