"use client";
import { useState } from "react";
import { useTranslations } from "next-intl";
import type { AxiosError } from "axios";
import type { IProduct } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { useAuthContext } from "@/providers/AuthProvider";
import { useLocalStore } from "@/hooks/useLocalStore";
import { isValidIraqiPhone, normalizeIraqiPhone } from "@/helpers/phone";
import Dlg from "./product/Dlg";
import { canBuy, imageOf, sizeOf, useMoney } from "./ui";

export type SavedAlert = { id?: number; kind: "stock" | "price"; name: string; size: string; image: string };
export const ALERTS_KEY = "tm_alerts"; // useLocalStore<Record<number, SavedAlert>>
const NONE: Record<number, SavedAlert> = {};

/** "بلغني لما يتوفر" / "نبهني لو السعر نزل" button + its dialog. */
export function AlertButton({ product }: { product: IProduct }) {
  const t = useTranslations("tm.product.alert");
  const money = useMoney();
  const { customer } = useAuthContext();
  const [alerts, setAlerts] = useLocalStore(ALERTS_KEY, NONE);
  const [open, setOpen] = useState(false);
  const [phone, setPhone] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [note, setNote] = useState<{ ok: boolean; text: string } | null>(null);

  const kind = canBuy(product) ? "price" : "stock";
  const saved = alerts[product.id];
  const size = sizeOf(product);
  const tel = phone ?? customer?.phone ?? "";
  const fail = (e: unknown) => {
    const res = (e as AxiosError<{ message?: string }>)?.response;
    // 5xx bodies can carry server internals: show the API message for 4xx only
    setNote({ ok: false, text: (res && res.status < 500 && res.data?.message) || t("error") });
  };

  const subscribe = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isValidIraqiPhone(tel)) return setNote({ ok: false, text: t("phoneInvalid") });
    setBusy(true);
    try {
      const { data } = await axiosInstance.post<{ data?: { id?: number } }>("product-alerts", {
        product_id: product.id,
        type: kind,
        phone: normalizeIraqiPhone(tel),
        name: customer?.name || undefined,
      });
      setAlerts({ ...alerts, [product.id]: { id: data.data?.id, kind, name: product.name, size, image: imageOf(product) } });
      setNote(null);
    } catch (err) {
      fail(err);
    }
    setBusy(false);
  };

  const cancel = async () => {
    setBusy(true);
    try {
      if (saved?.id) await axiosInstance.delete(`product-alerts/${saved.id}`);
    } catch (err) {
      // 404 = the alert was already sent and closed on the server: just forget it here
      if ((err as AxiosError)?.response?.status !== 404) {
        setBusy(false);
        return fail(err);
      }
    }
    const rest = { ...alerts };
    delete rest[product.id];
    setAlerts(rest);
    setNote({ ok: true, text: t("cancelled") });
    setBusy(false);
  };

  return (
    <>
      <button
        type="button"
        className="btn ghost"
        onClick={(e) => {
          e.stopPropagation();
          setNote(null);
          setOpen(true);
        }}
      >
        {saved ? t("active") : t(kind)}
      </button>
      <Dlg id="rxbox" open={open} onClose={() => setOpen(false)}>
        <div className="rxtop">
          <strong id="rxtitle">{t(kind)}</strong>
          <button type="button" aria-label={t("close")} onClick={() => setOpen(false)}>
            ×
          </button>
        </div>
        <div className="rxinner">
          <div className="rxprod">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img alt="" src={imageOf(product)} />
            <div>
              <b>
                <bdi>{product.name}</bdi> <bdi dir="ltr">{size}</bdi>
              </b>
              <small>
                {kind === "price" ? money(product.effective_price) : product.effective_price > 0 ? t("unavailable") : t("priceSoon")}
              </small>
            </div>
          </div>
          {saved ? (
            <>
              <div className="rxcenter">
                <b style={{ color: "#146744" }} role="status">
                  {t("done")}
                </b>
                <small>{t(saved.kind === "price" ? "donePrice" : "doneStock")}</small>
                {note && !note.ok && <small role="alert" style={{ color: "#a12716" }}>{note.text}</small>}
              </div>
              <div className="rxacts">
                <button type="button" disabled={busy} onClick={cancel}>
                  {t("cancel")}
                </button>
                <button type="button" className="rxgo" onClick={() => setOpen(false)}>
                  {t("ok")}
                </button>
              </div>
            </>
          ) : (
            <form className="rxcenter" onSubmit={subscribe} noValidate>
              {note?.ok && <b role="status">{note.text}</b>}
              <p>{t(size ? "askSize" : "ask")}</p>
              {/* a signed-in customer is alerted on the account's number, as in the prototype */}
              {!customer?.phone && (
                <label>
                  {t("phone")}
                  <input
                    type="tel"
                    dir="ltr"
                    inputMode="tel"
                    autoComplete="tel"
                    required
                    placeholder="07XX XXX XXXX"
                    value={tel}
                    onChange={(e) => setPhone(e.target.value)}
                  />
                </label>
              )}
              <small>{t("note")}</small>
              {note && !note.ok && <small role="alert" style={{ color: "#a12716" }}>{note.text}</small>}
              <div className="rxacts">
                <button className="rxgo" disabled={busy}>
                  {t("agree")}
                </button>
                <button type="button" onClick={() => setOpen(false)}>
                  {t("close")}
                </button>
              </div>
            </form>
          )}
        </div>
      </Dlg>
    </>
  );
}
