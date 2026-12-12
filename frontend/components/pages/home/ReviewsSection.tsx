import Container from "@/components/ui/Container";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, HStack, Link as CLink, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { cache } from "react";

export type SiteReview = { id: number; rating: number; comment: string; name: string | null };
type R = SiteReview;
type Reviews = { average: number; count: number; items: R[] };

export const getSiteReviews = cache(async (): Promise<Reviews | null> => {
  try {
    return (await axiosInstance<{ data: Reviews }>("site-reviews")).data.data;
  } catch {
    return null;
  }
});

const ReviewsSection = async ({ settings }: { settings: PublicSettings | null }) => {
  const t = await getTranslations("newHome");
  const d = await getSiteReviews();
  if (!d?.items.length && !settings?.google_reviews_url) return null;
  return (
    <Container roundedTop="0" data-testid="reviews-section">
      <HStack justify="space-between" mb={{ base: "16px", md: "32px" }} flexWrap="wrap" gap="8px">
        <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }}>{t("reviewsTitle")}</Heading>
        {!!d?.count && <Text fontWeight="bold"><bdi dir="ltr">★ {d.average}</bdi> · {t("reviewsCount", { count: d.count })}</Text>}
      </HStack>
      <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2,1fr)", xl: "repeat(3,1fr)" }} gap="20px">
        {d?.items.slice(0, 6).map((r) => (
          <VStack key={r.id} align="start" bg="#F9F9F9" rounded="24px" p="20px" gap="8px">
            <Text color="primary" fontSize="18px" aria-label={`${r.rating}/5`}>{"★".repeat(r.rating)}{"☆".repeat(5 - r.rating)}</Text>
            <Text fontSize="14px" lineClamp={4}>{r.comment}</Text>
            {r.name && <Text fontSize="13px" color="gray.600" fontWeight="bold">{r.name}</Text>}
          </VStack>
        ))}
      </Box>
      {settings?.google_reviews_url && (
        <CLink href={settings.google_reviews_url} target="_blank" rel="noopener noreferrer" display="inline-block" mt="20px" fontWeight="bold" color="primary">
          {t("googleReviews")} ↗
        </CLink>
      )}
    </Container>
  );
};

export default ReviewsSection;
