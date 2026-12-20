"use client";
import { useEffect, useRef } from "react";
import { useTranslations } from "next-intl";
import { Link, usePathname } from "@/i18n/navigation";
import { useCartContext } from "@/providers/CartProvider";
import { useSettings } from "@/providers/SettingsProvider";
import { useLocalStore } from "@/hooks/useLocalStore";
import useToggleLang from "@/hooks/useToggleLang";
import toast from "react-hot-toast";
import { Ico, WaIcon } from "./ui";
import { NAV_MAIN, NAV_MORE, useTm } from "./TmProvider";

/** Yellow first-order bar: activate / remove the code, or dismiss it (spec p.1). */
export function WelcomeBar() {
  const t = useTranslations("tm.shell.welcome");
  const { welcome, coupon, setCoupon } = useTm();
  const { removeOffer } = useCartContext();
  const [hidden, setHidden] = useLocalStore<boolean>("tm_welcome_hidden", false);
  const pathname = usePathname();
  // the prototype shows the offer bar on the home page only
  if (!welcome?.eligible || pathname !== "/") return null;
  const active = coupon === welcome.code;
  if (hidden && !active) return null;
  return (
    <div className="tm welcome">
      <div className="rxbar">
        <b>
          {t(active ? "active" : "title", { percent: welcome.discount_percent })} · <bdi>{welcome.code}</bdi>
        </b>
        <span>{t("scope")}</span>
        <button
          type="button"
          className={active ? "" : "rxgo"}
          onClick={() => {
            if (active) removeOffer();
            else toast.success(t("activated", { percent: welcome.discount_percent }));
            setCoupon(active ? null : welcome.code);
            setHidden(active);
          }}
        >
          {t(active ? "remove" : "activate")}
        </button>
        {!active && (
          <button aria-label={t("dismiss")} onClick={() => setHidden(true)}>
            ×
          </button>
        )}
      </div>
    </div>
  );
}

export function TmHeader() {
  const t = useTranslations("tm.shell");
  const pathname = usePathname();
  const { open, compareCount } = useTm();
  const { totalQuantity } = useCartContext();
  // like the prototype, only "home" and "store" light up
  const on = (href: string) => (href === "/" ? pathname === "/" : href === "/store" && pathname === href) ? "b on" : "b";
  return (
    <header className="tm" id="head">
      <div className="wrap row spread">
        <button className="mini" onClick={() => open("menu")} aria-label={t("menu")}>
          <Ico k="menu" />
        </button>
        <Link className="b logo" href="/" aria-label={t("brand")}>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/images/logo.avif" alt={t("brand")} width={92} height={61} />
        </Link>
        <nav className="row desk links">
          {[...NAV_MAIN, ...NAV_MORE.slice(0, 2).map(([h, k]) => [h, k] as const).reverse()].map(([href, key]) => (
            <Link key={href} href={href} className={on(href)}>
              {t(key)}
            </Link>
          ))}
          <button onClick={() => open("menu")} aria-label={t("allPages")}>
            <Ico k="menu" />
          </button>
        </nav>
        <div className="row tools">
          <button onClick={() => open("car")}>
            <Ico k="car" />
            {t("myCar")}
          </button>
          <button onClick={() => open("compare")} aria-label={t("comparison")}>
            <Ico k="compare" />
            <span className="desk">{t("compare")}</span>
            {compareCount || ""}
          </button>
          <button className="btn" onClick={() => open("cart")}>
            <Ico k="cart" />
            <span className="desk">{t("cart")}</span>
            <span className="count">{totalQuantity || 0}</span>
          </button>
        </div>
      </div>
    </header>
  );
}

export function TmFooter() {
  const t = useTranslations("tm.shell");
  const settings = useSettings();
  const { help } = useTm();
  const toggleLang = useToggleLang();
  return (
    <footer className="tm" id="foot">
      <div className="wrap">
        <div className="row spread foottop">
          <b>{settings?.site_name || t("brand")}</b>
          <Link className="b" href="/services">
            <Ico k="pin" /> {settings?.address || t("branchAddress")}
          </Link>
          <button onClick={() => help()}>{t("waHelp")}</button>
        </div>
        <nav className="footNav">
          {NAV_MORE.map(([href, key]) => (
            <Link key={href} href={href} className="b">
              {t(key)}
            </Link>
          ))}
        </nav>
        <p className="center foot-copy">
          {t("copyright", { year: new Date().getFullYear() })} ·{" "}
          <button className="link" onClick={toggleLang}>
            {t("language")}
          </button>
        </p>
      </div>
    </footer>
  );
}

/** Green floating WhatsApp button: icon-only on the buying pages, and on phones it moves off any control it would cover. */
export function WaFloat() {
  const t = useTranslations("tm.shell");
  const settings = useSettings();
  const { help } = useTm();
  const pathname = usePathname();
  const ref = useRef<HTMLButtonElement>(null);
  const product = /^\/store\/[^/]+/.test(pathname);
  const compact = product || /^\/(checkout|services\/[^/]+)/.test(pathname);
  useEffect(() => {
    // prototype avoidOverlap(): try the label, then the icon alone, each lifted in 12px steps; hide if nothing is free
    const avoid = () => {
      const f = ref.current;
      if (!f || product) return;
      f.dataset.away = "0";
      f.style.bottom = "";
      f.classList.remove("tiny");
      if (innerWidth > 800) return;
      const zones = Array.from(
        document.querySelectorAll(
          "main .btn,main .cmp,main .price,main .heart,main .hint,main button:not(.cardface),main a:not(.cardface),main input,main select,main video,footer button,footer a",
        ),
      )
        .map((b) => b.getBoundingClientRect())
        .filter((a) => a.top < innerHeight && a.bottom > innerHeight - 230 && a.left < 164);
      for (const small of [false, true]) {
        f.classList.toggle("tiny", small);
        const r = f.getBoundingClientRect();
        for (let offset = 0; offset <= 144; offset += 12) {
          if (!zones.some((a) => a.left < r.right && a.right > r.left && a.top < r.bottom - offset && a.bottom > r.top - offset)) {
            f.style.bottom = `calc(${14 + offset}px + env(safe-area-inset-bottom))`;
            return;
          }
        }
      }
      f.dataset.away = "1";
    };
    const raf = requestAnimationFrame(avoid);
    window.addEventListener("scroll", avoid, { passive: true });
    window.addEventListener("resize", avoid);
    return () => {
      cancelAnimationFrame(raf);
      window.removeEventListener("scroll", avoid);
      window.removeEventListener("resize", avoid);
    };
  }, [pathname, product]);
  if (!settings?.whatsapp_button_enabled || !settings.whatsapp_number) return null;
  return (
    <button
      ref={ref}
      id="waFloat"
      data-testid="whatsapp-fab"
      className={compact ? "tm waCompact" : "tm"}
      onClick={() => help()}
      aria-label={t("waHelp")}
    >
      <WaIcon />
      <span>{t("needHelp")}</span>
    </button>
  );
}
