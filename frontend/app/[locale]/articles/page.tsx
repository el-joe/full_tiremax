import { Article, ArticleCard } from "@/components/pages/home/ArticlesSection";
import Container from "@/components/ui/Container";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, Text } from "@chakra-ui/react";
import { Metadata } from "next";
import { getTranslations } from "next-intl/server";

export const metadata: Metadata = { title: "articles" };

export default async function ArticlesPage() {
  const t = await getTranslations("newHome");
  let items: Article[] = [];
  try {
    items = (await axiosInstance<{ data: Article[] }>("articles", { params: { limit: 50 } })).data.data;
  } catch {}
  return (
    <Container>
      <Heading as="h1" fontWeight="700" fontSize={{ base: "24px", md: "40px" }} mb="32px">{t("articlesTitle")}</Heading>
      {items.length ? (
        <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2,1fr)", xl: "repeat(3,1fr)" }} gap="20px">
          {items.map((a) => <ArticleCard key={a.id} a={a} readMore={t("readMore")} />)}
        </Box>
      ) : (
        <Text>{t("noArticles")}</Text>
      )}
    </Container>
  );
}
