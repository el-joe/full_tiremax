import { LuClock3, LuEye, LuMessageSquareQuote, LuPhoneCall, LuShoppingBag, LuStar } from "react-icons/lu";
import { Box, HStack, Text, VStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { FaWhatsapp } from "react-icons/fa";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { IProduct } from "@/types";

/**
 * Store-side figures (expert rating and note, sales, views, fitting time) and the two contact buttons.
 * Kept apart from customer reviews; the API sends null/0 for anything the admin hid.
 */
const ProductInsights = ({ product, settings }: { product: IProduct; settings: PublicSettings | null }) => {
  const t = useTranslations("productInsights");
  const facts = [
    product.sales_count > 0 && { icon: <LuShoppingBag size={18} />, text: t("sold", { n: product.sales_count }) },
    product.views_count > 0 && { icon: <LuEye size={18} />, text: t("views", { n: product.views_count }) },
    !!product.installation_minutes && { icon: <LuClock3 size={18} />, text: t("installTime", { n: product.installation_minutes }) },
  ].filter(Boolean) as { icon: React.ReactNode; text: string }[];
  const wa = settings?.expert_whatsapp_url || settings?.whatsapp_url;
  const waHref = wa ? `${wa.split("?")[0]}?text=${encodeURIComponent(t("askAbout", { name: product.name, sku: product.sku }))}` : null;
  const rating = Number(product.expert_rating) || 0;

  return (
    <VStack align="stretch" gap="12px" data-testid="product-insights">
      {facts.length > 0 && (
        <HStack gap="8px 18px" flexWrap="wrap" color="#52525B" fontSize="14px">
          {facts.map((f) => (
            <HStack key={f.text} gap="6px">{f.icon}<Text>{f.text}</Text></HStack>
          ))}
        </HStack>
      )}
      {(rating > 0 || product.usage_notes) && (
        <Box bg="#FFF9E8" border="1px solid #FDE68A" rounded="16px" p="16px" color="#3F2E00">
          <HStack gap="8px" justify="space-between" flexWrap="wrap">
            <HStack gap="8px" fontWeight="800"><LuMessageSquareQuote size={20} /><Text>{t("expertOpinion")}</Text></HStack>
            {rating > 0 && (
              <HStack gap="4px" fontWeight="800" aria-label={t("expertRating", { n: rating })}>
                <LuStar size={18} color="#B97900" fill="#FDB604" />
                <Text dir="ltr">{rating.toFixed(1)} / 5</Text>
              </HStack>
            )}
          </HStack>
          {product.usage_notes && <Text mt="8px" fontSize="14px" lineHeight="1.8" whiteSpace="pre-line">{product.usage_notes}</Text>}
        </Box>
      )}
      {(settings?.expert_call_url || waHref) && (
        <HStack gap="10px" align="stretch">
          {waHref && (
            <HStack as="a" {...{ href: waHref, target: "_blank", rel: "noopener noreferrer" }} flex="1" minH="48px" rounded="14px" bg="#128C4A" color="white" justify="center" gap="8px" fontWeight="800" fontSize="14px">
              <FaWhatsapp size={20} /> {t("whatsapp")}
            </HStack>
          )}
          {settings?.expert_call_url && (
            <HStack as="a" {...{ href: settings.expert_call_url }} flex="1" minH="48px" rounded="14px" border="1px solid #0E0E0E" color="#0E0E0E" justify="center" gap="8px" fontWeight="800" fontSize="14px">
              <LuPhoneCall size={18} /> {t("call")}
            </HStack>
          )}
        </HStack>
      )}
    </VStack>
  );
};

export default ProductInsights;
