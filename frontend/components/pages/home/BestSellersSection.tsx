import ProductCard from "@/components/shared/ProductCard";
import Container from "@/components/ui/Container";
import { IProduct } from "@/types";
import { Heading, HStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";

const BestSellersSection = async ({ data }: { data?: IProduct[] }) => {
  const t = await getTranslations("newHome");
  if (!data?.length) return null;
  return (
    <Container roundedTop="0" data-testid="best-sellers">
      <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }} mb={{ base: "16px", md: "32px" }}>{t("bestSellers")}</Heading>
      <HStack flexWrap="wrap" gap={{ base: "14px", xl: "22px", "2xl": "32px" }} alignItems="stretch">
        {data.map((p) => <ProductCard key={p.id} product={p} />)}
      </HStack>
    </Container>
  );
};

export default BestSellersSection;
