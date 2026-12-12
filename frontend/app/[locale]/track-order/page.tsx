import { pageMeta } from "@/helpers/seo";
export const generateMetadata = () => pageMeta("trackOrder", "/track-order");
import Container from "@/components/ui/Container";
import TrackForm from "@/components/pages/trackOrder/TrackForm";
import { Heading } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { MTitle, sheet } from "@/components/mobile/pages/ui";
import { Suspense } from "react";

export default async function page() {
  const t = await getTranslations("trackOrder");
  const rtl = (await getLocale()) === "ar";
  return (
    <>
    <MTitle rtl={rtl} title={t("title")} sub={t("description")} />
    <Container {...sheet}>
      <Heading as="h1" fontSize={"40px"} fontWeight={"extrabold"} mb={"24px"} hideBelow="lg">
        {t("title")}
      </Heading>
      <Suspense>
        <TrackForm />
      </Suspense>
    </Container>
    </>
  );
}
