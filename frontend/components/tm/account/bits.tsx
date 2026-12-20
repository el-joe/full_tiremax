"use client";
import { useState } from "react";
import { AxiosError } from "axios";
import { useSearchParams } from "next/navigation";
import { useTranslations } from "next-intl";
import { Link, usePathname } from "@/i18n/navigation";
import type { IApiMetaRes } from "@/types";
import { Modal } from "../ui";

const BAD = ["cancelled", "refunded", "failed", "no_show"];

/** Order / booking status pill (API value translated when known). */
export function Status({ s }: { s: string }) {
  const t = useTranslations("mobilePages.status");
  return <span className={`tag${BAD.includes(s) ? " ac-bad" : ""}`}>{t.has(s) ? t(s) : s}</span>;
}

/** API message of a failed request, or the generic one. */
export const useApiError = () => {
  const tc = useTranslations();
  return (e: unknown) => {
    const d = (e as AxiosError<{ message?: string; errors?: Record<string, string[]> }>).response?.data;
    // a validation failure names the field; the top-level message only says "invalid data"
    return Object.values(d?.errors ?? {})[0]?.[0] ?? d?.message ?? tc("somethingWentWrong");
  };
};

/** Trigger button + "are you sure" dialog; stays open with the API message when the action fails. */
export function Confirm({
  label,
  className = "btn ghost",
  title,
  text,
  yes,
  no,
  safe,
  onYes,
}: {
  label: React.ReactNode;
  className?: string;
  title: string;
  text: string;
  yes: string;
  no: string;
  /** not destructive: the confirming button is the primary one */
  safe?: boolean;
  onYes: () => Promise<unknown>;
}) {
  const apiError = useApiError();
  const [open, setOpen] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const run = async () => {
    setBusy(true);
    setError("");
    try {
      await onYes();
      setOpen(false);
    } catch (e) {
      // 401: the axios interceptor already signs the customer out
      if ((e as AxiosError).status === 401) setOpen(false);
      else setError(apiError(e));
    } finally {
      setBusy(false);
    }
  };
  return (
    <>
      <button type="button" className={className} onClick={() => setOpen(true)}>
        {label}
      </button>
      <Modal open={open} onClose={() => setOpen(false)}>
        <h2 className="sub">{title}</h2>
        <p>{text}</p>
        {error && (
          <p className="inf-err" role="alert">
            {error}
          </p>
        )}
        <div className="row">
          <button type="button" className={safe ? "btn ghost" : "btn"} onClick={() => setOpen(false)}>
            {no}
          </button>
          <button type="button" className={safe ? "btn" : "btn ghost ac-danger"} disabled={busy} onClick={run}>
            {yes}
          </button>
        </div>
      </Modal>
    </>
  );
}

/** Previous / next links on the `paginate_page` query the API layer reads. */
export function Pager({ meta }: { meta?: IApiMetaRes }) {
  const t = useTranslations("tm.account");
  const pathname = usePathname();
  const params = useSearchParams();
  const page = meta?.pagination?.current_page ?? 1;
  const last = meta?.pagination?.last_page ?? 1;
  if (last <= 1) return null;
  const href = (n: number) => {
    const q = new URLSearchParams(params.toString());
    q.set("paginate_page", String(n));
    return `${pathname}?${q}`;
  };
  return (
    <nav className="row center pager" aria-label={t("page", { n: page, total: last })}>
      {page > 1 && (
        <Link className="b btn ghost" href={href(page - 1)}>
          {t("prev")}
        </Link>
      )}
      <span>{t("page", { n: page, total: last })}</span>
      {page < last && (
        <Link className="b btn ghost" href={href(page + 1)}>
          {t("next")}
        </Link>
      )}
    </nav>
  );
}

/** Filter chips (same look as the services page tabs). */
export function Chips({ items, value, onChange }: { items: [value: string, label: string][]; value: string; onChange: (v: string) => void }) {
  return (
    <div className="row sv-tabs ac-chips">
      {items.map(([v, label]) => (
        <button key={v} type="button" className={`btn ${v === value ? "dark" : "ghost"}`} aria-pressed={v === value} onClick={() => onChange(v)}>
          {label}
        </button>
      ))}
    </div>
  );
}

/** Page heading of an account section, with an optional action on the other side. */
export function Head({ title, text, children }: { title: string; text?: React.ReactNode; children?: React.ReactNode }) {
  return (
    <div className="tm-row ac-head">
      <div>
        <h1>{title}</h1>
        {text && <p>{text}</p>}
      </div>
      {children}
    </div>
  );
}

/** 1–5 star picker. */
export function StarInput({ value, onChange, label }: { value: number; onChange: (n: number) => void; label: string }) {
  const t = useTranslations("tm.account");
  return (
    <div className="stars ac-stars" role="radiogroup" aria-label={label}>
      {[1, 2, 3, 4, 5].map((n) => (
        <button key={n} type="button" role="radio" aria-checked={n === value} aria-label={t("stars", { n })} onClick={() => onChange(n)}>
          {n <= value ? "★" : "☆"}
        </button>
      ))}
    </div>
  );
}
