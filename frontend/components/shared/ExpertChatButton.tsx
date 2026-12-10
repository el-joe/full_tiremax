"use client";
import { Box, Link as CLink, Text, VStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useState } from "react";
import { FaHeadset, FaPhoneAlt, FaWhatsapp } from "react-icons/fa";
import type { PublicSettings } from "@/helpers/getPublicSettings";

/** Fixed "talk to a tire expert" button: call or WhatsApp. Sits opposite the existing WhatsApp bubble. */
const ExpertChatButton = ({ settings }: { settings: PublicSettings | null }) => {
  const t = useTranslations("newHome");
  const [open, setOpen] = useState(false);
  if (!settings?.expert_call_url && !settings?.expert_whatsapp_url) return null;
  return (
    <Box hideBelow="lg" position="fixed" insetInlineStart={{ base: 4, md: 6 }} bottom={{ base: "96px", md: 6 }} zIndex={20}>
      {open && (
        <VStack align="stretch" bg="white" color="black" rounded="16px" shadow="xl" p="10px" mb="10px" gap="6px" minW="190px" data-testid="expert-menu">
          <Text fontWeight="bold" fontSize="13px" px="6px">{t("expertTitle")}</Text>
          {settings.expert_call_url && (
            <CLink href={settings.expert_call_url} display="flex" gap="8px" alignItems="center" p="8px" rounded="10px" bg="#F4F4F5" fontWeight="bold">
              <FaPhoneAlt /> {t("call")}
            </CLink>
          )}
          {settings.expert_whatsapp_url && (
            <CLink href={settings.expert_whatsapp_url} target="_blank" rel="noopener noreferrer" display="flex" gap="8px" alignItems="center" p="8px" rounded="10px" bg="#25D366" color="white" fontWeight="bold">
              <FaWhatsapp /> {t("whatsapp")}
            </CLink>
          )}
        </VStack>
      )}
      <Box
        as="button" onClick={() => setOpen((v) => !v)} aria-expanded={open} aria-label={t("expertTitle")} title={t("expertTitle")}
        display="flex" alignItems="center" gap="8px" bg="primary" color="black" fontWeight="bold" rounded="full"
        px={{ base: "14px", md: "18px" }} h="56px" shadow="lg" cursor="pointer" data-testid="expert-fab"
      >
        <FaHeadset size={22} />
        <Text display={{ base: "none", md: "inline" }} fontSize="14px">{t("expertTitle")}</Text>
      </Box>
    </Box>
  );
};

export default ExpertChatButton;
