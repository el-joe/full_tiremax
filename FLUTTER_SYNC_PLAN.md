# Flutter sync plan: web/backend changes of 2026-12-05 → 12-07

Dec 5 work (installments, compare, onboarding) already shipped in Flutter. This plan covers Dec 6–7.

| # | Web/backend change | Flutter work | Owner |
|---|---|---|---|
| 1 | `GET /home` adds `top_sellers`, `hot_offers` | `HomeRes` fields + Hot offers (price before/after, save %, live countdown) and Best sellers carousels | Flutter |
| 2 | Public settings: announcement, expert call/WhatsApp, Google reviews URL, card banners, service/why-us images | `PublicSettings` fields; announcement strip on home; expert FAB (call / WhatsApp sheet); admin images on home tiles with asset fallback | Flutter |
| 3 | Home sections: Why Tire Max points, brand logos, installment banner + calculator, services showcase, branches, reviews, articles | One widget per section in `home_sections.dart`, same order as web | Flutter + UI/UX |
| 4 | `GET /articles`, `/articles/{slug}` | Articles list + detail screens, `/articles` routes, YouTube/video opens externally, plain-text body | Flutter |
| 5 | `GET /site-reviews` | Reviews section with average, count, Google link | Flutter |
| 6 | `GET /tire-specs/options`, size tab is default | Size finder reads admin option lists (rim shown as `R16`), opens on "by size" | Flutter |
| 7 | Store filters `origin`, `production_year` | Filter sheet: country of origin chips + production year chips | Flutter |
| 8 | Product page: quantity picker for Add to cart / Buy now | Quantity bottom sheet; Buy now adds or updates the cart line, then opens checkout | Flutter |
| 9 | Checkout summary: `qty × unit price` and line total | Same in checkout summary | Flutter |
| 10 | Brand `card_banner` + settings card banners on product card | Shown on product detail under price (mobile grid cards keep a fixed height) | Flutter + UI/UX |
| 11 | Article fallback cover | Generated with ComfyUI (z-image turbo), saved as `assets/images/article_cover.webp` | Graphic design |
| 12 | QA | Unit tests for installment math, countdown, tire options parsing, quantity clamp; `flutter analyze` + `flutter test` | QA |

Not ported (web-only or admin-only): hero video (Flutter home has no hero), tracking scripts, admin product import, admin tire-spec managers, settings tabs, grouped admin sidebar.
