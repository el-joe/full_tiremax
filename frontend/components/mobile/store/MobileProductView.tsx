"use client";
import { label } from "@/helpers/label";
import { Accordion, Box, Grid, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import React, { useState } from "react";
import { Swiper, SwiperSlide } from "swiper/react";
import type { Swiper as SwiperType } from "swiper/types";
import toast from "react-hot-toast";
import { FaWhatsapp } from "react-icons/fa";
import {
  LuCircleCheck,
  LuHeart,
  LuMinus,
  LuPlus,
  LuShieldCheck,
  LuShoppingCart,
  LuStar,
  LuTruck,
  LuWallet,
  LuWrench,
} from "react-icons/lu";
import { Link } from "@/i18n/navigation";
import { IProduct, IProductReviewMeta, IReview } from "@/types";
import { useCartContext } from "@/providers/CartProvider";
import { useFavContext } from "@/providers/FavProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import { useSettings } from "@/providers/SettingsProvider";
import { useCompare } from "@/hooks/useCompare";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import MobileProductCard from "@/components/mobile/MobileProductCard";
import ProductDescription from "@/components/shared/ProductDescription";
import ProductInsights from "@/components/shared/ProductInsights";
import ProductReviews from "@/components/pages/productView/ProductReviews";

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");
const SET_SIZE = 4; // tires are usually bought as a set of four (same default as the cards)

type Props = {
  product: IProduct;
  reviews: { data: IReview[]; meta: IProductReviewMeta };
  related: IProduct[];
} & React.ComponentProps<typeof Box>;

const Card = (props: React.ComponentProps<typeof Box>) => (
  <Box bg="white" border="1px solid #E7E7EA" rounded="16px" {...props} />
);

/** M04: mobile/tablet product page (gallery, info, specs, collapsible sections, similar rail, sticky cart bar). */
const MobileProductView = ({ product, reviews, related, ...rest }: Props) => {
  const t = useTranslations("mobileStore");
  const tm = useTranslations("mobile");
  const tv = useTranslations("productView");
  const tc = useTranslations("productCard");
  const th = useTranslations("header");
  const tcmp = useTranslations("compare");
  const tl = useTranslations("labels");
  const settings = useSettings();
  const { addItem, buyNow, isAdding, isUpdating } = useCartContext();
  const { isFavorite, toggleFavorite } = useFavContext();
  const { protectedWithAuth } = useAuthContext();
  const ti = useTranslations("productInsights");
  const compare = useCompare();
  const inCompare = compare.has(product.id);

  const isTire = product.type === "tire";
  const maxQty = Math.max(1, product.stock);
  const [qty, setQty] = useState(Math.min(isTire ? SET_SIZE : 1, maxQty));
  const [swiper, setSwiper] = useState<SwiperType>();
  const [slide, setSlide] = useState(0);

  const price = product.effective_price ?? 0;
  const discount = product.has_discount && product.price > 0 ? Math.round(((product.price - price) / product.price) * 100) : 0;
  const installments = Number(settings?.installments_count) || 4;
  const unitCount = isTire ? SET_SIZE : 1;
  const warrantyMonths = product.manufacturer_warranty_months || product.agency_warranty_months || 0;
  const fav = isFavorite(product.id);
  const images = product.images?.length
    ? product.images.map((i) => i.url)
    : [product.primary_image || (isTire ? "/images/tire-placeholder.jpg" : "/images/product-image.jpg")];

  const specs: [string, string | number | undefined][] = isTire
    ? [
        [tv("size"), product.tire_spec?.size_string],
        [tv("countryOfOrigin"), label(tl, product.brand?.country)],
        [tv("manufactureYear"), product.manufacture_year],
        [tv("usageType"), label(tl, product.tire_spec?.usage_type)],
        [tv("treadPattern"), product.pattern_name],
        [tv("loadAndSpeed"), product.tire_spec?.load_index ? `${product.tire_spec.load_index}${product.tire_spec.speed_rating ?? ""}` : undefined],
        [ti("noise"), product.tire_spec?.noise_db ? ti("db", { n: product.tire_spec.noise_db }) : undefined],
        [ti("weight"), product.tire_spec?.weight_kg ? ti("kg", { n: product.tire_spec.weight_kg }) : undefined],
      ]
    : [
        [tv("cca"), product.battery_spec?.cca],
        [tv("countryOfOrigin"), label(tl, product.brand?.country)],
        [tv("sizeCode"), product.battery_spec?.size_code],
        [tv("manufactureYear"), product.manufacture_year],
        [tv("batteryType"), product.battery_spec?.battery_type],
        [tv("voltageAndCapacity"), product.battery_spec?.voltage ? `${product.battery_spec.voltage}V · ${product.battery_spec.ampere_hour}Ah` : undefined],
      ];

  const perks = [
    isTire && { icon: <LuWrench size={22} />, label: tm("freeInstall") },
    { icon: <LuShieldCheck size={22} />, label: warrantyMonths ? t("warrantyMonths", { n: warrantyMonths }) : tv("authorizedWarranty") },
    { icon: <LuTruck size={22} />, label: t("fastDelivery") },
  ].filter(Boolean) as { icon: React.ReactNode; label: string }[];

  return (
    <Box bg="#F5F5F6" color="#18181B" {...rest}>
      <Box maxW="960px" mx="auto">
        {/* gallery */}
        <Box bg="white" pb="16px">
          <Box position="relative">
            <Swiper onSwiper={setSwiper} onSlideChange={(s) => setSlide(s.activeIndex)}>
              {images.map((src, i) => (
                <SwiperSlide key={src + i}>
                  <Image src={src} alt={product.name} w="full" aspectRatio={{ base: 1, md: 16 / 10 }} objectFit="contain" p="24px" />
                </SwiperSlide>
              ))}
            </Swiper>
            {/* brand: flush tab in the start corner, like MobileProductCard */}
            {product.brand?.name && (
              <Text position="absolute" zIndex={2} top="0" insetStart="0" bg="black" color="primary" fontSize="12px" fontWeight="800" px="12px" h="30px" lineHeight="30px" borderEndEndRadius="14px" maxW="60%" truncate>
                {product.brand.name}
              </Text>
            )}
            {discount > 0 && (
              <Text position="absolute" zIndex={2} bottom="12px" insetEnd="12px" bg="#DC2626" color="white" fontSize="12px" fontWeight="800" px="10px" h="26px" lineHeight="26px" rounded="8px">
                {t("discountOff", { n: discount })}
              </Text>
            )}
            <Box
              as="button"
              {...{ type: "button" }}
              aria-label={th("favorites")}
              aria-pressed={fav}
              onClick={() => protectedWithAuth(() => toggleFavorite(product))}
              position="absolute"
              zIndex={2}
              top="12px"
              insetEnd="12px"
              w="44px"
              h="44px"
              rounded="full"
              bg="white"
              border="1px solid #E7E7EA"
              display="flex"
              alignItems="center"
              justifyContent="center"
              color={fav ? "#DC2626" : "#18181B"}
            >
              <LuHeart size={20} fill={fav ? "#DC2626" : "none"} />
            </Box>
          </Box>
          {images.length > 1 && (
            <>
              <HStack justify="center" gap="6px" mt="4px" aria-hidden>
                {images.map((src, i) => (
                  <Box key={src + i} h="6px" w={i === slide ? "18px" : "6px"} rounded="full" bg={i === slide ? "primary" : "#D4D4D8"} transition="all .2s" />
                ))}
              </HStack>
              <HStack gap="10px" px="16px" mt="14px" overflowX="auto" css={{ scrollbarWidth: "none" }}>
                {images.map((src, i) => (
                  <Box
                    key={src + i}
                    as="button"
                    {...{ type: "button" }}
                    aria-label={`${i + 1}`}
                    onClick={() => swiper?.slideTo(i)}
                    flexShrink={0}
                    w="64px"
                    h="64px"
                    rounded="12px"
                    overflow="hidden"
                    border="2px solid"
                    borderColor={i === slide ? "primary" : "#E7E7EA"}
                    bg="white"
                  >
                    <Image src={src} alt="" w="full" h="full" objectFit="contain" p="4px" />
                  </Box>
                ))}
              </HStack>
            </>
          )}
        </Box>

        {/* info */}
        <VStack align="stretch" gap="12px" bg="white" px="16px" pt="8px" pb="20px">
          <HStack flexWrap="wrap" gap="8px">
            <HStack
              gap="4px"
              px="10px"
              h="26px"
              rounded="full"
              fontSize="12px"
              fontWeight="700"
              bg={product.in_stock ? "#E8F7EE" : "#FEE2E2"}
              color={product.in_stock ? "#16A34A" : "#DC2626"}
            >
              {product.in_stock && <LuCircleCheck size={14} />}
              <Text>{product.in_stock ? t("inStock") : tc("outOfStock")}</Text>
            </HStack>
          </HStack>
          <Text as="h1" fontSize="18px" fontWeight="800" lineHeight="1.45" dir="auto" textAlign="start">
            {product.name}
          </Text>
          {reviews?.meta?.rating_count > 0 && (
            <HStack gap="6px" fontSize="13px">
              <LuStar size={18} color="#FDB604" fill="#FDB604" />
              <Text fontWeight="800">{Number(reviews.meta.rating_avg).toFixed(1)}</Text>
              <Text color="#71717A">{t("ratingCount", { n: reviews.meta.rating_count })}</Text>
            </HStack>
          )}
          <HStack gap="8px" align="baseline" flexWrap="wrap">
            <Text fontSize="26px" fontWeight="800" whiteSpace="nowrap">
              {fmt(price)}{" "}
              <Text as="span" fontSize="13px" fontWeight="700">
                <CurrencySymbol />
              </Text>
            </Text>
            {product.has_discount && (
              <Text as="del" fontSize="13px" color="#A1A1AA">
                {fmt(product.price)}
              </Text>
            )}
            <Text fontSize="12px" color="#71717A">
              / {isTire ? tc("perTire") : tc("perItem")}
            </Text>
          </HStack>
          <HStack gap="10px" bg="#FFF6DB" border="1px solid #FDE68A" rounded="12px" px="12px" py="10px" fontSize="12px" fontWeight="700" color="#5C4300">
            <LuWallet size={20} style={{ flexShrink: 0 }} />
            <Text>
              {t.rich(isTire ? "installmentSet" : "installment", {
                n: installments,
                amount: fmt((price * unitCount) / installments),
                set: SET_SIZE,
                cur: () => <CurrencySymbol />,
              })}
            </Text>
          </HStack>
          <Grid templateColumns={`repeat(${perks.length}, 1fr)`} gap="8px">
            {perks.map((p) => (
              <VStack key={p.label} gap="6px" bg="#F5F5F6" rounded="14px" py="12px" px="6px" textAlign="center">
                {p.icon}
                <Text fontSize="11px" fontWeight="700">
                  {p.label}
                </Text>
              </VStack>
            ))}
          </Grid>
          <HStack gap="8px">
            <Box
              as="button"
              {...{ type: "button", "aria-pressed": inCompare }}
              onClick={() => {
                if (!compare.toggle(product.id)) toast.error(tcmp("full"));
              }}
              flex="1"
              h="44px"
              rounded="14px"
              border="1px solid #0E0E0E"
              bg={inCompare ? "primary" : "white"}
              fontSize="13px"
              fontWeight="800"
            >
              {inCompare ? tc("inCompare") : tc("compare")}
            </Box>
            <Box
              as="button"
              {...{ type: "button", disabled: !product.in_stock || isAdding || isUpdating }}
              onClick={() => buyNow(product, qty)}
              data-testid="buy-now"
              flex="1"
              h="44px"
              rounded="14px"
              bg="#0E0E0E"
              color="white"
              fontSize="13px"
              fontWeight="800"
              _disabled={{ opacity: 0.4, cursor: "not-allowed" }}
            >
              {tc("buyNow")}
            </Box>
          </HStack>
        </VStack>

        <VStack align="stretch" gap="14px" px="16px" py="16px">
          <Card p="16px">
            <ProductInsights product={product} settings={settings} />
          </Card>

          {/* specs */}
          <Card px="16px" py="8px">
            <Text fontSize="16px" fontWeight="800" py="10px">
              {t("specs")}
            </Text>
            {specs
              .filter(([, v]) => v !== undefined && v !== null && v !== "")
              .map(([k, v]) => (
                <HStack key={k} justify="space-between" gap="12px" py="12px" borderTop="1px solid #E7E7EA" fontSize="13px">
                  <Text color="#71717A">{k}</Text>
                  <Text fontWeight="800" dir="auto" textAlign="end">
                    {v}
                  </Text>
                </HStack>
              ))}
          </Card>

          {/* collapsible sections */}
          <Card px="16px">
            <Accordion.Root collapsible multiple defaultValue={["description"]}>
              {[
                {
                  value: "description",
                  title: t("description"),
                  body: (
                    <ProductDescription text={product.description || product.short_description} fontSize="13px" />
                  ),
                },
                {
                  value: "warranty",
                  title: t("warrantyInstall"),
                  body: (
                    <VStack align="stretch" gap="8px" fontSize="13px" color="#3F3F46" lineHeight="1.7">
                      {product.manufacturer_warranty_months > 0 && (
                        <Text>
                          <b>{tv("manufacture'sWarranty")}:</b> {tv("manufacture'sWarrantyDescription")} {product.manufacturer_warranty_months} {tv("months")}
                        </Text>
                      )}
                      <Text>
                        <b>{tv("authorizedWarranty")}:</b> {tv("tireMaxExclusiveMaintenance")}
                      </Text>
                      <Text>{tv("priceIncludesInstallationAndBalancing")}</Text>
                      <Text>{tv("shippingAvailableAllGovernorates")}</Text>
                    </VStack>
                  ),
                },
                {
                  value: "reviews",
                  title: t("reviewsTitle", { n: reviews?.meta?.rating_count ?? 0 }),
                  body: <ProductReviews productId={product.id} reviews={{ reviews: reviews.data, meta: reviews.meta }} />,
                },
              ].map((s, i) => (
                <Accordion.Item key={s.value} value={s.value} borderTop={i ? "1px solid #E7E7EA" : "none"} borderBottom="none">
                  <Accordion.ItemTrigger minH="56px" fontSize="15px" fontWeight="800" color="#18181B" justifyContent="space-between">
                    {s.title}
                    <Accordion.ItemIndicator />
                  </Accordion.ItemTrigger>
                  <Accordion.ItemContent>
                    <Accordion.ItemBody pt="0" pb="16px">
                      {s.body}
                    </Accordion.ItemBody>
                  </Accordion.ItemContent>
                </Accordion.Item>
              ))}
            </Accordion.Root>
          </Card>

          {/* similar products */}
          {related.length > 0 && (
            <Box>
              <HStack justify="space-between" mb="12px">
                <Text fontSize="18px" fontWeight="800" borderStart="4px solid {colors.primary}" ps="8px" lineHeight="1.2">
                  {tm("similar")}
                </Text>
                <Link href={`/store?filter_products_type=${product.type}`}>
                  <Text fontSize="13px" fontWeight="700" color="#71717A" px="4px" py="12px">
                    {tm("seeAll")}
                  </Text>
                </Link>
              </HStack>
              <HStack gap="12px" align="stretch" overflowX="auto" mx="-16px" px="16px" pb="4px" css={{ scrollbarWidth: "none" }}>
                {related.map((p) => (
                  <MobileProductCard key={p.id} product={p} w={{ base: "172px", md: "220px" }} />
                ))}
              </HStack>
            </Box>
          )}
        </VStack>
      </Box>

      {/* sticky add-to-cart bar, above the fixed bottom tab bar */}
      <Box
        position="sticky"
        zIndex={5}
        bottom={`calc(76px + env(safe-area-inset-bottom))`}
        bg="white"
        borderTop="1px solid #E7E7EA"
        boxShadow="0 -6px 20px rgba(0,0,0,.06)"
        data-testid="m-product-bar"
      >
        <HStack maxW="960px" mx="auto" gap="10px" px="16px" py="12px">
          <HStack gap="0" h="52px" border="1px solid #E7E7EA" rounded="14px" bg="#F5F5F6" flexShrink={0} role="group" aria-label={tc("quantity")}>
            <Box as="button" {...{ type: "button", disabled: qty <= 1 }} aria-label={tc("decrease")} onClick={() => setQty((q) => Math.max(1, q - 1))} w="44px" h="full" display="flex" alignItems="center" justifyContent="center" _disabled={{ color: "#A1A1AA" }}>
              <LuMinus size={18} />
            </Box>
            <Text minW="28px" textAlign="center" fontWeight="800" fontSize="16px" aria-live="polite">
              {qty}
            </Text>
            <Box as="button" {...{ type: "button", disabled: qty >= maxQty }} aria-label={tc("increase")} onClick={() => setQty((q) => Math.min(maxQty, q + 1))} w="44px" h="full" display="flex" alignItems="center" justifyContent="center" _disabled={{ color: "#A1A1AA" }}>
              <LuPlus size={18} />
            </Box>
          </HStack>
          <Box
            as="button"
            {...{ type: "button", disabled: !product.in_stock || isAdding }}
            aria-busy={isAdding}
            onClick={() => addItem(product, qty)}
            data-testid="m-product-add"
            flex="1"
            h="52px"
            rounded="14px"
            bg="primary"
            color="#0E0E0E"
            fontSize="15px"
            fontWeight="800"
            display="flex"
            alignItems="center"
            justifyContent="center"
            gap="8px"
            _disabled={{ bg: "#E4E4E7", color: "#A1A1AA", cursor: "not-allowed" }}
          >
            <LuShoppingCart size={20} />
            <Box as="span" display="flex" flexDirection="column" alignItems="start" lineHeight="1.15" whiteSpace="nowrap">
              {product.in_stock ? tm("addToCart") : tc("outOfStock")}
              {/* audit M-02: the price stays visible while the bar covers the page */}
              {product.in_stock && (
                <Text as="span" fontSize="12px" fontWeight="700" opacity={0.8} data-testid="m-product-bar-price">
                  {fmt(product.effective_price * qty)} <CurrencySymbol fontSize="10px" />
                </Text>
              )}
            </Box>
          </Box>
          {/* WhatsApp lives in the bar on this page instead of a floating bubble over the content */}
          {settings?.whatsapp_button_enabled && settings.whatsapp_url && (
            <Box asChild flexShrink={0} w="52px" h="52px" rounded="14px" bg="#25D366" color="white" display="flex" alignItems="center" justifyContent="center">
              <a href={settings.whatsapp_url} target="_blank" rel="noopener noreferrer" aria-label="WhatsApp" data-testid="m-product-bar-whatsapp">
                <FaWhatsapp size={26} />
              </a>
            </Box>
          )}
        </HStack>
      </Box>
    </Box>
  );
};

export default MobileProductView;
