import { fmtDate } from "@/helpers/fmtDate";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import Pagination from "@/components/ui/Pagination";
import { Link } from "@/i18n/navigation";
import { IApiMetaRes, IOrder } from "@/types";
import {
  Badge,
  Box,
  Button,
  Center,
  Heading,
  HStack,
  Image,
  Text,
  VStack,
} from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import React from "react";
import { MobileOrderCards } from "@/components/mobile/pages/MobileProfileLists";

export default async function OrdersList({
  data,
  paginationInfo,
}: {
  data: IOrder[];
  paginationInfo?: IApiMetaRes;
}) {
  const locale = await getLocale();
  const t = await getTranslations("profile");
  const tStatus = await getTranslations("mobilePages.status");
  if (!data.length)
    return (
      <>
      <MobileOrderCards data={data} />
      <Center hideBelow="lg">
        <Text py="40px" fontSize={"28px"} fontWeight={"bold"}>
          {t("noOrdersYet")}
        </Text>
      </Center>
      </>
    );
  return (
    <>
    <MobileOrderCards data={data} />
    {paginationInfo && (
      <Box hideFrom="lg" mt="12px">
        <Pagination
          currentPage={paginationInfo.pagination.current_page}
          itemsCount={paginationInfo.pagination.total}
          pageSize={paginationInfo.pagination.per_page}
        />
      </Box>
    )}
    <VStack gap={"16px"} mt="24px" align={"stretch"} hideBelow="lg">
      {data.map((order) => (
        <HStack
          key={order.id}
          p={{ base: "10px", md: "24px" }}
          border={"1px solid #E5E7EB"}
          rounded={"16px"}
          shadow={"0 1px 2px -1px #0000001A, 0 1px 3px 0px #0000001A"}
          align={"stretch"}
        >
          <Image
            src={order.items[0]?.image || "/images/product-image.jpg"}
            alt="image"
            w={{ base: "28px", md: "42px", lg: "80px" }}
            h={{ base: "28px", md: "42px", lg: "80px" }}
            aspectRatio={"1/1"}
            rounded={"14px"}
          />
          <VStack flex={1} align={"stretch"} gap="12px">
            <HStack align={"start"} justify={"space-between"}>
              <Box>
                <Heading
                  fontSize={{ base: "10px", md: "14px", lg: "18px" }}
                  fontWeight={"bold"}
                >
                  {order.items[0].product_name} X {order.items[0]?.quantity}
                </Heading>
                <Text
                  color={"gray-2"}
                  fontSize={{ base: "8px", md: "12px", lg: "14px" }}
                >
                  {t("orderNumber")} {order.reference}
                </Text>
              </Box>
              <Badge
                p={{ md: "6px 12px" }}
                rounded={"10px"}
                color="#1447E6"
                bg="#DBEAFE"
                fontSize={{ base: "7px", md: "14px" }}
              >
                {tStatus.has(order.status) ? tStatus(order.status) : order.status}
              </Badge>
            </HStack>
            <HStack justify={"space-between"}>
              <Text
                color={"gray-2"}
                fontSize={{ base: "8px", md: "12px", lg: "14px" }}
              >
                {fmtDate(order.placed_at, locale)}
              </Text>
              <Text
                fontSize={{ base: "10px", md: "14px", lg: "18px" }}
                fontWeight={"extrabold"}
                ms={"auto"}
              >
                {order.total.toLocaleString("en-US")} <CurrencySymbol />
              </Text>
              <Link href={`/profile/orders/${order.id}`}>
                <Button
                  h={{ base: "32px", md: "40px" }}
                  rounded="14px"
                  ms={{ md: "12px" }}
                  px={{ base: "4px", md: "12px" }}
                >
                  {t("viewDetails")}
                </Button>
              </Link>
            </HStack>
          </VStack>
        </HStack>
      ))}
      {paginationInfo && (
        <Pagination
          currentPage={paginationInfo.pagination.current_page}
          itemsCount={paginationInfo.pagination.total}
          pageSize={paginationInfo.pagination.per_page}
        />
      )}
    </VStack>
    </>
  );
}
