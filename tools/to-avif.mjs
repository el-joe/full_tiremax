// Site images are AVIF only. Run from the repo root:
//   node tools/to-avif.mjs            convert every raster in frontend/public (resize, AVIF), rewrite references, delete unreferenced ones
//   node tools/to-avif.mjs --check    exit 1 if a non-AVIF raster is in frontend/public (used by `npm run build`)
// New images (ComfyUI output, stock photos): drop the file in frontend/public/images, reference it, run this script.
import fs from 'fs'
import path from 'path'
import { createRequire } from 'module'

const front = path.resolve(import.meta.dirname, '../frontend')
const pub = path.join(front, 'public')
// social crawlers (WhatsApp, Facebook, X) and favicons cannot use AVIF
const KEEP = new Set(['images/og-cover.jpg', 'images/icon.png'])
const MAX_WIDTH = { hero: 1920, default: 1280, placeholder: 640 }
const RASTER = /\.(png|jpe?g|webp|gif)$/i

const walk = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(e =>
  e.isDirectory() ? (['node_modules', '.next', '.git'].includes(e.name) ? [] : walk(path.join(d, e.name))) : [path.join(d, e.name)])

const rasters = walk(pub).map(f => path.relative(pub, f)).filter(f => RASTER.test(f) && !KEEP.has(f))

if (process.argv.includes('--check')) {
  if (rasters.length) {
    console.error('Non-AVIF images in frontend/public (run: node tools/to-avif.mjs):\n  ' + rasters.join('\n  '))
    process.exit(1)
  }
  process.exit(0)
}

const sharp = createRequire(front + '/')('sharp')
const sources = ['app', 'components', 'helpers', 'styles', 'providers', 'hooks', 'utils', 'locale']
  .flatMap(d => fs.existsSync(path.join(front, d)) ? walk(path.join(front, d)) : [])
  .filter(f => /\.(tsx?|css|json|mjs)$/.test(f))
let before = 0, after = 0
for (const rel of rasters) {
  const file = path.join(pub, rel)
  const url = '/' + rel.split(path.sep).join('/')
  const users = sources.filter(f => fs.readFileSync(f, 'utf8').includes(url))
  if (!users.length) { fs.rmSync(file); console.log('deleted (unused)', url); continue }
  const width = /hero/i.test(rel) ? MAX_WIDTH.hero : /placeholder/i.test(rel) ? MAX_WIDTH.placeholder : MAX_WIDTH.default
  const out = file.replace(RASTER, '.avif')
  await sharp(file).rotate().resize({ width, withoutEnlargement: true }).avif({ quality: 55, effort: 6 }).toFile(out)
  before += fs.statSync(file).size; after += fs.statSync(out).size
  const newUrl = url.replace(RASTER, '.avif')
  for (const f of users) fs.writeFileSync(f, fs.readFileSync(f, 'utf8').split(url).join(newUrl))
  fs.rmSync(file)
  console.log(`${url} -> ${newUrl}  ${Math.round(fs.statSync(out).size / 1024)} KB  (${users.length} refs)`)
}
console.log(`converted: ${Math.round(before / 1024)} KB -> ${Math.round(after / 1024)} KB`)
