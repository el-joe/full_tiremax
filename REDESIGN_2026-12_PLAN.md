# TireMax store redesign — plan (2026-12-19)

Source of truth: client prototype `https://long-flower-8aee.b2b-specialist-eg.workers.dev/`, handoff
folder `TireMax-Handoff-Final` (`index.html`, `TireMax-Developer-Final.pdf`, `films/`) and the project
group chat of 2026-12-19 (Ahmed Elkhodery, marketing; confirmed by Sajjad).

## 1. What the client asked for

| # | Requirement | Source |
|---|---|---|
| R1 | Store must look **exactly** like the prototype: header size, search filters and their place, product page, checkout, thank-you page, colours, shapes, UX | chat 2:12, 2:15 PM |
| R2 | Font **Readex Pro**, same sizes (body 16/1.65, fields 16, buttons 15–17 semi-bold, headings 24 mobile / 32 desktop bold) | chat 2:15 PM, PDF p.1 |
| R3 | Upsell / cross-sell features and thank-you page as in the prototype | chat 2:12 PM, PDF p.3–5 |
| R4 | Hero banner image changeable from the dashboard (e.g. for an offer) | chat 2:25 PM |
| R5 | Product images, and product-page reviews / chat screenshots / photos / videos, changeable from the dashboard (prototype media is demo only) | chat 2:25 PM |
| R6 | The 8 spec pages of the developer PDF (home & identity, search/store/compare, product & cart, checkout & branch booking, add-ons & thank-you, alerts & recovery, core pages & services, sticky bar & media) | PDF |

Not readable: 9 voice notes in the chat (12:47 PM onward). Their content must be confirmed by Youssef.

## 2. Design (Penpot file "Tiremax")

| Page | Content |
|---|---|
| Web Redesign 2026-12 | home, by-vehicle, size guide, exit offer, menu, store, size results, offers, compare, product (in stock / out of stock / battery) — desktop 1440, tablet 820, mobile 390 |
| Web Redesign 2026-12 · Part 2 | stock alert, WhatsApp help, add review, cart drawer, cart reminders, checkout (delivery / branch / offer added), thank-you, services, service detail |
| Web Redesign 2026-12 · Part 3 | service booking + confirmation, about, articles, article, contact, privacy, terms, track order, favorites, notifications, account, my car |
| App Redesign 2026-12 | the same 36 screens as a native app: status bar, app bar, 5-tab bottom navigation, bottom sheets |

78 web boards + 36 app boards, built from the approved prototype so text, sizes and colours are 1:1.

## 3. Design system

- Font Readex Pro 400/500/600/700. Yellow `#FDB604`, ink `#0E0E0E`, page `#F6F6F5`, panels white, radius 17, border `#E7E6E2`.
- Buttons radius 10, min-height 49; yellow primary, ink secondary, white outline. WhatsApp green `#25D366`.
- Container `min(1180px, 92%)`. Breakpoints 1140 / 1000 / 980 / 830 / 800 / 620 / 420 / 380 / 355.
- Code: `frontend/styles/tm.css` is generated from the prototype stylesheet, scoped under `.tm` and placed in
  CSS layer `tm` so pages that are not migrated yet keep their Chakra styling. New UI lives in `frontend/components/tm/`.

## 4. Work packages

| WP | Scope | Layer |
|---|---|---|
| F0 | Font, stylesheet, header, first-order bar, footer, WhatsApp button, menu, cart drawer, compare + my-car dialogs | frontend |
| F1 | Home, product card, store (sort + available only), offers, compare (max 3), favorites | frontend |
| F2 | Product page: gallery, decision column, qty 1/2/4, gauge add-on, sticky bar, description, specs, video, customer experiences, FAQ, recently viewed, alerts | frontend |
| F3 | Checkout (guest, delivery / branch, one upsell offer, coupon in summary), thank-you (tracking, post-order offer, next-order coupon), track order | frontend |
| F4 | Services list + detail + booking, about, articles, contact, privacy, terms, notifications, account | frontend |
| B1 | API + admin for everything the prototype needs that does not exist yet (section 5) | backend |
| A1 | Flutter app: apply the app design | Flutter (next phase) |

## 5. API contract added by B1 (all additive, `/api/v1`)

| Feature | Contract |
|---|---|
| Product video | `ProductResource.video {url, poster} \| null`; admin product form uploads video + cover |
| Customer experiences | `ReviewResource` gains `kind` (`text\|chat\|photo\|video`), `media_url`, `poster_url`; `GET reviews/{product}?kind=`; `POST reviews/{product}` accepts `media` file (stays pending until approved); admin can create / edit / attach media / hide |
| Service detail | `GET services/{slug}`; `ServiceResource` gains `video {url, poster} \| null`, `faqs [{question, answer}]`, `long_description`; admin edits them |
| First-order offer | `offers.first_order_only`; `GET offers/welcome` → `{code, title, discount_percent, eligible}` for the current customer / guest phone; `cart/apply-offer` and order creation reject with `offer_first_order_only` |
| Add-on product | setting `addon_product_id` → `settings/public.addon_product {id, name, price, image}` (pressure gauge); bought as a normal cart line |
| Branch pickup at checkout | `POST orders` accepts `booking_at` (datetime) for `type=basra`; creates the linked booking after validating the slot; `installation_fee` = setting `installation_fee_per_tire` × tyres, 0 when 4+ tyres |
| Next-order coupon | on order creation a unique single-use 5 % offer valid 30 days; `OrderResource.next_order_coupon {code, discount_percent, expires_at}` |
| Stock / price alerts | `POST product-alerts {product_id, type: stock\|price, phone, name?}`, `DELETE product-alerts/{id}`; daily command sends one WhatsApp message then closes the alert |
| Cart reminder consent | `PUT cart/reminder {consent, phone?}`; abandoned-cart job also covers guest carts that gave consent and stops when an order exists |

Stays on the device (as the PDF says): recently viewed, "my car" with the size the customer confirmed, compare list.

## 6. Order of work and verification

1. F0, then F1–F4 and B1 in parallel, then integration.
2. `tsc`, `eslint`, `next build`; backend `php artisan test`.
3. Browser test at 390 / 820 / 1440 against the prototype screenshots, then the buying flow end to end on the local API
   (guest order by delivery and by branch, coupon, add-on, out-of-stock product, thank-you).

## 7. Open points for the client

- Voice notes content (not transcribed).
- Approved texts for terms / privacy, real product videos and customer media.
- WhatsApp template approval for stock / price / cart reminders (messages are logged, not sent, until Twilio is live).
- "Electrical check" service must not be published before approval (PDF p.7).

## 8. Flutter app (A1) — done 2026-12-19

The app (`flutter_app/`) now shows the same screens, copy and behaviour as the mobile website inside native chrome
(ink app bar with the "سيارتي" pill, five tabs: home / store / services / cart / account; web dialogs are bottom sheets).
Built and tested in a scratch copy (the lock file belongs to another user), then `lib/`, `test/`, `assets/` copied back.
`flutter analyze`: no errors or warnings. `flutter test`: 159 passed. `flutter build web --release`: OK.
Readex Pro is bundled as one variable font (`assets/fonts/ReadexPro.ttf`, SIL OFL). Open: inline video player, run on real devices.
