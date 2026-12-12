import MobileProductCard from "@/components/mobile/MobileProductCard";
import TabsFilterBy from "@/components/shared/TabsFilterBy";
import InstallmentCalculator from "@/components/pages/home/InstallmentCalculator";
import { getInstallments } from "@/components/pages/home/InstallmentBanner";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { Link } from "@/i18n/navigation";
import { IHomeResponse, IProduct } from "@/types";
import { Box, Grid, Heading, HStack, Image, Span, Text } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import React from "react";
import {
  LuArrowLeft,
  LuArrowRight,
  LuBadgePercent,
  LuBatteryCharging,
  LuCreditCard,
  LuLifeBuoy,
  LuPlay,
  LuSearch,
  LuSparkles,
  LuTruck,
  LuWrench,
} from "react-icons/lu";
import Carousel from "./Carousel";
import MobileOffersGrid from "./MobileOffersGrid";
import MobileBooking from "./MobileBooking";
import MobileServices from "./MobileServices";
import MobileWhy from "./MobileWhy";
import MobileContact from "./MobileContact";
import { Inner, Rail, SectionHead } from "./ui";

/**
 * Mobile + tablet home (< lg), design board M01 "Mobile Redesign 2026".
 * Desktop never renders this (hideFrom="lg"); it keeps the original sections.
 */
const MobileHome = async ({ data, settings }: { data: IHomeResponse; settings: PublicSettings | null }) => {
  const locale = await getLocale();
  const rtl = locale === "ar";
  const th = await getTranslations("home");
  const tm = await getTranslations("mobile");
  const tmh = await getTranslations("mobileHome");
  const tn = await getTranslations("newHome");
  const installments = await getInstallments();
  const Arrow = rtl ? LuArrowLeft : LuArrowRight;
  const hot = (data.hot_offers ?? []).filter((p) => p.has_discount || p.is_flash_sale);

  return (
    <Box hideFrom="lg" data-testid="mobile-home" color="#18181B">
      {/* hero */}
      <Box position="relative" bg="#0E0E0E" color="white" overflow="hidden" pt="56px" pb={{ base: "64px", md: "88px" }} minH={{ base: "400px", md: "420px" }}>
        <Box position="absolute" inset="0" bgImage="url(/images/hero-clean.jpg)" bgSize="cover" bgPos="center">
          {settings?.hero_media_type === "video" && (settings.hero_video || (settings.hero_video_url && /\.(mp4|webm)(\?|$)/i.test(settings.hero_video_url))) ? (
            <video src={settings.hero_video || settings.hero_video_url || undefined} poster={settings.hero_poster ?? undefined} autoPlay muted loop playsInline style={{ position: "absolute", inset: 0, width: "100%", height: "100%", objectFit: "cover" }} />
          ) : settings?.hero_image ? (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={settings.hero_image} alt={settings.site_name ?? "TireMax"} style={{ position: "absolute", inset: 0, width: "100%", height: "100%", objectFit: "cover" }} />
          ) : null}
          <Box hideFrom="md" position="absolute" inset="0" bgGradient="to-b" gradientFrom="rgba(14,14,14,.15)" gradientVia="rgba(14,14,14,.55)" gradientTo="#0E0E0E" />
          <Box hideBelow="md" position="absolute" inset="0" bgGradient={rtl ? "to-l" : "to-r"} gradientFrom="rgba(14,14,14,.9)" gradientVia="rgba(14,14,14,.45)" gradientTo="rgba(14,14,14,.1)" />
        </Box>
        <Inner position="relative" pt={{ base: "90px", md: "40px" }}>
          <Box maxW={{ md: "420px" }}>
          <HStack display="inline-flex" gap="6px" bg="rgba(255,255,255,.12)" border="1px solid rgba(255,255,255,.18)" rounded="full" h="30px" px="10px" fontSize="12px" fontWeight="700" mb="14px">
            <Box color="primary"><LuSparkles size={16} /></Box>
            {tm("deliveryEverywhere")}
          </HStack>
          <Heading as="h1" fontSize={{ base: "32px", md: "40px" }} lineHeight="1.25" fontWeight="800" mb="10px">
            {th("controlStartsWith")}
            <Span display="block" color="primary">{th("theRightTire")}</Span>
          </Heading>
          <Text fontSize="14px" color="#D4D4D8" mb="20px">{tmh("heroSub")}</Text>
          <Grid templateColumns="1fr 1fr" gap="10px">
            <Link href="/store">
              <HStack justify="center" gap="8px" h="52px" rounded="14px" bg="primary" color="black" fontWeight="800" fontSize="14px" px="8px" textAlign="center" lineHeight="1.2">
                {th("chooseYourTireNow")}
                <Arrow size={18} />
              </HStack>
            </Link>
            <Link href="https://www.facebook.com/share/r/1JqGzYrFZD/" target="_blank">
              <HStack justify="center" gap="8px" h="52px" rounded="14px" bg="rgba(255,255,255,.08)" border="1px solid rgba(255,255,255,.25)" fontWeight="700" fontSize="14px" px="8px" textAlign="center" lineHeight="1.2">
                {th("watchVideo")}
                <LuPlay size={18} />
              </HStack>
            </Link>
          </Grid>
          </Box>
        </Inner>
      </Box>

      {/* tire finder card, overlapping the hero */}
      <Box bg="#0E0E0E" pb="24px">
        <Inner mt="-40px" position="relative">
          <Box bg="white" rounded="16px" p="16px" boxShadow="0 12px 32px rgba(0,0,0,.25)">
            <HStack gap="10px" mb="14px">
              <Box w="36px" h="36px" rounded="full" bg="#FFF6DB" color="#18181B" display="flex" alignItems="center" justifyContent="center">
                <LuSearch size={18} />
              </Box>
              <Heading as="h2" fontSize={{ base: "17px", md: "20px" }} fontWeight="800">{tm("findYourTire")}</Heading>
            </HStack>
            <TabsFilterBy
              showButton
              tabsRootProps={{ bg: "white", rounded: "0", overflow: "visible", css: finderCss }}
              triggerListProps={{ bg: "#F5F5F6", borderTop: "none", rounded: "14px", p: "4px", gap: "4px" }}
              tabsContentProps={{ p: "0", pt: "14px" }}
            />
          </Box>
        </Inner>
      </Box>

      {/* light sheet */}
      <Box bg="#F5F5F6" roundedTop="28px" mt="-8px" position="relative" pt="20px" pb="28px">
        <Inner>
          <Grid templateColumns="repeat(4, minmax(0,1fr))" gap={{ base: "10px", md: "12px" }} mb="20px">
            {[
              { href: "/store?filter_products_type=tire", label: tm("tires"), Icon: LuLifeBuoy },
              { href: "/store?filter_products_type=battery", label: tm("batteries"), Icon: LuBatteryCharging },
              { href: "/services", label: tm("services"), Icon: LuWrench },
              { href: "/offers", label: tmh("offers"), Icon: LuBadgePercent, red: true },
            ].map(({ href, label, Icon, red }) => (
              <Link key={href} href={href}>
                <Box bg="white" border="1px solid #E7E7EA" rounded="16px" py="12px" px={{ md: "14px" }} display="flex" flexDirection={{ base: "column", md: "row" }} alignItems="center" justifyContent={{ md: "center" }} gap={{ base: "8px", md: "12px" }}>
                  <Box w="44px" h="44px" rounded="full" bg={red ? "#DC2626" : "#FFF6DB"} color={red ? "white" : "#18181B"} display="flex" alignItems="center" justifyContent="center">
                    <Icon size={22} />
                  </Box>
                  <Text fontSize={{ base: "12px", md: "15px" }} fontWeight="700">{label}</Text>
                </Box>
              </Link>
            ))}
          </Grid>
        </Inner>

        <Box mb="24px">
          <Carousel
            slides={[
              <Promo key="1" href="/services" title={tm("freeInstall")} desc={tmh("promoInstallDesc")} img="/images/tire-placeholder.jpg" />,
              <Promo key="2" href="/store" title={tmh("promoDeliveryTitle")} desc={tm("deliveryEverywhere")} Icon={LuTruck} />,
              ...(installments?.enabled
                ? [<Promo key="3" href="#installments" title={tn("installTitle")} desc={tmh("promoInstallmentDesc")} Icon={LuCreditCard} />]
                : []),
            ]}
          />
        </Box>

        <ProductRail title={th("recommendedTiresForYou")} href="/store?filter_products_type=tire" more={tm("seeAll")} rtl={rtl} items={data.featured} />

        {!!hot.length && (
          <Inner mb="28px" data-testid="m-hot-offers">
            <SectionHead title={tn("hotOffers")} href="/store?filter_products_badge=special_offer" more={tm("seeAll")} rtl={rtl} />
            <MobileOffersGrid items={hot} />
            <Link href="/store?filter_products_badge=special_offer">
              <HStack justify="center" gap="8px" mt="14px" h="52px" rounded="14px" bg="white" border="1px solid #E7E7EA" fontWeight="800" fontSize="15px">
                {tmh("allOffers")}
                <Arrow size={18} />
              </HStack>
            </Link>
          </Inner>
        )}

        <ProductRail title={th("recommendedOffersForYou")} href="/store?filter_products_badge=special_offer" more={tm("seeAll")} rtl={rtl} items={data.offers} />
        <ProductRail title={tn("bestSellers")} href="/store" more={tm("seeAll")} rtl={rtl} items={data.top_sellers} />

        {installments?.enabled && !!installments.months.length && (
          <Inner mb="28px" id="installments" scrollMarginTop="80px">
            <Box bg="#0E0E0E" color="white" rounded="16px" p="16px" data-testid="m-installment">
              <HStack gap="10px" mb="6px" align="start">
                <Box w="36px" h="36px" flexShrink={0} rounded="10px" bg="primary" color="black" display="flex" alignItems="center" justifyContent="center">
                  <LuCreditCard size={18} />
                </Box>
                <Box>
                  <Heading as="h2" fontSize="17px" fontWeight="800">{tn("installTitle")}</Heading>
                  <Text fontSize="13px" color="#A1A1AA" mt="2px">{tn("installDesc", { months: installments.months.join(" / ") })}</Text>
                </Box>
              </HStack>
              <Box mt="12px" css={{ "& > div": { maxWidth: "none" } }}>
                <InstallmentCalculator months={installments.months} minDownPercent={installments.min_down_percent} />
              </Box>
            </Box>
          </Inner>
        )}

        {!!data.brands?.length && (
          <Inner>
            <SectionHead title={tn("brandsTitle")} href="/store" more={tm("seeAll")} rtl={rtl} />
            <Grid templateColumns={{ base: "repeat(4, minmax(0,1fr))", md: "repeat(6, minmax(0,1fr))" }} gap="8px">
              {data.brands.map((b) => (
                <Link key={b.id} href={`/store?filter_products_brand_id=${b.id}`} aria-label={b.name}>
                  <Box h="52px" bg="white" border="1px solid #E7E7EA" rounded="14px" display="flex" alignItems="center" justifyContent="center" p="6px">
                    {b.logo ? (
                      <Image src={b.logo} alt={b.name} maxH="full" maxW="full" objectFit="contain" />
                    ) : (
                      <Text fontSize="12px" fontWeight="700" textAlign="center" lineClamp={1}>{b.name}</Text>
                    )}
                  </Box>
                </Link>
              ))}
            </Grid>
          </Inner>
        )}
      </Box>

      <MobileBooking />
      <MobileServices settings={settings} />
      <MobileContact settings={settings} />
      <MobileWhy settings={settings} />
    </Box>
  );
};

export default MobileHome;

// restyles the shared size/vehicle finder into the M01 card: grey segmented control,
// two fields per row (the third full width) and a full-width search button
const finderCss = {
  "& [role=tab]": { bg: "transparent", rounded: "10px", h: "40px", py: "0", color: "#71717A", fontWeight: "700", fontSize: "13px" },
  "& [role=tab][aria-selected=true]": { bg: "primary", color: "black" },
  "& [role=tabpanel] > div": { columnGap: "12px", rowGap: "12px" },
  "& [role=tabpanel] > div > .chakra-field__root": { flex: "1 1 calc(50% - 6px)", minWidth: 0 },
  "& [role=tabpanel] > div > .chakra-field__root:nth-of-type(3)": { flexBasis: "100%" },
  "& .chakra-select__root": { minWidth: 0 },
  "& .chakra-field__label": { fontSize: "12px", color: "#71717A", fontWeight: "700" },
  // leave room for the clear + chevron icons so placeholders never run under them
  "& .chakra-select__trigger": { h: "48px", bg: "#F5F5F6", borderColor: "#E7E7EA", rounded: "12px", pe: "60px" },
  "& .chakra-select__valueText": { fontSize: "13px", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" },
  "& [role=tabpanel] > div > a": { flexBasis: "100%" },
  "& [role=tabpanel] > div > a button": { w: "full", h: "52px", rounded: "14px", fontSize: "15px", fontWeight: "800", color: "black" },
  // tablet (T01): segmented control moves up into the card header, selects + button share one row
  "@media screen and (min-width: 48rem)": {
    position: "relative",
    "& [role=tablist]": { position: "absolute", top: "-50px", insetInlineEnd: 0, w: "340px" },
    "& [role=tab]": { whiteSpace: "nowrap" },
    "& [role=tabpanel]": { pt: "0" },
    "& [role=tabpanel] > div > .chakra-field__root, & [role=tabpanel] > div > .chakra-field__root:nth-of-type(3)": { flex: "1 1 0", minWidth: "120px" },
    // three selects share one row; the search button gets its own full-width row so placeholders aren't cut
    "& [role=tabpanel] > div > a": { flexBasis: "100%" },
    "& [role=tabpanel] > div > a button": { h: "48px" },
    "& .chakra-select__trigger": { pe: "56px" },
  },
};

const Promo = ({
  href,
  title,
  desc,
  img,
  Icon,
}: {
  href: string;
  title: string;
  desc: string;
  img?: string;
  Icon?: React.ElementType;
}) => (
  <Link href={href} style={{ display: "block", width: "100%" }}>
    <HStack bg="primary" color="black" rounded="16px" p="10px" gap="12px" h="96px">
      <Box flex="1" minW="0" px="6px">
        <Text fontSize="20px" fontWeight="800" lineHeight="1.2">{title}</Text>
        <Text fontSize="12px" fontWeight="700" mt="4px" lineClamp={2}>{desc}</Text>
      </Box>
      <Box w="88px" h="76px" flexShrink={0} rounded="12px" bg="white" overflow="hidden" display="flex" alignItems="center" justifyContent="center">
        {img ? <Image src={img} alt="" w="full" h="full" objectFit="cover" /> : Icon ? <Icon size={36} /> : null}
      </Box>
    </HStack>
  </Link>
);

const ProductRail = ({
  title,
  href,
  more,
  rtl,
  items,
}: {
  title: string;
  href: string;
  more: string;
  rtl: boolean;
  items?: IProduct[];
}) =>
  items?.length ? (
    <Box mb="28px">
      <Inner>
        <SectionHead title={title} href={href} more={more} rtl={rtl} />
      </Inner>
      <Rail>
        {items.map((p) => (
          <MobileProductCard key={p.id} product={p} w={{ base: "164px", md: "171px" }} />
        ))}
      </Rail>
    </Box>
  ) : null;
