"use client";
import { label } from "@/helpers/label";
import { Box, Drawer, Heading, HStack, Portal, VStack } from "@chakra-ui/react";
import { useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useSearchParams } from "next/navigation";
import React, { useState } from "react";
import { LuX } from "react-icons/lu";
import { useSpecFilters } from "@/helpers/productFilters";
import axiosInstance from "@/utils/axiosInstance";
import { IBrand } from "@/types";
import { useProductFilterContext } from "@/providers/ProductFilterProvider";
import { SEARCH_TAB_PARAM, SEARCH_TAB_QUERY } from "@/helpers/searchTabs";
import FoundBySize from "@/components/shared/FilterBySize";
import FoundByVehicle from "@/components/shared/FilterByVehicle";
import RangeSlider from "@/components/ui/RangeSlider";
import { Chip, Segmented } from "./MobileStoreUi";

const MAX_PRICE = 999999; // same scale as the desktop Filters slider
const BADGES = ["best_seller", "new", "best_choice", "special_offer"];
// filters that only make sense for one search mode (mirrors shared/TabsFilterBy)
const VEHICLE_ONLY = [
  { targetEndpoint: "products", filterBy: "vehicle_id" },
  { targetEndpoint: "v", filterBy: "make" },
  { targetEndpoint: "v", filterBy: "model" },
  { targetEndpoint: "v", filterBy: "year" },
];
const SIZE_ONLY = [
  { targetEndpoint: "products", filterBy: "width" },
  { targetEndpoint: "products", filterBy: "aspect_ratio" },
  { targetEndpoint: "products", filterBy: "rim_diameter" },
];
// the shared size/vehicle selects are laid out for desktop: stack/shrink them for the sheet
const fieldsCss = (row: boolean) => ({
  "& > div": { flexWrap: row ? "nowrap" : "wrap", flexDirection: row ? "row" : "column", alignItems: "stretch", gap: "8px" },
  "& [data-scope=select][data-part=root]": { minW: "0" },
  "& [data-scope=field][data-part=root]": { minW: "0", flex: "1" },
  "& [data-scope=select][data-part=trigger]": { h: "48px", rounded: "12px", bg: "#F5F5F6", fontSize: "13px" },
});

const Section = ({ title, children }: { title: string; children: React.ReactNode }) => (
  <Box w="full">
    <Heading as="h3" fontSize="16px" fontWeight="800" mb="12px">
      {title}
    </Heading>
    {children}
  </Box>
);

/** M03: store filters as a bottom sheet; edits stay pending in the filter context until "show results". */
const MobileFiltersSheet = ({ open, onOpenChange }: { open: boolean; onOpenChange: (o: boolean) => void }) => {
  const t = useTranslations("mobileStore");
  const tm = useTranslations("mobile");
  const ts = useTranslations("store");
  const tn = useTranslations("newHome");
  const tl = useTranslations("labels");
  const rtl = useLocale() === "ar";
  const sp = useSearchParams();
  const { filters, setFilter, applyFilter, removeAllFilters } = useProductFilterContext();
  const specFilters = useSpecFilters();
  const val = (k: string) => filters.find((f) => f.filterBy === k)?.query ?? "";
  const toggle = (k: string, v: string) => setFilter({ targetEndpoint: "products", filterBy: k, query: val(k) === v ? "" : v });

  const [mode, setMode] = useState<"size" | "vehicle">(
    sp.get(SEARCH_TAB_PARAM) === SEARCH_TAB_QUERY.foundByVehicle || val("vehicle_id") ? "vehicle" : "size",
  );
  const [allBrands, setAllBrands] = useState(false);

  const { data: brands } = useQuery({
    queryKey: ["brandList"],
    queryFn: async () => (await axiosInstance<{ data: IBrand[] }>("brands")).data.data,
  });
  const origins = Array.from(new Set((brands ?? []).map((b) => b.country).filter(Boolean)));
  const year = new Date().getFullYear();
  const years = Array.from({ length: 8 }, (_, i) => String(year - i));
  const shownBrands = allBrands ? brands ?? [] : (brands ?? []).slice(0, 6);

  // live result count for the pending selection; plain fetch because axiosInstance re-applies the URL filters
  const qs = new URLSearchParams({ per_page: "1" });
  filters.filter((f) => f.targetEndpoint === "products" && f.query?.trim()).forEach((f) => qs.set(f.filterBy, f.query));
  const { data: count } = useQuery({
    queryKey: ["mStoreCount", qs.toString()],
    enabled: open,
    queryFn: async () => {
      const res = await fetch(`${process.env.NEXT_PUBLIC_BASE_API_URL}/products?${qs}`, { headers: { Accept: "application/json" } });
      return ((await res.json())?.meta?.pagination?.total as number) ?? null;
    },
  });

  const reset = () => {
    removeAllFilters([
      { targetEndpoint: "products", filterName: "type" },
      { targetEndpoint: "products", filterName: "search" },
      { targetEndpoint: "products", filterName: "sort" },
      { targetEndpoint: "products", filterName: "direction" },
    ]);
    onOpenChange(false);
  };

  return (
    <Drawer.Root open={open} onOpenChange={(e) => onOpenChange(e.open)} placement="bottom" lazyMount unmountOnExit>
      <Portal>
        <Drawer.Backdrop />
        <Drawer.Positioner>
          <Drawer.Content roundedTop="24px" maxH="90dvh" maxW="720px" mx="auto" bg="white" color="#18181B" dir={rtl ? "rtl" : "ltr"} data-testid="m-filters-sheet">
            <Box w="40px" h="4px" rounded="full" bg="#D4D4D8" mx="auto" mt="10px" aria-hidden />
            <Drawer.Header display="flex" alignItems="center" justifyContent="space-between" px="16px" pt="12px" pb="8px">
              <Drawer.Title fontSize="20px" fontWeight="800">
                {tm("filters")}
              </Drawer.Title>
              <HStack gap="4px">
                <Box as="button" {...{ type: "button" }} onClick={reset} color="#DC2626" fontSize="13px" fontWeight="700" px="8px" h="44px">
                  {ts("clearFilters")}
                </Box>
                <Drawer.CloseTrigger asChild position="static">
                  <Box as="button" {...{ type: "button" }} aria-label="close" w="44px" h="44px" rounded="full" bg="#F5F5F6" display="flex" alignItems="center" justifyContent="center">
                    <LuX size={20} />
                  </Box>
                </Drawer.CloseTrigger>
              </HStack>
            </Drawer.Header>
            <Drawer.Body px="16px" py="8px">
              <VStack gap="24px" align="stretch" pb="8px">
                <Section title={t("size")}>
                  <Segmented
                    mb="12px"
                    options={[
                      { value: "size", label: t("bySize") },
                      { value: "vehicle", label: t("byVehicle") },
                    ]}
                    value={mode}
                    onChange={(m) => {
                      if (m === mode) return;
                      setMode(m);
                      (m === "size" ? VEHICLE_ONLY : SIZE_ONLY).forEach((f) => setFilter({ ...f, query: "" }));
                    }}
                  />
                  <Box css={fieldsCss(mode === "size")}>{mode === "size" ? <FoundBySize /> : <FoundByVehicle />}</Box>
                </Section>

                {!!brands?.length && (
                  <Section title={ts("brand")}>
                    <HStack flexWrap="wrap" gap="8px">
                      {shownBrands.map((b) => (
                        <Chip key={b.id} active={val("brand_id") === String(b.id)} onClick={() => toggle("brand_id", String(b.id))}>
                          {b.name}
                        </Chip>
                      ))}
                      {brands.length > 6 && (
                        <Chip onClick={() => setAllBrands((v) => !v)} dir="ltr">
                          {allBrands ? t("less") : `+ ${brands.length - 6}`}
                        </Chip>
                      )}
                    </HStack>
                  </Section>
                )}

                <RangeSlider
                  step={0.5}
                  minStepsBetweenThumbs={8}
                  label={t("price")}
                  maxVal={MAX_PRICE}
                  defaultValue={[+(val("min_price") || 0), +(val("max_price") || MAX_PRICE)]}
                  onRangeChangeEnd={(v) => {
                    setFilter({ targetEndpoint: "products", filterBy: "min_price", query: v[0] ? String(v[0]) : "" });
                    setFilter({ targetEndpoint: "products", filterBy: "max_price", query: v[1] < MAX_PRICE ? String(v[1]) : "" });
                  }}
                />

                <Section title={tn("year")}>
                  <HStack flexWrap="wrap" gap="8px">
                    {years.map((y) => (
                      <Chip key={y} active={val("production_year") === y} onClick={() => toggle("production_year", y)}>
                        {y}
                      </Chip>
                    ))}
                  </HStack>
                </Section>

                {origins.length > 0 && (
                  <Section title={tn("origin")}>
                    <HStack flexWrap="wrap" gap="8px">
                      {origins.map((o) => (
                        <Chip key={o} active={val("origin") === o} onClick={() => toggle("origin", o)}>
                          {label(tl, o)}
                        </Chip>
                      ))}
                    </HStack>
                  </Section>
                )}

                {specFilters.map((f) => (
                  <Section key={f.key} title={f.title}>
                    <HStack flexWrap="wrap" gap="8px">
                      {f.options.map((o) => (
                        <Chip key={o.value} active={val(f.key) === o.value} onClick={() => toggle(f.key, o.value)}>
                          {o.label}
                        </Chip>
                      ))}
                    </HStack>
                  </Section>
                ))}

                <Section title={ts("filterBy")}>
                  <HStack flexWrap="wrap" gap="8px">
                    {BADGES.map((b) => (
                      <Chip key={b} active={val("badge") === b} onClick={() => toggle("badge", b)}>
                        {ts(b)}
                      </Chip>
                    ))}
                  </HStack>
                </Section>
              </VStack>
            </Drawer.Body>
            <Drawer.Footer gap="10px" px="16px" pt="12px" pb="calc(12px + env(safe-area-inset-bottom))" borderTop="1px solid #E7E7EA">
              <Box
                as="button"
                {...{ type: "button" }}
                data-testid="m-filters-apply"
                onClick={() => {
                  applyFilter();
                  onOpenChange(false);
                }}
                flex="2"
                h="52px"
                rounded="14px"
                bg="primary"
                color="#0E0E0E"
                fontSize="15px"
                fontWeight="800"
              >
                {typeof count === "number" ? t("showResults", { n: count }) : tm("applyFilters")}
              </Box>
              <Box as="button" {...{ type: "button" }} onClick={reset} flex="1" h="52px" rounded="14px" bg="#F5F5F6" fontSize="15px" fontWeight="800">
                {tm("reset")}
              </Box>
            </Drawer.Footer>
          </Drawer.Content>
        </Drawer.Positioner>
      </Portal>
    </Drawer.Root>
  );
};

export default MobileFiltersSheet;
