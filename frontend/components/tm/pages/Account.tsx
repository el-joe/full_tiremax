"use client";
import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { useAuthContext } from "@/providers/AuthProvider";
import { useTm } from "@/components/tm/TmProvider";
import Recent from "@/components/tm/Recent";

/** /profile landing: sign-in prompt + device shortcuts for guests, account links for customers. */
export default function Account() {
  const t = useTranslations("tm.pages.account");
  const { isLogged, customer, logout, authDialog } = useAuthContext();
  const { open } = useTm();
  // prototype order: favorites, alerts, my car, orders; the account-only pages follow
  const more = isLogged
    ? ([
        ["/profile/orders", "orders"],
        ["/profile/reservation", "bookings"],
        ["/profile/address", "addresses"],
        ["/profile/settings", "settings"],
      ] as const)
    : ([["/track-order", "orders"]] as const);
  return (
    <div className="tm tm-page tm-account">
      <h1 className="sub">{t("title")}</h1>
      <div className="panel center">
        <h2>{isLogged ? customer?.name : t("guestTitle")}</h2>
        {isLogged ? customer?.phone && <p dir="ltr">{customer.phone}</p> : <p>{t("guestText")}</p>}
        <div className="row center">
          <Link className="b" href="/favorites">
            {t("favorites")}
          </Link>
          <Link className="b" href="/notifications">
            {t("alerts")}
          </Link>
          <button onClick={() => open("car")}>{t("myCar")}</button>
          {more.map(([href, key]) => (
            <Link key={href} className="b" href={href}>
              {t(key)}
            </Link>
          ))}
        </div>
        <div className="row center sub">
          <Link className="b btn" href="/store">
            {t("products")}
          </Link>
          <button className="btn ghost" onClick={isLogged ? logout : () => authDialog.setOpen(true)}>
            {t(isLogged ? "logout" : "login")}
          </button>
        </div>
      </div>
      <Recent />
    </div>
  );
}
