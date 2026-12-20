import { pic, sized } from "@/helpers/pic";
import { getLocale, getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import { getPublicSettings } from "@/helpers/getPublicSettings";
import { Link } from "@/i18n/navigation";
import type { IHomeResponse } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import Faq from "@/components/tm/Faq";
import Recent from "@/components/tm/Recent";
import { ProductGrid } from "@/components/tm/ProductCard";
import Finder from "@/components/tm/catalog/Finder";
import HelpButton from "@/components/tm/catalog/HelpButton";
import { Ico } from "@/components/tm/ui";

export const generateMetadata = () => pageMeta("home", "/");

type Article = { id: number; slug: string; title: string; cover: string | null };

export default async function Home() {
  const t = await getTranslations("tm.catalog");
  const rtl = (await getLocale()) === "ar";
  const [{ data }, settings, articles] = await Promise.all([
    axiosInstance<{ data: IHomeResponse }>("home"),
    getPublicSettings(),
    axiosInstance<{ data: Article[] }>("articles", { params: { limit: 3 } })
      .then((r) => r.data.data)
      .catch(() => [] as Article[]),
  ]);
  const home = data.data;
  const hero = settings?.hero_image || "/images/tm-hero.avif";
  // buyable tyres only, featured first
  const products = [...(home.featured ?? []), ...(home.top_sellers ?? [])]
    .filter((p, i, all) => all.findIndex((x) => x.id === p.id) === i)
    .filter((p) => p.type === "tire" && p.in_stock && p.stock > 0 && p.effective_price > 0)
    .slice(0, 3);
  const promos = [
    [settings?.service_image_tire || "/images/tireInstallationBg.avif", "promoFit", "/services"],
    [settings?.service_image_battery || "/images/battaryInstallationBg.avif", "promoBattery", "/store?filter_products_type=battery"],
  ] as const;
  const advantages = [
    ["truck", "delivery"],
    ["wheel", "fit"],
    ["shield", "warranty"],
  ] as const;
  return (
    <div className="tm">
      {/* the hero is the largest paint: fetch it with the HTML, sized per screen */}
      <link rel="preload" as="image" href={sized(hero, 1200)} media="(min-width: 621px)" fetchPriority="high" />
      <link rel="preload" as="image" href={sized(hero, 640)} media="(max-width: 620px)" fetchPriority="high" />
      {/* the banner image is managed from the dashboard (settings → hero image) */}
      <section
        className="hero"
        style={{ "--tm-hero-d": `url("${sized(hero, 1200)}")`, "--tm-hero-m": `url("${sized(hero, 640)}")` } as React.CSSProperties}
      >
        <div className="wrap">
          <div className="eyebrow">{t("hero.eyebrow")}</div>
          <h1>{t.rich("hero.title", { em: (c) => <em>{c}</em> })}</h1>
          <p>{t("hero.body")}</p>
        </div>
      </section>
      <div className="wrap">
        <section id="finder" className="panel finder">
          <Finder />
        </section>
        <div className="advantages">
          {advantages.map(([icon, key]) => (
            <div key={key}>
              <Ico k={icon} />
              <span>
                <b>{t(`adv.${key}Title`)}</b>
                <small>{t(`adv.${key}Body`)}</small>
              </span>
            </div>
          ))}
        </div>
        {products.length > 0 && (
          <>
            <div className="row spread title">
              <h2>{t("home.available")}</h2>
              <Link className="b hint" href="/store?filter_products_type=tire">
                {t("home.viewAll")} <Ico k="back" />
              </Link>
            </div>
            <ProductGrid products={products} />
          </>
        )}
        <div className="promos">
          {promos.map(([image, key, href]) => (
            <div
              key={key}
              style={{ backgroundImage: `linear-gradient(${rtl ? 90 : 270}deg,transparent,#000d),url("${sized(image, 640)}")` }}
            >
              <h2>{t(`home.${key}`)}</h2>
              <Link className="b btn" href={href}>
                {t(`home.${key}Cta`)}
              </Link>
            </div>
          ))}
        </div>
        {articles.length > 0 && (
          <>
            <div className="row spread title">
              <h2>{t("home.guide")}</h2>
              <Link className="b hint" href="/articles">
                {t("home.allArticles")} <Ico k="back" />
              </Link>
            </div>
            <div className="grid reads">
              {articles.map((a) => (
                <Link key={a.id} className="b panel" href={`/articles/${a.slug}`}>
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img {...pic(a.cover || "/images/hero-clean.avif", "card")} alt="" />
                  <small>{t("home.articleTag")}</small>
                  <b>{a.title}</b>
                </Link>
              ))}
            </div>
          </>
        )}
        <section className="panel row spread talk">
          <div>
            <h2>{t("home.talkTitle")}</h2>
            {t("home.talkBody")}
          </div>
          <HelpButton label={t("home.talkCta")} />
        </section>
        <Recent />
        <Faq />
      </div>
    </div>
  );
}
