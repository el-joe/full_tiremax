"use client";
/**
 * Mobile + tablet (< lg / 1024px) app shell from Penpot page "Mobile Redesign 2026":
 * sticky dark header, side menu drawer and a fixed bottom tab bar.
 * Desktop (lg+) never renders any of this: every root uses hideFrom="lg".
 */
import { Box, Drawer, HStack, Image, Portal, Text, VStack } from "@chakra-ui/react";
import React, { useState } from "react";
import { Link, usePathname, useRouter } from "@/i18n/navigation";
import { useLocale, useTranslations } from "next-intl";
import useToggleLang from "@/hooks/useToggleLang";
import { useCartContext } from "@/providers/CartProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import HeaderSearch from "@/components/layout/HeaderSearch";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { FaWhatsapp } from "react-icons/fa";
import {
  LuArrowLeft,
  LuArrowRight,
  LuBadgePercent,
  LuBell,
  LuBuilding,
  LuChevronLeft,
  LuChevronRight,
  LuFileText,
  LuGlobe,
  LuHeart,
  LuHouse,
  LuMenu,
  LuPackageSearch,
  LuPhone,
  LuScale,
  LuSearch,
  LuShoppingCart,
  LuStore,
  LuTag,
  LuUser,
  LuWrench,
  LuX,
} from "react-icons/lu";

export const MOBILE_NAV_H = 76; // bottom bar height without the safe area

const CountBadge = ({ n, red }: { n: number; red?: boolean }) =>
  n > 0 ? (
    <Box
      position="absolute"
      top="-6px"
      insetEnd="-8px"
      bg={red ? "#DC2626" : "primary"}
      color={red ? "white" : "black"}
      fontSize="10px"
      fontWeight="800"
      lineHeight={1}
      minW="18px"
      h="18px"
      px="4px"
      rounded="full"
      display="flex"
      alignItems="center"
      justifyContent="center"
    >
      {n > 99 ? "99+" : n}
    </Box>
  ) : null;

export const RoundIconButton = ({
  label,
  children,
  ...rest
}: React.ComponentProps<typeof Box> & { label: string }) => (
  <Box
    as="button"
    aria-label={label}
    w="40px"
    h="40px"
    rounded="full"
    bg="#1C1C1E"
    color="white"
    fontSize="20px"
    display="flex"
    alignItems="center"
    justifyContent="center"
    flexShrink={0}
    position="relative"
    _active={{ transform: "scale(.94)" }}
    {...{ type: "button" }}
    {...rest}
  >
    {children}
  </Box>
);

/** Pages that show a back arrow + title instead of the logo (Penpot M04–M06). */
const BACK_TITLES: { test: (p: string) => boolean; key: string }[] = [
  { test: (p) => /^\/store\/[^/]+$/.test(p), key: "productDetails" },
  { test: (p) => p === "/cart", key: "cart" },
  { test: (p) => p.startsWith("/checkout"), key: "checkout" },
];

export const MobileHeader = ({ settings }: { settings: PublicSettings | null }) => {
  const t = useTranslations("header");
  const tm = useTranslations("mobile");
  const pathname = usePathname();
  const router = useRouter();
  const toggleLang = useToggleLang();
  const rtl = useLocale() === "ar";
  const [menuOpen, setMenuOpen] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);
  const back = BACK_TITLES.find((b) => b.test(pathname));

  return (
    <Box as="header" hideFrom="lg" position="sticky" top="0" zIndex={30} bg="black" color="white" data-testid="mobile-header">
      <HStack h="64px" px="16px" justify="space-between" gap="10px" maxW="960px" mx="auto">
        <HStack gap="10px" minW="0">
          {back ? (
            <>
              <RoundIconButton label={t("close")} onClick={() => router.back()}>
                {rtl ? <LuArrowRight /> : <LuArrowLeft />}
              </RoundIconButton>
              <Text fontSize="17px" fontWeight="700" truncate>
                {tm(back.key)}
              </Text>
            </>
          ) : (
            <>
              <RoundIconButton label={t("menu")} onClick={() => setMenuOpen(true)} data-testid="mobile-menu-btn">
                <LuMenu />
              </RoundIconButton>
              <Link href="/" aria-label="TireMax">
                <Image src="/images/logo.svg" alt="TireMax" h="40px" w="auto" rounded="6px" />
              </Link>
            </>
          )}
        </HStack>
        <HStack gap="8px">
          {!back && (
            <HStack as="button" onClick={toggleLang} aria-label={t("toggleLang")} h="40px" px="12px" gap="4px" rounded="full" bg="#1C1C1E" fontWeight="700" fontSize="13px">
              <LuGlobe size={16} />
              {t("locale")}
            </HStack>
          )}
          <RoundIconButton label={t("search")} onClick={() => setSearchOpen((v) => !v)} aria-expanded={searchOpen}>
            {searchOpen ? <LuX /> : <LuSearch />}
          </RoundIconButton>
          {back && (
            <RoundIconButton label={t("menu")} onClick={() => setMenuOpen(true)}>
              <LuMenu />
            </RoundIconButton>
          )}
        </HStack>
      </HStack>
      {searchOpen && (
        <Box px="16px" pb="12px" color="black" maxW="960px" mx="auto" onClick={(e) => (e.target as HTMLElement).closest("a,button[type=submit]") && setSearchOpen(false)}>
          <HeaderSearch />
        </Box>
      )}
      <MobileMenu open={menuOpen} onOpenChange={setMenuOpen} settings={settings} />
    </Box>
  );
};

const MENU = [
  { href: "/", key: "home", ns: "header", icon: LuHouse },
  { href: "/store", key: "store", ns: "header", icon: LuStore },
  { href: "/offers", key: "offers", ns: "header", icon: LuBadgePercent },
  { href: "/services", key: "services", ns: "header", icon: LuWrench },
  { href: "/services/reservation", key: "installCenters", ns: "header", icon: LuBuilding },
  { href: "/store", key: "brands", ns: "header", icon: LuTag },
  { href: "/compare", key: "compare", ns: "header", icon: LuScale },
  { href: "/favorites", key: "favorites", ns: "header", icon: LuHeart },
  { href: "/notifications", key: "notifications", ns: "header", icon: LuBell },
  { href: "/track-order", key: "trackOrder", ns: "mobile", icon: LuPackageSearch },
  { href: "/articles", key: "articles", ns: "mobile", icon: LuFileText },
  { href: "/about-us", key: "aboutUs", ns: "header", icon: LuBuilding },
  { href: "/contact", key: "contactUs", ns: "header", icon: LuPhone },
] as const;

const MobileMenu = ({ open, onOpenChange, settings }: { open: boolean; onOpenChange: (o: boolean) => void; settings: PublicSettings | null }) => {
  const t = useTranslations("header");
  const tm = useTranslations("mobile");
  const locale = useLocale();
  const rtl = locale === "ar";
  const pathname = usePathname();
  const router = useRouter();
  const toggleLang = useToggleLang();
  const { isLogged, protectedWithAuth } = useAuthContext();
  const close = () => onOpenChange(false);
  const tr = (ns: string, key: string) => (ns === "mobile" ? tm(key) : t(key));
  const phone = settings?.site_phone;

  return (
    <Drawer.Root open={open} onOpenChange={(e) => onOpenChange(e.open)} placement={rtl ? "end" : "start"}>
      <Portal>
        <Drawer.Backdrop />
        <Drawer.Positioner>
          <Drawer.Content bg="black" color="white" maxW="320px" dir={rtl ? "rtl" : "ltr"} roundedStart={rtl ? "24px" : 0} roundedEnd={rtl ? 0 : "24px"} data-testid="mobile-menu">
            <Drawer.Header display="flex" justifyContent="space-between" alignItems="center" px="16px" pt="16px" pb="8px">
              <Image src="/images/logo.svg" alt="TireMax" h="40px" w="auto" rounded="6px" />
              <Drawer.CloseTrigger asChild position="static">
                <RoundIconButton label={t("close")}>
                  <LuX />
                </RoundIconButton>
              </Drawer.CloseTrigger>
            </Drawer.Header>
            <Drawer.Body px="16px" py="8px" onClick={(e) => (e.target as HTMLElement).closest("a") && close()}>
              <HStack bg="#1C1C1E" border="1px solid #2A2A2D" rounded="16px" p="14px" gap="12px" mb="16px">
                <Box w="44px" h="44px" rounded="full" bg="primary" color="black" display="flex" alignItems="center" justifyContent="center" fontSize="22px" flexShrink={0}>
                  <LuUser />
                </Box>
                <Box flex="1" minW="0">
                  <Text fontWeight="800" fontSize="14px">{isLogged ? t("profile") : tm("welcome")}</Text>
                  {!isLogged && <Text fontSize="12px" color="#A1A1AA">{tm("loginHint")}</Text>}
                </Box>
                <Box
                  as="button"
                  {...{ type: "button" }}
                  bg="primary"
                  color="black"
                  fontWeight="800"
                  fontSize="12px"
                  h="34px"
                  px="12px"
                  rounded="10px"
                  onClick={() => {
                    close();
                    protectedWithAuth(() => router.push("/profile"));
                  }}
                >
                  {isLogged ? t("profile") : tm("login")}
                </Box>
              </HStack>
              <VStack align="stretch" gap="2px">
                {MENU.map((m) => {
                  const active = m.href === pathname && m.key !== "brands";
                  const Icon = m.icon;
                  return (
                    <Link key={m.key} href={m.href}>
                      <HStack h="46px" px="12px" rounded="12px" gap="12px" bg={active ? "primary" : "transparent"} color={active ? "black" : "#E4E4E7"} fontWeight={active ? "800" : "700"} fontSize="14px" _hover={{ bg: active ? "primary" : "#1C1C1E" }}>
                        <Icon size={20} />
                        <Text flex="1">{tr(m.ns, m.key)}</Text>
                        <Box color={active ? "black" : "#52525B"}>{rtl ? <LuChevronLeft size={16} /> : <LuChevronRight size={16} />}</Box>
                      </HStack>
                    </Link>
                  );
                })}
              </VStack>
            </Drawer.Body>
            <Drawer.Footer flexDirection="column" alignItems="stretch" gap="14px" px="16px" pb="24px" borderTop="1px solid #2A2A2D">
              <HStack justify="space-between">
                <HStack gap="10px" color="#E4E4E7" fontWeight="700" fontSize="14px">
                  <LuGlobe size={20} />
                  <Text>{tm("language")}</Text>
                </HStack>
                <HStack bg="#1C1C1E" rounded="10px" p="3px" gap="3px">
                  {(["ar", "en"] as const).map((l) => (
                    <Box
                      key={l}
                      as="button"
                      {...{ type: "button" }}
                      h="28px"
                      px="12px"
                      rounded="8px"
                      fontSize="12px"
                      fontWeight="800"
                      bg={locale === l ? "primary" : "transparent"}
                      color={locale === l ? "black" : "#A1A1AA"}
                      onClick={() => locale !== l && toggleLang()}
                    >
                      {l === "ar" ? "عربي" : "EN"}
                    </Box>
                  ))}
                </HStack>
              </HStack>
              <HStack gap="10px">
                {settings?.whatsapp_url && (
                  <HStack as="a" {...{ href: settings.whatsapp_url, target: "_blank", rel: "noopener noreferrer" }} flex="1" h="44px" rounded="14px" bg="#25D366" color="white" justify="center" gap="8px" fontWeight="800" fontSize="14px">
                    <FaWhatsapp size={18} /> {tm("whatsapp")}
                  </HStack>
                )}
                {phone && (
                  <HStack as="a" {...{ href: `tel:${phone}` }} flex="1" h="44px" rounded="14px" bg="#1C1C1E" color="white" justify="center" gap="8px" fontWeight="800" fontSize="14px">
                    <LuPhone size={18} /> {tm("call")}
                  </HStack>
                )}
              </HStack>
            </Drawer.Footer>
          </Drawer.Content>
        </Drawer.Positioner>
      </Portal>
    </Drawer.Root>
  );
};

const TABS = [
  { href: "/", key: "home", icon: LuHouse, match: (p: string) => p === "/" },
  { href: "/store", key: "store", icon: LuStore, match: (p: string) => p.startsWith("/store") || p.startsWith("/offers") },
  { href: "/services", key: "services", icon: LuWrench, match: (p: string) => p.startsWith("/services") },
  { href: "/cart", key: "cart", icon: LuShoppingCart, match: (p: string) => p.startsWith("/cart") || p.startsWith("/checkout") },
  { href: "/profile", key: "account", icon: LuUser, match: (p: string) => p.startsWith("/profile") },
] as const;

export const BottomNav = () => {
  const t = useTranslations("mobile");
  const pathname = usePathname();
  const router = useRouter();
  const { totalQuantity } = useCartContext();
  const { protectedWithAuth } = useAuthContext();

  return (
    <>
      {/* spacer so page content and the footer are never hidden behind the fixed bar */}
      <Box hideFrom="lg" h={`calc(${MOBILE_NAV_H}px + env(safe-area-inset-bottom))`} bg="black" />
      <Box
        as="nav"
        hideFrom="lg"
        position="fixed"
        bottom="0"
        insetX="0"
        zIndex={25}
        bg="white"
        borderTop="1px solid #E7E7EA"
        boxShadow="0 -4px 16px rgba(14,14,14,.06)"
        pb="env(safe-area-inset-bottom)"
        data-testid="bottom-nav"
      >
        <HStack h={`${MOBILE_NAV_H}px`} justify="space-around" maxW="720px" mx="auto" px="8px">
          {TABS.map((tab) => {
            const on = tab.match(pathname);
            const Icon = tab.icon;
            const inner = (
              <VStack gap="4px" w="68px">
                <Box position="relative" w="52px" h="30px" rounded="full" bg={on ? "primary" : "transparent"} color={on ? "black" : "#71717A"} display="flex" alignItems="center" justifyContent="center" transition="background-color .2s">
                  <Icon size={22} strokeWidth={on ? 2.2 : 1.8} />
                  {tab.key === "cart" && <CountBadge n={totalQuantity} red />}
                </Box>
                <Text fontSize="11px" fontWeight={on ? "700" : "400"} color={on ? "#18181B" : "#71717A"}>
                  {t(tab.key)}
                </Text>
              </VStack>
            );
            return tab.key === "account" ? (
              <Box key={tab.key} as="button" {...{ type: "button" }} aria-current={on ? "page" : undefined} onClick={() => protectedWithAuth(() => router.push("/profile"))}>
                {inner}
              </Box>
            ) : (
              <Link key={tab.key} href={tab.href} aria-current={on ? "page" : undefined}>
                {inner}
              </Link>
            );
          })}
        </HStack>
      </Box>
    </>
  );
};
