import { getSiteReviews } from "@/components/pages/home/ReviewsSection";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { Box, Grid, Heading, Highlight, HStack, Image, Link as CLink, Text, VStack } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { LuAward, LuExternalLink, LuHandCoins, LuHeadphones, LuSettings, LuShieldCheck, LuStar, LuWrench } from "react-icons/lu";
import Carousel from "./Carousel";
import { Inner, Rail, SectionHead } from "./ui";

const POINTS = [
  ["quality", LuAward],
  ["prices", LuHandCoins],
  ["warranty", LuShieldCheck],
  ["equipment", LuSettings],
  ["install", LuWrench],
  ["afterSales", LuHeadphones],
] as const;

/** Dark "Why TireMax" block: feature cards, the six points and customer reviews. */
const MobileWhy = async ({ settings }: { settings: PublicSettings | null }) => {
  const rtl = (await getLocale()) === "ar";
  const th = await getTranslations("home");
  const tw = await getTranslations("newHome.why");
  const tn = await getTranslations("newHome");
  const reviews = await getSiteReviews();
  const features = [
    [settings?.why_us_image_1 || "/images/whyUsBg1.png", th("genuineWarranty"), th("genuineWarrantyDescription")],
    [settings?.why_us_image_2 || "/images/whyUsBg2.jpg", th("routineMaintenance"), th("genuineWarrantyDescription")],
    [settings?.why_us_image_3 || "/images/whyUsBg3.jpg", th("quickTurnaround"), th("fastServiceDescription")],
  ];
  const quotes = [
    ...(reviews?.items ?? []).slice(0, 6).map((r) => ({ key: `r${r.id}`, rating: r.rating, text: r.comment, name: r.name ?? "", city: "" })),
    ...[1, 2, 3].map((n) => ({ key: `t${n}`, rating: 5, text: th(`testimonial${n}`), name: th(`testimonialName${n}`), city: th(`testimonialCity${n}`) })),
  ];
  const card = { bg: "#1C1C1E", border: "1px solid #2A2A2D", rounded: "16px" } as const;

  return (
    <Box bg="#0E0E0E" color="white" py="32px" data-testid="m-why">
      <Inner>
        <Heading as="h2" fontSize="24px" fontWeight="800" mb="16px">
          <Highlight query={th("tireMax")} styles={{ color: "primary" }}>{th("whyChooseTireMax")}</Highlight>
        </Heading>
      </Inner>
      <Rail mb="12px">
        {features.map(([img, title, text]) => (
          <VStack key={title} {...card} position="relative" overflow="hidden" w={{ base: "260px", md: "300px" }} h="150px" justify="end" align="start" p="14px" gap="2px">
            <Image src={img} alt="" position="absolute" inset="0" w="full" h="full" objectFit="cover" opacity={0.35} loading="lazy" />
            <Text position="relative" fontSize="16px" fontWeight="800">{title}</Text>
            <Text position="relative" fontSize="12px" color="#D4D4D8" lineClamp={2}>{text}</Text>
          </VStack>
        ))}
      </Rail>
      <Inner mb="28px">
        <Grid templateColumns={{ base: "repeat(2, minmax(0,1fr))", md: "repeat(3, minmax(0,1fr))" }} gap="12px" data-testid="why-points">
          {POINTS.map(([k, Icon]) => (
            <Box key={k} {...card} p="14px">
              <Box w="40px" h="40px" rounded="12px" bg="primary" color="black" display="flex" alignItems="center" justifyContent="center" mb="10px">
                <Icon size={20} />
              </Box>
              <Text fontSize="15px" fontWeight="800" mb="2px">{tw(`${k}.title`)}</Text>
              <Text fontSize="12px" color="#A1A1AA" lineClamp={3}>{tw(`${k}.text`)}</Text>
            </Box>
          ))}
        </Grid>
      </Inner>

      <Inner>
        <SectionHead title={th("whatOurCustomersSay")} rtl={rtl} dark />
        {!!reviews?.count && (
          <Text fontSize="13px" fontWeight="700" color="#A1A1AA" mt="-6px" mb="12px">
            ★ {reviews.average} · {tn("reviewsCount", { count: reviews.count })}
          </Text>
        )}
      </Inner>
      <Box>
        <Carousel
          dark
          slides={quotes.map((q) => (
            <VStack key={q.key} {...card} align="stretch" p="16px" gap="12px" w="full">
              <HStack gap="4px" color="primary" aria-label={`${q.rating}/5`}>
                {[1, 2, 3, 4, 5].map((n) => (
                  <LuStar key={n} size={20} fill={n <= q.rating ? "currentColor" : "none"} />
                ))}
              </HStack>
              <Text fontSize="14px" lineHeight="1.7" lineClamp={4} flex="1">&quot;{q.text}&quot;</Text>
              {q.name && (
                <HStack gap="10px">
                  <Box w="40px" h="40px" rounded="full" bg="primary" color="black" fontWeight="800" display="flex" alignItems="center" justifyContent="center">
                    {q.name.charAt(0)}
                  </Box>
                  <Box>
                    <Text fontSize="14px" fontWeight="800">{q.name}</Text>
                    {q.city && <Text fontSize="12px" color="#A1A1AA">{q.city}</Text>}
                  </Box>
                </HStack>
              )}
            </VStack>
          ))}
        />
      </Box>
      {settings?.google_reviews_url && (
        <Inner mt="12px">
          <CLink href={settings.google_reviews_url} target="_blank" rel="noopener noreferrer" color="primary" fontWeight="800" fontSize="14px" minH="44px" gap="6px">
            {tn("googleReviews")} <LuExternalLink size={14} />
          </CLink>
        </Inner>
      )}
    </Box>
  );
};

export default MobileWhy;
