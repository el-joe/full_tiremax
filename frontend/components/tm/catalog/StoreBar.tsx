"use client";
import { useEffect } from "react";
import { useSearchParams } from "next/navigation";
import { useTranslations } from "next-intl";
import { Link, useRouter } from "@/i18n/navigation";

const F = "filter_products_";
/** Last results the customer looked at (size, filters, page): the product page links back to it. */
export const STORE_URL_KEY = "tm_store_url";
const STORE_Y_KEY = "tm_store_y";
export const STORE_BACK_KEY = "tm_store_back";

/** Category chips and the sort / in-stock select; all state lives in the URL. */
export default function StoreBar() {
  const t = useTranslations("tm.catalog.store");
  const router = useRouter();
  const params = useSearchParams();
  const get = (k: string) => params.get(F + k) ?? "";
  const url = `/store${params.size ? `?${params}` : ""}`;
  useEffect(() => {
    // the browser's back restores the place by itself; this does the same for the link on the product page
    const [at, y] = (sessionStorage.getItem(STORE_Y_KEY) ?? "").split("|");
    sessionStorage.setItem(STORE_URL_KEY, url);
    let live = false; // until then the only scrolling is the router's jump to the top of the new page
    const start = setTimeout(() => {
      // only when the product page's "store" link brought the customer back; any other visit starts at the top
      if (sessionStorage.getItem(STORE_BACK_KEY) && at === url && +y > 0) scrollTo(0, +y);
      sessionStorage.removeItem(STORE_BACK_KEY);
      live = true;
    }, 120);
    // the address check drops the jump to the top that belongs to the page being opened next
    const onScroll = () => live && /\/store\/?$/.test(location.pathname) && sessionStorage.setItem(STORE_Y_KEY, `${url}|${scrollY}`);
    addEventListener("scroll", onScroll, { passive: true });
    return () => {
      clearTimeout(start);
      removeEventListener("scroll", onScroll);
    };
  }, [url]);
  const go = (changes: Record<string, string>) => {
    const next = new URLSearchParams(params.toString());
    Object.entries(changes).forEach(([k, val]) => (val ? next.set(F + k, val) : next.delete(F + k)));
    next.delete("paginate_page"); // a changed filter set invalidates the page number
    router.push(`/store?${next}`);
  };
  const offers = get("badge") === "special_offer";
  const chips = [
    ["/store", "all", !offers && !get("type") && !get("width")], // a size search lights no chip, like the prototype
    [`/store?${F}type=tire`, "tires", !offers && get("type") === "tire"],
    [`/store?${F}type=battery`, "batteries", !offers && get("type") === "battery"],
    [`/store?${F}badge=special_offer`, "offers", offers],
  ] as const;
  return (
    <div className="row spread storebar">
      <div className="row">
        {chips.map(([href, key, on]) => (
          <Link key={key} href={href} className={`b btn ${on ? "dark" : "ghost"}`}>
            {t(key)}
          </Link>
        ))}
      </div>
      <select
          aria-label={t("sortLabel")}
          className="sort"
          value={get("in_stock") ? "stock" : get("sort") === "price" ? "price" : "default"}
          onChange={(e) => go({ sort: e.target.value === "price" ? "price" : "", in_stock: e.target.value === "stock" ? "1" : "" })}
        >
          <option value="default">{t("sortDefault")}</option>
          <option value="price">{t("sortPrice")}</option>
          <option value="stock">{t("sortStock")}</option>
      </select>
    </div>
  );
}
