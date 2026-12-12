"use client";
// Mobile/tablet pieces of the checkout (design M06). Everything here is hidden from lg up;
// the form itself stays single (CheckoutForm) and only gets responsive restyling.
import PriceBreakdown from "@/components/shared/PriceBreakdown";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { useCartContext } from "@/providers/CartProvider";
import { IAddress } from "@/types";
import { Box, Button, Center, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useState } from "react";
import { IconType } from "react-icons";
import {
  LuBanknote,
  LuBuilding2,
  LuCheck,
  LuChevronDown,
  LuCreditCard,
  LuMapPin,
  LuPlus,
  LuReceipt,
  LuReceiptText,
  LuShieldCheck,
  LuTruck,
  LuWallet,
} from "react-icons/lu";
import { cardProps, MOBILE_BAR_BOTTOM } from "./MobileCart";

// RadioCard.Item overrides that only apply below lg (desktop keeps the recipe values)
export const mRadioItem = {
  bg: { lgDown: "white" },
  borderColor: { lgDown: "#E7E7EA" },
  _checked: { bg: { lgDown: "#FFF6DB" }, borderColor: { lgDown: "primary" } },
} as const;

const KINDS: Record<string, IconType> = {
  delivery: LuTruck,
  basra: LuBuilding2,
  cod: LuBanknote,
  installment: LuWallet,
  paymob: LuCreditCard,
  bank_transfer: LuReceiptText,
};

/** Icon + title + description for a radio card on mobile. `children` (the desktop ItemText) is kept in place on lg. */
export const MobileRadioVisual = ({
  kind,
  fallback,
  months,
  children,
}: {
  kind: string;
  fallback?: string;
  months?: number[];
  children?: React.ReactNode;
}) => {
  const t = useTranslations("mobileCheckout");
  const Icon = KINDS[kind] ?? LuBanknote;
  const known = kind in KINDS;
  const title = children ? undefined : known ? t(`pm_${kind}` as "pm_cod") : fallback;
  const desc =
    kind === "delivery"
      ? t("deliveryDesc")
      : kind === "basra"
        ? t("pickupDesc")
        : kind === "installment"
          ? t("pm_installment_desc", { min: Math.min(...(months?.length ? months : [2])), max: Math.max(...(months?.length ? months : [12])) })
          : known
            ? t(`pm_${kind}_desc` as "pm_cod_desc")
            : undefined;
  return (
    <HStack display={{ base: "flex", lg: children ? "contents" : "none" }} gap="12px" w="full" textAlign="start">
      <Center
        hideFrom="lg"
        w="44px"
        h="44px"
        flexShrink={0}
        rounded="12px"
        bg="#F5F5F6"
        color="#0E0E0E"
        fontSize="22px"
        css={{ "[data-state=checked] &": { bg: "var(--chakra-colors-primary)" } }}
      >
        <Icon />
      </Center>
      <VStack display={{ base: "flex", lg: "contents" }} align="start" gap="2px" flex="1" minW="0">
        {children ?? (
          <Text fontSize="15px" fontWeight="800" color="#18181B">
            {title}
          </Text>
        )}
        {desc && (
          <Text hideFrom="lg" fontSize="12px" color="#71717A">
            {desc}
          </Text>
        )}
      </VStack>
    </HStack>
  );
};

export const CheckoutSteps = ({ step }: { step: 2 | 3 }) => {
  const t = useTranslations("mobileCheckout");
  const steps = [t("stepCart"), t("stepDelivery"), t("stepPayment")];
  return (
    <HStack hideFrom="lg" {...cardProps} px="16px" py="12px" mb="20px" gap="6px" align="start" data-testid="m-steps">
      {steps.map((label, i) => {
        const n = i + 1;
        const done = n < step;
        const active = n === step;
        return (
          <HStack key={label} flex={i < 2 ? 1 : "none"} gap="6px" align="start">
            <VStack gap="4px" minW="48px">
              <Center
                w="30px"
                h="30px"
                rounded="full"
                fontSize="13px"
                fontWeight="800"
                bg={done ? "#0E0E0E" : active ? "primary" : "#F5F5F6"}
                color={done ? "primary" : active ? "#0E0E0E" : "#A1A1AA"}
              >
                {done ? <LuCheck strokeWidth={3} /> : n}
              </Center>
              <Text fontSize="12px" fontWeight={done || active ? "800" : "700"} color={done || active ? "#18181B" : "#A1A1AA"}>
                {label}
              </Text>
            </VStack>
            {i < 2 && <Box flex="1" h="2px" mt="14px" rounded="full" bg={done ? "#0E0E0E" : "#E7E7EA"} />}
          </HStack>
        );
      })}
    </HStack>
  );
};

export const MobileAddressCards = ({
  addresses,
  governorateId,
  onPick,
  onNew,
}: {
  addresses: IAddress[];
  governorateId?: string;
  onPick: (a: IAddress) => void;
  onNew: () => void;
}) => {
  const tp = useTranslations("cartAndPayment");
  const t = useTranslations("mobileCheckout");
  const [picked, setPicked] = useState<number | null>(null);
  return (
    <VStack hideFrom="lg" align="stretch" gap="10px" w="full" data-testid="m-addresses">
      <Text fontWeight="800" fontSize="14px">
        {tp("deliveryAddress")}
      </Text>
      {addresses.map((a) => {
        const on = picked === a.id && governorateId === String(a.governorate?.id);
        return (
          <HStack
            key={a.id}
            as="button"
            {...{ type: "button" }}
            onClick={() => {
              setPicked(a.id);
              onPick(a);
            }}
            align="start"
            gap="12px"
            p="14px"
            rounded="16px"
            textAlign="start"
            bg={on ? "#FFF6DB" : "white"}
            border="1px solid"
            borderColor={on ? "primary" : "#E7E7EA"}
          >
            <Center w="44px" h="44px" flexShrink={0} rounded="12px" bg={on ? "primary" : "#FFF6DB"} fontSize="20px">
              <LuMapPin />
            </Center>
            <Box flex="1" minW="0" fontSize="12px" color="#71717A">
              <Text fontWeight="800" fontSize="14px" color="#18181B">
                {a.full_name || a.governorate?.name}
              </Text>
              <Text lineClamp={2}>{[a.governorate?.name, a.address].filter(Boolean).join("، ")}</Text>
              {a.phone && (
                <Text dir="ltr" textAlign="start" color="#18181B" fontWeight="700">
                  {a.phone}
                </Text>
              )}
            </Box>
            {on && (
              <Box color="primary" fontSize="20px">
                <LuCheck strokeWidth={3} />
              </Box>
            )}
          </HStack>
        );
      })}
      <HStack
        as="button"
        {...{ type: "button" }}
        onClick={() => {
          setPicked(null);
          onNew();
        }}
        justify="center"
        gap="8px"
        h="48px"
        rounded="16px"
        border="1.5px dashed #D4D4D8"
        fontWeight="800"
        fontSize="14px"
      >
        <LuPlus /> {t("addNewAddress")}
      </HStack>
    </VStack>
  );
};

export const MobileOrderSummary = ({ shippingFee, total }: { shippingFee: number; total: number }) => {
  const { cart, appliedOffer } = useCartContext();
  const t = useTranslations("mobileCheckout");
  const [open, setOpen] = useState(false);
  return (
    <VStack hideFrom="lg" {...cardProps} align="stretch" gap="12px" p="16px" data-testid="m-summary">
      <HStack as="button" {...{ type: "button" }} onClick={() => setOpen((o) => !o)} gap="10px" minH="44px" aria-expanded={open}>
        <Box fontSize="22px">
          <LuReceipt />
        </Box>
        <Text flex="1" textAlign="start" fontWeight="800" fontSize="15px">
          {t("orderSummaryCount", { n: cart.items.reduce((s, i) => s + i.quantity, 0) })}
        </Text>
        <Box fontSize="20px" color="#71717A" transform={open ? "rotate(180deg)" : undefined} transition="transform .2s">
          <LuChevronDown />
        </Box>
      </HStack>
      {open && (
        <VStack align="stretch" gap="10px" pb="12px" borderBottom="1px solid #E7E7EA">
          {cart.items.map((item) => (
            <HStack key={item.id} gap="10px">
              <Image
                src={item.product.primary_image ?? "/images/product-image.jpg"}
                alt={item.product.name}
                w="44px"
                h="44px"
                rounded="10px"
                bg="#F5F5F6"
                objectFit="cover"
              />
              <Box flex="1" minW="0">
                <Text fontSize="13px" fontWeight="700" lineClamp={1}>
                  {item.product.name}
                </Text>
                <Text fontSize="12px" color="#71717A" data-testid="checkout-item-qty">
                  {item.quantity} × {item.unit_price.toLocaleString("en-US")}
                </Text>
              </Box>
              <Text fontSize="13px" fontWeight="800" whiteSpace="nowrap">
                {item.total.toLocaleString("en-US")} <CurrencySymbol />
              </Text>
            </HStack>
          ))}
        </VStack>
      )}
      <PriceBreakdown
        subtotal={cart.subtotal}
        discount={appliedOffer?.discount}
        discountPercent={appliedOffer?.discountPercent}
        shippingFee={shippingFee}
        total={total}
      />
    </VStack>
  );
};

/** Sticky confirm bar; submits the single #checkoutForm. */
export const MobileCheckoutBar = ({ total, busy }: { total: number; busy: boolean }) => {
  const t = useTranslations("mobileCheckout");
  return (
    <VStack
      hideFrom="lg"
      position="sticky"
      bottom={MOBILE_BAR_BOTTOM}
      zIndex={20}
      mt="20px"
      mx="-16px"
      px="16px"
      pt="12px"
      pb="8px"
      gap="6px"
      bg="white"
      borderTop="1px solid #E7E7EA"
      data-testid="m-checkout-bar"
    >
      <Button type="submit" form="checkoutForm" loading={busy} w="full" h="52px" rounded="14px" fontWeight="800" fontSize="16px" gap="8px">
        <LuShieldCheck />
        {t("confirmOrder")} · {total.toLocaleString("en-US")} <CurrencySymbol />
      </Button>
      <HStack gap="6px" fontSize="11px" color="#71717A">
        <Box color="#16A34A" fontSize="14px">
          <LuShieldCheck />
        </Box>
        <Text>{t("securePayment")}</Text>
      </HStack>
    </VStack>
  );
};
