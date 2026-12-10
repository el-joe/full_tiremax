import { Link as ChakraLink } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { FaWhatsapp } from "react-icons/fa";
import type { PublicSettings } from "@/helpers/getPublicSettings";

const WhatsappFloatingButton = async ({
  settings,
}: {
  settings: PublicSettings | null;
}) => {
  if (!settings?.whatsapp_button_enabled || !settings.whatsapp_url) return null;
  const t = await getTranslations("whatsapp");
  return (
    <ChakraLink
      href={settings.whatsapp_url}
      target="_blank"
      rel="noopener noreferrer"
      aria-label={t("ariaLabel")}
      data-testid="whatsapp-fab"
      title={t("ariaLabel")}
      position="fixed"
      insetInlineEnd={{ base: 4, lg: 6 }}
      bottom={{ base: "calc(92px + env(safe-area-inset-bottom))", lg: 6 }}
      zIndex={20}
      w={{ base: "52px", lg: "56px" }}
      h={{ base: "52px", lg: "56px" }}
      rounded="full"
      bg="#25D366"
      color="white"
      display="flex"
      alignItems="center"
      justifyContent="center"
      shadow="lg"
      transition="transform 0.2s"
      _hover={{ transform: "scale(1.1)", bg: "#25D366" }}
    >
      <FaWhatsapp size={30} />
    </ChakraLink>
  );
};

export default WhatsappFloatingButton;
