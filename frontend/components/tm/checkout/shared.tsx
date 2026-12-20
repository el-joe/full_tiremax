"use client";
import { useTranslations } from "next-intl";
import type { IService } from "@/types";

/** Branch slots are Baghdad wall-clock times. */
export const baghdad = (day: string, time: string) => `${day}T${time}:00+03:00`;

/** What the device remembers about the last order placed here (slot + service booked with it). */
export type OrderExtra = {
  id: number;
  reference?: string;
  booking_at?: string;
  service?: { id: number; name: string; price: number; booking_id?: number };
} | null;
export const EXTRA_KEY = "tm_order_extra";

export const ALIGNMENT = /align|زوايا|ميزانية/i;
export const ELECTRICAL = /electric|كهرب/i;
export const findService = (list: IService[] | undefined, re: RegExp) =>
  list?.find((s) => (re.test(s.slug) || re.test(s.name)) && s.price > 0);

const NOW: Record<string, number> = { pending: 1, confirmed: 2, processing: 2, shipped: 3, delivered: 4, completed: 4 };

/** The prototype's 4 tracking steps, driven by the real order / booking status. */
export function TrackSteps({ status, branch }: { status: string; branch: boolean }) {
  const t = useTranslations("tm.checkout");
  const ts = useTranslations("mobilePages.status");
  const now = NOW[status];
  if (now === undefined) return <p>{ts.has(status) ? ts(status) : status}</p>;
  const steps = [
    t("track.received"),
    t(status === "pending" ? "track.waiting" : "track.confirmed"),
    t("track.preparing"),
    t(branch ? "track.pickup" : "track.delivery"),
  ];
  return (
    <div className="tm-steps">
      {steps.map((s, i) => (
        <div key={i} className={`tm-track-step${i < now ? " done" : i === now ? " now" : ""}`} aria-current={i === now ? "step" : undefined}>
          {s}
          {i === 1 && status === "pending" && (
            <>
              <br />
              <small style={{ color: "#555", fontWeight: 400 }}>{t(branch ? "track.waitingBranch" : "track.waitingDelivery")}</small>
            </>
          )}
        </div>
      ))}
    </div>
  );
}

/** The single optional add-on card (spec p.5): offered, or accepted with a way back. */
export function OfferCard({
  tag,
  title,
  sub,
  img,
  price,
  before,
  after,
  note,
  added,
  action,
  onAction,
  onRemove,
  onPass,
  busy,
}: {
  tag: string;
  title: string;
  sub?: React.ReactNode;
  img: React.ReactNode;
  price: React.ReactNode;
  before: string;
  after: string;
  note?: string;
  added?: boolean;
  action: string;
  onAction: () => void;
  onRemove?: () => void;
  onPass?: () => void;
  busy?: boolean;
}) {
  const t = useTranslations("tm.checkout");
  return (
    <section className="tm-box tm-stack tm-offer" aria-live="polite">
      <div className="tm-row">
        {added ? <b className="tm-ok">✓ {t("offer.added")}</b> : <span className="tm-label">{tag}</span>}
        {added && onRemove && (
          <button type="button" className="tm-drop" disabled={busy} onClick={onRemove}>
            {t("offer.remove")}
          </button>
        )}
      </div>
      <div className="tm-feature">
        <span className="tm-img">{img}</span>
        <div>
          {added ? <b>{title}</b> : <h3>{title}</h3>}
          {!added && sub && <small>{sub}</small>}
          <div>{price}</div>
        </div>
      </div>
      <div className="tm-cost tm-pair">
        <div>
          <small>{t("offer.without")}</small>
          <b>{before}</b>
        </div>
        <div>
          <small>{t("offer.with")}</small>
          <b>{after}</b>
        </div>
      </div>
      {note && <small>{note}</small>}
      {!added && (
        <button type="button" className="tm-dark" disabled={busy} onClick={onAction}>
          {action}
        </button>
      )}
      {!added && onPass && (
        <button type="button" className="tm-pass" onClick={onPass}>
          {t("offer.pass")}
        </button>
      )}
    </section>
  );
}
