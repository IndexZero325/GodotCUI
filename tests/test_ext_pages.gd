extends SceneTree
# Full-coverage test for extended CUI components: verifies every canonical CUI
# component method is registered and mapped to a doc page, and visits EVERY
# page (original + extended) for several real rendered frames checking preview
# execution and texture validity. Run with --quit-after 20000 as safety cap.

const EXPECTED_CANONICAL := [
	"accordion_begin", "accordion_end", "activity_rings", "agent_plan", "agent_status", "alert", "api_explorer", "aspect_picker",
	"avatar", "avatar_group", "avatar_upload", "banner", "bar_chart", "bar_list", "blame", "board_activated",
	"board_begin", "board_end", "board_item_begin", "board_item_deleted", "board_item_end", "board_label_changed", "board_link", "board_link_created",
	"board_link_dropped", "board_link_removed", "board_menu_begin", "board_menu_end", "board_selected", "breadcrumb", "button_group_begin", "button_group_end",
	"calendar_heatmap", "candlestick", "canvas", "canvas_controls", "card_begin", "card_end", "card_stack_begin", "card_stack_end",
	"card_stack_item_begin", "card_stack_item_end", "carousel_begin", "carousel_end", "carousel_slide_begin", "carousel_slide_end", "chat_composer", "chat_divider",
	"chat_message", "checklist", "chip", "citation", "code_block", "code_editor", "code_editor_find", "code_editor_goto",
	"code_editor_select", "color_picker", "command_palette", "command_palette_query", "comment", "commit_graph", "confirm_button", "confirm_popover",
	"context_menu_begin", "context_menu_end", "context_meter", "control_tile", "copy_button", "countdown", "counter", "coverage",
	"cron_describe", "cron_next", "cropper", "curve_editor", "curve_eval", "data_grid_begin", "data_grid_cell", "data_grid_cell_edit",
	"data_grid_cell_text", "data_grid_edit", "data_grid_end", "data_grid_row", "date_from_days", "date_range_picker", "date_to_days", "date_today",
	"dialog_begin", "dialog_end", "dialog_footer_begin", "dialog_footer_end", "diff_compute", "diff_view", "diff_view_rows", "diff_words",
	"doc_tabs", "dock_begin", "dock_end", "dock_item", "dock_load", "dock_panel_begin", "dock_panel_end", "dock_save",
	"dock_separator", "dockspace_begin", "dockspace_end", "donut_chart", "dot_chart", "dot_display", "draw_arc", "draw_circle",
	"draw_emoji", "draw_icon", "draw_image", "draw_line", "draw_polygon", "draw_polyline", "draw_rect", "draw_rect_border",
	"draw_rect_gradient", "draw_shadow", "draw_text", "empty_state", "event_track", "expandable_card_begin", "expandable_card_end", "expandable_text",
	"fader", "feature_flags", "file_browser", "file_picker", "filter_bar", "flame_graph", "flame_sort", "flame_span_rect",
	"flyout_mark", "format_bar", "fs_list", "funnel", "gantt", "gauge", "gradient_editor", "gradient_eval",
	"gradient_slider", "gradient_text", "graph_view", "heatmap", "hex_view", "hex_view_goto", "histogram_slider", "hold_button",
	"hover_card_begin", "hover_card_end", "http_method_name", "http_reason", "icon", "image_compare", "inline_edit", "inspector_begin",
	"inspector_end", "inspector_group", "json_view", "json_view_selected_path", "json_view_selected_value", "kanban_begin", "kanban_card_begin", "kanban_card_end",
	"kanban_column_begin", "kanban_column_end", "kanban_end", "kbd", "keymap", "knob", "kv_editor", "level_meter",
	"line_chart", "list_item", "live_cursors", "loader", "log_append", "log_append_text", "log_appendv", "log_clear",
	"log_get", "log_init", "log_view", "markdown", "markdown_apply_task", "menu_bar_begin", "menu_bar_end", "menu_bar_menu_begin",
	"menu_bar_menu_end", "menu_begin", "menu_end", "menu_item", "menu_label", "menu_separator", "meter", "metric",
	"model_picker", "money_input", "month_calendar", "multi_select", "nav_item", "nav_section", "node_begin", "node_content_begin",
	"node_content_end", "node_deleted", "node_editor_begin", "node_editor_end", "node_end", "node_input", "node_link", "node_link_created",
	"node_link_removed", "node_output", "now_playing", "number", "number_roll", "option_action", "otp_input", "pagination",
	"palette_strip", "password_strength", "path_bar", "path_bar_menu_begin", "path_bar_menu_end", "path_has_extension", "pattern_meter", "pipeline",
	"pop_clip", "popover_begin", "popover_close", "popover_end", "popover_is_open", "popover_open", "popover_toggle", "presence",
	"presence_pill", "problems", "progress_ring", "prompt_suggestions", "prop_bool", "prop_color", "prop_enum", "prop_float",
	"prop_int", "prop_text", "prop_vec", "push_clip", "query_builder", "query_match", "query_op_name", "query_text",
	"radar_chart", "radial_gauge", "radio", "radio_cards", "radio_group", "range_calendar", "range_slider", "rating",
	"ratio_slider", "reactions", "readout", "reasoning_begin", "reasoning_end", "regex_search", "regex_tester", "reorder_begin",
	"reorder_end", "reorder_item_begin", "reorder_item_end", "request_bar", "response_actions", "response_status", "result_card", "rich_editor",
	"ruler_slider", "sankey", "scatter_chart", "schedule_picker", "scroll_reveal", "scroll_to", "scrub", "seed_field",
	"segmented", "selection_bar", "selection_ring", "sheet_begin", "sheet_end", "shimmer_text", "shortcut", "shortcut_label",
	"shortcut_recorder", "skeleton", "skeleton_group_begin", "skeleton_group_end", "source_list", "sparkline", "speed_dial", "spinner",
	"split_bar", "split_begin", "split_button", "split_end", "split_next", "spotlight_begin", "spotlight_end", "stack_trace",
	"status_bar_begin", "status_bar_end", "status_bar_item", "status_bar_progress", "status_bar_spacer", "status_bar_text", "status_button", "status_spinner",
	"status_tag", "step_slider", "stepper", "swipe_item_begin", "swipe_item_end", "tab_bar", "table_begin", "table_cell",
	"table_cell_text", "table_cell_textf", "table_end", "table_group_row", "table_reveal_row", "table_row", "tabs", "tag_input",
	"test_explorer", "text_reveal", "textf", "theme_switcher", "theme_toggle", "ticker", "time_dial", "time_histogram",
	"time_picker", "timeline_editor", "timeline_item", "toast", "toast_action_clicked", "toast_dismiss", "toc", "toc_anchor",
	"toggle_group", "tool_call", "toolbar_begin", "toolbar_button", "toolbar_cycle", "toolbar_end", "toolbar_group_begin", "toolbar_group_end",
	"toolbar_primary", "toolbar_radio", "toolbar_separator", "toolbar_spacer", "tooltip", "tour", "trace_sort", "trace_span_rect",
	"trace_view", "tree_begin", "tree_cell", "tree_clicked", "tree_end", "tree_move", "tree_sort", "tree_table_begin",
	"tree_table_depth", "tree_table_end", "tree_table_menu_begin", "tree_table_menu_end", "tree_table_name", "tree_table_row", "treemap", "typewriter",
	"typing_indicator", "uptime", "url_params", "url_set_params", "user_menu_begin", "user_menu_end", "veil_begin", "veil_end",
	"virtual_list_begin", "virtual_list_end", "voice_note", "voice_orb", "voice_resample", "voice_session", "voice_wave", "waffle",
	"waterfall", "waveform", "week_calendar", "wheel_picker", "word_rotate",
]

var failures: Array = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func expect(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		print("  FAIL - " + msg)
		failures.append(msg)

func wait_frames(n: int) -> void:
	for i in n:
		await process_frame

func _run() -> void:
	var inst = load("res://demo/main.tscn").instantiate()
	root.add_child(inst)
	await wait_frames(30)

	var ext_methods: PackedStringArray = inst.get_cui_methods()
	print("registered ext methods: ", ext_methods.size())
	expect(ext_methods.size() >= 405, "registered extended methods >= 405 (%d)" % ext_methods.size())
	var missing_reg := []
	var missing_map := []
	for m in EXPECTED_CANONICAL:
		if not ext_methods.has(m):
			missing_reg.append(m)
		if str(inst.get_method_page(m)) == "":
			missing_map.append(m)
	expect(missing_reg.is_empty(), "all %d canonical methods registered (missing=%d)" % [EXPECTED_CANONICAL.size(), missing_reg.size()])
	if not missing_reg.is_empty():
		print("missing registered sample: ", missing_reg.slice(0, 15))
	expect(missing_map.is_empty(), "all canonical methods mapped to doc pages (missing=%d)" % missing_map.size())
	if not missing_map.is_empty():
		print("missing map sample: ", missing_map.slice(0, 15))

	var ids: PackedStringArray = inst.get_page_ids()
	expect(ids.size() >= 329 and ids[0] == "overview", "total pages >= 329 (%d)" % ids.size())
	var seen := {}
	var unique_ok := true
	for pid in ids:
		if seen.has(pid): unique_ok = false
		seen[pid] = true
	expect(unique_ok, "all page ids unique")

	# Visit every page and render 3 real frames per page, alternating dark theme periodically.
	var t0 := Time.get_ticks_msec()
	var rendered_pages := 0
	for i in ids.size():
		var pid := str(ids[i])
		if i > 0 and i % 40 == 0:
			inst.dark_mode = not inst.dark_mode
		inst.go_to_page(pid)
		var before := int(inst.page_render_counts.get(pid, 0))
		inst.request_frame()
		await process_frame
		inst.request_frame()
		await wait_frames(2)
		var pst: Dictionary = inst.get_stats()
		if inst.current_page == pid and (pid == "overview" or int(inst.page_render_counts.get(pid, 0)) >= before + 2) and bool(pst["texture_valid"]) and int(pst["draw_calls"]) > 0:
			rendered_pages += 1
		else:
			expect(false, "page '%s' navigated and rendered preview frames" % pid)
	inst.go_to_page("overview")
	await wait_frames(6)
	var st: Dictionary = inst.get_stats()
	expect(rendered_pages == ids.size(), "every page (%d/%d) navigated and rendered preview" % [rendered_pages, ids.size()])
	expect(bool(st["texture_valid"]) and int(st["draw_calls"]) > 0, "final overview frame has valid texture and draw calls")
	print("== ext pages test: %d checks, %d failures, visited %d pages in %d ms ==" % [checks, failures.size(), ids.size(), Time.get_ticks_msec() - t0])
	quit(0 if failures.is_empty() else 1)
