import type { Metadata } from "next";
import Container from "@/components/ui/Container";
import OrderReview, { IOrderReview } from "@/components/pages/orderReview/OrderReview";
import { MTitle, sheet } from "@/components/mobile/pages/ui";
import axiosInstance from "@/utils/axiosInstance";
import { Heading, Text } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";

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
  const rtl = (await getLocale()) === "ar";
  const order = await axiosInstance<{ data: IOrderReview }>(`order-reviews/${encodeURIComponent(reference)}`, { params: { t: token } })
    .then((r) => r.data.data)
    .catch(() => null);
  return (
    <>
      <MTitle rtl={rtl} title={t("title")} />
      <Container {...sheet}>
        <Heading as="h1" fontSize="40px" fontWeight="extrabold" mb="12px" hideBelow="lg">{t("title")}</Heading>
        {!order ? <Text>{t("invalid")}</Text> : !order.can_review ? <Text>{t("notYet")}</Text> : <OrderReview order={order} token={token} />}
      </Container>
    </>
  );
}
