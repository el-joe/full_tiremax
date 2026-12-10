import Container from "@/components/ui/Container";
import { Link } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { cache } from "react";

export type Article = { id: number; slug: string; title: string; excerpt: string | null; cover: string | null; video_url: string | null; body?: string | null; published_at: string };

export const ArticleCard = ({ a, readMore }: { a: Article; readMore: string }) => (
  <Link href={`/articles/${a.slug}`}>
    <VStack align="stretch" bg="#F9F9F9" rounded="24px" p="14px" h="full" gap="8px">
      <Image src={a.cover || "/images/maintenanceServicesBg.jpg"} alt={a.title} h="170px" w="full" objectFit="cover" rounded="16px" loading="lazy" />
      <Text fontWeight="bold" fontSize="17px" lineClamp={2}>{a.title}</Text>
      {a.excerpt && <Text fontSize="13px" color="gray.600" lineClamp={2}>{a.excerpt}</Text>}
      <Text color="primary" fontWeight="bold" fontSize="14px">{a.video_url ? "▶ " : ""}{readMore}</Text>
    </VStack>
  </Link>
);

export const getHomeArticles = cache(async (): Promise<Article[]> => {
  try {
    return (await axiosInstance<{ data: Article[] }>("articles", { params: { limit: 3 } })).data.data;
  } catch {
    return [];
  }
});

const ArticlesSection = async () => {
  const t = await getTranslations("newHome");
  const items = await getHomeArticles();
  if (!items.length) return null;
  return (
    <Container roundedTop="0" data-testid="articles-section">
      <HStack justify="space-between" mb={{ base: "16px", md: "32px" }}>
        <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }}>{t("articlesTitle")}</Heading>
        <Link href="/articles">{t("showAll")}</Link>
      </HStack>
      <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2,1fr)", xl: "repeat(3,1fr)" }} gap="20px">
        {items.map((a) => <ArticleCard key={a.id} a={a} readMore={t("readMore")} />)}
      </Box>
    </Container>
  );
};

export default ArticlesSection;
