import Container from "@/components/ui/Container";
import {
  Badge,
  Box,
  Center,
  Heading,
  HStack,
  Icon,
  Text,
  VStack,
} from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { FaCircleCheck } from "react-icons/fa6";
import ProductSummary from "@/components/pages/orderConfirm/ProductSummary";
import { MdOutlineLocalShipping } from "react-icons/md";
import { RiBankLine } from "react-icons/ri";
import { FiMapPin } from "react-icons/fi";
import { FaStoreAlt } from "react-icons/fa";
import OrderSummary from "@/components/pages/orderConfirm/OrderSummary";
import BankDetailsCard from "@/components/shared/BankDetailsCard";
import NeedHelpCard from "@/components/shared/NeedHelpCard";
import axiosInstance from "@/utils/axiosInstance";
import { IOrder } from "@/types";
import { redirect } from "next/navigation";
import { Link } from "@/i18n/navigation";
import MobileOrderConfirm from "@/components/mobile/checkout/MobileOrderConfirm";

type props = {
  params: Promise<{ orderId: string }>;
};

export default async function page({ params }: props) {
  const { orderId } = await params;
  const t = await getTranslations("cartAndPayment");
  const tl = await getTranslations("labels");
  const tStatus = await getTranslations("mobilePages.status");
  const locale = await getLocale();
  try {
    const {
      data: { data },
    } = await axiosInstance<{ data: IOrder }>(`orders/${orderId}`);
    return (
      <>
        <MobileOrderConfirm data={data} />
        <Container hideBelow="lg">
          <VStack
            gap={"16px"}
            maxW={"445px"}
            mx={"auto"}
            mb={"32px"}
            textAlign={"center"}
          >
            <Center
              w={"96px"}
              py={"24px"}
              bg={"primary"}
              rounded={"12px"}
              mx={"auto"}
            >
              <Icon size={"xl"} color={"white"}>
                <FaCircleCheck />
              </Icon>
            </Center>
            <Heading fontSize="38px" fontWeight="extrabold">
              {t("orderConfirmedSuccessfully")}
            </Heading>
            <Text fontSize={"18px"} color={"gray-2"}>
              {t("orderConfirmationMessage")}
            </Text>
          </VStack>
          {data.is_guest && (
            <VStack
              maxW={"528px"}
              mx={"auto"}
              mb={"32px"}
              p={"20px"}
              rounded={"12px"}
              bg={"#FAFAFA"}
              borderStart={"4px solid {colors.primary}"}
              gap={"8px"}
              align={"start"}
            >
              <Text fontWeight={"bold"}>
                {t("orderReference")}: {data.reference}
              </Text>
              <Text fontSize={"14px"} color={"gray-2"}>
                {t("createAccountToTrack")}
              </Text>
              <Link
                href={`/?authDialog=on&phone=${encodeURIComponent(data.customer_phone ?? "")}`}
                style={{
                  color: "var(--chakra-colors-primary)",
                  fontWeight: 700,
                }}
              >
                {t("createAccountCta")}
              </Link>
            </VStack>
          )}
          <HStack
            align={"start"}
            justify={"center"}
            gap="40px"
            flexWrap={"wrap"}
          >
            {/* products summary */}
            <VStack
              gap={"24px"}
              w={"528px"}
              align={"stretch"}
              textAlign={"start"}
            >
              <ProductSummary data={data} />
              {/*  */}
              <HStack
                gap={"16px"}
                px={"32px"}
                py={"16px"}
                borderStart={"4px solid {colors.primary}"}
                rounded={"8px"}
                bg="#FAFAFA"
                align="start"
              >
                <Center minW="48px" h={"48px"} bg="primary" rounded={"8px"}>
                  <Icon size={"xl"} color={"white"}>
                    {data.type === "basra" ? (
                      <FaStoreAlt />
                    ) : (
                      <MdOutlineLocalShipping />
                    )}
                  </Icon>
                </Center>
                <Box>
                  <Text fontSize={"18px"} fontWeight={"bold"}>
                    {data.type === "basra"
                      ? t("branchPickup")
                      : t("estimatedDeliveryDate")}
                  </Text>
                  {data.type === "basra" ? (
                    <>
                      <Text fontSize={"14px"} color={"gray-2"}>
                        {data.branch?.name}
                      </Text>
                      <Text fontSize={"14px"} color={"gray-2"}>
                        {data.branch?.address}
                      </Text>
                      <Text fontSize={"14px"} color={"gray-2"}>
                        <bdi dir="ltr">{data.branch?.phone}</bdi>
                      </Text>
                    </>
                  ) : (
                    <Text fontSize={"14px"} color={"gray-2"}>
                      {data.governorate?.delivery_days || 3} {t("businessDays")}
                    </Text>
                  )}
                </Box>
                <Badge
                  ms={"auto"}
                  bg="#FFB80033"
                  color={"primary"}
                  p={"7px 16px"}
                  rounded={"12px"}
                  fontSize={"12px"}
                >
                  {tStatus.has(data.status) ? tStatus(data.status) : data.status}
                </Badge>
              </HStack>
              {/*  */}
              <HStack
                gap={"16px"}
                px={"32px"}
                py={"16px"}
                borderStart={"4px solid {colors.primary}"}
                rounded={"8px"}
                bg="#FAFAFA"
                align="start"
              >
                <Center minW="48px" h={"48px"} bg="primary" rounded={"8px"}>
                  <Icon size={"xl"} color={"white"}>
                    <RiBankLine />
                  </Icon>
                </Center>
                <Box>
                  <Text fontSize={"18px"} fontWeight={"bold"}>
                    {t("paymentMethod")}
                  </Text>
                  <Text fontSize={"14px"} color={"gray-2"}>
                    {data.payment_method === "installment"
                      ? t("payInInstallments")
                      : tl.has(data.payment_method)
                        ? tl(data.payment_method)
                        : data.payment_method}
                  </Text>
                  {data.payment_method === "installment" && (
                    <Text fontSize={"14px"} color={"gray-2"}>
                      {t("dueToday")}: {data.down_payment?.toLocaleString("en-US")} ·{" "}
                      {data.installment_months} ×{" "}
                      {data.installment_amount?.toLocaleString("en-US")} /{" "}
                      {t("monthly")}
                    </Text>
                  )}
                </Box>
              </HStack>
              <BankDetailsCard data={data} />
              {data.type === "delivery" && (
                <HStack
                  gap={"16px"}
                  px={"32px"}
                  py={"16px"}
                  borderStart={"4px solid {colors.primary}"}
                  rounded={"8px"}
                  bg="#FAFAFA"
                  align="start"
                >
                  <Center minW="48px" h={"48px"} bg="primary" rounded={"8px"}>
                    <Icon size={"xl"} color={"white"}>
                      <FiMapPin />
                    </Icon>
                  </Center>
                  <Box>
                    <Text fontSize={"18px"} fontWeight={"bold"}>
                      {t("deliveryAddress")}
                    </Text>
                    <Text fontSize={"14px"} color={"gray-2"}>
                      {data.shipping_address}
                    </Text>
                    <Text fontSize={"14px"} color={"gray-2"}>
                      {data.customer_phone}
                    </Text>
                  </Box>
                </HStack>
              )}
            </VStack>
            {/* order summary */}
            <VStack gap={"32px"} maxW={"392px"}>
              <OrderSummary data={data} />
              <NeedHelpCard />
            </VStack>
          </HStack>
        </Container>
      </>
    );
  } catch {
    redirect(`/${locale}`);
  }
}
