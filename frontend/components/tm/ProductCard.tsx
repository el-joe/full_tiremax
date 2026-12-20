"use client";
import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { useCartContext } from "@/providers/CartProvider";
import type { IProduct } from "@/types";
import { AlertButton } from "./ProductAlert";
import { useFav } from "./catalog/useFav";
import { productHref, useTm } from "./TmProvider";
import { canBuy, imageOf, ratingOf, sizeOf, useMoney } from "./ui";
import { pic } from "@/helpers/pic";

/** Catalogue card of the approved prototype; used by home, store, favourites and product cross-sells. */
export default function ProductCard({ product: p, first = false }: { product: IProduct; first?: boolean }) {
  const t = useTranslations("tm.catalog.card");
  const ts = useTranslations("tm.shell.cmp");
  const money = useMoney();
  const { open, toggleCompare, inCompare } = useTm();
  const { addItem } = useCartContext();
  const { isFavorite, toggleFavorite } = useFav();
  const href = productHref(p);
  const buyable = canBuy(p);
  const liked = isFavorite(p.id);
  const b = p.battery_spec;
  return (
    <article className="panel card">
      <div className="row spread">
        <span className={buyable ? "tag" : "tag off"}>{t(buyable ? "inStock" : "outOfStock")}</span>
        <button className="heart" aria-label={t("favorite")} aria-pressed={liked} onClick={() => toggleFavorite(p)}>
          {liked ? "♥" : "♡"}
        </button>
        {p.type === "tire" && (
          <button className="cmp" onClick={() => toggleCompare(p.id)}>
            {ts(inCompare(p.id) ? "added" : "add")}
          </button>
        )}
      </div>
      <Link className="b cardface" href={href}>
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img className="pic" {...pic(imageOf(p), "card", first)} alt="" width={256} height={256} />
        <h3>{p.name}</h3>
        <bdi dir="ltr">
          {p.type === "battery" && b ? `${b.voltage}V · ${b.ampere_hour}Ah   ${b.cca}A` : `${sizeOf(p)}   ${ratingOf(p)}`}
        </bdi>
      </Link>
      {p.effective_price > 0 ? (
        <div className="money">
          <b className="price">{money(p.effective_price)}</b>
          {p.has_discount && <del>{money(p.price)}</del>}
          <small>{t("perUnit")}</small>
        </div>
      ) : (
        <p className="muted">{t("priceLater")}</p>
      )}
      <div className="row buy">
        {buyable ? (
          <>
            <Link className="b btn" href={href}>
              {t("chooseQty")}
            </Link>
            <button
              className="btn ghost"
              onClick={() => {
                addItem(p, 1);
                open("cart");
              }}
            >
              {t("addToCart")}
            </button>
          </>
        ) : (
          <>
            <Link className="b btn ghost" href={href}>
              {t("details")}
            </Link>
            <AlertButton product={p} />
          </>
        )}
      </div>
    </article>
  );
}

export const ProductGrid = ({ products }: { products: IProduct[] }) => (
  <div className="grid">
    {products.map((p, i) => (
      <ProductCard key={p.id} product={p} first={i < 2} />
    ))}
  </div>
);
