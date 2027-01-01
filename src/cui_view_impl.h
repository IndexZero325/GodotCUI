#pragma once

#include "cui_view.h"
#include "cui_detail.h"

#include <map>

#include <godot_cpp/classes/display_server.hpp>
#include <godot_cpp/classes/file_access.hpp>
#include <godot_cpp/classes/font.hpp>
#include <godot_cpp/classes/font_file.hpp>
#include <godot_cpp/classes/image.hpp>
#include <godot_cpp/classes/image_texture.hpp>
#include <godot_cpp/classes/input_event.hpp>
#include <godot_cpp/classes/input_event_key.hpp>
#include <godot_cpp/classes/input_event_magnify_gesture.hpp>
#include <godot_cpp/classes/input_event_mouse_button.hpp>
#include <godot_cpp/classes/input_event_mouse_motion.hpp>
#include <godot_cpp/classes/input_event_pan_gesture.hpp>
#include <godot_cpp/classes/input_event_screen_drag.hpp>
#include <godot_cpp/classes/input_event_screen_touch.hpp>
#include <godot_cpp/classes/os.hpp>
#include <godot_cpp/classes/system_font.hpp>
#include <godot_cpp/classes/text_server.hpp>
#include <godot_cpp/classes/text_server_manager.hpp>
#include <godot_cpp/classes/translation_server.hpp>
#include <godot_cpp/classes/viewport.hpp>
#include <godot_cpp/classes/window.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/error_macros.hpp>
#include <godot_cpp/core/object.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/rect2.hpp>
#include <godot_cpp/variant/rid.hpp>
#include <godot_cpp/variant/vector2.hpp>
#include <godot_cpp/variant/vector2i.hpp>

#include <cui.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <deque>
#include <functional>
#include <limits>
#include <memory>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace godot {

using namespace cui_detail;

struct CuiView::Impl {
	enum Block { BLOCK_COLUMN, BLOCK_ROW, BLOCK_BOX, BLOCK_SCROLL, BLOCK_TITLE_BAR };

	cui_sw_renderer *sw = nullptr;
	cui_ctx *ui = nullptr;

	// Properties.
	Callable frame_callback;
	Callable tick_callback;
	bool dark_mode = false;
	int accent = 0;
	bool load_system_cjk = true;
	bool load_emoji = true;
	bool use_godot_fonts = true;
	String date_locale;
	bool reduced_motion = false;
	bool auto_reduced_motion = true;
	bool applied_reduced_motion = false;
	bool reduced_motion_synced = false;
	bool custom_title_bar = false;
	bool accessibility_enabled = false;

	struct A11yElementCache {
		RID rid;
		int role = -1;
		uint32_t state = 0;
		String name;
		String value;
		bool value_valid = false;
		Rect2 bounds;
	};
	std::unordered_map<uint32_t, A11yElementCache> a11y_map;
	std::vector<RID> a11y_pending_free;
	String cjk_font_path;
	String cjk_bold_font_path;
	float font_scale = 1.0f;
	bool ime_enabled = true;
	int software_threads = 0;

	std::vector<uint8_t> cjk_font_bytes;
	std::vector<uint8_t> cjk_bold_font_bytes;
	std::string font_info = "builtin-latin";
	uint64_t generation = 0;
	uint64_t build_seq = 0;
	uint64_t sv_order_counter = 0;
	bool restart_pending = false;
	bool clear_image_cache_pending = false;
	cui_id restart_focus_id = 0;

	// Surface.
	PackedByteArray pixels;
	int px_w = 0;
	int px_h = 0;
	float scale = 1.0f;
	float view_w = 0.0f;
	float view_h = 0.0f;
	Ref<Image> image;
	Ref<ImageTexture> texture;
	Ref<Font> preedit_font;
	bool preedit_font_tried = false;

	// Frame pacing.
	bool dirty = true;
	bool first_frame = true;
	bool building = false;
	bool window_focused = true;
	double idle_time = 0.0;
	float wakeup = -1.0f;
	std::vector<Block> open_blocks;

	// Pointer and IME.
	bool mouse_inside = false;
	CuiView *view_ptr = nullptr;
	int last_cursor_shape = -1;
	Vector2 drop_pos_override;
	bool drop_pos_override_valid = false;
	uintptr_t native_drop_hwnd = 0;
	int trackpad_state = 0;
	std::chrono::steady_clock::time_point trackpad_last_scroll_time;
	bool touch_down[CUI_TOUCH_MAX] = {};
	bool ime_active = false;
	bool ime_caret_valid = false;
	cui_rect ime_caret = { 0, 0, 0, 0 };
	String ime_text;
	Vector2i ime_selection = Vector2i(0, 0);
	std::string clipboard_buf;

	// Godot TextServer glyph provider bridge.
	struct GodotFontBridge {
		Ref<FontFile> font;
		RID rid;
	};
	std::unordered_map<const void *, GodotFontBridge> godot_font_map;
	std::vector<uint8_t> glyph_scratch;
	Ref<TextServer> text_server;

	// Strings handed to CUI this frame (valid until cui_end_frame returns).
	FrameStrings strings;

	// Extended component registry and paint-lifetime storage. Cleared alongside
	// `strings` at the start of the next frame (never mid-frame).
	std::unordered_map<std::string, std::function<Variant(Impl *, CuiView *, const Array &)>> ext_methods;
	std::vector<std::pair<std::string, std::string>> ext_order;
	bool ext_methods_loaded = false;
	std::unordered_map<std::string, Callable> canvas_cbs;
	bool in_canvas_paint = false;
	std::vector<std::pair<std::string, std::function<void(cui_ctx *)>>> ext_scopes;
	std::vector<std::shared_ptr<void>> arena_blocks;
	std::unordered_map<std::string, std::shared_ptr<void>> ext_structs;
	std::vector<std::function<void()>> ext_cleanup;
	void load_ext_methods();
	void close_ext_scopes();
	static void cb_ext_canvas_paint(cui_ctx *ui, cui_rect r, void *user);

	// Per-id control state.
	std::unordered_map<std::string, bool> bool_state;
	std::unordered_map<std::string, float> float_state;
	std::unordered_map<std::string, int> int_state;
	std::unordered_map<std::string, std::vector<char>> text_state;
	std::unordered_map<std::string, String> last_text;

	struct ImageEntry {
		Ref<Image> source_image;
		int w = 0, h = 0;
		cui_texture tex = 0;
	};
	std::unordered_map<std::string, ImageEntry> image_cache;
	std::unordered_map<std::string, cui_image_view> image_views;

	struct SubViewportSlot {
		uint64_t sv_id = 0;
		uint64_t submit_seq = 0;
		uint64_t painted_seq = 0;
		int orig_update_mode = -1;
		bool interactive = true;
		bool auto_refresh = true;
		float refresh_interval = 0.0f;
		float radius = 0.0f;
		int fit = 0;
		cui_color tint = { 255, 255, 255, 255 };
		cui_texture tex = 0;
		int source_w = 0, source_h = 0;
		Rect2 last_box_rect;
		Rect2 draw_rect;
		float uv_x = 0.0f, uv_y = 0.0f, uv_w = 1.0f, uv_h = 1.0f;
		bool hovered = false;
		bool hidpi = true;
		bool applied_hidpi = false;
		int applied_w = 0, applied_h = 0;
		int applied_ov_x = 0, applied_ov_y = 0;
		bool applied_ov_st = false;
		uint64_t order_seq = 0;
		bool attached = false;
		int orig_w = 0, orig_h = 0;
		int orig_ov_w = 0, orig_ov_h = 0;
		bool orig_ov_stretch = false;
		float scale = 1.0f;
		double last_submit_sec = -1000.0;
		double last_pull_sec = -1000.0;
		bool force_refresh = true;
	};
	std::map<std::string, SubViewportSlot> subviewport_slots;
	std::string focused_sv_key;
	std::string capture_sv_key;
	std::string last_hover_sv_key;
	uint32_t sv_capture_mask = 0;
	bool sv_push_active = false;
	std::vector<std::pair<uint64_t, Ref<InputEvent>>> subviewport_queue;
	void sv_push_to(SubViewport *sv, const Ref<InputEvent> &ev);
	void flush_subviewport_queue();

	struct EmojiPickerState {
		std::vector<char> recent;
		int tone = 0;
	};
	std::unordered_map<std::string, std::unique_ptr<EmojiPickerState>> emoji_pickers;

	cui_strings loc_strings;
	std::deque<CharString> loc_chars;

	std::unordered_map<std::string, cui_date> date_state;

	struct TerminalState {
		std::vector<char> text_mem;
		std::vector<cui_terminal_line> lines_mem;
		cui_terminal_buffer buf;
		TerminalState() : text_mem(256 * 1024, 0), lines_mem(8192) {
			cui_terminal_init(&buf, text_mem.data(), text_mem.size(), lines_mem.data(), (int)lines_mem.size());
		}
	};
	std::unordered_map<std::string, std::unique_ptr<TerminalState>> terminals;

	// Stats.
	int stat_draw_calls = 0;
	int stat_vertices = 0;
	int stat_indices = 0;
	double stat_render_ms = 0.0;
	double stat_upload_ms = 0.0;
	uint64_t stat_frames = 0;

	// --- lifecycle ---


	void apply_date_strings();
	bool apply_reduced_motion();
	void request_restart(CuiView *v);
	void apply_theme();
	bool start(CuiView *v);
	void stop(CuiView *v, bool clear_restart_focus = true);
	void clear_image_cache_now();
	void apply_platform_iface();
	static void cb_set_clipboard(void *user, const char *utf8);
	static const char *cb_get_clipboard(void *user);
	static void cb_set_cursor(void *user, cui_cursor cursor);
	static void cb_set_text_input_rect(void *user, cui_rect caret);

	// --- fonts ---


	PackedByteArray read_file_bytes(const String &path) const;
	void add_cjk_fallback(cui_font f, bool bold);
	void load_fonts();
	Ref<TextServer> ensure_text_server();
	bool get_godot_font_bridge(const void *data, size_t size, GodotFontBridge &out);
	static int cb_godot_advance(void *user, const void *font_data, size_t font_data_size, int glyph_index, float px_size, float scale, float *out_adv_pt);
	static int cb_godot_bitmap(void *user, const void *font_data, size_t font_data_size, int glyph_index, int px, cui_glyph_bitmap_info *out);

	Ref<FontFile> emoji_font_file;
	RID emoji_font_rid;
	RID emoji_shaped_rid;
	bool ensure_emoji_font();
	void free_emoji_resources();
	bool draw_emoji_to_rgba(const char *utf8, int len, int px, unsigned char *out);
	static bool cb_draw_emoji(void *user, const char *utf8, int len, int px, unsigned char *rgba);

	// --- accessibility ---


	void free_all_accessibility_elements();
	void flush_pending_accessibility_free();
	void sync_accessibility_in_notification(CuiView *v);

	// --- ime_and_render ---


	int window_id(CuiView *v) const;
	void clear_preedit(CuiView *v);
	void deactivate_ime(CuiView *v);
	void subviewport_prepare_frame();
	bool subviewport_input(CuiView *v, const Ref<InputEvent> &event);
	void clear_subviewport_slots(bool restore_state);
	void set_preedit(CuiView *v, const String &text, const Vector2i &sel);
	Vector2 caret_to_window_px(CuiView *v) const;
	void update_ime_after_frame(CuiView *v);
	Ref<Font> get_preedit_font();
	void draw_preedit(CuiView *v);
	float compute_scale(CuiView *v) const;
	void update_texture();
	bool ensure_pixel_buffer(int w, int h);
	void process(CuiView *v, double delta);
	void draw(CuiView *v);

	// --- input_and_helpers ---


	void gui_input(CuiView *v, const Ref<InputEvent> &event);
	void update_trackpad_phase();
	void reset_trackpad_phase(bool cancelled);
	void cancel_touches();
	void notification(CuiView *v, int what);
	void push_block(Block b);
	bool pop_block(Block b);
	bool ensure_image_entry(const Variant &source, const Dictionary &opts, ImageEntry *&out_entry);
	String text_field(int kind, const String &id, const Dictionary &opts, CuiView *v);
};

void flush_deferred_cui_teardowns();
int cui_end_frame_depth();
void cui_end_frame_depth_enter();
void cui_end_frame_depth_exit();
void defer_subviewport_slot_map(std::map<std::string, CuiView::Impl::SubViewportSlot> &slots);

} // namespace godot
