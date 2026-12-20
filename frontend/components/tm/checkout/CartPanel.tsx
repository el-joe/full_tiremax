"use client";
import { useEffect } from "react";
import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { useCartContext } from "@/providers/CartProvider";
import { useSearchParams } from "next/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { useTm } from "../TmProvider";

/** /cart keeps its URL; the cart itself is the drawer. */
export default function CartPanel() {
  const t = useTranslations("tm.checkout");
  const { open } = useTm();
  const { totalQuantity, refetchCart } = useCartContext();
  const params = useSearchParams();
  const restore = params.get("restore");
  const token = params.get("t");
  // WhatsApp cart-reminder link (/cart?restore=<id>&t=<token>): bring the same items back on this device
  useEffect(() => {
    if (restore && token)
      axiosInstance
        .post("cart/restore", { cart_id: Number(restore), token })
        .then(() => refetchCart())
        .catch(() => {});
  }, [restore, token, refetchCart]);
  useEffect(() => {
    // after the shell's route-change effect, which closes any open dialog
    const id = setTimeout(() => open("cart"));
    return () => clearTimeout(id);
  }, [open]);
  return (
    <section className="panel center sub tracking">
      <h1>{t("cartPage.title")}</h1>
      <p>{totalQuantity ? t("cartPage.count", { n: totalQuantity }) : t("empty")}</p>
      <div className="row center">
        <Link className="btn ghost" href="/store">
          {t("thanks.continue")}
        </Link>
        {totalQuantity > 0 && (
          <>
            <button className="btn ghost" onClick={() => open("cart")}>
              {t("cartPage.open")}
            </button>
            <Link className="btn" href="/checkout">
              {t("cartPage.checkout")}
            </Link>
          </>
        )}
      </div>
    </section>
  );
}
