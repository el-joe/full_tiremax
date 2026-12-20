import { getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";

/** Branded 404 with a way back (audit M-05: bare English "This page could not be found"). */
export default async function NotFound() {
  const t = await getTranslations("notFoundPage");
  return (
    <div className="tm tm-page">
      <section className="panel center sub tracking">
        <p className="inf-big" dir="ltr">
          404
        </p>
        <h1>{t("title")}</h1>
        <p>{t("text")}</p>
        <div className="row center">
          <Link className="b btn" href="/">
            {t("home")}
          </Link>
          <Link className="b btn ghost" href="/store">
            {t("store")}
          </Link>
        </div>
      </section>
    </div>
  );
}
