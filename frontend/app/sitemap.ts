import type { MetadataRoute } from "next";
import { LOCALES, SITE_URL } from "@/helpers/seo";

export const revalidate = 3600;

const STATIC = ["", "/store", "/offers", "/services", "/services/reservation", "/articles", "/about-us", "/contact", "/compare", "/privacy-policy", "/termsAndConditions"];

async function api<T>(path: string): Promise<T | null> {
  try {
    const res = await fetch(`${process.env.NEXT_PUBLIC_BASE_API_URL}/${path}`, { headers: { Accept: "application/json" }, next: { revalidate } });
    return res.ok ? ((await res.json()) as T) : null;
  } catch {
    return null; // sitemap must still render if the API is down
  }
}

function entry(path: string, priority: number, lastModified?: string): MetadataRoute.Sitemap[number] {
  return {
    url: `${SITE_URL}/ar${path}`,
    lastModified: lastModified ? new Date(lastModified) : new Date(),
    priority,
    alternates: { languages: Object.fromEntries(LOCALES.map((l) => [l, `${SITE_URL}/${l}${path}`])) },
  };
}

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  type Page = { data: { id: number; updated_at?: string }[]; meta?: { pagination?: { last_page: number } } };
  const products: Page["data"] = [];
  for (let page = 1, last = 1; page <= last && page <= 50; page++) {
    const res = await api<Page>(`products?per_page=200&page=${page}`);
    if (!res) break;
    products.push(...res.data);
    last = res.meta?.pagination?.last_page ?? 1;
  }
  const articles = (await api<{ data: { slug: string; updated_at?: string }[] }>("articles?per_page=200"))?.data ?? [];

  return [
    ...STATIC.map((p) => entry(p, p === "" ? 1 : 0.7)),
    ...products.map((p) => entry(`/store/${p.id}`, 0.8, p.updated_at)),
    ...articles.map((a) => entry(`/articles/${a.slug}`, 0.5, a.updated_at)),
  ];
}
