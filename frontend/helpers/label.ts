/** Data values stored in English (country, usage, badge, gateway) shown in the UI language; unknown values pass through (audit M-07). */
type T = { has: (k: string) => boolean; (k: string): string };
export const label = (t: T, value?: string | null, fallback?: string | null) =>
  value && !value.includes(".") && t.has(value.trim()) ? t(value.trim()) : (fallback ?? value ?? "");
