"use client";
import { Box, HStack, Input, VStack } from "@chakra-ui/react";
import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import React, { useState } from "react";
import { LuSearch, LuSlidersHorizontal, LuX } from "react-icons/lu";
import axiosInstance from "@/utils/axiosInstance";
import { IBrand } from "@/types";
import { fk, useStoreUrl } from "./storeUrl";
import { Segmented } from "./MobileStoreUi";
import MobileFiltersSheet from "./MobileFiltersSheet";

const fmt = (n: number) => Math.round(n).toLocaleString("en-US");

/** M02 top of the light sheet: search + filter button, type tabs and removable active-filter chips. */
const MobileStoreToolbar = (props: React.ComponentProps<typeof VStack>) => {
  const t = useTranslations("mobileStore");
  const tm = useTranslations("mobile");
  const ts = useTranslations("store");
  const { sp, update } = useStoreUrl();
  const [q, setQ] = useState(sp.get(fk("search")) ?? "");
  const [open, setOpen] = useState(false);
  const { data: brands } = useQuery({
    queryKey: ["brandList"],
    queryFn: async () => (await axiosInstance<{ data: IBrand[] }>("brands")).data.data,
  });

  const get = (k: string) => sp.get(fk(k)) ?? "";
  const search = (value: string) =>
    update((p) => (value.trim() ? p.set(fk("search"), value.trim()) : p.delete(fk("search"))));

  // applied filters (from the URL), each chip removes its own keys
  const chips: { label: string; keys: string[] }[] = [];
  if (get("width") || get("aspect_ratio") || get("rim_diameter"))
    chips.push({
      label: `${get("width") || "–"}/${get("aspect_ratio") || "–"}R${get("rim_diameter") || "–"}`,
      keys: ["width", "aspect_ratio", "rim_diameter"].map((k) => fk(k)),
    });
  if (get("vehicle_id"))
    chips.push({ label: t("vehicle"), keys: [fk("vehicle_id"), fk("make", "v"), fk("model", "v"), fk("year", "v")] });
  if (get("brand_id"))
    chips.push({ label: brands?.find((b) => String(b.id) === get("brand_id"))?.name ?? ts("brand"), keys: [fk("brand_id")] });
  if (+get("min_price") > 0 || (get("max_price") && +get("max_price") < 999999))
    chips.push({ label: `${fmt(+get("min_price"))} – ${fmt(+get("max_price") || 999999)}`, keys: [fk("min_price"), fk("max_price")] });
  if (get("production_year")) chips.push({ label: get("production_year"), keys: [fk("production_year")] });
  if (get("origin")) chips.push({ label: get("origin"), keys: [fk("origin")] });
  if (get("badge")) chips.push({ label: ts.has(get("badge")) ? ts(get("badge")) : get("badge"), keys: [fk("badge")] });

  return (
    <VStack align="stretch" gap="14px" {...props}>
      <HStack gap="10px">
        <HStack
          as="form"
          {...{ role: "search" }}
          onSubmit={(e: React.FormEvent) => {
            e.preventDefault();
            search(q);
          }}
          flex="1"
          minW="0"
          h="52px"
          px="14px"
          gap="8px"
          bg="white"
          border="1px solid #E7E7EA"
          rounded="14px"
          color="#71717A"
        >
          <LuSearch size={20} aria-hidden />
          <Input
            unstyled
            flex="1"
            minW="0"
            h="full"
            type="search"
            enterKeyHint="search"
            value={q}
            onChange={(e) => setQ(e.target.value)}
            placeholder={t("searchPlaceholder")}
            aria-label={ts("search")}
            fontSize="14px"
            color="#18181B"
            _placeholder={{ color: "#A1A1AA" }}
          />
          {q && (
            <Box
              as="button"
              {...{ type: "button" }}
              aria-label={t("clear")}
              onClick={() => {
                setQ("");
                search("");
              }}
            >
              <LuX size={18} />
            </Box>
          )}
        </HStack>
        <Box
          as="button"
          {...{ type: "button" }}
          aria-label={tm("filters")}
          data-testid="m-filters-open"
          onClick={() => setOpen(true)}
          position="relative"
          w="52px"
          h="52px"
          flexShrink={0}
          rounded="14px"
          bg="#0E0E0E"
          color="white"
          display="flex"
          alignItems="center"
          justifyContent="center"
        >
          <LuSlidersHorizontal size={22} />
          {chips.length > 0 && (
            <Box position="absolute" top="-6px" insetEnd="-6px" minW="20px" h="20px" px="4px" rounded="full" bg="primary" color="#0E0E0E" fontSize="11px" fontWeight="800" display="flex" alignItems="center" justifyContent="center">
              {chips.length}
            </Box>
          )}
        </Box>
      </HStack>

      <Segmented
        bg="transparent"
        p="0"
        options={[
          { value: "", label: ts("all") },
          { value: "tire", label: ts("tires") },
          { value: "battery", label: ts("batteries") },
        ]}
        value={get("type")}
        onChange={(v) => update((p) => (v ? p.set(fk("type"), v) : p.delete(fk("type"))))}
      />

      {chips.length > 0 && (
        <HStack gap="8px" overflowX="auto" mx="-16px" px="16px" css={{ scrollbarWidth: "none" }}>
          {chips.map((c) => (
            <Box
              key={c.label + c.keys[0]}
              as="button"
              {...{ type: "button" }}
              aria-label={`${t("remove")} ${c.label}`}
              onClick={() => update((p) => c.keys.forEach((k) => p.delete(k)))}
              display="inline-flex"
              alignItems="center"
              gap="6px"
              h="40px"
              px="12px"
              flexShrink={0}
              rounded="full"
              bg="#FFF6DB"
              border="1px solid #FDB604"
              color="#18181B"
              fontSize="13px"
              fontWeight="700"
              whiteSpace="nowrap"
            >
              <LuX size={16} />
              <span dir="auto">{c.label}</span>
            </Box>
          ))}
        </HStack>
      )}
      <MobileFiltersSheet open={open} onOpenChange={setOpen} />
    </VStack>
  );
};

export default MobileStoreToolbar;
