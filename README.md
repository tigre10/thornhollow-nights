# Thornhollow Nights — NSFW Twine/SugarCube 2 skeleton

Adult fantasy-romance Twine game built on **SugarCube 2.37.3**, compiled with **tweego**.
Engine is done; the story is placeholder prose you replace.

**Play online:** https://tigre10.github.io/thornhollow-nights/ (GitHub Pages, serves `docs/index.html`)

**Gallery:** 7 images + 4 clips in `docs/media/` — third-party work from RedGifs. Every item has the creator handle + link to the original post under it in-game (`Gallery` page) and in `docs/media/CREDITS.md`. Replace or get permission before a commercial release.

## Build

```bash
cd ~/workspace/nsfw-twine
./build.sh            # -> dist/game.html  (single self-contained file, open in any browser)
```

`dist/game.html` is the whole game — publish that one file (itch.io etc.).
`tools/` holds tweego + the SugarCube 2.37.3 story format, so the build works offline.
`src/*.twee` can also be imported into the Twine 2 app if you prefer the GUI.

## Files

| File | What it holds |
|---|---|
| `src/00_meta.twee` | Title, IFID, SugarCube format/start passage |
| `src/01_script.twee` | The engine: NPCs, stats, stages, time, scene registry, toasts |
| `src/02_init.twee` | New-game state: cast list + scene list (edit here to add content) |
| `src/03_widgets.twee` | Macros: `hud`, `aff`, `stat`, `lvl`, `npcCard`, `encounters`, `wander`, `advance`, `rest` |
| `src/04_ui.twee` | Sidebar caption, Journal, Content level, Writer's guide |
| `src/10_hub.twee` | Start, Hub (camp), three location passages |
| `src/20_scenes.twee` | 5 demo scenes showing every mechanic |
| `src/99_style.twee` | Theme CSS (dark romance: violet-black, gold, rose) |

## What the engine does

- **Cast & stats** — each NPC has `aff`, `trust`, `desire` (0–100, clamped). Relationship stage is derived from affection: Stranger 0 · Acquaintance 20 · Friend 40 · Close 60 · Lover 80.
- **Time** — 4 phases per day (Morning/Afternoon/Evening/Night). Travelling costs a phase; `Sleep until morning` jumps to the next day. `setup.onNewDay` is a hook for daily resets/gossip.
- **Scene registry** — scenes are data: location, allowed phases, weight, `once` (`"day"`/`"game"`), optional `req()` gate. The Hub and each location list only what's currently available; `<<wander>>` picks a weighted random one. Visits are auto-marked via `setup.onPassage`.
- **Content levels** — 1 Suggestive / 2 Explicit / 3 Hardcore, switchable in-game, saved per playthrough. Wrap variant text in `<<lvl 2>>…<</lvl>>`. At level 3, `<<lvl 2>>` text also shows, so you only need level-3 variants where you want them.
- **Feedback** — `<<aff>>` / `<<stat>>` fire floating toasts (bottom-right), which work even from inside `<<link>>` bodies.
- **UI** — sidebar HUD (day/phase/level/coin) + Journal (cards with bars), Content settings, in-game writer's guide; SugarCube's own Saves / Restart menu works as-is.
- **Mobile** — responsive; sidebar collapses to the toggle button under 768px.

## Adding content

Add a character in `02_init.twee`:

```twee
<<run setup.addNPC("seren", { name: "Seren", title: "the Huntress", aff: 0, trust: 0, desire: 0 })>>
```

Add a scene (registry entry in `02_init.twee` + a passage with the same name):

```twee
<<run setup.scene("scene_seren_hunt", {
	loc: "market", phases: [0, 1], weight: 2, once: "day", npc: "seren",
	desc: "Seren is fletching arrows by the fishmonger.",
	req: function () { return State.variables.npc.seren.aff >= 20; }
})>>
```

New location: add a passage, copy a `loc_market` block, set `$loc = "yourid"`, and add a link in the Hub.

## Writing rules for passages (SugarCube gotchas, all verified in testing)

1. **Passages are HTML** — write one `<p>` per paragraph. `Config.passages.nobr = true` is set, so newlines are not turned into `<br>`.
2. **Macros don't evaluate inside HTML attributes** (`style="width: <<= x>>%"` renders literally). Build attribute strings in JS, e.g. `setup.barHTML`.
3. **`<<link>>` bodies run at click time** — temp loop variables (`_x` from `<<for>>`) are stale by then. Use `<<link text passage>>` (two-arg form) or literal values.
4. **Container widgets need `container`** — `<<widget "name" container>> … <<= _contents>>`.
5. **`<<link>>` body output is discarded** — use `<<goto>>`, `<<replace>>`, or `setup.toast()` for feedback.
6. **`//` means italics** in passage text and `$var` prints its value, even inside `<pre>`. Escape as `&#47;&#47;` and `&#36;` in code samples.
7. A line starting with `::` inside a passage starts a new passage (even in `<pre>`).

## Publishing notes

- Single HTML file — no server needed. For itch.io: zip `dist/game.html` (rename to `index.html` and zip it) and mark it HTML5.
- Save data is local (browser localStorage/IndexedDB via SugarCube). Add `Config.saves.maxSlotSaves` or autosave in `01_script.twee` if you want autosave.
- Placeholder art: add images with the SugarCube `[img[path]]` syntax inside passages, and drop `<<bg "img.jpg">>` style CSS when you're ready.

## Adding media to the gallery

1. Drop the file in `docs/media/` and a poster jpg next to it for videos (`<name>_poster.jpg`).
2. Add an entry to `setup.gallery` in `src/30_gallery.twee`:

```js
{ type: "img", file: "my_pic.jpg", title: "Caption", by: "creator", id: "redgifs-post-id" }
{ type: "vid", file: "my_clip.mp4", poster: "my_clip_poster.jpg", title: "Caption", by: "creator", id: "redgifs-post-id" }
```

`id` builds the source link `https://www.redgifs.com/watch/<id>` that sits under the item. `./build.sh` copies `docs/media/` to `dist/media/` so the local `dist/game.html` works too.

Gallery assets are referenced relatively (`media/…`), so the same build works at a Pages subpath and locally.
