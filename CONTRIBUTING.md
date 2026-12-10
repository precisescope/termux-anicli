Contributing to termux-anicli

Soooo, you decided to contribute to a single shell file that plays anime on a phone touchscreen? Mmmm?

Well, thanks! (˶ˆᗜˆ˵)

Whether you're fixing a bug, improving something, or adding a feature, contributions are welcome!

Before you start

A few things to keep in mind:

- Please test your code on a real phone running Termux, with the Termux:X11 app.
- Please don't add unnecessary bloat. Nobody likes it. (¬_¬")
- Please don't blindly use AI-generated code. Write code you understand and know how to maintain. (,,>﹏<,,)
- Keep things lightweight and avoid unnecessary dependencies.
- Don't introduce unrelated changes.

Code guidelines

- `ani-cli` is one single file and it stays that way. Everything new (lua, config, helpers) goes inside it, embedded. No sidecar files.
- `install.sh` is bash, `ani-cli` itself is plain POSIX sh (`#!/bin/sh`). No bashisms in `ani-cli`, it has to run everywhere upstream ani-cli runs.
- The touch stuff lives in the embedded Lua inside `ani-cli`, written out to `~/.cache/ani-cli-x11/` at runtime. Edit the embedded copy, not the cached one.
- Keep the patches against upstream ani-cli minimal and focused. Scraping/menus are upstream's job, don't fork that logic here for fun.
- Keep the code readable.
- Avoid unnecessarily complicated implementations.
- Handle errors properly.
- Don't leave unused variables, functions, or debugging code behind.
- Try to follow the existing structure and conventions.

Basically, make your code understandable for the next person who has to read it. >.<

Testing

Before submitting your changes:

1. Run `./install.sh` and check it ends with the dependencies message.
2. Run `sh -n ani-cli` so you know the file at least parses.
3. Run `./ani-cli`, pick an anime and an episode, and check playback actually starts in Termux:X11.
4. Tap the video: single tap pauses, double-tap left/right seeks ∓10s.
5. Rotate the phone both ways and check the anime stays visible.
6. Whenever possible, test on an actual phone running Termux.

Please don't mark something as tested if you haven't actually tested it. ｡°(°¯᷄◠¯᷅°)°｡

Bug reports

Found something broken? That's unfortunate. ( ˶°ㅁ°) !!

When reporting a bug, please include:

- A description of what happened.
- Steps to reproduce the issue.
- Your Android version.
- Your device model.
- Relevant terminal output or error messages.
- Whether the Termux:X11 app was open, and if the prompt-after-selection flow was involved.

The more information you provide, the easier it is to figure out what went wrong.

Pull requests (づ ᴗ _ᴗ)づ♡

Before submitting a pull request:

- Explain what you changed.
- Explain why the change is needed.
- Mention how you tested it.
- Keep your changes focused.
- Make sure your changes don't break existing functionality (menus, history, episode ranges, downloads — the upstream stuff).

Please don't submit massive changes without explaining what they actually do. :P

Small, meaningful contributions are just as welcome as large ones!

Project philosophy

termux-anicli is supposed to stay one lightweight file, simple, and straightforward.

We don't need 50 dependencies to play an episode. We don't need features nobody asked for just to feel busy.

Keep it simple. Keep it functional. Keep it one file.

Contributions are licensed under the MIT license in `LICENSE` (upstream ani-cli code itself remains GPLv3).

ദ്ദി(˵ •̀ ᴗ - ˵ ) ✧

Final note

Thanks for taking the time to contribute to termux-anicli!

Every meaningful contribution is appreciated.

(づ ᴗ _ᴗ)づ♡

— precisescope
