"use client";
import { useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { fmtDate, fmtTime } from "@/helpers/fmtDate";
import type { IApiMetaRes, IReservation } from "@/types";
import { Chips, Head, Pager, Status } from "./bits";
import BookingActions, { isActive } from "./BookingActions";

/** /profile/reservation: the customer's branch bookings. */
export default function Bookings({ data, meta }: { data: IReservation[]; meta?: IApiMetaRes }) {
  const t = useTranslations("profile");
  const tm = useTranslations("tm.account");
  const locale = useLocale();
  const [filter, setFilter] = useState("all");
  const shown = data.filter(
    (r) => filter === "all" || (filter === "upcoming" ? isActive(r.status) : filter === "cancelled" ? r.status === "cancelled" : !isActive(r.status) && r.status !== "cancelled"),
  );
  return (
    <>
      <Head title={t("bookings")} text={t("manageBookingsDescription")}>
        <Link className="b btn" href="/services/reservation">
          {t("bookNewService")}
        </Link>
      </Head>
      {!data.length ? (
        <div className="panel center sub">
          <h2>{t("noBookingYet")}</h2>
          <p>{tm("noBookingsHint")}</p>
        </div>
      ) : (
        <>
          <Chips
            items={[
              ["all", t("all")],
              ["upcoming", tm("upcoming")],
              ["past", tm("past")],
              ["cancelled", t("cancelled")],
            ]}
            value={filter}
            onChange={setFilter}
          />
          {!shown.length && <p className="center sub">{tm("nothingHere")}</p>}
          <ul className="ac-list">
            {shown.map((r) => (
              <li key={r.id} className={`panel ac-book${isActive(r.status) ? " on" : ""}`}>
                <div className="tm-row">
                  <b>{r.service.name}</b>
                  <Status s={r.status} />
                </div>
                <small>
                  {t("bookingNumber")}: <bdi dir="ltr">{r.reference}</bdi>
                </small>
                <p>
                  {fmtDate(r.scheduled_at, locale, { weekday: "long", day: "numeric", month: "long", year: "numeric" })} · {fmtTime(r.scheduled_at, locale)}
                  <br />
                  {r.branch.name} · {r.branch.address}
                </p>
                <div className="row">
                  <BookingActions booking={r} />
                  <Link className="b btn" href={`/profile/reservation/${r.id}`}>
                    {t("viewDetails")}
                  </Link>
                </div>
              </li>
            ))}
          </ul>
        </>
      )}
      <Pager meta={meta} />
    </>
  );
}
