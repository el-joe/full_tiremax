"use client";
import { useLocale, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { fmtDate, fmtTime } from "@/helpers/fmtDate";
import type { IReservation } from "@/types";
import { useMoney } from "../ui";
import { TrackSteps } from "../checkout/shared";
import { Status } from "./bits";
import BookingActions from "./BookingActions";

/** /profile/reservation/[id]: one booking, in the receipt layout of the order pages. */
export default function BookingDetail({ booking }: { booking: IReservation }) {
  const t = useTranslations("profile");
  const tm = useTranslations("tm.account");
  const locale = useLocale();
  const money = useMoney();
  const row = (key: string, val: React.ReactNode, c = "") => (
    <div className={`tm-row ${c}`}>
      <span>{key}</span>
      <b>{val}</b>
    </div>
  );
  return (
    <div className="tm-flow">
      <Link className="b" href="/profile/reservation">
        {tm("back")}
      </Link>
      <div className="ac-title">
        <h1>{t("reservationDetails")}</h1>
        <p>{t("reservationDetailsDescription")}</p>
      </div>
      <div className="tm-grid">
        <section className="tm-box tm-stack">
          <div className="tm-row">
            <h3 className="tm-title">{booking.service.name}</h3>
            <Status s={booking.status} />
          </div>
          {row(t("bookingNumber"), <bdi dir="ltr">{booking.reference}</bdi>)}
          {row(t("date"), fmtDate(booking.scheduled_at, locale, { weekday: "long", day: "numeric", month: "long", year: "numeric" }))}
          {row(tm("time"), fmtTime(booking.scheduled_at, locale))}
          {row(t("duration"), `${booking.duration_minutes} ${t("minutes")}`)}
          {row(t("price"), <span className="tm-price">{money(booking.service.price)}</span>, "tm-sum")}
          {booking.customer_notes && (
            <div>
              <b>{t("notes")}</b>
              <p className="inf-msg">{booking.customer_notes}</p>
            </div>
          )}
        </section>
        <div className="tm-stack">
          <section className="tm-box tm-stack">
            <h3 className="tm-title">{tm("bookingStatus")}</h3>
            <TrackSteps status={booking.status} branch />
          </section>
          <section className="tm-box tm-stack">
            <h3 className="tm-title">{booking.branch.name}</h3>
            <p>
              {booking.branch.address}
              <br />
              <bdi dir="ltr">{booking.branch.phone}</bdi>
            </p>
          </section>
          <div className="tm-row">
            <BookingActions booking={booking} className="b" />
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
  );
}
