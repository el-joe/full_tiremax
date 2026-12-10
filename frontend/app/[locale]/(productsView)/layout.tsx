import Filters from "@/components/pages/productsView/Filters";
import ProductTabsHeader from "@/components/pages/productsView/ProductTabsHeader";
import Search from "@/components/pages/productsView/Search";
import MobileStoreToolbar from "@/components/mobile/store/MobileStoreToolbar";
import Container from "@/components/ui/Container";
import { Box, Heading, HStack, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { headers } from "next/headers";
import React from "react";

type Props = {
  children: React.ReactNode;
};

const layout = async ({ children }: Props) => {
  const pathname = (await headers()).get("x-pathname")?.split("/");
  const currentPageTitle = pathname?.[2] as string;
  const t = await getTranslations("store");

  return (
    <>
      {/* mobile/tablet (M02): title on the dark page, content in a light sheet */}
      <Box hideFrom="lg" px="16px" pt="8px" pb="20px" maxW="960px" mx="auto">
        <Heading as="h1" color="white" fontSize="24px" fontWeight="800">
          {t(currentPageTitle)}
        </Heading>
        <Text color="#A1A1AA" fontSize="13px" mt="4px">
          {t("productCatalogDescription")}
        </Text>
      </Box>
    <Container
      overflow={"visible"}
      bg={{ base: "#F5F5F6", lg: "white" }}
      roundedTop={{ base: "28px", lg: "50px" }}
      py={{ base: "16px", lg: "42px", xl: "80px" }}
    >
      <Heading
        hideBelow="lg"
        textAlign={"center"}
        fontSize={{ base: "22px", md: "28px", lg: "32px", "2xl": "38px" }}
        fontWeight={"extrabold"}
      >
        {t(currentPageTitle)}
      </Heading>
      <Text
        hideBelow="lg"
        textAlign={"center"}
        mt={{ base: "12px", lg: "16px" }}
        mb={{ base: "26px", md: "40px", xl: "54px", "2xl": "70px" }}
        color={"gray"}
        fontSize={{ base: "12px", md: "14px", lg: "16px", "2xl": "18px" }}
      >
        {t("productCatalogDescription")}
      </Text>
      <HStack gap={"32px"} align="start">
        <Box display={{ base: "none", lg: "block" }}>
          <Filters />
        </Box>
        <VStack
          flex={1}
          minW={{ base: 0, lg: "auto" }}
          maxW={{ base: "960px", lg: "none" }}
          mx={{ base: "auto", lg: "0" }}
          align={"stretch"}
          gap={{ base: "14px", lg: "34px", xl: "48px" }}
        >
          <Box hideBelow="lg">
            <Search />
          </Box>
          <Box hideBelow="lg">
            <ProductTabsHeader />
          </Box>
          <MobileStoreToolbar hideFrom="lg" />
          {children}
        </VStack>
      </HStack>
    </Container>
    </>
  );
};

export default layout;
