"use client";
import type { ButtonProps } from "@chakra-ui/react";
import { Badge, Box, Button, Container, HStack } from "@chakra-ui/react";
import React from "react";
import { CarIcon, DeviceMaintenanceIcon, SpannerIcon } from "../Icons";
import Logo from "../shared/Logo";
import { Link, usePathname } from "@/i18n/navigation";
import { useTranslations } from "next-intl";
import useToggleLang from "@/hooks/useToggleLang";
import { useNotifications } from "@/hooks/useNotifications";
import { Tooltip } from "../ui/tooltip";
import { CiHeart } from "react-icons/ci";
import { FaRegUserCircle } from "react-icons/fa";
import { LuBellDot } from "react-icons/lu";
import { FiShoppingCart } from "react-icons/fi";
import HeaderSearch from "./HeaderSearch";
import { useCompare } from "@/hooks/useCompare";

const Header = () => {
  const t = useTranslations("header");
  const pathname = usePathname();
  const toggleLang = useToggleLang();
  const { unreadCount } = useNotifications();
  const { ids: compareIds } = useCompare();
  return (
    <header>
      <Container pt={{ base: "16px", xl: "30px", "2xl": "40px" }}>
        <HStack
          justify={"center"}
          mb={{ base: "16px", xl: "30px", "2xl": "40px" }}
          gap={{ base: "8px", sm: "12px", xl: "20px" }}
          flexWrap={{ base: "wrap" }}
        >
          <Logo />
          <HStack gap={{ base: "2px", xl: "8px" }}>
            <HeaderButton
              href={"/"}
              variant={pathname === "/" ? "solid" : "ghost"}
            >
              {t("home")}
            </HeaderButton>
            <HeaderButton
              href={"/store"}
              variant={pathname === "/store" ? "solid" : "ghost"}
            >
              <CarIcon />
              {t("store")}
            </HeaderButton>
            <HeaderButton
              href={"/services"}
              variant={pathname === "/services" ? "solid" : "ghost"}
            >
              <SpannerIcon />
              {t("services")}
            </HeaderButton>
            <HeaderButton
              href={"/services/reservation"}
              variant={pathname === "/services/reservation" ? "solid" : "ghost"}
            >
              <DeviceMaintenanceIcon />
              {t("reservation")}
            </HeaderButton>
            <HeaderButton
              href={"/compare"}
              variant={pathname === "/compare" ? "solid" : "ghost"}
            >
              {t("compare")}
              {compareIds.length > 0 && (
                <Badge
                  bg={pathname === "/compare" ? "white" : "primary"}
                  color={pathname === "/compare" ? "primary" : "white"}
                  rounded="full"
                  minW="20px"
                  h="20px"
                  px="6px"
                  justifyContent="center"
                  fontSize="11px"
                  fontWeight="bold"
                  data-testid="compare-count"
                >
                  {compareIds.length}
                </Badge>
              )}
            </HeaderButton>
          </HStack>
          {/* search */}
          <HeaderSearch />
          {/* icon buttons */}
          <HStack
            gap={"8px"}
            justify={"space-evenly"}
            w={{ base: "90%", md: "auto" }}
            position={{ base: "fixed", md: "static" }}
            bottom={2}
            rounded={{ base: "full", md: "0" }}
            shadow={"xl"}
            zIndex={"10"}
            py={{ base: "12px" }}
            bg={{ base: "white", md: "none" }}
          >
            <Tooltip content={t("toggleLang")}>
              <HeaderButton onClick={toggleLang}>{t("locale")}</HeaderButton>
            </Tooltip>
            <Tooltip content={t("cart")}>
              <HeaderButton href={"/cart"}>
                <FiShoppingCart />
              </HeaderButton>
            </Tooltip>
            <Tooltip content={t("notifications")}>
              <HeaderButton href={"/notifications"} position={"relative"}>
                <LuBellDot />
                {unreadCount > 0 && (
                  <Box
                    position={"absolute"}
                    top={"0"}
                    right={"0"}
                    bg={"red"}
                    color={"white"}
                    fontSize={"10px"}
                    lineHeight={1}
                    minW={"16px"}
                    h={"16px"}
                    px={"3px"}
                    rounded={"full"}
                    display={"flex"}
                    alignItems={"center"}
                    justifyContent={"center"}
                  >
                    {unreadCount > 99 ? "99+" : unreadCount}
                  </Box>
                )}
              </HeaderButton>
            </Tooltip>
            <Tooltip content={t("profile")}>
              <HeaderButton href={"/profile"}>
                <FaRegUserCircle />
              </HeaderButton>
            </Tooltip>
            <Tooltip content={t("favorites")}>
              <HeaderButton href={"/favorites"}>
                <CiHeart strokeWidth={"2px"} />
              </HeaderButton>
            </Tooltip>
            <HeaderButton href={"/services/reservation"}>
              {t("bookNow")}
            </HeaderButton>
          </HStack>
        </HStack>
      </Container>
    </header>
  );
};

export default Header;

type THeaderButtonProps = ButtonProps & {
  children: React.ReactNode;
  href?: string;
};

const HeaderButton = ({ children, href, ...props }: THeaderButtonProps) => {
  if (href) {
    return (
      <Link href={href}>
        <Button
          rounded={"4xl"}
          gap={{ base: "1px", md: "4px" }}
          {...props}
          px={{ base: "4px", xl: "5px", "2xl": "14px" }}
          py={{ base: "2px", md: "8px" }}
          h={{ base: "auto", md: "32px" }}
          fontSize={{ base: "12px", xl: "14px", "2xl": "16px" }}
        >
          {children}
        </Button>
      </Link>
    );
  }
  return (
    <Button
      rounded={"4xl"}
      gap={{ base: "1px", md: "4px" }}
      {...props}
      px={{ base: "4px", xl: "5px", "2xl": "14px" }}
      py={{ base: "2px", md: "8px" }}
      h={{ base: "auto", md: "32px" }}
      fontSize={{ base: "12px", xl: "14px", "2xl": "16px" }}
    >
      {children}
    </Button>
  );
};
