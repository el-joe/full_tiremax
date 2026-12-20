import { getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import { Link } from "@/i18n/navigation";
import { Crumb } from "@/components/tm/pages/Inf";

export const generateMetadata = () => pageMeta("terms", "/termsAndConditions");

export default async function page() {
  const t = await getTranslations("termsAndConditions");
  const tp = await getTranslations("tm.pages");
  return (
    <div className="tm tm-page">
      <div className="inf">
        <Crumb trail={[["/", tp("home")], t("termsAndConditions")]} />
        <article className="panel inf-read">
          <header style={{ position: "static", background: "transparent", color: "inherit" }}>
            <h1>{t("termsAndConditions")}</h1>
            <p>{t("termsAndConditionsDescription")}</p>
          </header>
          <section>
            <h2>1. {t("introduction")}</h2>
            <p>{t("introductionParagraph1")}</p>
            <p>{t("introductionParagraph2")}</p>
          </section>
          <section>
            <h2>2. {t("userObligations")}</h2>
            <h3>{t("informationAccuracy")}</h3>
            <p>{t("informationAccuracyDescription")}</p>
            <h3>{t("accountSecurity")}</h3>
            <p>{t("accountSecurityDescription")}</p>
          </section>
          <section>
            <h2>3. {t("purchasesAndPayments")}</h2>
            <p>{t("purchasesAndPaymentsParagraph1")}</p>
            <ul>
              <li>{t("purchasesAndPaymentsParagraph2")}</li>
              <li>{t("purchasesAndPaymentsParagraph3")}</li>
            </ul>
          </section>
          <section>
            <h2>4. {t("warranties")}</h2>
            <p>{t("warrantiesDescription")}</p>
            <ul>
              {(["trafficAccidents", "misuse", "incorrectInstallation", "improperStorage"] as const).map((k) => (
                <li key={k}>{t(k)}</li>
              ))}
            </ul>
          </section>
          <section>
            <h2>5. {t("limitationOfLiability")}</h2>
            <p>{t("limitationOfLiabilityParagraph1")}</p>
            <p>{t("limitationOfLiabilityParagraph2")}</p>
          </section>
          <small className="center">{t("lastUpdated")}</small>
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
