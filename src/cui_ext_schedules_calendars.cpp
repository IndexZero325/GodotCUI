#include "cui_ext.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>

namespace godot {
namespace cui_ext {

namespace {

cui_date read_date(const Variant &v, cui_date def) {
	if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		int y = opt_int(d, "year", 0);
		if (y <= 0) return cui_date{ 0, 0, 0 };
		int m = opt_int(d, "month", 1);
		int day = opt_int(d, "day", 1);
		if (m < 1) m = 1;
		if (m > 12) m = 12;
		if (day < 1) day = 1;
		if (day > 31) day = 31;
		return cui_date{ y, m, day };
	}
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		if (a.size() >= 3) {
			int y = (int)(int64_t)a[0];
			int m = (int)(int64_t)a[1];
			int day = (int)(int64_t)a[2];
			if (y > 0 && m >= 1 && m <= 12 && day >= 1 && day <= 31) return cui_date{ y, m, day };
			return cui_date{ 0, 0, 0 };
		}
	}
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) {
		return cui_date_from_days((int)(int64_t)v);
	}
	return def;
}

cui_date read_date_arg(const Array &a, int i, cui_date def) {
	return read_date(arg(a, i, Variant()), def);
}

Dictionary range_dict(cui_date_range r) {
	Dictionary d;
	d["start"] = make_date_dict(r.start);
	d["end"] = make_date_dict(r.end);
	return d;
}

cui_date_range read_range_arg(const Array &a, int i) {
	Dictionary d = darg(a, i);
	cui_date_range r{ cui_date{ 0, 0, 0 }, cui_date{ 0, 0, 0 } };
	if (has_key(d, "start")) r.start = read_date(get_val(d, "start"), cui_date{ 0, 0, 0 });
	if (has_key(d, "end")) r.end = read_date(get_val(d, "end"), cui_date{ 0, 0, 0 });
	return r;
}

cui_tone tone_val(const Dictionary &d, const char *key, cui_tone def) {
	if (!has_key(d, key)) return def;
	return (cui_tone)parse_tone(get_val(d, key), (int)def);
}

cui_gantt_state gantt_state_val(const Dictionary &d, cui_gantt_state def) {
	if (!has_key(d, "state")) return def;
	int v = named_enum(get_val(d, "state"), (int)def, {
		{ "auto", CUI_GANTT_AUTO }, { "done", CUI_GANTT_DONE },
		{ "active", CUI_GANTT_ACTIVE }, { "planned", CUI_GANTT_PLANNED },
	});
	return (cui_gantt_state)v;
}

cui_texture texture_from(CuiView::Impl *im, const Variant &v, const Dictionary &opts, int *out_w, int *out_h) {
	if (out_w) *out_w = 0;
	if (out_h) *out_h = 0;
	if (!im || v.get_type() == Variant::NIL) return 0;
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) {
		return (cui_texture)(uint64_t)(int64_t)v;
	}
	CuiView::Impl::ImageEntry *entry = nullptr;
	if (im->ensure_image_entry(v, opts, entry) && entry) {
		if (out_w) *out_w = entry->w;
		if (out_h) *out_h = entry->h;
		return entry->tex;
	}
	return 0;
}

struct KvHolder {
	std::vector<cui_kv_pair> pairs;
	int count = 0;

	static void fill(cui_kv_pair &p, const Variant &v) {
		std::memset(&p, 0, sizeof p);
		p.enabled = true;
		if (v.get_type() != Variant::DICTIONARY) return;
		Dictionary d = v;
		std::string ks = to_std(String(d.get("key", "")));
		std::string vs = to_std(String(d.get("value", "")));
		std::snprintf(p.key, sizeof p.key, "%s", ks.c_str());
		std::snprintf(p.value, sizeof p.value, "%s", vs.c_str());
		p.enabled = opt_bool(d, "enabled", true);
		p.secret = opt_bool(d, "secret", false);
	}

	void load(const Array &arr) {
		size_t cap = pairs.size();
		count = (int)arr.size();
		if ((size_t)count > cap) count = (int)cap;
		for (int i = 0; i < (int)cap; i++) {
			if (i < count) fill(pairs[i], arr[i]);
			else std::memset(&pairs[i], 0, sizeof(cui_kv_pair));
		}
	}
};

struct WeekPos {
	int day;
	float start;
	float end;
};
struct WeekHolder {
	std::vector<WeekPos> items;
};

struct GanttPos {
	int start;
	int end;
	float progress;
};
struct GanttHolder {
	std::vector<GanttPos> items;
};

struct MonthEvData {
	std::string title;
	cui_date start;
	cui_date end;
	float time = 0.0f;
	bool all_day = false;
	cui_tone tone = CUI_TONE_NEUTRAL;
};
struct MonthHolder {
	cui_date month{ 0, 0, 0 };
	cui_date selected{ 0, 0, 0 };
	std::vector<MonthEvData> events;

	static std::vector<MonthEvData> parse_events(const Array &arr) {
		std::vector<MonthEvData> out;
		for (int i = 0; i < arr.size(); i++) {
			Variant ev = arr[i];
			MonthEvData m;
			m.title = "Event";
			m.start = cui_date_today();
			m.end = cui_date{ 0, 0, 0 };
			if (ev.get_type() == Variant::DICTIONARY) {
				Dictionary ed = ev;
				m.title = to_std(String(ed.get("title", "Event")));
				if (has_key(ed, "start")) m.start = read_date(get_val(ed, "start"), m.start);
				if (has_key(ed, "end")) m.end = read_date(get_val(ed, "end"), m.end);
				m.time = opt_float(ed, "time", 0.0f);
				m.all_day = opt_bool(ed, "all_day", false);
				m.tone = tone_val(ed, "tone", CUI_TONE_NEUTRAL);
			} else {
				m.title = to_std(String(ev));
			}
			out.push_back(m);
		}
		return out;
	}
};

void build_schedules_calendars(RegList &out) {
	const std::string cat = "日程与日期";

	out.emplace_back("date_today", cat, [](CuiView::Impl *, CuiView *, const Array &) -> Variant {
		return make_date_dict(cui_date_today());
	});

	out.emplace_back("date_to_days", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		cui_date d = read_date(arg(a, 0, Variant()), cui_date{ 0, 0, 0 });
		if (d.year <= 0) return 0;
		return cui_date_to_days(d);
	});

	out.emplace_back("date_from_days", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		return make_date_dict(cui_date_from_days(iarg(a, 0, 0)));
	});

	out.emplace_back("path_has_extension", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		std::string path = stdarg(a, 0, "");
		std::string accept = stdarg(a, 1, "");
		return cui_path_has_extension(path.c_str(), accept.c_str());
	});

	out.emplace_back("http_method_name", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		const char *s = cui_http_method_name(iarg(a, 0, 0));
		return String::utf8(s ? s : "");
	});

	out.emplace_back("http_reason", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		const char *s = cui_http_reason(iarg(a, 0, 0));
		return String::utf8(s ? s : "");
	});

	out.emplace_back("timeline_item", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_timeline_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, time);
		EXT_SN(im, d, &o, description);
		EXT_ICON(im, d, &o, icon);
		o.tone = tone_val(d, "tone", CUI_TONE_NEUTRAL);
		EXT_B(d, &o, last);
		cui_timeline_item_ex(im->ui, cstr(im, a, 0, ""), &o);
		return true;
	});

	out.emplace_back("range_calendar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "range_cal");
		Dictionary d = darg(a, 3);
		cui_date_range init = read_range_arg(a, 1);
		auto *rp = ext_make<cui_date_range>(im, to_std(id) + ":range_cal", [&]() {
			return std::make_shared<cui_date_range>(init);
		});
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false)) *rp = init;
		int months = 2;
		Variant mv = arg(a, 2, 2);
		if (mv.get_type() == Variant::INT || mv.get_type() == Variant::FLOAT) months = (int)(int64_t)mv;
		if (months < 1) months = 1;
		if (months > 2) months = 2;
		bool changed = cui_range_calendar(im->ui, cstr(im, a, 0, "range_cal"), rp, months);
		Dictionary r;
		r["changed"] = changed;
		r["range"] = range_dict(*rp);
		r["start"] = make_date_dict(rp->start);
		r["end"] = make_date_dict(rp->end);
		return r;
	});

	out.emplace_back("date_range_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "date_range");
		Dictionary d = darg(a, 2);
		cui_date_range init = read_range_arg(a, 1);
		auto *rp = ext_make<cui_date_range>(im, to_std(id) + ":range_picker", [&]() {
			return std::make_shared<cui_date_range>(init);
		});
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false)) *rp = init;
		cui_date_range_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, placeholder);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, no_presets);
		bool changed = cui_date_range_picker_ex(im->ui, cstr(im, a, 0, "date_range"), rp, &o);
		Dictionary r;
		r["changed"] = changed;
		r["range"] = range_dict(*rp);
		r["start"] = make_date_dict(rp->start);
		r["end"] = make_date_dict(rp->end);
		return r;
	});

	out.emplace_back("month_calendar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "month_cal");
		Dictionary d = darg(a, 3);
		Array ea = aarg(a, 2);
		cui_date today = cui_date_today();
		cui_date m_init = read_date(arg(a, 1, Variant()), today);
		if (m_init.year <= 0) m_init = today;
		m_init.day = 1;
		auto *mh = ext_make<MonthHolder>(im, to_std(id) + ":month_cal", [&]() {
			auto p = std::make_shared<MonthHolder>();
			p->month = m_init;
			p->selected = read_date(get_val(d, "selected"), cui_date{ 0, 0, 0 });
			p->events = MonthHolder::parse_events(ea);
			return p;
		});
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false)) {
			mh->month = m_init;
			mh->selected = read_date(get_val(d, "selected"), cui_date{ 0, 0, 0 });
			mh->events = MonthHolder::parse_events(ea);
		} else if ((int)mh->events.size() != ea.size()) {
			mh->events = MonthHolder::parse_events(ea);
		}
		if (mh->month.year <= 0) mh->month = m_init;

		cui_month_opts o;
		std::memset(&o, 0, sizeof o);
		o.selected = &mh->selected;
		EXT_I(d, &o, first_weekday);
		EXT_F(d, &o, cell_height);
		EXT_B(d, &o, hour12);
		o.movable = opt_bool(d, "movable", true);
		if (has_key(d, "today")) o.today = read_date(get_val(d, "today"), cui_date{ 0, 0, 0 });

		const char *mn[12];
		const char *dn[7];
		if (has_key(d, "month_names")) {
			Array names = get_val(d, "month_names");
			if (names.size() >= 12) {
				for (int k = 0; k < 12; k++) mn[k] = im->strings.intern(to_std(String(names[k])));
				o.month_names = mn;
			}
		}
		if (has_key(d, "day_names")) {
			Array names = get_val(d, "day_names");
			if (names.size() >= 7) {
				for (int k = 0; k < 7; k++) dn[k] = im->strings.intern(to_std(String(names[k])));
				o.day_names = dn;
			}
		}

		int count = (int)mh->events.size();
		cui_month_event *evs = count > 0 ? arena_vec<cui_month_event>(im, (size_t)count) : nullptr;
		for (int i = 0; i < count; i++) {
			const MonthEvData &m = mh->events[i];
			cui_month_event e;
			std::memset(&e, 0, sizeof e);
			e.title = im->strings.intern(m.title);
			e.start = m.start;
			e.end = m.end;
			e.time = m.time;
			e.all_day = m.all_day;
			e.tone = m.tone;
			evs[i] = e;
		}
		cui_month_result mr = cui_month_calendar_ex(im->ui, cstr(im, a, 0, "month_cal"), &mh->month, evs, count, &o);
		if (mr.moved >= 0 && mr.moved_days != 0 && mr.moved < count && !opt_bool(d, "manual_move", false)) {
			MonthEvData &m = mh->events[mr.moved];
			if (m.start.year > 0) m.start = cui_date_from_days(cui_date_to_days(m.start) + mr.moved_days);
			if (m.end.year > 0) m.end = cui_date_from_days(cui_date_to_days(m.end) + mr.moved_days);
		}
		Dictionary r;
		r["event"] = mr.event;
		r["day_clicked"] = mr.day_clicked;
		r["day_activated"] = mr.day_activated;
		r["month_changed"] = mr.month_changed;
		r["moved"] = mr.moved;
		r["moved_days"] = mr.moved_days;
		r["month"] = make_date_dict(mh->month);
		r["selected"] = make_date_dict(mh->selected);
		r["changed"] = mr.day_clicked || mr.day_activated || mr.month_changed || mr.moved >= 0;
		return r;
	});

	out.emplace_back("week_calendar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "week_cal");
		Dictionary d = darg(a, 3);
		Array ea = aarg(a, 2);
		int n = ea.size();
		auto *wh = ext_make<WeekHolder>(im, to_std(id) + ":week_cal", [&]() {
			auto p = std::make_shared<WeekHolder>();
			p->items.resize((size_t)n);
			for (int i = 0; i < n; i++) {
				Dictionary ed = ea[i];
				p->items[i] = { opt_int(ed, "day", 0), opt_float(ed, "start", 9.0f), opt_float(ed, "end", 10.0f) };
			}
			return p;
		});
		auto sync_from = [&]() {
			wh->items.resize((size_t)n);
			for (int i = 0; i < n; i++) {
				Dictionary ed = ea[i];
				wh->items[i] = { opt_int(ed, "day", 0), opt_float(ed, "start", 9.0f), opt_float(ed, "end", 10.0f) };
			}
		};
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false) || (int)wh->items.size() != n) sync_from();

		cui_date ws = read_date(arg(a, 1, Variant()), cui_date_today());
		if (ws.year <= 0) ws = cui_date_today();

		cui_week_opts o;
		std::memset(&o, 0, sizeof o);
		o.start_hour = 7.0f;
		o.end_hour = 21.0f;
		o.hour_height = 52.0f;
		EXT_F(d, &o, start_hour);
		EXT_F(d, &o, end_hour);
		EXT_F(d, &o, hour_height);
		EXT_Z(d, &o, height);
		EXT_B(d, &o, read_only);
		EXT_B(d, &o, plain);

		cui_cal_event *evs = n > 0 ? arena_vec<cui_cal_event>(im, (size_t)n) : nullptr;
		std::vector<WeekPos> before = wh->items;
		Array titles;
		for (int i = 0; i < n; i++) {
			Dictionary ed = ea[i];
			WeekPos pos = wh->items[i];
			cui_cal_event e;
			std::memset(&e, 0, sizeof e);
			e.title = im->strings.intern(to_std(String(ed.get("title", "Event"))));
			e.detail = cstr_opt_null(im, ed, "detail");
			e.day = pos.day;
			e.start = pos.start;
			e.end = pos.end;
			e.tone = tone_val(ed, "tone", CUI_TONE_NEUTRAL);
			evs[i] = e;
			titles.push_back(String(ed.get("title", "Event")));
		}
		int activated = cui_week_calendar_ex(im->ui, cstr(im, a, 0, "week_cal"), ws, evs, n, &o);
		bool moved = false;
		Array out_events;
		for (int i = 0; i < n; i++) {
			wh->items[i] = { evs[i].day, evs[i].start, evs[i].end };
			if (before[i].day != evs[i].day || std::fabs(before[i].start - evs[i].start) > 0.001f || std::fabs(before[i].end - evs[i].end) > 0.001f) moved = true;
			Dictionary od;
			od["title"] = titles[i];
			od["day"] = evs[i].day;
			od["start"] = evs[i].start;
			od["end"] = evs[i].end;
			od["tone"] = (int)evs[i].tone;
			out_events.push_back(od);
		}
		Dictionary r;
		r["activated"] = activated;
		r["index"] = activated;
		r["moved"] = moved;
		r["changed"] = moved || activated >= 0;
		r["events"] = out_events;
		return r;
	});

	out.emplace_back("gantt", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "gantt");
		Array ta = aarg(a, 1);
		int n = ta.size();
		Dictionary d = darg(a, 4);
		int days = iarg(a, 3, 28);
		if (arg(a, 3, Variant()).get_type() == Variant::DICTIONARY) {
			d = darg(a, 3);
			days = opt_int(d, "days", 28);
		}
		if (days < 1) days = 1;
		if (days > 3660) days = 3660;
		cui_date origin = read_date(arg(a, 2, Variant()), cui_date_today());
		if (origin.year <= 0) origin = cui_date_today();

		auto *gh = ext_make<GanttHolder>(im, to_std(id) + ":gantt", [&]() {
			auto p = std::make_shared<GanttHolder>();
			p->items.resize((size_t)n);
			for (int i = 0; i < n; i++) {
				Dictionary td = ta[i];
				p->items[i] = { opt_int(td, "start", 0), opt_int(td, "end", 1), opt_float(td, "progress", 0.0f) };
			}
			return p;
		});
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false) || (int)gh->items.size() != n) {
			gh->items.resize((size_t)n);
			for (int i = 0; i < n; i++) {
				Dictionary td = ta[i];
				gh->items[i] = { opt_int(td, "start", 0), opt_int(td, "end", 1), opt_float(td, "progress", 0.0f) };
			}
		}

		cui_gantt_opts o;
		std::memset(&o, 0, sizeof o);
		o.day_width = 30.0f;
		o.row_height = 40.0f;
		EXT_F(d, &o, day_width);
		EXT_F(d, &o, row_height);
		EXT_Z(d, &o, height);
		EXT_I(d, &o, today);
		EXT_B(d, &o, read_only);
		EXT_B(d, &o, plain);

		cui_gantt_task *tasks = n > 0 ? arena_vec<cui_gantt_task>(im, (size_t)n) : nullptr;
		std::vector<GanttPos> before = gh->items;
		for (int i = 0; i < n; i++) {
			Dictionary td = ta[i];
			cui_gantt_task t;
			std::memset(&t, 0, sizeof t);
			t.name = im->strings.intern(to_std(String(td.get("name", "Task"))));
			t.owner = cstr_opt_null(im, td, "owner");
			t.start = gh->items[i].start;
			t.end = gh->items[i].end;
			t.progress = gh->items[i].progress;
			t.tone = tone_val(td, "tone", CUI_TONE_NEUTRAL);
			t.depends_on = opt_int(td, "depends_on", -1);
			t.milestone = opt_bool(td, "milestone", false);
			t.state = gantt_state_val(td, CUI_GANTT_AUTO);
			tasks[i] = t;
		}
		int activated = cui_gantt_ex(im->ui, cstr(im, a, 0, "gantt"), tasks, n, origin, days, &o);
		int base = cui_date_to_days(origin);
		bool moved = false;
		Array out_tasks;
		for (int i = 0; i < n; i++) {
			gh->items[i] = { tasks[i].start, tasks[i].end, tasks[i].progress };
			if (before[i].start != tasks[i].start || before[i].end != tasks[i].end) moved = true;
			Dictionary od;
			od["name"] = String(tasks[i].name);
			od["start"] = tasks[i].start;
			od["end"] = tasks[i].end;
			od["start_date"] = make_date_dict(cui_date_from_days(base + tasks[i].start));
			od["end_date"] = make_date_dict(cui_date_from_days(base + tasks[i].end));
			od["progress"] = tasks[i].progress;
			od["milestone"] = tasks[i].milestone;
			out_tasks.push_back(od);
		}
		Dictionary r;
		r["activated"] = activated;
		r["index"] = activated;
		r["moved"] = moved;
		r["changed"] = moved || activated >= 0;
		r["origin"] = make_date_dict(origin);
		r["days"] = days;
		r["tasks"] = out_tasks;
		return r;
	});

	out.emplace_back("cropper", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "cropper");
		Dictionary d = darg(a, 3);
		Dictionary topts = d;
		int ew = 0, eh = 0;
		cui_texture tex = texture_from(im, arg(a, 1, Variant()), topts, &ew, &eh);
		int iw = opt_int(d, "image_w", ew > 0 ? ew : 640);
		int ih = opt_int(d, "image_h", eh > 0 ? eh : 480);
		cui_rect init = arect(arg(a, 2, Dictionary()), cui_rect{ 0, 0, 0, 0 });
		auto *rp = ext_make<cui_rect>(im, to_std(id) + ":crop_rect", [&]() {
			return std::make_shared<cui_rect>(init);
		});
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false)) *rp = init;
		cui_cropper_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		EXT_F(d, &o, aspect);
		EXT_B(d, &o, round);
		EXT_F(d, &o, min_size);
		bool changed = cui_cropper_ex(im->ui, cstr(im, a, 0, "cropper"), tex, iw, ih, rp, &o);
		Dictionary r;
		r["changed"] = changed;
		r["crop"] = rect_dict(*rp);
		r["image_w"] = iw;
		r["image_h"] = ih;
		return r;
	});

	out.emplace_back("image_compare", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "image_compare");
		Dictionary d = darg(a, 4);
		float init_pos = farg(a, 3, 0.5f);
		if (arg(a, 3, Variant()).get_type() == Variant::DICTIONARY) {
			d = darg(a, 3);
			init_pos = opt_float(d, "pos", 0.5f);
		}
		cui_texture before = texture_from(im, arg(a, 1, Variant()), d, nullptr, nullptr);
		cui_texture after = texture_from(im, arg(a, 2, Variant()), d, nullptr, nullptr);
		float *pos = fstate(im, String(id + ":compare_pos"), init_pos);
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false)) *pos = init_pos;
		cui_compare_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, before_label);
		EXT_SN(im, d, &o, after_label);
		EXT_F(d, &o, aspect);
		bool changed = cui_image_compare_ex(im->ui, cstr(im, a, 0, "image_compare"), before, after, pos, &o);
		Dictionary r = res_changed("value", *pos, changed);
		r["pos"] = *pos;
		return r;
	});

	out.emplace_back("kv_editor", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "kv_editor");
		Array arr = aarg(a, 1);
		Dictionary d = darg(a, 3);
		int cap = iarg(a, 2, (int)arr.size() + 8);
		if (arg(a, 2, Variant()).get_type() == Variant::DICTIONARY) {
			d = darg(a, 2);
			cap = opt_int(d, "capacity", (int)arr.size() + 8);
		}
		if (cap < 1) cap = 1;
		if (cap > 1024) cap = 1024;
		auto *kh = ext_make<KvHolder>(im, to_std(id) + ":kv_pairs", [&]() {
			auto p = std::make_shared<KvHolder>();
			p->pairs.resize((size_t)cap);
			p->load(arr);
			return p;
		});
		if ((int)kh->pairs.size() != cap) kh->pairs.resize((size_t)cap);
		if (opt_bool(d, "reset", false) || opt_bool(d, "sync", false)) kh->load(arr);
		if (kh->count > cap) kh->count = cap;

		cui_kv_editor_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, key_placeholder);
		EXT_SN(im, d, &o, value_placeholder);
		EXT_B(d, &o, no_toggles);
		EXT_B(d, &o, no_secrets);
		EXT_B(d, &o, read_only);
		EXT_Z(d, &o, width);

		int count = kh->count;
		bool changed = cui_kv_editor_ex(im->ui, cstr(im, a, 0, "kv_editor"), kh->pairs.data(), &count, cap, &o);
		kh->count = count;
		Array pairs;
		for (int i = 0; i < count; i++) {
			const cui_kv_pair &p = kh->pairs[i];
			Dictionary pd;
			pd["key"] = String::utf8(p.key);
			pd["value"] = String::utf8(p.value);
			pd["enabled"] = p.enabled;
			pd["secret"] = p.secret;
			pairs.push_back(pd);
		}
		Dictionary r;
		r["changed"] = changed;
		r["count"] = count;
		r["capacity"] = cap;
		r["pairs"] = pairs;
		return r;
	});
}

} // namespace

CUI_EXT_REGISTER(build_schedules_calendars)

} // namespace cui_ext
} // namespace godot
