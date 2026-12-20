import { pic } from "@/helpers/pic";
import { cache } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getLocale, getTranslations } from "next-intl/server";
import { alternates, ogImage } from "@/helpers/seo";
import { Link } from "@/i18n/navigation";
import { IService } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { WaLead } from "@/components/tm/TmProvider";
import { Ico } from "@/components/tm/ui";
import { Crumb } from "@/components/tm/pages/Inf";
import { WaButton } from "@/components/tm/pages/bits";
import { BookButton, Fee } from "@/components/tm/pages/Services";
import { getMainBranch, groupOf, serviceImg } from "@/components/tm/pages/lib";

type Props = { params: Promise<{ slug: string }> };

const load = cache(async (slug: string): Promise<IService | null> => {
  try {
    return (await axiosInstance<{ data: IService }>(`services/${encodeURIComponent(slug)}`)).data.data;
  } catch {
    // GET services/{slug} is new in the redesign contract; older APIs only have the list
    try {
      return (await axiosInstance<{ data: IService[] }>("services")).data.data.find((s) => s.slug === slug) ?? null;
    } catch {
      return null;
    }
  }
});

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const s = await load(slug);
  if (!s) return {};
  return {
    title: s.name,
    description: s.description || undefined,
    alternates: alternates(`/services/${slug}`, await getLocale()),
    openGraph: { title: s.name, images: ogImage(s.image_url) },
  };
}

export default async function ServicePage({ params }: Props) {
  const s = await load((await params).slug);
  if (!s) notFound();
  const t = await getTranslations("tm.pages");
  const branch = await getMainBranch();
  const body = s.long_description || s.description;
  const group = groupOf(s);
  const faqs = s.faqs ?? [];
  return (
    <div className="tm tm-page">
      <WaLead text={t("services.leadOne", { name: s.name })} />
      <Crumb className="crumb" trail={[["/", t("home")], ["/services", t("services.crumb")], s.name]} />
      <section className="panel sv-info">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img className="sv-pic" {...pic(serviceImg(s), "big", true)} alt={s.name} />
        <div>
          {branch && <span className="muted">{[branch.name, branch.address].filter(Boolean).join(" · ")}</span>}
          <h1>{s.name}</h1>
          <p>{s.description}</p>
          <div className="sv-fee">
            <Fee s={s} />
          </div>
          <div className="sv-row">
            <BookButton service={s} label={t("services.book")} />
            <WaButton label={t("wa")} />
          </div>
        </div>
      </section>
      {(body || faqs.length > 0 || s.video) && (
        <div className={s.video ? "split" : "sub"}>
          <section className="panel sv-desc">
            <h2>{t("services.includes")}</h2>
            {body && <p style={{ whiteSpace: "pre-line" }}>{body}</p>}
            {faqs.map((f, i) => (
              <details key={i} open={i === 0}>
                <summary>{f.question}</summary>
                {f.answer}
              </details>
            ))}
            {(group === "tires" || group === "batteries") && (
              <Link className="b hint" href={`/store?filter_products_type=${group === "tires" ? "tire" : "battery"}`}>
                {t(group === "tires" ? "services.browseTires" : "services.browseBatteries")} <Ico k="back" />
              </Link>
            )}
          </section>
          {s.video && (
            <section className="panel">
              <div className="movieUnit">
                <video
                  playsInline
                  controls
                  preload="none"
                  aria-label={s.name}
                  src={s.video.url}
                  poster={s.video.poster || s.image_url || undefined}
                />
              </div>
            </section>
          )}
        </div>
      )}
      <div className="row center sub">
        <BookButton service={s} label={t("services.bookYours")} />
        <Link className="b btn ghost" href="/services">
          {t("services.allServices")}
        </Link>
      </div>
    </div>
  );
}
