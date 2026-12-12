"use client";
import { label as dataLabel } from "@/helpers/label";
import { Box, Heading, HStack, NativeSelect } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useQuery } from "@tanstack/react-query";
import axiosInstance from "@/utils/axiosInstance";
import { IBrand } from "@/types";
import { useProductFilterContext } from "@/providers/ProductFilterProvider";

/** Extra store filters: country of origin (brand country) and production year. */
const OriginYearFilters = () => {
  const t = useTranslations("newHome");
  const tl = useTranslations("labels");
  const { filters, setFilter } = useProductFilterContext();
  const { data: brands } = useQuery({
    queryKey: ["brandList"],
    queryFn: async () => (await axiosInstance<{ data: IBrand[] }>("brands")).data.data,
  });
  const origins = Array.from(new Set((brands ?? []).map((b) => b.country).filter(Boolean)));
  const year = new Date().getFullYear();
  const years = Array.from({ length: 8 }, (_, i) => String(year - i));
  const val = (k: string) => filters.find((f) => f.filterBy === k)?.query ?? "";
  const field = (label: string, key: string, options: string[]) => (
    <Box w="full">
      <Heading fontSize="14px" fontWeight="semibold" mb="8px">{label}</Heading>
      <NativeSelect.Root>
        <NativeSelect.Field
          value={val(key)} aria-label={label}
          onChange={(e) => setFilter({ targetEndpoint: "products", filterBy: key, query: e.target.value })}
        >
          <option value="">{t("any")}</option>
          {options.map((o) => <option key={o} value={o}>{key === "origin" ? dataLabel(tl, o) : o}</option>)}
        </NativeSelect.Field>
        <NativeSelect.Indicator />
      </NativeSelect.Root>
    </Box>
  );
  return (
    <HStack w="full" gap="12px" alignItems="start" data-testid="origin-year-filters">
      {origins.length > 0 && field(t("origin"), "origin", origins as string[])}
      {field(t("year"), "production_year", years)}
    </HStack>
  );
};

export default OriginYearFilters;
