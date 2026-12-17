import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { label } from "@/helpers/label";
import axiosInstance from "@/utils/axiosInstance";

const USAGES = ["summer", "winter", "all-season", "all-terrain", "off-road", "highway", "comfort", "sport"];

/** Usage, speed, noise, rating and stock filters, shared by the desktop sidebar and the mobile sheet. */
export const useSpecFilters = () => {
  const t = useTranslations("filtersExtra");
  const tl = useTranslations("labels");
  // same query (and cache) as the size filter
  const { data: specs } = useQuery({
    queryKey: ["tireSpecOptions"],
    queryFn: async () =>
      (await axiosInstance<{ data: Record<string, { value: string; label: string }[]> }>("tire-specs/options")).data.data,
  });
  return [
    { key: "usage_type", title: t("usage"), options: USAGES.map((value) => ({ value, label: label(tl, value) })) },
    { key: "speed_rating", title: t("speed"), options: specs?.speed_rating ?? [] },
    { key: "max_noise", title: t("noise"), options: ["68", "70", "72"].map((value) => ({ value, label: t("upToDb", { n: value }) })) },
    { key: "min_rating", title: t("rating"), options: ["4", "3"].map((value) => ({ value, label: t("starsUp", { n: value }) })) },
    { key: "in_stock", title: t("availability"), options: [{ value: "1", label: t("inStock") }] },
  ].filter((f) => f.options.length > 0);
};
