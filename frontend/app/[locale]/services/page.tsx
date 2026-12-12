import { pageMeta } from "@/helpers/seo";
import FeaturesSection from "@/components/pages/services/FeaturesSection";
import ReservationBanner from "@/components/pages/services/ReservationBanner";
import ServicesList from "@/components/pages/services/ServicesList";
import ServiceSteps from "@/components/pages/services/ServiceSteps";
import WhyChoose from "@/components/pages/services/WhyChoose";
import Container from "@/components/ui/Container";
import { IService } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, Text, VStack } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import MobileServices from "@/components/mobile/pages/MobileServices";
import { MTitle, sheet } from "@/components/mobile/pages/ui";

export const generateMetadata = () => pageMeta("services", "/services");

export default async function page() {
  const t = await getTranslations("services");
  const { data: services } = await axiosInstance<{ data: IService[] }>(
    "services",
  );
  const rtl = (await getLocale()) === "ar";
  return (
    <>
    <MTitle rtl={rtl} title={t("completeVehicleServices")} sub={t("completeVehicleServicesDescription")} />
    <Container {...sheet}>
      <Box hideFrom="lg">
        <MobileServices services={services.data} />
      </Box>
      <Box hideBelow="lg">
      <VStack
        textAlign={"center"}
        mx={"auto"}
        maxW={"680px"}
        gap={"16px"}
        mb={{ base: "44px", lg: "88px" }}
      >
        <Heading fontSize={{ base: "24px", md: "34px" }} fontWeight={"bold"}>
          {t("completeVehicleServices")}
        </Heading>
        <Text fontSize={{ base: "14px", md: "18px" }}>
          {t("completeVehicleServicesDescription")}
        </Text>
      </VStack>
      <ServicesList services={services.data} />
      <ServiceSteps />
      <WhyChoose />
      <FeaturesSection />
      <ReservationBanner />
      </Box>
    </Container>
    </>
  );
}
