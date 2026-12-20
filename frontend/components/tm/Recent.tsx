"use client";
import { useEffect } from "react";
import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { readLocal, useLocalStore, writeLocal } from "@/hooks/useLocalStore";

export type SeenProduct = { id: number; name: string; size: string; image: string };
const KEY = "tm_seen";

/** Product pages render this to remember the last 5 products on the device (spec p.6). */
export function MarkSeen({ product }: { product: SeenProduct }) {
  useEffect(() => {
    writeLocal(KEY, [product, ...readLocal<SeenProduct[]>(KEY, []).filter((p) => p.id !== product.id)].slice(0, 5));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [product.id]);
  return null;
}

export default function Recent({ excludeId }: { excludeId?: number }) {
  const t = useTranslations("tm.shell");
  const [seen] = useLocalStore<SeenProduct[]>(KEY, []);
  const items = seen.filter((p) => p.id !== excludeId);
  if (!items.length) return null;
  return (
    <section style={{ margin: "28px auto" }}>
      <h2>{t("recent")}</h2>
      <div className="rxlist">
        {items.map((p) => (
          <Link key={p.id} href={`/store/${p.id}`} className="b">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img alt="" src={p.image} loading="lazy" />
            <span>
              <bdi>{p.name}</bdi>
              <small dir="ltr">{p.size}</small>
            </span>
          </Link>
        ))}
      </div>
    </section>
  );
}
