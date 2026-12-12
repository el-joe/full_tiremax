"use client";
import { CartPlusIcon } from "@/components/Icons";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { useAuthContext } from "@/providers/AuthProvider";
import { useCartContext } from "@/providers/CartProvider";
import { useFavContext } from "@/providers/FavProvider";
import { IProduct } from "@/types";
import {
  Box,
  Button,
  HStack,
  IconButton,
  NumberInput,
  Text,
} from "@chakra-ui/react";
import { useState } from "react";
import { FaMinus, FaPlus } from "react-icons/fa";
import { useTranslations } from "next-intl";
import { CiHeart } from "react-icons/ci";
import { useCompare } from "@/hooks/useCompare";
import toast from "react-hot-toast";

type Props = {
  product: IProduct;
};

const Actions = ({ product }: Props) => {
  const t = useTranslations("productView");
  const {
    addItem,
    buyNow,
    isAdding: isAddingToCart,
    isUpdating,
  } = useCartContext();
  const tc = useTranslations("productCard");
  const tcmp = useTranslations("compare");
  const compare = useCompare();
  const inCompare = compare.has(product.id);
  const { toggleFavorite } = useFavContext();
  const { protectedWithAuth } = useAuthContext();
  // audit M-12: quantity is picked inline; the buttons act at once (no second dialog)
  const maxQty = Math.max(1, product.stock);
  const [qty, setQty] = useState(product.type === "tire" ? Math.min(4, maxQty) : 1);
  return (
    <>
      <HStack
        justify={"space-between"}
        py={"16px"}
        bg={"gray-4"}
        position={"absolute"}
        bottom={0}
        insetX={0}
        px={"24px"}
      >
        <Box>
          <Text
            fontSize={{ base: "9px", md: "12px" }}
            color={"gray-2"}
            fontWeight={"semibold"}
          >
            {t("total")}
          </Text>
          <Text
            fontSize={{ base: "16px", md: "20px", xl: "28px" }}
            lineHeight={"28px"}
            fontWeight="bold"
            letterSpacing="tight"
          >
            {(product.effective_price * qty).toLocaleString("en-US")}
            <CurrencySymbol />
          </Text>
        </Box>
        <HStack gap={"12px"}>
          <NumberInput.Root
            unstyled
            spinOnPress={false}
            min={1}
            max={maxQty}
            value={String(qty)}
            onValueChange={(e) => setQty(Math.min(maxQty, Math.max(1, e.valueAsNumber || 1)))}
            aria-label={t("selectQuantity")}
          >
            <HStack gap="1" border={"1px solid {colors.primary}"} rounded="full" bg="white">
              <NumberInput.DecrementTrigger asChild>
                <IconButton variant="ghost" size="sm" color={"black"} aria-label="-">
                  <FaMinus />
                </IconButton>
              </NumberInput.DecrementTrigger>
              <NumberInput.ValueText textAlign="center" fontSize="lg" minW="3ch" data-testid="qty-value" />
              <NumberInput.IncrementTrigger asChild>
                <IconButton variant="ghost" size="sm" color={"black"} aria-label="+">
                  <FaPlus />
                </IconButton>
              </NumberInput.IncrementTrigger>
            </HStack>
          </NumberInput.Root>
          {/* add to cart button */}
          <Button
            rounded={"8px"}
            fontSize={{ base: "11px", md: "16px" }}
            p={{ base: "8px", md: "11px", xl: "16px" }}
            h={"auto"}
            loading={isAddingToCart}
            disabled={!product.in_stock}
            onClick={() => addItem(product, qty)}
          >
            <CartPlusIcon />
            {t("addToCart")}
          </Button>
          {/* buy now: skip the cart and go straight to checkout */}
          <Button
            rounded={"8px"}
            fontSize={{ base: "11px", md: "16px" }}
            p={{ base: "8px", md: "11px", xl: "16px" }}
            h={"auto"}
            bg="black"
            color="white"
            disabled={!product.in_stock}
            loading={isAddingToCart || isUpdating}
            onClick={() => buyNow(product, qty)}
            data-testid="buy-now"
          >
            {tc("buyNow")}
          </Button>
          <Button
            rounded={"8px"}
            fontSize={{ base: "11px", md: "16px" }}
            p={{ base: "8px", md: "11px", xl: "16px" }}
            h={"auto"}
            variant="outline"
            borderColor="black"
            color="black"
            bg={inCompare ? "primary" : "white"}
            aria-pressed={inCompare}
            onClick={() => {
              if (!compare.toggle(product.id)) toast.error(tcmp("full"));
            }}
          >
            {inCompare ? tc("inCompare") : tc("compare")}
          </Button>
          {/* add to fav button */}
          <IconButton
            rounded={"8px"}
            fontSize={{ base: "11px", md: "16px" }}
            p={{ base: "8px", md: "11px", xl: "16px" }}
            h={"auto"}
            onClick={() => protectedWithAuth(() => toggleFavorite(product))}
          >
            <CiHeart />
          </IconButton>
        </HStack>
      </HStack>
    </>
  );
};

export default Actions;
