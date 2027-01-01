#include "cui_view_impl.h"

#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/typed_array.hpp>

namespace godot {

PackedByteArray CuiView::Impl::read_file_bytes(const String &path) const {
		PackedByteArray out;
		Ref<FileAccess> f = FileAccess::open(path, FileAccess::READ);
		if (f.is_null()) return out;
		uint64_t len = f->get_length();
		if (len == 0 || len > 64ull * 1024ull * 1024ull) return out;
		out = f->get_buffer((int64_t)len);
		return out;
	}

void CuiView::Impl::add_cjk_fallback(cui_font f, bool bold) {
		if (bold) {
			cui_font_add_fallback(ui, CUI_FONT_MEDIUM, f);
			cui_font_add_fallback(ui, CUI_FONT_DISPLAY, f);
		} else {
			cui_font_add_fallback(ui, CUI_FONT_BODY, f);
			cui_font_add_fallback(ui, CUI_FONT_MEDIUM, f);
			cui_font_add_fallback(ui, CUI_FONT_DISPLAY, f);
			cui_font_add_fallback(ui, CUI_FONT_MONO, f);
		}
	}

void CuiView::Impl::load_fonts() {
		cjk_font_bytes.clear();
		cjk_bold_font_bytes.clear();
		font_info.clear();
		auto append_info = [&](const std::string &part) {
			if (!font_info.empty()) font_info += ";";
			font_info += part;
		};
		if (!cjk_bold_font_path.is_empty()) {
			PackedByteArray bytes = read_file_bytes(cjk_bold_font_path);
			if (bytes.size() > 12) {
				cjk_bold_font_bytes.assign(bytes.ptr(), bytes.ptr() + bytes.size());
				cui_font f = cui_font_load_memory(ui, cjk_bold_font_bytes.data(), cjk_bold_font_bytes.size(), false);
				if (f >= 0) {
					add_cjk_fallback(f, true);
					append_info("bold:" + to_std(cjk_bold_font_path));
				} else {
					cjk_bold_font_bytes.clear();
					WARN_PRINT(String("CuiView: failed to parse bold font: ") + cjk_bold_font_path);
				}
			} else {
				WARN_PRINT(String("CuiView: bold font file is missing, empty or larger than 64 MiB: ") + cjk_bold_font_path);
			}
		}
		if (!cjk_font_path.is_empty()) {
			PackedByteArray bytes = read_file_bytes(cjk_font_path);
			if (bytes.size() > 12) {
				cjk_font_bytes.assign(bytes.ptr(), bytes.ptr() + bytes.size());
				cui_font f = cui_font_load_memory(ui, cjk_font_bytes.data(), cjk_font_bytes.size(), false);
				if (f >= 0) {
					add_cjk_fallback(f, false);
					append_info("regular:" + to_std(cjk_font_path));
				} else {
					cjk_font_bytes.clear();
					WARN_PRINT(String("CuiView: failed to parse font: ") + cjk_font_path);
				}
			} else {
				WARN_PRINT(String("CuiView: font file is missing, empty or larger than 64 MiB: ") + cjk_font_path);
			}
		}
		if (cjk_font_bytes.empty() && load_system_cjk) {
			cui_font f = cui_font_add_system_fallback(ui);
			if (f >= 0) append_info("system-cjk");
			else append_info("no-system-cjk");
		}
		if (font_info.empty()) font_info = "builtin-latin";
		if (load_emoji && !ensure_emoji_font()) {
			cui_emoji_font_load_system(ui);
		}
	}

Ref<TextServer> CuiView::Impl::ensure_text_server() {
		if (text_server.is_null()) {
			TextServerManager *tsm = TextServerManager::get_singleton();
			if (tsm) text_server = tsm->get_primary_interface();
		}
		return text_server;
	}

bool CuiView::Impl::get_godot_font_bridge(const void *data, size_t size, GodotFontBridge &out) {
		auto it = godot_font_map.find(data);
		if (it != godot_font_map.end()) {
			if (it->second.rid.is_valid() && it->second.font.is_valid()) {
				out = it->second;
				return true;
			}
			return false;
		}
		if (!data || size < 12 || size > 64ull * 1024ull * 1024ull) return false;
		Ref<TextServer> ts = ensure_text_server();
		if (ts.is_null()) return false;

		PackedByteArray bytes;
		bytes.resize((int64_t)size);
		std::memcpy(bytes.ptrw(), data, size);
		Ref<FontFile> ff;
		ff.instantiate();
		ff->set_multichannel_signed_distance_field(false);
		ff->set_antialiasing(TextServer::FONT_ANTIALIASING_GRAY);
		ff->set_hinting(TextServer::HINTING_NORMAL);
		ff->set_subpixel_positioning(TextServer::SUBPIXEL_POSITIONING_DISABLED);
		ff->set_data(bytes);
		TypedArray<RID> rids = ff->get_rids();
		if (rids.is_empty()) return false;
		RID rid = rids[0];
		if (!rid.is_valid()) return false;
		ts->font_set_hinting(rid, TextServer::HINTING_NORMAL);
		ts->font_set_subpixel_positioning(rid, TextServer::SUBPIXEL_POSITIONING_DISABLED);

		GodotFontBridge bridge;
		bridge.font = ff;
		bridge.rid = rid;
		godot_font_map.emplace(data, bridge);
		out = bridge;
		return true;
	}

int CuiView::Impl::cb_godot_advance(void *user, const void *font_data, size_t font_data_size, int glyph_index, float px_size, float scale, float *out_adv_pt) {
		Impl *self = (Impl *)user;
		if (!self || !out_adv_pt || glyph_index < 0 || !std::isfinite(px_size) || px_size <= 0.0f) return 0;
		Ref<TextServer> ts = self->ensure_text_server();
		if (ts.is_null()) return 0;
		GodotFontBridge bridge;
		if (!self->get_godot_font_bridge(font_data, font_data_size, bridge)) return 0;
		int px = clampi((int)std::lround(px_size), 1, 2048);
		Vector2 adv = ts->font_get_glyph_advance(bridge.rid, px, glyph_index);
		if (!std::isfinite(adv.x) || adv.x < 0.0) return 0;
		float s = scale > 0.0f ? scale : 1.0f;
		float pt = (float)((double)adv.x / (double)s);
		if (!std::isfinite(pt) || pt < 0.0f || pt >= 1e7f) return 0;
		*out_adv_pt = pt;
		return 1;
	}

int CuiView::Impl::cb_godot_bitmap(void *user, const void *font_data, size_t font_data_size, int glyph_index, int px, cui_glyph_bitmap_info *out) {
		Impl *self = (Impl *)user;
		if (!self || !out || glyph_index < 0 || px <= 0 || px > 2048) return 0;
		out->alpha = nullptr;
		out->w = out->h = 0;
		out->x0 = out->y0 = 0;
		Ref<TextServer> ts = self->ensure_text_server();
		if (ts.is_null()) return 0;
		GodotFontBridge bridge;
		if (!self->get_godot_font_bridge(font_data, font_data_size, bridge)) return 0;

		Vector2i ps(px, 0);
		Vector2 goff = ts->font_get_glyph_offset(bridge.rid, ps, glyph_index);
		int x0 = (int)std::lround(goff.x);
		int y0 = (int)std::lround(goff.y);
		Vector2 gsz = ts->font_get_glyph_size(bridge.rid, ps, glyph_index);
		int bw = (int)std::lround(gsz.x);
		int bh = (int)std::lround(gsz.y);
		if (bw <= 0 || bh <= 0) {
			out->x0 = x0;
			out->y0 = y0;
			return 1;
		}
		if (bw > 4094 || bh > 4094) return 0;

		RID tex_rid = ts->font_get_glyph_texture_rid(bridge.rid, ps, glyph_index);
		if (!tex_rid.is_valid()) return 0;
		int64_t tidx = ts->font_get_glyph_texture_idx(bridge.rid, ps, glyph_index);
		if (tidx < 0) return 0;
		Ref<Image> img = ts->font_get_texture_image(bridge.rid, ps, tidx);
		if (img.is_null()) return 0;

		Image::Format fmt = img->get_format();
		int stride = 0;
		if (fmt == Image::FORMAT_LA8) stride = 2;
		else if (fmt == Image::FORMAT_L8) stride = 1;
		else if (fmt == Image::FORMAT_RGBA8) stride = 4;
		else return 0;

		Rect2 uv = ts->font_get_glyph_uv_rect(bridge.rid, ps, glyph_index);
		int bx = (int)std::lround(uv.position.x);
		int by = (int)std::lround(uv.position.y);
		int iw = img->get_width();
		int ih = img->get_height();
		if (iw <= 0 || ih <= 0 || bx < 0 || by < 0 || (int64_t)bx + bw > iw || (int64_t)by + bh > ih) return 0;

		PackedByteArray data = img->get_data();
		int64_t need = (int64_t)iw * (int64_t)ih * (int64_t)stride;
		if (data.size() < need) return 0;

		self->glyph_scratch.resize((size_t)bw * (size_t)bh);
		const uint8_t *src = data.ptr();
		uint8_t *dst = self->glyph_scratch.data();
		int ao = stride - 1; // L8: 0, LA8: alpha at 1, RGBA8: alpha at 3
		for (int y = 0; y < bh; y++) {
			const uint8_t *row = src + ((size_t)by + (size_t)y) * (size_t)iw * (size_t)stride + (size_t)bx * (size_t)stride;
			uint8_t *out_row = dst + (size_t)y * (size_t)bw;
			for (int x = 0; x < bw; x++) out_row[x] = row[(size_t)x * (size_t)stride + (size_t)ao];
		}

		out->alpha = dst;
		out->w = bw;
		out->h = bh;
		out->x0 = x0;
		out->y0 = y0;
		return 1;
	}

bool CuiView::Impl::ensure_emoji_font() {
		if (emoji_font_file.is_valid() && emoji_font_rid.is_valid()) return true;
		Ref<TextServer> ts = ensure_text_server();
		if (ts.is_null()) return false;

		std::vector<String> paths;
#ifdef _WIN32
		String windir = OS::get_singleton() ? OS::get_singleton()->get_environment("WINDIR") : String();
		if (windir.is_empty()) windir = "C:/Windows";
		paths.push_back(windir.path_join("Fonts/seguiemj.ttf"));
#elif defined(__APPLE__)
		paths.push_back("/System/Library/Fonts/Apple Color Emoji.ttc");
#else
		const char *linux_paths[] = {
			"/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf", "/usr/share/fonts/noto/NotoColorEmoji.ttf",
			"/usr/share/fonts/google-noto-emoji/NotoColorEmoji.ttf", "/usr/share/fonts/noto-emoji/NotoColorEmoji.ttf",
			"/usr/share/fonts/truetype/noto-color-emoji/NotoColorEmoji.ttf", "/usr/share/fonts/TTF/NotoColorEmoji.ttf",
			"/usr/share/fonts/google-noto-color-emoji-fonts/NotoColorEmoji.ttf",
		};
		for (const char *p : linux_paths) paths.push_back(String(p));
#endif

		for (const String &path : paths) {
			PackedByteArray bytes = read_file_bytes(path);
			if (bytes.size() <= 12) continue;
			Ref<FontFile> ff;
			ff.instantiate();
			ff->set_multichannel_signed_distance_field(false);
			ff->set_antialiasing(TextServer::FONT_ANTIALIASING_GRAY);
			ff->set_hinting(TextServer::HINTING_NONE);
			ff->set_subpixel_positioning(TextServer::SUBPIXEL_POSITIONING_DISABLED);
			ff->set_data(bytes);
			TypedArray<RID> rids = ff->get_rids();
			if (rids.is_empty()) continue;
			RID rid = rids[0];
			if (!rid.is_valid()) continue;
			ts->font_set_antialiasing(rid, TextServer::FONT_ANTIALIASING_GRAY);
			ts->font_set_hinting(rid, TextServer::HINTING_NONE);
			emoji_font_file = ff;
			emoji_font_rid = rid;
			break;
		}
		if (!emoji_font_rid.is_valid()) return false;
		if (!emoji_shaped_rid.is_valid()) emoji_shaped_rid = ts->create_shaped_text();
		return true;
	}

void CuiView::Impl::free_emoji_resources() {
		Ref<TextServer> ts = text_server;
		if (ts.is_valid() && emoji_shaped_rid.is_valid()) ts->free_rid(emoji_shaped_rid);
		emoji_shaped_rid = RID();
		emoji_font_rid = RID();
		emoji_font_file = Ref<FontFile>();
	}

bool CuiView::Impl::cb_draw_emoji(void *user, const char *utf8, int len, int px, unsigned char *rgba) {
		Impl *self = static_cast<Impl *>(user);
		if (!self) return false;
		return self->draw_emoji_to_rgba(utf8, len, px, rgba);
	}

bool CuiView::Impl::draw_emoji_to_rgba(const char *utf8, int len, int px, unsigned char *out) {
		if (!utf8 || !out || px <= 0 || px > 2048) return false;
		if (len < 0) len = (int)std::strlen(utf8);
		if (len <= 0) return false;
		if (!ensure_emoji_font()) return false;
		Ref<TextServer> ts = ensure_text_server();
		if (ts.is_null() || !emoji_shaped_rid.is_valid()) return false;

		std::string narrow(utf8, (size_t)len);
		String text = String::utf8(narrow.data(), (int)narrow.size());
		if (text.is_empty()) return false;

		int fs = std::max(8, (int)std::lround((double)px * 1.5));
		if (fs > 2048) fs = 2048;
		ts->shaped_text_clear(emoji_shaped_rid);
		TypedArray<RID> fonts;
		fonts.push_back(emoji_font_rid);
		if (!ts->shaped_text_add_string(emoji_shaped_rid, text, fonts, fs, Dictionary())) return false;
		TypedArray<Dictionary> glyphs = ts->shaped_text_get_glyphs(emoji_shaped_rid);
		if (glyphs.is_empty()) return false;

		struct Sprite {
			Ref<Image> img;
			int w, h;
			double x, y;
		};
		std::vector<Sprite> sprites;
		double pen_x = 0.0;
		double min_x = 1e30, min_y = 1e30, max_x = -1e30, max_y = -1e30;

		for (int64_t i = 0; i < (int64_t)glyphs.size(); i++) {
			Dictionary d = glyphs[i];
			int64_t gid = (int64_t)d.get("index", 0);
			if (gid <= 0) {
				pen_x += (double)d.get("advance", 0.0);
				continue;
			}
			RID gr = d.get("font_rid", emoji_font_rid);
			if (!gr.is_valid()) gr = emoji_font_rid;
			Vector2i gps(fs, 0);
			Vector2 gsz = ts->font_get_glyph_size(gr, gps, gid);
			int bw = (int)std::lround(gsz.x);
			int bh = (int)std::lround(gsz.y);
			if (bw > 0 && bh > 0 && bw <= 8192 && bh <= 8192) {
				int64_t tidx = ts->font_get_glyph_texture_idx(gr, gps, gid);
				Ref<Image> tex = ts->font_get_texture_image(gr, gps, tidx);
				if (tex.is_valid()) {
					Rect2 uv = ts->font_get_glyph_uv_rect(gr, gps, gid);
					int bx = (int)std::lround(uv.position.x);
					int by = (int)std::lround(uv.position.y);
					if (bx >= 0 && by >= 0 && (int64_t)bx + bw <= tex->get_width() && (int64_t)by + bh <= tex->get_height()) {
						Ref<Image> sub = tex->get_region(Rect2i(bx, by, bw, bh));
						if (sub.is_valid()) {
							if (sub->get_format() != Image::FORMAT_RGBA8) sub->convert(Image::FORMAT_RGBA8);
							Vector2 goff = ts->font_get_glyph_offset(gr, gps, gid);
							Vector2 soff = d.get("offset", Vector2());
							double dx = pen_x + soff.x + goff.x;
							double dy = soff.y + goff.y;
							min_x = std::min(min_x, dx);
							min_y = std::min(min_y, dy);
							max_x = std::max(max_x, dx + bw);
							max_y = std::max(max_y, dy + bh);
							sprites.push_back({ sub, bw, bh, dx, dy });
						}
					}
				}
			}
			Variant adv_v = d.get("advance", 0.0);
			double adv = adv_v.get_type() == Variant::VECTOR2 ? (double)((Vector2)adv_v).x : (double)adv_v;
			pen_x += adv;
		}

		if (sprites.empty() || !(max_x > min_x) || !(max_y > min_y)) return false;
		double uw = max_x - min_x, uh = max_y - min_y;
		int margin = std::max(1, px / 30);
		int inner = std::max(1, px - margin * 2);
		double sf = (double)inner / std::max(uw, uh);
		int box_w = std::max(1, (int)std::lround(uw * sf));
		int box_h = std::max(1, (int)std::lround(uh * sf));
		int pad_x = (px - box_w) / 2, pad_y = (px - box_h) / 2;

		Ref<Image> canvas = Image::create(px, px, false, Image::FORMAT_RGBA8);
		if (canvas.is_null()) return false;
		canvas->fill(Color(0, 0, 0, 0));
		for (Sprite &s : sprites) {
			int sw = std::max(1, (int)std::lround(s.w * sf));
			int sh = std::max(1, (int)std::lround(s.h * sf));
			s.img->resize(sw, sh, Image::INTERPOLATE_LANCZOS);
			int dx = pad_x + (int)std::lround((s.x - min_x) * sf);
			int dy = pad_y + (int)std::lround((s.y - min_y) * sf);
			int cx0 = std::max(0, dx), cy0 = std::max(0, dy);
			int cx1 = std::min(px, dx + sw), cy1 = std::min(px, dy + sh);
			if (cx1 > cx0 && cy1 > cy0) {
				canvas->blend_rect(s.img, Rect2i(cx0 - dx, cy0 - dy, cx1 - cx0, cy1 - cy0), Vector2i(cx0, cy0));
			}
		}
		PackedByteArray data = canvas->get_data();
		if (data.size() < (int64_t)px * px * 4) return false;
		std::memcpy(out, data.ptr(), (size_t)px * (size_t)px * 4);
		return true;
	}

} // namespace godot
