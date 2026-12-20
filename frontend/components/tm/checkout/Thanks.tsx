"use client";
import { useState } from "react";
import { useMutation, useQuery } from "@tanstack/react-query";
import { AxiosError } from "axios";
import toast from "react-hot-toast";
import { useLocale, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { label } from "@/helpers/label";
import { useAuthContext } from "@/providers/AuthProvider";
import { useSettings } from "@/providers/SettingsProvider";
import { useLocalStore } from "@/hooks/useLocalStore";
import type { IOrder, IReservation, IService } from "@/types";
import { Ico, useMoney } from "../ui";
import { ALIGNMENT, EXTRA_KEY, findService, OfferCard, TrackSteps, type OrderExtra } from "./shared";

/** "2026-12-20 10:00" on the Baghdad clock, the way the prototype writes dates (non-breaking hyphens: a date never wraps). */
const iso = (d: string) =>
  new Date(d).toLocaleString("sv-SE", { timeZone: "Asia/Baghdad", dateStyle: "short", timeStyle: "short" }).replace(/-/g, "\u2011");

// `booking` is optional: older API versions do not return the linked branch visit
type Order = IOrder & { booking?: { scheduled_at: string } | null };

/** `track` = arriving from the track-order page: the steps start open, as in the prototype. */
export default function Thanks({ order, track: tracked = false }: { order: Order; track?: boolean }) {
  const t = useTranslations("tm.checkout");
  const te = useTranslations("cartAndPayment");
  const tl = useTranslations("labels");
  const ts = useTranslations("mobilePages.status");
  const locale = useLocale();
  const money = useMoney();
  const settings = useSettings();
  const { isLogged, authDialog } = useAuthContext();
  const [stored, setStored] = useLocalStore<OrderExtra>(EXTRA_KEY, null);
  const extra = stored?.id === order.id ? stored : null;
  const [track, setTrack] = useState(tracked);
  const [copied, setCopied] = useState("");

  const branch = order.type === "basra";
  const visit = order.booking?.scheduled_at ?? extra?.booking_at;
  const dead = ["cancelled", "refunded"].includes(order.status);
  // the order can still take an addition only before it is prepared or paid (spec p.5)
  const open = ["pending", "confirmed"].includes(order.status) && order.payment_status !== "paid";
  const qty = order.items.reduce((n, i) => n + i.quantity, 0);
  const gift = order.next_order_coupon;
  const gauge = settings?.addon_product;

  const { data: services } = useQuery({
    queryKey: ["services"],
    enabled: branch && open,
    queryFn: async () => (await axiosInstance<{ data: IService[] }>("services")).data.data,
  });
  const align = extra?.service ?? (visit ? findService(services, ALIGNMENT) : undefined);

  const onError = (e: AxiosError<{ message?: string }>) => void toast.error(e.response?.data?.message ?? t("failed"));
  const { mutate: addService, isPending: adding } = useMutation({
    mutationFn: async () =>
      (
        await axiosInstance.post<{ data: IReservation }>("bookings", {
          branch_id: order.branch!.id,
          service_id: align!.id,
          order_id: order.id,
          scheduled_at: visit,
          customer_name: order.customer_name,
          customer_phone: order.customer_phone,
          locale,
        })
      ).data.data,
    onSuccess: (b) => setStored({ id: order.id, reference: order.reference, booking_at: visit, service: { id: align!.id, name: align!.name, price: align!.price, booking_id: b.id } }),
    onError,
  });
  const { mutate: dropService, isPending: dropping } = useMutation({
    mutationFn: async () => axiosInstance.post(`bookings/${extra!.service!.booking_id}/cancel`),
    onSuccess: () => setStored({ id: order.id, reference: order.reference, booking_at: visit }),
    onError,
  });

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(gift!.code);
      setCopied(t("voucher.copied"));
    } catch {
      setCopied(t("voucher.manual"));
    }
  };

  const row = (key: string, val: React.ReactNode, c = "") => (
    <div className={`tm-row ${c}`}>
      <span>{key}</span>
      <b className={typeof val === "string" && /\d/.test(val) ? "tm-price" : undefined}>{val}</b>
    </div>
  );
  const bank = order.bank_details;
  const bankRows = [
    [te("bankName"), bank?.bank_name],
    [te("accountName"), bank?.account_name],
    [te("accountNumber"), bank?.account_number],
    ["IBAN", bank?.iban],
    ["SWIFT", bank?.swift],
  ].filter(([, v]) => v);
  const payName =
    order.payment_method === "installment"
      ? te("payInInstallments")
      : order.payment_method === "cod"
        ? t(branch ? "cashBranch" : "cashDelivery")
        : label(tl, order.payment_method);
  const svcImg = (s?: { image_url?: string | null }) =>
    // eslint-disable-next-line @next/next/no-img-element
    s?.image_url ? <img src={s.image_url} alt="" /> : <Ico k="wheel" />;

  return (
    <div className="tm-flow">
      <section className="tm-center tm-stack tm-receipt" style={{ marginBottom: 22, gap: 12 }}>
        <span className="tm-stamp">{dead ? "×" : "✓"}</span>
        <h2 style={{ margin: 0 }}>
          {t("thanks.title")}
          <br />
          {t(dead ? "thanks.cancelled" : order.status === "pending" ? "thanks.received" : "thanks.confirmed")}
        </h2>
        <p>
          {t("thanks.number")} <b dir="ltr">#{order.reference}</b> ·{" "}
          {order.status === "pending" ? t("track.waiting") : order.status === "confirmed" ? t("track.confirmed") : ts.has(order.status) ? ts(order.status) : order.status}
        </p>
        <b>
          {branch
            ? [t(order.installation_fee > 0 || qty >= 4 ? "thanks.pickupFit" : "thanks.pickup"), order.branch?.name, ...(visit ? iso(visit).split(" ") : [])]
                .filter(Boolean)
                .join(" · ")
            : t("thanks.deliverTo", { place: order.governorate?.name ?? "" })}
        </b>
        {order.payment_method !== "cod" && (
          <small>
            {payName} · {ts.has(order.payment_status) ? ts(order.payment_status) : order.payment_status}
          </small>
        )}
        {order.tracking_number && (
          <small>
            {t("trackPage.tracking")} <bdi dir="ltr">{[order.shipping_company, order.tracking_number].filter(Boolean).join(" · ")}</bdi>
          </small>
        )}
        <button className="tm-go" aria-expanded={track} aria-controls="tm-track" onClick={() => setTrack(!track)}>
          {t(track ? "thanks.hideTrack" : "thanks.track")}
        </button>
        <div hidden={!track} id="tm-track" className="tm-box">
          <TrackSteps status={order.status} branch={branch} />
        </div>
      </section>

      <div className="tm-grid">
        <section className="tm-box tm-stack">
          <div className="tm-row">
            <h3 className="tm-title">{t("summary")}</h3>
          </div>
          {order.items.map((i) => (
            <div className="tm-item" key={i.id}>
              <span className="tm-img">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={i.image || "/images/tire-placeholder.avif"} alt="" />
              </span>
              <div>
                <b dir="auto">{i.product_name}</b>
                <br />
                <small>
                  {i.quantity} × {money(i.unit_price)}
                </small>
              </div>
              <b className="tm-price">{money(i.total)}</b>
            </div>
          ))}
          {extra?.service &&
            row(
              extra.service.name,
              <>
                {money(extra.service.price)} <small>{t("offer.payAtBranch")}</small>
              </>,
            )}
          {row(t("subtotal"), money(order.subtotal))}
          {row(t("discount"), order.discount ? `− ${money(order.discount)}` : money(0), order.discount ? "tm-ok" : "")}
          {row(t("shipping"), branch ? t("fromBranch") : order.shipping_fee ? money(order.shipping_fee) : t("free"))}
          {branch && (order.installation_fee > 0 || qty >= 4) && row(t("fitting"), order.installation_fee ? money(order.installation_fee) : t("free"))}
          {row(t("total"), money(order.total), "tm-sum")}
          {row(t("payment"), payName)}
          {order.payment_method === "installment" &&
            row(te("dueToday"), `${money(order.down_payment ?? 0)} · ${order.installment_months} × ${money(order.installment_amount ?? 0)}`)}
          {bank && (
            <div className="tm-bank" data-testid="bank-details">
              <b>{te("bankTransfer")}</b>
              <small>{te("transferTotalTo", { amount: order.total.toLocaleString("en-US") })}</small>
              {bankRows.map(([l, v]) => (
                <div className="tm-row" key={l}>
                  <small>{l}</small>
                  <b dir="ltr">{v}</b>
                </div>
              ))}
            </div>
          )}
        </section>

        <div className="tm-stack">
          {branch && align && (extra?.service || open) ? (
            <OfferCard
              tag={t("offer.beforePrep")}
              added={!!extra?.service}
              busy={adding || dropping}
              title={align.name}
              sub={t("offer.alignSub")}
              img={svcImg(align as { image_url?: string })}
              price={
                <>
                  <b>{money(align.price)}</b> <small>{t("offer.payAtBranch")}</small>
                </>
              }
              before={money(order.total)}
              after={money(order.total + align.price)}
              action={t("offer.addAfter")}
              onAction={() => addService()}
              onRemove={open && extra?.service?.booking_id ? () => dropService() : undefined}
            />
          ) : branch && !dead ? (
            <div className="tm-row">
              <small>{t("offer.servicesHint")}</small>
              <Link className="b" href="/services">
                {t("offer.services")}
              </Link>
            </div>
          ) : (
            !dead &&
            gauge &&
            gauge.stock > 0 &&
            !order.items.some((i) => i.product_id === gauge.id) && (
              <section className="tm-box tm-stack tm-offer">
                <div className="tm-row">
                  <span className="tm-label">{t("offer.nextTime")}</span>
                </div>
                <div className="tm-feature">
                  <span className="tm-img">
                    {/* eslint-disable-next-line @next/next/no-img-element */}
                    {gauge.image ? <img src={gauge.image} alt="" /> : <Ico k="wheel" />}
                  </span>
                  <div>
                    <h3>{gauge.name}</h3>
                    <small>{t("offer.gaugeSub")}</small>
                    <div>
                      <b>{money(gauge.price)}</b>
                    </div>
                  </div>
                </div>
                <Link className="b tm-dark tm-center" href={`/store/${gauge.id}`}>
                  {t("offer.viewGauge")}
                </Link>
              </section>
            )
          )}

          {gift && (
            <section className="tm-box tm-stack tm-center tm-voucher">
              <h3>{t("voucher.title", { percent: gift.discount_percent.toLocaleString(locale === "ar" ? "ar-EG" : "en-US") })}</h3>
              <div className="tm-row">
                <b dir="ltr" className="tm-code">
                  {gift.code}
                </b>
                <button className="tm-go" onClick={copy}>
                  {t("voucher.copy")}
                </button>
              </div>
              <span id="tm-copy" role="status">
                {copied}
              </span>
              <small style={{ color: "#eee" }}>{t("voucher.terms", { date: iso(gift.expires_at).slice(0, 10) })}</small>
            </section>
          )}

          <div className="tm-center tm-row" style={{ justifyContent: "center" }}>
            <Link className="b tm-dark" href="/store">
              {t("thanks.continue")}
            </Link>
            {isLogged ? (
              <Link className="b" href="/profile">
                {t("thanks.account")}
              </Link>
            ) : (
              order.is_guest && <button onClick={() => authDialog.setOpen(true)}>{t("thanks.signup")}</button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
