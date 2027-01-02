# x-short-video

An agent skill for creating crisp, reproducible product videos for X, 16 seconds at most: a seamlessly looping demo by default, a captioned announcement when there is news, one satisfying interaction on a still screen when the aim is reach, or a still-camera macro cut reel for UI libraries and shaders. For Antigravity, Claude Code, Codex, Cursor, and any agent that reads `SKILL.md`.

Most screen recordings fail on X for the same five reasons: widescreen `16:9` makes UI text unreadable on phones, global speedups make pointer and scroll motion feel robotic, erratic side-to-side zooms make viewers dizzy, blurred abstract backdrops look cheap, and abrupt endings break autoplay loops.

This skill defines a stack-agnostic, reproducible style and production workflow for any desktop or web app:

- **Mobile-first framing:** `4:3` (`1440×1080`) or `4:5` (`1080×1350`) with a compact app window floating over the crisp, unblurred official OS default wallpaper, rounded native corners, and a dual-layer drop shadow.
- **Authentic `1.0×` human motion:** Fitts’s-law curved pointer paths, MacBook-style exponential trackpad inertia scrolling, upward-opening menus inside the frame, and zero global speedup.
- **Calm spring-physics zooms:** Critically-damped 2nd-order springs in `log(zoom)` space with analytic anchor framing (no edge-clamp jerks), Catmull-Rom/Lanczos resampling (no text shimmer), and a single deliberate commit into the hero detail rather than dizzy side-to-side panning.
- **Tight pacing without speedup:** Proportional static-hold trimming (CFR-first in `ffmpeg` so VFR holds don’t collapse) to fit the limit of `16.0s`, which the renderer enforces.
- **Seamless looping:** Smooth dissolve back into exact frame `0` (`last frame == first frame`), verified visually and by PSNR.
- **Announcements:** One story with a caption per step on the app’s own page color, and an ending made from the product itself that holds the news for 2 to 3 seconds.
- **One move:** One interaction that changes a shape, repeated and raised, with no camera, no captions and no logo. Made after measuring posts that went far beyond their authors’ followers.
- **Macro cuts:** A succession of still, tightly zoomed (`2.5–3.5×`) hard cuts for UI libraries, shaders, and component kits — one component and one action per cut, identity woven into Frame 0’s effect (never a fake code editor), and a clean return cut looping back to Frame 0.
- **Filmed on screen:** The real app in front, with the Mac’s real pointer, so hover states and menus are in the film. Other apps and notifications aren’t, and moving the mouse ends the take. A native app can be filmed in the background instead when you need your screen.
- **Scripts included:** You describe the pointer in one small file, and the camera and captions in another. A 15-second film renders in about half a minute and checks itself.

## Install

```bash
npx skills add mihaicristianfarcas/x-short-video -g
```

Or with `bunx`:

```bash
bunx skills add mihaicristianfarcas/x-short-video -g
```

Or clone directly into your skills folder:

```bash
git clone https://github.com/mihaicristianfarcas/x-short-video.git ~/.agents/skills/x-short-video
```

## Usage

Once installed, ask your agent inside any project:

> Use the `x-short-video` skill to make a looping 4:3 demo video for X showing `<feature or workflow>` in Light Mode with clean demo data.

Or, when there is news:

> Use the `x-short-video` skill to announce that `<app>` is now `<open source / out / free>`.

The scripts need macOS for desktop apps (with Accessibility and Screen Recording allowed for your terminal), Node 20.11 or newer, `ffmpeg`, and Chromium: `cd scripts && npm ci && npx playwright-core install chromium`.

## What’s inside

| File | What it has |
| --- | --- |
| [SKILL.md](SKILL.md) | The reproducible style spec, the four kinds of video, 5-step production workflow, mandatory QA checklist, and X post/reply strategy |
| [camera-and-motion.md](references/camera-and-motion.md) | Stack-agnostic math for Fitts’s-law cursor paths, trackpad inertia, critically-damped springs, analytic anchor framing, seamless loop dissolve, and CFR-first `ffmpeg` commands |
| [filming-on-screen.md](references/filming-on-screen.md) | How to film a desktop app with the real pointer |
| [background-filming.md](references/background-filming.md) | The exception: a native app that stays behind everything |
| [macos-capture-tips.md](references/macos-capture-tips.md) | Practical macOS notes: recording without the sharing pill, color traps, locating official OS wallpapers, and finding controls through Accessibility |
| [examples](examples) | A loop and an announcement: what the pointer does, and what the camera does. And a one move clip to play with in a browser |
| [scripts](scripts) | Take, record, cut into frames, render and check. `page.mjs` draws a page made for the film |

## License

MIT
