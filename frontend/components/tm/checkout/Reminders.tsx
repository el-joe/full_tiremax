"use client";
import { useEffect, useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { isValidIraqiPhone } from "@/helpers/phone";
import { useCartContext } from "@/providers/CartProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import { useLocalStore } from "@/hooks/useLocalStore";
import { ALERTS_KEY, type SavedAlert } from "../ProductAlert";
import Dlg from "../product/Dlg";
import { sizeOf, useMoney } from "../ui";

type Remind = { consent: boolean; phone: string };
const OFF: Remind = { consent: false, phone: "" };
const NONE: Record<number, SavedAlert> = {};

/**
 * The prototype's reminderOpt(): cart-reminder consent + the "reminders and alerts" dialog (04b).
 * `phone` = the number typed at checkout; without it a guest is asked for one here.
 */
export function ReminderOpt({ phone }: { phone?: string }) {
  const t = useTranslations("tm.checkout.reminders");
  const locale = useLocale();
  const money = useMoney();
  const { cart, appliedOffer } = useCartContext();
  const { isLogged } = useAuthContext();
  const [remind, setRemind] = useLocalStore<Remind>("tm_remind", OFF);
  const [alerts] = useLocalStore(ALERTS_KEY, NONE);
  const [open, setOpen] = useState(false);

  const typed = phone && isValidIraqiPhone(phone) ? phone : "";
  const save = (r: Remind) => {
    setRemind(r);
    // best effort: the reminder is optional and must never block the cart or checkout (spec p.6)
    axiosInstance.put("cart/reminder", { consent: r.consent, phone: r.phone || undefined, locale }).catch(() => {});
  };
  // consent given before the number was typed: send the number once it is complete
  useEffect(() => {
    if (remind.consent && typed && typed !== remind.phone) save({ consent: true, phone: typed });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [typed, remind.consent]);

  const check = (
    <label className="rxcheck" style={{ display: "flex", alignItems: "center", gap: 10, cursor: "pointer", minHeight: 44, margin: 0 }}>
      <input
        type="checkbox"
        style={{ width: 20, height: 20, accentColor: "#111", flexShrink: 0 }}
        checked={remind.consent}
        onChange={(e) => save({ consent: e.target.checked, phone: typed || remind.phone })}
      />
      {t("cart")}
    </label>
  );
  const ids = Object.keys(alerts);

  return (
    <div style={{ fontSize: 15 }}>
      {check}
      {remind.consent && !isLogged && phone === undefined && (
        <input
          type="tel"
          dir="ltr"
          inputMode="tel"
          autoComplete="tel"
          aria-label={t("phone")}
          placeholder={t("phone")}
          defaultValue={remind.phone}
          onBlur={(e) => save({ consent: true, phone: e.target.value.trim() })}
          style={{ display: "block", width: "100%", margin: "0 0 8px", height: 44, borderRadius: 10, border: "1px solid #ccc", padding: "0 12px" }}
        />
      )}
      <button type="button" className="btn ghost" onClick={() => setOpen(true)}>
        {t("preview")}
      </button>
      <Dlg id="rxbox" open={open} onClose={() => setOpen(false)}>
        <div className="rxtop">
          <strong id="rxtitle">{t("title")}</strong>
          <button type="button" aria-label={t("close")} onClick={() => setOpen(false)}>
            ×
          </button>
        </div>
        <div className="rxinner">
          <div className="rxrule" style={{ paddingTop: 0 }}>
            <b>{t("abandoned")}</b>
            {cart.items.length ? check : <p>{t("noCart")}</p>}
            <small>{t("beforeOrder")}</small>
            {cart.items.length > 0 && remind.consent && (
              <div className="rxmsg">
                <b>{t("from")}</b>
                <p>
                  {t("still")}
                  {cart.items.map((i) => (
                    <span key={i.id}>
                      <br />
                      <bdi>{i.product.name}</bdi> <bdi dir="ltr">{sizeOf(i.product)}</bdi> × {i.quantity}
                    </span>
                  ))}
                  <br />
                  {t("beforeShipping")} {money(appliedOffer ? appliedOffer.total : cart.subtotal)}
                </p>
                <button type="button" onClick={() => setOpen(false)}>
                  {t("restore")}
                </button>
              </div>
            )}
          </div>
          <div style={{ paddingTop: 14 }}>
            <b>{t("alerts")}</b>
            {ids.length ? (
              ids.map((id) => (
                <div className="rxacts" key={id}>
                  <Link className="b" href={`/store/${id}`}>
                    <bdi>{alerts[+id].name}</bdi> <bdi dir="ltr">{alerts[+id].size}</bdi> · {t("manage")}
                  </Link>
                </div>
              ))
            ) : (
              <p>{t("noAlerts")}</p>
            )}
          </div>
        </div>
      </Dlg>
    </div>
  );
}
