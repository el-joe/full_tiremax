"use client";
import useApiFilter from "@/hooks/useApiFilter";
import { Box, Button, Heading, HStack, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { MobileOrderChips } from "@/components/mobile/pages/MobileProfileLists";

const statusFilter = [
  {
    id: 1,
    label: "processing",
    value: "processing",
  },
  {
    id: 2,
    label: "onTheWay",
    value: "on_the_way",
  },
  {
    id: 3,
    label: "delivered",
    value: "delivered",
  },
  {
    id: 4,
    label: "cancelled",
    value: "cancelled",
  },
];

export default function OrdersHeader({ ordersCount }: { ordersCount: number }) {
  const t = useTranslations("profile");
  const { applyFilter, filters } = useApiFilter();
  const activeStatus = filters.find((e) => e.filterBy === "status")?.query;
  return (
    <>
    <MobileOrderChips />
    <HStack
      hideBelow="lg"
      justify={"space-between"}
      p={{ base: "10px", md: "16px", lg: "24px" }}
      border={"1px solid #E5E7EB"}
      rounded={"16px"}
      shadow={"0 1px 2px -1px #0000001A, 0 1px 3px 0px #0000001A"}
    >
      <Box>
        <Heading
          pb={"8px"}
          fontSize={{ base: "16px", md: "18px", lg: "30px" }}
          fontWeight={"bold"}
        >
          {t("orders")}
        </Heading>
        <Text
          color={"gray-2"}
          fontSize={{ base: "8px", md: "12px", lg: "16px" }}
        >
          {t("youHave")} {ordersCount} {t("order")}
        </Text>
      </Box>
      <HStack gap={{ base: "4px", md: "8px" }}>
        <Button
          bg={
            !filters.find((e) => e.filterBy === "status") ? "primary" : "gray-4"
          }
          color={
            !filters.find((e) => e.filterBy === "status") ? "black" : "gray-2"
          }
          boxShadow={
            !filters.find((e) => e.filterBy === "status")
              ? "0 2px 4px -2px #0000001A, 0 4px 6px -1px #0000001A"
              : "unset"
          }
          onClick={() =>
            applyFilter({
              filterBy: "status",
              query: "",
              targetEndpoint: "orders",
            })
          }
          fontSize={{ base: "8px", md: "12px", lg: "16px" }}
          p={{ base: "4px", md: "8px", lg: "12px" }}
          h="auto"
        >
          {t("all")}
        </Button>
        {statusFilter.map((f) => (
          <Button
            key={f.id}
            bg={activeStatus === f.value ? "primary" : "gray-4"}
            color={
              activeStatus === f.value ? "black" : "gray-2"
            }
            boxShadow={
              activeStatus === f.value
                ? "0 2px 4px -2px #0000001A, 0 4px 6px -1px #0000001A"
                : "unset"
            }
            onClick={() =>
              applyFilter({
                filterBy: "status",
                query: f.value,
                targetEndpoint: "orders",
              })
            }
            fontSize={{ base: "8px", md: "12px", lg: "16px" }}
            minW={"auto"}
            p={{ base: "4px", md: "8px", lg: "12px" }}
            h="auto"
          >
            {t(f.label)}
          </Button>
        ))}
      </HStack>
    </HStack>
    </>
  );
}
