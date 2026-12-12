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
  Heading,
  HStack,
  IconButton,
  NumberInput,
  Text,
  useDialog,
} from "@chakra-ui/react";
import { useState } from "react";
import { FaMinus, FaPlus } from "react-icons/fa";
import Dialog from "@/components/ui/Dialog";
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
  // Both buttons open the same quantity picker; `mode` decides what Confirm does.
  const dialog = useDialog();
  const [mode, setMode] = useState<"cart" | "buy">("cart");
  const [qty, setQty] = useState(1);
  const maxQty = Math.max(1, product.stock);
  const openPicker = (m: "cart" | "buy") => {
    setMode(m);
    setQty(1);
    dialog.setOpen(true);
  };
  const confirm = () => {
    if (mode === "buy") buyNow(product, qty);
    else addItem(product, qty);
    dialog.setOpen(false);
  };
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
            {product.effective_price.toLocaleString("en-US")}
            <CurrencySymbol />
          </Text>
        </Box>
        <HStack gap={"12px"}>
          {/* add to cart button */}
          <Button
            rounded={"8px"}
            fontSize={{ base: "11px", md: "16px" }}
            p={{ base: "8px", md: "11px", xl: "16px" }}
            h={"auto"}
            loading={isAddingToCart}
            onClick={() => openPicker("cart")}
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
            onClick={() => openPicker("buy")}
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
      <Dialog value={dialog} placement={"center"} closeIconButton>
        <Heading size="md" mb={4}>
          {t("selectQuantity")}
        </Heading>
        <HStack justify={"space-between"} mb={6}>
          <NumberInput.Root
            unstyled
            spinOnPress={false}
            min={1}
            max={maxQty}
            value={String(qty)}
            onValueChange={(e) =>
              setQty(Math.min(maxQty, Math.max(1, e.valueAsNumber || 1)))
            }
          >
            <HStack
              gap="2"
              border={"1px solid {colors.primary}"}
              rounded="full"
            >
              <NumberInput.DecrementTrigger asChild>
                <IconButton variant="ghost" size="sm" color={"black"}>
                  <FaMinus />
                </IconButton>
              </NumberInput.DecrementTrigger>
              <NumberInput.ValueText
                textAlign="center"
                fontSize="lg"
                minW="3ch"
              />
              <NumberInput.IncrementTrigger asChild>
                <IconButton variant="ghost" size="sm" color={"black"}>
                  <FaPlus />
                </IconButton>
              </NumberInput.IncrementTrigger>
            </HStack>
          </NumberInput.Root>
          <Text fontWeight="bold" fontSize="lg">
            {(product.effective_price * qty).toLocaleString("en-US")}
            <CurrencySymbol />
          </Text>
        </HStack>
        <Button
          w="full"
          rounded={"8px"}
          bg={mode === "buy" ? "black" : undefined}
          color={mode === "buy" ? "white" : undefined}
          loading={isAddingToCart || isUpdating}
          onClick={confirm}
          data-testid="qty-confirm"
        >
          {mode === "buy" ? tc("buyNow") : t("addToCart")}
        </Button>
      </Dialog>
    </>
  );
};

export default Actions;
