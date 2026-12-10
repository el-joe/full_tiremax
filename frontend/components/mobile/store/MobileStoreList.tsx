"use client";
import { Box, HStack, NativeSelect, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import React from "react";
import { fk, PAGE_PREFIX, useStoreUrl } from "./storeUrl";

// value = "<sort>:<direction>", both understood by the products API
const SORTS = [
  ["", "sortDefault"],
  ["created_at:desc", "sortNewest"],
  ["price:asc", "sortPriceLow"],
  ["price:desc", "sortPriceHigh"],
  ["real_sales_count:desc", "sortBestSelling"],
  ["expert_rating:desc", "sortTopRated"],
] as const;

/** M02: "{n} products" + sort select above the grid. */
export const MobileResultsBar = ({ total, ...rest }: { total: number } & React.ComponentProps<typeof HStack>) => {
  const t = useTranslations("mobileStore");
  const tm = useTranslations("mobile");
  const { sp, update } = useStoreUrl();
  const sort = sp.get(fk("sort")) ? `${sp.get(fk("sort"))}:${sp.get(fk("direction")) ?? "asc"}` : "";
  return (
    <HStack justify="space-between" {...rest}>
      <Text fontSize="13px" color="#71717A" fontWeight="700">
        {tm("results", { n: total })}
      </Text>
      <NativeSelect.Root size="sm" w="auto" variant="plain">
        <NativeSelect.Field
          aria-label={t("sort")}
          value={sort}
          onChange={(e) => {
            const [s, d] = e.target.value.split(":");
            update((p) => {
              if (s) {
                p.set(fk("sort"), s);
                p.set(fk("direction"), d);
              } else {
                p.delete(fk("sort"));
                p.delete(fk("direction"));
              }
            });
          }}
          fontSize="13px"
          fontWeight="800"
          color="#18181B"
          h="44px"
          pe="28px"
        >
          {SORTS.map(([v, k]) => (
            <option key={k} value={v}>
              {t(k)}
            </option>
          ))}
        </NativeSelect.Field>
        <NativeSelect.Indicator />
      </NativeSelect.Root>
    </HStack>
  );
};

/** M02 "load more": grows the API page size instead of paging, so the grid keeps what is already shown. */
export const MobileLoadMore = ({ shown, total, ...rest }: { shown: number; total: number } & React.ComponentProps<typeof Box>) => {
  const t = useTranslations("mobileStore");
  const { update } = useStoreUrl();
  if (!total || shown >= total) return null;
  return (
    <Box
      as="button"
      {...{ type: "button" }}
      data-testid="m-load-more"
      onClick={() =>
        update((p) => {
          p.delete(`${PAGE_PREFIX}_page`);
          p.set(`${PAGE_PREFIX}_per_page`, String(shown + 15));
        }, true)
      }
      w="full"
      h="52px"
      rounded="14px"
      bg="white"
      border="1px solid #E7E7EA"
      color="#0E0E0E"
      fontSize="15px"
      fontWeight="800"
      {...rest}
    >
      {t("loadMore")}
    </Box>
  );
};
