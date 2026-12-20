import { getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import type { IApiMetaRes, IProduct } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import Recent from "@/components/tm/Recent";
import { ProductGrid } from "@/components/tm/ProductCard";
import StoreBar from "@/components/tm/catalog/StoreBar";

type Search = Record<string, string | string[] | undefined>;

export default async function Page({ searchParams }: { searchParams: Promise<Search> }) {
  const sp = await searchParams;
  const t = await getTranslations("tm.catalog.store");
  const f = (k: string) => String(sp[`filter_products_${k}`] ?? "");
  const size = f("width") && f("aspect_ratio") && f("rim_diameter") ? `${f("width")}/${f("aspect_ratio")} R${f("rim_diameter")}` : "";
  // the axios instance forwards filter_products_* and paginate_* from the URL to the API
  const { data } = await axiosInstance.get<{ data: IProduct[]; meta: IApiMetaRes }>("products");
  const { current_page: page, last_page: last } = data.meta.pagination;
  const href = (changes: Record<string, string>) => {
    const q = new URLSearchParams();
    Object.entries({ ...sp, ...changes }).forEach(([k, v]) => v && typeof v === "string" && q.set(k, v));
    return `/store?${q}`;
  };
  return (
    <>
      <div className="title row spread">
        <h1>
          {size
            ? t.rich("tiresOf", { size: () => <bdi dir="ltr">{size}</bdi> })
            : f("badge") === "special_offer"
              ? t("offers")
              : t("title")}
        </h1>
        <Link className="b hint" href="/">
          {t("changeSize")}
        </Link>
      </div>
      <StoreBar />
      <h2 className="sr-only">{t("results")}</h2>
      {data.data.length ? (
        <ProductGrid products={data.data} />
      ) : (
        <div className="panel sub center">
          {t("empty")}{" "}
          <Link className="b btn" href={f("in_stock") ? href({ filter_products_in_stock: "" }) : "/store"}>
            {t(f("in_stock") ? "showAll" : "browse")}
          </Link>
        </div>
      )}
      {last > 1 && (
        <nav className="row center pager" aria-label={t("page", { n: page, total: last })}>
          {page > 1 && (
            <Link className="b btn ghost" href={href({ paginate_page: String(page - 1) })}>
              {t("prev")}
            </Link>
          )}
          <span>{t("page", { n: page, total: last })}</span>
          {page < last && (
            <Link className="b btn ghost" href={href({ paginate_page: String(page + 1) })}>
              {t("next")}
            </Link>
          )}
        </nav>
      )}
      <Recent />
    </>
  );
}
