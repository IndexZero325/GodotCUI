#include "cui_view_impl.h"
#include "cui_win_drag_drop.h"

namespace godot {

PackedStringArray CuiView::dropzone(const String &id, const Dictionary &opts) {
	if (!impl_ || !impl_->ui || !impl_->building) return PackedStringArray();
	cui_dropzone_opts o;
	std::memset(&o, 0, sizeof o);
	o.title = opt_utf8(opts, "title", impl_->strings, nullptr);
	o.description = opt_utf8(opts, "description", impl_->strings, nullptr);
	o.icon = icon_opt(opts, "icon", impl_->strings);
	if (has_key(opts, "accept")) o.accept = opt_utf8(opts, "accept", impl_->strings, nullptr);
	o.height = opt_float(opts, "height", 0.0f);
	if (has_key(opts, "width")) parse_size(get_val(opts, "width"), &o.width);
	o.compact = opt_bool(opts, "compact", false);

	int ret = cui_dropzone_ex(impl_->ui, impl_->strings.intern(id), &o);
	PackedStringArray out;
	if (ret > 0) {
		for (int i = 0; i < ret; i++) {
			const char *p = cui_dropped_file(impl_->ui, i);
			if (p) out.push_back(String::utf8(p));
		}
		if (!out.is_empty()) emit_signal("dropzone_files_dropped", id, out);
		return out;
	}
	if (ret == -1) {
		bool open_dlg = opt_bool(opts, "open_on_click", false);
		Dictionary dlg_opts;
		if (has_key(opts, "dialog_opts")) {
			Variant dv = get_val(opts, "dialog_opts");
			if (dv.get_type() == Variant::DICTIONARY) dlg_opts = dv;
		}
		if (!dlg_opts.has("filters")) {
			PackedStringArray filters;
			if (has_key(opts, "accept")) {
				Variant av = get_val(opts, "accept");
				if (av.get_type() == Variant::STRING || av.get_type() == Variant::STRING_NAME) {
					PackedStringArray parts = String(av).split(";", false);
					for (int i = 0; i < parts.size(); i++) {
						String ext = parts[i].strip_edges();
						if (!ext.is_empty()) filters.push_back("*." + ext);
					}
				}
			}
			if (!filters.is_empty()) dlg_opts["filters"] = filters;
		}
		if (!dlg_opts.has("mode")) dlg_opts["mode"] = String("open_files");
		if (!dlg_opts.has("tag")) dlg_opts["tag"] = id;
		if (open_dlg) call_deferred("open_file_dialog", dlg_opts);
		emit_signal("dropzone_clicked", id);
	}
	return out;
}

void CuiView::drop_files(const PackedStringArray &paths, const Vector2 &local_pos) {
	if (!impl_ || !impl_->ui || paths.is_empty()) return;
	std::vector<CharString> cs;
	cs.reserve((size_t)paths.size());
	for (int i = 0; i < paths.size(); i++) cs.emplace_back(paths[i].utf8());
	std::vector<const char *> ptrs;
	ptrs.reserve(cs.size());
	for (size_t i = 0; i < cs.size(); i++) ptrs.push_back(cs[i].get_data());
	cui_input_file_drop(impl_->ui, ptrs.data(), (int)ptrs.size(), local_pos.x, local_pos.y);
	impl_->dirty = true;
}

void CuiView::set_file_hover(bool hovering, const Vector2 &local_pos) {
	if (!impl_ || !impl_->ui) return;
	cui_input_file_hover(impl_->ui, hovering, local_pos.x, local_pos.y);
	impl_->dirty = true;
}

bool CuiView::has_native_file_drag() const {
	return win_drag_native_active(this);
}

bool CuiView::is_file_drag_hovering() const {
	return (impl_ && impl_->ui) ? cui_file_drag_active(impl_->ui) : false;
}

void CuiView::_on_window_files_dropped(const PackedStringArray &paths) {
	if (!impl_ || !impl_->ui) return;
	Vector2 lp = get_local_mouse_position();
	if (impl_->drop_pos_override_valid) {
		lp = impl_->drop_pos_override;
		impl_->drop_pos_override_valid = false;
	}
	drop_files(paths, lp);
	emit_signal("files_dropped", paths);
}

bool CuiView::open_file_dialog(const Dictionary &opts) {
	if (impl_ && impl_->building) {
		Dictionary c = opts.duplicate();
		call_deferred("open_file_dialog", c);
		return true;
	}
	String tag;
	if (has_key(opts, "tag")) {
		Variant tv = get_val(opts, "tag");
		if (tv.get_type() == Variant::STRING || tv.get_type() == Variant::STRING_NAME) tag = tv;
	}
	DisplayServer *ds = DisplayServer::get_singleton();
	if (!ds || !ds->has_feature(DisplayServer::FEATURE_NATIVE_DIALOG_FILE)) {
		emit_signal("file_dialog_error", tag);
		return false;
	}

	String title, cur_dir, fname;
	if (has_key(opts, "title")) title = get_val(opts, "title");
	if (has_key(opts, "current_directory")) cur_dir = get_val(opts, "current_directory");
	if (has_key(opts, "filename")) fname = get_val(opts, "filename");
	bool show_hidden = opt_bool(opts, "show_hidden", false);
	PackedStringArray filters;
	if (has_key(opts, "filters")) {
		Variant fv = get_val(opts, "filters");
		if (fv.get_type() == Variant::PACKED_STRING_ARRAY) {
			filters = fv;
		} else if (fv.get_type() == Variant::ARRAY) {
			Array arr = fv;
			for (int i = 0; i < arr.size(); i++) filters.push_back(String(arr[i]));
		}
	}
	int mode = DisplayServer::FILE_DIALOG_MODE_OPEN_FILE;
	if (has_key(opts, "mode")) {
		Variant mv = get_val(opts, "mode");
		if (mv.get_type() == Variant::STRING || mv.get_type() == Variant::STRING_NAME) {
			String ms = String(mv).to_lower();
			if (ms == "open_files") mode = DisplayServer::FILE_DIALOG_MODE_OPEN_FILES;
			else if (ms == "open_dir") mode = DisplayServer::FILE_DIALOG_MODE_OPEN_DIR;
			else if (ms == "open_any") mode = DisplayServer::FILE_DIALOG_MODE_OPEN_ANY;
			else if (ms == "save_file") mode = DisplayServer::FILE_DIALOG_MODE_SAVE_FILE;
			else mode = DisplayServer::FILE_DIALOG_MODE_OPEN_FILE;
		} else if (mv.get_type() == Variant::INT || mv.get_type() == Variant::FLOAT) {
			mode = parse_enum_int(mv, DisplayServer::FILE_DIALOG_MODE_OPEN_FILE, 0, 4);
		}
	}
	int32_t parent_wid = get_window() ? get_window()->get_window_id() : 0;
	Callable cb = Callable(this, "_on_native_file_dialog_result").bind(tag);
	Error err = ds->file_dialog_show(title, cur_dir, fname, show_hidden, (DisplayServer::FileDialogMode)mode, filters, cb, parent_wid);
	if (err != OK) {
		emit_signal("file_dialog_error", tag);
		return false;
	}
	return true;
}

void CuiView::_on_native_file_dialog_result(bool ok, PackedStringArray files, int64_t index, const String &tag) {
	(void)index;
	emit_signal("file_dialog_result", ok, files, tag);
}

} // namespace godot
