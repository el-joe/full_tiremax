# VPS runbook — deploy the IT CAN audit fixes (ITC-WQA-2026-1211)

**For Claude Code running on the production VPS.** Read this whole file first, then do the steps in order.
Arabic per-finding details for the owner: `summary.md`.

## Rules for you (Claude on the VPS)

- This is **production**. Before every step marked **[ASK]**, show the exact command or file diff and wait for the owner's "yes".
- Never print or copy secrets from `.env`. Never delete data. Never run `migrate:fresh`, `migrate:reset`, `db:wipe` or `git reset --hard`.
- If any step fails, stop, show the error, and do not continue to the next step.
- Leave a short report at the end: what ran, what was skipped, and the results of the checks in step 8.

## What this deploy changes

**Backend (Laravel, `backend/`):**
- Products below **1,000 IQD** (`Product::MIN_PRICE`) are hidden from the store, return 404 on their page, cannot be added to cart, and orders with a zero total are refused. **This hides products that currently show "0 د.ع" — expected.**
- Stable product ordering (no repeats across pages); search matches brand, pattern, SKU and words like «بطاريات / tyres»; `/brands` lists only brands with products; home sections show in-stock items only; `/home` no longer sends long product descriptions.
- Admin: price must be ≥ 1,000 IQD; discount > 50% needs a super-admin; social links must match their platform; site email must be valid; login limited to 5 tries/minute.
- New middlewares: `SecurityHeaders` (web + api) and `AdminIpAllowlist` on `/admin` (driven by `ADMIN_ALLOWED_IPS`; empty = no restriction).
- **One new migration:** `2026_12_12_090000_fix_audit_contact_settings` — sets `site_email` to `info@tiremaxiq.com` **only if** it still ends in `@iraqmaxtire.iq`, and clears the `tiktok` setting **only if** it is not a tiktok.com link. Touches nothing else. No schema changes.

**Frontend (Next.js, `frontend/`):**
- `@chakra-ui/react` upgraded 3.35 → 3.38 (fixes hydration error #418). `yarn install` is required.
- New `robots.txt`, `sitemap.xml`, localized SEO metadata, Open Graph image, product JSON-LD, branded 404, security headers, `next/image` for product cards (needs the remote pattern `https://api.tiremaxiq.com/storage/**`, already in `next.config.ts`).
- New env var (optional): `NEXT_PUBLIC_SITE_URL` (defaults to `https://tiremaxiq.com`, which is correct).

## Update 2026-12-13 (group chat fixes)

Deploy the same way (`./deploy.sh all`). This adds **one more migration**, `2026_12_13_100000_add_card_strips_to_product_translations`: two nullable columns (`promo_red`, `promo_yellow`) on `product_translations`. Additive only; no data changes. Take the DB backup in step 1 first as usual.

After deploying, product cards no longer show the global "half price / free install" banner images. Tell the owner the red/yellow strips are now set **per product** (admin → Products → edit → "شريطا البطاقة"); products show no strip until one is filled in.

Extra checks:

```bash
cd /var/www/tiremax/backend && php artisan migrate:status | grep add_card_strips
curl -s "https://api.tiremaxiq.com/api/v1/products?per_page=1" | python3 -c "import json,sys;p=json.load(sys.stdin)['data'][0];print('promo_red' in p, 'promo_yellow' in p)"
```

Expected: migration `Ran`; `True True`.

## Step 0 — Find the project and check state

```bash
cd /var/www/tiremax 2>/dev/null || pwd   # locate the repo; deploy.sh lives at its root
git status --short && git log --oneline -1 && git branch --show-current
```

Expect: branch `main`, clean tree. If the tree has local changes, **stop and [ASK]** what to do with them.

## Step 1 — Backup the database **[ASK]**

```bash
mkdir -p ~/backups
cd backend && DB=$(php artisan tinker --execute='echo config("database.connections.mysql.database");' | tail -1)
mysqldump --single-transaction --routines "$DB" | gzip > ~/backups/tiremax-pre-audit-$(date +%F-%H%M).sql.gz
ls -lh ~/backups | tail -1
```

(If `mysqldump` needs credentials, use the ones in `backend/.env` via `--defaults-extra-file`; do not echo the password.)

## Step 2 — Preview what will be hidden

Run this **before** deploying, so the owner knows which products will disappear from the store:

```bash
cd backend && php artisan tinker --execute='
$q = App\Models\Product::where("is_active", true)->where(fn($w) => $w->where("price", "<", 1000)->orWhere("sale_price", "<", 1000));
echo "Products that will be hidden: ", $q->count(), "\n";
echo $q->pluck("id")->implode(", "), "\n";'
```

Show the list to the owner. These come back automatically once a real price is entered in the admin panel.

## Step 3 — Pull and deploy **[ASK]**

```bash
cd /var/www/tiremax && ./deploy.sh all
```

`deploy.sh` pulls `main`, runs `composer install`, `php artisan migrate --force`, rebuilds caches, `yarn install`, `yarn build`, and restarts `tiremax-frontend` with pm2.
If `yarn build` fails, stop — the old build keeps running until pm2 restarts.

## Step 4 — Hide the nginx version **[ASK]**

```bash
grep -n "server_tokens" /etc/nginx/nginx.conf
```

If missing or `on`: add `server_tokens off;` inside the `http { }` block, then:

```bash
sudo nginx -t && sudo systemctl reload nginx
```

## Step 5 — Redirect www → bare domain **[ASK]**

Find the site config: `grep -rln "tiremaxiq.com" /etc/nginx/sites-enabled/`.
If `www.tiremaxiq.com` is served by the same `server` block as `tiremaxiq.com`, split it out with a 301 (keep the existing SSL certificate paths — copy them from the current block):

```nginx
server {
    listen 443 ssl;
    server_name www.tiremaxiq.com;
    # ssl_certificate / ssl_certificate_key: same lines as the main server block
    return 301 https://tiremaxiq.com$request_uri;
}
```

Remove `www.tiremaxiq.com` from the main block's `server_name`. Check the certificate covers `www` (`sudo certbot certificates`). Then `sudo nginx -t && sudo systemctl reload nginx`.
Do **not** touch the `api.tiremaxiq.com` block.

## Step 6 — Restrict the admin panel (optional) **[ASK]**

Ask the owner for their office / VPN IPs. If they give any:

```bash
cd backend
grep -q '^ADMIN_ALLOWED_IPS=' .env || echo 'ADMIN_ALLOWED_IPS=' >> .env
sed -i 's|^ADMIN_ALLOWED_IPS=.*|ADMIN_ALLOWED_IPS=<comma-separated IPs or CIDRs>|' .env
php artisan config:cache
```

Warn the owner first: anyone outside those IPs gets 404 on `/admin`, including the owner on mobile data. Make sure the IP you are connected from is not the only way in. If nginx is behind a proxy/Cloudflare, confirm `request()->ip()` sees the real client IP (TrustProxies) before enabling.

## Step 7 — Admin panel data (tell the owner, don't do it yourself)

1. Settings → Social: enter the real TikTok URL (the old one pointed to Facebook and was cleared).
2. Settings → Contact: one phone number for header, footer and WhatsApp; check `info@tiremaxiq.com` receives mail.
3. Settings → `google_reviews_url`: the branch's Google reviews link.
4. Products from step 2: enter real prices. Review discounts above 50% and descriptions that state a different country of origin.
5. Settings → Home: if the uploaded hero image has text baked in, remove it (the clean default `hero-clean.jpg` is used) or upload `frontend/public/images/hero-clean.jpg`.
6. Google Search Console: add `tiremaxiq.com` and submit `https://tiremaxiq.com/sitemap.xml`.

## Step 8 — Verify (run all, report results)

```bash
# migration ran
cd /var/www/tiremax/backend && php artisan migrate:status | grep fix_audit_contact_settings

# robots + sitemap are real files, not the home page
curl -s https://tiremaxiq.com/robots.txt | head -3
curl -s https://tiremaxiq.com/sitemap.xml | grep -c "<url>"

# security headers present, versions hidden
curl -sI https://tiremaxiq.com/ar | grep -iE "strict-transport|x-frame|x-content-type|referrer-policy|content-security|x-powered-by|^server"
curl -sI https://api.tiremaxiq.com/api/v1/brands | grep -iE "x-frame|x-content-type|x-powered-by|^server"

# localized title, canonical, OG image
curl -s https://tiremaxiq.com/ar/store | grep -oE "<title>[^<]*|rel=\"canonical\" href=\"[^\"]*|og:image\" content=\"[^\"]*"

# no zero-price product in the API
curl -s "https://api.tiremaxiq.com/api/v1/products?per_page=200" | python3 -c "import json,sys;d=json.load(sys.stdin)['data'];print('below 1000:',[p['id'] for p in d if p['effective_price']<1000])"

# search works for brand and category words
curl -s "https://api.tiremaxiq.com/api/v1/products?search=%D8%A8%D8%B7%D8%A7%D8%B1%D9%8A%D8%A7%D8%AA" | python3 -c "import json,sys;print('batteries:',json.load(sys.stdin)['meta']['pagination']['total'])"

# email fixed, tiktok not pointing to facebook
curl -s https://api.tiremaxiq.com/api/v1/settings/public | python3 -c "import json,sys;d=json.load(sys.stdin)['data'];print(d['site_email'], d['social'].get('tiktok'))"

# branded 404
curl -s -o /dev/null -w "%{http_code}\n" https://tiremaxiq.com/ar/xyz

# www redirect (after step 5)
curl -sI https://www.tiremaxiq.com/ar | grep -iE "^HTTP|^location"

# frontend process healthy
pm2 status tiremax-frontend && pm2 logs tiremax-frontend --lines 30 --nostream
```

Expected: migration `Ran`; robots shows `Sitemap:`; sitemap has hundreds of `<url>`; headers present and no `X-Powered-By` / nginx version; Arabic `<title>`; `below 1000: []`; batteries > 0; email `info@tiremaxiq.com`; 404 → `404`; www → `301` to `https://tiremaxiq.com/...`; pm2 `online` with no errors.

Then ask the owner to open the site in a browser and check F12 → Console on home, store, a product and checkout: no "Minified React error #418".

## Rollback (only if the site is broken) **[ASK]**

```bash
cd /var/www/tiremax
git log --oneline -1                                  # note the merge commit
git revert -m 1 --no-edit <merge-commit-sha>          # creates a revert commit; nothing is deleted (the settings migration can stay: it only fixed two values)
./deploy.sh all
```

Restore the database from `~/backups/` only if data is damaged, and only with the owner's explicit approval.
