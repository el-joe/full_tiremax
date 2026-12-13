"use client";
import { label } from "@/helpers/label";
import { IProduct } from "@/types";
import { Box, Image, Text } from "@chakra-ui/react";
import React, { useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import CurrencySymbol from "../ui/CurrencySymbol";
import { Link } from "@/i18n/navigation";
import NextImage from "next/image";
import { useCartContext } from "@/providers/CartProvider";
import { useSettings } from "@/providers/SettingsProvider";
import { useCompare } from "@/hooks/useCompare";
import toast from "react-hot-toast";
import { LuChevronLeft, LuChevronRight } from "react-icons/lu";
import MobileProductCard from "../mobile/MobileProductCard";
import CardStrips from "./CardStrips";

type Props = { product: IProduct };

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");

/**
 * Store product card, matching tireex.com's card (Penpot boards 13–15):
 * on desktop (≥1024px) hovering adds a shadow, slides the text block up over the image
 * and fades in the quantity + add-to-cart bar; on touch screens the bar is always shown.
 */
const ProductCard = ({ product }: Props) => {
  const t = useTranslations("productCard");
  const rtl = useLocale() === "ar";
  const settings = useSettings();
  const { addItem, isAdding, targetedCartItem } = useCartContext();
  const tc = useTranslations("compare");
  const tl = useTranslations("labels");
  const compare = useCompare();
  const inCompare = compare.has(product?.id);

  const isTire = product?.type === "tire";
  const setSize = 4; // tires are sold per piece but usually bought as a set of four
  const [qty, setQty] = useState(isTire ? setSize : 1);
  const maxQty = Math.max(1, product?.stock || 1);
  const busy = isAdding && targetedCartItem === product?.id;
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
  // brand banner (admin → Brands); the red/yellow strips are set per product (admin → Products)
  const banners = [product?.brand?.card_banner].filter(Boolean) as string[];

  return (
    <>
    {/* mobile + tablet: compact app card (Penpot "Mobile Redesign 2026"); 2 columns on phones, 3 on tablets */}
    <MobileProductCard product={product} hideFrom="lg" w={{ base: "calc((100% - 14px) / 2)", md: "calc((100% - 28px) / 3)" }} />
    <Box
      hideBelow="lg"
      className="w-[calc((100%-14px)/2)] md:w-[230px] lg:w-[215px] xl:w-[273px] 2xl:w-[306px]"
      data-testid="product-card"
      position="relative"
      bg="white"
      color="black"
      border="1px solid #E1E1E1"
      display="flex"
      flexDirection="column"
      overflow="hidden"
      transition="box-shadow .5s"
      css={{
        "@media (min-width: 1024px)": {
          // keyboard focus opens the card exactly like hover, so the actions stay reachable
          "&:hover, &:has(:focus-visible)": { boxShadow: "0 30px 40px rgba(21,21,21,.15)" },
          "&:hover .pc-top, &:has(:focus-visible) .pc-top": { transform: "translateY(-113px)", paddingTop: "4px" },
          "&:hover .pc-bottom, &:has(:focus-visible) .pc-bottom": { opacity: 1, pointerEvents: "auto" },
          "& .pc-bottom": { position: "absolute", insetInline: "20px", bottom: 0, opacity: 0, pointerEvents: "none" },
        },
      }}
    >
      {/* top: discount label + brand logo */}
      <Box position="absolute" top="0" insetX="0" h="40px" display="flex" justifyContent="space-between" alignItems="start" zIndex={1} dir="ltr">
        {discount > 0 ? (
          <Text bg="#FF0000" color="white" fontSize={{ base: "13px", md: "16px" }} fontWeight="bold" px="10px" lineHeight="30px">
            -{discount}%
          </Text>
        ) : (
          <span />
        )}
      </Box>

      {/* image */}
      <Link href={href} prefetch={false} aria-label={product?.name} style={{ display: "block", position: "relative" }}>
        <Box position="relative" w="100%" h={{ base: "155px", md: "180px" }}>
          <NextImage
            src={product?.primary_image || product?.images?.[0]?.url || (isTire ? "/images/tire-placeholder.jpg" : "/images/product-image.jpg")}
            alt={product?.name ?? ""}
            fill
            sizes="(min-width: 1536px) 306px, (min-width: 1280px) 273px, 230px"
            style={{ objectFit: "cover", objectPosition: "center" }}
          />
        </Box>
        {/* brand logo pinned on the image (top-right, like tireex); multiply blends away the logo file's white background */}
        <Box position="absolute" top="8px" right="8px" h={{ base: "26px", md: "34px" }} maxW="60%" display="flex" alignItems="center" pointerEvents="none">
          {product?.brand?.logo ? (
            <Image src={product.brand.logo} alt={product.brand.name} maxH="full" maxW="full" objectFit="contain" mixBlendMode="multiply" />
          ) : (
            // no logo uploaded: the name as a compact dark badge so it stays readable on any photo
            <Text
              as="span"
              bg="rgba(14,14,14,.82)"
              backdropFilter="blur(4px)"
              color="white"
              fontSize={{ base: "10px", md: "11px" }}
              fontWeight="800"
              letterSpacing="0.06em"
              textTransform="uppercase"
              lineHeight="1"
              px={{ base: "8px", md: "10px" }}
              py={{ base: "5px", md: "6px" }}
              rounded="4px"
              borderInlineStart="3px solid #FFB300"
              boxShadow="0 2px 6px rgba(0,0,0,.18)"
              whiteSpace="nowrap"
              overflow="hidden"
              textOverflow="ellipsis"
              maxW="full"
              dir="auto"
            >
              {product?.brand?.name}
            </Text>
          )}
        </Box>
      </Link>

      {/* content: slides up over the image on desktop hover */}
      <Box
        className="pc-top"
        bg="white"
        position="relative"
        flex="1"
        display="flex"
        flexDirection="column"
        minH="120px"
        px={{ base: "10px", md: "20px" }}
        pt="12px"
        pb={{ base: "8px", lg: "19px" }}
        transition="transform .3s, padding .3s"
      >
        <Link href={href} prefetch={false}>
          <Text dir="auto" textAlign="start" fontSize={{ base: "15px", md: "20px" }} fontWeight="bold" lineHeight="1.5" lineClamp={2} title={product?.name}>
            {product?.name}
          </Text>
        </Link>
        <Text fontSize="12px" lineHeight="1.4" mt="2px" display="flex" flexWrap="wrap" css={{ "& > .sep": { borderInlineStart: "1px solid #CCC", paddingInlineStart: "6px", marginInlineStart: "6px" } }}>
          {product?.manufacture_year && (
            <span>
              {t("year")}: <b>{product.manufacture_year}</b>
            </span>
          )}
          {warranty && (
            <span className="sep">
              {t("warranty")}: <b>{warranty}</b>
            </span>
          )}
          {product?.brand?.country && <span className="sep">{label(tl, product.brand.country)}</span>}
        </Text>
        {product?.pattern_name && (
          <Text fontSize={{ base: "13px", md: "15px" }} color="#777" mt="2px">
            <b>{t("pattern")}:</b> <bdi>{product.pattern_name}</bdi>
          </Text>
        )}

        {/* prices */}
        {/* mt=auto keeps prices + banners on the same line across a row when cards have different amounts of detail */}
        <Box display="flex" alignItems="baseline" gap="8px" flexWrap="wrap" mt="auto" pt="10px">
          <Text fontSize={{ base: "22px", md: "28px" }} fontWeight="bold" lineHeight="1.25">
            {fmt(price)} <CurrencySymbol />
          </Text>
          {product?.has_discount && (
            <Text as="del" fontSize={{ base: "14px", md: "18px" }} color="#9E9E9E" textDecorationThickness="2px">
              {fmt(product.price)}
            </Text>
          )}
          <Text fontSize="14px" color="#4D4D4D">
            {isTire ? t("perTire") : t("perItem")}
          </Text>
        </Box>
        {isTire && (
          <Text fontSize={{ base: "12px", md: "14px" }} color="#4D4D4D">
            {t("setPrice", { n: setSize })}: {fmt(price * setSize)} <CurrencySymbol />
          </Text>
        )}
        <Text fontSize="12px" color="#3DAB25" lineHeight="1.6">
          {/* chat 2026-12-13: a tire card's installment is for the set of 4, like the set price above it */}
          {fmt((price * (isTire ? setSize : 1)) / installments)} <CurrencySymbol />{" "}
          {isTire ? t("monthlyForSet", { n: installments, set: setSize }) : t("monthlyFor", { n: installments })}
        </Text>

        {/* gift / offer banners (brand banner from admin → Brands, the rest from admin → Settings) */}
        {banners.map((src) => (
          <Image key={src} src={src} alt={t("offerBanner")} w="full" h="auto" mt="4px" loading="lazy" />
        ))}
        <CardStrips product={product} />
      </Box>

      {/* actions: quantity + add to cart (fade in on desktop hover, always visible on touch screens) */}
      <Box className="pc-bottom" transition="opacity .3s" pb="7px" px={{ base: "10px", lg: "0" }}>
        <Box display="flex" gap={{ base: "6px", md: "10px" }} alignItems="stretch" h="48px">
          <Box
            as="button"
            flex="1"
            minW="0"
            bg="#FFB300"
            color="black"
            fontWeight="bold"
            fontSize={{ base: "13px", md: "16px" }}
            display="flex"
            alignItems="center"
            justifyContent="center"
            gap="8px"
            transition="background-color .2s, color .2s"
            _hover={{ bg: "black", color: "white" }}
            _disabled={{ opacity: 0.5, cursor: "not-allowed", _hover: { bg: "#FFB300", color: "black" } }}
            {...{ disabled: !product?.in_stock || busy, type: "button" }}
            aria-busy={busy}
            onClick={() => addItem(product, qty)}
            data-testid="add-to-cart"
          >
            {product?.in_stock ? t("addToCartLong") : t("outOfStock")}
            {product?.in_stock && (rtl ? <LuChevronLeft /> : <LuChevronRight />)}
          </Box>
          <Box display="flex" flexShrink={0} role="group" aria-label={t("quantity")}>
            <Box
              as="input"
              {...{ type: "number", min: 1, max: maxQty, value: qty, inputMode: "numeric" }}
              aria-label={t("quantity")}
              w={{ base: "38px", md: "46px" }}
              h="48px"
              textAlign="center"
              fontSize="16px"
              border="1px solid #CCC"
              css={{ appearance: "textfield", "&::-webkit-inner-spin-button, &::-webkit-outer-spin-button": { appearance: "none", margin: 0 } }}
              onChange={(e: React.ChangeEvent<HTMLInputElement>) => setQty(Math.min(maxQty, Math.max(1, Number(e.target.value) || 1)))}
            />
            <Box display="flex" flexDirection="column">
              {[
                { label: t("increase"), sign: "+", next: (q: number) => Math.min(maxQty, q + 1) },
                { label: t("decrease"), sign: "-", next: (q: number) => Math.max(1, q - 1) },
              ].map((b) => (
                <Box
                  key={b.sign}
                  as="button"
                  {...{ type: "button" }}
                  aria-label={b.label}
                  w="25px"
                  h="24px"
                  bg="#F7F7F7"
                  border="1px solid #CCC"
                  borderInlineStart="0"
                  _first={{ borderBottom: "0" }}
                  fontSize="13px"
                  lineHeight="1"
                  _hover={{ bg: "black", color: "white", borderColor: "black" }}
                  onClick={() => setQty(b.next)}
                >
                  {b.sign}
                </Box>
              ))}
            </Box>
          </Box>
        </Box>
        <Box
          as="button"
          {...{ type: "button" }}
          mt="6px"
          w="full"
          h="36px"
          border="1.5px solid black"
          bg={inCompare ? "#FFB300" : "white"}
          color="black"
          fontWeight="bold"
          fontSize={{ base: "13px", md: "14px" }}
          transition="background-color .2s, color .2s"
          _hover={{ bg: "black", color: "white" }}
          aria-pressed={inCompare}
          aria-label={tc(inCompare ? "added" : "add")}
          onClick={() => {
            if (!compare.toggle(product.id)) toast.error(tc("full"));
          }}
          data-testid="compare-toggle"
        >
          {inCompare ? t("inCompare") : t("compare")}
        </Box>
      </Box>
    </Box>
    </>
  );
};

export default ProductCard;
