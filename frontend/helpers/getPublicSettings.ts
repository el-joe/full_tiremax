import axiosInstance from "@/utils/axiosInstance";

export type PublicSettings = {
  site_name: string | null;
  site_tagline: string | null;
  site_email: string | null;
  site_phone: string | null;
  whatsapp_number: string | null;
  address: string | null;
  whatsapp_default_message: string | null;
  whatsapp_url: string | null;
  whatsapp_url_fallback: string | null;
  whatsapp_button_enabled: boolean;
  social: Record<string, string | null>;
  announcement_enabled?: boolean;
  announcement_text?: string | null;
  announcement_link?: string | null;
  hero_media_type?: string | null;
  hero_image?: string | null;
  hero_video_url?: string | null;
  hero_video?: string | null;
  hero_poster?: string | null;
  about_title?: string | null;
  about_text?: string | null;
  about_image?: string | null;
  installments_count?: number | null;
  card_banner_1?: string | null;
  card_banner_2?: string | null;
  service_image_maintenance?: string | null;
  service_image_booking?: string | null;
  service_image_battery?: string | null;
  service_image_tire?: string | null;
  why_us_image_1?: string | null;
  why_us_image_2?: string | null;
  why_us_image_3?: string | null;
  google_reviews_url?: string | null;
  expert_call_url?: string | null;
  expert_whatsapp_url?: string | null;
  meta_pixel_id?: string | null;
  ga4_measurement_id?: string | null;
  gsc_verification?: string | null;
  // redesign 2026-12
  addon_product?: { id: number; name: string; price: number; image: string | null; stock: number } | null;
  installation_fee_per_tire?: number | null;
};

export async function getPublicSettings(): Promise<PublicSettings | null> {
  try {
    const res = await axiosInstance<{ data: PublicSettings }>(
      "settings/public",
    );
    return res?.data.data ?? null;
  } catch {
    return null;
  }
}
// export async function getPublicSettings(
//   locale: string,
// ): Promise<PublicSettings | null> {
//   try {
//     const res = await fetch(
//       `${process.env.NEXT_PUBLIC_BASE_API_URL}/settings/public`,
//       {
//         headers: { "x-locale": locale, Accept: "application/json" },
//         next: { revalidate: 60 },
//       },
//     );
//     if (!res.ok) return null;
//     const json = await res.json();
//     return json.data ?? null;
//   } catch {
//     return null;
//   }
// }
