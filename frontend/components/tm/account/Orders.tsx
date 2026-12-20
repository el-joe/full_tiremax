"use client";
import { useLocale, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import useApiFilter from "@/hooks/useApiFilter";
import { fmtDate } from "@/helpers/fmtDate";
import type { IApiMetaRes, IOrder } from "@/types";
import { useMoney } from "../ui";
import { Chips, Head, Pager, Status } from "./bits";

const FILTERS = [
  ["processing", "processing"],
  ["on_the_way", "onTheWay"],
  ["delivered", "delivered"],
  ["cancelled", "cancelled"],
] as const;

/** /profile/orders: status filter (server-side, through the URL) + order cards. */
export default function Orders({ data, meta }: { data: IOrder[]; meta?: IApiMetaRes }) {
  const t = useTranslations("profile");
  const tm = useTranslations("tm.account");
  const locale = useLocale();
  const money = useMoney();
  const { applyFilter, filters } = useApiFilter();
  const active = filters.find((e) => e.filterBy === "status")?.query ?? "";
  return (
    <>
      <Head title={t("orders")} text={`${t("youHave")} ${meta?.pagination?.total ?? 0} ${t("order")}`} />
      <Chips
        items={[["", t("all")], ...FILTERS.map(([v, k]) => [v, t(k)] as [string, string])]}
        value={active}
        onChange={(query) => applyFilter({ filterBy: "status", query, targetEndpoint: "orders" })}
      />
      {!data.length ? (
        <div className="panel center sub">
          <h2>{t("noOrdersYet")}</h2>
          <p>{tm("noOrdersHint")}</p>
          <Link className="b btn" href="/store">
            {tm("shopNow")}
          </Link>
        </div>
      ) : (
        <ul className="ac-list">
          {data.map((o) => {
            const first = o.items[0];
            return (
              <li key={o.id} className="panel ac-card">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={first?.image || "/images/tire-placeholder.avif"} alt="" loading="lazy" />
                <div>
                  <div className="tm-row">
                    <b dir="auto">
                      {first?.product_name} × {first?.quantity}
                    </b>
                    <Status s={o.status} />
                  </div>
                  <small>
                    {t("orderNumber")} <bdi dir="ltr">#{o.reference}</bdi> · {fmtDate(o.placed_at, locale)}
                    {o.items.length > 1 && <> · {tm("moreItems", { n: o.items.length - 1 })}</>}
                  </small>
                  <div className="tm-row">
                    <b className="tm-price">{money(o.total)}</b>
                    <Link className="b btn" href={`/profile/orders/${o.id}`}>
                      {t("viewDetails")}
                    </Link>
                  </div>
                </div>
              </li>
            );
          })}
        </ul>
      )}
      <Pager meta={meta} />
    </>
  );
}
