import { pageMeta } from "@/helpers/seo";
import Container from "@/components/ui/Container";
import { Link } from "@/i18n/navigation";
import { getPublicSettings } from "@/helpers/getPublicSettings";
import { getBrands } from "@/helpers/getBrands";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, HStack, Image, SimpleGrid, Text } from "@chakra-ui/react";
import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { LuShieldCheck, LuTarget, LuWrench } from "react-icons/lu";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("aboutPage");
  return { ...(await pageMeta("about", "/about-us")), title: t("metaTitle") };
}

/** /about-us — content (title, text, image) comes from admin → Settings → home; layout from Penpot "About Us" boards. */
export default async function AboutUsPage() {
  const t = await getTranslations("aboutPage");
  const s = await getPublicSettings();
  const image = s?.about_image || "/images/about-hero.jpg";

  // audit H-06/C-04: only numbers the site can back up, read live from the API
  const count = (path: string, pick: (d: { data: unknown[]; meta?: { pagination?: { total?: number } } }) => number) =>
    axiosInstance(path).then((r) => pick(r.data)).catch(() => 0);
  const [brands, products, governorates] = await Promise.all([
    getBrands().then((b) => b.length),
    count("products?per_page=1", (d) => d.meta?.pagination?.total ?? 0),
    count("governorates", (d) => d.data?.length ?? 0),
  ]);
  const stats = [
    [String(brands), t("statBrands")],
    [String(products), t("statProducts")],
    [String(governorates), t("statGovernorates")],
  ].filter(([n]) => n !== "0");
  const values = [
    { icon: LuTarget, title: t("visionTitle"), text: t("visionText") },
    { icon: LuShieldCheck, title: t("qualityTitle"), text: t("qualityText") },
    { icon: LuWrench, title: t("expertsTitle"), text: t("expertsText") },
  ];

  return (
    <Box color="white" pb={{ base: "32px", md: "64px" }} data-testid="about-page">
      {/* hero */}
      <Box px={{ base: "16px", md: "32px", xl: "80px" }} pt={{ base: "16px", md: "24px" }}>
        <Box position="relative" h={{ base: "260px", md: "360px", xl: "420px" }} rounded={{ base: "20px", md: "32px" }} overflow="hidden">
          <Image src="/images/about-hero.jpg" alt="" position="absolute" inset="0" w="full" h="full" objectFit="cover" />
          <Box position="absolute" inset="0" bgImage={{ base: "linear-gradient(to top, rgba(14,14,14,0.95), rgba(14,14,14,0.35))", md: "linear-gradient(to left, rgba(14,14,14,0.92), rgba(14,14,14,0.1))" }} _ltr={{ md: { bgImage: "linear-gradient(to right, rgba(14,14,14,0.92), rgba(14,14,14,0.1))" } }} />
          <Box position="relative" h="full" display="flex" flexDirection="column" justifyContent="center" maxW={{ base: "full", md: "60%" }} px={{ base: "20px", md: "48px" }} gap="12px">
            <HStack fontSize={{ base: "12px", md: "14px" }} color="#A1A1AA" gap="8px">
              <Link href="/">{t("home")}</Link>
              <span>/</span>
              <span aria-current="page">{t("title")}</span>
            </HStack>
            <Heading as="h1" color="primary" fontWeight="800" fontSize={{ base: "32px", md: "56px" }} lineHeight="1.2">
              {s?.about_title || t("title")}
            </Heading>
            <Text fontSize={{ base: "16px", md: "24px" }} fontWeight="bold" lineHeight="1.6">
              {t("tagline")}
            </Text>
          </Box>
        </Box>
      </Box>

      <Container bg="transparent" roundedTop="0" display="flex" flexDirection="column" gap={{ base: "24px", md: "40px" }}>
        {/* story */}
        <Box bg="white" color="black" rounded={{ base: "20px", md: "32px" }} p={{ base: "16px", md: "24px" }} display="grid" gridTemplateColumns={{ base: "1fr", lg: "1fr 1fr" }} gap={{ base: "16px", lg: "48px" }} alignItems="center">
          <Box px={{ lg: "8px" }}>
            <Heading as="h2" fontWeight="800" fontSize={{ base: "22px", md: "32px" }} mb="16px">
              {t("storyTitle")}
            </Heading>
            <Text fontSize={{ base: "14px", md: "17px" }} lineHeight="1.9" color="gray-3" whiteSpace="pre-line">
              {s?.about_text}
            </Text>
          </Box>
          <Image src={image} alt={s?.about_title ?? ""} w="full" h={{ base: "240px", md: "332px" }} objectFit="cover" rounded="20px" loading="lazy" />
        </Box>

        {/* stats */}
        <SimpleGrid columns={stats.length} gap={{ base: "8px", md: "16px" }}>
          {stats.map(([n, label]) => (
            <Box key={label} bg="#161616" rounded="20px" py="18px" textAlign="center">
              <Text color="primary" fontWeight="800" fontSize={{ base: "26px", md: "36px" }} dir="ltr">{n}</Text>
              <Text color="#D4D4D8" fontSize={{ base: "12px", md: "14px" }} px="4px">{label}</Text>
            </Box>
          ))}
        </SimpleGrid>

        {/* values */}
        <SimpleGrid columns={{ base: 1, md: 3 }} gap="20px">
          {values.map((v) => (
            <Box key={v.title} bg="white" color="black" rounded="24px" p="24px">
              <HStack gap="14px" mb="14px">
                <Box bg="primary" rounded="14px" w="48px" h="48px" display="flex" alignItems="center" justifyContent="center" fontSize="24px" flexShrink={0}>
                  <v.icon />
                </Box>
                <Heading as="h3" fontSize="20px" fontWeight="800">{v.title}</Heading>
              </HStack>
              <Text fontSize="14px" color="#52525B">{v.text}</Text>
            </Box>
          ))}
        </SimpleGrid>

        {/* CTA */}
        <Box bg="primary" color="black" rounded={{ base: "20px", md: "28px" }} p={{ base: "20px", md: "40px" }} display="flex" flexDirection={{ base: "column", md: "row" }} justifyContent="space-between" alignItems={{ base: "start", md: "center" }} gap="16px">
          <Heading as="h2" fontWeight="800" fontSize={{ base: "22px", md: "30px" }}>{t("ctaTitle")}</Heading>
          <HStack gap="12px">
            <Link href="/store"><Text as="span" display="inline-block" rounded="full" bg="black" color="white" px="24px" py="12px" fontWeight="bold">{t("shop")}</Text></Link>
            <Link href="/services/reservation"><Text as="span" display="inline-block" rounded="full" bg="white" color="black" px="24px" py="12px" fontWeight="bold">{t("book")}</Text></Link>
          </HStack>
        </Box>
      </Container>
    </Box>
  );
}
