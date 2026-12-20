"use client";
import { useAuthContext } from "@/providers/AuthProvider";
import { ICustomerCart, IProduct } from "@/types";
import { IApplyOfferResult, ICartProduct } from "@/types/customerCart.type";
import axiosInstance from "@/utils/axiosInstance";
import { useMutation } from "@tanstack/react-query";
import { useRouter } from "@/i18n/navigation";
import { AxiosError } from "axios";
import { useTranslations } from "next-intl";
import { useCallback, useEffect, useState } from "react";
import toast from "react-hot-toast";

export interface IAppliedOffer {
  discount: number;
  discountPercent: number;
  total: number;
  offer: IApplyOfferResult["offer"];
}

const EMPTY_CART: ICustomerCart = {
  id: 0,
  items: [],
  items_count: 0,
  subtotal: 0,
  governorate_id: null,
  governorate: null,
};

export const useCart = () => {
  const t = useTranslations();
  const [cart, setCart] = useState<ICustomerCart>(EMPTY_CART);
  const { isLogged } = useAuthContext();
  const [cartIsLoading, setCartIsLoading] = useState(true);
  const [appliedOffer, setAppliedOffer] = useState<IAppliedOffer | null>(null);

  // get Cart
  const { mutate: getCart } = useMutation({
    mutationKey: ["cart"],
    mutationFn: async () => {
      const { data } = await axiosInstance<{ data: ICustomerCart }>("cart");
      return data.data;
    },
    onSuccess: (res) => {
      setCart(res);
      setCartIsLoading(false);
    },
    onError: () => setCartIsLoading(false),
  });

  useEffect(() => {
    // guests have a server-side cart keyed by X-Guest-Token; refetch on login/logout (merge)
    getCart();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [isLogged]);

  // handle general error
  const onError = (err: AxiosError<{ message?: string }>) => {
    if (err.status === 401) return;
    toast.error(err.response?.data?.message || t("somethingWentWrong"));
  };

  const {
    mutate: addToCart,
    isPending: isAdding,
    variables: addToCartVariables,
  } = useMutation({
    mutationFn: async (body: { product_id: number; quantity: number }) => {
      const { data } = await axiosInstance.post<{ data: ICustomerCart }>(
        "cart/items",
        body,
      );
      return data.data;
    },
    onSuccess: (res, { product_id }) => {
      setCart(res);
      setAppliedOffer(null);
      toast.success(
        `"${res.items.find((item) => item.product_id === product_id)?.product.name}". ${t("addedToTheCart")}`,
      );
    },
    onError,
  });

  const {
    mutate: updateCart,
    isPending: isUpdating,
    variables: updateCartVariables,
  } = useMutation({
    mutationFn: async (body: { itemId: number; quantity: number }) => {
      const { data } = await axiosInstance.put<{ data: ICustomerCart }>(
        `cart/items/${body.itemId}`,
        { quantity: body.quantity },
      );
      return data.data;
    },
    onSuccess: (res) => {
      setCart(res);
      setAppliedOffer(null);
    },
    onError,
  });

  const {
    mutate: removeItem,
    isPending: isRemoving,
    variables: removeItemVariables,
  } = useMutation({
    mutationFn: async (product_id: number) => {
      const cartItem = cart?.items.find((i) => i.product_id === product_id);
      const { data } = await axiosInstance.delete<{
        data: ICustomerCart;
        message: string;
      }>(`cart/items/${cartItem?.id}`);
      return data;
    },
    onSuccess: (res) => {
      setCart(res.data);
      setAppliedOffer(null);
      toast.success(res.message);
    },
    onError,
  });

  const [applyOfferError, setApplyOfferError] = useState<string | null>(null);

  const { mutate: applyOffer, isPending: isApplyingOffer } = useMutation({
    mutationFn: async ({ code, governorateId }: { code: string; governorateId?: number; silent?: boolean }) => {
      const { data } = await axiosInstance.post<{ data: IApplyOfferResult }>(
        "cart/apply-offer",
        { code, governorate_id: governorateId },
      );
      return data.data;
    },
    onSuccess: (res, { governorateId, silent }) => {
      setCart((prev) => ({
        ...prev,
        subtotal: res.subtotal,
      }));
      setAppliedOffer({
        discount: res.discount,
        discountPercent: res.discount_percent,
        total: res.total,
        offer: res.offer,
      });
      setApplyOfferError(null);
      if (!governorateId && !silent) toast.success(res.offer.title);
    },
    onError: (err: AxiosError<{ message: string }>, { governorateId }) => {
      if (err.status === 401) return;
      // the code does not cover the governorate picked at checkout: drop it now, not when the order is sent
      if (governorateId) {
        setAppliedOffer(null);
        toast.error(err?.response?.data?.message ?? t("somethingWentWrong"));
      }
      setApplyOfferError(
        err?.response?.data?.message ?? t("somethingWentWrong"),
      );
    },
  });

  const { mutate: clearCart, isPending: isClearing } = useMutation({
    mutationFn: async () => {
      const { data } = await axiosInstance.delete<{ data: ICustomerCart }>(
        `cart`,
      );
      return data.data;
    },
    onSuccess: () => {
      setCart(EMPTY_CART);
      setAppliedOffer(null);
    },
    onError,
  });

  // Adds `quantity` on top of what is already in the cart (the API increments existing lines).
  const addItem = useCallback(
    (product: IProduct | ICartProduct, quantity = 1) => {
      addToCart({ product_id: product.id, quantity });
    },
    [addToCart],
  );

  // "Buy now": put the product in the cart, then skip the cart page and open checkout directly.
  const router = useRouter();
  const buyNow = useCallback(
    (product: IProduct | ICartProduct, quantity = 1) => {
      const existing = cart?.items.find((i) => i.product_id === product.id);
      const go = { onSuccess: () => router.push("/checkout") };
      if (existing) updateCart({ itemId: existing.id, quantity }, go);
      else addToCart({ product_id: product.id, quantity }, go);
    },
    [addToCart, updateCart, cart?.items, router],
  );

  const addOrUpdateItem = useCallback(
    (product: IProduct | ICartProduct, quantity: number) => {
      const existing = cart?.items.find((i) => i.product_id === product.id);
      if (existing) {
        updateCart({ itemId: existing.id, quantity });
      } else {
        addToCart({ product_id: product.id, quantity });
      }
      // toast.success(`"${product.name}". ${t("addedToTheCart")}`);
    },
    [addToCart, cart?.items, updateCart],
  );

  return {
    cart,
    existsInCart: (productId: number) =>
      cart?.items.some((item) => item.product_id === productId),
    refetchCart: getCart,
    totalQuantity: cart?.items_count,
    addItem,
    buyNow,
    addOrUpdateItem,
    removeItem,
    clearCart,
    applyOffer,
    removeOffer: () => setAppliedOffer(null),
    appliedOffer,
    applyOfferError,
    cartIsLoading,
    targetedCartItem:
      (isUpdating && updateCartVariables?.itemId) ||
      (isAdding && addToCartVariables?.product_id) ||
      (isRemoving && removeItemVariables) ||
      null,
    isAdding,
    isUpdating,
    isRemoving,
    isClearing,
    isApplyingOffer,
  };
};
