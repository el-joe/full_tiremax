import { getLocale } from "next-intl/server";
import { redirect } from "@/i18n/navigation";

type Props = { searchParams: Promise<{ service_id?: string | string[] }> };

// Booking moved into a dialog on /services; old links (?service_id=) open it for that service.
export default async function page({ searchParams }: Props) {
  const { service_id } = await searchParams;
  const query = typeof service_id === "string" ? { service_id } : {};
  redirect({ href: { pathname: "/services", query }, locale: await getLocale() });
}
