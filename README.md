# ani-cli (termux x11 ver :p)

ani-cli but the anime plays in termux:x11 :P
menus still happen in normal termux like a civilised terminal program, video happens in the x11 window, and you poke the video with your fingers like it's a youtube video that minds its own business ;)

it's literally one file. `~/ani-x11/ani-cli`, symlinked into `$PREFIX/bin/ani-cli`, so you just type `ani-cli` and go.
under the hood it's upstream [ani-cli](https://github.com/pystardust/ani-cli) 5.2.2 (this build reports `5.2.2-x11.9`) with patches on top. the CLI options, episode menus, history and post-episode menu are upstream's, but the patches swap the guts around them: search, episode lists and streams come from [Miruro](https://miruro.cx) (not upstream's sources), AniList only supplies the TUI home's trending catalog (top 50, no API key needed), there's a TUI browse screen when you run it bare, and playback happens in Termux:X11 mpv with touch controls and portrait-first window sizing — that's the part where you scream at the video with your thumbs.

Here's some pros and cons of it ;)

Pros  (˶ˆᗜˆ˵)

- gud
- one file. actually one file
- TUI home: type a name to filter by title, `/action` to filter by genre — and a name that isn't trending yet (e.g. `my hero academia`) gets live Miruro-searched and shown too, arrow keys to pick
- tap = pause, double-tap sides = skip, you already know how this works
- menus in termux, video in x11, nobody has to watch a terminal render anything
- asks you to open termux:x11 only when it actually needs it, after you pick your episode
- portrait-first: the window fills the vertical display and the anime frame sits centred and whole — letterboxed, never cropped from the sides
- no pulseaudio server cosplay, sound goes through aaudio
- made on an actual phone, inside termux, probably at an unreasonable hour

Cons   (,,>﹏<,,)

- no hardware decoding in this build (see below), so it's software decoding all the way down
- needs the termux:x11 app opened, the script can't install that app for you no matter how much it wants to
- upstream's `-U` self-update downloads the stock upstream file and patches it over this one, wiping every patch here (X11 player, TUI, Miruro). don't
- genre filtering (`/action`) only works where genres exist — the AniList trending list. Miruro search results carry titles only, so `/genre` matches nothing there
- vibecoders might press enter at the "open termux:x11" prompt without actually opening termux:x11

What does it do?

- Bare `ani-cli` opens the TUI home: AniList's 50 trending series in a boxed fzf list in normal termux, live-filtered as you type — plain text filters by title, a leading `/` filters by genre, and a plain name missing from that list is Miruro-searched (debounced) and shown in the same list (see Usage)
- With a query (or `-c`/`-S`/`-e`) it skips the TUI and searches Miruro directly, results in fzf
- Picks episodes, remembers where you stopped (`-c` continues)
- Plays the stream in termux:x11 with mpv, fullscreen, sound on
- Starts (or finds) the x11 server at playback time, not before you even get to pick anything
- Touch controls via the floating pointer (tap = pause, double-tap the sides = ∓10s) plus ←/→ arrow keys recommended for skipping, `q`/`Esc` to exit the player — that's the whole tutorial (see Touch controls)
- Vertical (portrait) by default: window fills the display from the first frame, the frame itself stays centred and fully visible, letterboxed with black bars top/bottom instead of cropped from the sides (see Vertical mode)

Installation

Run the dependency checker/installer:
```
./install.sh
```
it checks for curl, fzf, procps, **mpv-x** (the x11-enabled mpv build — stock termux mpv is built with `-Dx11=disabled` and physically cannot open an x11 window) and termux-x11-nightly, installs whatever is missing via apt (enabling x11-repo first if needed), links `ani-cli` onto your PATH and re-checks everything.
a few more tools are only needed for specific features and aren't install.sh's problem: `awk` powers the TUI home's live filtering (no awk = no TUI home, it silently falls back to the classic search prompt), `ffmpeg` (and optionally `yt-dlp`) is checked at runtime only for `-d` downloads, and `ani-skip` only for `--skip` — ani-cli checks for those itself when you actually use the flags.
if everything already exists it installs nothing and just says:
```
you have the required dependencies,you can run the ani-cli ദ്ദി(˵ •̀ ᴗ - ˵ ) ✧
```
if an install fails it exits angry and tells you exactly what's still missing :P

the one thing it cannot install is the Termux:X11 **app** (`com.termux.x11` from F-Droid), because apps can't be installed silently from inside termux (no `pm install` permission). install.sh checks for it by name (`pm path com.termux.x11`, with fallbacks — a bare `pm list packages` can hide it under Android 11+ package-visibility filtering) and, if it's missing, warns with instructions *after* linking ani-cli: missing app is a non-fatal warning, not an install failure, and ani-cli re-checks and reminds you again at playback time. open the app once after installing. without the app the x server starts fine and shows absolutely nothing, very funny for about four seconds.

Requirements

- Termux, obviously
- the dependencies above (install.sh handles it)
- the Termux:X11 app, opened once
- your phone in vertical/portrait orientation — that's the default and the only orientation this build targets (see Vertical mode; no rotation/auto-rotate setup needed)

Usage

the options are upstream's (`ani-cli -h` has the full list); the differences from desktop ani-cli are the TUI home below and the Termux:X11 player:
```
ani-cli                  # TUI home: search box on top, trending series list below
ani-cli frieren          # search directly
ani-cli -c               # continue from history
ani-cli --dub one piece
ani-cli -q 720p frieren
ani-cli -e 5-6 frieren
```
after an episode ends you're back in termux with upstream's next / replay / previous / select / change_quality / quit menu. childhood is returning.

the TUI home (plain `ani-cli` only — interactive terminal, fzf menu, and no query/`-S`/`-e` given; anything else, or a failed AniList fetch, drops you into the classic flow): a banner naming the current list on top, the `Search anime:` prompt in a boxed fzf menu, and AniList's 50 trending series below it. wide rows show number, title, year, ★score, episode count and genres as slash-tags (`/Action /Drama`); narrow portrait rows drop year/episode count to keep the title and slash-genres visible. typing filters the loaded list live, per keystroke, locally — with one exception: a plain name that isn't in the loaded list is Miruro-searched after a short pause (third bullet):

- **type a name** (`frieren`, `one piece`) → filters by **title only**. every word has to match — as a substring, or (3+ chars) as a fuzzy subsequence of a single title word (`nruto` finds Naruto; scattered letters across a long title don't count) — exact substring hits list first. genres, years and scores are *not* searched, so `2024` or `comedy` won't match by meta.
- **type `/` then a genre** (`/action`, `/act`, `/action fantasy`) → filters by **genre only**, every word after the `/` has to appear in the row's genre list. `/` on its own shows everything.
- **type a name that isn't in the loaded list** (`my hero academia`, 3+ characters) → after a short pause (debounced 0.6s, so it's not a request per keystroke; results show a second or so later depending on your network) it searches Miruro for exactly what you typed and shows those results in the same list (titles only) for ↑/↓ + Enter — no need to press Enter first. only kicks in when the exact typed phrase isn't already part of a title in the loaded list (trending titles stay instant and local), and `/genre` never goes remote.
- **↑/↓** (or Ctrl+P/Ctrl+N) move through the filtered list, wrapping at the ends; **Enter** on a row opens the episode menu (AniList rows are first resolved to a Miruro id; live-search rows already carry one) (tab multi-selects episodes for a range, as upstream); **Esc** at the episode menu goes back to browsing, **Esc** at the list quits ani-cli.
- **Enter with no match currently shown** (e.g. you hit Enter before the pause above elapsed): a plain name searches Miruro for that text and browses the results as a new list (banner becomes `Results for: …`; those rows are titles only — no genre/score meta — so further typing filters them by title, live-searches names not among them, and `/genre` matches nothing there). if Miruro still finds nothing it just says so and keeps your text. a `/genre` with no match likewise just says so and keeps your text for editing. Enter with nothing typed redraws.

passing a query, `-S`, `-e`, `-c`, `-N`, or a non-fzf menu (`--rofi`/`--dmenu`/`ANI_CLI_MENU=…`) skips the TUI home entirely and uses the classic search prompt/menu flow, as does a non-interactive terminal.

Touch controls — the floating pointer

this is the part where you tap the video like a normal person. termux:x11 turns each touch into a mouse click, and a small floating pointer — a little diamond marker — shows at the exact spot you tapped for ~0.45s, so you can see where your taps are landing. you aim the pointer, the player works out what you meant:

- **single tap anywhere → pause / resume.** including the middle of the screen: tap once in the centre and the show pauses (tap again to resume). on-screen text (`Paused` / `Playing`) confirms it.
- **double-tap the left side → back 10 seconds** (`-10s`), and **double-tap the right side → forward 10 seconds** (`+10s`). the sides are the left/right roughly-thirds of the whole window width — in portrait that includes the black bars above/below the letterboxed frame; what matters is where the pointer lands left-to-right.
- **double-tap the middle → fullscreen on/off** (the one centre gesture that is *not* pause; a single centre tap is pause, see above).

fine print, all from the embedded `gestures.lua`: a tap has to start and end near the same spot, so long-presses and drags are ignored (no seeking by dragging). a single tap waits ~0.32s before pausing so it can be told apart from the first half of a double-tap (yes, pause feels 0.32s late, that's the tax, youtube pays it too); double-tap seeks fire instantly on the second press, so double-tapping the sides never pauses/replays first.

Keyboard — recommended for skipping

if you have a keyboard attached, **use ← / → for skipping: ← jumps back 10 seconds and → jumps forward 10 seconds per press** — mash → to skip an intro fast, ← to rewatch a moment. it's the same ±10s as the double-tap sides, smaller taps, no pointer gymnastics. the rest of the embedded `input.conf`, for completeness: space/p = pause, ↑/↓ = volume ±5, m = mute, f = fullscreen, `[`/`]` = speed ∓0.1 (0 or Backspace resets speed to 1), Shift+←/→ = same ±10s, mouse wheel = volume ±2.

Exiting the anime

- **press `q` or `Esc` → the player quits** and you're back in Termux at ani-cli's post-episode menu (`next` / `replay` / `previous` / `select` / `change_quality` / `quit`); pick `quit` to leave ani-cli entirely (Esc at that menu also backs out).
- there is **no touch gesture to quit** — double-tapping the centre only toggles fullscreen — so quitting the player needs a keyboard (`q`/`Esc`).
- no keyboard handy? switch back to the Termux app and press **Ctrl+C**: that kills the player and ani-cli itself outright, so you skip the post-episode menu — fine as an emergency exit, just know that's the trade.

Vertical mode

portrait (vertical) is the default — and the only orientation this build targets. horizontal/landscape is not specially handled and isn't a goal right now, so don't rotate expecting it to be a feature. keep the phone upright and everything below is just how it starts.

from x11.5 (x11.4 added the explicit geometry), mpv is launched with `--fullscreen --geometry=100%x100%+0+0 --force-window-position=yes --keepaspect-window=no --keepaspect=yes --panscan=0 --video-align-x=0 --video-align-y=0`, and each part earns its place:

- `--geometry=100%x100%+0+0 --force-window-position=yes`: mpv places its own window at the top-left sized as percentages of the x display's current size, so the window fills the portrait display from the very first frame instead of depending on the video size or a fullscreen hint a window manager (there isn't one) would have to honour. percentages, so no hardcoded resolution for your phone, and no extra tools — no xdotool/wmctrl/xrandr dependency was added, it's all mpv's own options. `--force-window-position` re-applies it on automatic resizes (next episode, video size change).
- `--keepaspect-window=no`: the *window* is allowed to fill the tall portrait display instead of being locked to the video's (landscape) aspect.
- `--keepaspect=yes` + `--video-align-x=0 --video-align-y=0`: the *video* inside keeps its own aspect ratio and sits centred — in portrait a 16:9 show letterboxes with black bars above and below, whole frame visible.
- `--panscan=0`: pan-and-scan cropping is explicitly off. this is the knob that would otherwise crop the sides of a wide frame away to fill a tall display; off means no side cutouts, ever. (`--keepaspect`, `--panscan` and `--video-align-*` happen to also be mpv's defaults — they're spelled out so a stray user config/profile can't quietly reintroduce cropping or off-centre video; `--keepaspect-window=no` is the deliberate non-default. `ANI_CLI_PLAYER_FLAGS` is appended after all of them, so you can still override on purpose.)

the x display's size itself is the termux:x11 app's job: the app decides the resolution when the server connects, and the percentage geometry adapts to whatever portrait size it gives — ani-cli never hardcodes pixels. and this xorg refuses client-side RandR mode switches (`xrandr -s` just fails), so ani-cli cannot and does not try to resize the display by itself.

if the app does resize the display mid-playback (resolution-mode switch, orientation change, whatever), a little watcher in the embedded lua refits the window (debounced, ignoring the first size it sees so normal startup doesn't flicker): windowed it re-applies the launch geometry; fullscreen it toggles fullscreen off/on with a short gap between (toggling in the same tick can coalesce into no change at all, which left the window at the old size — fixed in x11.4) and re-applies the geometry in between. if you override the geometry yourself via `ANI_CLI_PLAYER_FLAGS="--geometry=80%x80%+10%+10%"`, the watcher re-applies *your* geometry, not the built-in one.

Performance things to know

- **no hardware decoding.** termux mpv's mediacodec hwdec isn't available in this build (verified: it errors out on startup with `No Java virtual machine has been registered`), so `--hwdec=no` and software decode. before you panic: ffmpeg chews through 720p at ~700 fps on this phone. anime is flat colours and holding still half the time, decode is NOT your bottleneck.
- `--profile=fast` makes scaling cheaper under termux:x11's software rendering (llvmpipe). fewer dropped frames, slightly softer upscale. worth it.
- startup delay fix (x11.2): fetching episode links used to curl the playlist of *every* server/provider serially (~8 round trips) before mpv even launched, which on mobile data felt like a 4–10s hang after picking an episode. playlists are now fetched 4 at a time in parallel, and fetching stops once the quality you asked for is in hand (`best` = first satisfactory batch; a missing quality still scans everything and falls back). side effect: the `change_quality` menu after an episode only lists links from the batches fetched up to that point, not every provider's.
- `--vo=x11` is now the default instead of the libplacebo/Vulkan path: it skips llvmpipe device probing on every launch and, in testing on this phone, dropped 0 frames vs 108 in 10s of 720p testsrc. prefer the old renderer? `ANI_CLI_PLAYER_FLAGS="--vo=gpu-next" ani-cli …` (last `--vo` wins).
- the cache flags (`--cache-secs=120 --demuxer-max-bytes=256MiB --network-timeout=30`) buffer two minutes ahead so your mobile data hiccuping doesn't freeze the frame mid-scream. this is the usual cause of stream stutter, handled.
- deliberately NOT used: display-resample sync modes (tested — termux:x11 reports refresh rates like it's guessing, and playback literally slowed down) and frame interpolation (expensive, and it warps anime motion in ways that should be illegal in several countries).
- 720p is the sweet spot. weaker phone = `-q 480p`, no shame.
- override any mpv flag you want with `ANI_CLI_PLAYER_FLAGS="--vo=gpu" ani-cli …` (appended after the built-ins, last one wins, you're an adult).

Things to know

- the x11 server check happens at playback time, after you've picked your anime and episode. if termux:x11 is already open it just plays. if not, it asks you to open it, you press enter, it starts the server for you (up to 5 tries, then it gives up and tells you to open the app and run ani-cli again).
- readiness is probed by actually connecting to the display socket. termux:x11's xorg often has NO filesystem socket file (abstract socket only), and naive `[ -S socket ]` checks will confidently tell you x11 is closed while it's right there. this was a real bug. it's fixed. moving on.
- the touch lua and key bindings are embedded inside the single ani-cli file and written out to `${XDG_CACHE_HOME:-~/.cache}/ani-cli-x11/` on each run. delete that folder any time, it regenerates, no drama.
- upstream's `-U` fetches the stock upstream ani-cli from GitHub and patches it over this file — every patch here (X11 player, touch, TUI home, Miruro) goes away. don't. update by replacing the single file with a fresh copy of this build instead.
- `ANI_CLI_PLAYER=android_mpv` restores upstream's mpv-android app player if you ever want the old behaviour back; `-v` instead selects the VLC app player (`android_vlc` on Android). both hand the video to the app (detached) instead of the foreground Termux:X11 window, so no touch gestures/portrait sizing from this build.
- env vars that actually do something here: `ANI_CLI_PLAYER` (player override, e.g. `x11_mpv` is the Android default), `ANI_CLI_PLAYER_FLAGS` (extra mpv flags, appended last), `ANI_CLI_MENU`/`ANI_CLI_MENU_FLAGS` (menu program — default `fzf`; `rofi`/`dmenu` skip the TUI home), `ANI_CLI_MODE` (`sub` default, `dub` = `--dub`), `ANI_CLI_QUALITY`, `ANI_CLI_EXACT=1` (exact title match in the classic flow), `ANI_CLI_DOWNLOAD_DIR`/`ANI_CLI_TMP_DIR` (for `-d`), `ANI_CLI_HIST_DIR`, `ANI_CLI_NO_DETACH`, `ANI_CLI_EXIT_AFTER_PLAY`, `ANI_CLI_DEFAULT_SOURCE` (`search`/`history`/`nextep` — sets the no-flags source). run `ani-cli -h` for the flag equivalents.
- keyboard bindings live in the embedded input.conf — see "Keyboard" and "Exiting the anime" above (←/→ skip ∓10s, q/Esc quits the player back to ani-cli's post-episode menu).
- the video needs the Termux:X11 app open to be *visible*. server running ≠ picture on screen.

License

MIT — see the LICENSE file. (upstream ani-cli itself is GPLv3 and stays that way; this build is a patched derivative of it.)

Made by a human, a phone, and termux doing heavy lifting in the background  (ᵕ—ᴗ—)
