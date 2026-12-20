import { getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import { Link } from "@/i18n/navigation";
import { Crumb } from "@/components/tm/pages/Inf";

export const generateMetadata = () => pageMeta("privacy", "/privacy-policy");

export default async function page() {
  const t = await getTranslations("privacyPolicy");
  const tp = await getTranslations("tm.pages");
  return (
    <div className="tm tm-page">
      <div className="inf">
        <Crumb trail={[["/", tp("home")], t("privacyPolicy")]} />
        <article className="panel inf-read">
          <header style={{ position: "static", background: "transparent", color: "inherit" }}>
            <h1>{t("privacyPolicy")}</h1>
            <p>{t("privacyPolicyDescription")}</p>
          </header>
          <section>
            <h2>{t("dataCollection")}</h2>
            <p>{t("dataCollectionDescription")}</p>
            <ul>
              {(["personalInformation", "vehicleData", "paymentInformation", "locationData"] as const).map((k) => (
                <li key={k}>{t(k)}</li>
              ))}
            </ul>
          </section>
          {(["howWeUseInformation", "dataProtection", "userRights", "havePrivacyQuestions"] as const).map((k) => (
            <section key={k}>
              <h2>{t(k)}</h2>
              <p>{t(`${k}Description`)}</p>
            </section>
          ))}
          <div className="row center">
            <Link className="b btn ghost" href="/contact">
              {tp("contactUs")}
            </Link>
          </div>
        </article>
      </div>
    </div>
  );
}
