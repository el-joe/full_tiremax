import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { Link } from "@/i18n/navigation";
import { IService } from "@/types";
import { Box, Button, Center, Heading, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { LuArrowLeft, LuArrowRight, LuCalendarCheck, LuCar, LuClock, LuHand, LuShieldCheck } from "react-icons/lu";
import { card, Inner, SectionTitle } from "./ui";

/** Services page below lg: image cards (2-up on tablet), the 4 booking steps and a yellow CTA. */
export default async function MobileServices({ services }: { services: IService[] }) {
  const t = await getTranslations("services");
  const tr = await getTranslations("reservation");
  const tm = await getTranslations("mobilePages");
  const rtl = (await getLocale()) === "ar";
  const Arrow = rtl ? LuArrowLeft : LuArrowRight;
  const steps = [
    [LuHand, t("chooseService"), t("chooseServiceDescription")],
    [LuCalendarCheck, t("scheduleAppointment"), t("scheduleAppointmentDescription")],
    [LuCar, t("visitServiceCenter"), t("visitServiceCenterDescription")],
    [LuShieldCheck, t("pickUpVehicle"), t("pickUpVehicleDescription")],
  ] as const;

  return (
    <Inner maxW={{ base: "720px", md: "960px" }} data-testid="m-services">
      <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2, 1fr)" }} gap="12px" mb="28px">
        {services.map((s) => (
          <VStack key={s.id} {...card} gap="0" align="stretch" overflow="hidden" data-testid="m-service-card">
            <Image src={s.image_url ?? "/images/serviceImage.jpg"} alt={s.name} h="150px" w="full" objectFit="cover" />
            <VStack align="stretch" gap="8px" p="14px" flex="1">
              <Heading as="h2" fontSize="16px" fontWeight="800" color="#18181B">{s.name}</Heading>
              <Text fontSize="13px" color="#71717A" lineClamp={2}>{s.description}</Text>
              <HStack gap="8px" mt="auto" pt="4px" flexWrap="wrap">
                <HStack gap="4px" bg="#F5F5F6" rounded="8px" px="8px" h="26px" fontSize="12px" fontWeight="700" color="#71717A">
                  <LuClock size={14} />
                  {s.duration_minutes} {tr("minute")}
                </HStack>
                <Box bg="#FFF6DB" rounded="8px" px="8px" h="26px" lineHeight="26px" fontSize="12px" fontWeight="800" color="#18181B">
                  {s.price < 1 ? tr("free") : <>{s.price.toLocaleString("en-US")} <CurrencySymbol /></>}
                </Box>
              </HStack>
              <Link href={`/services/reservation?service_id=${s.id}`}>
                <Button w="full" h="48px" rounded="14px" fontWeight="800" mt="6px" gap="8px" color="#0E0E0E">
                  {t("bookNow")}
                  <Arrow />
                </Button>
              </Link>
            </VStack>
          </VStack>
        ))}
      </Box>

      <SectionTitle>{t("serviceJourneyTitle")}</SectionTitle>
      <VStack {...card} align="stretch" gap="0" p="16px" mb="28px">
        {steps.map(([Icon, title, desc], i) => (
          <HStack key={title} align="stretch" gap="12px">
            <VStack gap="0" flexShrink={0}>
              <Center w="40px" h="40px" rounded="full" bg={i === 0 ? "primary" : "#FFF6DB"} color="#0E0E0E" fontSize="18px">
                <Icon />
              </Center>
              {i < steps.length - 1 && <Box w="2px" flex="1" minH="16px" bg="#E7E7EA" />}
            </VStack>
            <Box pb={i < steps.length - 1 ? "16px" : 0} pt="2px">
              <Text fontWeight="800" fontSize="14px" color="#18181B">{title}</Text>
              <Text fontSize="13px" color="#71717A">{desc}</Text>
            </Box>
          </HStack>
        ))}
      </VStack>

      <Box bg="primary" rounded="20px" p="20px" color="#0E0E0E">
        <Heading as="h2" fontSize="20px" fontWeight="800" mb="6px">{tm("bookCtaTitle")}</Heading>
        <Text fontSize="14px" mb="16px">{tm("bookCtaText")}</Text>
        <Link href="/services/reservation">
          <Button w="full" h="52px" rounded="14px" bg="#0E0E0E" color="white" fontWeight="800" gap="8px" _hover={{ bg: "#1C1C1E" }}>
            <LuCalendarCheck />
            {tm("bookCta")}
          </Button>
        </Link>
      </Box>
    </Inner>
  );
}
