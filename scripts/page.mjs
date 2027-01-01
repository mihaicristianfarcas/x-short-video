// A page made for the film, drawn frame by frame, so that every frame is exact. For a “one move” clip.
// node page.mjs page.html out.mp4              the film, and whether it loops
// node page.mjs page.html sheet out.png 0 1.5  single moments, side by side
//
// The page has a <canvas id=c>, and as globals W and H (its size), LOOP (seconds), step(true) (one frame on, with the
// hand from its story) and draw(). See examples/one-move.html, which also follows a real pointer when it's opened in a browser.
import { execFileSync } from "node:child_process"
import { mkdtempSync, rmSync, writeFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { join, resolve } from "node:path"
import { chromium } from "playwright-core"

const LONGEST = 16, FPS = 60
const [file, ...rest] = process.argv.slice(2), isSheet = rest[0] === "sheet"
if (isSheet) rest.shift()
if (!file || !rest.length) { console.error("usage: node page.mjs page.html out.mp4 | page.html sheet out.png seconds…"); process.exit(2) }
const out = resolve(rest.shift()), times = rest.map(Number), stop = message => { console.error("✗ " + message); process.exit(1) }
const ffmpeg = (...a) => execFileSync("ffmpeg", ["-v", "error", "-y", ...a], { stdio: ["ignore", "inherit", "inherit"] })
if (isSheet && (!times.length || times.some(t => !(t >= 0)))) stop("a sheet needs the seconds to show")

const browser = await chromium.launch({ channel: process.env.CHROME_CHANNEL, args: ["--force-color-profile=srgb"] })
const open = async () => {
  const page = await browser.newPage({ viewport: { width: 1440, height: 1080 }, deviceScaleFactor: isSheet ? 1 : 2 })
  page.on("pageerror", e => console.error(String(e)))
  await page.goto("file://" + resolve(file) + "#render")
  return page
}
const pictures = mkdtempSync(join(tmpdir(), "x-short-video-"))
let same
try {
  const first = await open(), { seconds, w, h } = await first.evaluate(() => ({ seconds: LOOP, w: W, h: H }))
  if (!(seconds <= LONGEST)) throw new Error(`${seconds} s is too long. ${LONGEST} s is the most.`)
  const all = Math.round(seconds * FPS), jobs = isSheet ? 1 : 4
  // One more than the film has. It should be the first one again.
  const list = isSheet ? times.map(t => Math.round(t * FPS)).sort((a, b) => a - b) : [...Array(all + 1).keys()]
  await Promise.all([...Array(jobs).keys()].map(async j => {
    const page = j ? await open() : first
    let at = 0
    for (let k = j; k < list.length; k += jobs) {
      const data = await page.evaluate(n => { for (let i = 0; i < n; i++) step(true); draw(); return document.getElementById("c").toDataURL("image/png").slice(22) }, list[k] - at)
      at = list[k]
      writeFileSync(join(pictures, String(k).padStart(4, "0") + ".png"), Buffer.from(data, "base64"))
    }
  }))
  const input = join(pictures, "%04d.png")
  if (isSheet) {
    const columns = Math.min(4, list.length)
    ffmpeg("-i", input, "-vf", `scale=720:-1,tile=${columns}x${Math.ceil(list.length / columns)}:padding=4`, "-frames:v", "1", "-update", "1", out)
  } else {
    ffmpeg("-framerate", String(FPS), "-i", input, "-frames:v", String(all), "-vf", `scale=${w}:${h}:flags=lanczos:out_range=tv:out_color_matrix=bt709,format=yuv420p`,
      "-c:v", "libx264", "-preset", "slow", "-crf", "14", "-profile:v", "high", "-color_primaries", "bt709", "-color_trc", "bt709", "-colorspace", "bt709", "-movflags", "+faststart", "-an", out)
    same = execFileSync("sh", ["-c", 'ffmpeg -i "$1/0000.png" -i "$1/$2.png" -lavfi psnr -f null - 2>&1 | grep -o "average:[^ ]*"', "sh", pictures, String(all).padStart(4, "0")]).toString().trim().slice(8)
    console.log(`${w}x${h}, ${seconds} s. Where it begins again: ${same} dB`)
  }
} catch (error) { console.error("✗ " + error.message); process.exitCode = 1 } finally { await browser.close(); rmSync(pictures, { recursive: true }) }
if (same && same !== "inf" && +same < 40) stop("the last frame isn’t the first one, so the loop will jump")
