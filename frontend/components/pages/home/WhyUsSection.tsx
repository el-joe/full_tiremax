import {
  Box,
  Container,
  Heading,
  Highlight,
  HStack,
  Image,
  Text,
  VStack,
} from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import React from "react";
import type { PublicSettings } from "@/helpers/getPublicSettings";

const WhyUsSection = async ({ settings }: { settings?: PublicSettings | null }) => {
  const t = await getTranslations("home");
  return (
    <Container py="80px" color={"white"}>
      <Heading
        textAlign={"center"}
        fontSize={"36px"}
        fontWeight={"bold"}
        mb={"64px"}
      >
        <Highlight query={t("tireMax")} styles={{ color: "primary" }}>
          {t("whyChooseTireMax")}
        </Highlight>
      </Heading>
      <HStack gap={{ base: "12px", md: "16px", xl: "24px" }} flexWrap={"wrap"}>
        <WhyUsCart
          bg={settings?.why_us_image_1 || "/images/whyUsBg1.png"}
          heading={t("genuineWarranty")}
          text={t("genuineWarrantyDescription")}
        />
        <WhyUsCart
          bg={settings?.why_us_image_2 || "/images/whyUsBg2.jpg"}
          heading={t("routineMaintenance")}
          text={t("routineMaintenanceDescription")}
        />
        <WhyUsCart
          bg={settings?.why_us_image_3 || "/images/whyUsBg3.jpg"}
          heading={t("quickTurnaround")}
          text={t("fastServiceDescription")}
        />
      </HStack>
    </Container>
  );
};

export default WhyUsSection;

const WhyUsCart = ({
  bg,
  heading,
  text,
}: {
  bg: string;
  heading: string;
  text: string;
}) => (
  <VStack
    h={{ base: "180px", md: "240px", xl: "334px" }}
    minW={"260px"}
    flex="1"
    position={"relative"}
    rounded="48px"
    overflow={"hidden"}
    zIndex={1}
    justifyContent={"end"}
    alignItems={"start"}
    p="32px"
  >
    <Image
      src={bg}
      alt="bg"
      position={"absolute"}
      inset={"0"}
      h="full"
      w={"full"}
      zIndex={-1}
      opacity={"40%"}
    />
    <Box position={"absolute"} inset="0" bg="#353534" zIndex={-2} />
    <Heading fontSize={"24px"} fontWeight={"semibold"}>
      {heading}
    </Heading>
    <Text fontSize={"14px"}>{text}</Text>
  </VStack>
);
