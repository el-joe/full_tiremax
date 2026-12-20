import type { Metadata } from "next";
import { getLocale, getTranslations } from "next-intl/server";

// Canonical host is the bare domain (audit H-04: www and non-www served duplicate copies)
export const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || "https://tiremaxiq.com").replace(/\/$/, "");
export const LOCALES = ["ar", "en"] as const;

/** canonical + hreflang for a locale-less path like "/store" */
export function alternates(path: string, locale: string): Metadata["alternates"] {
  const p = path === "/" ? "" : path;
  return {
    canonical: `${SITE_URL}/${locale}${p}`,
    languages: { ar: `${SITE_URL}/ar${p}`, en: `${SITE_URL}/en${p}`, "x-default": `${SITE_URL}/ar${p}` },
  };
}

/** Localized title/description/OG for a static page; keys live under "seo.<key>" in locale/*.json */
export async function pageMeta(key: string, path: string): Promise<Metadata> {
  const locale = await getLocale();
  const t = await getTranslations("seo");
  const title = t(`${key}.title`);
  const description = t(`${key}.description`);
  return {
    title,
    description,
    alternates: alternates(path, locale),
    openGraph: { title, description, url: `${SITE_URL}/${locale}${path === "/" ? "" : path}` },
  };
}

/** og:image for an uploaded (AVIF) image: a JPEG copy that social crawlers can read */
export function ogImage(url?: string | null) {
  if (!url) return undefined;
  const path = url.replace(/^https?:\/\/[^/]+/, "");
  return [{ url: `${SITE_URL}/api/og?src=${encodeURIComponent(path)}`, width: 1200, height: 630 }];
}
