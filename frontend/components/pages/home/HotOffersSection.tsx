import CurrencySymbol from "@/components/ui/CurrencySymbol";
import Container from "@/components/ui/Container";
import { Link } from "@/i18n/navigation";
import { IProduct } from "@/types";
import { Badge, Box, Heading, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import Countdown from "./Countdown";

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");

/** Offers with price before/after, saving % and time left (flash sales). */
const HotOffersSection = async ({ data }: { data?: IProduct[] }) => {
  const t = await getTranslations("newHome");
  const items = (data ?? []).filter((p) => p.has_discount || p.is_flash_sale);
  if (!items.length) return null;
  return (
    <Container roundedTop="0" data-testid="hot-offers">
      <HStack justify="space-between" mb={{ base: "16px", md: "32px" }}>
        <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }}>{t("hotOffers")}</Heading>
        <Link href="/store?filter_products_badge=special_offer">{t("showAll")}</Link>
      </HStack>
      <HStack flexWrap="wrap" gap={{ base: "12px", xl: "24px" }} alignItems="stretch">
        {items.map((p) => {
          const before = p.sale_price ? p.price : p.price;
          const after = p.effective_price;
          const pct = before > 0 ? Math.round(((before - after) / before) * 100) : 0;
          return (
            <Link key={p.id} href={`/store/${p.id}`} className="w-[calc((100%-12px)/2)] md:w-[230px] xl:w-[273px]">
              <VStack align="stretch" bg="#F9F9F9" rounded="24px" p="14px" h="full" gap="8px" position="relative">
                {pct > 0 && (
                  <Badge position="absolute" top="10px" insetInlineStart="10px" bg="secondary" color="white" rounded="10px" zIndex={1}>-{pct}%</Badge>
                )}
                <Box bg="#EEEEEE" rounded="16px" h={{ base: "110px", md: "160px" }} overflow="hidden">
                  <Image src={p.images[0]?.url || "/images/product-image.jpg"} alt={p.name} w="full" h="full" objectFit="cover" loading="lazy" />
                </Box>
                <Text fontWeight="bold" lineClamp={1}>{p.name}</Text>
                <HStack flexWrap="wrap" gap="8px">
                  <Text fontWeight="800" color="secondary" fontSize={{ base: "14px", md: "18px" }}>{fmt(after)} <CurrencySymbol /></Text>
                  <Text as="s" color="gray.500" fontSize="12px">{fmt(before)}</Text>
                </HStack>
                {pct > 0 && <Text fontSize="12px" color="green.600" fontWeight="bold">{t("save")} {fmt(before - after)} <CurrencySymbol /> (<bdi dir="ltr">{pct}%</bdi>)</Text>}
                {p.flash_sale && <Countdown endsAt={p.flash_sale.ends_at} />}
              </VStack>
            </Link>
          );
        })}
      </HStack>
    </Container>
  );
};

export default HotOffersSection;
