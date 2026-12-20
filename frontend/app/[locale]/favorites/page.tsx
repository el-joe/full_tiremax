import { getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import FavGrid from "@/components/tm/catalog/FavGrid";

export const generateMetadata = () => pageMeta("favorites", "/favorites");

export default async function Page() {
  const t = await getTranslations("tm.catalog.favorites");
  return (
    <div className="tm tm-page">
      <h1 className="sub">{t("title")}</h1>
      <FavGrid />
    </div>
  );
}
