"use client";
import LogoutDialog from "@/components/dialogs/LogoutDialog";
import useToggleLang from "@/hooks/useToggleLang";
import { Link, usePathname } from "@/i18n/navigation";
import { useAuthContext } from "@/providers/AuthProvider";
import { useFavContext } from "@/providers/FavProvider";
import { Box, Button, Center, HStack, Text, VStack } from "@chakra-ui/react";
import { useLocale, useTranslations } from "next-intl";
import {
  LuBell,
  LuCalendarClock,
  LuCalendarPlus,
  LuFileText,
  LuGlobe,
  LuHeart,
  LuLogOut,
  LuMapPin,
  LuPackage,
  LuPackageSearch,
  LuPencil,
  LuPhone,
  LuSettings,
  LuShieldCheck,
} from "react-icons/lu";
import { card, Inner, MTitle, Tile, TileGroup } from "./ui";

/** Title (with back arrow on sub pages) for every /profile route below lg. */
export const MobileProfileTitle = () => {
  const t = useTranslations("profile");
  const tm = useTranslations("mobilePages");
  const rtl = useLocale() === "ar";
  const p = usePathname();
  const [, , section, id] = p.split("/"); // "", "profile", section, id
  const map: Record<string, [string, string]> = {
    orders: [t("orders"), t("orderDetails")],
    reservation: [t("bookings"), t("reservationDetails")],
    address: [t("addresses"), t("addresses")],
    settings: [t("settings"), t("settings")],
  };
  if (!section || !map[section]) return <MTitle rtl={rtl} title={tm("myAccount")} />;
  return <MTitle rtl={rtl} title={map[section][id ? 1 : 0]} back={id ? `/profile/${section}` : "/profile"} backLabel={tm("back")} />;
};

/** Profile home below lg: header card + grouped list tiles (replaces the sidebar nav). */
export const MobileProfileHome = () => {
  const t = useTranslations("profile");
  const th = useTranslations("header");
  const tf = useTranslations("footer");
  const tm = useTranslations("mobilePages");
  const locale = useLocale();
  const rtl = locale === "ar";
  const toggleLang = useToggleLang();
  const { customer } = useAuthContext();
  const { favorites } = useFavContext();
  const count = (n: number) =>
    n > 0 ? (
      <Box bg="#FFF6DB" color="#18181B" fontSize="12px" fontWeight="800" rounded="full" px="8px" h="22px" lineHeight="22px">
        {n}
      </Box>
    ) : null;

  return (
    <Inner hideFrom="lg" data-testid="m-profile">
      <VStack align="stretch" gap="16px">
        <HStack {...card} p="16px" gap="14px">
          <Center w="56px" h="56px" rounded="full" bg="primary" color="#0E0E0E" fontSize="22px" fontWeight="800" flexShrink={0}>
            {customer?.name?.trim().charAt(0) || "?"}
          </Center>
          <Box flex="1" minW="0">
            <Text fontSize="17px" fontWeight="800" color="#18181B" truncate>
              {customer?.name}
            </Text>
            <Text fontSize="13px" color="#71717A" dir="ltr" textAlign="start">
              {customer?.phone}
            </Text>
          </Box>
          <Link href="/profile/settings" aria-label={t("edit")}>
            <Center w="44px" h="44px" rounded="full" bg="#F5F5F6" fontSize="18px">
              <LuPencil />
            </Center>
          </Link>
        </HStack>

        <Link href="/services/reservation">
          <Button w="full" h="52px" rounded="14px" fontWeight="800" gap="8px" color="#0E0E0E">
            <LuCalendarPlus />
            {t("bookNewService")}
          </Button>
        </Link>

        <Box>
          <Text fontSize="13px" fontWeight="700" color="#71717A" mb="8px" px="4px">{tm("myActivity")}</Text>
          <TileGroup>
            <Tile rtl={rtl} href="/profile/orders" icon={<LuPackage />} label={t("orders")} />
            <Tile rtl={rtl} href="/profile/reservation" icon={<LuCalendarClock />} label={t("bookings")} />
            <Tile rtl={rtl} href="/profile/address" icon={<LuMapPin />} label={t("addresses")} />
            <Tile rtl={rtl} href="/favorites" icon={<LuHeart />} label={t("favorites")} value={count(favorites.length)} />
            <Tile rtl={rtl} href="/notifications" icon={<LuBell />} label={th("notifications")} />
          </TileGroup>
        </Box>

        <Box>
          <Text fontSize="13px" fontWeight="700" color="#71717A" mb="8px" px="4px">{tm("accountGroup")}</Text>
          <TileGroup>
            <Tile rtl={rtl} href="/profile/settings" icon={<LuSettings />} label={t("settings")} />
            <Tile
              rtl={rtl}
              as="button"
              {...{ type: "button" }}
              onClick={toggleLang}
              icon={<LuGlobe />}
              label={tm("language")}
              value={<Text fontSize="13px" color="#71717A">{rtl ? "العربية" : "English"}</Text>}
              data-testid="m-lang-tile"
            />
          </TileGroup>
        </Box>

        <Box>
          <Text fontSize="13px" fontWeight="700" color="#71717A" mb="8px" px="4px">{tm("helpGroup")}</Text>
          <TileGroup>
            <Tile rtl={rtl} href="/track-order" icon={<LuPackageSearch />} label={tf("trackOrder")} />
            <Tile rtl={rtl} href="/contact" icon={<LuPhone />} label={th("contactUs")} />
            <Tile rtl={rtl} href="/privacy-policy" icon={<LuShieldCheck />} label={tf("privacyPolicy")} />
            <Tile rtl={rtl} href="/termsAndConditions" icon={<LuFileText />} label={tf("termsAndConditions")} />
          </TileGroup>
        </Box>

        <TileGroup>
          <LogoutDialog trigger={<Tile rtl={rtl} as="button" {...{ type: "button" }} danger icon={<LuLogOut />} label={t("logout")} data-testid="m-logout" />} />
        </TileGroup>
      </VStack>
    </Inner>
  );
};
