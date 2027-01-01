// The default: a loop on the macOS wallpaper, 8 s, filmed on screen with story.txt. The pointer and the camera end where they
// began, and the last frame is the first. Places are in points of the app’s window, times in seconds.
window.film = {
  size: [1440, 1080], seconds: 8, frames: "frames", // from frames.mjs
  window: { width: 820, height: 620, corner: 22 },
  back: { wallpaper: "wall.jpg" },
  // Zoom 1 is the whole picture. ax and ay say which part stays when it is closer: 0 is the left or top edge, 1 the other one.
  views: [{ at: 0, zoom: 1 }, { at: 1.7, zoom: 1.45, ax: .2, ay: .3, spring: 3.3 }, { at: 5.6, zoom: 1, spring: 4.4 }],
  // The pointer is in the recording. This is only for the check that every click can be seen: when and where, from the log of stage.sh.
  clicks: [[1.602, 120, 200], [5.636, 75, 62]]
}
