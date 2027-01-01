# Third party software

CUI includes the following works. Their licenses apply to those parts.

| Component | Where | License |
|---|---|---|
| Inter (Rasmus Andersson) | `assets/fonts/Inter-*.ttf`, embedded in `src/cui_font_data.c` | SIL Open Font License 1.1, see `LICENSE-Inter.txt` (copied from the upstream `assets/fonts/`) |
| Geist and Geist Mono (Vercel) | `assets/fonts/Geist*.ttf`, embedded | SIL Open Font License 1.1, see `LICENSE-Geist.txt` (copied from the upstream `assets/fonts/`) |
| Lucide icons | `assets/fonts/Lucide-CUI.ttf`, embedded; `include/cui/cui_icons.h` | ISC, see `LICENSE-Lucide.txt` (copied from the upstream `assets/fonts/`) |
| Unicode 17.0.0 data (Unicode, Inc.) | Generated `src/cui_bidi_data.h`, `src/cui_joining.h` and `src/cui_emoji_data.h` (emoji names and order from emoji-test.txt); generators in `tools/` | Unicode License V3, see `LICENSE-Unicode.txt` (copied from the upstream `third_party/`) |
| stb_truetype, stb_image, stb_image_write, stb_rect_pack (Sean Barrett) | `third_party/` | Public domain (or MIT) |

The fonts are subsets of the originals (Latin, Latin-1, Latin Extended-A and common symbols). Under the OFL the subsets keep their original names only as embedded data; they are not distributed as separate font products.

## Local patches (GodotCUI)

`cui.h` and `cui.c` carry three GodotCUI local patches (marked in source with `/* GodotCUI local patch */`). They are maintained locally in this repository and are not part of upstream CUI. None of them change CUI's MIT license, copyright notices, or the licenses of bundled third-party fonts/data.

1. **`cui_glyph_provider` external glyph provider** (`cui_set_glyph_provider`): optional per-context hook that supplies externally rasterized glyph bitmaps and advances (Godot `TextServer` with FreeType hinting and grayscale AA), falling back to CUI's built-in stb_truetype path whenever the provider is unset or declines a glyph. A separate floor() epsilon fix (`floorf(pen + 0.0001f)`) avoids subpixel slip in glyph quad positions.
2. **`cui_strings.ymd` Chinese year-month-day ordering**: adds `bool ymd` to `cui_strings` and localizes date strings through it in `cui__date_md` (`%d月%d日`), `cui__date_mdy` (`%d年%d月%d日`), and `cui__calendar_head` (`%d年%d月` for day view, `%d年` for month view, plus Chinese month/year tooltips). GodotCUI sets `ymd = true` only when the resolved `date_locale` is Chinese.
3. **`code_editor` East Asian wide-character grid**: adds `cui__ed_cp_cells(uint32_t cp)` (East Asian Unified Ideographs, Hangul, Kana, fullwidth forms/punctuation, and common emoji ranges occupy 2 display cells; narrow characters occupy 1) and uses cell-based column math in `cui__ed_adv`, `cui__ed_at_col`, and `cui__ed_run` so caret placement, selection rectangles, find highlights, mouse hit-testing, and `code_editor_goto` columns agree on a 2-cell grid for CJK text.

### Syncing from upstream CUI

Local patches are maintained on the git branch **`cui`**, not as `.patch` files. Branch `cui` is branched directly from upstream CUI (`cui-upstream` remote, `https://github.com/yappologistic/CUI.git`) and carries these patches as a regular commit touching upstream source files (`include/cui/cui.h`, `src/cui_core.c`, `src/cui_editor.c`, `src/cui_internal.h`, `src/cui_overlay.c`, `src/cui_strings.c`, `src/cui_text.c`). `third_party/cui/cui.h` and `cui.c` on the main branch are generated from branch `cui` by upstream's `tools/amalgamate.py`.

- `tools\sync_cui.bat --dry-run` — fetch upstream and preview a merge into `cui` without changing any branch or file.
- `tools\sync_cui.bat` — merge `cui-upstream/master` into branch `cui`, regenerate `third_party/cui` (and the `VERSION` and README pins) via `amalgamate.py`, and move branch `cui` forward only after a clean merge. Pass `--ref <tag|branch|sha>` to merge a release tag such as `v1.6.0` instead; add `--push-branch` to also push `cui` to `origin`.
- To change the local patches themselves, edit the upstream source files on branch `cui`, commit there, run `python tools/amalgamate.py` on `cui`, and update `third_party/cui/` with the outputs (or let a sync run copy them).

The sync runs merges inside a temporary `git worktree` on a detached HEAD, so the main checkout never switches branches. If upstream edits overlap with local patches and `git merge` reports conflicts, neither branch `cui` nor `third_party/cui` is modified; resolve manually with `git worktree add <dir> cui` + `git -C <dir> merge <upstream-sha>` and then run `tools\sync_cui.bat --no-fetch`. After a successful sync, rebuild (`build.bat`) and run the Godot tests before committing. Note `tools/` is listed in `.gitignore` and kept locally only.
