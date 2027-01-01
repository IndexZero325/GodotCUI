#pragma once

namespace godot {

class CuiView;

bool win_drag_attach(CuiView *v);
void win_drag_detach(CuiView *v);
bool win_drag_native_active(const CuiView *v);

} // namespace godot
