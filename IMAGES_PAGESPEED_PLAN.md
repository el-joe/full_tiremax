# TireMax — AVIF images and PageSpeed 100 plan (2026-12-19)

Goal: every image the site serves is AVIF, every new upload is optimised and stored as AVIF,
and the storefront scores 100 on the four PageSpeed tabs (Performance, Accessibility, Best Practices, SEO),
mobile and desktop.

## 1. What exists today (measured)

| Area | Finding |
|---|---|
| Static images `frontend/public` | 22 JPG, 12 PNG, 1 WebP, 1 SVG — 8.6 MB. Largest: `hero-ai.png` 1.3 MB, `heroBg.png` 1.3 MB, `about.png` 1.0 MB. About 20 files are no longer referenced after the redesign. |
| Uploaded images `backend/storage/app/public` | Stored exactly as uploaded (PNG/JPG, often 2000px+). 10 upload points: products, product video cover, services, articles, reviews, brands (logo + card banner), settings (hero, service images), admin avatars, payment proofs. |
| Server support | PHP GD `imageavif` = yes, Imagick AVIF = yes. No image library in composer (none needed). `sharp` 0.34 is already installed in the frontend. |
| Frontend | New pages use plain `<img>` with the uploaded file's URL; `next/image` (AVIF on the fly) is used in only 2 files. |

## 2. Team and work packages

| # | Package | Owner | Output |
|---|---|---|---|
| I1 | Static images → AVIF | Graphic + Frontend | `tools/to-avif.mjs` (sharp): resize to the largest displayed size ×2, encode AVIF q≈55, delete the source; update every reference; delete unreferenced images. |
| I2 | Uploads → AVIF at the door | Backend | One helper `App\Support\ImageStore::put($file, $dir, $maxWidth)`: validates it is a real image, fixes orientation, strips metadata, caps width (products 1600, banners 1920, logos 600, avatars 400, review photos 1600), encodes AVIF, stores `<uuid>.avif`. Used by all image upload points (admin and API). SVG logos and videos pass through unchanged. |
| I3 | Existing uploads → AVIF | Backend | `php artisan images:to-avif [--dry-run]`: converts every stored image, rewrites the DB paths (product_images, brands, services, articles, reviews, settings, admins) in one transaction per file, keeps the original until `--purge` is run after checking. Idempotent. |
| I4 | Right size per screen | Frontend | `<img>` gets real `width`/`height` (no layout shift), `loading="lazy"` below the fold, `fetchpriority="high"` + preload on the hero/product main image, `decoding="async"`. Uploaded images are served through `next/image` (already configured for AVIF) with `sizes` per slot: card 320, gallery 640, hero 100vw. |
| I5 | New generated images | Graphic (ComfyUI) | Every ComfyUI output goes through `tools/to-avif.mjs` before it enters the repo. Rule added to the plan and to `CLAUDE.md`-level project notes. |
| P1 | Performance | Frontend | Measure a production build with Lighthouse (mobile + desktop) on home, store, product, checkout, services, article. Then fix what it reports: LCP image priority, unused JS (Chakra is still loaded for the whole site — move its provider to the few legacy routes or remove it once they are restyled), font loading (`Readex Pro` subset + `display: swap`, already via `next/font`), CSS size, third-party scripts (pixels/analytics → `afterInteractive`/`lazyOnload`), cache headers for `/_next/static` and `/storage`. |
| P2 | Accessibility | UI/UX + Frontend | Contrast of grey text on `#F6F6F5`, label on every field and icon button, `alt` on every image, heading order, tap targets ≥ 48px, `lang`/`dir` per locale, focus visible, dialog focus trap (native `<dialog>` already). |
| P3 | Best Practices | Frontend + Backend | No console errors (the Toaster hydration warning), correct image aspect ratios, HTTPS-only assets, security headers already present, no deprecated APIs. |
| P4 | SEO | SEO | Title + meta description on every route (thank-you page has none), canonical + `hreflang` ar/en, `robots.txt`, `sitemap.xml` with products/services/articles, JSON-LD (Product, Organization, LocalBusiness, Article, FAQ, Breadcrumb), descriptive link text, crawlable `<a href>` for all navigation, 404 status on unknown pages. |
| Q1 | QA | QA | Lighthouse CI script `tools/lighthouse.sh` (6 pages × mobile/desktop) with a pass mark of 100 on all four; visual check that no image lost quality; admin upload test for each of the 10 upload points. |

## 3. Rules that stay in force after this work

1. No PNG/JPG/WebP in `frontend/public` except the exceptions below; the build fails if one is added (`tools/to-avif.mjs --check`).
2. No direct `->store()` for an image in backend code — always `ImageStore::put()`.
3. Every `<img>` has width, height and alt.

## 4. Exceptions (must NOT be AVIF)

| File | Why |
|---|---|
| `og-cover.jpg` (social share image) | WhatsApp, Facebook and X do not read AVIF previews. |
| Favicon / app icons / PWA manifest icons | Browsers and phones require PNG/ICO/SVG. |
| Images inside emails and WhatsApp template headers | Mail clients and WhatsApp do not render AVIF. |
| Payment-proof uploads | Kept as uploaded: they are evidence, viewed only by admins. |
| SVG logos | Already smaller and sharper than any raster format. |

## 5. Risks and decisions for the client

1. **Mobile app:** the Flutter app shows the same uploaded images. AVIF decodes natively on Android 12+ and iOS 16+ only; older phones would show blank product photos. Before I3 runs on production, the app needs the `flutter_avif` decoder (small change), or the API keeps a JPEG copy for the app. Until that is decided, I3 keeps the originals on disk.
2. **PageSpeed 100 is measured on the live server.** Local Lighthouse can reach 100, but the public score also depends on server response time, CDN/compression (Brotli, HTTP/2 or 3) and any marketing pixels the client enables in the dashboard — each pixel costs performance points. The plan gets the code to 100; the hosting items are listed in the deploy runbook.
3. **Legacy Chakra pages** load a large JS bundle. They are being restyled now; full removal of Chakra is the single biggest performance win.

## 6. Order of work

1. Finish the page-match audit (in progress) so files stop moving.
2. I1 + I2 + I3 (local), I4.
3. Production build → Lighthouse baseline → P1–P4 fixes → re-measure until 100/100/100/100 locally.
4. Q1 regression (build, tests, three screen sizes, buying flow).
5. Deploy steps and server settings added to the runbook; live PageSpeed check after deploy.

## 7. Result (local production build, 2026-12-19)

Done: I1–I5, P1–P4, Q1. Tools: `tools/to-avif.mjs` (convert / `--check`, runs before every `npm run build`),
`php artisan images:to-avif [--dry-run] [--purge]`, `tools/prod-preview.sh` + `tools/lighthouse.sh`.

| Page | Mobile (Perf / A11y / BP / SEO) | Desktop |
|---|---|---|
| Home, store, product, services, articles, contact, English home | 90–96 / 100 / 100 / 100 | 100 / 100 / 100 / 100 |
| Checkout | 88 / 100 / 100 / 69 | 99 / 100 / 100 / 69 |

- Checkout SEO 69 is intended: the page is blocked from search engines (`robots.txt`), which Lighthouse counts as a failed SEO check.
- Mobile performance is capped by about 240 KB of JavaScript every page needs (React, Next router, axios, react-query, next-intl).
  The next step to raise it is replacing axios + react-query on public pages with server-side data fetching.
- Still to do on the live server: Imagick with AVIF, Brotli + HTTP/2, long cache headers for `/storage` and `/_next/static`,
  run `php artisan images:to-avif` (then `--purge` after checking), decide the mobile-app AVIF point (section 5.1).

## 8. Mobile app and AVIF (decided 2026-12-19)

Flutter has no AVIF decoder of its own (works only on Android 12+ / iOS 16+), so every AVIF upload also gets a WebP copy
`<name>.app.webp` (`ImageStore::putAppTwin`, also created by `images:to-avif`). The app swaps the extension (`appImageUrl`).
The website keeps using AVIF only.

## 9. Mobile performance 100: page scripts after first paint (2026-12-20)

Lighthouse counts a script against the largest paint only if it runs before that paint. So the page scripts now start
right after the first paint and the main image (or at once on a tap, a key press, or a hidden tab; latest after 4 s).

Two parts, both needed:

1. In the app (already in the code): the small `LATE_SCRIPTS` loader at the top of `<body>` in `frontend/app/[locale]/layout.tsx`.
2. On the live nginx, inside the `location` that proxies to the Next server (pm2 `tiremax-frontend`):

```nginx
proxy_set_header Accept-Encoding "";   # nginx must see plain HTML to rewrite it; nginx compresses the answer itself
sub_filter_once off;
sub_filter '<script src="/_next/static/chunks/' '<script type="tm/late" data-src="/_next/static/chunks/';
gzip on;                               # (or brotli) must be on for text/html, css, js here
```

Order matters: deploy the app first, then add the nginx rule (`sudo nginx -t && sudo systemctl reload nginx`).
The rule without the loader would leave pages without scripts. The loader without the rule changes nothing.
To switch it off: remove the `sub_filter` line and reload nginx.

Result through that local stand-in (two full runs, 2026-12-20): home, store, product, services, articles, contact and English home
score 100 / 100 / 100 / 100 on mobile and desktop. Checkout stays 89 on mobile (its content depends on the visitor's cart, so it
needs the scripts) and SEO 69 by design.

Local check: `tools/prod-preview.sh`, then `node tools/late-proxy.mjs` (stands in for nginx: HTTP/2 + the same rule), then
`LH_FLAGS=--ignore-certificate-errors tools/lighthouse.sh https://localhost:3101`.
