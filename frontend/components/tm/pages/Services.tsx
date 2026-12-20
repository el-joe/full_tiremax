"use client";
import { pic } from "@/helpers/pic";
import { useEffect, useState } from "react";
import { createPortal } from "react-dom";
import { useLocale, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import type { IService } from "@/types";
import { ReservationProvider, useReservationContext } from "@/providers/ReservationProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import { Modal, useMoney } from "@/components/tm/ui";
import { groupOf, SERVICE_GROUPS, serviceImg, type ServiceGroup } from "./lib";

// YYYY-MM-DD in the visitor's timezone
const day = (add: number) => {
  const d = new Date();
  d.setDate(d.getDate() + add);
  return d.toLocaleDateString("en-CA");
};

export function Fee({ s }: { s: IService }) {
  const t = useTranslations("tm.pages.services");
  const money = useMoney();
  return (
    <div className="row spread">
      <b className="price">{money(s.price)}</b>
      <span className="sv-time">{t("minutes", { n: s.duration_minutes })}</span>
    </div>
  );
}

function BookingForm({ service, onClose }: { service: IService; onClose: () => void }) {
  const t = useTranslations("tm.pages.book");
  const ts = useTranslations("tm.pages.services");
  const tr = useTranslations("reservation");
  const locale = useLocale();
  const money = useMoney();
  const { isLogged } = useAuthContext();
  const r = useReservationContext();
  const { branch, date, time } = r.reservationData;
  const [min] = useState(() => day(0));
  const hour = (x: string) =>
    new Date(`2000-01-01T${x}`).toLocaleTimeString(`${locale}-u-nu-latn`, { hour: "numeric", minute: "2-digit" });
  const pickBranch = (id: number) => {
    r.setBrach(id);
    r.setDate(date ?? day(1));
  };

  useEffect(() => {
    r.setService(service.id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [service.id]);
  useEffect(() => {
    if (!branch && r.branchesList.length) pickBranch((r.branchesList.find((b) => b.is_main) ?? r.branchesList[0]).id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [branch, r.branchesList]);
  const slots = r.availableTimeSlots.filter((s) => s.available);
  const first = slots[0]?.time;
  // like the prototype, the first free hour is already chosen
  useEffect(() => {
    if (first && !slots.some((s) => s.time === time)) r.setTime(first);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [first, time]);

  const place = branch && [branch.name, branch.address].filter(Boolean).join(" · ");
  const fee = `${money(service.price)} · ${ts("minutes", { n: service.duration_minutes })}`;

  if (r.bookingResult)
    return (
      <div className="center sub" role="status">
        <h2>{t("pendingTitle")}</h2>
        <p>
          <b>{service.name}</b>
        </p>
        <p>{place}</p>
        <p>
          <bdi dir="ltr">{date}</bdi> · {time && hour(time)}
        </p>
        <p>{fee}</p>
        <p>
          {t("reference")}: <b dir="ltr">{r.bookingResult.reference}</b>
        </p>
        <button className="btn" onClick={onClose}>
          {t("done")}
        </button>
      </div>
    );

  const err = (k?: string) =>
    k && (
      <small className="inf-err" role="alert">
        {tr(k)}
      </small>
    );
  return (
    <>
      <div className="center sub">
        <h2>{service.name}</h2>
        <p>{place}</p>
      </div>
      <form
        className="sv-book reserve"
        onSubmit={(e) => {
          e.preventDefault();
          r.createBooking();
        }}
      >
        <Fee s={service} />
        {r.branchesList.length > 1 && (
          <label>
            {t("branch")}
            <select value={branch?.id ?? ""} onChange={(e) => pickBranch(Number(e.target.value))}>
              {r.branchesList.map((b) => (
                <option key={b.id} value={b.id}>
                  {b.name}
                </option>
              ))}
            </select>
          </label>
        )}
        {!isLogged && (
          <>
            <label>
              {t("name")}
              <input
                required
                maxLength={75}
                autoComplete="name"
                placeholder={t("namePh")}
                value={r.contact.name}
                onChange={(e) => r.setContact({ name: e.target.value })}
              />
              {err(r.contactErrors.name)}
            </label>
            <label>
              {t("phone")}
              <input
                type="tel"
                required
                inputMode="numeric"
                maxLength={15}
                autoComplete="tel"
                placeholder="07XXXXXXXXX"
                value={r.contact.phone}
                onChange={(e) =>
                  r.setContact({ phone: e.target.value.replace(/[٠-٩]/g, (n) => String(n.charCodeAt(0) - 1632)) })
                }
              />
              {err(r.contactErrors.phone)}
            </label>
          </>
        )}
        <label>
          {t("day")}
          <input type="date" required min={min} value={date ?? ""} onChange={(e) => r.setDate(e.target.value)} />
        </label>
        <label>
          {t("hour")}
          <select required value={time ?? ""} onChange={(e) => r.setTime(e.target.value)}>
            <option value="" disabled>
              {r.isAvailableTimeSlotsLoading ? "…" : t("pickHour")}
            </option>
            {slots.map((s) => (
              <option key={s.time} value={s.time}>
                {hour(s.time)}
              </option>
            ))}
          </select>
          {err(r.contactErrors.date)}
        </label>
        {branch && date && !r.isAvailableTimeSlotsLoading && !slots.length && (
          <small className="center" role="status">
            {t("noSlots")}
          </small>
        )}
        <button
          className="btn"
          type="submit"
          disabled={r.isCreatingBooking || !r.reservationData.service || !branch}
        >
          {r.isCreatingBooking ? t("sending") : t("confirm")}
        </button>
      </form>
    </>
  );
}

/** Booking dialog (prototype `svBook`); mounted only while open so every opening starts clean. */
export function Booking({ service, onClose }: { service: IService; onClose: () => void }) {
  // in <body>: inside the page the dialog's buttons would inherit .sv-row / .sv-info button rules
  return createPortal(
    <ReservationProvider>
      <Modal open onClose={onClose}>
        <BookingForm service={service} onClose={onClose} />
      </Modal>
    </ReservationProvider>,
    document.body,
  );
}

export function BookButton({ service, label }: { service: IService; label: string }) {
  const [open, setOpen] = useState(false);
  return (
    <>
      <button className="btn" onClick={() => setOpen(true)}>
        {label}
      </button>
      {open && <Booking service={service} onClose={() => setOpen(false)} />}
    </>
  );
}

/** Category tabs + service cards; `bookId` (old ?service_id= links) opens the dialog right away. */
export function ServicesGrid({ services, bookId }: { services: IService[]; bookId?: number }) {
  const t = useTranslations("tm.pages.services");
  const [group, setGroup] = useState<ServiceGroup | "all">("all");
  const [book, setBook] = useState<IService | null>(() => services.find((s) => s.id === bookId) ?? null);
  const shown = services.filter((s) => group === "all" || groupOf(s) === group);
  if (!services.length) return <p className="panel center">{t("empty")}</p>;
  return (
    <>
      <div className="row sv-tabs">
        {(["all", ...SERVICE_GROUPS] as const).map((g) => (
          <button
            key={g}
            className={`btn ${g === group ? "dark" : "ghost"}`}
            aria-pressed={g === group}
            onClick={() => setGroup(g)}
          >
            {t(g)}
          </button>
        ))}
      </div>
      {!shown.length && <p className="panel center">{t("emptyGroup")}</p>}
      <section className="grid">
        {shown.map((s, i) => (
          <article key={s.id} className="panel sv-card">
            <Link className="b" href={`/services/${s.slug}`} aria-label={t("detailsOf", { name: s.name })}>
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img className="sv-pic" {...pic(serviceImg(s), "wide", i < 2)} alt="" width={384} height={216} />
              <span className="sv-name">{s.name}</span>
            </Link>
            <div className="sv-body">
              <p>{s.description}</p>
              <Fee s={s} />
              <div className="sv-row">
                <button className="btn" onClick={() => setBook(s)}>
                  {t("book")}
                </button>
                <Link className="b btn ghost" href={`/services/${s.slug}`}>
                  {t("details")}
                </Link>
              </div>
            </div>
          </article>
        ))}
      </section>
      {book && <Booking service={book} onClose={() => setBook(null)} />}
    </>
  );
}
