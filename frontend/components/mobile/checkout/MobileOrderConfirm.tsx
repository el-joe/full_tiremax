// Mobile/tablet order confirmation (same language as M05/M06). Server component; hidden from lg up.
import BankDetailsCard from "@/components/shared/BankDetailsCard";
import PriceBreakdown from "@/components/shared/PriceBreakdown";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { Link } from "@/i18n/navigation";
import { IOrder } from "@/types";
import { Box, Button, Center, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { LuBuilding2, LuCircleCheck, LuMapPin, LuTruck, LuWallet } from "react-icons/lu";

const card = { bg: "white", border: "1px solid #E7E7EA", rounded: "18px", p: "16px" } as const;
const PAYMENT_KEYS = ["cod", "installment", "paymob", "bank_transfer"];

export default async function MobileOrderConfirm({ data }: { data: IOrder }) {
  const t = await getTranslations("cartAndPayment");
  const tm = await getTranslations("mobileCheckout");
  const pickup = data.type === "basra";
  const payment = PAYMENT_KEYS.includes(data.payment_method)
    ? tm(`pm_${data.payment_method}` as "pm_cod")
    : data.payment_method;
  const rows: { icon: React.ReactNode; title: string; lines: (string | null | undefined)[] }[] = [
    pickup
      ? { icon: <LuBuilding2 />, title: t("branchPickup"), lines: [data.branch?.name, data.branch?.address, data.branch?.phone] }
      : {
          icon: <LuTruck />,
          title: t("estimatedDeliveryDate"),
          lines: [`${data.governorate?.delivery_days || 3} ${t("businessDays")}`],
        },
    {
      icon: <LuWallet />,
      title: t("paymentMethod"),
      lines: [
        payment,
        data.payment_method === "installment"
          ? `${t("dueToday")}: ${data.down_payment?.toLocaleString("en-US")} · ${data.installment_months} × ${data.installment_amount?.toLocaleString("en-US")}`
          : null,
      ],
    },
    ...(pickup ? [] : [{ icon: <LuMapPin />, title: t("deliveryAddress"), lines: [data.shipping_address, data.customer_phone] }]),
  ];

  return (
    <Box hideFrom="lg" bg="#F5F5F6" data-testid="m-order-confirm">
      <VStack maxW="720px" mx="auto" px="16px" py="24px" gap="12px" align="stretch">
        <VStack gap="8px" textAlign="center" py="8px">
          <Center w="88px" h="88px" rounded="full" bg="#E8F7EE" color="#16A34A" fontSize="48px">
            <LuCircleCheck />
          </Center>
          <Text fontSize="20px" fontWeight="800">
            {t("orderConfirmedSuccessfully")}
          </Text>
          <Text fontSize="14px" color="#71717A">
            {t("orderConfirmationMessage")}
          </Text>
          <Box bg="#FFF6DB" border="1px solid #FDE7A6" rounded="12px" px="16px" py="8px" mt="4px">
            <Text fontSize="13px" color="#71717A">
              {t("orderReference")}
            </Text>
            <Text fontSize="16px" fontWeight="800" dir="ltr" data-testid="m-order-ref">
              {data.reference}
            </Text>
          </Box>
        </VStack>

        {data.is_guest && (
          <VStack {...card} align="start" gap="6px">
            <Text fontSize="13px" color="#71717A">
              {t("createAccountToTrack")}
            </Text>
            <Link
              href={`/?authDialog=on&phone=${encodeURIComponent(data.customer_phone ?? "")}`}
              style={{ color: "var(--chakra-colors-primary)", fontWeight: 800, fontSize: 14 }}
            >
              {t("createAccountCta")}
            </Link>
          </VStack>
        )}

        <VStack {...card} align="stretch" gap="12px">
          <Text fontSize="16px" fontWeight="800">
            {t("orderSummary")}
          </Text>
          {data.items.map((item) => (
            <HStack key={item.id} gap="10px">
              <Image
                src={item.image ?? "/images/product-image.jpg"}
                alt={item.product_name}
                w="48px"
                h="48px"
                rounded="10px"
                bg="#F5F5F6"
                objectFit="cover"
              />
              <Box flex="1" minW="0">
                <Text fontSize="13px" fontWeight="700" lineClamp={1}>
                  {item.product_name}
                </Text>
                <Text fontSize="12px" color="#71717A">
                  {item.quantity} × {item.unit_price.toLocaleString("en-US")}
                </Text>
              </Box>
              <Text fontSize="13px" fontWeight="800" whiteSpace="nowrap">
                {item.total.toLocaleString("en-US")} <CurrencySymbol />
              </Text>
            </HStack>
          ))}
          <Box borderTop="1px solid #E7E7EA" pt="12px">
            <PriceBreakdown subtotal={data.subtotal} discount={data.discount} shippingFee={data.shipping_fee} total={data.total} />
          </Box>
        </VStack>

        <BankDetailsCard data={data} />

        {rows.map((r) => (
          <HStack key={r.title} {...card} align="start" gap="12px">
            <Center w="44px" h="44px" flexShrink={0} rounded="12px" bg="#FFF6DB" fontSize="20px">
              {r.icon}
            </Center>
            <Box flex="1" minW="0" fontSize="13px" color="#71717A">
              <Text fontWeight="800" fontSize="14px" color="#18181B">
                {r.title}
              </Text>
              {r.lines.filter(Boolean).map((l) => (
                <Text key={l}><bdi>{l?.startsWith("+") ? `\u200E${l}` : l}</bdi></Text>
              ))}
            </Box>
          </HStack>
        ))}

        <VStack gap="10px" align="stretch" pt="4px">
          <Link href={data.is_guest ? "/track-order" : `/profile/orders/${data.id}`}>
            <Button w="full" h="52px" rounded="14px" fontWeight="800" fontSize="16px">
              {t("trackOrder")}
            </Button>
          </Link>
          <Link href="/store">
            <Button w="full" h="52px" rounded="14px" fontWeight="800" fontSize="16px" bg="white" color="#0E0E0E" border="1px solid #E7E7EA">
              {tm("continueShopping")}
            </Button>
          </Link>
        </VStack>
      </VStack>
    </Box>
  );
}
