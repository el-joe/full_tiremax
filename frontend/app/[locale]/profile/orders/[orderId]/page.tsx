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
import NeedHelpCard from "@/components/shared/NeedHelpCard";
import axiosInstance from "@/utils/axiosInstance";
import { IOrder } from "@/types";
import { redirect } from "next/navigation";
import BankDetailsCard from "@/components/shared/BankDetailsCard";
import OrderSummary from "@/components/pages/profile/orders/OrderSummary";
import RateOrderItems from "@/components/pages/profile/orders/RateOrderItems";
import CancelOrderButton from "@/components/pages/profile/orders/CancelOrderButton";
import ShipmentInfo from "@/components/shared/ShipmentInfo";
import { Link } from "@/i18n/navigation";
import { BiArrowBack, BiArrowToRight } from "react-icons/bi";
import { BsArrowRight } from "react-icons/bs";

type props = {
  params: Promise<{ orderId: string }>;
};

export default async function page({ params }: props) {
  const { orderId } = await params;
  const t = await getTranslations("profile");
  const tStatus = await getTranslations("mobilePages.status");
  const tPay = await getTranslations("mobileCheckout");
  const tl = await getTranslations("labels");
  const locale = await getLocale();
  try {
    const {
      data: { data },
    } = await axiosInstance<{ data: IOrder }>(`orders/${orderId}`);
    return (
      <>
        <Box hideBelow="lg">
        <Link href={"/profile/orders"}>
          <Icon size={"2xl"} strokeWidth={"1px"}>
            {locale === "ar" ? <BsArrowRight /> : <BiArrowBack />}
          </Icon>
        </Link>
        <VStack
          gap={"16px"}
          maxW={"445px"}
          mx={"auto"}
          mb={"32px"}
          textAlign={"center"}
        >
          <Heading fontSize="38px" fontWeight="extrabold">
            {t("orderDetails")}
          </Heading>
          <Text fontSize={"18px"} color={"gray-2"}>
            {t("orderDetailsDescription")}
          </Text>
        </VStack>
        </Box>
        <HStack align={"start"} justify={"center"} gap={{ base: "12px", lg: "40px" }} flexWrap={"wrap"} maxW={{ base: "720px", lg: "none" }} mx={{ base: "auto", lg: "0" }}>
          {/* products summary */}
          <VStack
            gap={{ base: "12px", lg: "24px" }}
            w={{ base: "full", lg: "528px" }}
            align={"stretch"}
            textAlign={"start"}
          >
            <ProductSummary data={data} />
            {/*  */}
            <HStack
              gap={"16px"}
              px={{ base: "16px", lg: "32px" }}
              py={"16px"}
              borderStart={"4px solid {colors.primary}"}
              rounded={"8px"}
              bg={{ base: "white", lg: "#FAFAFA" }}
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
                    : t("deliveryStatus")}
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
                  <>
                  <Text fontSize={"14px"} color={"gray-2"}>{tStatus.has(data.status) ? tStatus(data.status) : data.status}</Text>
                  <ShipmentInfo order={data} />
                  </>
                )}
              </Box>
            </HStack>
            {/*  */}
            <HStack
              gap={"16px"}
              px={{ base: "16px", lg: "32px" }}
              py={"16px"}
              borderStart={"4px solid {colors.primary}"}
              rounded={"8px"}
              bg={{ base: "white", lg: "#FAFAFA" }}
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
                  <Box as="span" hideBelow="lg">{tl.has(data.payment_method) ? tl(data.payment_method) : data.payment_method}</Box>
                  <Box as="span" hideFrom="lg">{tPay.has(`pm_${data.payment_method}`) ? tPay(`pm_${data.payment_method}`) : data.payment_method}</Box>
                </Text>
              </Box>
            </HStack>
            <RateOrderItems order={data} />
            {/*  */}
            {data.type === "delivery" && (
              <HStack
                gap={"16px"}
                px={{ base: "16px", lg: "32px" }}
                py={"16px"}
                borderStart={"4px solid {colors.primary}"}
                rounded={"8px"}
                bg={{ base: "white", lg: "#FAFAFA" }}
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
            {data.status === "cancelled" && data.cancellation_reason && (
              <HStack
                gap={"16px"}
                px={{ base: "16px", lg: "32px" }}
                py={"16px"}
                borderStart={"4px solid red"}
                rounded={"8px"}
                bg="#FFF5F5"
                align="start"
              >
                <Box>
                  <Text fontSize={"18px"} fontWeight={"bold"} color={"red.600"}>
                    {t("cancellationReason")}
                  </Text>
                  <Text fontSize={"14px"} color={"gray-2"}>
                    {data.cancellation_reason}
                  </Text>
                </Box>
              </HStack>
            )}
          </VStack>
          {/* order summary */}
          <VStack gap={{ base: "12px", lg: "32px" }} maxW={{ base: "none", lg: "392px" }} w={{ base: "full", lg: "auto" }}>
            <Box w="full"><BankDetailsCard data={data} /></Box>
            <OrderSummary data={data} />
            {(data.status === "pending" || data.status === "confirmed") && (
              <CancelOrderButton orderId={data.id} />
            )}
            <NeedHelpCard />
          </VStack>
        </HStack>
      </>
    );
  } catch {
    redirect(`/${locale}`);
  }
}
