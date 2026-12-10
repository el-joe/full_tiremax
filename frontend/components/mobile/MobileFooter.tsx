import { Box, HStack, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { FaWhatsapp } from "react-icons/fa";
import { FaFacebookF, FaInstagram, FaSnapchat, FaTiktok, FaYoutube } from "react-icons/fa6";
import { LuPhone } from "react-icons/lu";

const SOCIAL = { instagram: FaInstagram, facebook: FaFacebookF, tiktok: FaTiktok, snapchat: FaSnapchat, youtube: FaYoutube } as const;

/** Compact footer for mobile/tablet (Penpot M01 "Footer"); desktop keeps the original Footer. */
const MobileFooter = async ({ settings }: { settings: PublicSettings | null }) => {
  const t = await getTranslations("footer");
  const tm = await getTranslations("mobile");
  const social = Object.entries(settings?.social ?? {}).filter(([k, v]) => v && k in SOCIAL) as [keyof typeof SOCIAL, string][];
  const links = [
    { href: "/about-us", label: t("aboutUs") },
    { href: "/services/reservation", label: t("serviceBooking") },
    { href: "/track-order", label: t("trackOrder") },
    { href: "/contact", label: t("contactUs") },
    { href: "/privacy-policy", label: t("privacyPolicy") },
    { href: "/termsAndConditions", label: t("termsAndConditions") },
  ];

  return (
    <Box as="footer" hideFrom="lg" bg="black" color="white" px="16px" pt="28px" pb="24px" data-testid="mobile-footer">
      <VStack align="stretch" gap="18px" maxW="720px" mx="auto">
        <Box bg="#1C1C1E" rounded="18px" p="16px">
          <Text fontSize="16px" fontWeight="800">{tm("needHelp")}</Text>
          <Text fontSize="13px" color="#A1A1AA" mt="4px">{tm("talkExpert")}</Text>
          <HStack gap="10px" mt="14px">
            {(settings?.expert_whatsapp_url || settings?.whatsapp_url) && (
              <HStack as="a" {...{ href: settings?.expert_whatsapp_url || settings?.whatsapp_url, target: "_blank", rel: "noopener noreferrer" }} flex="1" h="46px" rounded="14px" bg="#25D366" justify="center" gap="8px" fontWeight="800" fontSize="15px">
                <FaWhatsapp size={20} /> {tm("whatsapp")}
              </HStack>
            )}
            {(settings?.expert_call_url || settings?.site_phone) && (
              <HStack as="a" {...{ href: settings?.expert_call_url || `tel:${settings?.site_phone}` }} flex="1" h="46px" rounded="14px" bg="white" color="black" justify="center" gap="8px" fontWeight="800" fontSize="15px">
                <LuPhone size={20} /> {tm("call")}
              </HStack>
            )}
          </HStack>
        </Box>
        <HStack flexWrap="wrap" gapX="16px" gapY="10px">
          {links.map((l) => (
            <Link key={l.href} href={l.href}>
              <Text fontSize="13px" color="#A1A1AA">{l.label}</Text>
            </Link>
          ))}
        </HStack>
        {social.length > 0 && (
          <HStack gap="10px">
            {social.map(([k, url]) => {
              const I = SOCIAL[k];
              return (
                <Box as="a" key={k} {...{ href: url, target: "_blank", rel: "noopener noreferrer" }} aria-label={k} w="36px" h="36px" rounded="full" bg="#1C1C1E" display="flex" alignItems="center" justifyContent="center">
                  <I size={16} />
                </Box>
              );
            })}
          </HStack>
        )}
        <Text fontSize="11px" color="#71717A">© {new Date().getFullYear()} TireMax Iraq. {tm("rights")}</Text>
      </VStack>
    </Box>
  );
};

export default MobileFooter;
