"use client";
import {
  Box,
  Container,
  Drawer,
  Flex,
  HStack,
  Image,
  Portal,
  SimpleGrid,
  Text,
  VStack,
} from "@chakra-ui/react";
import React, { useState } from "react";
import Logo from "../shared/Logo";
import { Link, usePathname, useRouter } from "@/i18n/navigation";
import { useLocale, useTranslations } from "next-intl";
import useToggleLang from "@/hooks/useToggleLang";
import { useNotifications } from "@/hooks/useNotifications";
import { useCartContext } from "@/providers/CartProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import CurrencySymbol from "../ui/CurrencySymbol";
import HeaderSearch from "./HeaderSearch";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import type { IBrand } from "@/types";
import {
  LuBell,
  LuChevronDown,
  LuGlobe,
  LuHeart,
  LuMail,
  LuMenu,
  LuPhone,
  LuSearch,
  LuShoppingCart,
  LuTruck,
  LuUser,
  LuX,
} from "react-icons/lu";
import { FaFacebookF, FaInstagram, FaSnapchat, FaTiktok, FaYoutube } from "react-icons/fa6";

const SOCIAL_ICONS: Record<string, React.ElementType> = {
  instagram: FaInstagram,
  facebook: FaFacebookF,
  tiktok: FaTiktok,
  snapchat: FaSnapchat,
  youtube: FaYoutube,
};

const NAV = [
  { href: "/offers", key: "offers" },
  { href: "/store", key: "store" },
  { href: "/services", key: "services" },
  { href: "/services/reservation", key: "installCenters" },
  { href: "/compare", key: "compare" },
  { href: "/articles", key: "articles" }, // chat 2026-12-13: articles had no entry point on desktop
  { href: "/about-us", key: "aboutUs" },
  { href: "/contact", key: "contactUs" },
] as const;

export const brandHref = (b: IBrand) => `/store?filter_products_brand_id=${b.id}`;

type Props = { settings: PublicSettings | null; brands: IBrand[] };

const Header = ({ settings, brands }: Props) => {
  const t = useTranslations("header");
  const pathname = usePathname();
  const toggleLang = useToggleLang();
  const { unreadCount } = useNotifications();
  const { cart, totalQuantity } = useCartContext();
  const { isLogged, protectedWithAuth } = useAuthContext();
  const router = useRouter();
  const locale = useLocale();
  const [menuOpen, setMenuOpen] = useState(false);
  const [searchOpen, setSearchOpen] = useState(false);

  const social = Object.entries(settings?.social ?? {}).filter(([k, v]) => v && SOCIAL_ICONS[k]);
  const openAccount = () => protectedWithAuth(() => router.push("/profile"));

  return (
    <Box as="header" hideBelow="lg">
      {/* ── top info bar (tablet+) ── */}
      <Box bg="#161616" color="#D4D4D8" fontSize="13px" display={{ base: "none", md: "block" }} data-testid="top-bar">
        <Container>
          <Flex h="40px" align="center" justify="space-between" gap="24px">
            <HStack gap="28px">
              {settings?.site_email && (
                <HStack as="a" gap="8px" {...{ href: `mailto:${settings.site_email}` }} _hover={{ color: "primary" }}>
                  <Box color="primary"><LuMail /></Box>
                  <Text>{settings.site_email}</Text>
                </HStack>
              )}
              {settings?.site_phone && (
                <HStack as="a" gap="8px" {...{ href: `tel:${settings.site_phone}` }} _hover={{ color: "primary" }}>
                  <Box color="primary"><LuPhone /></Box>
                  <Text dir="ltr">{settings.site_phone}</Text>
                </HStack>
              )}
              <HStack gap="8px" display={{ base: "none", lg: "flex" }} color="#A1A1AA">
                <Box color="primary"><LuTruck /></Box>
                <Text>{t("deliveryAll")}</Text>
              </HStack>
            </HStack>
            <HStack gap="16px">
              {social.map(([k, url]) => {
                const I = SOCIAL_ICONS[k];
                return (
                  <Box as="a" key={k} {...{ href: url!, target: "_blank", rel: "noopener noreferrer" }} aria-label={k} _hover={{ color: "primary" }}>
                    <I />
                  </Box>
                );
              })}
              <HStack as="button" onClick={toggleLang} gap="6px" bg="#262626" px="10px" h="24px" rounded="full" fontWeight="bold" color="white" aria-label={t("toggleLang")}>
                <Box color="primary"><LuGlobe /></Box>
                {t("locale")}
              </HStack>
            </HStack>
          </Flex>
        </Container>
      </Box>

      {/* ── main nav ── */}
      <Box bg="black" color="white" position="relative" data-testid="main-nav">
        <Container>
          <Flex h={{ base: "64px", md: "84px" }} align="center" gap={{ base: "8px", xl: "24px" }}>
            {/* menu button (below xl) */}
            <NavIconButton display={{ base: "flex", xl: "none" }} label={t("menu")} onClick={() => setMenuOpen(true)}>
              <LuMenu />
            </NavIconButton>
            <Logo />

            {/* desktop links */}
            <HStack as="nav" gap={{ xl: "18px", "2xl": "26px" }} display={{ base: "none", xl: "flex" }} fontWeight="bold" fontSize={{ xl: "14px", "2xl": "15px" }} flexShrink={0}>
              {/* brands mega menu: hover or keyboard focus opens it */}
              <Box css={{ "&:hover > .mega, &:focus-within > .mega": { display: "block" } }}>
                <HStack as="button" gap="4px" color="primary" h="84px" aria-haspopup="true">
                  {t("brands")} <LuChevronDown />
                </HStack>
                <Box className="mega" display="none" position="absolute" insetX="0" top="100%" zIndex={20} bg="white" color="black" shadow="2xl" data-testid="brands-menu">
                  <Container py="28px">
                    <HStack justify="space-between" mb="20px">
                      <Text fontSize="20px" fontWeight="800">{t("shopByBrand")}</Text>
                      <Link href="/store">
                        <Text as="span" display="inline-block" bg="black" color="primary" rounded="full" px="16px" py="8px" fontSize="14px" fontWeight="bold">
                          {t("allBrands")}
                        </Text>
                      </Link>
                    </HStack>
                    <SimpleGrid columns={{ xl: 6, "2xl": 8 }} gap="14px" maxH="60vh" overflowY="auto">
                      {brands.map((b) => <BrandTile key={b.id} brand={b} />)}
                    </SimpleGrid>
                  </Container>
                </Box>
              </Box>
              {NAV.map((n) => (
                <Link key={n.href} href={n.href}>
                  <Text as="span" color={pathname === n.href ? "primary" : "white"} _hover={{ color: "primary" }}>
                    {t(n.key)}
                  </Text>
                </Link>
              ))}
            </HStack>

            {/* search: inline on desktop, toggled row on small screens */}
            <Box flex="1" display={{ base: "none", xl: "block" }} color="black">
              <HeaderSearch />
            </Box>
            <Box flex="1" display={{ base: "block", xl: "none" }} />

            <HStack gap="8px">
              <NavIconButton display={{ base: "flex", xl: "none" }} label={t("search")} onClick={() => setSearchOpen((v) => !v)}>
                <LuSearch />
              </NavIconButton>
              <NavIconButton display={{ base: "none", md: "flex" }} label={t("favorites")} href="/favorites">
                <LuHeart />
              </NavIconButton>
              <NavIconButton display={{ base: "none", md: "flex" }} label={t("notifications")} href="/notifications" badge={unreadCount}>
                <LuBell />
              </NavIconButton>
              {/* cart: count + total */}
              <Link href="/cart" aria-label={t("cart")} data-testid="header-cart">
                <HStack bg="#1C1C1C" h="40px" px={{ base: "10px", md: "14px" }} rounded="full" gap="8px" position="relative" _hover={{ bg: "#262626" }}>
                  <Box position="relative" fontSize="20px">
                    <LuShoppingCart />
                    <Badge n={totalQuantity} />
                  </Box>
                  <Text display={{ base: "none", md: "block" }} fontSize="13px" fontWeight="bold" whiteSpace="nowrap">
                    {(cart?.subtotal ?? 0).toLocaleString("en-US")} <CurrencySymbol />
                  </Text>
                </HStack>
              </Link>
              <HStack
                as="button"
                onClick={openAccount}
                display={{ base: "none", md: "flex" }}
                bg="primary"
                color="black"
                h="40px"
                px="16px"
                rounded="full"
                fontWeight="bold"
                fontSize="14px"
                gap="8px"
                whiteSpace="nowrap"
              >
                <LuUser />
                {isLogged ? t("profile") : t("login")}
              </HStack>
            </HStack>
          </Flex>
          {searchOpen && (
            <Box pb="12px" display={{ xl: "none" }} color="black">
              <HeaderSearch />
            </Box>
          )}
        </Container>
      </Box>

      {/* ── mobile / tablet drawer ── */}
      <Drawer.Root open={menuOpen} onOpenChange={(e) => setMenuOpen(e.open)} placement={locale === "ar" ? "end" : "start"}>
        <Portal>
          <Drawer.Backdrop />
          <Drawer.Positioner>
            <Drawer.Content bg="black" color="white" maxW="360px" dir={locale === "ar" ? "rtl" : "ltr"}>
              <Drawer.Header bg="#161616" display="flex" justifyContent="space-between" alignItems="center">
                <Logo />
                <Drawer.CloseTrigger asChild position="static">
                  <NavIconButton label={t("close")}>
                    <LuX />
                  </NavIconButton>
                </Drawer.CloseTrigger>
              </Drawer.Header>
              <Drawer.Body py="16px" onClick={(e) => (e.target as HTMLElement).closest("a") && setMenuOpen(false)}>
                <Box as="details" mb="8px" rounded="12px" bg="#1C1C1C" css={{ "& > summary::-webkit-details-marker": { display: "none" } }}>
                  <Box as="summary" display="flex" cursor="pointer" listStyle="none" alignItems="center" justifyContent="space-between" p="12px" fontWeight="bold" color="primary">
                    {t("brands")} <LuChevronDown />
                  </Box>
                  <SimpleGrid columns={3} gap="8px" p="8px">
                    {brands.map((b) => <BrandTile key={b.id} brand={b} dark />)}
                  </SimpleGrid>
                </Box>
                <VStack align="stretch" gap="2px">
                  {NAV.map((n) => (
                    <DrawerLink key={n.href} href={n.href}>{t(n.key)}</DrawerLink>
                  ))}
                  <DrawerLink href="/favorites"><LuHeart /> {t("favorites")}</DrawerLink>
                  <DrawerLink href="/notifications"><LuBell /> {t("notifications")}{unreadCount > 0 && ` (${unreadCount})`}</DrawerLink>
                </VStack>
              </Drawer.Body>
              <Drawer.Footer flexDirection="column" gap="10px" alignItems="stretch">
                <HStack as="button" onClick={() => { setMenuOpen(false); openAccount(); }} justify="center" bg="primary" color="black" h="48px" rounded="full" fontWeight="bold">
                  <LuUser /> {isLogged ? t("profile") : t("login")}
                </HStack>
                <HStack justify="center" gap="16px" color="#D4D4D8">
                  {social.map(([k, url]) => {
                    const I = SOCIAL_ICONS[k];
                    return <a key={k} href={url!} target="_blank" rel="noopener noreferrer" aria-label={k}><I /></a>;
                  })}
                  <Box as="button" onClick={toggleLang} fontWeight="bold">{t("locale")}</Box>
                </HStack>
              </Drawer.Footer>
            </Drawer.Content>
          </Drawer.Positioner>
        </Portal>
      </Drawer.Root>
    </Box>
  );
};

export default Header;

const DrawerLink = ({ href, children }: { href: string; children: React.ReactNode }) => (
  <Link href={href}>
    <HStack gap="8px" p="12px" rounded="12px" fontWeight="bold" _hover={{ bg: "#1C1C1C" }}>
      {children}
    </HStack>
  </Link>
);

const Badge = ({ n }: { n: number }) =>
  n > 0 ? (
    <Box
      position="absolute"
      top="-8px"
      insetEnd="-10px"
      bg="primary"
      color="black"
      fontSize="10px"
      fontWeight="800"
      lineHeight={1}
      minW="17px"
      h="17px"
      px="3px"
      rounded="full"
      display="flex"
      alignItems="center"
      justifyContent="center"
    >
      {n > 99 ? "99+" : n}
    </Box>
  ) : null;

type NavIconButtonProps = React.ComponentProps<typeof Box> & { label: string; href?: string; badge?: number };

const NavIconButton = ({ label, href, badge = 0, children, ...rest }: NavIconButtonProps) => {
  const inner = (
    <Box
      as={href ? "span" : "button"}
      aria-label={href ? undefined : label}
      w="40px"
      h="40px"
      rounded="full"
      bg="#1C1C1C"
      color="white"
      fontSize="20px"
      alignItems="center"
      justifyContent="center"
      position="relative"
      flexShrink={0}
      _hover={{ bg: "#262626" }}
      display="flex"
      {...rest}
    >
      {children}
      <Badge n={badge} />
    </Box>
  );
  return href ? (
    <Link href={href} aria-label={label} className="contents">
      {inner}
    </Link>
  ) : (
    inner
  );
};

/** Brand tile: the uploaded logo (admin → Brands); the brand name only when there is no logo. */
const BrandTile = ({ brand, dark }: { brand: IBrand; dark?: boolean }) => {
  const t = useTranslations("header");
  return (
    <Link href={brandHref(brand)} aria-label={t("tiresOf", { name: brand.name })} title={brand.name}>
      <Box
        h={{ base: "56px", md: "72px" }}
        display="flex"
        alignItems="center"
        justifyContent="center"
        bg={dark ? "#262626" : "#F4F4F5"}
        rounded="14px"
        p="10px"
        transition="transform .15s"
        _hover={{ transform: "translateY(-2px)", bg: dark ? "#333" : "#EEEEEE" }}
      >
        {brand.logo ? (
          <Image src={brand.logo} alt={brand.name} maxH="full" maxW="full" objectFit="contain" loading="lazy" />
        ) : (
          <Text fontWeight="800" fontSize={{ base: "12px", md: "14px" }} textAlign="center" lineClamp={2}>
            {brand.name}
          </Text>
        )}
      </Box>
    </Link>
  );
};
