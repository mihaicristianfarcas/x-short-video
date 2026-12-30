# macOS Capture & Wallpaper Reference

Practical tips when recording native or desktop applications on macOS.

---

## 1. Screen-Region Capture Without OS Sharing Pills
Single-window capture APIs (ScreenCaptureKit window share) can trigger macOS’s floating "window sharing" pill over the window’s traffic-light controls. Use a region capture matching the window’s exact bounds instead:

```bash
# Position and size window cleanly first (compact 4:3-ish dimensions, lower on screen)
osascript -e 'tell application "MyApp" to activate'
osascript -e 'tell application "System Events" to tell process "MyApp" to set {position of window 1, size of window 1} to {{490, 460}, {820, 640}}'

# Record exact region at native Retina resolution with cursor (-C), silent (-x), fixed duration (-V)
screencapture -v -x -C -R 490,460,820,640 -V 26 raw_capture.mov
```

- **Why place the window lower on screen?** Bottom-bar dropdowns/menus automatically open **upward inside the window** when near the bottom of the display, keeping the menu completely visible inside the capture rect.
- **Force Light Mode** on a single app launch without changing system appearance: pass `-NSRequiresAquaSystemAppearance YES` in launch arguments.
- **Reset persisted demo state** (saved filters, firewall rules, onboarding flags) before every recording take so buttons and UI start clean.

---

## 2. Locating the Official OS Default Wallpaper
Never hardcode a legacy wallpaper filename or blur a random graphic. Check the OS’s current default wallpaper assets on disk:

1. Check `/System/Library/CoreServices/DefaultDesktop.heic` (symlink to the current OS default aerial/desktop image).
2. Check current macOS wallpaper extension bundles under `/System/Library/ExtensionKit/Extensions/*Wallpaper*.appex/Contents/Resources/` for full-resolution (`6K`) `*Light.heic` / `*Dark.heic` assets.
3. Check `/System/Library/Desktop Pictures/` and `/System/Library/Desktop Pictures/.wallpapers/` for additional built-in Apple wallpapers.
4. Always render a small preview PNG (`sips -s format png -Z 640 <file> --out preview.png`) and visually inspect it before compositing. Keep the official wallpaper **crisp and unblurred** so it looks genuinely like macOS.

---

## 3. Reliable Dynamic Target Lookup
- Query live Accessibility (`AXUIElement`) frames right before each pointer glide rather than hardcoding button coordinates. That way small layout shifts, row reordering, or window repositioning never cause missed clicks.
- Log wall-clock timestamps (`CFAbsoluteTimeGetCurrent() - t0`) right before every click/scroll so post-production camera spring keyframes and static-hold trims align precisely to the recording.
- Account for the small startup delay between launching `screencapture` in the background and starting the choreographer (e.g., `sleep 0.35`, so `rawVideoTime ≈ loggedTime + 0.35`).
