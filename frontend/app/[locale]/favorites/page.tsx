import { pageMeta } from "@/helpers/seo";
import FavList from "@/components/pages/favorites/FavoritesList";
import Container from "@/components/ui/Container";
import { Heading, Text } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { MTitle, sheet } from "@/components/mobile/pages/ui";
import React from "react";

export const generateMetadata = () => pageMeta("favorites", "/favorites");

export default async function page() {
  const t = await getTranslations("favorites");
  const rtl = (await getLocale()) === "ar";
  return (
    <>
    <MTitle rtl={rtl} title={t("favorites")} sub={t("savedProductsDescription")} />
    <Container textAlign={"center"} {...sheet}>
      {/* page header */}
      <Heading fontSize={"36px"} fontWeight={"bold"} hideBelow="lg">
        {t("favorites")}
      </Heading>
      <Text fontSize={"14px"} color={"#6B7280"} mt={"16px"} mb={"48px"} hideBelow="lg">
        {t("savedProductsDescription")}
      </Text>
      <FavList />
    </Container>
    </>
  );
}
