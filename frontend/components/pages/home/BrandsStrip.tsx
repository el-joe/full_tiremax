import Container from "@/components/ui/Container";
import { Link } from "@/i18n/navigation";
import { IBrand } from "@/types";
import { Box, Heading, HStack, Image, Text } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";

/** Brand logos; a click opens the store filtered by that brand. */
const BrandsStrip = async ({ brands }: { brands: IBrand[] }) => {
  const t = await getTranslations("newHome");
  if (!brands?.length) return null;
  return (
    <Container roundedTop="0" data-testid="brands-strip">
      <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }} mb={{ base: "16px", md: "32px" }}>
        {t("brandsTitle")}
      </Heading>
      <HStack gap={{ base: "10px", md: "20px" }} flexWrap="wrap">
        {brands.map((b) => (
          <Link key={b.id} href={`/store?filter_products_brand_id=${b.id}`} aria-label={b.name}>
            <Box
              w={{ base: "100px", md: "150px" }} h={{ base: "64px", md: "90px" }}
              bg="#F4F4F5" rounded="16px" display="flex" alignItems="center" justifyContent="center"
              p="8px" transition="transform .2s" _hover={{ transform: "translateY(-3px)", bg: "#EEEEEE" }}
            >
              {b.logo ? (
                <Image src={b.logo} alt={b.name} maxH="full" maxW="full" objectFit="contain" />
              ) : (
                <Text fontWeight="bold" textAlign="center" fontSize={{ base: "12px", md: "16px" }}>{b.name}</Text>
              )}
            </Box>
          </Link>
        ))}
      </HStack>
    </Container>
  );
};

export default BrandsStrip;
