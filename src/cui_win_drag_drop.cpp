#include "cui_win_drag_drop.h"

#include "cui_view.h"
#include "cui_view_impl.h"

#ifdef _WIN32

#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <ole2.h>
#include <shellapi.h>

#include <godot_cpp/classes/display_server.hpp>
#include <godot_cpp/classes/viewport.hpp>
#include <godot_cpp/classes/window.hpp>
#include <godot_cpp/core/object.hpp>
#include <godot_cpp/variant/packed_string_array.hpp>
#include <godot_cpp/variant/string.hpp>
#include <godot_cpp/variant/transform2d.hpp>
#include <godot_cpp/variant/vector2.hpp>

#include <atomic>
#include <cstdint>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace godot {

namespace {

class FileDropTarget;

struct DragContext {
	HWND hwnd = nullptr;
	FileDropTarget *com_obj = nullptr;
	bool ole_balanced = false;
	bool native_registered = false;
	bool drag_has_files = false;
	std::unordered_set<uint64_t> view_ids;
};

std::unordered_map<uintptr_t, DragContext *> g_ctx;

Vector2 client_to_local(CuiView *v, const POINT &client_px) {
	Viewport *vp = v->get_viewport();
	Transform2D local_to_win = (vp ? vp->get_stretch_transform() : Transform2D()) * v->get_global_transform_with_canvas();
	Vector2 pt((float)client_px.x, (float)client_px.y);
	return local_to_win.affine_inverse().xform(pt);
}

CuiView *live_view_on_hwnd(uint64_t vid, HWND hwnd, Window **out_win = nullptr) {
	CuiView *v = Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
	if (!v || !v->is_inside_tree()) return nullptr;
	CuiView::Impl *im = v->get_internal_impl();
	if (!im || !im->ui) return nullptr;
	Window *w = v->get_window();
	if (!w || w->is_embedded()) return nullptr;
	DisplayServer *ds = DisplayServer::get_singleton();
	if (!ds) return nullptr;
	int64_t h = ds->window_get_native_handle(DisplayServer::WINDOW_HANDLE, w->get_window_id());
	if ((uintptr_t)h != (uintptr_t)hwnd) return nullptr;
	if (out_win) *out_win = w;
	return v;
}

PackedStringArray extract_drop_files(IDataObject *pDataObj) {
	PackedStringArray out;
	if (!pDataObj) return out;
	FORMATETC fe{ CF_HDROP, nullptr, DVASPECT_CONTENT, -1, TYMED_HGLOBAL };
	if (pDataObj->QueryGetData(&fe) != S_OK) return out;
	STGMEDIUM med{};
	if (pDataObj->GetData(&fe, &med) != S_OK) return out;
	if (med.tymed == TYMED_HGLOBAL && med.hGlobal) {
		HDROP hdrop = (HDROP)GlobalLock(med.hGlobal);
		if (hdrop) {
			UINT count = DragQueryFileW(hdrop, 0xFFFFFFFF, nullptr, 0);
			for (UINT i = 0; i < count; i++) {
				UINT len = DragQueryFileW(hdrop, i, nullptr, 0);
				if (len == 0) continue;
				std::vector<wchar_t> wbuf((size_t)len + 1, L'\0');
				UINT copied = DragQueryFileW(hdrop, i, wbuf.data(), len + 1);
				if (copied == 0) continue;
				int bytes = WideCharToMultiByte(CP_UTF8, 0, wbuf.data(), (int)copied, nullptr, 0, nullptr, nullptr);
				if (bytes <= 0) continue;
				std::string utf8((size_t)bytes, '\0');
				WideCharToMultiByte(CP_UTF8, 0, wbuf.data(), (int)copied, utf8.data(), bytes, nullptr, nullptr);
				String s = String::utf8(utf8.data(), bytes);
				if (s.begins_with("\\\\?\\")) s = s.substr(4);
				out.push_back(s);
			}
			GlobalUnlock(med.hGlobal);
		}
	}
	ReleaseStgMedium(&med);
	return out;
}

class FileDropTarget : public IDropTarget {
public:
	explicit FileDropTarget(HWND hwnd) : hwnd_(hwnd) {}

	HRESULT __stdcall QueryInterface(REFIID riid, void **ppvObject) override {
		if (!ppvObject) return E_POINTER;
		if (IsEqualIID(riid, IID_IUnknown) || IsEqualIID(riid, IID_IDropTarget)) {
			*ppvObject = static_cast<IDropTarget *>(this);
			AddRef();
			return S_OK;
		}
		*ppvObject = nullptr;
		return E_NOINTERFACE;
	}

	ULONG __stdcall AddRef() override {
		return refs_.fetch_add(1, std::memory_order_relaxed) + 1;
	}

	ULONG __stdcall Release() override {
		ULONG r = refs_.fetch_sub(1, std::memory_order_acq_rel) - 1;
		if (r == 0) delete this;
		return r;
	}

	HRESULT __stdcall DragEnter(IDataObject *pDataObj, DWORD, POINTL pt, DWORD *pdwEffect) override {
		uintptr_t key = (uintptr_t)hwnd_;
		auto it = g_ctx.find(key);
		if (it == g_ctx.end()) {
			if (pdwEffect) *pdwEffect = DROPEFFECT_NONE;
			return S_OK;
		}
		DragContext *ctx = it->second;
		FORMATETC fe{ CF_HDROP, nullptr, DVASPECT_CONTENT, -1, TYMED_HGLOBAL };
		ctx->drag_has_files = (pDataObj && pDataObj->QueryGetData(&fe) == S_OK);

		POINT cp{ pt.x, pt.y };
		ScreenToClient(hwnd_, &cp);
		std::vector<uint64_t> vids(ctx->view_ids.begin(), ctx->view_ids.end());
		for (uint64_t vid : vids) {
			CuiView *v = live_view_on_hwnd(vid, hwnd_);
			if (!v) continue;
			if (ctx->drag_has_files) v->set_file_hover(true, client_to_local(v, cp));
			else v->set_file_hover(false, Vector2());
		}
		if (pdwEffect) *pdwEffect = ctx->drag_has_files ? DROPEFFECT_COPY : DROPEFFECT_NONE;
		return S_OK;
	}

	HRESULT __stdcall DragOver(DWORD, POINTL pt, DWORD *pdwEffect) override {
		uintptr_t key = (uintptr_t)hwnd_;
		auto it = g_ctx.find(key);
		if (it == g_ctx.end()) {
			if (pdwEffect) *pdwEffect = DROPEFFECT_NONE;
			return S_OK;
		}
		DragContext *ctx = it->second;
		POINT cp{ pt.x, pt.y };
		ScreenToClient(hwnd_, &cp);
		std::vector<uint64_t> vids(ctx->view_ids.begin(), ctx->view_ids.end());
		for (uint64_t vid : vids) {
			CuiView *v = live_view_on_hwnd(vid, hwnd_);
			if (!v) continue;
			if (ctx->drag_has_files) v->set_file_hover(true, client_to_local(v, cp));
			else v->set_file_hover(false, Vector2());
		}
		if (pdwEffect) *pdwEffect = ctx->drag_has_files ? DROPEFFECT_COPY : DROPEFFECT_NONE;
		return S_OK;
	}

	HRESULT __stdcall DragLeave() override {
		uintptr_t key = (uintptr_t)hwnd_;
		auto it = g_ctx.find(key);
		if (it == g_ctx.end()) return S_OK;
		DragContext *ctx = it->second;
		ctx->drag_has_files = false;
		std::vector<uint64_t> vids(ctx->view_ids.begin(), ctx->view_ids.end());
		for (uint64_t vid : vids) {
			CuiView *v = live_view_on_hwnd(vid, hwnd_);
			if (v) v->set_file_hover(false, Vector2());
		}
		return S_OK;
	}

	HRESULT __stdcall Drop(IDataObject *pDataObj, DWORD, POINTL pt, DWORD *pdwEffect) override {
		uintptr_t key = (uintptr_t)hwnd_;
		auto it = g_ctx.find(key);
		if (it == g_ctx.end()) {
			if (pdwEffect) *pdwEffect = DROPEFFECT_NONE;
			return S_OK;
		}
		DragContext *ctx = it->second;

		PackedStringArray files = extract_drop_files(pDataObj);
		POINT cp{ pt.x, pt.y };
		ScreenToClient(hwnd_, &cp);

		std::vector<uint64_t> vids_to_clear(ctx->view_ids.begin(), ctx->view_ids.end());
		Window *win = nullptr;
		for (uint64_t vid : vids_to_clear) {
			CuiView *v = live_view_on_hwnd(vid, hwnd_, win ? nullptr : &win);
			if (!v) continue;
			Vector2 lp = client_to_local(v, cp);
			v->get_internal_impl()->drop_pos_override = lp;
			v->get_internal_impl()->drop_pos_override_valid = true;
		}

		bool has_effect = ctx->drag_has_files && !files.is_empty() && win != nullptr;
		ctx->drag_has_files = false;

		if (has_effect) {
			win->emit_signal("files_dropped", files);
		}

		// Signal handlers may free views, detach contexts or drop into CUI. Only
		// touch stack ids and freshly looked-up live objects from here on.
		for (uint64_t vid : vids_to_clear) {
			CuiView *cv = Object::cast_to<CuiView>(ObjectDB::get_instance(vid));
			if (cv && cv->get_internal_impl()) {
				cv->get_internal_impl()->drop_pos_override_valid = false;
				cv->set_file_hover(false, Vector2());
			}
		}

		if (pdwEffect) *pdwEffect = has_effect ? DROPEFFECT_COPY : DROPEFFECT_NONE;
		return S_OK;
	}

private:
	HWND hwnd_;
	std::atomic<ULONG> refs_{ 1 };
};

} // namespace

bool win_drag_attach(CuiView *v) {
	if (!v) return false;
	CuiView::Impl *im = v->get_internal_impl();
	if (!im) return false;
	Window *w = v->get_window();
	if (!w || w->is_embedded()) return false;
	DisplayServer *ds = DisplayServer::get_singleton();
	if (!ds) return false;
	int64_t h = ds->window_get_native_handle(DisplayServer::WINDOW_HANDLE, w->get_window_id());
	uintptr_t hwnd_val = (uintptr_t)h;
	if (hwnd_val == 0) return false;
	HWND hwnd = (HWND)hwnd_val;

	if (im->native_drop_hwnd == hwnd_val) {
		auto it = g_ctx.find(hwnd_val);
		if (it != g_ctx.end()) {
			it->second->view_ids.insert(v->get_instance_id());
			return it->second->native_registered;
		}
		im->native_drop_hwnd = 0;
	} else if (im->native_drop_hwnd != 0) {
		win_drag_detach(v);
	}

	auto it = g_ctx.find(hwnd_val);
	DragContext *ctx = nullptr;
	if (it != g_ctx.end()) {
		ctx = it->second;
	} else {
		ctx = new DragContext();
		ctx->hwnd = hwnd;
		HRESULT hr = OleInitialize(nullptr);
		ctx->ole_balanced = (hr == S_OK || hr == S_FALSE);
		ctx->com_obj = new FileDropTarget(hwnd);
		RevokeDragDrop(hwnd);
		HRESULT reg = RegisterDragDrop(hwnd, ctx->com_obj);
		if (reg != S_OK) {
			ctx->com_obj->Release();
			ctx->com_obj = nullptr;
			ctx->native_registered = false;
			DragAcceptFiles(hwnd, TRUE);
		} else {
			ctx->native_registered = true;
		}
		g_ctx[hwnd_val] = ctx;
	}
	ctx->view_ids.insert(v->get_instance_id());
	im->native_drop_hwnd = hwnd_val;
	return ctx->native_registered;
}

void win_drag_detach(CuiView *v) {
	if (!v || !v->get_internal_impl()) return;
	CuiView::Impl *im = v->get_internal_impl();
	im->drop_pos_override_valid = false;
	if (im->native_drop_hwnd == 0) return;
	uintptr_t hwnd_val = im->native_drop_hwnd;
	im->native_drop_hwnd = 0;
	HWND hwnd = (HWND)hwnd_val;

	auto it = g_ctx.find(hwnd_val);
	if (it == g_ctx.end()) return;
	DragContext *ctx = it->second;
	ctx->view_ids.erase(v->get_instance_id());
	if (ctx->view_ids.empty()) {
		if (IsWindow(hwnd) && ctx->native_registered) RevokeDragDrop(hwnd);
		if (ctx->com_obj) {
			ctx->com_obj->Release();
			ctx->com_obj = nullptr;
		}
		if (ctx->ole_balanced) OleUninitialize();
		g_ctx.erase(it);
		delete ctx;
		if (IsWindow(hwnd)) DragAcceptFiles(hwnd, TRUE);
	}
}

bool win_drag_native_active(const CuiView *v) {
	if (!v || !v->get_internal_impl()) return false;
	uintptr_t hwnd_val = v->get_internal_impl()->native_drop_hwnd;
	if (hwnd_val == 0) return false;
	auto it = g_ctx.find(hwnd_val);
	return it != g_ctx.end() && it->second->native_registered && it->second->com_obj != nullptr;
}

} // namespace godot

#else

namespace godot {

bool win_drag_attach(CuiView *v) {
	(void)v;
	return false;
}

void win_drag_detach(CuiView *v) {
	(void)v;
}

bool win_drag_native_active(const CuiView *v) {
	(void)v;
	return false;
}

} // namespace godot

#endif
