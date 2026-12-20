"use client";
import { useState } from "react";
import toast from "react-hot-toast";
import { useLocale, useTranslations } from "next-intl";
import { Link, useRouter } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { fmtDate } from "@/helpers/fmtDate";
import { label } from "@/helpers/label";
import type { IOrder } from "@/types";
import { Modal, useMoney } from "../ui";
import { TrackSteps } from "../checkout/shared";
import { Confirm, Status } from "./bits";
import ReviewForm from "./ReviewForm";

type Item = IOrder["items"][number];

/** /profile/orders/[id]: the thank-you page's receipt layout for an order of the signed-in customer. */
export default function OrderDetail({ order }: { order: IOrder }) {
  const t = useTranslations("profile");
  const tc = useTranslations();
  const tk = useTranslations("tm.checkout");
  const te = useTranslations("cartAndPayment");
  const tl = useTranslations("labels");
  const ts = useTranslations("shipment");
  const tm = useTranslations("tm.account");
  const locale = useLocale();
  const money = useMoney();
  const router = useRouter();
  const [rating, setRating] = useState<Item | null>(null);

  const branch = order.type === "basra";
  const qty = order.items.reduce((n, i) => n + i.quantity, 0);
  const percent = order.subtotal > 0 ? +((order.discount / order.subtotal) * 100).toFixed(2) : 0;
  const payName =
    order.payment_method === "installment"
      ? te("payInInstallments")
      : order.payment_method === "cod"
        ? tk(branch ? "cashBranch" : "cashDelivery")
        : label(tl, order.payment_method);
  const bank = order.bank_details;
  const bankRows = [
    [te("bankName"), bank?.bank_name],
    [te("accountName"), bank?.account_name],
    [te("accountNumber"), bank?.account_number],
    ["IBAN", bank?.iban],
    ["SWIFT", bank?.swift],
  ].filter(([, v]) => v);
  const row = (key: string, val: React.ReactNode, c = "") => (
    <div className={`tm-row ${c}`}>
      <span>{key}</span>
      <b className={typeof val === "string" && /\d/.test(val) ? "tm-price" : undefined}>{val}</b>
    </div>
  );

  return (
    <>
      <div className="tm-flow">
        <Link className="b" href="/profile/orders">
          {tm("back")}
        </Link>
        <div className="ac-title">
          <h1>{t("orderDetails")}</h1>
          <p>{t("orderDetailsDescription")}</p>
        </div>
        <div className="tm-grid">
          <section className="tm-box tm-stack">
            <div className="tm-row">
              <h3 className="tm-title">
                {te("orderSummary")} <bdi dir="ltr">#{order.reference}</bdi>
              </h3>
              <Status s={order.status} />
            </div>
            <small>
              {te("date")}: {fmtDate(order.placed_at, locale)}
            </small>
            {order.items.map((i) => (
              <Link className="tm-item" key={i.id} href={`/store/${i.product_id}`}>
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
              </Link>
            ))}
            {row(tk("subtotal"), money(order.subtotal))}
            {order.discount > 0 && row(`${tk("discount")}${percent ? ` (⁦${percent}%⁩)` : ""}`, `− ${money(order.discount)}`, "tm-ok")}
            {row(tk("shipping"), branch ? tk("fromBranch") : order.shipping_fee ? money(order.shipping_fee) : tk("free"))}
            {branch && (order.installation_fee > 0 || qty >= 4) && row(tk("fitting"), order.installation_fee ? money(order.installation_fee) : tk("free"))}
            {row(tk("total"), money(order.total), "tm-sum")}
            {row(tk("payment"), payName)}
            {order.payment_method === "installment" &&
              row(te("dueToday"), `${money(order.down_payment ?? 0)} · ${order.installment_months} × ${money(order.installment_amount ?? 0)}`)}
            {bank && (
              <div className="tm-bank" data-testid="bank-details">
                <b>{te("bankTransfer")}</b>
                <small>
                  {te("transferTotalTo", {
                    amount: order.total.toLocaleString("en-US"),
                  })}
                </small>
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
            <section className="tm-box tm-stack">
              <h3 className="tm-title">{tm("tracking")}</h3>
              <TrackSteps status={order.status} branch={branch} />
              {(order.shipping_company || order.tracking_number) && (
                <div data-testid="shipment-info">
                  {order.shipping_company && row(ts("company"), order.shipping_company)}
                  {order.tracking_number &&
                    row(
                      ts("number"),
                      <bdi dir="ltr" style={{ userSelect: "all" }}>
                        {order.tracking_number}
                      </bdi>,
                    )}
                </div>
              )}
            </section>

            <section className="tm-box tm-stack">
              <h3 className="tm-title">{t(branch ? "branchPickup" : "deliveryAddress")}</h3>
              {branch ? (
                <p>
                  <b>{order.branch?.name}</b>
                  <br />
                  {order.branch?.address}
                  <br />
                  <bdi dir="ltr">{order.branch?.phone}</bdi>
                </p>
              ) : (
                <p>
                  {order.shipping_address}
                  <br />
                  <bdi dir="ltr">{order.customer_phone}</bdi>
                </p>
              )}
            </section>

            {order.status === "cancelled" && order.cancellation_reason && (
              <section className="tm-box tm-stack ac-reason">
                <h3>{t("cancellationReason")}</h3>
                <p>{order.cancellation_reason}</p>
              </section>
            )}

            {["delivered", "completed"].includes(order.status) && (
              <section className="tm-box tm-stack">
                <h3 className="tm-title">{t("rateYourProducts")}</h3>
                <small>{t("rateYourProductsDescription")}</small>
                {order.items.map((i) => (
                  <div className="tm-row" key={i.id}>
                    <b dir="auto">{i.product_name}</b>
                    {i.reviewed ? (
                      <span className="tag">{t("rated")}</span>
                    ) : (
                      <button className="tm-go" onClick={() => setRating(i)}>
                        ★ {t("rate")}
                      </button>
                    )}
                  </div>
                ))}
              </section>
            )}

            <div className="tm-row">
              {["pending", "confirmed"].includes(order.status) && (
                <Confirm
                  className="tm-drop"
                  label={t("cancelOrder")}
                  title={t("cancelOrder")}
                  text={t("cancelOrderWarning")}
                  yes={t("cancelOrder")}
                  no={t("keepOrder")}
                  onYes={async () => {
                    await axiosInstance.post(`orders/${order.id}/cancel`);
                    toast.success(tc("orderCancelledSuccessfully"));
                    router.refresh();
                  }}
                />
              )}
              <span>
                {tm("needHelp")}{" "}
                <Link className="b" href="/contact">
                  {tm("contact")}
                </Link>
              </span>
            </div>
          </div>
        </div>
      </div>

      {/* outside .tm-flow, whose button styles would repaint the dialog */}
      <Modal open={!!rating} onClose={() => setRating(null)}>
        <h2 className="sub">{t("rateProduct")}</h2>
        <p dir="auto">{rating?.product_name}</p>
        {rating && (
          <ReviewForm
            productId={rating.product_id}
            orderId={order.id}
            onSuccess={() => {
              setRating(null);
              router.refresh();
            }}
          />
        )}
      </Modal>
    </>
  );
}
