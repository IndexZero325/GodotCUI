#include "cui_view_impl.h"
#include "cui_ext.h"
#include "cui_win_drag_drop.h"

namespace godot {

CuiView::CuiView() {
	impl_ = new Impl();
	set_focus_mode(FOCUS_CLICK);
	set_mouse_filter(MOUSE_FILTER_STOP);
	set_clip_contents(true);
	set_process(true);
	set_process_input(false);
	set_process_unhandled_input(false);
	set_process_shortcut_input(false);
}

CuiView::~CuiView() {
	disconnect_drop_signal();
	if (impl_) {
		impl_->restore_title_bar_window();
		impl_->stop(this);
		delete impl_;
		impl_ = nullptr;
	}
}

void CuiView::_enter_tree() {
	if (impl_) impl_->start(this);
	update_drop_connection();
	if (impl_ && impl_->custom_title_bar) impl_->sync_title_bar_window(this);
}

void CuiView::_exit_tree() {
	disconnect_drop_signal();
	if (impl_) {
		impl_->restore_title_bar_window();
		impl_->stop(this);
	}
}

void CuiView::disconnect_drop_signal() {
	win_drag_detach(this);
	if (drop_signal_window_id != 0) {
		Window *w = Object::cast_to<Window>(ObjectDB::get_instance(drop_signal_window_id));
		Callable cb(this, "_on_window_files_dropped");
		if (w && w->is_connected("files_dropped", cb)) w->disconnect("files_dropped", cb);
		drop_signal_window_id = 0;
	}
}

void CuiView::update_drop_connection() {
	disconnect_drop_signal();
	Window *w = get_window();
	if (!w) return;
	Callable cb(this, "_on_window_files_dropped");
	if (!w->is_connected("files_dropped", cb)) w->connect("files_dropped", cb);
	drop_signal_window_id = (uint64_t)w->get_instance_id();
	win_drag_attach(this);
}

void CuiView::_process(double delta) {
	if (impl_) impl_->process(this, delta);
}

void CuiView::_draw() {
	if (impl_) impl_->draw(this);
}

void CuiView::_input(const Ref<InputEvent> &event) {
	if (impl_ && !impl_->focused_sv_key.empty()) {
		Ref<InputEventKey> k = event;
		if (k.is_valid() && impl_->subviewport_input(this, event)) {
			Viewport *vp = get_viewport();
			if (vp) vp->set_input_as_handled();
		}
	}
}

void CuiView::_gui_input(const Ref<InputEvent> &event) {
	if (impl_) impl_->gui_input(this, event);
}

void CuiView::_notification(int what) {
	if (impl_) impl_->notification(this, what);
}

void CuiView::_bind_methods() {
	ClassDB::bind_method(D_METHOD("set_frame_callback", "callback"), &CuiView::set_frame_callback);
	ClassDB::bind_method(D_METHOD("get_frame_callback"), &CuiView::get_frame_callback);
	ClassDB::bind_method(D_METHOD("set_dark_mode", "dark"), &CuiView::set_dark_mode);
	ClassDB::bind_method(D_METHOD("is_dark_mode"), &CuiView::is_dark_mode);
	ClassDB::bind_method(D_METHOD("set_accent", "accent"), &CuiView::set_accent);
	ClassDB::bind_method(D_METHOD("get_accent"), &CuiView::get_accent);
	ClassDB::bind_method(D_METHOD("set_load_system_cjk", "enabled"), &CuiView::set_load_system_cjk);
	ClassDB::bind_method(D_METHOD("is_load_system_cjk"), &CuiView::is_load_system_cjk);
	ClassDB::bind_method(D_METHOD("set_load_emoji", "enabled"), &CuiView::set_load_emoji);
	ClassDB::bind_method(D_METHOD("is_load_emoji"), &CuiView::is_load_emoji);
	ClassDB::bind_method(D_METHOD("set_date_locale", "locale"), &CuiView::set_date_locale);
	ClassDB::bind_method(D_METHOD("get_date_locale"), &CuiView::get_date_locale);
	ClassDB::bind_method(D_METHOD("set_reduced_motion", "reduced"), &CuiView::set_reduced_motion);
	ClassDB::bind_method(D_METHOD("is_reduced_motion"), &CuiView::is_reduced_motion);
	ClassDB::bind_method(D_METHOD("set_auto_reduced_motion", "enabled"), &CuiView::set_auto_reduced_motion);
	ClassDB::bind_method(D_METHOD("is_auto_reduced_motion"), &CuiView::is_auto_reduced_motion);
	ClassDB::bind_method(D_METHOD("set_custom_title_bar", "enabled"), &CuiView::set_custom_title_bar);
	ClassDB::bind_method(D_METHOD("is_custom_title_bar"), &CuiView::is_custom_title_bar);
	ClassDB::bind_method(D_METHOD("set_accessibility_enabled", "enabled"), &CuiView::set_accessibility_enabled);
	ClassDB::bind_method(D_METHOD("is_accessibility_enabled"), &CuiView::is_accessibility_enabled);
	ClassDB::bind_method(D_METHOD("get_accessibility_snapshot"), &CuiView::get_accessibility_snapshot);
	ClassDB::bind_method(D_METHOD("_on_cui_a11y_action", "data", "action", "cui_id"), &CuiView::_on_cui_a11y_action);
	ClassDB::bind_method(D_METHOD("set_use_godot_fonts", "enabled"), &CuiView::set_use_godot_fonts);
	ClassDB::bind_method(D_METHOD("is_use_godot_fonts"), &CuiView::is_use_godot_fonts);
	ClassDB::bind_method(D_METHOD("set_cjk_font_path", "path"), &CuiView::set_cjk_font_path);
	ClassDB::bind_method(D_METHOD("get_cjk_font_path"), &CuiView::get_cjk_font_path);
	ClassDB::bind_method(D_METHOD("set_cjk_bold_font_path", "path"), &CuiView::set_cjk_bold_font_path);
	ClassDB::bind_method(D_METHOD("get_cjk_bold_font_path"), &CuiView::get_cjk_bold_font_path);
	ClassDB::bind_method(D_METHOD("set_font_scale", "scale"), &CuiView::set_font_scale);
	ClassDB::bind_method(D_METHOD("get_font_scale"), &CuiView::get_font_scale);
	ClassDB::bind_method(D_METHOD("set_ime_enabled", "enabled"), &CuiView::set_ime_enabled);
	ClassDB::bind_method(D_METHOD("is_ime_enabled"), &CuiView::is_ime_enabled);
	ClassDB::bind_method(D_METHOD("set_ime_preedit", "text", "cursor", "selection_length"), &CuiView::set_ime_preedit, DEFVAL(0));
	ClassDB::bind_method(D_METHOD("clear_ime_preedit"), &CuiView::clear_ime_preedit);
	ClassDB::bind_method(D_METHOD("clear_state", "id"), &CuiView::clear_state);
	ClassDB::bind_method(D_METHOD("reset_states"), &CuiView::reset_states);
	ClassDB::bind_method(D_METHOD("set_software_threads", "threads"), &CuiView::set_software_threads);
	ClassDB::bind_method(D_METHOD("get_software_threads"), &CuiView::get_software_threads);

	ClassDB::bind_method(D_METHOD("column_begin", "opts"), &CuiView::column_begin, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("column_end"), &CuiView::column_end);
	ClassDB::bind_method(D_METHOD("row_begin", "opts"), &CuiView::row_begin, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("row_end"), &CuiView::row_end);
	ClassDB::bind_method(D_METHOD("box_begin", "opts"), &CuiView::box_begin, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("box_end"), &CuiView::box_end);
	ClassDB::bind_method(D_METHOD("scroll_begin", "opts"), &CuiView::scroll_begin, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("scroll_end"), &CuiView::scroll_end);
	ClassDB::bind_method(D_METHOD("title_bar_begin", "id", "opts"), &CuiView::title_bar_begin, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("title_bar_end"), &CuiView::title_bar_end);
	ClassDB::bind_method(D_METHOD("spacer"), &CuiView::spacer);
	ClassDB::bind_method(D_METHOD("gap", "size"), &CuiView::gap);
	ClassDB::bind_method(D_METHOD("separator"), &CuiView::separator);

	ClassDB::bind_method(D_METHOD("text", "text", "opts"), &CuiView::text, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("heading", "text", "level"), &CuiView::heading, DEFVAL(2));
	ClassDB::bind_method(D_METHOD("label", "text"), &CuiView::label);
	ClassDB::bind_method(D_METHOD("secondary", "text"), &CuiView::secondary);
	ClassDB::bind_method(D_METHOD("muted", "text"), &CuiView::muted);
	ClassDB::bind_method(D_METHOD("code", "text"), &CuiView::code);
	ClassDB::bind_method(D_METHOD("link", "text"), &CuiView::link);

	ClassDB::bind_method(D_METHOD("button", "text", "opts"), &CuiView::button, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("icon_button", "icon", "opts"), &CuiView::icon_button, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("badge", "text", "opts"), &CuiView::badge, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("progress", "value", "opts"), &CuiView::progress, DEFVAL(Dictionary()));

	ClassDB::bind_method(D_METHOD("checkbox", "id", "label", "default_value", "opts"), &CuiView::checkbox, DEFVAL(false), DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("toggle", "id", "label", "default_value", "opts"), &CuiView::toggle, DEFVAL(false), DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("slider", "id", "label", "min_value", "max_value", "default_value", "opts"), &CuiView::slider, DEFVAL(0.0f), DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("select", "id", "items", "default_index", "opts"), &CuiView::select, DEFVAL(0), DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("input", "id", "opts"), &CuiView::input, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("textarea", "id", "opts"), &CuiView::textarea, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("search", "id", "opts"), &CuiView::search, DEFVAL(Dictionary()));

	ClassDB::bind_method(D_METHOD("image", "source", "opts"), &CuiView::image, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("image_viewer", "id", "source", "opts"), &CuiView::image_viewer, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("clear_image_cache"), &CuiView::clear_image_cache);
	ClassDB::bind_method(D_METHOD("subviewport", "id", "viewport", "opts"), &CuiView::subviewport, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("signature_pad", "id", "opts"), &CuiView::signature_pad, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("get_signature_points", "id"), &CuiView::get_signature_points);
	ClassDB::bind_method(D_METHOD("clear_signature", "id"), &CuiView::clear_signature);
	ClassDB::bind_method(D_METHOD("emoji", "text", "opts"), &CuiView::emoji, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("emoji_picker", "id", "opts"), &CuiView::emoji_picker, DEFVAL(Dictionary()));

	ClassDB::bind_method(D_METHOD("calendar", "id", "default_date", "opts"), &CuiView::calendar, DEFVAL(Dictionary()), DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("date_picker", "id", "default_date", "opts"), &CuiView::date_picker, DEFVAL(Dictionary()), DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("terminal", "id", "opts"), &CuiView::terminal, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("terminal_write", "id", "text"), &CuiView::terminal_write);
	ClassDB::bind_method(D_METHOD("terminal_clear", "id"), &CuiView::terminal_clear);

	ClassDB::bind_method(D_METHOD("dropzone", "id", "opts"), &CuiView::dropzone, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("drop_files", "paths", "local_pos"), &CuiView::drop_files);
	ClassDB::bind_method(D_METHOD("set_file_hover", "hovering", "local_pos"), &CuiView::set_file_hover);
	ClassDB::bind_method(D_METHOD("has_native_file_drag"), &CuiView::has_native_file_drag);
	ClassDB::bind_method(D_METHOD("is_file_drag_hovering"), &CuiView::is_file_drag_hovering);
	ClassDB::bind_method(D_METHOD("open_file_dialog", "opts"), &CuiView::open_file_dialog, DEFVAL(Dictionary()));
	ClassDB::bind_method(D_METHOD("_on_window_files_dropped", "paths"), &CuiView::_on_window_files_dropped);
	ClassDB::bind_method(D_METHOD("_on_native_file_dialog_result", "ok", "files", "index", "tag"), &CuiView::_on_native_file_dialog_result);

	ClassDB::bind_method(D_METHOD("request_frame"), &CuiView::request_frame);
	ClassDB::bind_method(D_METHOD("set_tick_callback", "callback"), &CuiView::set_tick_callback);
	ClassDB::bind_method(D_METHOD("get_tick_callback"), &CuiView::get_tick_callback);
	ClassDB::bind_method(D_METHOD("get_stats"), &CuiView::get_stats);
	ClassDB::bind_method(D_METHOD("get_font_info"), &CuiView::get_font_info);
	ClassDB::bind_method(D_METHOD("get_last_rect"), &CuiView::get_last_rect);
	ClassDB::bind_method(D_METHOD("get_trackpad_scroll_phase"), &CuiView::get_trackpad_scroll_phase);

	ADD_PROPERTY(PropertyInfo(Variant::CALLABLE, "frame_callback"), "set_frame_callback", "get_frame_callback");
	ADD_PROPERTY(PropertyInfo(Variant::CALLABLE, "tick_callback"), "set_tick_callback", "get_tick_callback");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "dark_mode"), "set_dark_mode", "is_dark_mode");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "accent", PROPERTY_HINT_RANGE, "0,7,1"), "set_accent", "get_accent");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "load_system_cjk"), "set_load_system_cjk", "is_load_system_cjk");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "load_emoji"), "set_load_emoji", "is_load_emoji");
	ADD_PROPERTY(PropertyInfo(Variant::STRING, "date_locale"), "set_date_locale", "get_date_locale");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "reduced_motion"), "set_reduced_motion", "is_reduced_motion");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "auto_reduced_motion"), "set_auto_reduced_motion", "is_auto_reduced_motion");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "custom_title_bar"), "set_custom_title_bar", "is_custom_title_bar");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "accessibility_enabled"), "set_accessibility_enabled", "is_accessibility_enabled");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "use_godot_fonts"), "set_use_godot_fonts", "is_use_godot_fonts");
	ADD_PROPERTY(PropertyInfo(Variant::STRING, "cjk_font_path", PROPERTY_HINT_FILE, "*.ttf,*.ttc,*.otf"), "set_cjk_font_path", "get_cjk_font_path");
	ADD_PROPERTY(PropertyInfo(Variant::STRING, "cjk_bold_font_path", PROPERTY_HINT_FILE, "*.ttf,*.ttc,*.otf"), "set_cjk_bold_font_path", "get_cjk_bold_font_path");
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "font_scale", PROPERTY_HINT_RANGE, "0.5,3.0,0.05"), "set_font_scale", "get_font_scale");
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "ime_enabled"), "set_ime_enabled", "is_ime_enabled");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "software_threads", PROPERTY_HINT_RANGE, "0,32,1"), "set_software_threads", "get_software_threads");

	ADD_SIGNAL(MethodInfo("text_changed", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::STRING, "text")));
	ADD_SIGNAL(MethodInfo("text_submitted", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::STRING, "text")));
	ADD_SIGNAL(MethodInfo("toggled", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::BOOL, "pressed")));
	ADD_SIGNAL(MethodInfo("slider_changed", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::FLOAT, "value")));
	ADD_SIGNAL(MethodInfo("selection_changed", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::INT, "index")));
	ADD_SIGNAL(MethodInfo("date_changed", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::DICTIONARY, "date")));
	ADD_SIGNAL(MethodInfo("terminal_command", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::STRING, "command")));
	ADD_SIGNAL(MethodInfo("terminal_interrupt", PropertyInfo(Variant::STRING, "id")));
	ADD_SIGNAL(MethodInfo("dropzone_files_dropped", PropertyInfo(Variant::STRING, "id"), PropertyInfo(Variant::PACKED_STRING_ARRAY, "files")));
	ADD_SIGNAL(MethodInfo("dropzone_clicked", PropertyInfo(Variant::STRING, "id")));
	ADD_SIGNAL(MethodInfo("files_dropped", PropertyInfo(Variant::PACKED_STRING_ARRAY, "files")));
	ADD_SIGNAL(MethodInfo("file_dialog_result", PropertyInfo(Variant::BOOL, "ok"), PropertyInfo(Variant::PACKED_STRING_ARRAY, "files"), PropertyInfo(Variant::STRING, "tag")));
	ADD_SIGNAL(MethodInfo("file_dialog_error", PropertyInfo(Variant::STRING, "tag")));
	ADD_SIGNAL(MethodInfo("accessibility_action", PropertyInfo(Variant::INT, "id"), PropertyInfo(Variant::INT, "action"), PropertyInfo(Variant::NIL, "data")));
	ADD_SIGNAL(MethodInfo("cui_ext_event", PropertyInfo(Variant::STRING, "method"), PropertyInfo(Variant::DICTIONARY, "data")));

	ClassDB::bind_method(D_METHOD("cui_call", "method", "args"), &CuiView::cui_call, DEFVAL(Array()));
	ClassDB::bind_method(D_METHOD("get_cui_methods"), &CuiView::get_cui_methods);
	ClassDB::bind_method(D_METHOD("get_ui_state", "id", "def"), &CuiView::get_ui_state, DEFVAL(Variant()));

	cui_ext::bind_ext_class_methods();
}

} // namespace godot
