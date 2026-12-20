"use client";
import { useTranslations } from "next-intl";
import { useTm } from "./TmProvider";

/** The three buying questions shown under the home page and every product. */
export default function Faq() {
  const t = useTranslations("tm.shell.faq");
  const { help } = useTm();
  return (
    <div className="panel sub questions">
      <h2>{t("title")}</h2>
      <details>
        <summary>{t("q1")}</summary>
        {t("a1")}{" "}
        <button className="hint" onClick={() => help()}>
          {t("ask")}
        </button>
      </details>
      <details>
        <summary>{t("q2")}</summary>
        {t("a2")}
      </details>
      <details>
        <summary>{t("q3")}</summary>
        {t("a3")}
      </details>
    </div>
  );
}
