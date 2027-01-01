#include "cui_view_impl.h"

namespace godot {

void CuiView::column_begin(const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_box b;
	parse_box(opts, &b, impl_->strings);
	b.dir = CUI_COLUMN;
	cui_column_begin(impl_->ui, &b);
	impl_->push_block(Impl::BLOCK_COLUMN);
}

void CuiView::column_end() {
	if (impl_ && impl_->ui && impl_->pop_block(Impl::BLOCK_COLUMN)) cui_box_end(impl_->ui);
}

void CuiView::row_begin(const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_box b;
	parse_box(opts, &b, impl_->strings);
	b.dir = CUI_ROW;
	cui_row_begin(impl_->ui, &b);
	impl_->push_block(Impl::BLOCK_ROW);
}

void CuiView::row_end() {
	if (impl_ && impl_->ui && impl_->pop_block(Impl::BLOCK_ROW)) cui_box_end(impl_->ui);
}

void CuiView::box_begin(const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_box b;
	parse_box(opts, &b, impl_->strings);
	cui_box_begin(impl_->ui, &b);
	impl_->push_block(Impl::BLOCK_BOX);
}

void CuiView::box_end() {
	if (impl_ && impl_->ui && impl_->pop_block(Impl::BLOCK_BOX)) cui_box_end(impl_->ui);
}

void CuiView::scroll_begin(const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_color fade;
	cui_color *fade_ptr = nullptr;
	if (has_key(opts, "fade_color") && parse_color(get_val(opts, "fade_color"), &fade)) fade_ptr = &fade;
	cui_scroll_opts o;
	parse_scroll_opts(opts, &o, impl_->strings, fade_ptr);
	cui_scroll_begin(impl_->ui, &o);
	impl_->push_block(Impl::BLOCK_SCROLL);
}

void CuiView::scroll_end() {
	if (impl_ && impl_->ui && impl_->pop_block(Impl::BLOCK_SCROLL)) cui_scroll_end(impl_->ui);
}

void CuiView::title_bar_begin(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	impl_->window_ref = get_window();
	cui_title_bar_opts o;
	std::memset(&o, 0, sizeof o);
	o.icon = icon_opt(opts, "icon", impl_->strings);
	o.title = opt_utf8(opts, "title", impl_->strings, nullptr);
	o.no_border = opt_bool(opts, "no_border", false);
	o.no_window_buttons = opt_bool(opts, "no_window_buttons", false);
	cui_title_bar_begin(impl_->ui, impl_->strings.intern(id), &o);
	impl_->push_block(Impl::BLOCK_TITLE_BAR);
}

void CuiView::title_bar_end() {
	if (impl_ && impl_->ui && impl_->pop_block(Impl::BLOCK_TITLE_BAR)) cui_title_bar_end(impl_->ui);
}

void CuiView::spacer() {
	if (impl_ && impl_->ui && impl_->building) cui_spacer(impl_->ui);
}

void CuiView::gap(float size) {
	if (impl_ && impl_->ui && impl_->building) cui_gap(impl_->ui, std::isfinite(size) ? size : 0.0f);
}

void CuiView::separator() {
	if (impl_ && impl_->ui && impl_->building) cui_separator(impl_->ui);
}

void CuiView::text(const String &text_value, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_text_opts o;
	parse_text_opts(opts, &o);
	float max_w = opt_float(opts, "max_width", 0.0f);
	if (max_w > 0.0f) {
		cui_box b;
		std::memset(&b, 0, sizeof b);
		b.dir = CUI_COLUMN;
		b.width = CUI_FILL;
		b.max_width = max_w;
		b.align = CUI_ALIGN_STRETCH;
		cui_box_begin(impl_->ui, &b);
		cui_text_ex(impl_->ui, impl_->strings.intern(text_value), &o);
		cui_box_end(impl_->ui);
		return;
	}
	cui_text_ex(impl_->ui, impl_->strings.intern(text_value), &o);
}

void CuiView::heading(const String &text_value, int level) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_heading(impl_->ui, impl_->strings.intern(text_value), level);
}

void CuiView::label(const String &text_value) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_label(impl_->ui, impl_->strings.intern(text_value));
}

void CuiView::secondary(const String &text_value) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_secondary(impl_->ui, impl_->strings.intern(text_value));
}

void CuiView::muted(const String &text_value) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_muted(impl_->ui, impl_->strings.intern(text_value));
}

void CuiView::code(const String &text_value) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_code(impl_->ui, impl_->strings.intern(text_value));
}

bool CuiView::link(const String &text_value) {
	if (!impl_ || !impl_->ui || !impl_->building) return false;
	return cui_link(impl_->ui, impl_->strings.intern(text_value));
}

bool CuiView::button(const String &text_value, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return false;
	cui_button_opts o;
	parse_button_opts(opts, &o, impl_->strings);
	return cui_button_ex(impl_->ui, impl_->strings.intern(text_value), &o);
}

bool CuiView::icon_button(const String &icon, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return false;
	const char *ic = icon_cstr(icon, impl_->strings);
	if (!ic) return false;
	cui_button_opts o;
	parse_button_opts(opts, &o, impl_->strings);
	return cui_icon_button_ex(impl_->ui, ic, &o);
}

void CuiView::badge(const String &text_value, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	cui_badge_opts o;
	parse_badge_opts(opts, &o, impl_->strings);
	cui_badge_ex(impl_->ui, impl_->strings.intern(text_value), &o);
}

void CuiView::progress(float value, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return;
	if (!std::isfinite(value)) value = 0.0f;
	value = clampf(value, 0.0f, 1.0f);
	cui_progress_opts o;
	parse_progress_opts(opts, &o, impl_->strings);
	cui_progress_ex(impl_->ui, value, &o);
}

void CuiView::Impl::push_block(Block b) { open_blocks.push_back(b); }

bool CuiView::Impl::pop_block(Block b) {
		if (open_blocks.empty() || open_blocks.back() != b) return false;
		open_blocks.pop_back();
		return true;
	}

} // namespace godot
