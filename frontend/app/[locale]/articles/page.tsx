import { pageMeta } from "@/helpers/seo";
import { Article, ArticleCard } from "@/components/pages/home/ArticlesSection";
import Container from "@/components/ui/Container";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, Text } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { MTitle, sheet } from "@/components/mobile/pages/ui";

export const generateMetadata = () => pageMeta("articles", "/articles");

export default async function ArticlesPage() {
  const t = await getTranslations("newHome");
  let items: Article[] = [];
  try {
    items = (await axiosInstance<{ data: Article[] }>("articles", { params: { limit: 50 } })).data.data;
  } catch {}
  const rtl = (await getLocale()) === "ar";
  return (
    <>
    <MTitle rtl={rtl} title={t("articlesTitle")} />
    <Container {...sheet}>
      <Heading as="h1" fontWeight="700" fontSize={{ base: "24px", md: "40px" }} mb="32px" hideBelow="lg">{t("articlesTitle")}</Heading>
      {items.length ? (
        <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2,1fr)", xl: "repeat(3,1fr)" }} gap={{ base: "12px", lg: "20px" }} maxW={{ base: "960px", lg: "none" }} mx={{ base: "auto", lg: "0" }}>
          {items.map((a) => <ArticleCard key={a.id} a={a} readMore={t("readMore")} />)}
        </Box>
      ) : (
        <Text>{t("noArticles")}</Text>
      )}
    </Container>
    </>
  );
}
