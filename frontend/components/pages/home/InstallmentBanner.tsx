import { Box, Heading, Text } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import axiosInstance from "@/utils/axiosInstance";
import Container from "@/components/ui/Container";
import InstallmentCalculator from "./InstallmentCalculator";

import { cache } from "react";

type Cfg = { enabled: boolean; months: number[]; min_down_percent: number };

export const getInstallments = cache(async (): Promise<Cfg | null> => {
  try {
    return (await axiosInstance<{ installments: Cfg }>("payment-gateways")).data.installments;
  } catch {
    return null;
  }
});

/** Installment strip + calculator; terms come from admin → Settings → Installments. */
const InstallmentBanner = async () => {
  const t = await getTranslations("newHome");
  const cfg = await getInstallments();
  if (!cfg?.enabled || !cfg.months.length) return null;
  const max = Math.max(...cfg.months);
  return (
    <Container roundedTop="0" py={{ base: "12px", md: "24px", xl: "32px" }}>
      <Box
        bg="primary" rounded="24px" p={{ base: "20px", md: "32px" }}
        display="flex" flexDirection={{ base: "column", lg: "row" }} gap="24px" alignItems="center" justifyContent="space-between"
        data-testid="installment-banner"
      >
        <Box>
          <Heading as="h2" fontSize={{ base: "20px", md: "32px" }} fontWeight="800" color="black" mb="8px">{t("installTitle")}</Heading>
          <Text color="black" fontSize={{ base: "13px", md: "16px" }}>{t("installDesc", { months: cfg.months.join(" / ") || max })}</Text>
        </Box>
        <InstallmentCalculator months={cfg.months} minDownPercent={cfg.min_down_percent} />
      </Box>
    </Container>
  );
};

export default InstallmentBanner;
