"use client";
import { useTranslations } from "next-intl";
import toast from "react-hot-toast";
import type { IProduct } from "@/types";
import { useAuthContext } from "@/providers/AuthProvider";
import { useFavContext } from "@/providers/FavProvider";
import { useLocalStore } from "@/hooks/useLocalStore";

const NONE: number[] = [];

/** Favourites: the account's list when signed in, otherwise kept on this device like the prototype. */
export function useFav() {
  const t = useTranslations("tm.catalog.favorites");
  const { isLogged } = useAuthContext();
  const server = useFavContext();
  const [ids, setIds] = useLocalStore<number[]>("tm_fav", NONE);
  if (isLogged) return { isFavorite: server.isFavorite, toggleFavorite: server.toggleFavorite, guestIds: null };
  return {
    isFavorite: (id: number) => ids.includes(id),
    toggleFavorite: (p: IProduct) => {
      const had = ids.includes(p.id);
      setIds(had ? ids.filter((x) => x !== p.id) : [...ids, p.id]);
      toast.success(t(had ? "removed" : "added"));
    },
    guestIds: ids,
  };
}
