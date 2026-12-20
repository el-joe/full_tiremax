"use client";
import { useState } from "react";
import { createPortal } from "react-dom";
import { useQuery } from "@tanstack/react-query";
import { useSearchParams } from "next/navigation";
import { useTranslations } from "next-intl";
import { useRouter } from "@/i18n/navigation";
import generateYearsSlots from "@/helpers/generateYearsSlots";
import type { IMake, IVehicleModel, IYearVehicleModel } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { storeHrefForSize, useTm } from "../TmProvider";
import { Ico, Modal } from "../ui";

type Size = [string, string, string];
type ApiSize = { width: number; aspect_ratio: number; rim_diameter: number };
type Opt = { value: string; label: string };

const parts = (s?: string | null) => (s?.match(/\d+(\.\d+)?/g)?.slice(0, 3) ?? []) as string[];
const text = ([w, r, d]: string[]) => `${w}/${r} R${d}`;
const get = async <T,>(url: string) => (await axiosInstance.get<{ data: T }>(url)).data.data;

/** Cascade rule: keep everything before `idx`, take `val` at `idx`, first existing combination for the rest. */
export const resize = (sizes: Size[], chosen: Size, idx: number, val: string): Size =>
  sizes.find((s) => s[idx] === val && s.slice(0, idx).join() === chosen.slice(0, idx).join()) ?? chosen;

function Sel({
  label,
  value,
  options,
  onChange,
  placeholder,
}: {
  label: string;
  value: string;
  options: Opt[];
  onChange: (v: string) => void;
  placeholder?: string;
}) {
  return (
    <label>
      {label}
      <select required value={value} onChange={(e) => onChange(e.target.value)}>
        {placeholder !== undefined && <option value="">{placeholder}</option>}
        {options.map((o) => (
          <option key={o.value} value={o.value}>
            {o.label}
          </option>
        ))}
      </select>
    </label>
  );
}

/** Tyre finder (by size / by vehicle) of the home page and the store. `size` = size the store is filtered by. */
export default function Finder({ size }: { size?: string }) {
  const t = useTranslations("tm.catalog.finder");
  const router = useRouter();
  const { car, setCar } = useTm();
  const [mode, setMode] = useState<boolean | null>(null);
  // "/?finder=vehicle#finder" is how "my car → edit" opens the vehicle tab
  const fromUrl = useSearchParams().get("finder") === "vehicle";
  const byVehicle = mode ?? fromUrl;
  const [guide, setGuide] = useState(false);
  const [picked, setPicked] = useState<Size | null>(null);
  const [v, setV] = useState<{ make?: string; model?: string; year?: string; size?: string }>({});

  // every size in the catalogue, in stock or not (out-of-stock sizes lead to the stock alert)
  const { data: sizes = [] } = useQuery({
    queryKey: ["tm-sizes"],
    staleTime: 300_000,
    queryFn: async () =>
      (await get<ApiSize[]>("fitments/sizes")).map((s) => [s.width, s.aspect_ratio, s.rim_diameter].map(String) as Size),
  });
  const has = (s: string[]) => s.length === 3 && sizes.some((x) => x.join() === s.join());
  const chosen = picked ?? ([parts(size), parts(car?.size)].find(has) as Size | undefined) ?? sizes[0] ?? ["", "", ""];
  const pick = (n: number) =>
    [...new Set(sizes.filter((a) => (n === 0 || a[0] === chosen[0]) && (n !== 2 || a[1] === chosen[1])).map((a) => a[n]))].map(
      (x) => ({ value: x, label: n === 2 ? `R${x}` : x }),
    );

  const { data: makes = [] } = useQuery({
    queryKey: ["makeList"],
    enabled: byVehicle,
    queryFn: () => get<IMake[]>("vehicles/makes"),
  });
  const makeId = v.make ?? String(makes.find((m) => m.name === car?.make)?.id ?? "");
  const { data: models = [] } = useQuery({
    queryKey: ["tm-models", makeId],
    enabled: !!makeId,
    queryFn: () => get<IVehicleModel[]>(`vehicles/makes/${makeId}/models`),
  });
  const modelId = v.model ?? String(models.find((m) => m.name === car?.model)?.id ?? "");
  const { data: years = [] } = useQuery({
    queryKey: ["tm-years", modelId],
    enabled: !!modelId,
    queryFn: async () => {
      const list = (await get<IYearVehicleModel[]>(`vehicles/models/${modelId}/years`)).flatMap((y) =>
        generateYearsSlots(y.year_from, y.year_to),
      );
      // a model without year data still lets the customer save the car
      const all = list.length ? list : generateYearsSlots(new Date().getFullYear() - 26);
      return [...new Set(all)].sort((a, b) => b - a).map(String);
    },
  });
  const year = v.year ?? (car?.year && years.includes(car.year) ? car.year : "");
  // never preselected from the model: the customer confirms the size (spec p.2)
  const confirmed = v.size ?? (car && has(parts(car.size)) ? text(parts(car.size)) : "");
  const names = (list: { id: number; name: string }[]) => list.map((m) => ({ value: String(m.id), label: m.name }));
  const plain = (list: string[]) => list.map((x) => ({ value: x, label: x }));

  return (
    <>
      <div className="row spread">
        <div className="tabs">
          <button className={byVehicle ? "" : "active"} onClick={() => setMode(false)}>
            <Ico k="wheel" />
            {t("bySize")}
          </button>
          <button className={byVehicle ? "active" : ""} onClick={() => setMode(true)}>
            <Ico k="car" />
            {t("byVehicle")}
          </button>
        </div>
        <button className="hint" onClick={() => setGuide(true)}>
          {t("where")}
        </button>
      </div>
      {byVehicle ? (
        <>
          <form
            className="fields vehicle"
            onSubmit={(e) => {
              e.preventDefault();
              setCar({
                make: makes.find((m) => String(m.id) === makeId)?.name ?? "",
                model: models.find((m) => String(m.id) === modelId)?.name ?? "",
                year,
                size: confirmed,
              });
              router.push(storeHrefForSize(confirmed));
            }}
          >
            <Sel label={t("make")} value={makeId} options={names(makes)} placeholder={t("choose")} onChange={(make) => setV({ make, model: "", year: "", size: v.size })} />
            <Sel label={t("model")} value={modelId} options={names(models)} placeholder={t("choose")} onChange={(model) => setV({ ...v, make: makeId, model, year: "" })} />
            <Sel label={t("year")} value={year} options={plain(modelId ? years : [])} placeholder={t("choose")} onChange={(y) => setV({ ...v, year: y })} />
            <Sel label={t("confirmed")} value={confirmed} options={plain(sizes.map(text))} placeholder={t("choose")} onChange={(s) => setV({ ...v, size: s })} />
            <button className="btn">{t("save")}</button>
          </form>
          <small>{t("note")}</small>
        </>
      ) : (
        <form
          className="fields"
          onSubmit={(e) => {
            e.preventDefault();
            if (chosen[0]) router.push(storeHrefForSize(text(chosen)));
          }}
        >
          <div id="dims">
            {(["width", "ratio", "rim"] as const).map((k, n) => (
              <Sel key={k} label={t(k)} value={chosen[n]} options={pick(n)} onChange={(val) => setPicked(resize(sizes, chosen, n, val))} />
            ))}
          </div>
          <button className="btn">
            <Ico k="search" /> {t("search")}
          </button>
        </form>
      )}
      {/* on <body>: inside the finder panel its phone rules would restyle the dialog */}
      {guide &&
        createPortal(
          <Modal open onClose={() => setGuide(false)}>
            <h2 className="sub">{t("guideTitle")}</h2>
            <div className="panel center price" dir="ltr">
              205 / 55 R16 · 91V
            </div>
            <p>{t("guideBody")}</p>
          </Modal>,
          document.body,
        )}
    </>
  );
}
