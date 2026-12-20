"use client";
import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";
import type { AxiosError } from "axios";
import toast from "react-hot-toast";
import { Link } from "@/i18n/navigation";
import type { IProduct, IReview } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { useCartContext } from "@/providers/CartProvider";
import { useSettings } from "@/providers/SettingsProvider";
import Faq from "../Faq";
import { useFav } from "../catalog/useFav";
import { AlertButton } from "../ProductAlert";
import Recent, { MarkSeen } from "../Recent";
import { WaLead, useTm } from "../TmProvider";
import { Ico, Modal, WaIcon, canBuy, imageOf, ratingOf, sizeOf, useMoney, warrantyOf } from "../ui";
import { pic } from "@/helpers/pic";
import { soloPlay } from "./Dlg";
import Reviews from "./Reviews";

/** Audit M-04: descriptions arrive as one block with inline "▪/•" bullets; first chunk is the intro, the rest were bullets. */
function splitDescription(raw: string) {
  const text = raw.replace(/<[^>]+>/g, " ").replace(/\r/g, "");
  const parts = text.split(/\n+|\s*[▪•●■◾]\s*/).map((s) => s.trim()).filter(Boolean);
  return { intro: parts[0] ?? "", bullets: parts.slice(1) };
}

const jump = (id: string) => {
  const el = document.getElementById(id);
  if (!el) return window.scrollTo(0, 0);
  el.scrollIntoView({ block: "start", behavior: matchMedia("(prefers-reduced-motion:reduce)").matches ? "instant" : "smooth" });
};

export default function ProductView({ product: p, reviews, related }: { product: IProduct; reviews: IReview[]; related: IProduct[] }) {
  const t = useTranslations("tm.product");
  const money = useMoney();
  const settings = useSettings();
  const { open, help, toggleCompare, inCompare } = useTm();
  const { cart, addItem, buyNow, existsInCart } = useCartContext();
  const { isFavorite, toggleFavorite } = useFav();

  const tire = p.type === "tire";
  const bat = p.battery_spec;
  const buyable = canBuy(p);
  const size = bat ? `${bat.voltage}V · ${bat.ampere_hour}Ah` : sizeOf(p);
  const rating = bat ? `${bat.cca}A` : ratingOf(p);
  const warranty = warrantyOf(p);
  const photos = p.images?.length ? p.images.map((i) => i.url) : [imageOf(p)];

  const [q, setQ] = useState(1);
  const [frame, setFrame] = useState(0);
  const [playing, setPlaying] = useState(false);
  const [zoomed, setZoomed] = useState(false);
  const [gauge, setGauge] = useState(false);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (!playing) return;
    const id = setInterval(() => setFrame((f) => (f + 1) % photos.length), 2200);
    return () => clearInterval(id);
  }, [playing, photos.length]);

  const a = settings?.addon_product;
  const addon = tire && buyable && a && a.stock > 0 && a.id !== p.id ? a : null;
  const gaugeInCart = !!addon && existsInCart(addon.id);
  const gaugeOn = !!addon && gauge && !gaugeInCart;
  const total = q * p.effective_price + (gaugeOn ? addon.price : 0);
  const inCart = cart.items.find((i) => i.product_id === p.id)?.quantity ?? 0;

  const buy = async (direct: boolean) => {
    if (inCart + q > p.stock) {
      toast.error(t("overStock"));
      return open("cart");
    }
    if (gaugeOn) {
      // awaited so the two cart writes never race; the product request below returns the full cart
      setBusy(true);
      try {
        await axiosInstance.post("cart/items", { product_id: addon.id, quantity: 1 });
      } catch (e) {
        setBusy(false);
        return toast.error((e as AxiosError<{ message?: string }>)?.response?.data?.message || t("error"));
      }
      setBusy(false);
    }
    if (direct) return buyNow(p, inCart + q);
    addItem(p, q);
    open("cart");
  };

  const lead = t("waLead", { name: p.name, size }).trim() + (buyable ? t("waQty", { q }) : t("waWhen"));
  const wa = (label: string) => (
    <button className="waLink" onClick={() => help(lead)}>
      <WaIcon />
      {label}
    </button>
  );

  const other = tire && size ? related.find((o) => o.id !== p.id && o.type === "tire" && sizeOf(o) === size) : undefined;
  const text = p.description || p.short_description || "";
  const { intro, bullets } = splitDescription(text);
  const ts = p.tire_spec;
  const stats: [string, string][] = ts
    ? [
        [`${ts.width} mm`, t("stat.width")],
        [`${ts.aspect_ratio}%`, t("stat.aspect")],
        [`R${ts.rim_diameter}`, t("stat.rim")],
        [rating, t("stat.load")],
      ]
    : bat
      ? [
          [`${bat.voltage} V`, t("stat.voltage")],
          [`${bat.ampere_hour} Ah`, t("stat.capacity")],
          [`${bat.cca} A`, t("stat.cca")],
          [bat.size_code, t("stat.code")],
        ]
      : [];
  const specs: [string, string][] = [
    [t(bat ? "specCapacity" : "specSize"), size],
    [t(bat ? "specCca" : "specLoad"), rating],
  ];
  const branchPic = bat ? settings?.service_image_battery : settings?.service_image_tire;
  const pinQty = t("pinQty", { q }) + (gaugeOn ? t("pinGauge") : "") + t("pinEdit");

  return (
    <div className="tm tm-page">
      <WaLead text={lead} body={bat ? t("helpBattery") : undefined} />
      <MarkSeen product={{ id: p.id, name: p.name, size: sizeOf(p), image: imageOf(p) }} />
      <div className="crumb">
        <Link className="b" href="/">
          {t("home")}
        </Link>{" "}
        /{" "}
        <Link className="b" href="/store">
          {t("store")}
        </Link>{" "}
        / {p.name}
      </div>

      <section className="detail panel">
        <div className="gallery">
          <button
            className="zoom"
            aria-label={t("zoom")}
            onClick={() => {
              setPlaying(false);
              setZoomed(true);
            }}
          >
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img className="pic big" id="mainpic" {...pic(photos[frame], "big", true)} alt={p.name} width={640} height={640} />
          </button>
          {photos.length > 1 && (
            <div className="row center thumbs">
              {photos.map((src, j) => (
                <button
                  key={src}
                  className={j === frame ? "selected" : undefined}
                  onClick={() => {
                    setPlaying(false);
                    setFrame(j);
                  }}
                >
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img {...pic(src, "thumb")} alt={t("photo", { n: j + 1 })} />
                </button>
              ))}
              <button id="play" onClick={() => setPlaying(!playing)}>
                {t(playing ? "stop" : "play")}
              </button>
            </div>
          )}
        </div>

        <div className="decision">
          <div className="row spread">
            <span className={p.in_stock && p.stock > 0 ? "tag" : "tag off"}>{t(p.in_stock && p.stock > 0 ? "inStock" : "outOfStock")}</span>
            <button className="heart" aria-label={t("favorite")} aria-pressed={isFavorite(p.id)} onClick={() => toggleFavorite(p)}>
              {isFavorite(p.id) ? "♥" : "♡"}
            </button>
            {tire && (
              <button className="cmp" onClick={() => toggleCompare(p.id)}>
                {t(inCompare(p.id) ? "inCompare" : "addCompare")}
              </button>
            )}
          </div>
          <h1>{p.name}</h1>
          <div className="row spec">
            <bdi dir="ltr">
              {size} &nbsp; {rating}
            </bdi>{" "}
            {warranty > 0 && <small>{t("warranty", { months: warranty })}</small>}
          </div>
          {p.effective_price > 0 ? (
            <div className="money">
              <b className="price">{money(p.effective_price)}</b> {p.has_discount && <del>{money(p.price)}</del>}
              <small>{t("perPiece")}</small>
            </div>
          ) : (
            <p className="muted">{t("priceLater")}</p>
          )}
          {buyable ? (
            <>
              <div className="row spread quantity" id="selectQty">
                <b>{t("qty")}</b>
                <div className="row qty">
                  {[1, 2, 4]
                    .filter((n) => n <= p.stock)
                    .map((n) => (
                      <button key={n} className={n === q ? "btn dark" : "btn ghost"} aria-pressed={n === q} onClick={() => setQ(n)}>
                        {n}
                      </button>
                    ))}
                </div>
              </div>
              {tire && (
                <div id="fitCost" className="muted">
                  {q === 4 ? t("fitIncluded") : p.stock >= 4 ? t("fitFree") : t("fitLeft", { stock: p.stock })}
                </div>
              )}
              {addon && (
                <label className="bump">
                  <input
                    type="checkbox"
                    id="gauge"
                    checked={gauge || gaugeInCart}
                    disabled={gaugeInCart}
                    onChange={(e) => setGauge(e.target.checked)}
                  />
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  {addon.image && <img src={addon.image} alt={addon.name} />}
                  <span>
                    {gaugeInCart ? (
                      t("gaugeInCart")
                    ) : (
                      <>
                        {t("gauge")}
                        <small>{t("gaugeNote")}</small>
                      </>
                    )}
                  </span>
                  <b>{gaugeInCart ? t("gaugeAdded") : `+ ${money(addon.price)}`}</b>
                </label>
              )}
              {p.type === "battery" && <small>{t("batteryNote")}</small>}
              <div className="row spread subtotal">
                <b>{t("total")}</b>
                <b className="amount">{money(total)}</b>
              </div>
              <div className="buy row">
                <button className="btn" disabled={busy} onClick={() => buy(true)}>
                  {t("buyNow")}
                </button>
                <button className="btn ghost" disabled={busy} onClick={() => buy(false)}>
                  <Ico k="cart" /> {t("addToCart")}
                </button>
              </div>
            </>
          ) : (
            <p>{t("soldOut")}</p>
          )}
          <div className="row center alertline">
            <AlertButton product={p} />
            {wa(t("waTalk"))}
          </div>
        </div>
      </section>

      {other && (
        <div className="same row spread">
          <b>{t("same")}</b>
          <button
            className="hint"
            onClick={() => {
              [p.id, other.id].forEach((id) => inCompare(id) || toggleCompare(id));
              open("compare");
            }}
          >
            {t("sameCompare")} <Ico k="compare" />
          </button>
        </div>
      )}

      {/* the prototype's bar has four equal tabs; without a video the three left share the width */}
      <nav className="jumpTo" style={p.video ? undefined : { gridTemplateColumns: "repeat(3,1fr)" }}>
        <button onClick={() => jump("description")}>{t("jumpDesc")}</button>
        <button onClick={() => jump("specifications")}>{t("jumpSpecs")}</button>
        {p.video && <button onClick={() => jump("filmSection")}>{t("jumpVideo")}</button>}
        <button onClick={() => jump("rvHub")}>{t("jumpReviews")}</button>
      </nav>

      {text.trim() && (
        <section id="description" className="panel landDetail">
          <div>
            <small>{t("about", { name: p.name })}</small>
            <h2>{(p.description && p.short_description) || p.pattern_name || p.name}</h2>
            <p>{intro}</p>
            {bullets.length > 0 && (
              <ul style={{ listStyle: "disc", paddingInlineStart: "1.2em" }}>
                {bullets.map((b, i) => (
                  <li key={i}>{b}</li>
                ))}
              </ul>
            )}
          </div>
          <div className="leadPic">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img {...pic(photos[1] ?? photos[0], "wide")} alt="" />
          </div>
        </section>
      )}

      {/* the anchor stays even when the product has no spec record, so "المواصفات" always lands on the table below */}
      <div id="specifications" className={stats.length ? "readGrid" : undefined}>
        {stats.map(([n, label]) => (
          <div key={label}>
            <bdi>{n}</bdi>
            <small>{label}</small>
          </div>
        ))}
      </div>

      {p.video && (
        <section className="panel split videoFeature" id="filmSection">
          <div>
            <div className="movieUnit">
              <video
                playsInline
                controls
                preload="none"
                aria-label={p.name}
                src={p.video.url}
                poster={p.video.poster || imageOf(p)}
                onPlay={soloPlay}
              />
            </div>
          </div>
          <div>
            <small>{p.name}</small>
            <h2>{t(bat ? "videoBattery" : "videoTire")}</h2>
            <p>{t(bat ? "videoBatteryBody" : "videoTireBody")}</p>
            {wa(t(bat ? "waBattery" : "waTire"))}
          </div>
        </section>
      )}

      <div className="split more">
        <div className="panel">
          <h2>{t("specs")}</h2>
          {specs
            .filter(([, v]) => v)
            .map(([label, v]) => (
              <div className="row spread" key={label}>
                <span>{label}</span>
                <bdi dir="ltr">{v}</bdi>
              </div>
            ))}
          {warranty > 0 && (
            <div className="row spread">
              <span>{t("specWarranty")}</span>
              <bdi>{t("months", { months: warranty })}</bdi>
            </div>
          )}
        </div>
        <div className="panel fulfillment">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          {branchPic && <img {...pic(branchPic, "wide")} alt="" />}
          <div>
            <h2>{t("delivery")}</h2>
            <p>
              {t("deliveryBody")} {tire && t("deliveryFit")}
            </p>
            <Link className="b hint" href="/services">
              {t("branchDetails")}
            </Link>
          </div>
        </div>
      </div>

      <section className="panel sub svcExtra">
        <div>
          <h2>{t(bat ? "svcBattery" : "svcTire")}</h2>
          <p>{t(bat ? "svcBatteryBody" : "svcTireBody")}</p>
          <div className="row">
            <Link className="b btn dark" href="/services">
              {t("svcGo")}
            </Link>
            <Link className="b hint" href="/services">
              {t("svcAll")}
            </Link>
          </div>
        </div>
        {branchPic && (
          <div className="center">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img className="branchpic" {...pic(branchPic, "wide")} alt="" />
          </div>
        )}
      </section>

      <Reviews product={p} size={size} initial={reviews} />
      <Faq />
      <Recent excludeId={p.id} />

      <div className="pinbar always" id="pin">
        <button className="pinProduct" onClick={() => jump("selectQty")} title={t("pinBack")}>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img {...pic(imageOf(p), "thumb")} alt="" />
          <span>
            <b>{p.name}</b>
            <bdi dir="ltr">{size}</bdi>
          </span>
        </button>
        {buyable ? (
          <>
            <button className="pinPrice" onClick={() => jump("selectQty")}>
              <small id="pinQty">{pinQty}</small>
              <b className="amount">{money(total)}</b>
            </button>
            <button className="btn" disabled={busy} onClick={() => buy(true)}>
              {t("buyNow")}
            </button>
          </>
        ) : (
          <AlertButton product={p} />
        )}
        {wa(t("waExpert"))}
      </div>

      <Modal open={zoomed} onClose={() => setZoomed(false)}>
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img style={{ width: "100%", maxHeight: "72vh", objectFit: "contain" }} src={photos[frame]} alt={p.name} />
      </Modal>
    </div>
  );
}
