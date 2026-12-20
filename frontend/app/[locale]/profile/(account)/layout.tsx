import { Suspense } from "react";
import { getTranslations } from "next-intl/server";
import { pageMeta } from "@/helpers/seo";
import AccountNav from "@/components/tm/account/AccountNav";

export const generateMetadata = () => pageMeta("profile", "/profile");

export default async function layout({ children }: { children: React.ReactNode }) {
  const t = await getTranslations("tm.account");
  return (
    <div className="tm tm-page ac">
      <AccountNav />
      <Suspense fallback={<p className="center sub">{t("loading")}</p>}>{children}</Suspense>
    </div>
  );
}
