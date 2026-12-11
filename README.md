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
- rotates with your phone and the anime doesn't get cropped into oblivion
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
- Touch controls: tap, double-tap left, double-tap right, that's it, that's the whole tutorial
- Rotation: portrait, landscape, both fine, anime stays visible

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
- Android auto-rotate enabled if you want rotation to actually happen (see rotation section, it's a whole thing)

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

Touch controls

this is the part where you tap the video like a normal person:

- tap anywhere on the screen → pause / resume
- double-tap the left third → -10 seconds
- double-tap the right third → +10 seconds
- double-tap the middle third → fullscreen on/off

a small floating cursor-ish diamond marker appears at the exact spot you tapped, because trust issues. single tap waits ~0.32s before pausing so it can be told apart from the first half of a double-tap (yes, pause feels 0.32s late, that's the tax, youtube pays it too). double-tap seeks fire instantly on the second press. long-presses and drags are ignored.
on-screen text (`Paused`, `+10s`, `-10s`) confirms what just happened. keyboard works too if you have one: space = pause, arrows = ∓10s, f = fullscreen, q = quit, the usual suspects.

Rotation

works in portrait and landscape. the termux:x11 app resizes the x display when you rotate, mpv runs with `--keepaspect-window=yes --keepaspect=yes` forced on so the anime letterboxes instead of getting beheaded, and a little watcher in the embedded lua re-applies fullscreen whenever the window size changes so the picture refits instead of staying dressed as the old orientation.

for this to actually happen you need rotation enabled at two levels:
- Android **auto-rotate** on (quick settings tile, you know the one)
- in the Termux:X11 app preferences, allow rotation / fit resolution to orientation if your build has that toggle

the resize itself is 100% the app's job. this xorg refuses client-side RandR mode switches (`xrandr -s` just fails), so ani-cli cannot and does not try to rotate anything by itself. it just reacts gracefully once the app does its thing.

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
- `ANI_CLI_PLAYER=android_mpv` (or `-v`) restores upstream's android app player if you ever want the old behaviour back.
- keyboard bindings live in the embedded input.conf (space, arrows, f, q, volume, speed stuff).
- the video needs the Termux:X11 app open to be *visible*. server running ≠ picture on screen.

License

MIT — see the LICENSE file. (upstream ani-cli itself is GPLv3 and stays that way; this build is a patched derivative of it.)

Made by a human, a phone, and termux doing heavy lifting in the background  (ᵕ—ᴗ—)
