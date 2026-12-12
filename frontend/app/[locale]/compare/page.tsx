import { pageMeta } from "@/helpers/seo";
import CompareTable from "@/components/pages/compare/CompareTable";
import Container from "@/components/ui/Container";
import { Heading } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { MTitle, sheet } from "@/components/mobile/pages/ui";

export const generateMetadata = () => pageMeta("compare", "/compare");

export default async function Page() {
  const t = await getTranslations("compare");
  const rtl = (await getLocale()) === "ar";
  return (
    <>
    <MTitle rtl={rtl} title={t("title")} />
    <Container {...sheet}>
      <Heading as="h1" font="48px" fontWeight="extrabold" mb="12px" hideBelow="lg">
        {t("title")}
      </Heading>
      <CompareTable />
    </Container>
    </>
  );
}
