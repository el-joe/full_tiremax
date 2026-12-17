"use client";
import { label } from "@/helpers/label";
import { EmptyState } from "@/components/mobile/pages/ui";
import { LuScale } from "react-icons/lu";
import { Box, Button, Center, HStack, Image, Spinner, Text, VStack } from "@chakra-ui/react";
import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { useCompare } from "@/hooks/useCompare";
import { useCartContext } from "@/providers/CartProvider";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { IProduct } from "@/types";

export default function CompareTable() {
  const t = useTranslations("compare");
  const tl = useTranslations("labels");
  const ti = useTranslations("productInsights");
  const { ids, remove, clear } = useCompare();
  const { addItem, existsInCart } = useCartContext();
  const { data, isLoading } = useQuery({
    queryKey: ["compare", ids],
    enabled: ids.length > 0,
    queryFn: async () => {
      const { data } = await axiosInstance<{ data: IProduct[] }>("products", {
        params: { ids },
      });
      return data.data;
    },
  });
  // keep the order the user added them in
  const products = ids.map((id) => data?.find((p) => p.id === id)).filter(Boolean) as IProduct[];

  if (!ids.length)
    return (
      <>
      <Box hideFrom="lg" maxW="720px" mx="auto">
        <EmptyState
          icon={<LuScale />}
          title={t("empty")}
          cta={
            <Link href="/store">
              <Button mt="6px" h="48px" px="28px" rounded="14px" fontWeight="800" bg="primary" color="#0E0E0E">{t("browse")}</Button>
            </Link>
          }
        />
      </Box>
      <VStack py="80px" gap="16px" hideBelow="lg">
        <Text color="gray-2">{t("empty")}</Text>
        <Link href="/store">
          <Button bg="primary" color="black" rounded="12px">{t("browse")}</Button>
        </Link>
      </VStack>
      </>
    );
  if (isLoading)
    return <Center py="80px"><Spinner size="xl" /></Center>;

  const price = (p: IProduct) => p.effective_price;
  const lowest = Math.min(...products.map(price));
  const rows: { label: string; value: (p: IProduct) => React.ReactNode; best?: (p: IProduct) => boolean }[] = [
    { label: t("brand"), value: (p) => p.brand?.name ?? "-" },
    { label: t("size"), value: (p) => p.tire_spec?.size_string ?? "-" },
    {
      label: t("price"),
      value: (p) => (<b>{price(p).toLocaleString("en-US")} <CurrencySymbol /></b>),
      best: (p) => products.length > 1 && price(p) === lowest,
    },
    { label: t("loadIndex"), value: (p) => p.tire_spec?.load_index ?? "-" },
    { label: t("speedRating"), value: (p) => p.tire_spec?.speed_rating ?? "-" },
    { label: t("usage"), value: (p) => label(tl, p.tire_spec?.usage_type) || "-" },
    { label: ti("noise"), value: (p) => (p.tire_spec?.noise_db ? ti("db", { n: p.tire_spec.noise_db }) : "-") },
    { label: ti("weight"), value: (p) => (p.tire_spec?.weight_kg ? ti("kg", { n: p.tire_spec.weight_kg }) : "-") },
    { label: ti("customerRating"), value: (p) => (p.rating_avg ? <bdi dir="ltr">★ {Number(p.rating_avg).toFixed(1)} ({p.reviews_count})</bdi> : "-") },
    { label: ti("installRow"), value: (p) => (p.installation_minutes ? ti("minutes", { n: p.installation_minutes }) : "-") },
    { label: t("stock"), value: (p) => (p.in_stock ? t("inStock") : t("outOfStock")) },
    { label: t("origin"), value: (p) => label(tl, p.brand?.country) || "-" },
    { label: t("productionYear"), value: (p) => p.manufacture_year ?? "-" },
    {
      label: t("warranty"),
      // manufacturer warranty first, else the agency warranty
      value: (p) => (p.manufacturer_warranty_months || p.agency_warranty_months)
        ? `${p.manufacturer_warranty_months || p.agency_warranty_months} ${t("months")}${!p.manufacturer_warranty_months ? ` (${t("agency")})` : ""}`
        : "-",
    },
  ];

  return (
    <Box>
      <HStack justify="space-between" mb={{ base: "12px", lg: "24px" }}>
        <Text color="gray-2" fontSize={{ base: "13px", lg: "inherit" }}>{t("subtitle")}</Text>
        <Button variant="outline" rounded="12px" color="black" borderColor="#D1D5DC" bg={{ base: "white", lg: "transparent" }} h={{ base: "44px", lg: "10" }} onClick={clear}>{t("clear")}</Button>
      </HStack>
      {/* below lg the table scrolls sideways inside its own card, never the page */}
      <Box overflowX="auto" data-scroll-x bg={{ base: "white", lg: "transparent" }} border={{ base: "1px solid #E7E7EA", lg: "none" }} rounded={{ base: "16px", lg: "0" }}>
        <Box as="table" w="full" minW="640px" borderCollapse="separate" css={{ "& td, & th": { padding: "14px 16px", textAlign: "start", verticalAlign: "middle" } }}>
          <thead>
            <tr>
              <th />
              {products.map((p) => (
                <th key={p.id}>
                  <VStack gap="8px" border="1px solid #E5E7EB" rounded="16px" p="16px">
                    {p.primary_image && <Image src={p.primary_image} alt={p.name} h="110px" objectFit="contain" />}
                    <Text fontWeight="bold">{p.name}</Text>
                    <Button
                      size="sm" bg="primary" color="black" rounded="12px"
                      disabled={!p.in_stock || existsInCart(p.id)}
                      onClick={() => addItem(p)}
                    >
                      {existsInCart(p.id) ? t("inCart") : t("addToCart")}
                    </Button>
                    <Button size="xs" variant="ghost" color="gray-2" onClick={() => remove(p.id)}>{t("remove")}</Button>
                  </VStack>
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {rows.map((r, i) => (
              <tr key={r.label} style={{ background: i % 2 ? "transparent" : "#F9FAFB" }}>
                <td><Text color="gray-2" fontWeight="bold" fontSize="13px">{r.label}</Text></td>
                {products.map((p) => (
                  <td key={p.id} style={r.best?.(p) ? { color: "#2E7D32", fontWeight: 700 } : undefined}>{r.value(p)}</td>
                ))}
              </tr>
            ))}
          </tbody>
        </Box>
      </Box>
    </Box>
  );
}
