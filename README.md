# ani-cli (termux x11 ver :p)

ani-cli but the anime plays in termux:x11 :P
menus still happen in normal termux like a civilised terminal program, video happens in the x11 window, and you poke the video with your fingers like it's a youtube video that minds its own business ;)

it's literally one file. `~/ani-x11/ani-cli`, symlinked into `$PREFIX/bin/ani-cli`, so you just type `ani-cli` and go.
under the hood it's upstream [ani-cli](https://github.com/pystardust/ani-cli) 5.2.2 with a handful of patches. same search, same episode lists, same history, same sources as desktop ani-cli. the patches just change who plays the video and how you scream at it with your thumbs.

Here's some pros and cons of it ;)

Pros  (˶ˆᗜˆ˵)

- gud
- one file. actually one file
- tap = pause, double-tap sides = skip, you already know how this works
- menus in termux, video in x11, nobody has to watch a terminal render anything
- asks you to open termux:x11 only when it actually needs it, after you pick your episode
- portrait-first: the window fills the vertical display and the anime frame sits centred and whole — letterboxed, never cropped from the sides
- no pulseaudio server cosplay, sound goes through aaudio
- made on an actual phone, inside termux, probably at an unreasonable hour

Cons   (,,>﹏<,,)

- no hardware decoding in this build (see below), so it's software decoding all the way down
- needs the termux:x11 app opened, the script can't install that app for you no matter how much it wants to
- upstream's `-U` self-update would happily overwrite all the patches, so don't
- vibecoders might press enter at the "open termux:x11" prompt without actually opening termux:x11

What does it do?

- Searches anime and shows the results in fzf, in normal termux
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

exactly like desktop ani-cli:
```
ani-cli                  # TUI home: search box on top, trending series list below
ani-cli frieren          # search directly
ani-cli -c               # continue from history
ani-cli --dub one piece
ani-cli -q 720p frieren
ani-cli -e 5-6 frieren
```
after an episode ends you're back in termux with upstream's next / replay / previous / select / change_quality / quit menu. childhood is returning.

the TUI home (plain `ani-cli`, interactive terminal only): a banner with the current list on top, the `Search anime:` prompt in a boxed fzf menu, and trending series below it — each row shows year, score, episode count and genres, so typing a title *or a genre word* (e.g. `action`) filters the list live. Enter on a title opens the episode menu; Enter on a typed name with no match searches Miruro for it and lists those results; Esc at the episode menu goes back to browsing, Esc at the list quits. Passing a query, `-S`, `-e` or `-c` skips the TUI home and uses the classic flow, as does a non-interactive terminal.

Touch controls — the floating pointer

this is the part where you tap the video like a normal person. termux:x11 turns each touch into a mouse click, and a small floating pointer — a little diamond marker — shows at the exact spot you tapped for ~0.45s, so you can see where your taps are landing. you aim the pointer, the player works out what you meant:

- **single tap anywhere → pause / resume.** including the middle of the screen: tap once in the centre and the show pauses (tap again to resume). on-screen text (`Paused` / `Playing`) confirms it.
- **double-tap the left side → back 10 seconds** (`-10s`), and **double-tap the right side → forward 10 seconds** (`+10s`). the sides are the left/right roughly-thirds of the whole window width — in portrait that includes the black bars above/below the letterboxed frame; what matters is where the pointer lands left-to-right.
- **double-tap the middle → fullscreen on/off** (the one centre gesture that is *not* pause; a single centre tap is pause, see above).

fine print, all from the embedded `gestures.lua`: a tap has to start and end near the same spot, so long-presses and drags are ignored (no seeking by dragging). a single tap waits ~0.32s before pausing so it can be told apart from the first half of a double-tap (yes, pause feels 0.32s late, that's the tax, youtube pays it too); double-tap seeks fire instantly on the second press, so double-tapping the sides never pauses/replays first.

Keyboard — recommended for skipping

if you have a keyboard attached, **use ← / → for skipping: ← jumps back 10 seconds and → jumps forward 10 seconds per press** — mash → to skip an intro fast, ← to rewatch a moment. it's the same ±10s as the double-tap sides, smaller taps, no pointer gymnastics. the rest of the embedded `input.conf`, for completeness: space/p = pause, ↑/↓ = volume ±5, m = mute, f = fullscreen, `[`/`]` = speed ∓0.1 (0 or Backspace resets speed to 1), mouse wheel = volume.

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

- the x11 server check happens at playback time, after you've picked your anime and episode. if termux:x11 is already open it just plays. if not, it asks you to open it, you press enter, it starts the server for you.
- readiness is probed by actually connecting to the display socket. termux:x11's xorg often has NO filesystem socket file (abstract socket only), and naive `[ -S socket ]` checks will confidently tell you x11 is closed while it's right there. this was a real bug. it's fixed. moving on.
- the touch lua and key bindings are embedded inside the single ani-cli file and written out to `~/.cache/ani-cli-x11/` on each run. delete that folder any time, it regenerates, no drama.
- upstream's `-U` would overwrite these patches with stock upstream. don't. update by replacing the single file instead.
- `ANI_CLI_PLAYER=android_mpv` restores upstream's mpv-android app player if you ever want the old behaviour back; `-v` instead selects the VLC app player (`android_vlc` on Android).
- keyboard bindings live in the embedded input.conf — see "Keyboard" and "Exiting the anime" above (←/→ skip ∓10s, q/Esc quits the player back to ani-cli's post-episode menu).
- the video needs the Termux:X11 app open to be *visible*. server running ≠ picture on screen.

License

MIT — see the LICENSE file. (upstream ani-cli itself is GPLv3 and stays that way; this build is a patched derivative of it.)

Made by a human, a phone, and termux doing heavy lifting in the background  (ᵕ—ᴗ—)
