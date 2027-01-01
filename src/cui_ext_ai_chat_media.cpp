#include "cui_ext.h"

#include <cstring>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

int task_status_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "pending", CUI_TASK_PENDING }, { "waiting", CUI_TASK_PENDING },
		{ "running", CUI_TASK_RUNNING }, { "in_progress", CUI_TASK_RUNNING },
		{ "done", CUI_TASK_DONE }, { "complete", CUI_TASK_DONE }, { "completed", CUI_TASK_DONE }, { "success", CUI_TASK_DONE },
		{ "failed", CUI_TASK_FAILED }, { "error", CUI_TASK_FAILED },
		{ "skipped", CUI_TASK_SKIPPED },
	});
}

int voice_state_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "idle", CUI_VOICE_IDLE }, { "waiting", CUI_VOICE_IDLE },
		{ "listening", CUI_VOICE_LISTENING }, { "think", CUI_VOICE_THINKING }, { "thinking", CUI_VOICE_THINKING },
		{ "speaking", CUI_VOICE_SPEAKING }, { "muted", CUI_VOICE_MUTED },
	});
}

int voice_owner_enum(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "you", CUI_VOICE_YOU }, { "user", CUI_VOICE_YOU }, { "me", CUI_VOICE_YOU },
		{ "reply", CUI_VOICE_REPLY }, { "assistant", CUI_VOICE_REPLY }, { "ai", CUI_VOICE_REPLY },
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

cui_color zero_color() { return cui_color{ 0, 0, 0, 0 }; }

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
	return icon_cstr(String(v), im->strings);
}

String state_key(const Dictionary &d, const String &def_key) {
	if (has_key(d, "state_key")) return String(get_val(d, "state_key"));
	return def_key;
}

cui_model *parse_models(CuiView::Impl *im, const Variant &v, int &out_count) {
	out_count = 0;
	if (v.get_type() != Variant::ARRAY) return nullptr;
	Array arr = v;
	int n = arr.size();
	if (n <= 0) return nullptr;
	cui_model *m = arena_vec<cui_model>(im, (size_t)n);
	for (int i = 0; i < n; i++) {
		std::memset(&m[i], 0, sizeof(cui_model));
		Variant ev = arr[i];
		if (ev.get_type() == Variant::DICTIONARY) {
			Dictionary md = ev;
			m[i].name = cstr_opt(im, md, "name", "Model");
			m[i].detail = cstr_opt_null(im, md, "detail");
			m[i].badge = cstr_opt_null(im, md, "badge");
			m[i].icon = icon_field(im, md, "icon");
		} else {
			m[i].name = im->strings.intern(to_std(String(ev)));
		}
	}
	out_count = n;
	return m;
}

void fill_source(CuiView::Impl *im, const Variant &v, cui_source &s) {
	std::memset(&s, 0, sizeof s);
	if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		s.title = has_key(d, "title") ? cstr_opt_null(im, d, "title") : nullptr;
		s.url = cstr_opt_null(im, d, "url");
		s.snippet = cstr_opt_null(im, d, "snippet");
	} else if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		s.url = im->strings.intern(to_std(String(v)));
	}
}

cui_source *parse_sources(CuiView::Impl *im, const Variant &v, int &out_count) {
	out_count = 0;
	if (v.get_type() != Variant::ARRAY) return nullptr;
	Array arr = v;
	int n = arr.size();
	if (n <= 0) return nullptr;
	cui_source *s = arena_vec<cui_source>(im, (size_t)n);
	for (int i = 0; i < n; i++) fill_source(im, arr[i], s[i]);
	out_count = n;
	return s;
}

const uint8_t *owners_from_variant(CuiView::Impl *im, const Variant &v, int &out_count) {
	out_count = 0;
	std::vector<uint8_t> vals;
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back((uint8_t)voice_owner_enum(a[i], CUI_VOICE_YOU));
	} else if (v.get_type() == Variant::PACKED_BYTE_ARRAY) {
		PackedByteArray a = v;
		for (int i = 0; i < a.size(); i++) vals.push_back(a[i] ? 1 : 0);
	} else {
		int n = 0;
		const int *ip = arr_i32(im, v, &n);
		for (int i = 0; i < n; i++) vals.push_back((uint8_t)(ip[i] != 0 ? 1 : 0));
	}
	out_count = (int)vals.size();
	if (vals.empty()) return nullptr;
	uint8_t *dst = arena_vec<uint8_t>(im, vals.size());
	std::memcpy(dst, vals.data(), vals.size());
	return dst;
}

void build_ai_chat_media(RegList &out) {
	const std::string cat = "AI 与协作";
	const std::string mcat = "语音与媒体";

	out.emplace_back("agent_plan", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Variant sv = arg(a, 1, Array());
		int n = sv.get_type() == Variant::ARRAY ? Array(sv).size() : 0;
		cui_plan_step *steps = n > 0 ? arena_vec<cui_plan_step>(im, (size_t)n) : nullptr;
		for (int i = 0; i < n; i++) {
			std::memset(&steps[i], 0, sizeof(cui_plan_step));
			Variant ev = Array(sv)[i];
			if (ev.get_type() == Variant::DICTIONARY) {
				Dictionary sd = ev;
				steps[i].title = im->strings.intern(to_std(String(sd.get("title", "Step"))));
				steps[i].detail = cstr_opt_null(im, sd, "detail");
				if (has_key(sd, "status")) steps[i].status = (cui_task_status)task_status_enum(get_val(sd, "status"), CUI_TASK_PENDING);
			} else {
				steps[i].title = im->strings.intern(to_std(String(ev)));
			}
		}
		Dictionary d = darg(a, 2);
		cui_agent_plan_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, title);
		int clicked = cui_agent_plan_ex(im->ui, cstr(im, a, 0, "plan"), steps, n, &o);
		return clicked;
	});

	out.emplace_back("agent_status", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_agent_status_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, status, task_status_enum);
		EXT_F(d, &o, seconds);
		EXT_ICON(im, d, &o, icon);
		cui_agent_status_ex(im->ui, cstr(im, a, 0, "Working..."), &o);
		return true;
	});

	out.emplace_back("chat_composer", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "composer");
		Dictionary d = darg(a, 1);
		String buf_key = state_key(d, id + ":buf");
		size_t cap = (size_t)clampi(opt_int(d, "cap", 4096), 64, 4 * 1024 * 1024);
		String init_text = d.get("initial_text", d.get("text", ""));
		size_t actual = 0;
		char *buf = tstate(im, buf_key, cap, init_text, &actual);
		if (opt_bool(d, "clear", false)) buf[0] = '\0';

		cui_composer_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, placeholder);
		EXT_B(d, &o, busy);
		EXT_I(d, &o, max_lines);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, mic);
		EXT_F(d, &o, record_seconds);

		int ac = 0;
		o.attachments = arr_str(im, d.get("attachments", Array()), &ac);
		o.attachment_count = ac;
		int removed = -1;
		o.removed = &removed;

		int mc = 0;
		o.models = parse_models(im, d.get("models", Array()), mc);
		o.model_count = mc;
		String model_key = state_key(d, buf_key + ":model");
		int *mp = istate(im, model_key, opt_int(d, "model", 0));
		if (has_key(d, "set_model")) *mp = opt_int(d, "set_model", *mp);
		o.model = mp;

		String rec_key = buf_key + ":recording";
		bool *rp = bstate(im, rec_key, opt_bool(d, "recording", false));
		if (has_key(d, "set_recording")) *rp = opt_bool(d, "set_recording", *rp);
		o.recording = *rp;
		o.levels = arr_f32(im, d.get("levels", Array()), &o.level_count);

		int flags = cui_chat_composer_ex(im->ui, cstr(im, a, 0, "composer"), buf, actual, &o);
		if (flags & CUI_COMPOSER_RECORD) *rp = true;
		if (flags & (CUI_COMPOSER_CANCEL | CUI_COMPOSER_VOICE)) *rp = false;

		String cur_text = String::utf8(buf);
		String submitted;
		if (flags & CUI_COMPOSER_SEND) {
			submitted = cur_text;
			if (opt_bool(d, "auto_clear", true)) {
				buf[0] = '\0';
				cur_text = String();
			}
		}

		Dictionary r;
		r["flags"] = flags;
		r["send"] = (flags & CUI_COMPOSER_SEND) != 0;
		r["stop"] = (flags & CUI_COMPOSER_STOP) != 0;
		r["attach"] = (flags & CUI_COMPOSER_ATTACH) != 0;
		r["remove"] = (flags & CUI_COMPOSER_REMOVE) != 0;
		r["removed"] = removed;
		r["model_flag"] = (flags & CUI_COMPOSER_MODEL) != 0;
		r["model"] = *mp;
		r["record"] = (flags & CUI_COMPOSER_RECORD) != 0;
		r["cancel"] = (flags & CUI_COMPOSER_CANCEL) != 0;
		r["voice"] = (flags & CUI_COMPOSER_VOICE) != 0;
		r["recording"] = *rp;
		r["text"] = cur_text;
		r["submitted"] = submitted;
		r["buf_key"] = buf_key;
		return r;
	});

	out.emplace_back("chat_divider", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		const char *label = cstr(im, a, 0, "Today");
		cui_chat_divider(im->ui, label);
		return true;
	});

	out.emplace_back("chat_message", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_chat_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, mine);
		if (!has_key(d, "mine") && has_key(d, "role")) {
			String role = String(get_val(d, "role")).to_lower();
			o.mine = (role == "user" || role == "me" || role == "mine" || role == "human");
		}
		EXT_SN(im, d, &o, author);
		EXT_SN(im, d, &o, time);
		EXT_SN(im, d, &o, status);
		EXT_B(d, &o, grouped);
		EXT_B(d, &o, last_in_group);
		EXT_B(d, &o, markdown);
		o.avatar = tex_opt(im, d, "avatar");
		if (!o.avatar) o.avatar = tex_opt(im, d, "image");
		cui_markdown_result mr;
		std::memset(&mr, 0, sizeof mr);
		if (o.markdown) o.markdown_result = &mr;
		cui_chat_message_ex(im->ui, cstr(im, a, 0, ""), &o);

		Dictionary r;
		r["link"] = mr.link ? String::utf8(mr.link) : String();
		r["link_clicked"] = mr.link != nullptr;
		r["hovered_link"] = mr.hovered_link ? String::utf8(mr.hovered_link) : String();
		r["task_offset"] = mr.task_offset;
		r["task_line"] = mr.task_line;
		r["task_checked"] = mr.task_checked;
		r["height"] = mr.height;
		return r;
	});

	out.emplace_back("citation", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_source s;
		fill_source(im, arg(a, 1, Variant()), s);
		const cui_source *sp = (s.title || s.url || s.snippet) ? &s : nullptr;
		bool clicked = cui_citation(im->ui, iarg(a, 0, 1), sp);
		return clicked;
	});

	out.emplace_back("comment", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "comment");
		Dictionary d = darg(a, 3);
		String key = state_key(d, id);
		int *likes = istate(im, key + ":likes", opt_int(d, "likes", 0));
		bool *liked = bstate(im, key + ":liked", opt_bool(d, "liked", false));
		if (has_key(d, "set_likes")) *likes = opt_int(d, "set_likes", *likes);
		if (has_key(d, "set_liked")) *liked = opt_bool(d, "set_liked", *liked);

		cui_comment_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, time);
		EXT_I(d, &o, depth);
		o.likes = likes;
		o.liked = liked;
		EXT_B(d, &o, edited);
		EXT_SN(im, d, &o, badge);

		int flags = cui_comment_ex(im->ui, cstr(im, a, 0, "comment"), cstr(im, a, 1, "User"), cstr(im, a, 2, ""), &o);
		Dictionary r;
		r["flags"] = flags;
		r["like"] = (flags & CUI_COMMENT_LIKE) != 0;
		r["reply"] = (flags & CUI_COMMENT_REPLY) != 0;
		r["liked"] = *liked;
		r["likes"] = *likes;
		r["state_key"] = key;
		return r;
	});

	out.emplace_back("context_meter", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 3);
		cui_context_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, unit);
		Variant pv = d.get("parts", Array());
		if (pv.get_type() == Variant::ARRAY) {
			Array parts = pv;
			int n = parts.size();
			if (n > 0) {
				cui_viz_item *items = arena_vec<cui_viz_item>(im, (size_t)n);
				for (int i = 0; i < n; i++) {
					std::memset(&items[i], 0, sizeof(cui_viz_item));
					Variant ev = parts[i];
					if (ev.get_type() == Variant::DICTIONARY) {
						Dictionary pd = ev;
						items[i].label = cstr_opt(im, pd, "label", "");
						items[i].value = opt_float(pd, "value", 0.0f);
						items[i].color = has_key(pd, "color") ? acolor(get_val(pd, "color"), zero_color()) : zero_color();
					}
				}
				o.parts = items;
				o.part_count = n;
			}
		}
		cui_context_meter_ex(im->ui, cstr(im, a, 0, "context"), farg(a, 1, 0.0f), farg(a, 2, 200000.0f), &o);
		return true;
	});

	out.emplace_back("control_tile", mcat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Tile");
		Dictionary d = darg(a, 2);
		bool def_on = arg(a, 1).get_type() == Variant::BOOL ? barg(a, 1, false) : opt_bool(d, "on", false);
		String key = state_key(d, label + ":on");
		bool *bp = bstate(im, key, def_on);
		if (has_key(d, "set_on")) *bp = opt_bool(d, "set_on", *bp);

		cui_tile_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ICON(im, d, &o, icon);
		EXT_SN(im, d, &o, detail);
		EXT_C(d, &o, color);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, wide);

		bool changed = cui_control_tile_ex(im->ui, cstr(im, a, 0, "Tile"), bp, &o);
		Dictionary r = res_changed("value", *bp, changed);
		r["on"] = *bp;
		r["state_key"] = key;
		return r;
	});

	out.emplace_back("model_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "model_picker");
		Dictionary d;
		int init_sel = 0;
		if (arg(a, 2).get_type() == Variant::DICTIONARY) d = a[2];
		else { init_sel = iarg(a, 2, 0); d = darg(a, 3); }

		int count = 0;
		cui_model *models = parse_models(im, arg(a, 1, Array()), count);
		String key = state_key(d, id + ":selected");
		int *sel = istate(im, key, init_sel);
		if (has_key(d, "set_selected")) *sel = opt_int(d, "set_selected", *sel);

		cui_model_picker_opts o;
		std::memset(&o, 0, sizeof o);
		o.placement = CUI_PLACE_BOTTOM_START;
		EXT_B(d, &o, ghost);
		EXT_ENUM(d, &o, placement, placement_enum);

		bool changed = cui_model_picker_ex(im->ui, cstr(im, a, 0, "model_picker"), models, count, sel, &o);
		Dictionary r = res_changed("selected", *sel, changed);
		r["index"] = *sel;
		r["state_key"] = key;
		return r;
	});

	out.emplace_back("now_playing", mcat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "now_playing");
		Dictionary d = darg(a, 1);
		String key = state_key(d, id);
		float *pos = fstate(im, key + ":position", opt_float(d, "position", 0.0f));
		bool *playing = bstate(im, key + ":playing", opt_bool(d, "playing", false));
		if (has_key(d, "set_position")) *pos = opt_float(d, "set_position", *pos);
		if (has_key(d, "set_playing")) *playing = opt_bool(d, "set_playing", *playing);

		cui_now_playing np;
		std::memset(&np, 0, sizeof np);
		np.title = cstr_opt(im, d, "title", "Untitled");
		np.artist = cstr_opt(im, d, "artist", "Unknown Artist");
		np.art = tex_opt(im, d, "art");
		if (!np.art) np.art = tex_opt(im, d, "image");
		EXT_C(d, &np, art_color);
		np.position = *pos;
		np.duration = opt_float(d, "duration", 214.0f);
		np.playing = *playing;

		cui_now_playing_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, compact);

		int flags = cui_now_playing_ex(im->ui, cstr(im, a, 0, "now_playing"), &np, &o);
		*pos = np.position;
		*playing = np.playing;

		Dictionary r;
		r["flags"] = flags;
		r["toggle"] = (flags & CUI_PLAYER_TOGGLE) != 0;
		r["prev"] = (flags & CUI_PLAYER_PREV) != 0;
		r["next"] = (flags & CUI_PLAYER_NEXT) != 0;
		r["seek"] = (flags & CUI_PLAYER_SEEK) != 0;
		r["position"] = np.position;
		r["duration"] = np.duration;
		r["playing"] = np.playing;
		r["state_key"] = key;
		return r;
	});

	out.emplace_back("prompt_suggestions", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array items = aarg(a, 1);
		int n = items.size();
		cui_prompt_suggestion *arr = n > 0 ? arena_vec<cui_prompt_suggestion>(im, (size_t)n) : nullptr;
		for (int i = 0; i < n; i++) {
			std::memset(&arr[i], 0, sizeof(cui_prompt_suggestion));
			Variant ev = items[i];
			if (ev.get_type() == Variant::DICTIONARY) {
				Dictionary sd = ev;
				arr[i].icon = icon_field(im, sd, "icon");
				arr[i].title = im->strings.intern(to_std(String(sd.get("title", "Suggestion"))));
				arr[i].detail = cstr_opt_null(im, sd, "detail");
			} else {
				arr[i].title = im->strings.intern(to_std(String(ev)));
			}
		}
		Dictionary d = darg(a, 2);
		cui_prompt_suggestions_opts o;
		std::memset(&o, 0, sizeof o);
		if (arg(a, 2).get_type() == Variant::INT || arg(a, 2).get_type() == Variant::FLOAT) o.columns = iarg(a, 2, 2);
		EXT_I(d, &o, columns);
		int clicked = cui_prompt_suggestions_ex(im->ui, cstr(im, a, 0, "suggestions"), arr, n, &o);
		return clicked;
	});

	out.emplace_back("reasoning_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_reasoning_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, thinking);
		EXT_F(d, &o, seconds);
		EXT_SN(im, d, &o, title);
		bool body_open = cui_reasoning_begin(im->ui, cstr(im, a, 0, "reasoning"), &o);
		if (body_open) push_scope(im, "reasoning", [](cui_ctx *u) { cui_reasoning_end(u); });
		return body_open;
	});

	out.emplace_back("reasoning_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "reasoning")) {
			cui_reasoning_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("source_list", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_source *sources = parse_sources(im, arg(a, 1, Array()), n);
		int clicked = cui_source_list(im->ui, cstr(im, a, 0, "sources"), sources, n);
		return clicked;
	});

	out.emplace_back("tool_call", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_tool_call_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, status, task_status_enum);
		EXT_ICON(im, d, &o, icon);
		EXT_SN(im, d, &o, detail);
		EXT_SN(im, d, &o, input);
		EXT_SN(im, d, &o, output);
		EXT_F(d, &o, seconds);
		cui_tool_call_ex(im->ui, cstr(im, a, 0, "tool"), cstr(im, a, 1, "tool"), &o);
		return true;
	});

	out.emplace_back("typing_indicator", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		const char *name = arg(a, 0).get_type() == Variant::NIL ? nullptr : cstr(im, a, 0, "Assistant");
		cui_typing_indicator(im->ui, name);
		return true;
	});

	out.emplace_back("voice_note", mcat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "voice_note");
		Dictionary d;
		Variant lv;
		if (arg(a, 1).get_type() == Variant::DICTIONARY) {
			d = a[1];
			lv = d.get("levels", Array());
		} else {
			lv = arg(a, 1, Array());
			d = darg(a, 2);
		}
		String key = state_key(d, id);
		float *pos = fstate(im, key + ":position", opt_float(d, "position", 0.0f));
		float *speed = fstate(im, key + ":speed", opt_float(d, "speed", 1.0f));
		bool *playing = bstate(im, key + ":playing", opt_bool(d, "playing", false));
		if (has_key(d, "set_position")) *pos = opt_float(d, "set_position", *pos);
		if (has_key(d, "set_speed")) *speed = opt_float(d, "set_speed", *speed);
		if (has_key(d, "set_playing")) *playing = opt_bool(d, "set_playing", *playing);

		cui_voice_note note;
		std::memset(&note, 0, sizeof note);
		note.levels = arr_f32(im, lv, &note.count);
		note.position = *pos;
		note.duration = opt_float(d, "duration", 24.0f);
		note.speed = *speed;
		note.playing = *playing;

		cui_voice_note_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, mine);
		EXT_Z(d, &o, width);

		int flags = cui_voice_note_ex(im->ui, cstr(im, a, 0, "voice_note"), &note, &o);
		*pos = note.position;
		*speed = note.speed;
		*playing = note.playing;

		Dictionary r;
		r["flags"] = flags;
		r["toggle"] = (flags & CUI_PLAYER_TOGGLE) != 0;
		r["seek"] = (flags & CUI_PLAYER_SEEK) != 0;
		r["speed_changed"] = (flags & CUI_PLAYER_SPEED) != 0;
		r["position"] = note.position;
		r["duration"] = note.duration;
		r["speed"] = note.speed;
		r["playing"] = note.playing;
		r["state_key"] = key;
		return r;
	});

	out.emplace_back("voice_orb", mcat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int state = voice_state_enum(arg(a, 1, Variant("listening")), CUI_VOICE_LISTENING);
		float level = farg(a, 2, 0.0f);
		Dictionary d = darg(a, 3);
		cui_voice_orb_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, size);
		EXT_C(d, &o, color);
		bool clicked = cui_voice_orb_ex(im->ui, cstr(im, a, 0, "voice_orb"), (cui_voice_state)state, level, &o);
		return clicked;
	});

	out.emplace_back("voice_resample", mcat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return PackedFloat32Array();
		int count = 0;
		const float *levels = arr_f32(im, arg(a, 0, Array()), &count);
		int columns = a.size() >= 3 ? iarg(a, 2, 0) : iarg(a, 1, 0);
		if (columns <= 0) return PackedFloat32Array();
		if (columns > 1000000) columns = 1000000;
		std::vector<float> out((size_t)columns, CUI_VOICE_SILENT);
		int written = cui_voice_resample(count > 0 ? levels : nullptr, count, out.data(), columns);
		PackedFloat32Array result;
		if (written > 0) {
			result.resize(written);
			float *dst = result.ptrw();
			std::memcpy(dst, out.data(), sizeof(float) * (size_t)written);
		}
		return result;
	});

	out.emplace_back("voice_session", mcat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "voice_session");
		int state = voice_state_enum(arg(a, 1, Variant("listening")), CUI_VOICE_LISTENING);
		Dictionary d = darg(a, 3);

		cui_voice_session_opts o;
		std::memset(&o, 0, sizeof o);
		int lc = 0;
		const float *levels = arr_f32(im, arg(a, 2, Array()), &lc);
		int oc = 0;
		const uint8_t *owners = owners_from_variant(im, d.get("owners", Array()), oc);
		if (owners && oc == lc && lc > 0) o.owners = owners;

		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, transcript);
		EXT_SN(im, d, &o, upcoming);
		EXT_ENUM(d, &o, speaker, voice_owner_enum);
		EXT_SN(im, d, &o, you);
		EXT_SN(im, d, &o, assistant);
		EXT_B(d, &o, no_end);
		EXT_Z(d, &o, width);

		String key = state_key(d, id);
		bool *muted = opt_bool(d, "no_mute", false) ? nullptr : bstate(im, key + ":muted", opt_bool(d, "muted", false));
		if (muted && has_key(d, "set_muted")) *muted = opt_bool(d, "set_muted", *muted);
		o.muted = muted;

		int flags = cui_voice_session_ex(im->ui, cstr(im, a, 0, "voice_session"), (cui_voice_state)state, levels, lc, &o);
		Dictionary r;
		r["flags"] = flags;
		r["mute"] = (flags & CUI_VOICE_SESSION_MUTE) != 0;
		r["end"] = (flags & CUI_VOICE_SESSION_END) != 0;
		r["muted"] = muted ? *muted : false;
		r["state"] = state;
		return r;
	});

	out.emplace_back("voice_wave", mcat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "voice_wave");
		Dictionary d = darg(a, 2);
		cui_voice_wave_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, clip);
		EXT_ENUM(d, &o, owner, voice_owner_enum);
		EXT_C(d, &o, color);
		EXT_F(d, &o, pitch);
		EXT_F(d, &o, step);
		EXT_Z(d, &o, width);

		int lc = 0;
		const float *levels = arr_f32(im, arg(a, 1, Array()), &lc);
		int oc = 0;
		const uint8_t *owners = owners_from_variant(im, d.get("owners", Array()), oc);
		if (owners && oc == lc && lc > 0) o.owners = owners;

		String key = state_key(d, id);
		if (has_key(d, "progress") || opt_bool(d, "seekable", false)) {
			float *pp = fstate(im, key + ":progress", opt_float(d, "progress", 0.0f));
			if (has_key(d, "set_progress")) *pp = opt_float(d, "set_progress", *pp);
			o.progress = pp;
		}

		bool changed = cui_voice_wave_ex(im->ui, cstr(im, a, 0, "voice_wave"), levels, lc, &o);
		Dictionary r;
		r["changed"] = changed;
		r["progress"] = o.progress ? *o.progress : -1.0;
		r["seekable"] = o.progress != nullptr;
		return r;
	});
}

} // namespace

CUI_EXT_REGISTER(build_ai_chat_media)

} // namespace cui_ext
} // namespace godot
