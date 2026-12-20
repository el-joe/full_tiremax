"use client";
import { useEffect, useRef, useState } from "react";
import { AxiosError } from "axios";
import { useLocale, useTranslations } from "next-intl";
import axiosInstance from "@/utils/axiosInstance";
import { fmtDate, fmtTime } from "@/helpers/fmtDate";
import type { IOrder, IReservation } from "@/types";
import { useLocalStore } from "@/hooks/useLocalStore";
import { EXTRA_KEY, TrackSteps, type OrderExtra } from "./shared";
import Thanks from "./Thanks";

type Result = { kind: "order"; data: IOrder } | { kind: "booking"; data: IReservation };

/** Order / booking lookup by reference + phone; `type` only decides which one is tried first. */
export default function TrackOrder(init: { reference?: string; phone?: string; type?: string }) {
  const t = useTranslations("tm.checkout");
  const locale = useLocale();
  // the last order placed on this device is offered first, as in the prototype
  const [last] = useLocalStore<OrderExtra>(EXTRA_KEY, null);
  const [typed, setReference] = useState(init.reference);
  const reference = typed ?? last?.reference ?? "";
  const [phone, setPhone] = useState(init.phone ?? "");
  const [result, setResult] = useState<Result | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const search = async (ref: string, ph: string) => {
    setError("");
    setResult(null);
    setLoading(true);
    const kinds = init.type === "booking" ? (["booking", "order"] as const) : (["order", "booking"] as const);
    try {
      for (const kind of kinds) {
        try {
          const { data } = await axiosInstance.get(`${kind === "order" ? "orders" : "bookings"}/${encodeURIComponent(ref.trim().replace(/^#/, ""))}`, {
            params: { phone: ph.trim() },
          });
          return setResult({ kind, data: data.data } as Result);
        } catch (e) {
          if ((e as AxiosError).response?.status !== 404) throw e;
        }
      }
      setError(t("trackPage.notFound"));
    } catch {
      setError(t("failed"));
    } finally {
      setLoading(false);
    }
  };

  // opened from a message link (?reference=&phone=): look it up straight away
  const auto = useRef(false);
  useEffect(() => {
    if (auto.current || !init.reference || !init.phone) return;
    auto.current = true;
    search(init.reference, init.phone);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // a found order opens its thank-you page with the tracking steps shown (prototype findOrder)
  if (result?.kind === "order") return <Thanks order={result.data} track />;

  return (
    <section className="panel center sub tracking">
      <h1>{t("trackPage.title")}</h1>
      <p>{t("trackPage.intro")}</p>
      <form
        onSubmit={(e) => {
          e.preventDefault();
          search(reference, phone);
        }}
      >
        <input required placeholder={t("trackPage.reference")} aria-label={t("trackPage.reference")} dir="ltr" value={reference} onChange={(e) => setReference(e.target.value)} />
        <input
          required
          type="tel"
          inputMode="tel"
          placeholder={t("trackPage.phone")}
          aria-label={t("trackPage.phone")}
          dir="ltr"
          value={phone}
          onChange={(e) => setPhone(e.target.value)}
        />
        <button className="btn" disabled={loading}>
          {t("thanks.track")}
        </button>
      </form>
      <p id="orderState" role="status">
        {loading ? t("loading") : error}
      </p>
      {result && (
        <div className="tm-box tm-stack" style={{ textAlign: "start" }}>
          <div className="tm-row">
            <b dir="ltr">#{result.data.reference}</b>
            <span>
              {fmtDate(result.data.scheduled_at, locale)} · {fmtTime(result.data.scheduled_at, locale)}
            </span>
          </div>
          <TrackSteps status={result.data.status} branch />
          <span>
            {result.data.service?.name} · {result.data.branch?.name}
          </span>
        </div>
      )}
    </section>
  );
}
