import CompareTable from "@/components/pages/compare/CompareTable";
import Container from "@/components/ui/Container";
import { Heading } from "@chakra-ui/react";
import { Metadata } from "next";
import { getTranslations } from "next-intl/server";

export const metadata: Metadata = { title: "compare" };

export default async function Page() {
  const t = await getTranslations("compare");
  return (
    <Container>
      <Heading as="h1" font="48px" fontWeight="extrabold" mb="12px">
        {t("title")}
      </Heading>
      <CompareTable />
    </Container>
  );
}
