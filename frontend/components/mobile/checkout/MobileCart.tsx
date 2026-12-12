"use client";
// Mobile/tablet cart (design M05). Desktop keeps ItemsList + CartSummary; this renders below lg only.
import ApplyOfferInput from "@/components/pages/cart/ApplyOfferInput";
import PriceBreakdown from "@/components/shared/PriceBreakdown";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { Link } from "@/i18n/navigation";
import { useCartContext } from "@/providers/CartProvider";
import { ICartItem } from "@/types/customerCart.type";
import { Box, Button, Center, HStack, IconButton, Image, Spinner, Text, VStack } from "@chakra-ui/react";
import { useLocale, useTranslations } from "next-intl";
import { LuArrowLeft, LuArrowRight, LuMinus, LuPlus, LuShoppingCart, LuTrash2, LuTruck } from "react-icons/lu";

export const MOBILE_BAR_BOTTOM = "calc(76px + env(safe-area-inset-bottom))";

// viewport minus mobile header (64px) and tab bar, so the sticky bar starts at the screen bottom
export const MOBILE_PAGE_MIN_H = "calc(100dvh - 64px - 76px - env(safe-area-inset-bottom))";

export const cardProps = { bg: "white", border: "1px solid #E7E7EA", rounded: "18px" } as const;

export default function MobileCart() {
  const { cart, cartIsLoading = true, totalQuantity, appliedOffer } = useCartContext();
  const t = useTranslations("mobileCheckout");
  const tc = useTranslations("cart");
  const tp = useTranslations("cartAndPayment");
  const tm = useTranslations("mobile");
  const rtl = useLocale() === "ar";
  const total = Math.max(0, cart.subtotal - (appliedOffer?.discount ?? 0));

  return (
    <Box hideFrom="lg" bg="#F5F5F6" data-testid="m-cart">
      <Box maxW="720px" mx="auto" px="16px" pt="16px" pb="16px" minH={MOBILE_PAGE_MIN_H} display="flex" flexDirection="column">
        {cartIsLoading ? (
          <Center py="80px"><Spinner size="xl" /></Center>
        ) : !totalQuantity ? (
          <VStack {...cardProps} gap="12px" p="32px 20px" textAlign="center">
            <Center w="88px" h="88px" rounded="full" bg="#FFF6DB" color="#0E0E0E" fontSize="38px"><LuShoppingCart /></Center>
            <Text fontSize="18px" fontWeight="800">{tc("emptyCart")}</Text>
            <Text fontSize="14px" color="#71717A">{t("emptyCartHint")}</Text>
            <Link href="/store">
              <Button mt="8px" h="48px" px="28px" rounded="14px" fontWeight="800">{tc("goToShopping")}</Button>
            </Link>
          </VStack>
        ) : (
          <VStack align="stretch" gap="12px" flex="1">
            <HStack bg="#FFF6DB" border="1px solid #FDE7A6" rounded="16px" p="14px" gap="10px" fontSize="13px" fontWeight="700" color="#18181B">
              <Box fontSize="20px" flexShrink={0}><LuTruck /></Box>
              <Text>{tm("deliveryEverywhere")}</Text>
            </HStack>
            {cart.items.map((item) => <CartItem key={item.id} data={item} />)}
            <ApplyOfferInput mobile />
            <VStack {...cardProps} align="stretch" gap="12px" p="16px" fontSize="14px">
              <Text fontSize="16px" fontWeight="800">{tp("orderSummary")}</Text>
              <HStack justify="space-between" color="#71717A">
                <Text>{tp("deliveryFee")}</Text>
                <Text fontSize="13px">{t("deliveryAtCheckout")}</Text>
              </HStack>
              <PriceBreakdown
                subtotal={cart.subtotal}
                discount={appliedOffer?.discount}
                discountPercent={appliedOffer?.discountPercent}
                total={total}
              />
            </VStack>
            {/* sticky checkout bar, sits above the tab bar while the cart content is in view */}
            <HStack
              position="sticky"
              bottom={MOBILE_BAR_BOTTOM}
              zIndex={20}
              mt="auto"
              mx="-16px"
              mb="-16px"
              px="16px"
              py="12px"
              bg="white"
              borderTop="1px solid #E7E7EA"
              gap="12px"
              data-testid="m-cart-bar"
            >
              <Box flex="1" minW="0">
                <Text fontSize="12px" color="#71717A">{tm("total")}</Text>
                <Text fontSize="18px" fontWeight="800" lineHeight="1.2" whiteSpace="nowrap">
                  {total.toLocaleString("en-US")} <CurrencySymbol fontSize="13px" />
                </Text>
              </Box>
              <Link href="/checkout" style={{ flex: 1.3 }}>
                <Button w="full" h="52px" rounded="14px" fontWeight="800" fontSize="16px" gap="8px">
                  {tm("checkout")}
                  {rtl ? <LuArrowLeft /> : <LuArrowRight />}
                </Button>
              </Link>
            </HStack>
          </VStack>
        )}
      </Box>
    </Box>
  );
}

const CartItem = ({ data }: { data: ICartItem }) => {
  const { removeItem, isUpdating, isRemoving, addOrUpdateItem } = useCartContext();
  const t = useTranslations("mobileCheckout");
  const p = data.product;
  const chip = [p.brand?.name, p.manufacture_year].filter(Boolean).join(" · ");
  const stepBtn = { size: "sm", variant: "ghost", w: "44px", h: "44px", minW: "44px", rounded: "full", color: "#0E0E0E", fontSize: "18px" } as const;
  return (
    <HStack {...cardProps} align="stretch" gap="12px" p="12px" data-testid="m-cart-item">
      <Link href={`/store/${p.id}`}>
        <Box w="88px" h="88px" rounded="12px" bg="#F5F5F6" overflow="hidden" flexShrink={0}>
          <Image src={p.primary_image ?? "/images/product-image.jpg"} alt={p.name} w="full" h="full" objectFit="cover" />
        </Box>
      </Link>
      <VStack flex="1" minW="0" align="stretch" gap="6px">
        <HStack align="start" gap="4px">
          <Link href={`/store/${p.id}`} style={{ flex: 1, minWidth: 0 }}>
            <Text fontSize="14px" fontWeight="800" lineClamp={2} color="#18181B">{p.name}</Text>
          </Link>
          <IconButton
            aria-label={t("remove")}
            variant="ghost"
            color="#DC2626"
            w="44px" h="44px" minW="44px" mt="-10px" me="-10px"
            fontSize="20px"
            loading={isRemoving}
            onClick={() => removeItem(p.id)}
          >
            <LuTrash2 />
          </IconButton>
        </HStack>
        {chip && (
          <Text alignSelf="start" fontSize="11px" fontWeight="700" color="#71717A" bg="#F5F5F6" rounded="8px" px="8px" py="2px">{chip}</Text>
        )}
        <HStack justify="space-between" mt="auto" gap="8px">
          <HStack gap="0" bg="#F5F5F6" rounded="full" data-testid="m-qty">
            <IconButton
              {...stepBtn}
              aria-label={t("decrease")}
              disabled={isUpdating || isRemoving}
              onClick={() => (data.quantity > 1 ? addOrUpdateItem(p, data.quantity - 1) : removeItem(p.id))}
            >
              <LuMinus />
            </IconButton>
            <Text minW="20px" textAlign="center" fontWeight="800" fontSize="15px">{data.quantity}</Text>
            <IconButton {...stepBtn} aria-label={t("increase")} disabled={isUpdating || isRemoving} onClick={() => addOrUpdateItem(p, data.quantity + 1)}>
              <LuPlus />
            </IconButton>
          </HStack>
          <Text fontSize="16px" fontWeight="800" whiteSpace="nowrap">
            {p.effective_price.toLocaleString("en-US")} <CurrencySymbol fontSize="12px" />
          </Text>
        </HStack>
      </VStack>
    </HStack>
  );
};
