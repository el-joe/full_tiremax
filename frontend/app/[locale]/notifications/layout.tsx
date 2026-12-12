import { pageMeta } from "@/helpers/seo";
import NeedHelpCard from "@/components/shared/NeedHelpCard";
import Container from "@/components/ui/Container";
import { Link } from "@/i18n/navigation";
import {
  Box,
  Heading,
  HStack,
  Image,
  Skeleton,
  Text,
  VStack,
} from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { MTitle, sheet } from "@/components/mobile/pages/ui";
import React, { Suspense } from "react";

export const generateMetadata = () => pageMeta("notifications", "/notifications");

type Props = { children: React.ReactNode };

export default async function layout({ children }: Props) {
  const t = await getTranslations("notifications");

  const rtl = (await getLocale()) === "ar";
  return (
    <>
    <MTitle rtl={rtl} title={t("notifications")} sub={t("notificationsHeadingDescription")} />
    <Container {...sheet}>
      <Heading hideBelow="lg" textAlign={"center"} font={"36px"} fontWeight={"extrabold"}>
        {t("notifications")}
      </Heading>
      <Text
        hideBelow="lg"
        fontSize={"18px"}
        color="gray"
        textAlign={"center"}
        mt="16px"
        mb="48px"
      >
        {t("notificationsHeadingDescription")}
      </Text>
      <VStack gap={{ base: "10px", lg: "12px" }} align={"stretch"} maxW={{ base: "720px", lg: "none" }} mx={{ base: "auto", lg: "0" }}>
        <Suspense
          fallback={Array.from({ length: 4 }).map((e, i) => (
            <Skeleton key={i} h="56px" rounded="12px" />
          ))}
        >
          {children}
        </Suspense>
      </VStack>
      <HStack mt={{ base: "24px", lg: "48px" }} gap={{ base: "12px", lg: "24px" }} flexWrap={"wrap"} maxW={{ base: "720px", lg: "none" }} mx={{ base: "auto", lg: "0" }}>
        <Link href={"/store"} className="flex-1">
          <VStack
            overflow={"hidden"}
            position={"relative"}
            h={{ base: "200px", lg: "256px" }}
            minH={"185px"}
            align={"start"}
            justify={"end"}
            minW={{ base: "0", lg: "300px" }}
            rounded={{ base: "16px", lg: "8px" }}
          >
            <Image
              src={"/images/notifications-banner.png"}
              alt="bg"
              objectFit={"cover"}
              position="absolute"
              inset={0}
              w={"full"}
              h="full"
            />
            <Box position={"relative"} p="24px">
              <Text
                bg="primary"
                color="white"
                p="4px 12px"
                rounded={"8px"}
                w="fit-content"
              >
                {t("bestTiresInIraq")}
              </Text>
              <Heading color={"white"} fontSize={{ base: "20px", lg: "30px" }} my={"16px 8px"}>
                {t("chooseYourPerfectTire")}
              </Heading>
              <Text color={"gray-4"} fontSize={"14px"}>
                {t("chooseYourPerfectTireDescription")}
              </Text>
            </Box>
          </VStack>
        </Link>
        <NeedHelpCard />
      </HStack>
    </Container>
    </>
  );
}

//   "bestTiresInIraq": "Best Tires in Iraq",
//   "": "Choose the Right Tire for Iraq's Summer",
//   "": "Carefu
