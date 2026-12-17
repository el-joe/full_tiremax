/** Branch times are Baghdad wall-clock, whatever time zone the visitor's device is in. */
export const fmtDate = (
  d: Date | string,
  locale: string,
  o: Intl.DateTimeFormatOptions = { day: "numeric", month: "short", year: "numeric" },
) =>
  new Intl.DateTimeFormat(locale === "ar" ? "ar-IQ-u-nu-latn" : "en-GB", { timeZone: "Asia/Baghdad", ...o }).format(new Date(d));

export const fmtTime = (d: Date | string, locale: string) =>
  fmtDate(d, locale, { hour: "2-digit", minute: "2-digit", hour12: true });
