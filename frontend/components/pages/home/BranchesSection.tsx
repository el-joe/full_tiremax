import Container from "@/components/ui/Container";
import { IBranch } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Heading, Link as CLink, Text, VStack } from "@chakra-ui/react";
import { getTranslations } from "next-intl/server";
import { cache } from "react";

export const getBranches = cache(async (): Promise<IBranch[]> => {
  try {
    return (await axiosInstance<{ data: IBranch[] }>("branches")).data.data;
  } catch {
    return [];
  }
});

export const hhmm = (s: string | null) => (s ? s.slice(0, 5) : "");

const BranchesSection = async () => {
  const t = await getTranslations("newHome");
  const branches = await getBranches();
  if (!branches.length) return null;
  return (
    <Container roundedTop="0" data-testid="branches-section">
      <Heading as="h2" fontWeight="700" fontSize={{ base: "18px", md: "36px" }} mb={{ base: "16px", md: "32px" }}>{t("ourBranches")}</Heading>
      {/* audit M-03: one branch spans the row instead of leaving two empty columns */}
      <Box display="grid" gridTemplateColumns={{ base: "1fr", md: `repeat(${Math.min(branches.length, 2)},1fr)`, xl: `repeat(${Math.min(branches.length, 3)},1fr)` }} gap="20px">
        {branches.map((b) => {
          const open = b.schedules?.find((s) => !s.is_closed && s.opens_at);
          // no coordinates yet -> locate by address so the card never shows an empty map area
          const q = b.latitude && b.longitude ? `${b.latitude},${b.longitude}` : b.address ? encodeURIComponent(`${b.name} ${b.address}`) : null;
          return (
            <VStack key={b.id} align="stretch" border="1px solid #E4E4E7" rounded="24px" overflow="hidden" gap="0">
              {q && (
                <iframe
                  title={b.name} loading="lazy" width="100%" height={branches.length === 1 ? "260" : "160"} style={{ border: 0 }}
                  src={`https://www.google.com/maps?q=${q}&z=15&output=embed`}
                />
              )}
              <VStack align="start" p="16px" gap="6px">
                <Text fontWeight="bold" fontSize="18px">{b.name}</Text>
                <Text fontSize="14px" color="gray.600">{b.address}</Text>
                {b.phone && <CLink href={`tel:${b.phone}`} dir="ltr" fontSize="14px">{b.phone}</CLink>}
                {open && <Text fontSize="13px">{t("openNow")}: {hhmm(open.opens_at)} - {hhmm(open.closes_at)}</Text>}
                {b.description && <Text fontSize="13px" color="gray.600" lineClamp={2}>{b.description}</Text>}
                {q && (
                  <CLink href={`https://www.google.com/maps?q=${q}`} target="_blank" rel="noopener noreferrer" color="primary" fontWeight="bold" fontSize="14px">
                    {t("viewMap")}
                  </CLink>
                )}
              </VStack>
            </VStack>
          );
        })}
      </Box>
    </Container>
  );
};

export default BranchesSection;
