import { pic } from "@/helpers/pic";
import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import { getPublicSettings } from "@/helpers/getPublicSettings";
import { Link } from "@/i18n/navigation";
import { Crumb, InfCover } from "@/components/tm/pages/Inf";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("aboutPage");
  return { ...(await pageMeta("about", "/about-us")), title: t("metaTitle") };
}

/** /about-us — title, text and image come from admin → Settings → home. */
export default async function AboutUsPage() {
  const t = await getTranslations("aboutPage");
  const tp = await getTranslations("tm.pages");
  const ts = await getTranslations("tm.shell");
  const s = await getPublicSettings();
  const cards = [
    [s?.service_image_tire || "/images/about.avif", tp("about.careTitle"), tp("about.careText"), "/services", tp("branchServices"), "btn"],
    [s?.service_image_battery || "/images/battaryInstallationBg.avif", tp("about.batteryTitle"), tp("about.batteryText"), "/contact", tp("contactUs"), "btn ghost"],
  ];
  return (
    <div className="tm tm-page" data-testid="about-page">
      <div className="inf">
        <Crumb trail={[["/", tp("home")], t("title")]} />
        <InfCover label={ts("brand")} title={s?.about_title || t("title")} desc={s?.about_text || tp("about.intro")} img={s?.about_image || "/images/tireInstallationBg.avif"}>
          <Link className="b btn" href="/store">
            {tp("shopTires")}
          </Link>
        </InfCover>
        <div className="inf-grid">
          {cards.map(([img, title, text, href, label, cls]) => (
            <section key={href} className="panel inf-card">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img {...pic(img, "wide")} alt="" />
              <h2>{title}</h2>
              <p>{text}</p>
              <div className="row center">
                <Link className={`b ${cls}`} href={href}>
                  {label}
                </Link>
              </div>
            </section>
          ))}
        </div>
      </div>
    </div>
  );
}
