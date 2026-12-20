import { ogImage } from "@/helpers/seo";
import { cache } from "react";
import { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { Crumb, InfCover } from "@/components/tm/pages/Inf";
import { AskButton } from "@/components/tm/pages/bits";
import { ARTICLE_IMG } from "@/components/tm/pages/lib";

type Article = { id: number; slug: string; title: string; excerpt: string | null; cover: string | null; video_url: string | null; body?: string | null; published_at: string; category?: string };
const CATS = ["tires", "batteries", "guide"];

type Props = { params: Promise<{ slug: string }> };

const load = cache(async (slug: string): Promise<Article | null> => {
  try {
    return (await axiosInstance<{ data: Article }>(`articles/${encodeURIComponent(slug)}`)).data.data;
  } catch {
    return null;
  }
});

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const a = await load((await params).slug);
  return a ? { title: a.title, description: a.excerpt ?? undefined, openGraph: { images: ogImage(a.cover) } } : {};
}

const youtubeId = (u: string) => u.match(/(?:youtu\.be\/|youtube\.com\/(?:watch\?v=|embed\/|shorts\/))([\w-]{11})/)?.[1];

export default async function ArticlePage({ params }: Props) {
  const a = await load((await params).slug);
  if (!a) notFound();
  const yt = a.video_url ? youtubeId(a.video_url) : undefined;
  const t = await getTranslations("tm.pages");
  const cat = a.category && CATS.includes(a.category) ? a.category : null;
  // admin body is plain text; a line starting with "## " opens a titled section like the prototype's guide
  const parts = (a.body ?? "").split(/^## /m);
  const sections = parts.map((x, i) => (i ? [x.split("\n")[0], x.split("\n").slice(1).join("\n")] : ["", x])).filter(([h, b]) => h || b.trim());
  return (
    <div className="tm tm-page">
      <div className="inf">
        <Crumb trail={[["/", t("home")], ["/articles", t("articles.title")], t("articles.crumb")]} />
        <InfCover label={cat ? t(`articles.cat.${cat}`) : t("articles.label")} title={a.title} desc={a.excerpt} img={a.cover || ARTICLE_IMG} />
        <article className="panel inf-read">
          {yt ? (
            <iframe
              title={a.title}
              width="100%"
              style={{ aspectRatio: "16/9", border: 0, borderRadius: 14 }}
              src={`https://www.youtube-nocookie.com/embed/${yt}`}
              allowFullScreen
              loading="lazy"
            />
          ) : a.video_url ? (
            /\.(mp4|webm)(\?|$)/i.test(a.video_url) ? (
              <div className="movieUnit">
                <video src={a.video_url} controls playsInline preload="none" poster={a.cover || undefined} />
              </div>
            ) : (
              <a href={a.video_url} target="_blank" rel="noopener noreferrer">
                ▶ {t("articles.watch")}
              </a>
            )
          ) : null}
          {/* plain text only (pre-line): admin content is never injected as HTML */}
          {sections.map(([h, b], i) => (
            <section key={i}>
              {h && <h2>{h}</h2>}
              <p style={{ whiteSpace: "pre-line" }}>{b.trim()}</p>
            </section>
          ))}
          <div className="row center">
            {cat === "guide" ? (
              <Link className="b btn" href="/services">
                {t("branchServices")}
              </Link>
            ) : cat === "batteries" ? (
              <Link className="b btn" href="/store?filter_products_type=battery">
                {t("services.browseBatteries")}
              </Link>
            ) : (
              <Link className="b btn" href="/store">
                {t("shopTires")}
              </Link>
            )}
            <AskButton label={t("askTeam")} />
          </div>
        </article>
      </div>
    </div>
  );
}
