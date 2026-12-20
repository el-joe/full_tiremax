import { pageMeta } from "@/helpers/seo";
import { IService } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { getTranslations } from "next-intl/server";
import { WaLead } from "@/components/tm/TmProvider";
import { Crumb } from "@/components/tm/pages/Inf";
import { WaButton } from "@/components/tm/pages/bits";
import { ServicesGrid } from "@/components/tm/pages/Services";
import { getMainBranch, todayHours } from "@/components/tm/pages/lib";

export const generateMetadata = () => pageMeta("services", "/services");

type Props = { searchParams: Promise<{ service_id?: string }> };

export default async function page({ searchParams }: Props) {
  const t = await getTranslations("tm.pages");
  const [services, branch, { service_id }] = await Promise.all([
    axiosInstance<{ data: IService[] }>("services").then((r) => r.data.data).catch(() => []),
    getMainBranch(),
    searchParams,
  ]);
  const hours = branch && todayHours(branch);
  return (
    <div className="tm tm-page">
      <WaLead text={t("services.lead")} />
      <Crumb className="crumb" trail={[["/", t("home")], t("services.crumb")]} />
      <div className="sv-top">
        <div>
          <h1>{t("services.title")}</h1>
          {branch && (
            <p>
              {[branch.name, branch.address].filter(Boolean).join(" · ")} &nbsp; | &nbsp;{" "}
              {hours ? (
                <bdi>{t("services.today", { from: hours[0], to: hours[1] })}</bdi>
              ) : (
                t("services.closedToday")
              )}
            </p>
          )}
        </div>
        <WaButton label={t("wa")} />
      </div>
      <ServicesGrid services={services} bookId={Number(service_id) || undefined} />
    </div>
  );
}
