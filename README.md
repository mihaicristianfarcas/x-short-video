# x-short-video

An agent skill for creating crisp, reproducible, seamlessly looping 15–22 second product demo videos for X — for Antigravity, Claude Code, Codex, Cursor, and any agent that reads `SKILL.md`.

Most screen recordings fail on X for the same five reasons: widescreen `16:9` makes UI text unreadable on phones, global speedups make pointer and scroll motion feel robotic, erratic side-to-side zooms make viewers dizzy, blurred abstract backdrops look cheap, and abrupt endings break autoplay loops.

This skill defines a stack-agnostic, reproducible style and production workflow for any desktop or web app:

- **Mobile-first framing:** `4:3` (`1440×1080`) or `4:5` (`1080×1350`) with a compact app window floating over the crisp, unblurred official OS default wallpaper, rounded native corners, and a dual-layer drop shadow.
- **Authentic `1.0×` human motion:** Fitts’s-law curved pointer paths, MacBook-style exponential trackpad inertia scrolling, upward-opening menus inside the frame, and zero global speedup.
- **Calm spring-physics zooms:** Critically-damped 2nd-order springs in `log(zoom)` space with analytic anchor framing (no edge-clamp jerks), Catmull-Rom/Lanczos resampling (no text shimmer), and a single deliberate commit into the hero detail rather than dizzy side-to-side panning.
- **Tight pacing without speedup:** Proportional static-hold trimming (CFR-first in `ffmpeg` so VFR holds don’t collapse) to hit an exact target runtime such as `20.0s`.
- **Seamless looping:** Smooth dissolve back into exact frame `0` (`last frame == first frame`), verified visually and by PSNR.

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

> Use the `x-short-video` skill to make a looping 20-second 4:3 demo video for X showing `<feature or workflow>` in Light Mode with clean demo data.

## What’s inside

| File | What it has |
| --- | --- |
| [SKILL.md](SKILL.md) | The reproducible style spec, 5-step production workflow, mandatory QA checklist, and X post/reply strategy |
| [camera-and-motion.md](references/camera-and-motion.md) | Stack-agnostic math for Fitts’s-law cursor paths, trackpad inertia, critically-damped springs, analytic anchor framing, seamless loop dissolve, and CFR-first `ffmpeg` commands |
| [macos-capture-tips.md](references/macos-capture-tips.md) | Practical macOS notes: region capture without sharing pills, locating official OS wallpapers dynamically, Light Mode flags, and Accessibility target logging |

## License

MIT
