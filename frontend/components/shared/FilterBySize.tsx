"use client";
import { SearchIcon } from "@/components/Icons";
import DropSelectList from "@/components/ui/DropSelectList";
import { Link } from "@/i18n/navigation";
import { buildStoreHref } from "@/helpers/searchTabs";
import { useProductFilterContext } from "@/providers/ProductFilterProvider";
import axiosInstance from "@/utils/axiosInstance";

import { Button, HStack } from "@chakra-ui/react";
import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";

type TSpecOptions = Record<"width" | "aspect_ratio" | "rim_diameter" | "load_index" | "speed_rating", { value: string; label: string }[]>;

const FoundBySize = ({ showButton }: { showButton?: boolean }) => {
  const t = useTranslations("home");
  const { applyFilter, getFiltersString } = useProductFilterContext();

  // option lists managed in admin → Tire specs (active values only)
  const { data: specs, isLoading: sizesIsLoading } = useQuery({
    queryKey: ["tireSpecOptions"],
    queryFn: async () => {
      const { data } = await axiosInstance<{ data: TSpecOptions }>("tire-specs/options");
      return data.data;
    },
  });
  const toList = (key: keyof TSpecOptions, prefix = "") =>
    (specs?.[key] ?? []).map((o) => ({ label: prefix + o.label, value: o.value }));

  return (
    <HStack
      gapX={{ base: "4px", md: "12px", xl: "24px" }}
      alignItems="end"
      flexWrap={"wrap"}
    >
      <DropFilterList
        list={toList("width")}
        label={t("width")}
        isLoading={sizesIsLoading}
        placeholder={t("selectWidth")}
        name="width"
      />
      <DropFilterList
        list={toList("aspect_ratio")}
        label={t("aspectRatio")}
        placeholder={t("selectAspectRatio")}
        isLoading={sizesIsLoading}
        name="aspect_ratio"
      />
      <DropFilterList
        list={toList("rim_diameter", "R")}
        label={t("rimDiameter")}
        placeholder={t("selectRimDiameter")}
        isLoading={sizesIsLoading}
        name="rim_diameter"
      />
      {showButton && (
        <Link href={buildStoreHref(getFiltersString(), "foundBySize")} passHref>
          <Button
            rounded={"12px"}
            type="submit"
            minW="200px"
            flex={1}
            fontSize={{ base: "12px" }}
            w={{ base: "full", md: "auto" }}
          >
            {t("findYourTireNow")} <SearchIcon />
          </Button>
        </Link>
      )}
    </HStack>
  );
};

export default FoundBySize;

type TDropFilterProps = {
  label: string;
  placeholder: string;
  name: string;
  list: { label: string; value: string; group?: string }[];
  isLoading?: boolean;
  grouped?: boolean;
};

const DropFilterList = ({
  label,
  placeholder,
  name,
  list,
  isLoading,
  grouped,
}: TDropFilterProps) => {
  const { setFilter, filters } = useProductFilterContext();
  const v = [filters.find((f) => f.filterBy === name)?.query as string];
  // const v = !!filters.find(f => f.filterBy === name)?.query ? [filters.find(f => f.filterBy === name)?.query as string] : undefined
  return (
    <DropSelectList
      isLoading={isLoading}
      list={list}
      grouped={grouped}
      label={label}
      placeholder={placeholder}
      name={name}
      containerProps={{ flex: 1 }}
      minW={"200px"}
      value={v}
      triggerProps={{ rounded: "12px" }}
      onValueChange={(d) =>
        setFilter({
          filterBy: name,
          query: d.value[0],
          targetEndpoint: "products",
        })
      }
    />
  );
};
