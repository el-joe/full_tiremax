import Container from "@/components/ui/Container";
import { Link } from "@/i18n/navigation";
import { IService } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Button, Heading, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { cache } from "react";

// shared with the mobile home so the API is hit once per request
export const getServices = cache(async (): Promise<IService[]> => {
  try {
    return (await axiosInstance<{ data: IService[] }>("services")).data.data;
  } catch {
    return [];
  }
});

const ServicesShowcase = async () => {
  const t = await getTranslations("newHome");
  const services = await getServices();
  if (!services.length) return null;
  return (
    <Container roundedTop="0" data-testid="services-showcase">
      <HStack justify="space-between" mb={{ base: "16px", md: "32px" }}>
        <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }}>{t("ourServices")}</Heading>
        <Link href="/services">{t("showAll")}</Link>
      </HStack>
      <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2,1fr)", xl: "repeat(3,1fr)" }} gap="20px">
        {services.slice(0, 6).map((s) => (
          <VStack key={s.id} align="stretch" bg="#F9F9F9" rounded="24px" p="14px" gap="10px">
            <Image src={s.image_url || "/images/maintenanceServicesBg.jpg"} alt={s.name} h="180px" w="full" objectFit="cover" rounded="16px" loading="lazy" />
            <Text fontWeight="bold" fontSize="18px">{s.name}</Text>
            <Text fontSize="14px" color="gray.600" lineClamp={2}>{s.description}</Text>
            <Link href="/services/reservation"><Button w="full">{t("bookNow")}</Button></Link>
          </VStack>
        ))}
      </Box>
    </Container>
  );
};

export default ServicesShowcase;
