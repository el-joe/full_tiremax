import axiosInstance from "@/utils/axiosInstance";
import type { IBrand } from "@/types";

/** Active brands (admin → Brands, ordered by sort order) for the header brands menu. */
export async function getBrands(): Promise<IBrand[]> {
  try {
    return (await axiosInstance<{ data: IBrand[] }>("brands")).data.data ?? [];
  } catch {
    return [];
  }
}
