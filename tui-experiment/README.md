# tui-experiment — nicer menus prototype

A copy of the current build (`ani-cli` + `install.sh`, identical except for
the changes below) with a restyled menu layer. The main build in `../ani-cli`
is untouched; nothing is installed or linked by this folder unless you run
its `install.sh` yourself (don't, unless you want the experiment on PATH).

## What changed (only `menu()` + the search prompt)

No new dependencies — `fzf` was already required, it's just dressed up now:

- **Rounded box**: `--border=rounded --margin=1,2 --padding=0,1`, height
  capped at ~70% of the screen instead of full-screen
- **Hint header** (top, dimmed): `↑/↓ navigate · ⏎ select · type to filter · esc quit`
  — swaps to a `tab multi-select` hint in episode menus, and to a short
  `↑↓ move · ⏎ ok · esc quit` under 55 columns (portrait phones), probed via
  `stty size </dev/tty` (not `$COLUMNS`, which goes stale in scripts)
- **`❯` prompt**, `▶` current-line pointer, `●` multi-select marker,
  cyan prompt/pointer, yellow marker, dimmed `8/8` counter inline-right
- Search prompt gets the same `❯` treatment

`ANI_CLI_MENU_FLAGS` is still appended last, so any of this is overridable,
e.g. `ANI_CLI_MENU_FLAGS="--border=sharp --height=50%"`.

Rejected during prototyping: `--border-label` with the prompt as the box
title looked great at 80 columns but **overflowed/broke the top border** with
long prompts (“Playing episode 3 of …”) at 40 columns — see
`screenshots/candidateB-*` vs `candidateA-*`.

## Try it

```
./tui-experiment/ani-cli frieren        # search + episode menus
./tui-experiment/ani-cli                # TUI home (below)
```

## TUI home (`./ani-cli` with no arguments)

Top of screen: `ani-cli` + the current list label (`Trending now`,
`Results for: …`) and a one-line hint. Below it, the
boxed fzf whose prompt is `❯ Search anime:` — the search box — with the
series list under it. Catalogs start as AniList's trending top 50
(title, year, ★score, episode count, genres; no API key needed).

- **Type a title or a genre word** → filters the loaded list live
  (genre words are part of each title line)
- **Type a name with no match** + Enter → searches Miruro for it and
  browses those results instead
- **Enter on a title** → resolves it on Miruro (by AniList id when the
  list came from AniList), opens the episode menu, then plays as usual.
  Esc at the episode menu returns to browsing; Esc at the list quits.

Falls back to the classic search prompt when not interactive, when
AniList is unreachable, or when you pass a query/`-S`/`-e`/`-c`.
Screenshots: `screenshots/home-*.txt`, `screenshots/home40-*.txt`.

## Screenshots (text captures from a pty, fzf 0.75)

In `screenshots/`: `current-anime.txt` (before), `candidateA-*` /
`candidateB-*` (prototypes at 80/40 cols), and `final-*` (this build:
anime, episodes multi-select, post-playback menu, esc-abort, and an
`ANI_CLI_MENU_FLAGS` override). All were driven with real keystrokes
(arrows/tab/enter/esc) and select the correct entries.

## Notes / limits

- Needs a reasonably modern `fzf` (tested: 0.75; `--info=inline-right`,
  `--header-first`, rounded borders). Termux's `fzf` package is current.
- `rofi`/`dmenu` branches are unchanged.
- Promoted: this `ani-cli` is now also the drop-in build at `../ani-cli`
  (kept identical; edit one, copy to the other).
