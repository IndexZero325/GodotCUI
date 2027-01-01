#pragma once

#include <godot_cpp/classes/control.hpp>
#include <godot_cpp/classes/sub_viewport.hpp>
#include <godot_cpp/classes/input_event.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/callable.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/packed_string_array.hpp>
#include <godot_cpp/variant/rect2.hpp>
#include <godot_cpp/variant/string.hpp>
#include <godot_cpp/variant/vector2.hpp>

namespace godot {

class SubViewport;

// A Control that renders an immediate-mode CUI interface with CUI's software
// renderer and forwards Godot input, focus, clipboard, cursor and IME events.
class CuiView : public Control {
	GDCLASS(CuiView, Control)

public:
	CuiView();
	~CuiView() override;

	void _enter_tree() override;
	void _exit_tree() override;
	void _process(double delta) override;
	void _draw() override;
	void _input(const Ref<InputEvent> &event) override;
	void _gui_input(const Ref<InputEvent> &event) override;
	void _notification(int what);

	// Properties.
	void set_frame_callback(const Callable &callback);
	Callable get_frame_callback() const;
	void set_dark_mode(bool dark);
	bool is_dark_mode() const;
	void set_accent(int accent);
	int get_accent() const;
	void set_load_system_cjk(bool enabled);
	bool is_load_system_cjk() const;
	void set_load_emoji(bool enabled);
	bool is_load_emoji() const;
	void set_date_locale(const String &locale);
	String get_date_locale() const;
	void set_reduced_motion(bool reduced);
	bool is_reduced_motion() const;
	void set_auto_reduced_motion(bool enabled);
	bool is_auto_reduced_motion() const;
	void set_custom_title_bar(bool enabled);
	bool is_custom_title_bar() const;
	void set_accessibility_enabled(bool enabled);
	bool is_accessibility_enabled() const;
	void set_use_godot_fonts(bool enabled);
	bool is_use_godot_fonts() const;
	void set_cjk_font_path(const String &path);
	String get_cjk_font_path() const;
	void set_cjk_bold_font_path(const String &path);
	String get_cjk_bold_font_path() const;
	void set_font_scale(float scale);
	float get_font_scale() const;
	void set_ime_enabled(bool enabled);
	bool is_ime_enabled() const;
	// Overlay composition text drawn at the focused CUI caret. The OS IME path
	// fills this from Godot's DisplayServer; custom IMEs can call it directly.
	void set_ime_preedit(const String &text, int cursor, int selection_length = 0);
	void clear_ime_preedit();
	void set_software_threads(int threads);
	int get_software_threads() const;

	// Containers. Every begin call must be paired with its end call inside the
	// frame callback; unclosed blocks are closed automatically at frame end.
	void column_begin(const Dictionary &opts = Dictionary());
	void column_end();
	void row_begin(const Dictionary &opts = Dictionary());
	void row_end();
	void box_begin(const Dictionary &opts = Dictionary());
	void box_end();
	void scroll_begin(const Dictionary &opts = Dictionary());
	void scroll_end();
	void title_bar_begin(const String &id, const Dictionary &opts = Dictionary());
	void title_bar_end();
	void spacer();
	void gap(float size);
	void separator();

	// Text.
	void text(const String &text, const Dictionary &opts = Dictionary());
	void heading(const String &text, int level = 2);
	void label(const String &text);
	void secondary(const String &text);
	void muted(const String &text);
	void code(const String &text);
	bool link(const String &text);

	// Actions and feedback.
	bool button(const String &text, const Dictionary &opts = Dictionary());
	bool icon_button(const String &icon, const Dictionary &opts = Dictionary());
	void badge(const String &text, const Dictionary &opts = Dictionary());
	void progress(float value, const Dictionary &opts = Dictionary());

	// Stateful controls. State is kept per id across frames.
	bool checkbox(const String &id, const String &label, bool default_value = false, const Dictionary &opts = Dictionary());
	bool toggle(const String &id, const String &label, bool default_value = false, const Dictionary &opts = Dictionary());
	float slider(const String &id, const String &label, float min_value, float max_value, float default_value = 0.0f, const Dictionary &opts = Dictionary());
	int select(const String &id, const PackedStringArray &items, int default_index = 0, const Dictionary &opts = Dictionary());
	String input(const String &id, const Dictionary &opts = Dictionary());
	String textarea(const String &id, const Dictionary &opts = Dictionary());
	String search(const String &id, const Dictionary &opts = Dictionary());

	// Images, signature pad and emoji.
	void image(const Variant &source, const Dictionary &opts = Dictionary());
	bool image_viewer(const String &id, const Variant &source, const Dictionary &opts = Dictionary());
	void clear_image_cache();
	Dictionary subviewport(const String &id, SubViewport *viewport, const Dictionary &opts = Dictionary());
	bool signature_pad(const String &id, const Dictionary &opts = Dictionary());
	Dictionary get_signature_points(const String &id) const;
	void clear_signature(const String &id);
	void emoji(const String &text, const Dictionary &opts = Dictionary());
	String emoji_picker(const String &id, const Dictionary &opts = Dictionary());

	// Calendar, date picker and terminal.
	Dictionary calendar(const String &id, const Dictionary &default_date = Dictionary(), const Dictionary &opts = Dictionary());
	Dictionary date_picker(const String &id, const Dictionary &default_date = Dictionary(), const Dictionary &opts = Dictionary());
	void terminal(const String &id, const Dictionary &opts = Dictionary());
	void terminal_write(const String &id, const String &text);
	void terminal_clear(const String &id);

	// OS file drops, dropzone, native file dialog.
	PackedStringArray dropzone(const String &id, const Dictionary &opts = Dictionary());
	void drop_files(const PackedStringArray &paths, const Vector2 &local_pos);
	void set_file_hover(bool hovering, const Vector2 &local_pos);
	bool has_native_file_drag() const;
	bool is_file_drag_hovering() const;
	bool open_file_dialog(const Dictionary &opts = Dictionary());
	void _on_window_files_dropped(const PackedStringArray &paths);
	void _on_native_file_dialog_result(bool ok, PackedStringArray files, int64_t index, const String &tag);

	// Accessibility.
	Array get_accessibility_snapshot() const;
	void _on_cui_a11y_action(const Variant &data, int action, int64_t cui_id);

	// Stateful control state lives per id across frames. Clear one id or all of them
	// when a dynamic screen is rebuilt from scratch.
	void clear_state(const String &id);
	void reset_states();

	// Extended CUI component registry: `cui_call("line_chart", [...])` or direct
	// dynamically bound methods (`view.line_chart(...)`). `get_cui_methods()`
	// lists all registered method names, `get_ui_state` reads back pointer state.
	Variant cui_call(const String &method, const Array &args = Array());
	PackedStringArray get_cui_methods() const;
	Variant get_ui_state(const String &id, const Variant &def = Variant()) const;

	struct Impl;

	// Misc.
	void request_frame();
	void set_tick_callback(const Callable &callback);
	Callable get_tick_callback() const;
	Dictionary get_stats() const;
	String get_font_info() const;
	// Rectangle (in logical points) of the most recently built component.
	Rect2 get_last_rect() const;
	int get_trackpad_scroll_phase() const;

	// Internal native bridge hook; not exposed to ClassDB.
	Impl *get_internal_impl() const { return impl_; }

private:
	static void _bind_methods();
	void disconnect_drop_signal();
	void update_drop_connection();
	uint64_t drop_signal_window_id = 0;

	Impl *impl_ = nullptr;
};

} // namespace godot
