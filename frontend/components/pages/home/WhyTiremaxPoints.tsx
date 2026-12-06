import Container from "@/components/ui/Container";
import { Box, Heading, Text } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { FaAward, FaCogs, FaHandHoldingUsd, FaHeadset, FaShieldAlt, FaTools } from "react-icons/fa";

const POINTS = [
  ["quality", FaAward],
  ["prices", FaHandHoldingUsd],
  ["warranty", FaShieldAlt],
  ["equipment", FaCogs],
  ["install", FaTools],
  ["afterSales", FaHeadset],
] as const;

/** What sets Tire Max apart: the six points requested by the client. */
const WhyTiremaxPoints = async () => {
  const t = await getTranslations("newHome.why");
  return (
    <Container roundedTop="0" data-testid="why-points">
      <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }} mb={{ base: "16px", md: "32px" }}>{t("title")}</Heading>
      <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2,1fr)", xl: "repeat(3,1fr)" }} gap="16px">
        {POINTS.map(([k, Icon]) => (
          <Box key={k} display="flex" gap="14px" alignItems="start" bg="#F9F9F9" rounded="20px" p="18px">
            <Box bg="primary" color="black" rounded="12px" p="10px" flexShrink={0}><Icon size={22} /></Box>
            <Box>
              <Text fontWeight="bold" fontSize="17px">{t(`${k}.title`)}</Text>
              <Text fontSize="14px" color="gray.600">{t(`${k}.text`)}</Text>
            </Box>
          </Box>
        ))}
      </Box>
    </Container>
  );
};

export default WhyTiremaxPoints;
