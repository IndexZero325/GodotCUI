#include "cui_ext.h"

#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_int64_array.hpp>

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

size_t editor_cap(const Dictionary &d, size_t def_cap) {
	int cap = ::godot::cui_detail::opt_int(d, "cap", (int)def_cap);
	if (cap < 2) cap = 2;
	if (cap > 1024 * 1024) cap = 1024 * 1024;
	return (size_t)cap;
}

uint64_t u64_val(const Variant &v, uint64_t def = 0) {
	if (v.get_type() == Variant::INT) return (uint64_t)(int64_t)v;
	if (v.get_type() == Variant::FLOAT) return (uint64_t)(double)v;
	if (v.get_type() == Variant::BOOL) return (bool)v ? 1 : 0;
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		std::string s = to_std(String(v));
		if (!s.empty()) return (uint64_t)std::strtoull(s.c_str(), nullptr, 0);
	}
	return def;
}

Dictionary selection_dict(cui_hex_selection s) {
	Dictionary d;
	d["start"] = (int64_t)s.start;
	d["length"] = (int64_t)s.length;
	d["cursor"] = (int64_t)s.cursor;
	return d;
}

struct HexState {
	cui_hex_selection sel;
	bool sel_init;
	std::vector<uint8_t> edit_bytes;
	bool edit_init;

	HexState() : sel{ 0, 0, 0 }, sel_init(false), edit_init(false) {}
};

int hex_digit(char c) {
	if (c >= '0' && c <= '9') return c - '0';
	if (c >= 'a' && c <= 'f') return c - 'a' + 10;
	if (c >= 'A' && c <= 'F') return c - 'A' + 10;
	return -1;
}

std::vector<uint8_t> bytes_from_variant(const Variant &v) {
	std::vector<uint8_t> out;
	if (v.get_type() == Variant::PACKED_BYTE_ARRAY) {
		PackedByteArray a = v;
		out.reserve((size_t)a.size());
		for (int64_t i = 0; i < a.size(); i++) out.push_back(a[i]);
	} else if (v.get_type() == Variant::PACKED_INT32_ARRAY) {
		PackedInt32Array a = v;
		out.reserve((size_t)a.size());
		for (int i = 0; i < a.size(); i++) out.push_back((uint8_t)(a[i] & 0xFF));
	} else if (v.get_type() == Variant::PACKED_INT64_ARRAY) {
		PackedInt64Array a = v;
		out.reserve((size_t)a.size());
		for (int i = 0; i < a.size(); i++) out.push_back((uint8_t)(a[i] & 0xFF));
	} else if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		out.reserve((size_t)a.size());
		for (int i = 0; i < a.size(); i++) out.push_back((uint8_t)((int64_t)a[i] & 0xFF));
	} else if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		std::string s = to_std(String(v));
		size_t i = 0;
		while (i < s.size()) {
			if (s[i] == '0' && i + 1 < s.size() && (s[i + 1] == 'x' || s[i + 1] == 'X')) {
				i += 2;
				continue;
			}
			if (hex_digit(s[i]) < 0) {
				i++;
				continue;
			}
			std::vector<int> digits;
			while (i < s.size()) {
				if (s[i] == '0' && i + 1 < s.size() && (s[i + 1] == 'x' || s[i + 1] == 'X')) break;
				int d = hex_digit(s[i]);
				if (d < 0) break;
				digits.push_back(d);
				i++;
			}
			size_t k = 0;
			while (k + 1 < digits.size()) {
				out.push_back((uint8_t)((digits[k] << 4) | digits[k + 1]));
				k += 2;
			}
			if (k < digits.size()) out.push_back((uint8_t)digits[k]);
		}
	}
	return out;
}

const char *diff_row_kind_name(cui_diff_row_kind k) {
	switch ((int)k) {
		case CUI_DIFF_ROW_SAME: return "same";
		case CUI_DIFF_ROW_REMOVED: return "removed";
		case CUI_DIFF_ROW_ADDED: return "added";
		case CUI_DIFF_ROW_CHANGED: return "changed";
		case CUI_DIFF_ROW_FOLD: return "fold";
	}
	return "same";
}

void build_text_editors(RegList &out) {
	const std::string cat = "文本与代码编辑";

	out.emplace_back("code_block", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_code_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, lang);
		EXT_SN(im, d, &o, title);
		EXT_B(d, &o, line_numbers);
		EXT_I(d, &o, highlight_from);
		EXT_I(d, &o, highlight_to);
		EXT_F(d, &o, max_height);
		EXT_F(d, &o, size);
		EXT_B(d, &o, no_header);
		cui_code_block_ex(im->ui, cstr(im, a, 0, "code_block"), cstr(im, a, 1, ""), &o);
		return true;
	});

	out.emplace_back("code_editor", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "code_editor");
		Dictionary d = darg(a, 1);
		size_t cap = editor_cap(d, 16384);
		String init;
		if (has_key(d, "text")) init = String(get_val(d, "text"));
		else if (has_key(d, "initial_text")) init = String(get_val(d, "initial_text"));
		size_t actual = 0;
		char *buf = tstate(im, id, cap, init, &actual);

		cui_code_editor_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, lang);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, size);
		EXT_I(d, &o, tab_size);
		EXT_B(d, &o, use_tabs);
		EXT_B(d, &o, read_only);
		EXT_B(d, &o, no_line_numbers);
		EXT_B(d, &o, autofocus);
		EXT_SN(im, d, &o, placeholder);

		Variant mv = get_val(d, "marks");
		if (mv.get_type() == Variant::ARRAY) {
			Array ma = mv;
			int mn = ma.size();
			if (mn > 0) {
				cui_text_mark *mk = arena_vec<cui_text_mark>(im, (size_t)mn);
				int used = 0;
				for (int i = 0; i < mn; i++) {
					Variant item = ma[i];
					int st = 0, en = 0, col = 0;
					if (item.get_type() == Variant::DICTIONARY) {
						Dictionary md = item;
						st = opt_int(md, "start", 0);
						en = opt_int(md, "end", st);
						col = opt_int(md, "color", 0);
					} else if (item.get_type() == Variant::ARRAY) {
						Array ar = item;
						if (ar.size() >= 2) {
							st = (int)(int64_t)ar[0];
							en = (int)(int64_t)ar[1];
						}
						if (ar.size() >= 3) col = (int)(int64_t)ar[2];
					} else {
						continue;
					}
					if (en < st) std::swap(st, en);
					mk[used].start = st;
					mk[used].end = en;
					mk[used].color = col;
					used++;
				}
				if (used > 0) {
					o.marks = mk;
					o.mark_count = used;
				}
			}
		}

		cui_code_editor_result r = cui_code_editor_ex(im->ui, cstr(im, a, 0, "code_editor"), buf, actual, &o);
		Dictionary res;
		res["changed"] = r.changed;
		res["refused"] = r.refused;
		res["focused"] = r.focused;
		res["cursor"] = r.cursor;
		res["anchor"] = r.anchor;
		res["line"] = r.line;
		res["column"] = r.column;
		res["line_count"] = r.line_count;
		res["length"] = r.length;
		res["bracket"] = r.bracket;
		res["bracket_match"] = r.bracket_match;
		res["find_matches"] = r.find_matches;
		res["find_index"] = r.find_index;
		res["text"] = tstate_str(im, id);
		res["cap"] = (int64_t)actual;
		return res;
	});

	out.emplace_back("code_editor_find", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		Variant qv = arg(a, 1, Variant());
		const char *q = qv.get_type() == Variant::NIL ? nullptr : cstr(im, a, 1, "");
		cui_code_editor_find(im->ui, cstr(im, a, 0, "code_editor"), q);
		return true;
	});

	out.emplace_back("code_editor_goto", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		cui_code_editor_goto(im->ui, cstr(im, a, 0, "code_editor"), iarg(a, 1, 1), iarg(a, 2, 1));
		return true;
	});

	out.emplace_back("code_editor_select", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		cui_code_editor_select(im->ui, cstr(im, a, 0, "code_editor"), iarg(a, 1, 0), iarg(a, 2, 0));
		return true;
	});

	out.emplace_back("rich_editor", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "rich_editor");
		Dictionary d = darg(a, 1);
		size_t cap = editor_cap(d, 16384);
		String init;
		if (has_key(d, "html")) init = String(get_val(d, "html"));
		else if (has_key(d, "text")) init = String(get_val(d, "text"));
		size_t actual = 0;
		char *html = tstate(im, id, cap, init, &actual);

		cui_rich_editor_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, size);
		EXT_B(d, &o, read_only);
		EXT_B(d, &o, no_toolbar);
		EXT_B(d, &o, show_source);
		EXT_B(d, &o, no_source_toggle);
		EXT_B(d, &o, autofocus);
		EXT_SN(im, d, &o, placeholder);
		EXT_I(d, &o, font_regular);
		EXT_I(d, &o, font_bold);
		EXT_I(d, &o, font_italic);
		EXT_I(d, &o, font_bold_italic);
		EXT_I(d, &o, font_mono);

		cui_rich_editor_result r = cui_rich_editor_ex(im->ui, cstr(im, a, 0, "rich_editor"), html, actual, &o);
		Dictionary res;
		res["changed"] = r.changed;
		res["refused"] = r.refused;
		res["focused"] = r.focused;
		res["source_mode"] = r.source_mode;
		res["has_unsupported"] = r.has_unsupported;
		res["block_count"] = r.block_count;
		res["word_count"] = r.word_count;
		res["char_count"] = r.char_count;
		res["html_length"] = r.html_length;
		res["clicked_link"] = r.clicked_link ? Variant(String::utf8(r.clicked_link)) : Variant();
		res["html"] = tstate_str(im, id);
		res["text"] = tstate_str(im, id);
		res["cap"] = (int64_t)actual;
		return res;
	});

	out.emplace_back("markdown", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string text_s = stdarg(a, 1, "");
		const char *txt = im->strings.intern(text_s);
		Dictionary d = darg(a, 2);
		cui_markdown_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, fit_content);
		EXT_F(d, &o, size);
		EXT_C(d, &o, color);
		EXT_B(d, &o, streaming);
		EXT_B(d, &o, compact);
		int len = opt_int(d, "length", 0);
		if (len > 0) o.length = std::min(len, (int)text_s.size());

		cui_markdown_result r = cui_markdown_ex(im->ui, cstr(im, a, 0, "markdown"), txt, &o);
		Dictionary res;
		res["link"] = r.link ? Variant(String::utf8(r.link)) : Variant();
		res["hovered_link"] = r.hovered_link ? Variant(String::utf8(r.hovered_link)) : Variant();
		res["task_offset"] = r.task_offset;
		res["task_line"] = r.task_line;
		res["task_checked"] = r.task_checked;
		res["task_toggled"] = r.task_offset >= 0;
		res["height"] = r.height;
		return res;
	});

	out.emplace_back("markdown_apply_task", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		(void)im;
		std::string text_s = stdarg(a, 0, "");
		cui_markdown_result mr;
		std::memset(&mr, 0, sizeof mr);
		mr.task_offset = -1;
		Variant v1 = arg(a, 1, Variant());
		if (v1.get_type() == Variant::DICTIONARY) {
			Dictionary rd = v1;
			mr.task_offset = opt_int(rd, "task_offset", -1);
			mr.task_checked = opt_bool(rd, "task_checked", false);
		} else {
			mr.task_offset = iarg(a, 1, -1);
			mr.task_checked = barg(a, 2, false);
		}
		std::vector<char> buf(text_s.begin(), text_s.end());
		buf.push_back('\0');
		bool applied = cui_markdown_apply_task(buf.data(), &mr);
		Dictionary res;
		res["applied"] = applied;
		res["changed"] = applied;
		res["text"] = String::utf8(buf.data(), (int)text_s.size());
		return res;
	});

	out.emplace_back("diff_view", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "diff");
		Dictionary d = darg(a, 3);
		cui_diff_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, mode, [](const Variant &v, int def) -> int {
			return named_enum(v, def, { { "split", CUI_DIFF_SPLIT }, { "inline", CUI_DIFF_INLINE } });
		});
		EXT_SN(im, d, &o, language);
		EXT_SN(im, d, &o, old_title);
		EXT_SN(im, d, &o, new_title);
		EXT_I(d, &o, context);
		EXT_B(d, &o, no_fold);
		EXT_B(d, &o, ignore_eol);
		EXT_F(d, &o, split_min_width);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, size);

		int *cur = istate(im, id + ":current", opt_int(d, "current", -1));
		if (has_key(d, "goto_change")) *cur = opt_int(d, "goto_change", *cur);
		o.current = cur;

		cui_diff_result r = cui_diff_view_ex(im->ui, cstr(im, a, 0, "diff"), cstr(im, a, 1, ""), cstr(im, a, 2, ""), &o);
		Dictionary res;
		res["added"] = r.added;
		res["removed"] = r.removed;
		res["changes"] = r.changes;
		res["current"] = r.current;
		res["current_changed"] = r.current_changed;
		res["mode"] = (int)r.mode;
		res["mode_name"] = r.mode == CUI_DIFF_INLINE ? "inline" : "split";
		res["folds"] = r.folds;
		res["hidden"] = r.hidden;
		res["recomputed"] = r.recomputed;
		res["approximate"] = r.approximate;
		return res;
	});

	out.emplace_back("diff_view_rows", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary res;
		Array arr;
		if (!ready_ui(im)) {
			res["total"] = 0;
			res["count"] = 0;
			res["rows"] = arr;
			return res;
		}
		int first = iarg(a, 1, 0);
		int cap = iarg(a, 2, 64);
		if (cap < 0) cap = 0;
		if (cap > 65536) cap = 65536;
		std::vector<cui_diff_row> rows((size_t)std::max(cap, 1));
		std::memset(rows.data(), 0, rows.size() * sizeof(cui_diff_row));
		int total = cui_diff_view_rows(im->ui, cstr(im, a, 0, "diff"), cap > 0 ? rows.data() : nullptr, first, cap);
		int copied = 0;
		if (first >= 0 && first < total && cap > 0) copied = (int)std::min<int64_t>((int64_t)cap, (int64_t)total - (int64_t)first);
		for (int i = 0; i < copied; i++) {
			Dictionary rd;
			rd["kind"] = (int)rows[i].kind;
			rd["kind_name"] = String::utf8(diff_row_kind_name(rows[i].kind));
			rd["old_line"] = rows[i].old_line;
			rd["new_line"] = rows[i].new_line;
			rd["change"] = rows[i].change;
			rd["hidden"] = rows[i].hidden;
			arr.push_back(rd);
		}
		res["total"] = total;
		res["count"] = copied;
		res["rows"] = arr;
		return res;
	});

	out.emplace_back("diff_compute", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		std::string old_s = stdarg(a, 0, "");
		std::string new_s = stdarg(a, 1, "");
		unsigned flags = 0;
		int cap = 256;
		size_t old_len = old_s.size();
		size_t new_len = new_s.size();
		Variant f3 = arg(a, 2, 0);
		if (f3.get_type() == Variant::DICTIONARY) {
			Dictionary d = f3;
			flags = (unsigned)opt_int(d, "flags", 0);
			if (opt_bool(d, "ignore_eol", false)) flags |= CUI_DIFF_IGNORE_EOL;
			cap = opt_int(d, "cap", 256);
			int ol = opt_int(d, "old_len", -1);
			int nl = opt_int(d, "new_len", -1);
			if (ol >= 0) old_len = std::min(old_s.size(), (size_t)ol);
			if (nl >= 0) new_len = std::min(new_s.size(), (size_t)nl);
		} else {
			flags = (unsigned)iarg(a, 2, 0);
			cap = iarg(a, 3, 256);
		}
		if (cap < 1) cap = 1;
		if (cap > 32768) cap = 32768;
		std::vector<cui_diff_hunk> hunks((size_t)cap);
		std::memset(hunks.data(), 0, hunks.size() * sizeof(cui_diff_hunk));
		cui_diff_stats st;
		std::memset(&st, 0, sizeof st);
		int ret = cui_diff_compute(old_s.c_str(), old_len, new_s.c_str(), new_len, flags, hunks.data(), cap, &st);

		int copied = ret > 0 ? std::min(ret, cap) : 0;
		Array arr;
		for (int i = 0; i < copied; i++) {
			Dictionary hd;
			hd["old_start"] = hunks[i].old_start;
			hd["old_count"] = hunks[i].old_count;
			hd["new_start"] = hunks[i].new_start;
			hd["new_count"] = hunks[i].new_count;
			arr.push_back(hd);
		}
		Dictionary sd;
		sd["added"] = st.added;
		sd["removed"] = st.removed;
		sd["hunks"] = st.hunks;
		sd["old_lines"] = st.old_lines;
		sd["new_lines"] = st.new_lines;
		sd["approximate"] = st.approximate;

		Dictionary res;
		res["count"] = ret;
		res["written"] = copied;
		res["hunks"] = arr;
		res["stats"] = sd;
		res["added"] = st.added;
		res["removed"] = st.removed;
		res["old_lines"] = st.old_lines;
		res["new_lines"] = st.new_lines;
		res["approximate"] = st.approximate;
		return res;
	});

	out.emplace_back("diff_words", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		std::string old_s = stdarg(a, 0, "");
		std::string new_s = stdarg(a, 1, "");
		int cap = 64;
		int old_len = -1, new_len = -1;
		Variant v2 = arg(a, 2, 64);
		if (v2.get_type() == Variant::DICTIONARY) {
			Dictionary d = v2;
			cap = opt_int(d, "cap", 64);
			old_len = opt_int(d, "old_len", -1);
			new_len = opt_int(d, "new_len", -1);
		} else {
			cap = eint(v2, 64);
		}
		if (cap < 0) cap = 0;
		if (cap > 1024) cap = 1024;
		if (old_len >= 0) old_len = std::min((int)old_s.size(), old_len);
		if (new_len >= 0) new_len = std::min((int)new_s.size(), new_len);
		std::vector<cui_diff_range> old_r((size_t)std::max(cap, 1));
		std::vector<cui_diff_range> new_r((size_t)std::max(cap, 1));
		int oc = 0, nc = 0;
		bool ok = cui_diff_words(old_s.c_str(), old_len, new_s.c_str(), new_len, old_r.data(), &oc, new_r.data(), &nc, cap);
		Array oa, na;
		if (ok) {
			for (int i = 0; i < oc && i < cap; i++) {
				Dictionary rd;
				rd["start"] = old_r[i].start;
				rd["length"] = old_r[i].length;
				oa.push_back(rd);
			}
			for (int i = 0; i < nc && i < cap; i++) {
				Dictionary rd;
				rd["start"] = new_r[i].start;
				rd["length"] = new_r[i].length;
				na.push_back(rd);
			}
		}
		Dictionary res;
		res["ok"] = ok;
		res["old_count"] = ok ? oc : 0;
		res["new_count"] = ok ? nc : 0;
		res["old_ranges"] = oa;
		res["new_ranges"] = na;
		return res;
	});

	out.emplace_back("hex_view", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "hex");
		Dictionary d = darg(a, 2);
		std::vector<uint8_t> input = bytes_from_variant(arg(a, 1, Variant()));

		cui_hex_view_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		if (has_key(d, "base")) o.base = u64_val(get_val(d, "base"), 0);
		EXT_I(d, &o, bytes_per_row);
		EXT_B(d, &o, no_ascii);
		EXT_B(d, &o, no_header);
		EXT_F(d, &o, size);

		Variant rgv = get_val(d, "ranges");
		if (rgv.get_type() == Variant::ARRAY) {
			Array ra = rgv;
			int rn = ra.size();
			if (rn > 0) {
				cui_hex_range *ranges = arena_vec<cui_hex_range>(im, (size_t)rn);
				int used = 0;
				for (int i = 0; i < rn; i++) {
					if (ra[i].get_type() != Variant::DICTIONARY) continue;
					Dictionary rd = ra[i];
					ranges[used].offset = (size_t)u64_val(get_val(rd, "offset"), 0);
					ranges[used].length = (size_t)u64_val(get_val(rd, "length"), 0);
					ranges[used].tone = (cui_tone)::godot::cui_detail::parse_tone(get_val(rd, "tone"), CUI_TONE_NEUTRAL);
					ranges[used].label = cstr_opt_null(im, rd, "label");
					used++;
				}
				if (used > 0) {
					o.ranges = ranges;
					o.range_count = used;
				}
			}
		}

		HexState *hs = ext_make<HexState>(im, to_std(id) + ":hex_state", [] { return std::make_shared<HexState>(); });
		Variant ev = get_val(d, "edit");
		bool editable = opt_bool(d, "editable", false) || (ev.get_type() == Variant::BOOL && (bool)ev);

		const uint8_t *data_ptr = nullptr;
		size_t data_size = input.size();
		if (editable) {
			if (!hs->edit_init || opt_bool(d, "reset_bytes", false)) {
				hs->edit_bytes = input;
				hs->edit_init = true;
			}
			data_size = hs->edit_bytes.size();
			o.edit = hs->edit_bytes.empty() ? nullptr : hs->edit_bytes.data();
			data_ptr = o.edit;
		} else {
			o.edit = nullptr;
			uint8_t *ab = arena_vec<uint8_t>(im, input.size());
			if (ab && !input.empty()) {
				std::memcpy(ab, input.data(), input.size());
				data_ptr = ab;
			}
		}

		cui_hex_selection *sel_ptr = &hs->sel;
		if (!hs->sel_init) {
			hs->sel = cui_hex_selection{ 0, 0, 0 };
			Variant sv = get_val(d, "selection");
			if (sv.get_type() == Variant::DICTIONARY) {
				Dictionary sd = sv;
				hs->sel.start = (size_t)u64_val(get_val(sd, "start"), 0);
				hs->sel.length = (size_t)u64_val(get_val(sd, "length"), 0);
				hs->sel.cursor = (size_t)u64_val(get_val(sd, "cursor"), 0);
			}
			hs->sel_init = true;
		}
		if (opt_bool(d, "internal_selection", false)) sel_ptr = nullptr;

		cui_hex_result r = cui_hex_view_ex(im->ui, cstr(im, a, 0, "hex"), data_ptr, data_size, sel_ptr, &o);
		Dictionary res;
		res["selection"] = selection_dict(r.selection);
		res["selection_changed"] = r.selection_changed;
		res["edited"] = r.edited;
		res["edit_offset"] = (int64_t)r.edit_offset;
		res["edit_length"] = (int64_t)r.edit_length;
		res["hovered"] = r.hovered;
		res["copied"] = r.copied;
		res["size"] = (int64_t)data_size;
		if (editable) {
			PackedByteArray pba;
			pba.resize((int64_t)hs->edit_bytes.size());
			if (!hs->edit_bytes.empty()) std::memcpy(pba.ptrw(), hs->edit_bytes.data(), hs->edit_bytes.size());
			res["bytes"] = pba;
		}
		return res;
	});

	out.emplace_back("hex_view_goto", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		size_t off = (size_t)u64_val(arg(a, 1, 0), 0);
		cui_hex_view_goto(im->ui, cstr(im, a, 0, "hex"), off);
		return true;
	});

	out.emplace_back("json_view", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 2);
		cui_json_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_I(d, &o, expand_depth);
		EXT_F(d, &o, max_height);
		EXT_I(d, &o, max_nodes);
		EXT_B(d, &o, plain);
		return cui_json_view_ex(im->ui, cstr(im, a, 0, "json"), cstr(im, a, 1, ""), &o);
	});

	out.emplace_back("json_view_selected_path", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return String();
		const char *s = cui_json_view_selected_path(im->ui, cstr(im, a, 0, "json"));
		return s ? String::utf8(s) : String();
	});

	out.emplace_back("json_view_selected_value", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return String();
		const char *s = cui_json_view_selected_value(im->ui, cstr(im, a, 0, "json"));
		return s ? String::utf8(s) : String();
	});

	out.emplace_back("textf", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_textf(im->ui, "%s", cstr(im, a, 0, ""));
		return true;
	});
}
} // namespace

CUI_EXT_REGISTER(build_text_editors)

} // namespace cui_ext
} // namespace godot
