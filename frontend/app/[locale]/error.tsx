"use client";
import { useTranslations } from "next-intl";

/** Route error boundary: translated message + retry instead of a bare "error". */
const ErrorPage = ({ reset }: { error: Error & { digest?: string }; reset: () => void }) => {
  const t = useTranslations("errorPage");
  return (
    <div className="tm tm-page">
      <section className="panel center sub tracking">
        <h1>{t("title")}</h1>
        <button className="btn" onClick={reset}>
          {t("retry")}
        </button>
      </section>
    </div>
  );
};

export default ErrorPage;
