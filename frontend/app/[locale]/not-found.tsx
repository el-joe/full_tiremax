import { Link } from "@/i18n/navigation";
import { Box, Button, Heading, HStack, Image, Text } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { LuHouse, LuStore } from "react-icons/lu";

/** Branded 404 with a way back (audit M-05: bare English "This page could not be found"). */
export default async function NotFound() {
  const t = await getTranslations("notFoundPage");
  return (
    <Box bg="white" color="black" rounded="24px" mx="auto" my={{ base: "24px", md: "48px" }} maxW="620px" px="24px" py={{ base: "32px", md: "48px" }} textAlign="center">
      <Image src="/images/logo.svg" alt="TireMax" h="48px" mx="auto" mb="20px" />
      <Text fontSize={{ base: "64px", md: "88px" }} fontWeight="800" lineHeight="1" color="primary" dir="ltr">404</Text>
      <Heading as="h1" fontSize={{ base: "22px", md: "28px" }} fontWeight="bold" mt="12px" mb="8px">
        {t("title")}
      </Heading>
      <Text color="gray.600" mb="28px">{t("text")}</Text>
      <HStack justify="center" gap="12px" flexWrap="wrap">
        <Button asChild rounded="14px" minH="44px">
          <Link href="/"><LuHouse /> {t("home")}</Link>
        </Button>
        <Button asChild variant="outline" rounded="14px" minH="44px" color="black" borderColor="primary" bg="white" _hover={{ bg: "primary" }}>
          <Link href="/store"><LuStore /> {t("store")}</Link>
        </Button>
      </HStack>
    </Box>
  );
}
