"use client";
import ProductCard from "@/components/shared/ProductCard";
import ProductCardSkeleton from "@/components/skeletons/ProductCardSkeleton";
import { useFavContext } from "@/providers/FavProvider";
import { HStack } from "@chakra-ui/react";
import React from "react";
import { Link } from "@/i18n/navigation";
import { useTranslations } from "next-intl";
import { Box, Button } from "@chakra-ui/react";
import { LuHeart } from "react-icons/lu";
import { EmptyState } from "@/components/mobile/pages/ui";

export default function FavList() {
  const { favorites, favIsLoading } = useFavContext();
  const tm = useTranslations("mobilePages");
  if (favIsLoading) {
    return <ProductCardSkeleton />;
  }
  if (!favorites.length)
    return (
      <Box hideFrom="lg" maxW="720px" mx="auto">
        <EmptyState
          icon={<LuHeart />}
          title={tm("noFavorites")}
          text={tm("noFavoritesHint")}
          cta={
            <Link href="/store">
              <Button mt="6px" h="48px" px="28px" rounded="14px" fontWeight="800" color="#0E0E0E">{tm("shopNow")}</Button>
            </Link>
          }
        />
      </Box>
    );
  return (
    <HStack
      maxW={{ base: "960px", lg: "none" }}
      mx={{ base: "auto", lg: "0" }}
      flexWrap={"wrap"}
      gap={{ base: "14px", md: "14px", xl: "22px", "2xl": "32px" }}
      alignItems={"stretch"}
    >
      {favorites.map((product) => (
        <ProductCard key={product.id} product={{ ...product }} />
      ))}
    </HStack>
  );
}
