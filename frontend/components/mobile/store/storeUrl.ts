"use client";
import { useSearchParams } from "next/navigation";
import { usePathname, useRouter } from "@/i18n/navigation";

const FILTER_PREFIX = process.env.NEXT_PUBLIC_FILTER_PREFIX ?? "filter";
export const PAGE_PREFIX = process.env.NEXT_PUBLIC_PAGINATION_PREFIX ?? "paginate";

/** URL key of a store filter, same format as hooks/useApiFilter. */
export const fk = (name: string, endpoint = "products") => `${FILTER_PREFIX}_${endpoint}_${name}`;

/** Edit the store URL directly (several keys at once); a changed filter set drops the page params. */
export const useStoreUrl = () => {
  const sp = useSearchParams();
  const router = useRouter();
  const pathname = usePathname();
  const update = (edit: (p: URLSearchParams) => void, keepPage = false) => {
    const p = new URLSearchParams(sp.toString());
    edit(p);
    if (!keepPage) [...p.keys()].filter((k) => k.startsWith(`${PAGE_PREFIX}_`)).forEach((k) => p.delete(k));
    const q = p.toString();
    router.push(q ? `${pathname}?${q}` : pathname, { scroll: false });
  };
  return { sp, update };
};
