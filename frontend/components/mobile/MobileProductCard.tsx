"use client";
import { IProduct } from "@/types";
import { Box, HStack, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import NextImage from "next/image";
import { useCartContext } from "@/providers/CartProvider";
import { useFavContext } from "@/providers/FavProvider";
import CurrencySymbol from "../ui/CurrencySymbol";
import { LuHeart, LuPlus, LuWrench } from "react-icons/lu";

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");

export const productSize = (p: IProduct) =>
  p?.type === "tire" ? p?.tire_spec?.size_string : p?.battery_spec?.ampere_hour ? `${p.battery_spec.ampere_hour}Ah` : p?.battery_spec?.size_code;

/**
 * Mobile/tablet product card (Penpot "ProductCard", boards M01/M02). Width comes from the caller;
 * tires are added as a set of 4, like the desktop card's default quantity.
 */
const MobileProductCard = ({ product, ...rest }: { product: IProduct } & React.ComponentProps<typeof Box>) => {
  const t = useTranslations("productCard");
  const th = useTranslations("header");
  const tm = useTranslations("mobile");
  const { addItem, isAdding, targetedCartItem } = useCartContext();
  const { isFavorite, toggleFavorite } = useFavContext();
  const isTire = product?.type === "tire";
  const href = `/store/${product?.id}`;
  const price = product?.effective_price ?? 0;
  const discount = product?.has_discount && product.price > 0 ? Math.round(((product.price - price) / product.price) * 100) : 0;
  const busy = isAdding && targetedCartItem === product?.id;
  const fav = isFavorite(product?.id);
  const size = productSize(product);

  return (
    <Box
      data-testid="m-product-card"
      bg="white"
      color="#18181B"
      border="1px solid #E7E7EA"
      rounded="16px"
      overflow="hidden"
      display="flex"
      flexDirection="column"
      flexShrink={0}
      {...rest}
    >
      <Box position="relative" bg="white" aspectRatio={1 / 0.92}>
        <Link href={href} prefetch={false} aria-label={product?.name} style={{ display: "block", position: "absolute", inset: 0 }}>
          <Box position="absolute" inset="8%">
            <NextImage
              src={product?.primary_image || product?.images?.[0]?.url || (isTire ? "/images/tire-placeholder.jpg" : "/images/product-image.jpg")}
              alt={product?.name ?? ""}
              fill
              sizes="(min-width: 768px) 30vw, 46vw"
              style={{ objectFit: "contain" }}
            />
          </Box>
        </Link>
        {/* top row follows the reading direction: brand tab in the start corner (right in AR, left in EN), favourite at the end */}
        <Box position="absolute" top="0" insetX="0" display="flex" justifyContent="space-between" alignItems="start" pointerEvents="none">
          {product?.brand?.name ? (
            <Text
              data-testid="m-card-brand"
              bg="black"
              color="primary"
              fontSize="11px"
              fontWeight="800"
              px="10px"
              h="26px"
              lineHeight="26px"
              borderEndEndRadius="12px"
              maxW="65%"
              truncate
            >
              {product.brand.name}
            </Text>
          ) : (
            <span />
          )}
          <Box
            as="button"
            {...{ type: "button" }}
            aria-label={th("favorites")}
            aria-pressed={fav}
            onClick={() => toggleFavorite(product)}
            pointerEvents="auto"
            m="8px"
            w="32px"
            h="32px"
            rounded="full"
            bg="white"
            border="1px solid #E7E7EA"
            display="flex"
            alignItems="center"
            justifyContent="center"
            color={fav ? "#DC2626" : "#18181B"}
          >
            <LuHeart size={16} fill={fav ? "#DC2626" : "none"} />
          </Box>
        </Box>
        {discount > 0 && (
          <Text position="absolute" bottom="10px" insetInlineEnd="10px" bg="#DC2626" color="white" fontSize="11px" fontWeight="800" px="6px" h="22px" lineHeight="22px" rounded="6px" dir="ltr">
            -{discount}%
          </Text>
        )}
      </Box>
      <Box px="12px" pt="10px" pb="12px" display="flex" flexDirection="column" gap="6px" flex="1">
        <Link href={href} prefetch={false}>
          <Text fontSize="13px" fontWeight="700" lineHeight="1.35" lineClamp={2} minH="35px" dir="auto" textAlign="start" title={product?.name}>
            {product?.name}
          </Text>
        </Link>
        <HStack gap="6px" flexWrap="wrap">
          {[size, product?.manufacture_year].filter(Boolean).map((s) => (
            <Text key={String(s)} bg="#F5F5F6" color="#71717A" fontSize="10px" fontWeight="700" px="6px" h="20px" lineHeight="20px" rounded="6px" dir="ltr">
              {s}
            </Text>
          ))}
        </HStack>
        {isTire && (
          <HStack alignSelf="start" gap="3px" bg="#FFF6DB" color="#8A6100" fontSize="10px" fontWeight="700" px="6px" h="20px" rounded="6px">
            <LuWrench size={11} />
            <Text>{tm("freeInstall")}</Text>
          </HStack>
        )}
        <HStack justify="space-between" align="end" mt="auto" pt="2px">
          <Box minW="0">
            {product?.has_discount && (
              <Text as="del" display="block" fontSize="11px" color="#A1A1AA">
                {fmt(product.price)}
              </Text>
            )}
            <Text fontSize="16px" fontWeight="800" whiteSpace="nowrap">
              {fmt(price)} <Text as="span" fontSize="11px" fontWeight="700"><CurrencySymbol /></Text>
            </Text>
          </Box>
          <Box
            as="button"
            {...{ type: "button", disabled: !product?.in_stock || busy }}
            aria-label={product?.in_stock ? tm("addToCart") : t("outOfStock")}
            title={product?.in_stock ? tm("addToCart") : t("outOfStock")}
            aria-busy={busy}
            onClick={() => addItem(product, isTire ? 4 : 1)}
            data-testid="m-add-to-cart"
            w="36px"
            h="36px"
            flexShrink={0}
            rounded="full"
            bg="primary"
            color="black"
            display="flex"
            alignItems="center"
            justifyContent="center"
            _disabled={{ bg: "#E4E4E7", color: "#A1A1AA", cursor: "not-allowed" }}
            _active={{ transform: "scale(.92)" }}
          >
            <LuPlus size={18} strokeWidth={2.5} />
          </Box>
        </HStack>
      </Box>
    </Box>
  );
};

export default MobileProductCard;
