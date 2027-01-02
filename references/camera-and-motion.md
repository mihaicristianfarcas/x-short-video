# Camera Math, Motion Physics & FFmpeg Pipeline

`scripts/film.html` and `scripts/render.mjs` already do the camera, the drawn pointer, the dissolve, the colors and the encoding. `scripts/stage.swift` does the real pointer and the scrolling (sections 1 and 2). Read this to change them, or to rebuild them for another system.

Stack-agnostic formulas and commands behind the `x-short-video` style. Implement the pointer/scroll driver and GPU compositor in whatever language fits the platform (Swift/CoreImage, Python/OpenGL/Metal, Node/WebGL, etc.).

---

## 1. Human Pointer Physics (Fitts's Law + Organic Arc)

Avoid linear interpolation or symmetric ease-in-out on cursor paths. Real hand motion accelerates smoothly off the start, arcs slightly with wrist rotation, and decelerates gently while homing onto a target.

### Duration Scaling (Fitts's Law)
Scale travel time logarithmically with pixel distance `dist`:

```text
duration = clamp(0.32 + 0.14 * log2(max(16, dist) / 14), 0.46, 0.88)   // seconds
```

### Asymmetric Homing Easing
Blend a smooth start into a long ease-out tail (`t ∈ [0, 1]`):

```text
easeIn  = t^2 * (3 - 2*t)
easeOut = 1 - (1 - t)^3.4
blend   = min(1, t / 0.35)
u       = easeIn * (1 - blend) + easeOut * blend
```

### Subtle Curved Trajectory
Evaluate a quadratic Bezier from `start` to `end` with a perpendicular control offset `bend = min(38, dist * 0.11) * arcSign`:

```text
ctrl = (start + end) / 2 + perpendicularUnit(end - start) * bend
pos(u) = (1-u)^2 * start + 2*(1-u)*u * ctrl + u^2 * end
```

### Natural Pacing Constants
- Sample using wall-clock elapsed time (`~120 Hz`), never fixed sleep counts that drift under load.
- Hover settle before click: `0.18–0.30 s`.
- Click press-to-release dwell: `65–75 ms`.

---

## 2. Trackpad Inertia Scrolling

Real trackpad scrolling starts briskly and coasts exponentially to a soft stop. Use a sub-pixel fractional accumulator so low-velocity tail frames emit clean integer pixel deltas without stuttering:

```text
k    = 4.6                       // exponential decay constant
norm = 1 - exp(-k)
// t ∈ [0, 1] over duration (~0.85–1.05 s)
if t < 0.08:
    progress = (t / 0.08)^2 * ((1 - exp(-k * 0.08)) / norm)
else:
    progress = (1 - exp(-k * t)) / norm

targetPx = totalPixels * progress
delta    = trunc(targetPx - sentPx)
if abs(delta) >= 1:
    emitScrollPixels(-delta)     // sign per platform convention
    sentPx += delta
```

---

## 3. Smooth Camera Physics (Zero Jerks, Zero Shimmer)

### Critically-Damped 2nd-Order Spring ($\zeta = 1.0$)
Simulate camera state at exact output framerate (`dt = 1 / 60`). Step `log(zoom)` (so zoom rate feels perceptually uniform across scales) and normalized anchors `(ax, ay)`:

```text
// Exact analytical step (unconditionally stable, C2 continuous):
e     = exp(-omega * dt)
diff  = x - target
nextX = target + (diff + (v + omega * diff) * dt) * e
nextV = (v - omega * (v + omega * diff) * dt) * e
```

Recommended `omega` values (at `1.0×` speed):
- `2.6–3.0 rad/s` — gentle wide framing shift
- `3.2–3.5 rad/s` — primary push into content / hero detail
- `3.6–4.8 rad/s` — crisp closing pull-back to `1.0×` before loop dissolve

### Analytic Anchor Framing (No Edge-Clamp Walls!)
Never compute a viewport from a focal center and then clamp `vx = clamp(vx, 0, W - viewW)`. Hitting the clamp wall mid-zoom instantly zeroes horizontal velocity and creates a visible jerk.

Instead, parameterize directly by normalized anchor `(ax, ay) ∈ [0, 1]`:

```text
zoom  = max(1.0, exp(logZoomSpring.x))
viewW = canvasW / zoom
viewH = canvasH / zoom
vx    = ax * (canvasW - viewW)   // analytically 0 at zoom=1, guaranteed in-bounds for all zoom >= 1
vy    = ay * (canvasH - viewH)   // flip ay = 1 - ayTop if renderer uses bottom-left Y origin
```

### Supersampling & Resampling Filter
- Composite the backdrop + shadow + rounded window onto a **supersampled canvas** (`2400×1800` for `1440×1080` 4:3, or `2160×2700` for `1080×1350` 4:5) so zoomed regions draw directly from native 2× Retina source pixels.
- Use **Catmull-Rom bicubic** (`B = 0.0, C = 0.5`) or **Lanczos** resampling when scaling the viewport crop to final output resolution. Avoid bilinear scaling, which introduces pixel crawl and shimmering on 1px UI lines during slow zooms.

---

## 4. Seamless Loop Dissolve (`last frame == first frame`)

1. Cache the exact rendered output image of **frame `0`** (`frameZero`).
2. Return the UI to its opening view, park the cursor at its starting coordinate, and settle the camera back to `zoom = 1.00, ax = 0.50, ay = 0.50` before the end of the clip.
3. Over the final `fadeSec` (`0.55–0.70 s`), blend `currentFrame` into `frameZero` using quintic `smootherstep`:

```text
p = smootherstep((t - fadeStart) / (lastFrameTime - fadeStart))
// smootherstep(x) = x^3 * (x * (6*x - 15) + 10)
output = (p >= 0.999) ? frameZero : lerp(currentFrame, frameZero, p)
```

Verify loop fidelity by comparing frame `0` and frame `N-1`:

```bash
ffmpeg -y -i final.mp4 -vf "select=eq(n\,0)" -vframes 1 f_first.png
ffmpeg -y -i final.mp4 -vf "select=eq(n\,899)" -vframes 1 f_last.png
ffmpeg -i f_first.png -i f_last.png -lavfi "psnr" -f null - 2>&1 | grep -i psnr
# Target: > 40 dB PSNR (visibly identical)
```

---

## 5. FFmpeg Pipeline (CFR-First Trimming & X Export)

### Proportional Static-Hold Trim (Avoid VFR Collapse!)
**Always place `fps=60` BEFORE `split` and `trim`.** Trimming a raw VFR screen capture before converting to CFR drops sparse static-hold timestamps and produces the wrong output length.

```bash
# Example: trim static holds only, keeping all motion at 1.0x native speed
ffmpeg -y -i raw_capture.mov -filter_complex "\
[0:v]fps=60,split=4[s0][s1][s2][s3];\
[s0]trim=start=1.00:end=5.20,setpts=PTS-STARTPTS[v0];\
[s1]trim=start=6.30:end=10.90,setpts=PTS-STARTPTS[v1];\
[s2]trim=start=11.50:end=17.10,setpts=PTS-STARTPTS[v2];\
[s3]trim=start=17.90:end=25.00,setpts=PTS-STARTPTS[v3];\
[v0][v1][v2][v3]concat=n=4:v=1:a=0[out]" \
-map "[out]" -c:v libx264 -crf 10 -preset ultrafast -pix_fmt yuv420p -an trimmed_cfr60.mov
```

### Final X-Optimized H.264 Encode
Render intermediate compositor output in a visually lossless format (e.g., ProRes 422), then run a single clean H.264 pass for X:

```bash
ffmpeg -y -i composited_prores.mov \
  -c:v libx264 -preset slow -profile:v high -level 4.2 -pix_fmt yuv420p \
  -crf 15 -maxrate 16M -bufsize 32M \
  -movflags +faststart -an final_x_demo.mp4
```

### Direct Raw-RGBA FIFO Piping (Deterministic Offscreen Renders)
When a native library or shader harness renders exact `60 fps` RGBA frames offscreen, pipe them directly into `ffmpeg` over a FIFO with zero intermediate PNG I/O. Launch `ffmpeg` directly in the background (not inside a subshell) so `$!` captures its real PID, and `wait "$FFMPEG_PID"` after the writer exits so `-movflags +faststart` finishes rewriting the `moov` atom cleanly:

```bash
mkfifo frames.rgba
ffmpeg -y -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 60 -i frames.rgba \
  -vf "scale=out_range=tv:out_color_matrix=bt709,format=yuv420p" \
  -c:v libx264 -preset slow -profile:v high -level 4.2 -crf 14 -maxrate 16M -bufsize 32M \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 \
  -movflags +faststart -an final_x_demo.mp4 &
FFMPEG_PID=$!
./offscreen_demo --out frames.rgba
wait "$FFMPEG_PID"
rm -f frames.rgba
```

### Mandatory `ffprobe` Verification

```bash
ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height,r_frame_rate,codec_name,pix_fmt,duration,nb_frames,bit_rate \
  -of default=noprint_wrappers=1 final_x_demo.mp4
```
