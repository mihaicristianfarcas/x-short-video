// node render.mjs film.js out.mp4           the film, and its checks
// node render.mjs film.js sheet out.png     12 moments of all of it. with seconds after it, only those
// node render.mjs film.js edges out.png 3.6 how far each pixel is from the page's colour, 32 times as strong
import { execFileSync } from "node:child_process"
import { mkdtempSync, readdirSync, readFileSync, rmSync } from "node:fs"
import { tmpdir } from "node:os"
import { dirname, join, resolve } from "node:path"
import { chromium } from "playwright-core"

const LONGEST = 16, FPS = 60
const [file, ...rest] = process.argv.slice(2)
if (!file || !rest.length) { console.error("usage: node render.mjs film.js out.mp4 | sheet out.png [seconds] | edges out.png [seconds]"); process.exit(2) }
const mode = ["sheet", "edges"].includes(rest[0]) ? rest.shift() : "film", out = resolve(rest.shift()), times = rest.map(Number)
const path = resolve(file), folder = dirname(path), code = readFileSync(path, "utf8")
const stop = message => { console.error("✗ " + message); process.exit(1) }
const ffmpeg = (...a) => execFileSync("ffmpeg", ["-v", "error", "-y", ...a])

async function open(scale) {
  const browser = await chromium.launch({ channel: process.env.CHROME_CHANNEL, args: ["--allow-file-access-from-files", "--force-color-profile=srgb"] })
  const page = await browser.newPage({ deviceScaleFactor: scale })
  page.on("pageerror", e => console.error(String(e)))
  await page.goto("file://" + join(import.meta.dirname, "film.html"))
  await page.addScriptTag({ content: code })
  const film = await page.evaluate(() => ({ size: film.size, seconds: film.seconds, frames: film.frames, page: film.back.page, loop: !film.ending }))
  if (!(film.seconds <= LONGEST)) stop(`${film.seconds} s is too long. ${LONGEST} s is the most: leave a step out.`)
  await page.setViewportSize({ width: film.size[0], height: film.size[1] })
  const frames = readdirSync(resolve(folder, film.frames)).filter(n => n.endsWith(".png")).length
  await page.evaluate(([a, b]) => start(film, a, b), [folder, frames])
  if (film.loop) {
    // The end fades into the very first picture, so nobody sees where it begins again.
    const first = (await page.screenshot()).toString("base64")
    await page.evaluate(async d => { const e = $("#zero"); e.src = "data:image/png;base64," + d; await e.decode(); e.style.opacity = 0; e.hidden = false }, first)
  }
  return { browser, page, film, close: () => browser.close() }
}

const first = await open(mode === "film" ? 2 : 1), { film } = first, all = Math.round(film.seconds * FPS)
const wrong = await first.page.evaluate(() => problems())
const list = mode === "film" ? [...Array(all).keys()] : (times.length ? times : [...Array(12).keys()].map(i => i * film.seconds / 11.99)).map(s => Math.min(all - 1, Math.round(s * FPS)))
const jobs = mode === "film" ? 4 : 1, pictures = mkdtempSync(join(tmpdir(), "x-short-video-")), ending = mode === "film" ? "jpg" : "png"
try {
  await Promise.all([...Array(jobs).keys()].map(async j => {
    const view = j ? await open(2) : first
    for (let k = j; k < list.length; k += jobs) {
      await view.page.evaluate(i => draw(i), list[k])
      await view.page.screenshot({ path: join(pictures, `${String(k).padStart(4, "0")}.${ending}`), ...(ending === "jpg" ? { type: "jpeg", quality: 99 } : {}) })
    }
    await view.close()
  }))
  const input = join(pictures, `%04d.${ending}`)
  if (mode === "film") {
    // Chrome writes its JPEGs in BT.601. Without saying so, the whole film turns slightly green.
    ffmpeg("-framerate", String(FPS), "-i", input, "-vf", `scale=${film.size.join(":")}:flags=lanczos:in_range=full:in_color_matrix=bt601:out_range=tv:out_color_matrix=bt709,format=yuv420p`,
      "-c:v", "libx264", "-preset", "slow", "-profile:v", "high", "-level", "4.2", "-crf", "14", "-maxrate", "16M", "-bufsize", "32M", "-color_primaries", "bt709", "-color_trc", "bt709", "-colorspace", "bt709", "-movflags", "+faststart", "-an", out)
    console.log(execFileSync("ffprobe", ["-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height,pix_fmt,r_frame_rate,duration,nb_frames", "-of", "csv=p=0", out]).toString().trim())
    if (film.loop) {
      ffmpeg("-i", out, "-vf", `select=eq(n\\,0)+eq(n\\,${all - 1})`, "-fps_mode", "passthrough", join(pictures, "end%d.png"))
      const same = execFileSync("sh", ["-c", `ffmpeg -i "${pictures}/end1.png" -i "${pictures}/end2.png" -lavfi psnr -f null - 2>&1 | grep -o "average:[^ ]*"`]).toString().trim().slice(8)
      console.log(`first and last frame: ${same} dB`)
      if (same !== "inf" && +same < 40) wrong.push("the last frame isn’t the first one")
    }
  } else {
    const across = Math.ceil(Math.sqrt(list.length)), rgb = (film.page ?? "#FFFFFF").match(/\w\w/g).map(v => parseInt(v, 16))
    const look = mode === "edges" ? `format=rgb24,lutrgb=${["r", "g", "b"].map((c, i) => `${c}='clip(abs(val-${rgb[i]})*32,0,255)'`).join(":")},` : ""
    ffmpeg("-i", input, "-vf", `${look}scale=${list.length > 1 ? 720 : film.size[0]}:-1:flags=${mode === "edges" ? "area" : "lanczos"},tile=${across}x${Math.ceil(list.length / across)}:padding=8`, "-frames:v", "1", out)
  }
} finally { rmSync(pictures, { recursive: true, force: true }) }
for (const w of wrong) console.error("✗ " + w)
process.exit(wrong.length ? 1 : 0)
