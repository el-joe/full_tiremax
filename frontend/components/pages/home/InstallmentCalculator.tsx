"use client";
import { Box, Button, HStack, Input, Text, VStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useState } from "react";
import CurrencySymbol from "@/components/ui/CurrencySymbol";

type Props = { months: number[]; minDownPercent: number };

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");

const InstallmentCalculator = ({ months, minDownPercent }: Props) => {
  const t = useTranslations("newHome");
  const [price, setPrice] = useState("");
  const [m, setM] = useState(months.includes(6) ? 6 : months[0]);
  const total = Number(price.replace(/[^\d]/g, "")) || 0;
  const down = (total * minDownPercent) / 100;
  const monthly = total > 0 ? (total - down) / m : 0;
  return (
    <VStack align="stretch" gap="12px" bg="white" p="16px" rounded="20px" w="full" maxW="420px" color="black">
      <Box>
        <Text fontSize="12px" fontWeight="bold" mb="4px">{t("installPrice")}</Text>
        <Input
          inputMode="numeric" value={price} placeholder="1,000,000" aria-label={t("installPrice")}
          onChange={(e) => setPrice(e.target.value.replace(/[^\d]/g, "").replace(/\B(?=(\d{3})+(?!\d))/g, ","))}
        />
      </Box>
      <Box>
        <Text fontSize="12px" fontWeight="bold" mb="4px">{t("installMonths")}</Text>
        <HStack flexWrap="wrap" gap="8px">
          {months.map((x) => (
            <Button key={x} size="sm" variant={x === m ? "solid" : "outline"} color="black" onClick={() => setM(x)}>{x}</Button>
          ))}
        </HStack>
      </Box>
      <HStack justify="space-between" fontSize="13px">
        <Text>{t("installDown")} (<bdi dir="ltr">{minDownPercent}%</bdi>)</Text>
        <Text fontWeight="bold" data-testid="inst-down">{fmt(down)} <CurrencySymbol /></Text>
      </HStack>
      <HStack justify="space-between" bg="#F4F4F5" p="12px" rounded="12px">
        <Text fontWeight="bold">{t("installMonthly")}</Text>
        <Text fontWeight="800" fontSize="18px" data-testid="inst-monthly">{fmt(monthly)} <CurrencySymbol /></Text>
      </HStack>
      <Text fontSize="10px" color="gray.500">{t("installNote")}</Text>
    </VStack>
  );
};

export default InstallmentCalculator;
