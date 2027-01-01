// "Ice for Mac is now open source", 16 s. One suspicious app is the story, and its line becomes the icon.
// Places are in points of the app's window, times in seconds.
window.film = {
  size: [1440, 1080], seconds: 16, text: "#15181C",
  frames: "frames", // from frames.mjs
  window: { width: 820, height: 560, corner: 22 },
  back: { ground: "#E6EAED", page: "#F7F8F9" }, // the app's own page, and one step darker around the window

  captions: [
    { from: 0, to: 1.95, text: "See which apps go online" },
    { from: 1.95, to: 4.8, text: "Follow a connection, start to finish" },
    { from: 4.8, to: 9.25, text: "Read what it sent" },
    { from: 9.25, to: 13, text: "Block it" }
  ],
  // How large a point is, and where the window's corner lies. Each time the text to read begins 100 pixels from the left.
  // Before Block is pressed the camera is still, and the button and its whole menu are in the picture.
  views: [
    { at: 0, scale: 1.512, x: 100, y: 196 },
    { at: .3, scale: 1.55, x: 69, y: 190, spring: 1.6 },
    { at: 1.92, scale: 1.72, x: 4, y: 118, spring: 5.5 },
    { at: 6.28, scale: 2.4, x: -34, y: -252, spring: 5 },
    { at: 8.95, scale: 1.9, x: -6, y: -14, spring: 5 }
  ],
  // Filmed on screen with announcement.txt, so the real pointer is in the recording. These are only for the check.
  clicks: [[1.862, 244, 318], [4.708, 622, 272], [6.213, 310, 425], [9.957, 108, 533], [11.002, 192, 498]],
  ending: {
    at: 13, words: .6, top: 690, title: "Ice for Mac is now open source", line: "github.com/mihaicristianfarcas/ice",
    // The line of the open connection leaves its window, thickens, and is bent by the two halves of the icon.
    draw({ t, camera, svg, ramp, smooth, out, mix, colour }) {
      if (!svg.children.length) for (let i = 0; i < 5; i++) svg.append(document.createElementNS("http://www.w3.org/2000/svg", "polygon"))
      const K = .5, CX = 720, CY = 372, ink = "#15181C" // the icon's 1024 units, half as large, and where its middle is
      const shape = (i, points, fill, opacity = 1) => {
        const e = svg.children[i]
        e.setAttribute("points", points.map(([x, y]) => `${(CX + (x - 512) * K).toFixed(3)},${(CY + (y - 512) * K).toFixed(3)}`).join(" "))
        e.setAttribute("fill", fill); e.setAttribute("opacity", opacity)
      }
      const moved = smooth(ramp(t, .2, .85)), closed = out(ramp(t, .42, 1.25)), bent = smooth(ramp(t, .55, 1.2))
      const from = 512 + (camera.x + 59 * camera.s - CX) / K, to = 512 + (camera.x + 761 * camera.s - CX) / K, at = 512 + (camera.y + 126 * camera.s - CY) / K
      const y = mix(at, 512, moved), x0 = mix(from, -1000, moved), x1 = mix(to, 2024, moved), tone = colour("#B4BBC2", ink, moved)
      const half = mix(mix(1.5 * camera.s / K, 10, moved), 88, bent) / 2, left = y - 66 * bent, right = y + 66 * bent
      const cl = v => 380 + (446 - v) * .5 - (512 - y) * .5, cr = v => 644 + (578 - v) * .5 - (512 - y) * .5
      shape(0, [[x0, left - half], [cl(left - half), left - half], [cl(left + half), left + half], [x0, left + half]], tone)
      shape(1, [[cl(left - half) - 1, left - half], [cr(right - half) + 1, right - half], [cr(right + half) + 1, right + half], [cl(left + half) - 1, left + half]], tone, 1 - smooth(ramp(closed, .55, .95)))
      shape(2, [[x1, right - half], [cr(right - half), right - half], [cr(right + half), right + half], [x1, right + half]], tone)
      const up = 770 * (1 - closed), down = 1440 * (1 - closed)
      shape(3, [[512, 182], [842, 182], [666, 534], [402, 402]].map(([a, b]) => [a + up * .5, b - up]), ink)
      shape(4, [[512, 842], [182, 842], [358, 490], [622, 622]].map(([a, b]) => [a - down * .5, b + down]), ink)
    }
  }
}
