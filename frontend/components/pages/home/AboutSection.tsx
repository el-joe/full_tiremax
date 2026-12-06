import Container from "@/components/ui/Container";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { Box, Heading, Image, Text } from "@chakra-ui/react";

const AboutSection = ({ settings }: { settings: PublicSettings | null }) => {
  if (!settings?.about_text) return null;
  return (
    <Container roundedTop="0" data-testid="about-section">
      <Box display="flex" flexDirection={{ base: "column", lg: "row" }} gap={{ base: "20px", lg: "48px" }} alignItems="center">
        <Box flex="1">
          <Heading as="h2" fontWeight="700" fontSize={{ base: "22px", md: "36px" }} mb="16px">{settings.about_title}</Heading>
          <Text fontSize={{ base: "14px", md: "18px" }} lineHeight="1.9" whiteSpace="pre-line">{settings.about_text}</Text>
        </Box>
        <Image
          src={settings.about_image || "/images/about.png"} alt={settings.about_title ?? ""}
          flex="1" w="full" maxW={{ base: "full", lg: "520px" }} rounded="24px" objectFit="cover" loading="lazy"
        />
      </Box>
    </Container>
  );
};

export default AboutSection;
