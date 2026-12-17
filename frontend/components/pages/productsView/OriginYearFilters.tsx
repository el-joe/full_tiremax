"use client";
import { label as dataLabel } from "@/helpers/label";
import { Box, Heading, NativeSelect, SimpleGrid } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useQuery } from "@tanstack/react-query";
import axiosInstance from "@/utils/axiosInstance";
import { IBrand } from "@/types";
import { useSpecFilters } from "@/helpers/productFilters";
import { useProductFilterContext } from "@/providers/ProductFilterProvider";

/** Extra store filters: country of origin (brand country), production year, and the tire specs/rating/stock ones. */
const OriginYearFilters = () => {
  const t = useTranslations("newHome");
  const tl = useTranslations("labels");
  const { filters, setFilter } = useProductFilterContext();
  const specFilters = useSpecFilters();
  const { data: brands } = useQuery({
    queryKey: ["brandList"],
    queryFn: async () => (await axiosInstance<{ data: IBrand[] }>("brands")).data.data,
  });
  const origins = Array.from(new Set((brands ?? []).map((b) => b.country).filter(Boolean)));
  const year = new Date().getFullYear();
  const years = Array.from({ length: 8 }, (_, i) => String(year - i));
  const val = (k: string) => filters.find((f) => f.filterBy === k)?.query ?? "";
  const field = (label: string, key: string, options: { value: string; label: string }[]) => (
    <Box key={key} minW="0">
      <Heading fontSize="14px" fontWeight="semibold" mb="8px">{label}</Heading>
      <NativeSelect.Root>
        <NativeSelect.Field
          value={val(key)} aria-label={label}
          onChange={(e) => setFilter({ targetEndpoint: "products", filterBy: key, query: e.target.value })}
        >
          <option value="">{t("any")}</option>
          {options.map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
        </NativeSelect.Field>
        <NativeSelect.Indicator />
      </NativeSelect.Root>
    </Box>
  );
  return (
    <SimpleGrid w="full" columns={2} gap="12px" data-testid="origin-year-filters">
      {origins.length > 0 && field(t("origin"), "origin", origins.map((o) => ({ value: o, label: dataLabel(tl, o) })))}
      {field(t("year"), "production_year", years.map((y) => ({ value: y, label: y })))}
      {specFilters.map((f) => field(f.title, f.key, f.options))}
    </SimpleGrid>
  );
};

export default OriginYearFilters;
