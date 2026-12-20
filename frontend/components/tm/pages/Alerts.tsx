"use client";
import { useEffect, useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import axios from "axios";
import { Link } from "@/i18n/navigation";
import type { INotification, IProduct } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { readLocal, useLocalStore } from "@/hooks/useLocalStore";
import { NOTIFICATIONS_UNREAD_COUNT_KEY } from "@/hooks/useNotifications";
import { useAuthContext } from "@/providers/AuthProvider";
import { useCartContext } from "@/providers/CartProvider";
import { ALERTS_KEY, type SavedAlert } from "@/components/tm/ProductAlert";
import Recent from "@/components/tm/Recent";
import Dlg from "@/components/tm/product/Dlg";
import { imageOf, sizeOf } from "@/components/tm/ui";

const NO_ALERTS: Record<number, SavedAlert> = {};
const KEY = ["notifications", "list"];

/** /notifications — this device's stock/price alerts, plus the account notifications when signed in. */
export default function Alerts() {
  const t = useTranslations("tm.pages.alerts");
  const ta = useTranslations("tm.product.alert");
  const locale = useLocale();
  const { isLogged } = useAuthContext();
  const { cart } = useCartContext();
  const [remind, setRemind] = useLocalStore<{ consent: boolean; phone: string }>("tm_remind", { consent: false, phone: "" }); // same key as the cart drawer
  const [manage, setManage] = useState<"all" | number | null>(null);
  const qc = useQueryClient();
  const [alerts, setAlerts] = useLocalStore<Record<number, SavedAlert>>(ALERTS_KEY, NO_ALERTS);
  const [failed, setFailed] = useState(false);
  const ids = Object.keys(alerts).map(Number);

  // alerts made on another device (same account) are added to this device's list
  useEffect(() => {
    let off = false;
    (async () => {
      const res = await axiosInstance<{ data: { id: number; product_id: number; type: "stock" | "price" }[] }>("product-alerts").catch(() => null);
      if (!res) return; // no guest token yet or API down: the device list stands
      const next = { ...readLocal(ALERTS_KEY, NO_ALERTS) };
      let added = false;
      for (const a of res.data.data) {
        if (next[a.product_id]) continue;
        const p = (await axiosInstance<{ data: IProduct }>(`products/${a.product_id}`).catch(() => null))?.data.data;
        if (!p) continue;
        next[a.product_id] = { id: a.id, kind: a.type, name: p.name, size: sizeOf(p), image: imageOf(p) };
        added = true;
      }
      if (added && !off) setAlerts(next);
    })();
    return () => {
      off = true;
    };
  }, [isLogged, setAlerts]);

  const saveRemind = (r: { consent: boolean; phone: string }) => {
    setRemind(r);
    // best effort, as in the cart drawer: the reminder is optional (spec p.6)
    axiosInstance.put("cart/reminder", { consent: r.consent, phone: r.phone || undefined, locale }).catch(() => {});
  };

  const card = (pid: number) => (
    <div className="rxprod">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img alt="" src={alerts[pid].image} loading="lazy" />
      <div>
        <b>
          <bdi>{alerts[pid].name}</bdi> <bdi dir="ltr">{alerts[pid].size}</bdi>
        </b>
        <small>{t(alerts[pid].kind === "price" ? "price" : "stock")}</small>
      </div>
    </div>
  );
  const one = typeof manage === "number" ? alerts[manage] : undefined;

  const cancel = async (pid: number) => {
    setFailed(false);
    const id = alerts[pid].id;
    try {
      if (id) await axiosInstance.delete(`product-alerts/${id}`);
    } catch (e) {
      // already closed on the server (sent or deleted) is fine; anything else keeps the alert listed
      if (!axios.isAxiosError(e) || e.response?.status !== 404) return setFailed(true);
    }
    const rest = { ...alerts };
    delete rest[pid];
    setAlerts(rest);
    setManage(null);
  };

  const { data: notes = [] } = useQuery({
    queryKey: KEY,
    queryFn: async () => (await axiosInstance<{ data: INotification[] }>("notifications")).data.data,
    enabled: isLogged,
  });
  const read = async (path: string) => {
    await axiosInstance.post(path).catch(() => {});
    qc.invalidateQueries({ queryKey: KEY });
    qc.invalidateQueries({ queryKey: NOTIFICATIONS_UNREAD_COUNT_KEY });
  };

  return (
    <div className="tm tm-page">
      <h1 className="sub">{t("title")}</h1>
      <div className="panel center">
        <p>{t("intro")}</p>
        {ids.length ? (
          <div className="al-list">
            {ids.map((pid) => (
              <div key={pid} className="al-item">
                <Link className="b" href={`/store/${pid}`}>
                  {card(pid)}
                </Link>
                <button className="btn ghost" onClick={() => setManage(pid)}>
                  {ta("active")}
                </button>
              </div>
            ))}
          </div>
        ) : (
          <p>{t("empty")}</p>
        )}
        <button className="btn dark sub" onClick={() => setManage("all")}>
          {t("manage")}
        </button>
      </div>
      <Dlg id="rxbox" open={manage !== null} onClose={() => setManage(null)}>
        <div className="rxtop">
          <strong id="rxtitle">{one ? ta(one.kind) : t("manageTitle")}</strong>
          <button type="button" aria-label={ta("close")} onClick={() => setManage(null)}>
            ×
          </button>
        </div>
        {one ? (
          <div className="rxinner">
            {card(manage as number)}
            <div className="rxcenter">
              <b style={{ color: "#146744" }} role="status">
                {ta("done")}
              </b>
              <small>{ta(one.kind === "price" ? "donePrice" : "doneStock")}</small>
              {failed && (
                <small role="alert" style={{ color: "#a12716" }}>
                  {t("cancelFailed")}
                </small>
              )}
            </div>
            <div className="rxacts">
              <button type="button" onClick={() => cancel(manage as number)}>
                {ta("cancel")}
              </button>
              <button type="button" className="rxgo" onClick={() => setManage(null)}>
                {ta("ok")}
              </button>
            </div>
          </div>
        ) : (
          <div className="rxinner">
            <div className="rxrule">
              <b>{t("cartTitle")}</b>
              {cart.items.length ? (
                <>
                  <label className="rxcheck">
                    <input
                      type="checkbox"
                      checked={remind.consent}
                      onChange={(e) => saveRemind({ ...remind, consent: e.target.checked })}
                    />
                    {t("cartRemind")}
                  </label>
                  {remind.consent && !isLogged && (
                    <input
                      type="tel"
                      dir="ltr"
                      inputMode="tel"
                      aria-label={t("cartPhone")}
                      placeholder={t("cartPhone")}
                      defaultValue={remind.phone}
                      onBlur={(e) => saveRemind({ consent: true, phone: e.target.value.trim() })}
                    />
                  )}
                </>
              ) : (
                <p>{t("cartEmpty")}</p>
              )}
              <small>{t("cartNote")}</small>
            </div>
            <div style={{ paddingTop: 14 }}>
              <b>{t("productsTitle")}</b>
              {ids.length ? (
                ids.map((pid) => (
                  <div key={pid} className="rxacts">
                    <button type="button" onClick={() => setManage(pid)}>
                      <bdi>{alerts[pid].name}</bdi> <bdi dir="ltr">{alerts[pid].size}</bdi> · {t("manageOne")}
                    </button>
                  </div>
                ))
              ) : (
                <p>{t("empty")}</p>
              )}
            </div>
          </div>
        )}
      </Dlg>
      {isLogged && (
        <section className="panel sub">
          <div className="row spread">
            <h2>{t("account")}</h2>
            {notes.some((n) => !n.read_at) && (
              <button className="hint" onClick={() => read("notifications/read-all")}>
                {t("markAll")}
              </button>
            )}
          </div>
          {notes.length ? (
            <div className="al-list">
              {notes.map((n) => (
                <button
                  key={n.id}
                  className="al-note"
                  disabled={!!n.read_at}
                  onClick={() => read(`notifications/${n.id}/read`)}
                  data-testid="m-notification"
                >
                  <b>
                    {n.title} {!n.read_at && <small className="al-new">{t("unread")}</small>}
                  </b>
                  <span>{n.body}</span>
                </button>
              ))}
            </div>
          ) : (
            <p>{t("noAccount")}</p>
          )}
        </section>
      )}
      <Recent />
    </div>
  );
}
