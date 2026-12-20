import type { IBranch, IService } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

export const ARTICLE_IMG = "/images/about-hero.avif";

// shortcut: ServiceResource has no category, so the tabs are derived from slug/name keywords; use a real field once the API has one.
// "check" is tested first: an electrical/battery test is an inspection, not a battery job.
const GROUPS = {
  check: /check|inspect|test|diagnos|فحص/,
  tires: /tire|tyre|wheel|puncture|balanc|align|إطار|اطار|تاير|عجل|بلنص|ميزانية|بنچر/,
  batteries: /batter|بطاري/,
} as const;
export type ServiceGroup = keyof typeof GROUPS;
export const SERVICE_GROUPS: ServiceGroup[] = ["tires", "batteries", "check"]; // tab order of the prototype
export const groupOf = (s: IService) =>
  (Object.keys(GROUPS) as ServiceGroup[]).find((g) => GROUPS[g].test(`${s.slug} ${s.name}`.toLowerCase()));

const FALLBACK: Record<ServiceGroup | "other", string> = {
  tires: "/images/tireInstallationBg.avif",
  batteries: "/images/battaryInstallationBg.avif",
  check: "/images/serviceBanner.avif",
  other: "/images/maintenanceServicesBg.avif",
};
/** Service photo from the admin, else a neutral one for its type. */
export const serviceImg = (s: IService) =>
  s.image_url || (/balanc|align|بلنص|ميزانية|موازنة|زوايا/.test(`${s.slug} ${s.name}`) ? "/images/about.avif" : FALLBACK[groupOf(s) ?? "other"]);

/** Main branch (name, address, hours, map) from the admin; null when the API is down. */
export async function getMainBranch(): Promise<IBranch | null> {
  try {
    const { data } = await axiosInstance<{ data: IBranch[] }>("branches");
    return data.data.find((b) => b.is_main) ?? data.data[0] ?? null;
  } catch {
    return null;
  }
}

/** ["09:00", "18:00"] for today in Iraq, or null when the branch is closed today. */
export const todayHours = (b: IBranch): [string, string] | null => {
  const dow = new Date(new Date().toLocaleString("en-US", { timeZone: "Asia/Baghdad" })).getDay();
  const s = b.schedules?.find((x) => x.day_of_week === dow);
  return s && !s.is_closed && s.opens_at && s.closes_at ? [s.opens_at.slice(0, 5), s.closes_at.slice(0, 5)] : null;
};

export const mapUrl = (b: IBranch) =>
  b.latitude && b.longitude ? `https://www.google.com/maps?q=${b.latitude},${b.longitude}` : null;
