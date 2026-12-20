"use client";
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import toast from "react-hot-toast";
import { Link, usePathname, useRouter } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { useCartContext } from "@/providers/CartProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import { useSettings } from "@/providers/SettingsProvider";
import { useCompare } from "@/hooks/useCompare";
import { useLocalStore, writeLocal } from "@/hooks/useLocalStore";
import type { IProduct } from "@/types";
import Dlg from "./product/Dlg";
import { ReminderOpt } from "./checkout/Reminders";
import { Modal, WaIcon, imageOf, ratingOf, sizeOf, useMoney, warrantyOf } from "./ui";

export type TmCar = { make: string; model: string; year: string; size: string };
export type WelcomeOffer = { code: string; title: string; discount_percent: number; eligible: boolean };
type Dlg = "menu" | "cart" | "compare" | "car" | "help" | "exit" | null;

/** /store link filtered by a tyre size string such as "205/55 R16". */
export const storeHrefForSize = (size: string) => {
  const [w, r, d] = size.match(/\d+(\.\d+)?/g) ?? [];
  return w && r && d
    ? `/store?filter_products_width=${w}&filter_products_aspect_ratio=${r}&filter_products_rim_diameter=${d}&searchTab=size`
    : "/store";
};
export const productHref = (p: { id: number }) => `/store/${p.id}`;

export const NAV_MORE = [
  ["/about-us", "about"],
  ["/articles", "articles"],
  ["/contact", "contact"],
  ["/track-order", "track"],
  ["/favorites", "favorites"],
  ["/profile", "account"],
  ["/notifications", "notifications"],
  ["/privacy-policy", "privacy"],
  ["/termsAndConditions", "terms"],
] as const;
export const NAV_MAIN = [
  ["/", "home"],
  ["/store", "store"],
  ["/offers", "offers"],
  ["/services", "services"],
] as const;

interface Ctx {
  open: (d: Dlg) => void;
  close: () => void;
  /** Opens the WhatsApp helper with a context sentence ("I want to ask about …"). */
  help: (lead?: string, body?: string) => void;
  /** Pages set the default sentence used by the floating WhatsApp button. */
  setLead: (lead: string | null, body?: string) => void;
  car: TmCar | null;
  setCar: (c: TmCar | null) => void;
  /** Coupon the customer activated; re-applied whenever the cart changes. */
  coupon: string | null;
  setCoupon: (c: string | null) => void;
  welcome: WelcomeOffer | null;
  toggleCompare: (id: number) => void;
  inCompare: (id: number) => boolean;
  compareCount: number;
}
const TmCtx = createContext<Ctx | null>(null);
export const useTm = () => {
  const c = useContext(TmCtx);
  if (!c) throw new Error("useTm must be used inside TmProvider");
  return c;
};

/** Sets the sentence the floating WhatsApp button sends while this page is open. */
export function WaLead({ text, body }: { text: string; body?: string }) {
  const { setLead } = useTm();
  useEffect(() => {
    setLead(text, body);
    return () => setLead(null);
  }, [text, body, setLead]);
  return null;
}

const routeOf = (path: string) =>
  path === "/"
    ? "home"
    : /^\/store\/[^/]+/.test(path)
      ? "product"
      : path.startsWith("/checkout/confirm")
        ? "thanks"
        : path.startsWith("/checkout")
          ? "checkout"
          : path.split("/")[1] || "home";

export function TmProvider({ children, welcome: welcome0 = null }: { children: React.ReactNode; welcome?: WelcomeOffer | null }) {
  const t = useTranslations("tm.shell");
  const pathname = usePathname();
  const settings = useSettings();
  // a dialog belongs to the page it was opened on: navigating away closes it without an effect
  const [dlgAt, setDlgAt] = useState<{ d: Dlg; path: string }>({ d: null, path: "" });
  const dlg = dlgAt.path === pathname ? dlgAt.d : null;
  const setDlg = useCallback((d: Dlg) => setDlgAt({ d, path: pathname }), [pathname]);
  const [lead, setLeadText] = useState<string | null>(null);
  const [leadBody, setLeadBody] = useState<string | undefined>();
  const setLead = useCallback((l: string | null, body?: string) => {
    setLeadText(l);
    setLeadBody(body);
  }, []);
  const [helpLead, setHelpLead] = useState<string | undefined>();
  const [helpBody, setHelpBody] = useState<string | undefined>();
  const [car, setCar] = useLocalStore<TmCar | null>("tm_car", null);
  const [coupon, setCoupon] = useLocalStore<string | null>("tm_coupon", null);
  const [seenExit, setSeenExit] = useLocalStore<boolean>("tm_exit_seen", false);
  const cmp = useCompare();
  const { cart, appliedOffer, applyOffer, applyOfferError, isApplyingOffer, cartIsLoading } = useCartContext();
  const { isLogged } = useAuthContext();

  const { data: welcome = null } = useQuery({
    initialData: welcome0 ?? undefined,
    queryKey: ["welcome-offer", isLogged],
    queryFn: async () => (await axiosInstance.get<{ data: WelcomeOffer | null }>("offers/welcome")).data.data,
    retry: false,
    staleTime: 60_000,
  });

  const route = routeOf(pathname);
  useEffect(() => {
    document.body.dataset.route = route;
  }, [route]);

  // the API forgets the coupon whenever the cart changes: put it back quietly
  useEffect(() => {
    if (coupon && !appliedOffer && !applyOfferError && !isApplyingOffer && !cartIsLoading && cart.items.length)
      applyOffer({ code: coupon, silent: true });
  }, [coupon, appliedOffer, applyOfferError, isApplyingOffer, cartIsLoading, cart.items.length, cart.subtotal, applyOffer]);

  // exit intent (desktop pointer leaving through the top): show the first-order code once (spec p.1)
  useEffect(() => {
    if (!welcome?.eligible || coupon || seenExit || !["home", "store", "offers", "product"].includes(route)) return;
    const onOut = (e: MouseEvent) => {
      if (e.relatedTarget || e.clientY > 0 || !matchMedia("(hover:hover) and (pointer:fine)").matches) return;
      if (document.querySelector("dialog[open]")) return;
      setSeenExit(true);
      setDlg("exit");
    };
    document.addEventListener("mouseout", onOut);
    return () => document.removeEventListener("mouseout", onOut);
  }, [welcome, coupon, seenExit, route, setSeenExit, setDlg]);

  const toggleCompare = useCallback(
    (id: number) => {
      const had = cmp.has(id);
      if (!cmp.toggle(id)) return void toast.error(t("cmp.max"));
      if (!had && cmp.ids.length + 1 >= 2) setDlg("compare");
    },
    [cmp, t, setDlg],
  );

  const waText = (l?: string) =>
    t("help.hello") +
    (l || lead || t("help.default")) +
    (car && ["home", "store", "product"].includes(route) ? t("help.myCar", { car: `${car.make} ${car.model} ${car.year}` }) : "");
  const waNumber = (settings?.whatsapp_number ?? "").replace(/\D/g, "");

  const value = useMemo<Ctx>(
    () => ({
      open: setDlg,
      close: () => setDlg(null),
      help: (l, body) => {
        setHelpLead(l);
        setHelpBody(body);
        setDlg("help");
      },
      setLead,
      car,
      setCar,
      coupon,
      setCoupon,
      welcome,
      toggleCompare,
      inCompare: cmp.has,
      compareCount: cmp.ids.length,
    }),
    [car, setCar, coupon, setCoupon, welcome, toggleCompare, cmp.has, cmp.ids.length, setDlg, setLead],
  );
  const close = () => setDlg(null);

  return (
    <TmCtx.Provider value={value}>
      {children}
      <Modal open={dlg === "menu"} onClose={close}>
        <MenuList />
      </Modal>
      <Modal open={dlg === "cart"} onClose={close} side>
        <CartDrawer />
      </Modal>
      <Modal open={dlg === "compare"} onClose={close}>
        <Comparison />
      </Modal>
      <Modal open={dlg === "car"} onClose={close}>
        <CarCard />
      </Modal>
      <Modal open={dlg === "help"} onClose={close}>
        <div className="center sub">
          <h2>{t("help.title")}</h2>
          <p>{helpBody || leadBody || t("help.body")}</p>
          <p className="waMsg">{waText(helpLead)}</p>
          <a
            className="waLink"
            target="_blank"
            rel="noopener noreferrer"
            href={`https://wa.me/${waNumber}?text=${encodeURIComponent(waText(helpLead))}`}
          >
            <WaIcon />
            {t("help.open")}
          </a>
          <p className="muted sub">{t("help.note")}</p>
        </div>
      </Modal>
      <Dlg open={dlg === "exit"} onClose={close} id="rxbox">
        {welcome && (
          <>
            <div className="rxtop">
              <strong id="rxtitle">{t("welcome.exitTitle")}</strong>
              <button aria-label={t("close")} onClick={close}>
                ×
              </button>
            </div>
            <div className="rxinner">
              <div className="rxcenter">
                <b style={{ fontSize: 28 }}>{t("welcome.title", { percent: welcome.discount_percent })}</b>
                <p>{t("welcome.exitBody", { code: welcome.code })}</p>
                <small>{t("welcome.exitNote")}</small>
                <div className="rxacts">
                  <button
                    className="rxgo"
                    onClick={() => {
                      setCoupon(welcome.code);
                      writeLocal("tm_welcome_hidden", false);
                      toast.success(t("welcome.activated", { percent: welcome.discount_percent }));
                      close();
                    }}
                  >
                    {t("welcome.activate")}
                  </button>
                  <button
                    onClick={() => {
                      writeLocal("tm_welcome_hidden", true);
                      close();
                    }}
                  >
                    {t("welcome.no")}
                  </button>
                </div>
              </div>
            </div>
          </>
        )}
      </Dlg>
    </TmCtx.Provider>
  );
}

function MenuList() {
  const t = useTranslations("tm.shell");
  const { open } = useTm();
  return (
    <div className="sub menuList">
      {[...NAV_MAIN, ...NAV_MORE].map(([href, key]) => (
        <Link key={href} href={href} className="b">
          {t(key)}
        </Link>
      ))}
      <button onClick={() => open("compare")}>{t("comparison")}</button>
      <button onClick={() => open("car")}>{t("myCar")}</button>
    </div>
  );
}

function CarCard() {
  const t = useTranslations("tm.shell");
  const { car, setCar, close } = useTm();
  const router = useRouter();
  const edit = () => {
    close();
    router.push("/?finder=vehicle#finder");
  };
  useEffect(() => {
    if (!car) edit();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  if (!car) return null;
  return (
    <div className="center sub">
      <h2>
        {car.make} {car.model} {car.year}
      </h2>
      <bdi dir="ltr">{car.size}</bdi>
      <div className="row center sub">
        <Link className="btn" href={storeHrefForSize(car.size)} onClick={close}>
          {t("car.show")}
        </Link>
        <button className="btn ghost" onClick={edit}>
          {t("car.edit")}
        </button>
        <button
          onClick={() => {
            setCar(null);
            close();
            toast.success(t("car.deleted"));
          }}
        >
          {t("car.delete")}
        </button>
      </div>
    </div>
  );
}

/** Compare table (dialog and /compare page). */
export function Comparison() {
  const t = useTranslations("tm.shell");
  const money = useMoney();
  const { ids, clear } = useCompare();
  const { close } = useTm();
  const router = useRouter();
  const { data } = useQuery({
    queryKey: ["compare", ids],
    enabled: ids.length > 0,
    queryFn: async () => (await axiosInstance.get<{ data: IProduct[] }>("products", { params: { ids } })).data.data,
  });
  const items = ids.map((id) => data?.find((p) => p.id === id)).filter(Boolean) as IProduct[];
  const rows: [string, (p: IProduct) => React.ReactNode][] = [
    [t("cmp.product"), (p) => p.name],
    [t("cmp.size"), (p) => sizeOf(p)],
    [t("cmp.rating"), (p) => ratingOf(p)],
    [t("cmp.warranty"), (p) => t("cmp.months", { n: warrantyOf(p) })],
    [t("cmp.unitPrice"), (p) => (p.effective_price > 0 ? money(p.effective_price) : t("cmp.unavailable"))],
    [
      "",
      (p) => (
        <Link className="btn" href={productHref(p)}>
          {t("cmp.view")}
        </Link>
      ),
    ],
  ];
  return (
    <>
      <h2 className="sub">{t("cmp.title")}</h2>
      {ids.length ? (
        <>
          <div style={{ overflow: "auto" }}>
            <table>
              <tbody>
                {rows.map(([label, cell], i) => (
                  <tr key={i}>
                    <th>{label}</th>
                    {items.map((p) => (
                      <td key={p.id} style={{ minWidth: 116 }}>
                        <bdi>{cell(p)}</bdi>
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <p>{new Set(items.map(sizeOf)).size > 1 ? t("cmp.mismatch") : t("cmp.match")}</p>
          <button
            className="link"
            onClick={() => {
              clear();
              close();
              router.push("/store");
            }}
          >
            {t("cmp.clear")}
          </button>
        </>
      ) : (
        <p>{t("cmp.empty")}</p>
      )}
      <div className="center sub">
        <Link className="btn dark" href="/store" onClick={close}>
          {t("cmp.all")}
        </Link>
      </div>
    </>
  );
}

function CartDrawer() {
  const t = useTranslations("tm.shell");
  const money = useMoney();
  const { close, coupon, setCoupon } = useTm();
  const router = useRouter();
  const pathname = usePathname();
  const { cart, addOrUpdateItem, removeItem, appliedOffer, applyOffer, removeOffer, applyOfferError, isUpdating, isRemoving } =
    useCartContext();
  const [code, setCode] = useState(coupon ?? "");
  const busy = isUpdating || isRemoving;
  const active = !!appliedOffer;
  return (
    <>
      <h2 className="sub">{t("drawer.title")}</h2>
      {cart.items.map(({ product: p, quantity, unit_price, total }) => (
        <div className="line" key={p.id}>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={imageOf(p)} alt="" />
          <div>
            <b>{p.name}</b>
            {sizeOf(p) && (
              <>
                {" · "}
                <bdi dir="ltr">{sizeOf(p)}</bdi>
              </>
            )}
            <div>
              {quantity} × {money(unit_price)} = <b>{money(total)}</b>
            </div>
            {!p.in_stock && <small className="tag off">{t("drawer.unavailable")}</small>}
            <div className="row">
              <button
                className="btn ghost"
                disabled={busy}
                aria-label="−"
                onClick={() => (quantity > 1 ? addOrUpdateItem(p, quantity - 1) : removeItem(p.id))}
              >
                −
              </button>
              <span className="count">{quantity}</span>
              <button
                className="btn ghost"
                disabled={busy || quantity >= p.stock}
                aria-label="+"
                onClick={() => addOrUpdateItem(p, quantity + 1)}
              >
                +
              </button>
              <button disabled={busy} onClick={() => removeItem(p.id)}>
                {t("drawer.remove")}
              </button>
            </div>
          </div>
        </div>
      ))}
      {cart.items.length ? (
        <>
          <form
            className="row"
            onSubmit={(e) => {
              e.preventDefault();
              if (active) {
                removeOffer();
                setCoupon(null);
                setCode("");
              } else if (code.trim()) {
                setCoupon(code.trim().toUpperCase());
                applyOffer({ code: code.trim().toUpperCase(), silent: true });
              }
            }}
          >
            <input
              id="cartCode"
              placeholder={t("drawer.coupon")}
              readOnly={active}
              value={active ? appliedOffer.offer.code : code}
              onChange={(e) => setCode(e.target.value)}
            />
            <button className="btn ghost">{active ? t("drawer.removeCoupon") : t("drawer.apply")}</button>
          </form>
          <small id="cartError" role="status">
            {active ? t("drawer.discount", { amount: money(appliedOffer.discount) }) : applyOfferError}
          </small>
          <div className="row spread sub">
            {t("drawer.beforeShipping")} <b>{money(active ? appliedOffer.total : cart.subtotal)}</b>
          </div>
          <ReminderOpt />
          <Link className="btn full sub" href="/checkout" onClick={close}>
            {t("drawer.checkout")}
          </Link>
        </>
      ) : (
        <p>{t("drawer.empty")}</p>
      )}
      <button
        className="btn ghost full sub"
        onClick={() => {
          close();
          if (!cart.items.length || /^\/checkout/.test(pathname)) router.push("/store");
        }}
      >
        {t("drawer.continue")}
      </button>
    </>
  );
}
