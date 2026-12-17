"use client";
import { IOrder } from "@/types";
import { Heading, HStack, Text, VStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";

/** Where to transfer the money, shown until the payment is confirmed. */
export default function BankDetailsCard({ data }: { data: IOrder }) {
  const t = useTranslations("cartAndPayment");
  const bank = data.bank_details;
  if (!bank) return null;
  const rows = [
    [t("bankName"), bank.bank_name],
    [t("accountName"), bank.account_name],
    [t("accountNumber"), bank.account_number],
    ["IBAN", bank.iban],
    ["SWIFT", bank.swift],
  ].filter(([, v]) => v);
  return (
    <VStack
      align="stretch"
      gap="4px"
      bg="#FFF8E1"
      border="1px solid"
      borderColor="primary"
      rounded={{ base: "18px", lg: "12px" }}
      p={{ base: "16px", lg: "20px" }}
    >
      <Heading fontSize={{ base: "14px", lg: "18px" }} fontWeight="bold">
        {t("bankTransfer")}
      </Heading>
      <Text color="gray-2" fontSize={{ base: "13px", lg: "14px" }} mb="8px">
        {t("transferTotalTo", { amount: data.total.toLocaleString("en-US") })}
      </Text>
      {rows.map(([label, value]) => (
        <HStack key={label} justify="space-between" py="2px">
          <Text color="gray-2" fontSize="14px">
            {label}
          </Text>
          <Text fontWeight="bold" dir="ltr" overflowWrap="anywhere">
            {value}
          </Text>
        </HStack>
      ))}
    </VStack>
  );
}
