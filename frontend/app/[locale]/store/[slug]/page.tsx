import type { Metadata } from "next";
import { cache } from "react";
import { notFound } from "next/navigation";
import { getLocale } from "next-intl/server";
import { alternates, SITE_URL, ogImage } from "@/helpers/seo";
import ProductView from "@/components/tm/product/ProductView";
import { IProduct, IProductReviewMeta, IReview } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

interface props {
  params: Promise<{ slug: string }>;
}

// unpriced / hidden products answer 404 from the API (audit C-01) -> real 404 page
const getProduct = cache(async (slug: string) => {
  const res = await axiosInstance<{ data: IProduct }>(`products/${slug}`).catch((e) => {
    if (e?.response?.status === 404) notFound();
    throw e;
  });
  return res.data.data;
});

export async function generateMetadata({ params }: props): Promise<Metadata> {
  const slug = (await params).slug;
  const p = await getProduct(slug);
  const locale = await getLocale();
  const size = p.tire_spec?.size_string;
  const title = [p.brand?.name, p.pattern_name || p.name, size].filter(Boolean).join(" ");
  const description = (p.short_description || p.description || title).replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim().slice(0, 158);
  const image = p.primary_image || p.images?.[0]?.url;
  return {
    title,
    description,
    alternates: alternates(`/store/${slug}`, locale),
    openGraph: { type: "website", title, description, url: `${SITE_URL}/${locale}/store/${slug}`, images: ogImage(image) },
  };
}

const page = async ({ params }: props) => {
  const slug = (await params).slug;
  const p = await getProduct(slug);
  const locale = await getLocale();
  const [{ data: reviewsData }, related] = await Promise.all([
    axiosInstance<{ data: IReview[]; meta: IProductReviewMeta }>(`reviews/${slug}`),
    axiosInstance<{ data: IProduct[] }>(`products/${slug}/related`)
      .then((r) => r.data.data ?? [])
      .catch(() => [] as IProduct[]),
  ]);
  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "Product",
    name: p.name,
    sku: p.sku,
    image: p.images?.map((i) => i.url).filter(Boolean),
    description: (p.short_description || p.description || p.name).replace(/<[^>]+>/g, " ").trim(),
    brand: p.brand ? { "@type": "Brand", name: p.brand.name } : undefined,
    offers: {
      "@type": "Offer",
      url: `${SITE_URL}/${locale}/store/${slug}`,
      priceCurrency: "IQD",
      price: p.effective_price,
      availability: p.in_stock ? "https://schema.org/InStock" : "https://schema.org/OutOfStock",
      itemCondition: "https://schema.org/NewCondition",
    },
    ...(reviewsData.meta?.rating_count ? { aggregateRating: { "@type": "AggregateRating", ratingValue: reviewsData.meta.rating_avg, reviewCount: reviewsData.meta.rating_count } } : {}),
  };
  return (
    <>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd).replace(/</g, "\\u003c") }} />
      <ProductView product={p} reviews={reviewsData.data} related={related} />
    </>
  );
};

export default page;
