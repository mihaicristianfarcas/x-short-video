---
name: x-short-video
description: Create crisp, reproducible product videos for X (Twitter), 16 seconds at most, using real 2x Retina app captures, authentic 1.0x human pointer/trackpad motion and calm spring-physics camera zooms that stay readable on mobile. Makes a seamlessly looping demo on the official OS wallpaper by default, a captioned announcement with a closing line when there is news to tell (a release, open sourcing, a launch), a “one move” clip on one still screen when the aim is reach, or a “macro cuts” reel of still, zoomed-in cuts for UI libraries, shaders, and component kits. Use when asked to make a short X/social demo video, Screen Studio–style walkthrough, announcement video, macro component reel, or news-hook product clip for any desktop, native, or web app. (For dramatic 3D cinema-lit trailers with music/SFX, use cinema-launch-video.)
---

# X Short Video

Produce a reproducible, scroll-stopping, **60 fps** product video for X that feels authentic on desktop and stays effortlessly legible on phones, regardless of the app’s tech stack (native macOS/Windows, Electron, web, CLI, or simulator).

## Length: 16 Seconds at Most

**Never longer than `16.0s`** by default (`12–16s` is the sweet spot; `scripts/render.mjs` refuses a longer film; only go up to `~18–20s` when the person explicitly asks for a longer cut reel). If the story doesn’t fit, leave a step out. Never speed anything up, and never cut the time people need to read.

## Four Kinds

| | **Loop** (default) | **Announcement** | **One move** | **Macro cuts** |
| :--- | :--- | :--- | :--- | :--- |
| **When** | A demo of a workflow | There is news: a release, open sourcing, a launch. The person says “announce”, or the post is the news itself | The aim is reach: “go viral”, “like that post”, a detail people would want to try | A UI library, shader, renderer, or component kit — or when asked for still, zoomed-in cuts in succession |
| **Tells** | One workflow, shown | One story in 3–4 steps, then the news | Nothing. One interaction that feels good, done several times | `4–6` hard-cut vignettes (`2–3s` each), one component and one action per cut |
| **Ground** | Official OS wallpaper, crisp | The app’s own page color, one step darker around the window | One plain, near-white (or near-black) color | Full-bleed scene that tests the material/component; no fake app chrome |
| **Camera** | One glide in, one out | The same | Never moves | Still (`0` pan/zoom), hard cuts, tight macro scale (`2.5–3.5×`) |
| **Words** | None on the picture | One caption per step | None. The post’s text is the caption | None — except the project’s name inside Frame 0’s effect when there is no app chrome |
| **End** | Last frame is the first one | The news and one address, held for `2–3s` | Last frame is the first one | Return cut to Cut 1’s exact Frame 0 (no end card) |

When unsure, make the loop. The style spec below is for the first two. What only an announcement does is in [Announcements](#announcements), a one move clip follows [One Move](#one-move), and a still-cut component reel follows [Macro Cuts](#macro-cuts), which win wherever they differ.

---

## The Reproducible Style Spec

Follow these seven rules so every video shares the same calm, editorial, high-craft look:

### 1. Mobile-First Aspect Ratio & Compact Window Sizing
- **Default to `4:3` (`1440×1080`)** — or `4:5` (`1080×1350`) for tall mobile/vertical UIs. **Avoid `16:9` widescreen** for X UI demos: on mobile feeds it shrinks interface text until it is unreadable.
- **Size the app window compactly before recording** (near its minimum comfortable width, roughly `4:3` proportion, e.g. `820×640` pt on a 2× Retina display). Compact windows make native UI typography 30%+ larger relative to frame width *before* any zoom.

### 2. Crisp Light Framing & Official OS Wallpaper (Loops)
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
- **The pressed button is the point.** Its words aren’t covered by the pointer, it is in the picture well before the click, and the camera stands still from before the press until the result has been read.
- **No unnecessary reverse scrolling:** Size the window so lists/buttons are visible without pre-scrolling, and ensure every scroll moves smoothly in **one** direction.
- **Keep menus inside the frame:** Position the window on screen so native popovers/dropdowns open *inside* the capture region (e.g., lower on screen so bottom-bar menus pop upward into the window).
- **Show what the pointer does:** hover states, menus, popovers and the pointer’s own shape are part of a real app. That is why you film on screen (Step 3).
- **Clean capture & state:** `stage.sh` leaves other apps, notifications and the OS "window sharing" pill out of the picture. Reset persisted demo state (rules, toggles, filters) before every take.

### 5. Calm, Zero-Dizziness Camera Choreography
Zoom exists to **guide the viewer’s eye and make text readable on phones** — never to show off camera motion.
- **No side-to-side ping-ponging:** Keep the camera **centered** (`1.00×` to a gentle `1.10–1.12×`, zero horizontal panning) during opening navigation and full-width bar/tab clicks so **every clicked control stays visibly inside the frame**.
- **Commit once to the focal column:** After entering the target view, make **one** smooth glide into the primary content column (`~1.40–1.50×`), deepen straight in (`~1.85–2.00×`, minimal horizontal shift) for the hero payload/detail so mobile viewers can read every line effortlessly, drift vertically if needed for a closing action (`~1.70–1.85×`), then pull gracefully back to `1.00×` centered.
- **Smooth camera math (mandatory — see [references/camera-and-motion.md](./references/camera-and-motion.md)):**
  - Interpolate `log(zoom)` and normalized viewport anchors `(ax, ay) ∈ [0, 1]` through a **critically-damped 2nd-order spring** ($\zeta = 1.0$, $C^2$ continuous velocity and acceleration).
  - Use **analytic anchor framing** (`vx = ax * (W - viewW)`, `vy = ay * (H - viewH)`). **Never** clamp viewport edges after interpolating — edge-clamping causes harsh velocity-wall jerks near `1.0×`.
  - Composite on a **supersampled canvas** (`~1.6–2.0×` output size) and resample with **Catmull-Rom bicubic or Lanczos filtering** (never bilinear, which causes text shimmer during slow glides).

### 6. Pacing & Proportional Static-Hold Trimming
- **Nothing to read goes by in a second.** A screen with a few words stands for at least `1.3s` after everything on it has arrived, a sentence `2.5s`. When that doesn’t fit, take a step out, and never shorten them all a little.
- **Linger longer on plain-language explanations (`2–3s`)** than on dense technical payloads (`2–2.5s` including scroll-in).
- **Tighten duration without speedup:** Record comfortably at `1.0×`, log exact wall-clock timestamps for every interaction, and trim excess runtime **proportionally from static idle holds only** (more from long holds, less from short holds) so every interaction stays at native `1.0×`.
- **Avoid the FFmpeg VFR trim bug:** Screen recorders produce variable-frame-rate (VFR) captures with sparse packets during static holds. **Always normalize to constant 60 fps (`fps=60`) BEFORE splitting/trimming/concatenating**, or trims will silently collapse hold durations.

### 7. Seamless Loop (`last frame == first frame`, Loops)
- At the end of the take, navigate back to the opening screen and park the cursor at its exact starting position while the camera pulls smoothly back to `1.00×` centered.
- Over the final `0.55–0.70s`, cross-dissolve smoothly (quintic `smootherstep`) into a captured snapshot of exact **frame `0`** so any transient toasts, timestamps, or live charts resolve cleanly and the final frame matches frame `0` seamlessly.

---

## Announcements

Only when there is news. Everything else in the style spec still holds: real app, `1.0×` motion, calm camera, 16 seconds.

- **One story, not a list of features.** Follow one thing through the app (one suspicious program, one file, one customer) in **3–4 steps**. The features are what happens to it. Name the ones that didn’t fit in your report, don’t squeeze them in.
- **One caption per step**, because people watch muted. A few plain words for what the viewer can do (“Read what it sent”), `~68px` at `1440` wide, always in the same place at the top left, where the app’s text begins. The first caption is there on **frame 0**: X shows that frame before anything plays.
- **The app’s own ground.** No wallpaper, since large words don’t read on it. Use the app’s page color, and one step darker around the window. When the camera goes in, the page fills the picture and the window’s edge disappears. Content that scrolls up fades out below the caption.
- **The ending is made from the product.** Something the viewer has been looking at becomes the mark: a line of the app runs on and turns into the icon, a list folds into the logo. Look for it before you write the storyboard, since the last step has to lead to it. If the product has nothing like that, let the app fade and the words come in. Never force it, and never use a logo sting that could belong to anyone.
- **Then the news, in one sentence, and one address.** Hold both for `2–3s`. No list of features, no “Introducing”, no exclamation mark.
- It doesn’t loop, so no dissolve. The end stands still instead.

---

## One Move

For reach, not for explaining. It comes from three posts that were measured frame by frame, two that went far beyond their authors’ followers and one that didn’t. That is a small sample: treat this as a good first bet, not as a law.

| | Went far (273 views per follower) | Went far (17) | Didn’t (0.3) |
| :--- | :--- | :--- | :--- |
| Length, format | 11.2 s, 4:3 | 11.4 s, 4:3 | 30.6 s, 16:9 |
| Screens, camera | 1, still | 1, still | 4, flies between them |
| Moved by | a pointer | a pointer | nobody |
| Changes | 12, one a second | 6, one every 2 s | nearly always moving (71% of frames) |
| Picture that changes at once | 0.4% | 0.7% | 1.1% |
| The post | how it feels | “I designed …”, with a stake | a lesson |

- **Few things on screen isn’t what they share.** The second one is dense, with about 60 labels. But nobody has to read them: one colored shape in the middle says everything. So ask “what does the eye follow?”, and not only “how much is there?”. One shape, and everything else gray.
- **One verb.** Say the whole film in one: merge, cut, drain, fold. If it needs an “and then”, it’s a loop or an announcement.
- **The verb changes a shape, not a state.** Two forms flow into one, a thick band becomes a thread. A toggle, a color change or a new page isn’t enough. Look closely at the `0.3–0.5s` of the change, because that is what people watch again: neighbors give way, the edge overshoots a little and settles.
- **Cause and effect sit under the pointer.** The change starts within `0.1s` of the press and from that very spot. So the viewer feels the hand.
- **Repeat it, and raise it.** Once to understand, once the other way round, then several in one stroke, then all at once (“Clear”, “Turn off all”). `6–12` changes in `9–12s`, with `0.3–1s` of stillness between them. In the longest pause nothing moves.
- **One number counts along,** small and in a corner. It gives the play a meaning.
- **Frame 0 already has the shape in it,** half done. Never an empty state, a title or a logo.
- **The thing fills `85–95%` of the width.** No window buttons, no wallpaper, no frame within a frame, unless the window is the subject.
- **Everybody knows the object.** A calendar needs no explanation. If yours needs one, find the everyday thing in it: a string, a tap, a switch.
- **The product’s name isn’t in the film.** It goes into the first reply.
- **The post is one line,** about how it feels or what is at stake, in the person’s own voice. Never a list of features and never a lesson.

**It may be a prototype.** An interaction like this often doesn’t exist yet, so here a page built for the film is fine. Then the post has to say that it’s an idea (“what if blocking an app felt like this”), and must never show it as something the product does today. Better still, build it into the product first. `scripts/page.mjs` draws such a page frame by frame, so every frame is exact. [examples/one-move.html](./examples/one-move.html) is one to start from: lines that are cut with a stroke, with a string’s physics, a hand that follows a story, and a pattern that fits the loop. Open it in a browser and play with it, which is the quickest way to find out whether the verb feels good.

```bash
node $S/page.mjs one-move.html sheet look.png 0 1.5 3.4 6.8   # single moments
node $S/page.mjs one-move.html clip.mp4                       # the film, and whether it loops
```

**Drawn large beats the real window here.** The same move was made both ways, as a page and filmed in the app, and the person chose the page: one app, one fan of lines, two sizes of text. A real window brings a header, other rows and small type along. When the names on screen are real, every one of them has to be true, with a source, and what nobody has seen stays out.

**Before rendering, three tests.** Cover everything but the shape: does it still make sense? Shrink it to `390px`: does the eye know where to look? Play it three times in a row: would you watch it a fourth time? If not, the verb is wrong, and no polish helps.

---

## Macro Cuts

For UI libraries, shaders, renderers, or multi-component craft demos where one workflow window hides the detail and one single move isn’t enough to show range.

- **One component, one action, still camera.** Each cut runs `2.0–2.8s` at tight macro scale (`2.5–3.5×` logical scale) so the component fills the frame and reads clearly on a phone. Hold `0.2–0.3s` before moving so the eye lands on the control, perform one clear interaction at `1.0×`, hold `0.3–0.5s` after it settles, then hard-cut cleanly to the next scene.
- **Frame 0 names the thing inside the medium — never a fake editor.** When a library or shader has no recognizable app chrome and the viewer needs to know what it is on Frame 0 (X’s frozen thumbnail), **never** put a fake dark IDE, code window, terminal splash, or title card on Frame 0. Instead, let the real material or effect act directly on the name on Frame 0 (already mid-state, e.g., a glass lens refracting the language or library name over the opening scene).
- **No end card — loop via a return cut.** Pure craft reels feel sharper when they loop back cleanly. Make the final cut (`~1.5–2.0s`) return to Cut 1’s exact scene and glide the hero element back to its exact Frame 0 position so `last frame == first frame` naturally without a cross-dissolve hack.
- **Render natively at macro scale when you own the renderer.** Rather than screen-capturing a small window and scaling it up, build a small isolated offscreen harness (in scratch or a demo branch, never on `main`) that drives the real library at output pixel resolution with high logical scale (e.g., `640×360 pt` @ `3×` → `1920×1080`, or `480×360 pt` @ `3×` → `1440×1080`), stepping exact `dt = 1/60` and piping raw RGBA frames straight to `ffmpeg` (see [references/camera-and-motion.md](./references/camera-and-motion.md)). Always inspect rendered frames after raising logical scale — larger `scale` changes physical pixel radii (`blur * scale`) and can push thin effects past shader/downsample thresholds.
- **Macro zoom puts animation physics under a microscope.** Spring overshoot, wobble, or close recoil that feels harmless in a small window looks cartoonish at `3×` on a still camera. When macro inspection exposes bouncy or jarring settles in the real component, fix the component’s springs (on the feature/demo branch) rather than hiding it in post.

---

## End-to-End Workflow

The scripts do the pointer, the recording, camera, captions, loop, colors and encoding. You write two small files: the **story** (what the hand does, [examples/story.txt](./examples/story.txt) or [examples/announcement.txt](./examples/announcement.txt)) and the **film file** (what the camera does, [examples/loop.js](./examples/loop.js) or [examples/announcement.js](./examples/announcement.js)). Their comments explain every value.

```bash
S=~/.claude/skills/x-short-video/scripts         # if node_modules is missing (each install clears it): (cd $S && npm ci)
$S/stage.sh com.example.app list                 # what is in the window, and where. nothing comes to the front
$S/stage.sh com.example.app story.txt raw.mov    # the take, on screen with the real pointer. says when each click was
node $S/frames.mjs raw.mov frames 0.50-12.50     # pictures, 60 a second. more parts cut what stands still
node $S/render.mjs film.js sheet sheet.png       # 12 moments. with seconds after it, only those
node $S/render.mjs film.js edges edges.png 3.6   # makes a wrong shade or a leftover edge visible
node $S/render.mjs film.js out.mp4               # the film, and its checks. about half a minute
```

Needs Node 20.11, `ffmpeg`, and Playwright’s Chromium (`npx playwright-core install chromium`, or `CHROME_CHANNEL=chrome` to use an installed Chrome).

### Step 1: Storyboard & Timing Budget (Target `12–16s`, Never Above)
Map out **3–5 clear beats** before touching code. For a loop:
1. **Hook (`0–1.5s`, wide `1.0×`):** Opening state on the OS backdrop, with visually distinctive UI or a clear anomaly/status badge.
2. **Navigate & Explain (`1.5–5s`, centered `1.0–1.12×`):** Open the hero item, let viewers read the plain-language summary, and visibly click the key step/tab.
3. **Reveal & Hero Detail (`5–10s`, single glide `~1.45×`, then straight in to `~1.9×`):** The headline unclipped, then one smooth scroll into the mobile-readable proof.
4. **Payoff Action (`10–13s`, vertical drift `~1.75×`):** One-click resolution (block, fix, ship, export) + confirmation feedback.
5. **Loop Out (`13–15s`, pull back to `1.0×`):** Return to the opening state and dissolve into frame `0`.

For an announcement: 3–4 steps of `2–4s` with a caption each, done by `~13s`, then `~1s` for the mark to form and `2–3s` for the news.

### Step 2: Prepare Isolated Demo State
- If custom demo data is needed, create or switch to a dedicated demo branch / temporary worktree so `main` stays clean.
- Reset any persisted state (rules, filters, window frame) before each capture.

### Step 3: Capture at Native `1.0×` with Logged Timestamps
**Film on screen, in the foreground.** Only there an app is what people know: rows light up under the pointer, menus open, the window is active. Take the first that fits:

1. **A desktop app:** `stage.sh` brings it to the front, moves the real pointer, clicks, scrolls and records. See [references/filming-on-screen.md](./references/filming-on-screen.md). The pointer is in the recording, so the film file has `clicks` and no `pointer`.
2. **A web page:** film it frame by frame in a headless browser and save the pictures as `frames/0000.png`. Hover works there too, and no screen is needed.
3. **In the background**, only when the person needs their screen meanwhile or asked that nothing comes to the front, and the app is native and you can build it. It has no hover and no menus. See [references/background-filming.md](./references/background-filming.md).

**Before each take on screen, say in one sentence** that the screen and the pointer are yours for so many seconds, and that moving the mouse ends the take. Being asked for the video is enough to go ahead, unless the person said that nothing may come to the front. Prepare everything first with `list` and `still`, which leave the screen alone, so that two takes are enough: a first one to see where menus open and how long things take, and the real one.

Whichever it is: every click is a real click on the real app, and its exact time is logged (`2.102 click 120 200`), because the camera, and a drawn pointer, have to meet it. Say in your report which parts were added afterwards.

### Step 4: Write the Film File & Render
1. Cut static holds proportionally with more parts in `frames.mjs`. It brings the recording to 60 fps **before** it cuts, and keeps the colors exactly as they were on screen.
2. Write `views`, `clicks` (or `pointer`, for a recording without one) and, for an announcement, `captions` and `ending`. Times come from the log, minus where the first part begins.
3. Look at `sheet` and fix the weakest moment, again and again. It takes seconds, so most of the work belongs here. Then render.

### Step 5: Mandatory Visual & Technical QA
Do not deliver the video until every check passes:
- **What `render.mjs` says:** nothing with a `✗`. It checks the length, clicks that are outside the picture or come before the pointer, captions that are too wide, and the loop. Its line from `ffprobe` has the exact resolution (`1440,1080` for 4:3), `yuv420p`, `60/1`, a duration of **16 s or less**, and the frame count.
- **Timeline frame inspection (1–2 fps across full video, plus 8–15 fps on animated settles):**
  - Opening frame is clean, balanced, and uncropped.
  - Every screen transition has a visible mouse glide + click (no silent keyboard jumps or ~10px stationary clicks), and every clicked control (tabs, stops, buttons, back buttons, menu items) is **visibly inside the frame** when clicked.
  - Scrub every animated open, close, and settle window at **`8–15 fps`**: a `1–2 fps` sheet completely hides `150–250 ms` overshoot, recoil hops, or mid-morph glitches.
  - Zero clipped headlines/URLs on the right edge.
  - Zero reverse/upward scroll glitches or stray I-beam cursors resting on search fields or selectable text/code.
  - Hero text/code is comfortably readable at phone width.
- **Loop check (loops):** Frame `0` and frame `N-1` match visually and by PSNR (`> 40 dB`).
- **Edge check (announcements):** In `edges`, everything that is only page is black. A faint rectangle there is a shade that’s one step off, and on a phone at night people see it.
- **Time to read:** Go through the sheet and write down how long each screen stands after it has arrived. Nothing with words is under `1.3s`.
- **Pressed buttons:** Look at the frame of every click at phone size. You can read what is pressed, and nothing covers it.
- **Words (announcements):** Each caption can be read twice before it goes. The news stands still for `2–3s`.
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
- [Filming on Screen](./references/filming-on-screen.md)
- [Filming in the Background](./references/background-filming.md)
- [macOS Capture & Wallpaper Reference](./references/macos-capture-tips.md)
