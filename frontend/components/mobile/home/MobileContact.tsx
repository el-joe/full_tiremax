import ContactUsForm from "@/components/shared/ContactUsForm";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { Box, Heading, HStack, Link as CLink, Span, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { LuMail, LuMapPin, LuPhone } from "react-icons/lu";
import { Inner } from "./ui";

/** Contact block (mobile counterpart of ContactUsSection). */
const MobileContact = async ({ settings }: { settings: PublicSettings | null }) => {
  const t = await getTranslations("home");
  const phone = settings?.site_phone || "+964 770 000 0000";
  const email = settings?.site_email || "info@iraqmaxtire.iq";
  const rows = [
    { Icon: LuPhone, label: t("customerServiceNumber"), value: phone, href: `tel:${phone.replace(/\s/g, "")}`, ltr: true },
    { Icon: LuMail, label: t("email"), value: email, href: `mailto:${email}`, ltr: true },
    { Icon: LuMapPin, label: t("headOffice"), value: settings?.address || "????" },
  ];
  return (
    <Box bg="#F5F5F6" py="28px" id="contact-area-mobile" data-testid="m-contact">
      <Inner>
        <Heading as="h2" fontSize="20px" fontWeight="800" mb="6px">{t("contactUs")}</Heading>
        <Text fontSize="13px" color="#71717A" mb="16px">{t("contactUsDescription")}</Text>
        <VStack align="stretch" gap="8px" mb="16px">
          {rows.map(({ Icon, label, value, href, ltr }) => {
            const body = (
              <HStack bg="white" border="1px solid #E7E7EA" rounded="16px" p="12px" gap="12px" w="full">
                <Box w="40px" h="40px" flexShrink={0} rounded="12px" bg="#FFF6DB" color="#18181B" display="flex" alignItems="center" justifyContent="center">
                  <Icon size={18} />
                </Box>
                <Box minW="0">
                  <Text fontSize="12px" color="#71717A" fontWeight="700">{label}</Text>
                  <Text fontSize="14px" fontWeight="800" truncate>
                    {ltr ? <Span dir="ltr" unicodeBidi="isolate">{value}</Span> : value}
                  </Text>
                </Box>
              </HStack>
            );
            return href ? <CLink key={label} href={href} display="block" textDecoration="none">{body}</CLink> : <Box key={label}>{body}</Box>;
          })}
        </VStack>
        <Box bg="white" rounded="16px">
          <ContactUsForm settings={settings} />
        </Box>
      </Inner>
    </Box>
  );
};

export default MobileContact;
