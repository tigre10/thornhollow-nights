# Thornhollow Nights — NSFW rise-to-power Twine game

Adult **SugarCube 2.37.3** game, compiled with **tweego**. You arrive in Thornhollow with $120 and climb: stats → Appeal → women → four ventures → City Hall. Magic (temporary and permanent) shortens the climb.

**Play online:** https://tigre10.github.io/thornhollow-nights/ (GitHub Pages, serves `docs/index.html`)

**Media:** `docs/media/` holds third-party art from RedGifs, a set extracted from the Ren'Py game **Apocalyptic World 0.29** (apocalyptic-world.itch.io), and six 8-second clips cut from three long-form RedGifs videos (site tiles, women, gallery). Every image carries the creator handle + link to the original post in-game and in `docs/media/CREDITS.md`. Replace or get permission before a commercial release.

## Build

```bash
cd ~/workspace/nsfw-twine
./build.sh            # -> dist/game.html + docs/index.html (+ copies docs/media -> dist/media)
```

`tools/` holds tweego + the SugarCube format (gitignored; `setup-tools.sh` re-downloads them).

## Files

| File | What it holds |
|---|---|
| `src/00_meta.twee` | Title, IFID, SugarCube format/start passage |
| `src/01_script.twee` | Engine: stats, Appeal, time, buffs, powers, businesses, women, tile/profile HTML builders |
| `src/02_init.twee` | New-game state (stats, money, buffs, business flags) |
| `src/03_widgets.twee` | Macros: `hud`, `lvl`, `flash`, `act`, `bact`, `power`, `gact`, `rest`, `advance` |
| `src/04_ui.twee` | Sidebar + Home button, Profile/Journal, Content level, Writer's guide |
| `src/10_hub.twee` | `Start`, `Home` (phone) |
| `src/14_apps.twee` | Phone apps: `Map`, `Clock`, `Cheats` |
| `src/11_sites.twee` | The six training sites (gym, library, salon, café, club) + the Arcanum (powers) |
| `src/12_empire.twee` | Empire hub + the four ventures: influencer, broker, agency, City Hall |
| `src/13_women.twee` | Women roster, girl detail view (`GirlView` + one-line `girl_<id>` passages), `bed` scene |
| `src/30_gallery.twee` | Media gallery (7 stills + 4 clips) |
| `src/99_style.twee` | Theme CSS |

## The game

**Stats** — Looks, Strength, Intellect, Charisma, Popularity (0–100), Height (cm, 150–215), Money (raw).

**Appeal** (0–100) is derived and is what every woman is gated on:
`0.30·Looks + 0.15·Charisma + 0.10·Strength + 0.10·Intellect + 0.10·height(162→187cm) + 0.10·wealth($1→$1M) + 0.15·Popularity`

**Home = your phone** — a phone-style hub: selfie card (your portrait, which upgrades as Appeal climbs: Loser → Getting by → Sharper → Rugged → King), status bar (time · energy), a "Next:" notification, a 3×3 app grid (Stats, Map, Empire, Women, Gallery, Clock, Cheats, Settings, Guide) and a dock (money · popularity · day). Sleep button under the phone.

**Apps** — `Map` = the 7 site tiles; `Clock` = full clock + energy + sleep; `Stats` = Profile; `Settings` = content level, saves, restart; `Cheats` = sandbox ($1k / $100k, +10 all stats, +5 cm, +500 energy, unlock all ventures, max interest, skip day); `Gallery`; `Empire`; `Women`; `Guide`.

**Clock & energy** — 24-hour clock, day runs 06:00 → 24:00. You start at 06:00 with **1000 energy**; energy burns down with the clock alone (halves every 4 hours → 500 at 10:00, 250 at 14:00) and every activity costs hours + extra energy on top. At 0 energy you have to sleep. `Sleep until morning` resets to 06:00 with 1000 energy, pays overnight takings, and expires buffs. Shown as a clock card on Home and in the HUD.

**Sites** (hours · energy · $)
- **The Temp Agency** — free money, *nothing but time*: 2h, no fee, no requirement → +$30 and up (half your Strength)
- Iron & Oak (gym): 1h · 120⚡ → Strength +2, Looks +1 — $15
- The Reading Room (library): 1h · 80⚡ → Intellect +2 — free
- Velvet Room (salon): 1h · 60⚡ → Looks +3 — $150
- Café Lune: 1h · 70⚡ → Charisma +2 — $15
- Club Nocturne: 1h · 100⚡ → Popularity +3 — $60
- The Arcanum: powers, money only, no time/energy cost

Other actions: talk 1h · 50⚡, date 3h · 140⚡, bed 2h · 200⚡, post 1h · 90⚡, trade 1h · 110⚡, casting call 2h · 160⚡, fundraiser 2h · 180⚡.

**Powers** — 6 temporary buffs (+15–20 to a stat or +4 cm, lasting 8 phases, $220–$350) and 7 permanent upgrades (+4 to a stat / +3 cm, or bundles like Crown of Presence and the Fae Pact, $1k–$18k). Perms stack forever; temps expire with time (`$buffs` filtered in `setup.expireBuffs`).

**The ladder** — four ventures, each unlocking the next:
1. **Influencer** — needs Looks + Charisma 35, free. `Post` (1 phase): money + Popularity.
2. **Stock Broker** — needs Intellect 30 + $1,500 seat. `Trade` (1 phase): ±% of your money; the edge scales with Intellect (losses possible).
3. **Modeling Agency** — needs Popularity 40 + broker, $25,000. `Casting call` (1 phase): fee + Popularity +1 model; passive daily income per model. Unlocks Sable (tier 4).
4. **City Hall (mayor)** — needs Popularity 70 + agency, $250,000. `Fundraiser` (1 phase): big money + Popularity; $3k/day passive. Unlocks Isla (tier 5).

**Women** — 7 women, tiers 1–5, each with an Appeal requirement (16 → 84) and an interest meter (0–100%). `Talk` (1 phase, free) and `Take her out` (2 phases, $100–$340) raise interest; below her Appeal requirement interest barely moves. At 100% interest + her Appeal requirement, `Take her home` opens the `bed` scene (written at content levels 1/2/3 via `<<lvl>>`), pays Popularity, and marks her yours. Three have hard locks (agency, popularity 50, mayor).

**Home button** — always in the sidebar (`⌂ Home`) and as a floating top-right button on every passage except Home/Start.

## Adding content

**A woman** — append to `setup.girls` in `01_script.twee`:

```js
{ id: "seren", name: "Seren", tier: 3, req: 48, img: "my_pic.jpg",
  by: "creator", pid: "redgifs-id", where: "the docks",
  blurb: "One line about her.",
  lock: function () { return State.variables.biz.agency ? null : "Needs an agency."; } }
```

and add a one-line passage in `13_women.twee`:

```twee
:: girl_seren
<<set $cur = "seren">><<include "GirlView">>
```

(The `girl_<id>` passage exists so the tile can use `data-passage="girl_<id>"`.)

**A power** — add to `setup.powers` (`kind: "temp"|"perm"`, `effects: { looks: 10 }`, `phases`, `cost`, `desc`) and one row with a buy link in `loc_arcanum` (`<<power "yourid">>`).

**A business** — add to `setup.biz` + `setup.bizIds`, add `biz_<id>` passage (copy `biz_influencer`) and an action branch in `setup.bizAct`.

**Tile art** — every tile/banner comes from `setup.art` (img + `by` + redgifs `pid` for the credit link). `setup.tile()` builds the card: image, title, sub, badge, credit.

## SugarCube gotchas (all verified in testing)

1. **Macros don't evaluate inside HTML attributes** — build attribute strings in JS (`setup.statRow`, `setup.tile`).
2. **`<<goto>>` takes the argument literally** — `<<goto "girl_" + $cur>>` goes to a passage named `girl_`. Set a var first: `<<set _dest = "girl_" + $cur>><<goto _dest>>`. Same for `<<goto State.passage>>` — use `<<set _here = State.passage>><<goto _here>>`.
3. **`<<link>>` bodies run at click time** — temps from a `<<for>>` loop are stale by then.
4. **`<<link>>` body output is discarded** — this build uses `$flash` + `<<goto>>` to re-render the page after every action (widgets `act`, `bact`, `power`, `gact`).
5. **Container widgets need `container`** (`<<widget "lvl" container>>` + `<<= _contents>>`).
6. **`data-passage` links work** for JS-built tiles (`<a class="link-internal" data-passage="…">`), but they cannot set story vars — that's why each woman has a `girl_<id>` passage.
7. **`//` means italics** and `$var` prints its value even inside `<pre>`; escape as `&#47;&#47;` / `&#36;` in code samples.
8. A line starting with `::` inside a passage starts a new passage (even in `<pre>`).
9. Passages are HTML (`Config.passages.nobr = true`): one `<p>` per paragraph.

## Publishing

- `dist/game.html` is self-contained except `media/`; `docs/` is the Pages root (`index.html` + `media/` + `.nojekyll`).
- Save data is local (SugarCube saves). `Saves`/`Restart` are in the sidebar.
- Media were picked from RedGifs and downscaled: site tiles 720×960, portraits ≤1400px wide, clips 1–3.5 MB.
- Art from **Apocalyptic World 0.29** (itch.io): 5 new women (Blair, Eve, Laura, Isabel, Octavia) with bed art, gallery stills and 2 clips — credited as 🎮 Apocalyptic World 0.29 under each item.
- **Similar clips**: long-form RedGifs videos cut into 8s segments (gallery) — credit links point at the original long video.
- **Your own uploads** go in `docs/media/own/` (or send them in Telegram) — tiles 720×960, portraits ≤1400px; credited as your own work. See `docs/media/own/README.md`.
