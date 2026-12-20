import { pic } from "@/helpers/pic";
import { getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import { Link } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { Crumb, InfCover } from "@/components/tm/pages/Inf";
import { ARTICLE_IMG } from "@/components/tm/pages/lib";

type Article = { id: number; slug: string; title: string; excerpt: string | null; cover: string | null; video_url: string | null; body?: string | null; published_at: string; category?: string };
const CATS = ["tires", "batteries", "guide"];

export const generateMetadata = () => pageMeta("articles", "/articles");

export default async function ArticlesPage() {
  const t = await getTranslations("tm.pages");
  let items: Article[] = [];
  try {
    items = (await axiosInstance<{ data: Article[] }>("articles", { params: { limit: 50 } })).data.data;
  } catch {}
  const [first, ...rest] = items;
  return (
    <div className="tm tm-page">
      <div className="inf">
        <Crumb trail={[["/", t("home")], t("articles.title")]} />
        {first ? (
          <InfCover label={t("articles.label")} title={first.title} desc={first.excerpt} img={first.cover || ARTICLE_IMG}>
            <Link className="b btn" href={`/articles/${first.slug}`}>
              {t("articles.readGuide")}
            </Link>
          </InfCover>
        ) : (
          <>
            <h1>{t("articles.title")}</h1>
            <p className="panel center">{t("articles.empty")}</p>
          </>
        )}
        {rest.length > 0 && (
          <div className="inf-grid">
            {rest.map((a) => (
              <section key={a.id} className="panel inf-card">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img {...pic(a.cover || ARTICLE_IMG, "wide")} alt="" />
                {a.category && CATS.includes(a.category) && <b>{t(`articles.cat.${a.category}`)}</b>}
                <h2>{a.title}</h2>
                {a.excerpt && <p>{a.excerpt}</p>}
                <Link className="b btn dark" href={`/articles/${a.slug}`}>
                  {t("articles.read")}
                </Link>
              </section>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
