#include "cui_view_impl.h"

namespace godot {

Array CuiView::get_accessibility_snapshot() const {
	Array out;
	if (!impl_ || !impl_->ui) return out;
	int n = cui_semantics_count(impl_->ui);
	for (int i = 0; i < n; i++) {
		const cui_semantics_node *sn = cui_semantics_at(impl_->ui, i);
		if (!sn) continue;
		String rname = "unknown";
		if (sn->role == CUI_ROLE_BUTTON) rname = "button";
		else if (sn->role == CUI_ROLE_CHECKBOX) rname = "checkbox";
		else if (sn->role == CUI_ROLE_TEXT_FIELD) rname = "text_field";
		Dictionary d;
		d["id"] = (int64_t)(uint32_t)sn->id;
		d["role"] = rname;
		d["role_id"] = (int)sn->role;
		d["state"] = (int64_t)sn->state;
		d["name"] = sn->name ? String::utf8(sn->name) : String();
		d["value"] = sn->value ? String::utf8(sn->value) : String();
		d["rect"] = Rect2(sn->bounds.x, sn->bounds.y, sn->bounds.w, sn->bounds.h);
		out.push_back(d);
	}
	return out;
}

void CuiView::_on_cui_a11y_action(const Variant &data, int action, int64_t cui_id) {
	if (cui_id <= 0 || cui_id > 0xFFFFFFFFLL) return;
	int act = action;
	uint32_t cid = (uint32_t)cui_id;
	if ((act == DisplayServer::ACTION_FOCUS || act == DisplayServer::ACTION_CLICK) && impl_ && impl_->ui) {
		cui_focus_id(impl_->ui, cid);
		impl_->dirty = true;
	}
	emit_signal("accessibility_action", (int64_t)cid, (int64_t)act, data);
}

void CuiView::Impl::free_all_accessibility_elements() {
		DisplayServer *ds = DisplayServer::get_singleton();
		if (ds) {
			for (auto &kv : a11y_map) {
				if (kv.second.rid.is_valid()) ds->call_deferred("accessibility_free_element", kv.second.rid);
			}
			for (const RID &r : a11y_pending_free) {
				if (r.is_valid()) ds->call_deferred("accessibility_free_element", r);
			}
		}
		a11y_map.clear();
		a11y_pending_free.clear();
	}

void CuiView::Impl::flush_pending_accessibility_free() {
		if (a11y_pending_free.empty()) return;
		DisplayServer *ds = DisplayServer::get_singleton();
		if (ds) {
			for (const RID &r : a11y_pending_free) {
				if (r.is_valid()) ds->call_deferred("accessibility_free_element", r);
			}
		}
		a11y_pending_free.clear();
	}

void CuiView::Impl::sync_accessibility_in_notification(CuiView *v) {
		if (!accessibility_enabled || !ui || !v) return;
		DisplayServer *ds = DisplayServer::get_singleton();
		if (!ds) return;
		// Parent under CuiView's own element so Godot pushes fresh children on its updates.
		RID root_rid = v->get_accessibility_element();
		if (!root_rid.is_valid() || !ds->accessibility_has_element(root_rid)) return;

		struct A11yItem {
			uint32_t id;
			DisplayServer::AccessibilityRole role;
			uint32_t state;
			String name;
			String value;
			bool has_value;
			Rect2 bounds;
		};
		std::vector<A11yItem> items;
		Viewport *vp = v->get_viewport();
		Transform2D local_to_win = (vp ? vp->get_stretch_transform() : Transform2D()) * v->get_global_transform_with_canvas();

		int count = cui_semantics_count(ui);
		items.reserve((size_t)std::max(0, count));
		for (int i = 0; i < count; i++) {
			const cui_semantics_node *sn = cui_semantics_at(ui, i);
			if (!sn) continue;
			DisplayServer::AccessibilityRole role;
			if (sn->role == CUI_ROLE_BUTTON) role = DisplayServer::ROLE_BUTTON;
			else if (sn->role == CUI_ROLE_CHECKBOX) role = DisplayServer::ROLE_CHECK_BOX;
			else if (sn->role == CUI_ROLE_TEXT_FIELD) {
				role = (sn->state & CUI_STATE_MULTILINE) ? DisplayServer::ROLE_MULTILINE_TEXT_FIELD : DisplayServer::ROLE_TEXT_FIELD;
			} else {
				continue;
			}
			A11yItem it;
			it.id = (uint32_t)sn->id;
			it.role = role;
			it.state = sn->state;
			it.name = sn->name ? String::utf8(sn->name) : String();
			it.has_value = (sn->value != nullptr) && (role == DisplayServer::ROLE_TEXT_FIELD || role == DisplayServer::ROLE_MULTILINE_TEXT_FIELD) && !(sn->state & CUI_STATE_PASSWORD);
			it.value = it.has_value ? String::utf8(sn->value) : String();
			Vector2 tl = local_to_win.xform(Vector2(sn->bounds.x, sn->bounds.y));
			Vector2 br = local_to_win.xform(Vector2(sn->bounds.x + sn->bounds.w, sn->bounds.y + sn->bounds.h));
			Vector2 mn = Vector2(std::min(tl.x, br.x), std::min(tl.y, br.y));
			Vector2 mx = Vector2(std::max(tl.x, br.x), std::max(tl.y, br.y));
			it.bounds = Rect2(mn, mx - mn);
			items.push_back(it);
		}

		auto set_flags = [&](const RID &r, uint32_t st) {
			ds->accessibility_update_set_flag(r, DisplayServer::FLAG_DISABLED, (st & CUI_STATE_DISABLED) != 0);
			ds->accessibility_update_set_flag(r, DisplayServer::FLAG_BUSY, (st & CUI_STATE_BUSY) != 0);
			ds->accessibility_update_set_flag(r, DisplayServer::FLAG_READONLY, (st & CUI_STATE_READ_ONLY) != 0);
			ds->accessibility_update_set_flag(r, DisplayServer::FLAG_HIDDEN, (st & CUI_STATE_OFFSCREEN) != 0);
		};

		std::unordered_set<uint32_t> seen;
		seen.reserve(items.size() * 2 + 1);
		// Push full state every batch: AccessKit recreates blank nodes during update.
		for (const A11yItem &it : items) {
			seen.insert(it.id);
			auto mit = a11y_map.find(it.id);
			if (mit != a11y_map.end() && !mit->second.rid.is_valid()) {
				a11y_map.erase(mit);
				mit = a11y_map.end();
			}
			RID r;
			if (mit == a11y_map.end()) {
				r = ds->accessibility_create_sub_element(root_rid, it.role, -1);
				if (!r.is_valid()) continue;
				A11yElementCache nc;
				nc.rid = r;
				mit = a11y_map.emplace(it.id, std::move(nc)).first;
			} else {
				r = mit->second.rid;
			}
			A11yElementCache &c = mit->second;
			const bool text_role = (it.role == DisplayServer::ROLE_TEXT_FIELD || it.role == DisplayServer::ROLE_MULTILINE_TEXT_FIELD);
			ds->accessibility_update_set_role(r, it.role);
			ds->accessibility_update_set_name(r, it.name);
			if (text_role) {
				String vstr = it.has_value ? it.value : String();
				ds->accessibility_update_set_value(r, vstr);
				c.value = vstr;
				c.value_valid = it.has_value;
			} else if (c.value_valid) {
				ds->accessibility_update_set_value(r, String());
				c.value = String();
				c.value_valid = false;
			}
			ds->accessibility_update_set_bounds(r, it.bounds);
			set_flags(r, it.state);
			if (it.role == DisplayServer::ROLE_CHECK_BOX) {
				ds->accessibility_update_set_checked(r, (it.state & CUI_STATE_CHECKED) != 0);
			}
			ds->accessibility_update_add_action(r, DisplayServer::ACTION_CLICK, Callable(v, "_on_cui_a11y_action").bind((int)DisplayServer::ACTION_CLICK, (int64_t)it.id));
			ds->accessibility_update_add_action(r, DisplayServer::ACTION_FOCUS, Callable(v, "_on_cui_a11y_action").bind((int)DisplayServer::ACTION_FOCUS, (int64_t)it.id));

			c.role = (int)it.role;
			c.state = it.state;
			c.name = it.name;
			c.bounds = it.bounds;
		}

		for (auto it = a11y_map.begin(); it != a11y_map.end();) {
			if (seen.find(it->first) == seen.end()) {
				if (it->second.rid.is_valid()) a11y_pending_free.push_back(it->second.rid);
				it = a11y_map.erase(it);
			} else {
				++it;
			}
		}
	}

} // namespace godot
