---
name: x-short-video
description: >-
  Create crisp, reproducible, looping 15–22s product demo videos for X (Twitter)
  using real 2x Retina app captures, authentic 1.0x human pointer/trackpad motion,
  official OS wallpaper framing, and calm spring-physics camera zooms that stay
  readable on mobile. Use when asked to make a short X/social demo video,
  Screen Studio–style walkthrough, or news-hook product clip for any desktop or
  web app. (For dramatic 3D cinema-lit trailers with music/SFX, use cinema-launch-video.)
---

# X Short Video

Produce a reproducible, scroll-stopping **15–22s** (`20.0s` sweet spot), **60 fps**, seamlessly looping product demo for X that feels authentic on desktop and stays effortlessly legible on phones — regardless of the app’s tech stack (native macOS/Windows, Electron, web, CLI, or simulator).

---

## The Reproducible Style Spec

Follow these seven rules so every video shares the same calm, editorial, high-craft look:

### 1. Mobile-First Aspect Ratio & Compact Window Sizing
- **Default to `4:3` (`1440×1080`)** — or `4:5` (`1080×1350`) for tall mobile/vertical UIs. **Avoid `16:9` widescreen** for X UI demos: on mobile feeds it shrinks interface text until it is unreadable.
- **Size the app window compactly before recording** (near its minimum comfortable width, roughly `4:3` proportion, e.g. `820×640` pt on a 2× Retina display). Compact windows make native UI typography 30%+ larger relative to frame width *before* any zoom.

### 2. Crisp Light Framing & Official OS Wallpaper
- **Prefer Light Mode** when the app supports it — light UI stands out crisply in dark/dim X feeds and reads clearly outdoors on phones. (Use Dark Mode if the product is dark-only or the user asks for it.)
- **Frame the window with balanced padding (`82–88%` canvas width)** over the **crisp, unblurred official OS default wallpaper** matching the theme. Do not use muddy blurred gradients or loud decorative backdrops that compete with the UI.
- Apply clean native rounded window corners, a **dual-layer drop shadow** (wide soft ambient shadow + tighter grounding contact shadow), and a subtle 1px edge hairline so the window sits naturally on the wallpaper.

### 3. Real Product, Safe & Authentic Demo Data (Git-Isolated)
- Always record the **real running application** at 2× Retina (`60–120 fps`). Never fake HTML re-creations and never expose real personal/user data in recordings.
- **Match reality when tying into news or real workflows:** If recreating a real-world event, bug, or protocol, verify the exact public endpoint paths, parameter keys, headers, payload shapes, and trigger timing against raw published artifacts rather than abbreviating keys or synthesizing artificial cadence (e.g., fixed-interval timers that trigger unintended beaconing alerts on user-driven events).
- **Keep demo code off `main`:** Put any temporary demo scenarios, mock icons, or compile flags on a **dedicated git branch** (built from an isolated worktree if needed) so `main` stays untouched.

### 4. Authentic `1.0×` Human Motion (Never Global Speedup)
Speeding up an entire screen recording (`1.5×–2×`) makes pointer moves twitchy, scrolling mechanical, and the app’s own native animations feel cheap. Always record and play back motion at **`1.0×` native real time**:
- **Cursor motion & visible clicks:** Use asymmetric Fitts’s-law easing (natural wrist acceleration + long soft homing deceleration), a subtle organic curved Bezier arc, distance-scaled duration (`0.48–0.85s`), brief hover settle (`0.18–0.30s`) before clicking, and natural click dwell (`~65–75ms`). Every screen transition must be visibly driven by a real mouse glide and click — never use invisible keyboard shortcuts (`Escape`, `Cmd+[`) to navigate back, and if the newly opened view places the next click target within ~20px of where the pointer already sits, glide the cursor into open whitespace during the reading beat so the subsequent move onto the next control is unmistakable. Park the cursor in empty padding/margins (not over hidden search fields or selectable code/hex blocks) so it stays a clean arrow and never shows a stray I-beam over text.
- **Scrolling:** Model real trackpad momentum (brief finger ramp-in followed by exponential coast-to-stop deceleration), never linear or symmetric smoothstep scrolling.
- **No unnecessary reverse scrolling:** Size the window so lists/buttons are visible without pre-scrolling, and ensure every scroll moves smoothly in **one** direction.
- **Keep menus inside the frame:** Position the window on screen so native popovers/dropdowns open *inside* the capture region (e.g., lower on screen so bottom-bar menus pop upward into the window).
- **Clean capture & state:** Record a screen region rather than a single-window share stream (avoids OS "window sharing" overlay pills), and reset persisted demo state (rules, toggles, filters) before every take.

### 5. Calm, Zero-Dizziness Camera Choreography
Zoom exists to **guide the viewer’s eye and make text readable on phones** — never to show off camera motion.
- **No side-to-side ping-ponging:** Keep the camera **centered** (`1.00×` to a gentle `1.10–1.12×`, zero horizontal panning) during opening navigation and full-width bar/tab clicks so **every clicked control stays visibly inside the frame**.
- **Commit once to the focal column:** After entering the target view, make **one** smooth glide into the primary content column (`~1.40–1.50×`), deepen straight in (`~1.85–2.00×`, minimal horizontal shift) for the hero payload/detail so mobile viewers can read every line effortlessly, drift vertically if needed for a closing action (`~1.70–1.85×`), then pull gracefully back to `1.00×` centered.
- **Smooth camera math (mandatory — see [references/camera-and-motion.md](./references/camera-and-motion.md)):**
  - Interpolate `log(zoom)` and normalized viewport anchors `(ax, ay) ∈ [0, 1]` through a **critically-damped 2nd-order spring** ($\zeta = 1.0$, $C^2$ continuous velocity and acceleration).
  - Use **analytic anchor framing** (`vx = ax * (W - viewW)`, `vy = ay * (H - viewH)`). **Never** clamp viewport edges after interpolating — edge-clamping causes harsh velocity-wall jerks near `1.0×`.
  - Composite on a **supersampled canvas** (`~1.6–2.0×` output size) and resample with **Catmull-Rom bicubic or Lanczos filtering** (never bilinear, which causes text shimmer during slow glides).

### 6. Pacing & Proportional Static-Hold Trimming
- **Linger longer on plain-language explanations (`3–4s`)** than on dense technical payloads (`2.5–3s` including scroll-in).
- **Tighten duration without speedup:** Record comfortably at `1.0×`, log exact wall-clock timestamps for every interaction, and trim excess runtime **proportionally from static idle holds only** (more from long holds, less from short holds) so every interaction stays at native `1.0×`.
- **Avoid the FFmpeg VFR trim bug:** Screen recorders produce variable-frame-rate (VFR) captures with sparse packets during static holds. **Always normalize to constant 60 fps (`fps=60`) BEFORE splitting/trimming/concatenating**, or trims will silently collapse hold durations.

### 7. Seamless Loop (`last frame == first frame`)
- At the end of the take, navigate back to the opening screen and park the cursor at its exact starting position while the camera pulls smoothly back to `1.00×` centered.
- Over the final `0.55–0.70s`, cross-dissolve smoothly (quintic `smootherstep`) into a captured snapshot of exact **frame `0`** so any transient toasts, timestamps, or live charts resolve cleanly and the final frame matches frame `0` seamlessly.

---

## End-to-End Workflow

### Step 1: Storyboard & Timing Budget (Target `18–22s`)
Map out **4–6 clear beats** before touching code:
1. **Hook (`0–2s`, wide `1.0×`):** Opening state on the OS backdrop — visually distinctive UI or clear anomaly/status badge.
2. **Navigate & Explain (`2–8s`, centered `1.0–1.12×`):** Open the hero item, let viewers read the plain-language summary, and visibly click the key step/tab.
3. **Reveal (`8–12s`, single glide `~1.45×`):** Frame the headline/endpoint unclipped.
4. **Hero Detail (`12–15s`, straight zoom `~1.9×`):** One smooth downward scroll into the mobile-readable proof/payload.
5. **Payoff Action (`15–18s`, vertical drift `~1.75×`):** One-click resolution (block, fix, ship, export) + confirmation feedback.
6. **Loop Out (`18–20s`, pull back to `1.0×`):** Return to opening state and dissolve into frame `0`.

### Step 2: Prepare Isolated Demo State
- If custom demo data is needed, create or switch to a dedicated demo branch / temporary worktree so `main` stays clean.
- Reset any persisted state (rules, filters, window frame) before each capture.

### Step 3: Capture at Native `1.0×` with Logged Timestamps
- Drive the real UI with a scripted choreographer (see [references/camera-and-motion.md](./references/camera-and-motion.md) for the Fitts’s-law pointer + trackpad inertia formulas, and [references/macos-capture-tips.md](./references/macos-capture-tips.md) for macOS capture specifics).
- Resolve targets dynamically (Accessibility / DOM selectors) rather than fragile hardcoded screen coordinates, and print exact wall-clock timestamps (`[04.86s] click_...`) for every beat so camera spring targets align to the hundredth of a second.

### Step 4: Trim Static Holds (If Needed) & Composite
1. Normalize VFR → CFR `60 fps` first, then trim static holds proportionally to hit the exact target duration (e.g., `20.00s` = `1,200` frames).
2. Composite the rounded, shadowed window over the crisp official OS wallpaper on a supersampled canvas, applying the critically-damped spring camera + bicubic/Lanczos resampling + end-of-clip dissolve to exact frame `0`.
3. Encode for X: `H.264 High` (`level 4.2`), `yuv420p`, `60 fps`, `crf 15–16`, `-maxrate 16M -bufsize 32M`, `-movflags +faststart`.

### Step 5: Mandatory Visual & Technical QA
Do not deliver the video until every check passes:
- **`ffprobe` check:** Exact resolution (`1440×1080` for 4:3), exact `60/1` fps, `yuv420p`, exact target duration & frame count.
- **Timeline frame inspection (1–2 fps across full video):**
  - Opening frame is clean, balanced, and uncropped.
  - Every screen transition has a visible mouse glide + click (no silent keyboard jumps or ~10px stationary clicks), and every clicked control (tabs, stops, buttons, back buttons, menu items) is **visibly inside the frame** when clicked.
  - Zero clipped headlines/URLs on the right edge.
  - Zero reverse/upward scroll glitches or stray I-beam cursors resting on search fields or selectable text/code.
  - Hero text/code is comfortably readable at phone width.
- **Loop check:** Verify frame `0` and frame `N-1` match visually and by PSNR (`> 40 dB`).
- **Git hygiene:** Confirm temporary worktrees/build folders are removed and `main` is clean of demo-only edits.

---

## Companion X Post Guidelines

When drafting the X post alongside the video:
- **Stay technically bulletproof:** Highlight the concrete wedge your video proves; never overclaim automated behavior that technical readers can poke holes in.
- **Main post = hook + video only:** Keep external URLs out of the main tweet so X doesn’t throttle distribution.
- **First reply = link + transparency:** Put the product URL, key measured stats, and a one-line note if demo/recreated traffic was used.

---

## References
- [Camera Math, Pointer/Scroll Physics & FFmpeg Pipeline](./references/camera-and-motion.md)
- [macOS Capture & Wallpaper Reference](./references/macos-capture-tips.md)
