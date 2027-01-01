#include "cui_view_impl.h"

namespace godot {

Dictionary CuiView::calendar(const String &id, const Dictionary &default_date, const Dictionary &opts) {
	(void)opts;
	if (!impl_ || !impl_->ui || !impl_->building) return Dictionary();
	std::string key = to_std(id);
	auto it = impl_->date_state.find(key);
	if (it == impl_->date_state.end()) {
		it = impl_->date_state.emplace(key, parse_cui_date(default_date)).first;
	}
	cui_date d = it->second;
	bool changed = cui_calendar(impl_->ui, impl_->strings.intern(id), &d);
	if (changed) it->second = d;
	Dictionary out = make_date_dict(d);
	if (changed) emit_signal("date_changed", id, out);
	return out;
}

Dictionary CuiView::date_picker(const String &id, const Dictionary &default_date, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return Dictionary();
	std::string key = to_std(id);
	auto it = impl_->date_state.find(key);
	if (it == impl_->date_state.end()) {
		it = impl_->date_state.emplace(key, parse_cui_date(default_date)).first;
	}
	cui_date d = it->second;
	cui_date_opts o;
	std::memset(&o, 0, sizeof o);
	o.label = opt_utf8(opts, "label", impl_->strings, nullptr);
	o.placeholder = opt_utf8(opts, "placeholder", impl_->strings, nullptr);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &o.width);
	bool changed = cui_date_picker_ex(impl_->ui, impl_->strings.intern(id), &d, &o);
	if (changed) it->second = d;
	Dictionary out = make_date_dict(d);
	if (changed) emit_signal("date_changed", id, out);
	return out;
}

void CuiView::terminal(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	std::string key = to_std(id);
	auto it = impl_->terminals.find(key);
	if (it == impl_->terminals.end()) {
		it = impl_->terminals.emplace(key, std::make_unique<Impl::TerminalState>()).first;
	}
	Impl::TerminalState *ts = it->second.get();
	cui_terminal_opts o;
	std::memset(&o, 0, sizeof o);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &o.width);
	o.height = opt_float(opts, "height", 320.0f);
	o.size = opt_float(opts, "size", 13.0f);
	o.prompt = opt_utf8(opts, "prompt", impl_->strings, nullptr);
	o.no_input = opt_bool(opts, "no_input", false);
	cui_terminal_result r = cui_terminal_ex(impl_->ui, impl_->strings.intern(id), &ts->buf, &o);
	bool has_cmd = (r.command != nullptr);
	String cmd = has_cmd ? String::utf8(r.command) : String();
	bool interrupt = r.interrupt;
	if (!has_cmd && !interrupt) return;

	uint64_t vid = get_instance_id();
	uint64_t gen = impl_->generation;
	if (has_cmd) {
		emit_signal("terminal_command", id, cmd);
		CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
		if (!cv || !cv->impl_ || !cv->impl_->ui || cv->impl_->generation != gen) return;
	}
	if (interrupt) {
		emit_signal("terminal_interrupt", id);
	}
}

void CuiView::terminal_write(const String &id, const String &text) {
	if (!impl_) return;
	std::string key = to_std(id);
	auto it = impl_->terminals.find(key);
	if (it == impl_->terminals.end()) {
		it = impl_->terminals.emplace(key, std::make_unique<Impl::TerminalState>()).first;
	}
	CharString cs = text.utf8();
	if (cs.length() > 0) cui_terminal_write(&it->second->buf, cs.get_data(), (int)cs.length());
	request_frame();
}

void CuiView::terminal_clear(const String &id) {
	if (!impl_) return;
	auto it = impl_->terminals.find(to_std(id));
	if (it != impl_->terminals.end() && it->second) cui_terminal_clear(&it->second->buf);
	request_frame();
}

} // namespace godot
