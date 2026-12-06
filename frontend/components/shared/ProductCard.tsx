"use client";
import { IProduct } from "@/types";
import {
  Badge,
  Box,
  Card,
  HStack,
  Icon,
  IconButton,
  Image,
  RatingGroup,
  Text,
  VStack,
} from "@chakra-ui/react";
import React from "react";
import {
  BadgeBestIcon,
  BestPriceCircleIcon,
  CartPlusIcon,
  NewIcon,
  PercentageCircleIcon,
} from "../Icons";
import { Tooltip } from "../ui/tooltip";
import { useLocale, useTranslations } from "next-intl";
import CurrencySymbol from "../ui/CurrencySymbol";
import { Link } from "@/i18n/navigation";
import { useFavContext } from "@/providers/FavProvider";
import { useCompare } from "@/hooks/useCompare";
import { MdCompareArrows, MdCheck } from "react-icons/md";
import toast from "react-hot-toast";
import { useCartContext } from "@/providers/CartProvider";
import { CiHeart } from "react-icons/ci";
import { FaHeart } from "react-icons/fa";
import { useAuthContext } from "@/providers/AuthProvider";

type Props = {
  product: IProduct;
};
const ProductCard = ({ product }: Props) => {
  const t = useTranslations();
  const locale = useLocale();
  const { isFavorite, toggleFavorite, isToggling } = useFavContext();
  const { addItem, isAdding, targetedCartItem } = useCartContext();
  const { protectedWithAuth } = useAuthContext();
  const compare = useCompare();
  const inCompare = compare.has(product?.id);
  return (
    <Link
      href={`/store/${product?.id}`}
      className="w-[calc((100%-14px)/2)] sm:w-[140px] md:w-[230px] lg:w-[215px] xl:w-[273px] 2xl:w-[306px]"
    >
      <Card.Root
        //  minW={"137px"}
        //     maxW={"306px"}
        // w={{
        //   base: "calc((100% - 14px) / 2)",
        //   sm: "140px",
        //   md: "230px",
        //   lg: "215px",
        //   xl: "273px",
        //   "2xl": "306px",
        // }}
        // w={{ base: "calc(100% / 2 - 14px)", md: "calc(100% / 3 - 14px)", lg: "calc(100% / 4 - 14px)", xl: "calc(100% / 4 - 22px)", "2xl": "calc(100% / 4 - 32px)" }}
        overflow="hidden"
        bg={"#F9F9F9"}
        rounded={{ base: "12px", md: "19px", xl: "26px", "2xl": "32px" }}
        p="0"
        border="none"
        className="shadow-[0px_8px_10px_-6px_rgba(26,28,28,0.05)]"
        h={"full"}
      >
        <Box
          p="0"
          bg={"#EEEEEE"}
          overflow="hidden"
          h={{ base: "120px", md: "170px", "2xl": "249px" }}
          position={"relative"}
        >
          {/* favorite button */}
          <IconButton
            variant="plain"
            color={"primary"}
            position={"absolute"}
            zIndex={2}
            top="2"
            left="2"
            bg="whiteAlpha.900"
            backdropFilter="blur(6px)"
            rounded="full"
            boxShadow="0 2px 8px rgba(0,0,0,0.15)"
            transition="all 0.2s"
            _hover={{ bg: "primary", color: "white", transform: "scale(1.08)" }}
            p={{ base: "5px", md: "7px" }}
            minW={"auto"}
            minH={"auto"}
            loading={isToggling}
            onClick={(e) => {
              e.preventDefault();
              protectedWithAuth(() => toggleFavorite(product));
            }}
            h={"auto"}
          >
            <Icon size={{ base: "xs", md: "md" }} strokeWidth={"2px"}>
              {isFavorite(product?.id) ? <FaHeart /> : <CiHeart />}
            </Icon>
          </IconButton>
          {/* compare button */}
          <IconButton
            variant="plain"
            aria-label={t(inCompare ? "compare.added" : "compare.add")}
            data-testid="compare-toggle"
            color={inCompare ? "white" : "gray.700"}
            position={"absolute"}
            zIndex={2}
            top={{ base: "34px", md: "46px" }}
            left="2"
            bg={inCompare ? "primary" : "whiteAlpha.900"}
            backdropFilter="blur(6px)"
            rounded="full"
            boxShadow={
              inCompare
                ? "0 0 0 3px rgba(255,255,255,0.9), 0 4px 12px rgba(0,0,0,0.25)"
                : "0 2px 8px rgba(0,0,0,0.15)"
            }
            transition="all 0.2s"
            key={inCompare ? "on" : "off"}
            animation={inCompare ? "compare-pop 0.35s ease-out" : undefined}
            p={{ base: "5px", md: "7px" }}
            minW={"auto"}
            minH={"auto"}
            h={"auto"}
            _hover={{ bg: "primary", color: "white", transform: "scale(1.08)" }}
            onClick={(e) => {
              e.preventDefault();
              if (!compare.toggle(product.id)) {
                toast.error(t("compare.full"));
                return;
              }
              if (!inCompare) toast.success(t("compare.addedToast"));
            }}
          >
            <Icon size={{ base: "xs", md: "md" }}>
              {inCompare ? <MdCheck /> : <MdCompareArrows />}
            </Icon>
          </IconButton>
          {/* badge */}
          {!!product?.badges.length && (
            <CustomBadge content={product?.badges[0]} />
          )}
          <Image
            src={product?.images[0]?.url || "/images/product-image.jpg"}
            alt={product?.name}
            w={"full"}
            h={"full"}
            objectFit={"cover"}
          />
        </Box>
        <Card.Body
          gap="8px"
          alignItems={"start"}
          px={{ base: "9px", md: "14px", xl: "19px", "2xl": "24px" }}
          pt={{ base: "10px", md: "14px", xl: "18px", "2xl": "22px" }}
        >
          <Badge
            size={{ base: "xs", md: "sm", xl: "md" }}
            color={"gray-2"}
            fontSize={{ base: "6px", md: "8px", xl: "10px" }}
            rounded="12px"
            fontWeight={"bold"}
            textTransform={"uppercase"}
            bg={"myGray"}
          >
            {product?.brand.name}
          </Badge>
          <Tooltip content={product?.name}>
            <Card.Title
              lineClamp={"1"}
              fontSize={{ base: "12px", md: "15px", xl: "18px" }}
              lineHeight={{ base: "14px", md: "20px", xl: "28px" }}
            >
              {product?.name}
            </Card.Title>
          </Tooltip>
          <HStack>
            {product?.battery_spec?.battery_type && (
              <Badge
                fontSize={{ base: "6px", md: "8px", xl: "10px" }}
                fontWeight={"bold"}
                rounded="12px"
                bg="myGray"
              >
                {product?.battery_spec?.battery_type}
              </Badge>
            )}
            {product?.tire_spec?.size_string && (
              <Badge
                fontSize={{ base: "6px", md: "8px", xl: "10px" }}
                fontWeight={"bold"}
                rounded="12px"
                bg="myGray"
              >
                {product?.tire_spec?.size_string}
              </Badge>
            )}
            {product?.category?.name && (
              <Badge
                fontSize={{ base: "6px", md: "8px", xl: "10px" }}
                fontWeight={"bold"}
                rounded="12px"
                bg="myGray"
              >
                {product?.category?.name}
              </Badge>
            )}
          </HStack>
          <HStack alignItems={"center"}>
            <RatingGroup.Root
              readOnly
              allowHalf
              count={5}
              defaultValue={product?.expert_rating ?? 0}
              size={{ base: "xs", md: "sm" }}
              colorPalette={"yellow"}
            >
              <RatingGroup.HiddenInput />
              <RatingGroup.Control dir={locale === "en" ? "ltr" : "rtl"} />
            </RatingGroup.Root>
            <Text
              color="gray-2"
              fontSize={{ base: "8px", md: "12px" }}
              lineHeight={"16px"}
            >
              ({product?.views_count})
            </Text>
          </HStack>
        </Card.Body>
        <Card.Footer
          gap="2"
          justifyContent={"space-between"}
          px={{ base: "9px", md: "14px", xl: "19px", "2xl": "24px" }}
          pb={{ base: "9px", md: "14px", xl: "19px", "2xl": "24px" }}
          pt={{ base: "6px", md: "12px", xl: "16px" }}
        >
          <VStack alignItems="start" gap="0">
            <Text
              fontSize={{ base: "16px", md: "20px", xl: "28px" }}
              lineHeight={"28px"}
              fontWeight="bold"
              letterSpacing="tight"
              mt="2"
            >
              {product?.effective_price?.toLocaleString()}
              {/* {t("iqd")} */}
              <CurrencySymbol />
            </Text>
            {product?.has_discount && (
              <Text
                fontSize={"12px"}
                fontWeight="bold"
                textDecoration={"line-through"}
                color="gray-2"
              >
                {product?.price?.toLocaleString()}
                {t("iqd")}
              </Text>
            )}
          </VStack>
          {/* add to cart button */}
          <IconButton
            variant="solid"
            rounded={"8px"}
            p={{ base: "8px" }}
            minW={"auto"}
            minH={"auto"}
            h={"auto"}
            disabled={isAdding && targetedCartItem === product?.id}
            onClick={(e) => {
              e.preventDefault();
              addItem(product, 1);
            }}
          >
            <CartPlusIcon size={{ base: "xs", md: "sm", xl: "xl" }} />
          </IconButton>
        </Card.Footer>
      </Card.Root>
    </Link>
  );
};

export default ProductCard;

type badgeProps = {
  content: string;
};

const CustomBadge = ({ content }: badgeProps) => {
  const baseStyle = {
    position: "absolute",
    top: 2,
    right: 2,
    zIndex: 2,
    color: "white",
    fontSize: { base: "7px", md: "10px" },
    fontWeight: "800",
    rounded: "12px",
    px: { base: "4px", md: "8px" },
    py: { base: "2px", md: "4px" },
    lineHeight: "16px",
  };
  const formattedContent = content.split("_").join(" ");
  switch (content) {
    case "special_offer":
      return (
        <Badge {...baseStyle} bg="#AE1819">
          <PercentageCircleIcon size={"xs"} color="#FFD166" />
          {formattedContent}
        </Badge>
      );
    case "best_seller":
      return (
        <Badge {...baseStyle} bg={"primary"}>
          <BadgeBestIcon size={"xs"} color="#5C4033" />
          {formattedContent}
        </Badge>
      );
    case "best_choice":
      return (
        <Badge {...baseStyle} bg="#2E7D32">
          <BestPriceCircleIcon size={"xs"} color="#00F40A" />
          {formattedContent}
        </Badge>
      );
    case "new":
      return (
        <Badge {...baseStyle} bg="#1976D2">
          <NewIcon size={"xs"} color="#B4DDFF" />
          {formattedContent}
        </Badge>
      );
    default:
      return (
        <Badge {...baseStyle}>
          <BadgeBestIcon />
          {formattedContent}
        </Badge>
      );
  }
};
