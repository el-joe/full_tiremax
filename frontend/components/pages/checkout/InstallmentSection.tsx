"use client";
import { Box, Button, Heading, HStack, Text, VStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { IBankDetails } from "@/types";

export interface IInstallmentConfig {
  enabled: boolean;
  min_down_percent: number;
  months: number[];
}
export const MAX_PROOF_MB = 5;

interface Props {
  config: IInstallmentConfig;
  total: number;
  downPayment: number;
  setDownPayment: (v: number) => void;
  months: number;
  setMonths: (v: number) => void;
  proof: File | null;
  setProof: (f: File | null) => void;
  bank?: IBankDetails;
  error?: string;
}

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");

export default function InstallmentSection({
  config, total, downPayment, setDownPayment, months, setMonths, proof, setProof, bank, error,
}: Props) {
  const t = useTranslations("cartAndPayment");
  const min = Math.ceil((total * config.min_down_percent) / 100);
  const monthly = Math.max(0, total - downPayment) / months;
  const bankRows: [string, string | undefined][] = [
    [t("bankName"), bank?.bank_name],
    [t("accountName"), bank?.account_name],
    [t("accountNumber"), bank?.account_number],
    ["IBAN", bank?.iban],
  ];
  return (
    <>
      <VStack align="stretch" gap={{ base: "16px", lg: "20px" }} p={{ base: "16px", lg: "32px" }} rounded={{ base: "18px", lg: "16px" }} bg={{ base: "white", lg: "transparent" }} border={{ base: "1px solid #E7E7EA", lg: "1px solid #E5E7EB" }} data-testid="installment-plan">
        <Heading fontSize={{ base: "16px", lg: "24px" }} fontWeight="extrabold">{t("installmentPlan")}</Heading>
        <Box>
          <Text fontWeight="bold" fontSize="13px" mb="6px">
            {t("downPayment")} ({t("minDownPayment", { percent: config.min_down_percent })}: {fmt(min)} <CurrencySymbol />)
          </Text>
          <input
            type="number"
            data-testid="down-payment"
            value={downPayment || ""}
            min={min}
            max={Math.max(total - 1, min)}
            onChange={(e) => setDownPayment(Number(e.target.value))}
            style={{ width: "100%", padding: 16, borderRadius: 16, border: "1px solid #D1D5DC", background: "#F9FAFB" }}
          />
        </Box>
        <Box>
          <Text fontWeight="bold" fontSize="13px" mb="6px">{t("numberOfMonths")}</Text>
          <HStack gap="12px" flexWrap="wrap">
            {config.months.map((m) => (
              <Button
                key={m} type="button" rounded="full" px="28px"
                bg={m === months ? "primary" : "#F9FAFB"} color="black"
                border="1px solid" borderColor={m === months ? "primary" : "#E5E7EB"}
                onClick={() => setMonths(m)}
              >
                {m} {t("months")}
              </Button>
            ))}
          </HStack>
        </Box>
        <VStack align="stretch" gap="0" border="1px solid #E5E7EB" rounded="12px" overflow="hidden">
          {[
            [t("dueToday"), fmt(downPayment)],
            [`${months} × ${t("monthly")}`, fmt(monthly)],
            [t("grandTotal"), fmt(total)],
          ].map(([l, v], i) => (
            <HStack key={l} justify="space-between" p="16px" bg={i === 2 ? "#F9FAFB" : "white"}>
              <Text>{l}</Text>
              <Text fontWeight="bold">{v} <CurrencySymbol /></Text>
            </HStack>
          ))}
        </VStack>
      </VStack>

      <VStack align="stretch" gap="16px" p={{ base: "16px", lg: "32px" }} rounded={{ base: "18px", lg: "16px" }} bg={{ base: "white", lg: "transparent" }} border={{ base: "1px solid #E7E7EA", lg: "1px solid #E5E7EB" }} data-testid="down-payment-proof">
        <Heading fontSize={{ base: "16px", lg: "24px" }} fontWeight="extrabold">{t("proofOfDownPayment")}</Heading>
        <Text fontSize="14px" color="gray-2">{t("transferDownPaymentTo", { amount: fmt(downPayment) })}</Text>
        <VStack align="stretch" gap="0" bg="#FFF8E1" border="1px solid" borderColor="primary" rounded="12px" p="16px" data-testid="bank-details">
          {bankRows.filter(([, v]) => v).map(([l, v]) => (
            <HStack key={l} justify="space-between" py="4px">
              <Text color="gray-2" fontSize="14px">{l}</Text>
              <Text fontWeight="bold" dir="ltr">{v}</Text>
            </HStack>
          ))}
          {!bank && <Text color="gray-2" fontSize="14px">{t("bankDetailsUnavailable")}</Text>}
        </VStack>
        <label style={{ cursor: "pointer" }}>
          <VStack
            gap="4px" p={{ base: "20px", lg: "32px" }} rounded="16px" border="2px dashed" borderColor="primary" bg="#FFFAF0" textAlign="center"
          >
            <Text fontWeight="bold">{proof ? proof.name : t("uploadProof")}</Text>
            <Text fontSize="12px" color="gray-2">JPG, PNG, PDF · max {MAX_PROOF_MB}MB</Text>
          </VStack>
          <input
            type="file" hidden data-testid="proof-input"
            accept="image/png,image/jpeg,application/pdf"
            onChange={(e) => setProof(e.target.files?.[0] ?? null)}
          />
        </label>
        {error && <Text color="red">{error}</Text>}
      </VStack>
    </>
  );
}
