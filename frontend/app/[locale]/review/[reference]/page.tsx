import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import OrderReview, { IOrderReview } from "@/components/tm/account/OrderReview";
import axiosInstance from "@/utils/axiosInstance";

type Props = { params: Promise<{ reference: string }>; searchParams: Promise<{ t?: string }> };

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("orderReview");
  // the link carries a private token
  return { title: t("title"), robots: { index: false, follow: false }, referrer: "no-referrer" };
}

/** Opened from the WhatsApp review message; the signed token replaces the login. */
export default async function page({ params, searchParams }: Props) {
  const { reference } = await params;
  const { t: token = "" } = await searchParams;
  const t = await getTranslations("orderReview");
  const order = await axiosInstance<{ data: IOrderReview }>(`order-reviews/${encodeURIComponent(reference)}`, { params: { t: token } })
    .then((r) => r.data.data)
    .catch(() => null);
  return (
    <div className="tm tm-page ac ac-narrow">
      <h1 className="sub">{t("title")}</h1>
      {!order ? <p className="panel">{t("invalid")}</p> : !order.can_review ? <p className="panel">{t("notYet")}</p> : <OrderReview order={order} token={token} />}
    </div>
  );
}
