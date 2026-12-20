import { getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import { getPublicSettings } from "@/helpers/getPublicSettings";
import { Crumb } from "@/components/tm/pages/Inf";
import { WaButton } from "@/components/tm/pages/bits";
import ContactForm from "@/components/tm/pages/ContactForm";
import { getMainBranch, mapUrl } from "@/components/tm/pages/lib";

export const generateMetadata = () => pageMeta("contact", "/contact");

export default async function page() {
  const t = await getTranslations("tm.pages");
  const [s, branch] = await Promise.all([getPublicSettings(), getMainBranch()]);
  const address = branch?.address || s?.address;
  const map = branch && mapUrl(branch);
  return (
    <div className="tm tm-page">
      <div className="inf">
        <Crumb trail={[["/", t("home")], t("contact.title")]} />
        <h1>{t("contact.title")}</h1>
        <div className="inf-grid">
          <section className="panel inf-card inf-contact" id="contact-area">
            <div>
              <h2>{branch?.name || t("contact.branch")}</h2>
              {address && <p>{address}</p>}
              {map && (
                <a href={map} target="_blank" rel="noopener noreferrer">
                  {t("contact.map")}
                </a>
              )}
            </div>
            {s?.site_phone && (
              <div>
                <h3>{t("contact.phone")}</h3>
                <a href={`tel:${s.site_phone.replace(/\s/g, "")}`} dir="ltr">
                  {s.site_phone}
                </a>
              </div>
            )}
            {(s?.whatsapp_number || s?.whatsapp_url) && (
              <div>
                <h3>{t("contact.whatsapp")}</h3>
                {s.whatsapp_number && (
                  <p>
                    <bdi dir="ltr">{s.whatsapp_number}</bdi>
                  </p>
                )}
                <WaButton label={t("wa")} />
              </div>
            )}
            {s?.site_email && (
              <div>
                <h3>{t("contact.email")}</h3>
                <a href={`mailto:${s.site_email}`}>{s.site_email}</a>
              </div>
            )}
          </section>
          <ContactForm />
        </div>
      </div>
    </div>
  );
}
