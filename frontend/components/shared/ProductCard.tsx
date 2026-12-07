"use client";
import { IProduct } from "@/types";
import { Box, Button, HStack, IconButton, Image, Text, VStack } from "@chakra-ui/react";
import React, { useState } from "react";
import { useTranslations } from "next-intl";
import CurrencySymbol from "../ui/CurrencySymbol";
import { Link } from "@/i18n/navigation";
import { useFavContext } from "@/providers/FavProvider";
import { useCompare } from "@/hooks/useCompare";
import toast from "react-hot-toast";
import { useCartContext } from "@/providers/CartProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import { useSettings } from "@/providers/SettingsProvider";
import { FaHeart } from "react-icons/fa";
import { LuHeart, LuMinus, LuPlus, LuShoppingCart } from "react-icons/lu";

type Props = { product: IProduct };

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");

/** Store product card — layout mirrors the Penpot "ProductCard" boards (desktop / tablet / mobile). */
const ProductCard = ({ product }: Props) => {
  const t = useTranslations("productCard");
  const tc = useTranslations("compare");
  const settings = useSettings();
  const { isFavorite, toggleFavorite, isToggling } = useFavContext();
  const { addItem, buyNow, isAdding, isUpdating, targetedCartItem } = useCartContext();
  const { protectedWithAuth } = useAuthContext();
  const compare = useCompare();

  const isTire = product?.type === "tire";
  const setSize = 4; // tires are usually bought as a set of four
  const [qty, setQty] = useState(isTire ? setSize : 1);
  const maxQty = Math.max(1, product?.stock || 1);
  const inCompare = compare.has(product?.id);
  const busy = (isAdding || isUpdating) && targetedCartItem === product?.id;
  const href = `/store/${product?.id}`;

  const price = product?.effective_price ?? 0;
  const discount = product?.has_discount && product.price > 0 ? Math.round(((product.price - price) / product.price) * 100) : 0;
  const installments = Number(settings?.installments_count) || 4;
  const warrantyMonths = product?.manufacturer_warranty_months || product?.agency_warranty_months || 0;
  const warranty = warrantyMonths
    ? warrantyMonths % 12 === 0
      ? t("years", { n: warrantyMonths / 12 })
      : t("months", { n: warrantyMonths })
    : null;
  const meta = [
    product?.manufacture_year && `${t("year")}: ${product.manufacture_year}`,
    warranty && `${t("warranty")}: ${warranty}`,
    product?.brand?.country,
  ].filter(Boolean) as string[];
  const banners = [product?.brand?.card_banner, settings?.card_banner_1, settings?.card_banner_2].filter(Boolean) as string[];

  return (
    <Box
      className="w-[calc((100%-14px)/2)] md:w-[230px] lg:w-[215px] xl:w-[273px] 2xl:w-[306px]"
      bg="white"
      border="1px solid"
      borderColor="#E8E8E8"
      rounded={{ base: "12px", md: "16px" }}
      p={{ base: "8px", md: "10px", xl: "12px" }}
      display="flex"
      flexDirection="column"
      gap={{ base: "6px", md: "8px" }}
      shadow="0px 8px 20px -6px rgba(26,28,28,0.08)"
      transition="box-shadow .2s, transform .2s"
      _hover={{ shadow: "0px 14px 28px -8px rgba(26,28,28,0.18)" }}
      data-testid="product-card"
    >
      {/* image */}
      <Box position="relative" bg="#F9F9F9" rounded={{ base: "8px", md: "12px" }} aspectRatio={{ base: 1.15, md: 1.45 }} overflow="hidden">
        <Link href={href} aria-label={product?.name}>
          <Image
            src={product?.primary_image || product?.images?.[0]?.url || "/images/tire-placeholder.jpg"}
            alt={product?.name}
            w="full"
            h="full"
            objectFit="contain"
            p={{ base: "6px", md: "10px" }}
            loading="lazy"
          />
        </Link>
        {discount > 0 && (
          <Text
            position="absolute"
            top="0"
            insetStart="0"
            bg="secondary"
            color="white"
            fontWeight="800"
            fontSize={{ base: "11px", md: "13px" }}
            px={{ base: "6px", md: "10px" }}
            py="3px"
            borderEndEndRadius="10px"
            dir="ltr"
          >
            -{discount}%
          </Text>
        )}
        <Box position="absolute" top="6px" insetEnd="6px" bg="white" rounded="6px" px="6px" h={{ base: "22px", md: "30px" }} display="flex" alignItems="center" maxW="45%">
          {product?.brand?.logo ? (
            <Image src={product.brand.logo} alt={product.brand.name} maxH="full" maxW="full" objectFit="contain" />
          ) : (
            <Text fontSize={{ base: "9px", md: "12px" }} fontWeight="800" color="myRed" textTransform="uppercase" lineClamp={1}>
              {product?.brand?.name}
            </Text>
          )}
        </Box>
        <IconButton
          aria-label={t("addFav")}
          position="absolute"
          bottom="6px"
          insetStart="6px"
          size={{ base: "xs", md: "sm" }}
          rounded="full"
          bg="white"
          color={isFavorite(product?.id) ? "myRed" : "black"}
          _hover={{ bg: "gray.100" }}
          loading={isToggling}
          onClick={() => protectedWithAuth(() => toggleFavorite(product))}
        >
          {isFavorite(product?.id) ? <FaHeart /> : <LuHeart />}
        </IconButton>
      </Box>

      {/* info */}
      <Link href={href}>
        <Text dir="auto" textAlign="start" fontWeight="800" fontSize={{ base: "13px", md: "15px", xl: "17px" }} lineHeight="1.35" lineClamp={2} title={product?.name}>
          {product?.name}
        </Text>
      </Link>
      {!!meta.length && (
        <Text fontSize={{ base: "10px", md: "12px" }} color="gray-3" lineClamp={2}>
          {meta.join("  |  ")}
        </Text>
      )}
      {product?.pattern_name && (
        <Text fontSize={{ base: "10px", md: "12px" }} color="gray-2">
          {t("pattern")}: <bdi>{product.pattern_name}</bdi>
        </Text>
      )}

      {/* price */}
      <Box mt="auto" pt="4px">
        <HStack justify="space-between" align="end" gap="4px" flexWrap="wrap">
          <Text fontSize={{ base: "17px", md: "22px", xl: "26px" }} fontWeight="800" lineHeight="1.1" whiteSpace="nowrap">
            {fmt(price)} <CurrencySymbol />
          </Text>
          <VStack gap="0" align="end">
            {product?.has_discount && (
              <Text fontSize={{ base: "10px", md: "13px" }} color="#A1A1AA" fontWeight="bold" textDecoration="line-through">
                {fmt(product.price)}
              </Text>
            )}
            <Text fontSize={{ base: "10px", md: "12px" }} color="gray-2">
              {isTire ? t("perTire") : t("perItem")}
            </Text>
          </VStack>
        </HStack>
        {isTire && (
          <Text fontSize={{ base: "11px", md: "13px" }} fontWeight="bold" color="gray-3" mt="4px">
            {t("setPrice", { n: setSize })}: {fmt(price * setSize)} <CurrencySymbol />
          </Text>
        )}
        <Text fontSize={{ base: "10px", md: "12px" }} fontWeight="bold" color="myGreen" mt="2px">
          {t("installments", { n: installments, amount: fmt(price / installments) })} <CurrencySymbol />
        </Text>
      </Box>

      {/* banners: brand banner (admin → Brands) + two promo banners (admin → Settings) */}
      {!!banners.length && (
        <VStack gap={{ base: "4px", md: "6px" }} align="stretch">
          {banners.map((src) => (
            <Image key={src} src={src} alt="" w="full" aspectRatio={5} objectFit="cover" rounded={{ base: "6px", md: "8px" }} loading="lazy" />
          ))}
        </VStack>
      )}

      {/* quantity + add to cart */}
      <HStack gap={{ base: "4px", md: "8px" }} mt="2px">
        <HStack
          gap="0"
          border="1px solid"
          borderColor="#E4E4E7"
          rounded="10px"
          h={{ base: "38px", md: "44px" }}
          flexShrink={0}
          role="group"
          aria-label={t("quantity")}
        >
          <IconButton aria-label={t("increase")} variant="ghost" size="xs" color="black" minW={{ base: "22px", md: "30px" }} onClick={() => setQty((q) => Math.min(maxQty, q + 1))}>
            <LuPlus />
          </IconButton>
          <Text minW={{ base: "16px", md: "22px" }} textAlign="center" fontWeight="800" fontSize={{ base: "13px", md: "16px" }} aria-live="polite">
            {qty}
          </Text>
          <IconButton aria-label={t("decrease")} variant="ghost" size="xs" color="black" minW={{ base: "22px", md: "30px" }} onClick={() => setQty((q) => Math.max(1, q - 1))}>
            <LuMinus />
          </IconButton>
        </HStack>
        <Button
          flex="1"
          minW="0"
          h={{ base: "38px", md: "44px" }}
          rounded="10px"
          fontWeight="800"
          fontSize={{ base: "12px", md: "15px" }}
          px={{ base: "4px", md: "12px" }}
          disabled={!product?.in_stock || busy}
          loading={busy && isAdding}
          onClick={() => addItem(product, qty)}
          data-testid="add-to-cart"
        >
          <Box display={{ base: "none", md: "inline" }}><LuShoppingCart /></Box>
          {product?.in_stock ? t("addToCart") : t("outOfStock")}
        </Button>
      </HStack>

      {/* buy now + compare, side by side */}
      <HStack gap={{ base: "4px", md: "8px" }}>
        <Button
          flex="1"
          h={{ base: "36px", md: "40px" }}
          rounded="10px"
          bg="black"
          color="white"
          fontWeight="800"
          fontSize={{ base: "12px", md: "14px" }}
          _hover={{ bg: "gray-3" }}
          disabled={!product?.in_stock || busy}
          loading={busy && isUpdating}
          onClick={() => buyNow(product, qty)}
          data-testid="buy-now"
        >
          {t("buyNow")}
        </Button>
        <Button
          flex="1"
          h={{ base: "36px", md: "40px" }}
          rounded="10px"
          variant="outline"
          borderColor="black"
          borderWidth="1.5px"
          color="black"
          bg={inCompare ? "primary" : "white"}
          fontWeight="800"
          fontSize={{ base: "12px", md: "14px" }}
          aria-pressed={inCompare}
          aria-label={tc(inCompare ? "added" : "add")}
          onClick={() => {
            if (!compare.toggle(product.id)) toast.error(tc("full"));
          }}
          data-testid="compare-toggle"
        >
          {inCompare ? t("inCompare") : t("compare")}
        </Button>
      </HStack>
    </Box>
  );
};

export default ProductCard;
