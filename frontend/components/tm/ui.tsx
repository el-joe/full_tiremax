"use client";
import { useEffect, useRef } from "react";
import { useLocale, useTranslations } from "next-intl";
import type { IProduct } from "@/types";
import type { ICartProduct } from "@/types/customerCart.type";

// Icon set of the approved prototype (24px stroke icons).
const PATHS = {
  cart: "M2 3h3l3 13h11l3-9H6M10 20a1 1 0 1 1-2 0 1 1 0 1 1 2 0M20 20a1 1 0 1 1-2 0 1 1 0 1 1 2 0",
  search: "M17 17l5 5M19 10.5a8.5 8.5 0 1 1-17 0 8.5 8.5 0 1 1 17 0",
  compare: "M4 7h16l-4-4M20 17H4l4 4",
  car: "M3 17v-6l3-6h12l3 6v6H3M3 11h18M7 14h1m8 0h1M5 17v2m14-2v2",
  wheel: "M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0M5 5l3 3m8 8 3 3M5 19l3-3m8-8 3-3",
  truck: "M3 17V5h11v12H9m-6 0h2m9-9h4l4 5v4h-2m-6 0h2M9 17a2 2 0 1 1-4 0 2 2 0 1 1 4 0m11 0a2 2 0 1 1-4 0 2 2 0 1 1 4 0",
  shield: "M12 2l9 4v5c0 6-6 10-9 11-3-1-9-5-9-11V6zM8 12l3 3 5-6",
  pin: "M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 1 1 16 0M15 10a3 3 0 1 1-6 0 3 3 0 1 1 6 0",
  menu: "M3 6h18M3 12h18M3 18h18",
  back: "M21 12H3m7 7-7-7 7-7",
  bell: "M4 17h16l-2-4V9a6 6 0 1 0-12 0v4zM10 20q2 3 4 0",
} as const;

export const Ico = ({ k, className = "ico" }: { k: keyof typeof PATHS; className?: string }) => (
  <svg className={className} aria-hidden="true" viewBox="0 0 24 24">
    <path d={PATHS[k]} fill="none" stroke="currentColor" strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" />
  </svg>
);

export const WaIcon = () => (
  <svg width="24" height="24" viewBox="0 0 32 32" aria-hidden="true">
    <path d="M5.4 22.3a12.8 12.8 0 1 1 4.5 4.5L3 29l2.4-6.7Z" stroke="currentColor" strokeWidth="2.35" fill="none" />
    <path
      fill="currentColor"
      d="M11.4 8.8c-.6 0-1.2.1-1.6.6-1.1 1.2-1.7 2.4-1.3 4.3.9 4.2 6.8 9.8 11.5 9.9 1.9 0 3.6-1.5 3.7-3.3 0-.6-.1-.8-.6-1.1l-3.4-1.6c-.4-.2-.7-.1-1 .3l-1.4 1.6c-.3.3-.6.3-1.1 0a11.2 11.2 0 0 1-4-3.7c-.3-.5-.2-.7.1-1l1.1-1.4c.2-.3.2-.6.1-1L12 9.2c-.1-.3-.4-.4-.6-.4Z"
    />
  </svg>
);

/** "62,500 د.ع" (Arabic) / "62,500 IQD" (English) — Western digits in both, as in the prototype. */
export const useMoney = () => {
  const cur = useLocale() === "ar" ? "د.ع" : "IQD";
  return (n: number) => `${Number(n).toLocaleString("en-US")} ${cur}`;
};

type AnyProduct = IProduct | ICartProduct;
/** Tyre size "205/55 R16" or battery size code; always rendered LTR. */
export const sizeOf = (p: AnyProduct) =>
  ("tire_spec" in p && p.tire_spec?.size_string) || ("battery_spec" in p && p.battery_spec?.size_code) || "";
/** Load index + speed rating, e.g. "91V". */
export const ratingOf = (p: AnyProduct) =>
  "tire_spec" in p && p.tire_spec ? `${p.tire_spec.load_index ?? ""}${p.tire_spec.speed_rating ?? ""}` : "";
export const imageOf = (p: AnyProduct) =>
  (typeof p.primary_image === "string" && p.primary_image) ||
  (Array.isArray(p.images) && p.images.length
    ? typeof p.images[0] === "string"
      ? (p.images[0] as string)
      : (p.images[0] as { url: string }).url
    : "/images/tire-placeholder.avif");
/** Out-of-stock or price-less products can be viewed but never bought (spec p.2). */
export const canBuy = (p: AnyProduct) => p.in_stock && p.stock > 0 && p.effective_price > 0;
export const warrantyOf = (p: AnyProduct) => (p.agency_warranty_months || 0) + (p.manufacturer_warranty_months || 0);

/** Native <dialog> styled by tm.css; `side` is the cart drawer. */
export function Modal({
  open,
  onClose,
  side,
  id,
  children,
}: {
  open: boolean;
  onClose: () => void;
  side?: boolean;
  id?: string;
  children: React.ReactNode;
}) {
  const t = useTranslations("tm.shell");
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) {
      d.showModal();
      d.scrollTop = 0;
    }
    if (!open && d.open) d.close();
  }, [open]);
  return (
    <dialog
      ref={ref}
      id={id}
      className={side ? "tm side" : "tm"}
      onClose={onClose}
      onClick={(e) => e.target === ref.current && onClose()}
    >
      {open && (
        <>
          <button className="btn ghost" aria-label={t("close")} onClick={onClose}>
            ×
          </button>
          {children}
        </>
      )}
    </dialog>
  );
}
