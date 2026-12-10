"use client";
import MobileProductCard from "@/components/mobile/MobileProductCard";
import Countdown from "@/components/pages/home/Countdown";
import { IProduct } from "@/types";
import { Box, Grid, HStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useState } from "react";

type F = "all" | "tire" | "battery";

/** Hot offers: type chips + 2-column (3 on tablet) grid; flash sales keep their countdown. */
const MobileOffersGrid = ({ items }: { items: IProduct[] }) => {
  const tm = useTranslations("mobile");
  const tn = useTranslations("newHome");
  const [f, setF] = useState<F>("all");
  const chips: [F, string][] = [
    ["all", tn("any")],
    ["tire", tm("tires")],
    ["battery", tm("batteries")],
  ];
  // a type chip only shows when it has offers
  const visibleChips = chips.filter(([k]) => k === "all" || items.some((p) => p.type === k));
  const shown = f === "all" ? items : items.filter((p) => p.type === f);
  return (
    <>
      {visibleChips.length > 2 && (
        <HStack gap="8px" mb="14px" flexWrap="wrap">
          {visibleChips.map(([k, label]) => (
            <Box
              key={k}
              as="button"
              {...{ type: "button" }}
              aria-pressed={f === k}
              onClick={() => setF(k)}
              h="40px"
              px="18px"
              rounded="full"
              fontSize="13px"
              fontWeight="700"
              bg={f === k ? "#0E0E0E" : "white"}
              color={f === k ? "white" : "#18181B"}
              border="1px solid"
              borderColor={f === k ? "#0E0E0E" : "#E7E7EA"}
            >
              {label}
            </Box>
          ))}
        </HStack>
      )}
      <Grid templateColumns={{ base: "repeat(2, minmax(0,1fr))", md: "repeat(3, minmax(0,1fr))" }} gap="14px">
        {shown.map((p) => (
          <Box key={p.id} display="flex" flexDirection="column" gap="6px">
            <MobileProductCard product={p} w="full" flex="1" />
            {p.flash_sale && <Countdown endsAt={p.flash_sale.ends_at} />}
          </Box>
        ))}
      </Grid>
    </>
  );
};

export default MobileOffersGrid;
