// node frames.mjs raw.mov frames 0.52-12.5              the recording as pictures, 60 a second
// node frames.mjs raw.mov frames 0.35-4.3 4.8-8.2 …     only these parts, one after the other
import { execFileSync } from "node:child_process"
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs"
import { join } from "node:path"

const [movie, folder, ...parts] = process.argv.slice(2)
const spans = parts.map(p => p.split("-").map(Number))
if (!movie || !folder || !spans.length || spans.some(([a, b]) => !(b > a))) { console.error("usage: node frames.mjs raw.mov folder 0.5-12.5 [more parts]"); process.exit(2) }
mkdirSync(folder, { recursive: true })
if (readdirSync(folder).length) { console.error(`✗ ${folder} isn’t empty`); process.exit(1) }
// A recording only has a frame when something changed. It gets its 60 a second before anything is cut, or what stands still is lost.
const names = spans.map((_, i) => `s${i}`), cut = spans.map(([a, b], i) => `[s${i}]trim=${a}:${b},setpts=PTS-STARTPTS[v${i}]`)
const graph = `[0:v]fps=60,split=${spans.length}${names.map(n => `[${n}]`).join("")};${cut.join(";")};${spans.map((_, i) => `[v${i}]`).join("")}concat=n=${spans.length}:v=1:a=0,format=rgb48be,format=rgb24[o]`
execFileSync("ffmpeg", ["-v", "error", "-y", "-i", movie, "-filter_complex", graph, "-map", "[o]", "-start_number", "0", join(folder, "%04d.png")], { stdio: "inherit" })
// ffmpeg writes the movie's colour into each picture, and Chrome then shifts it. Without that they are what was on the screen.
const keep = new Set(["IHDR", "IDAT", "IEND", "PLTE", "tRNS"]), pictures = readdirSync(folder)
for (const name of pictures) {
  const data = readFileSync(join(folder, name)), kept = [data.subarray(0, 8)]
  for (let i = 8; i < data.length;) { const end = i + 12 + data.readUInt32BE(i); if (keep.has(data.toString("latin1", i + 4, i + 8))) kept.push(data.subarray(i, end)); i = end }
  writeFileSync(join(folder, name), Buffer.concat(kept))
}
console.log(pictures.length, "pictures,", (pictures.length / 60).toFixed(2), "s")
