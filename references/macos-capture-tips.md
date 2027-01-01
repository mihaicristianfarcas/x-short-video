# macOS Capture & Wallpaper Reference

Practical notes for macOS. How to film is in [filming-on-screen.md](./filming-on-screen.md), and in [background-filming.md](./background-filming.md) for the exception.

---

## 1. Recording Without the Sharing Pill
macOS puts a "window sharing" pill over the window’s traffic lights, in the recording too, when ScreenCaptureKit is given a single window **or a display with only one app included**. A still doesn’t show it, so look at a frame of the movie.

What works is the display **without all the other apps** (`excludingApplications`), cut to the window’s bounds. `stage.swift` does that. The pill stays away, and other windows and notifications aren’t in the picture, even when they lie over the app.

---

## 2. Locating the Official OS Default Wallpaper
Never hardcode a legacy wallpaper filename or blur a random graphic. Check the OS’s current default wallpaper assets on disk:

1. Check `/System/Library/CoreServices/DefaultDesktop.heic` (symlink to the current OS default aerial/desktop image).
2. Check current macOS wallpaper extension bundles under `/System/Library/ExtensionKit/Extensions/*Wallpaper*.appex/Contents/Resources/` for full-resolution (`6K`) `*Light.heic` / `*Dark.heic` assets.
3. Check `/System/Library/Desktop Pictures/` and `/System/Library/Desktop Pictures/.wallpapers/` for additional built-in Apple wallpapers.
4. Always render a small preview PNG (`sips -s format png -Z 640 <file> --out preview.png`) and visually inspect it before compositing. Keep the official wallpaper **crisp and unblurred** so it looks genuinely like macOS.

---

## 3. Finding Things Reliably
- Ask Accessibility (`AXUIElement`) for a control’s place right before the pointer leaves, and again before the click. Then a row that moved is never missed. `stage.swift` does both for names.
- Put the clicks and the movie on one clock: `CACurrentMediaTime()` is also that of ScreenCaptureKit’s frames. Guessing how long a recorder takes to start is off by a few frames each time.

---

## 4. Three Things That Go Wrong Without a Word

- **The sharing pill.** When you film a single window after all, as `take.sh` does, take a still of it with `screencapture -x -o -l<window number> still.png`, which has the real buttons. Cut out the corner (`ffmpeg -i still.png -vf crop=170:64:0:0 lights.png`) and lay it back on top with `patches` in the film file. The page behind the buttons has to be one plain color.
- **Chrome shifts the colors of tagged pictures.** Frames that `ffmpeg` takes out of a movie carry the movie’s color tag (BT.709). Chrome converts them, and blacks get deeper than in the app. Going straight to 8 bits also loses a step of brightness. `frames.mjs` goes through 16 bits and removes the tag. In the other direction, Chrome writes its JPEGs in BT.601, and without telling `ffmpeg` the whole film turns slightly green. `render.mjs` does that.
- **A difference of one step is visible.** A page of `246` on a ground of `247` shows the window’s edge as a faint rectangle, and you won’t notice it in a preview. `render.mjs film.js edges out.png 3.6` shows the distance from the page’s color 32 times as strong.
