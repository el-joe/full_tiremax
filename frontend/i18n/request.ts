import { getRequestConfig } from "next-intl/server";
import { hasLocale } from "next-intl";
import { routing } from "./routing";

export default getRequestConfig(async ({ requestLocale }) => {
  // Typically corresponds to the `[locale]` segment
  const requested = await requestLocale;
  const locale = hasLocale(routing.locales, requested)
    ? requested
    : routing.defaultLocale;

  // redesign 2026-12: one message file per area under locale/tm, exposed as the `tm.<area>` namespaces
  const areas = ["shell", "catalog", "product", "checkout", "pages", "account"] as const;
  const tm = Object.fromEntries(
    await Promise.all(
      areas.map(async (a) => [a, (await import(`../locale/tm/${a}.${locale}.json`)).default]),
    ),
  );
  return {
    locale,
    messages: { ...(await import(`../locale/${locale}.json`)).default, tm },
  };
});
