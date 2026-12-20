"use client";
import { useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import type { AxiosError } from "axios";
import toast from "react-hot-toast";
import type { IOrder, IProduct, IReview } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { useAuthContext } from "@/providers/AuthProvider";
import Dlg, { soloPlay } from "./Dlg";

const TABS = ["all", "text", "chat", "photo", "video"] as const;
type Tab = (typeof TABS)[number];
type Kind = Exclude<Tab, "all">;
// a media kind without its file is shown as a written review
const kindOf = (r: IReview): Kind => (r.kind && r.kind !== "text" && r.media_url ? r.kind : "text");

const Stars = ({ n, label }: { n: number; label: string }) => (
  <span className="rvStar" dir="ltr" aria-label={label}>
    {"★".repeat(n) + "☆".repeat(5 - n)}
  </span>
);

/** Customer experiences: written reviews, chat screenshots, photos and videos managed from the dashboard. */
export default function Reviews({ product, size, initial }: { product: IProduct; size: string; initial: IReview[] }) {
  const t = useTranslations("tm.product.rv");
  const { protectedWithAuth } = useAuthContext();
  const [tab, setTab] = useState<Tab>("all");
  const [zoom, setZoom] = useState<{ label: string; src: string } | null>(null);
  const [adding, setAdding] = useState(false);

  const { data = [] } = useQuery({
    queryKey: ["reviews", product.id, tab],
    queryFn: async () =>
      (await axiosInstance.get<{ data: IReview[] }>(`reviews/${product.id}`, { params: tab === "all" ? {} : { kind: tab } })).data.data,
    initialData: tab === "all" ? initial : undefined,
    staleTime: 60_000,
  });
  const rows = data.filter((r) => tab === "all" || kindOf(r) === tab);

  return (
    <section className="rvHub panel" id="rvHub">
      <div className="row spread">
        <div>
          <h2>{t("title")}</h2>
          <bdi>
            {product.name}
            {size && <> · <span dir="ltr">{size}</span></>}
          </bdi>
        </div>
        <button className="btn dark rvAdd" onClick={() => protectedWithAuth(() => setAdding(true))}>
          {t("add")}
        </button>
      </div>
      <div className="rvTabs" role="group" aria-label={t("tabsLabel")}>
        {TABS.map((k) => (
          <button key={k} aria-pressed={k === tab} onClick={() => setTab(k)}>
            {t(`tabs.${k}`)}
          </button>
        ))}
      </div>
      {rows.length ? (
        <div className="rvGrid">
          {rows.map((r) => {
            const kind = kindOf(r);
            const name = r.customer?.name || r.author_name || t("customer");
            if (kind === "text")
              return (
                <div className="rvText" key={r.id}>
                  <div className="row spread">
                    <div className="row">
                      <span className="rvMark">{name.trim()[0]}</span>
                      <b>{name}</b>
                    </div>
                    <Stars n={r.rating} label={t("stars", { n: r.rating })} />
                  </div>
                  {r.comment && <p style={{ whiteSpace: "pre-line" }}>{r.comment}</p>}
                </div>
              );
            const label = r.comment || `${t(`${kind}Cap`)} · ${name}`;
            if (kind === "video")
              return (
                <div className="rvFilm" key={r.id}>
                  <div className="movieUnit">
                    <video
                      playsInline
                      controls
                      preload="none"
                      aria-label={label}
                      src={r.media_url!}
                      poster={r.poster_url || undefined}
                      onPlay={soloPlay}
                    />
                  </div>
                  <div className="rvCap">{label}</div>
                </div>
              );
            return (
              <button className="rvShot" key={r.id} onClick={() => setZoom({ label, src: r.media_url! })}>
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img loading="lazy" src={r.media_url!} alt={label} />
                <span className="rvCap">
                  <b>{label}</b>
                  <span>{t("zoom")}</span>
                </span>
              </button>
            );
          })}
        </div>
      ) : (
        <p className="muted">{t("empty")}</p>
      )}
      <Dlg className="rvLight" open={!!zoom} onClose={() => setZoom(null)}>
        <div className="row spread">
          <b>{zoom?.label}</b>
          <button className="btn ghost" onClick={() => setZoom(null)}>
            {t("close")}
          </button>
        </div>
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={zoom?.src} alt={zoom?.label} />
      </Dlg>
      <Dlg className="rvLight" open={adding} onClose={() => setAdding(false)}>
        <div className="row spread">
          <b>{t("addTitle")}</b>
          <button className="btn ghost" onClick={() => setAdding(false)}>
            {t("close")}
          </button>
        </div>
        <AddForm product={product} size={size} start={tab === "all" ? "text" : tab} onDone={() => setAdding(false)} />
      </Dlg>
    </section>
  );
}

const ACCEPT = { video: "video/mp4,video/webm", image: "image/jpeg,image/png,image/webp" };

function AddForm({ product, size, start, onDone }: { product: IProduct; size: string; start: Kind; onDone: () => void }) {
  const t = useTranslations("tm.product.rv");
  const qc = useQueryClient();
  const [kind, setKind] = useState<Kind>(start);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const accept = kind === "video" ? ACCEPT.video : ACCEPT.image;

  const submit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const f = new FormData(e.currentTarget);
    const file = f.get("media");
    if (kind === "text" && !String(f.get("comment") ?? "").trim()) return setError(t("needBody"));
    if (kind !== "text" && !(file instanceof File && accept.split(",").includes(file.type))) return setError(t("badFile"));
    setBusy(true);
    setError("");
    try {
      // the API accepts a review only from a delivered order that contains the product
      // shortcut: looks at the first page of the customer's orders only; page through when customers have 15+ orders
      const orders = (await axiosInstance.get<{ data: IOrder[] }>("orders")).data.data ?? [];
      const order = orders.find(
        (o) => ["delivered", "completed"].includes(o.status) && o.items?.some((i) => i.product_id === product.id && !i.reviewed),
      );
      if (!order) {
        setError(t("notBought"));
      } else {
        f.set("order_id", String(order.id));
        await axiosInstance.post(`reviews/${product.id}`, f);
        qc.invalidateQueries({ queryKey: ["reviews", product.id] });
        toast.success(t("sent"));
        onDone();
      }
    } catch (err) {
      const res = (err as AxiosError<{ message?: string }>)?.response;
      if (res?.status !== 401) setError(res?.data?.message || t("failed"));
    }
    setBusy(false);
  };

  return (
    <form onSubmit={submit}>
      <bdi>
        {product.name}
        {size && <> · <span dir="ltr">{size}</span></>}
      </bdi>
      <label>
        {t("kind")}
        <select name="kind" value={kind} onChange={(e) => setKind(e.target.value as Kind)}>
          {(["text", "chat", "photo", "video"] as const).map((k) => (
            <option key={k} value={k}>
              {t(`kinds.${k}`)}
            </option>
          ))}
        </select>
      </label>
      <label>
        {t("rating")}
        <select name="rating" defaultValue="5">
          {[5, 4, 3, 2, 1].map((n) => (
            <option key={n} value={n}>
              {t("stars", { n })}
            </option>
          ))}
        </select>
      </label>
      {kind === "text" ? (
        <label>
          {t("body")}
          <textarea name="comment" required rows={4} maxLength={1000} />
        </label>
      ) : (
        <>
          <label>
            {t(kind === "video" ? "video" : "image")}
            <input key={kind} type="file" required name="media" accept={accept} />
          </label>
          <small>{t("consent")}</small>
        </>
      )}
      <small>{t("pending")}</small>
      <div role="alert" style={{ color: "#a12716" }}>
        {error}
      </div>
      <button className="btn" type="submit" disabled={busy}>
        {t("submit")}
      </button>
    </form>
  );
}
