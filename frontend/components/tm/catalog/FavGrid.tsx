"use client";
import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import type { IProduct } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { useFavContext } from "@/providers/FavProvider";
import { ProductGrid } from "../ProductCard";
import { useFav } from "./useFav";

export default function FavGrid() {
  const t = useTranslations("tm.catalog.favorites");
  const { favorites, favIsLoading } = useFavContext();
  const { guestIds } = useFav();
  // guests keep ids on the device; the cards themselves always come fresh from the catalogue
  const { data, isLoading } = useQuery({
    queryKey: ["fav-guest", guestIds],
    enabled: !!guestIds?.length,
    queryFn: async () => (await axiosInstance.get<{ data: IProduct[] }>("products", { params: { ids: guestIds } })).data.data,
  });
  if (guestIds ? isLoading : favIsLoading) return null;
  const list = guestIds ? (guestIds.map((id) => data?.find((p) => p.id === id)).filter(Boolean) as IProduct[]) : favorites;
  return list.length ? (
    <ProductGrid products={list} />
  ) : (
    <div className="panel center">
      <p>{t("empty")}</p>
      <Link className="b btn" href="/store">
        {t("browse")}
      </Link>
    </div>
  );
}
