"use client";
import { useState } from "react";
import { useForm, useWatch } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQuery } from "@tanstack/react-query";
import toast from "react-hot-toast";
import { useLocale, useTranslations } from "next-intl";
import { useRouter } from "@/i18n/navigation";
import { createAddressSchema, TCreateAddressSchema } from "@/Schemas/addressSchemas";
import axiosInstance from "@/utils/axiosInstance";
import type { IAddress, ICity, IGovernorate } from "@/types";
import { Modal } from "../ui";
import { Confirm, Head, useApiError } from "./bits";

// an unselected <select> must fail the "required" rule of the schema, not pass as ""
const pick = { setValueAs: (v: string) => v || undefined };

function AddressForm({ onDone }: { onDone: () => void }) {
  const t = useTranslations("profile");
  const locale = useLocale();
  const apiError = useApiError();
  const router = useRouter();
  const {
    register,
    handleSubmit,
    control,
    formState: { errors },
  } = useForm<TCreateAddressSchema>({ resolver: zodResolver(createAddressSchema) });
  const governorateId = useWatch({ control, name: "governorate_id" });

  const { data: governorates } = useQuery({
    queryKey: ["governorate"],
    queryFn: async () => (await axiosInstance<{ data: IGovernorate[] }>("governorates")).data.data,
  });
  const { data: cities } = useQuery({
    queryKey: ["cities", governorateId],
    enabled: !!governorateId,
    queryFn: async () => (await axiosInstance<{ data: ICity[] }>(`governorates/${governorateId}/cities`)).data.data,
  });
  const { mutate, isPending, error } = useMutation({
    mutationKey: ["createAddress"],
    mutationFn: async (body: TCreateAddressSchema) => (await axiosInstance.post<{ message: string }>("addresses", body)).data,
    onSuccess: (res) => {
      toast.success(res.message);
      onDone();
      router.refresh();
    },
  });
  const err = (k: keyof TCreateAddressSchema) =>
    errors[k]?.message && (
      <small className="inf-err" role="alert">
        {t(errors[k].message)}
      </small>
    );

  return (
    <form className="inf-form stack" noValidate onSubmit={handleSubmit((d) => mutate(d))}>
      <h2>{t("addAddress")}</h2>
      <label>
        {t("fullName")}
        <input {...register("full_name")} autoComplete="name" placeholder={t("enterYourFullName")} />
        {err("full_name")}
      </label>
      <label>
        {t("phoneNumber")}
        <input {...register("phone")} type="tel" dir="ltr" autoComplete="tel" placeholder={t("phoneNumberPlaceholder")} />
        {err("phone")}
      </label>
      <label>
        {t("governorate")}
        <select {...register("governorate_id", pick)} defaultValue="" aria-invalid={!!errors.governorate_id}>
          <option value="">{t("selectGovernorate")}</option>
          {governorates?.map((g) => (
            <option key={g.id} value={g.id}>
              {g.name}
            </option>
          ))}
        </select>
        {err("governorate_id")}
      </label>
      <label>
        {t("city")}
        {/* keyed by governorate so a city of the previous one cannot stay selected */}
        <select key={governorateId} {...register("city_id", pick)} defaultValue="" disabled={!cities} aria-invalid={!!errors.city_id}>
          <option value="">{t("selectCity")}</option>
          {cities?.map((c) => (
            <option key={c.id} value={c.id}>
              {locale === "ar" ? c.name_ar : c.name_en}
            </option>
          ))}
        </select>
        {err("city_id")}
      </label>
      <label>
        {t("fullAddress")}
        <textarea {...register("address")} rows={3} placeholder={t("fullAddressPlaceholder")} aria-invalid={!!errors.address} />
        {err("address")}
      </label>
      {error && (
        <p className="inf-err" role="alert">
          {apiError(error)}
        </p>
      )}
      <button className="btn" type="submit" disabled={isPending}>
        {t("createAddress")}
      </button>
    </form>
  );
}

/** /profile/address: saved delivery addresses. */
export default function Addresses({ data }: { data: IAddress[] }) {
  const t = useTranslations("profile");
  const locale = useLocale();
  const router = useRouter();
  const [adding, setAdding] = useState(false);
  const act = (call: () => Promise<{ data: { message: string } }>) => async () => {
    toast.success((await call()).data.message);
    router.refresh();
  };
  return (
    <>
      <Head title={t("savedAddresses")} text={t("manageAddressesDescription")}>
        <button className="btn" onClick={() => setAdding(true)}>
          + {t("addAddress")}
        </button>
      </Head>
      {!data.length ? (
        <div className="panel center sub">
          <h2>{t("noAddressYet")}</h2>
        </div>
      ) : (
        <ul className="ac-list ac-two">
          {data.map((a) => (
            <li key={a.id} className={`panel ac-book${a.is_default ? " on" : ""}`}>
              <div className="tm-row">
                <b>
                  {a.governorate.name} · {locale === "ar" ? a.city.name_ar : a.city.name_en}
                </b>
                {a.is_default && <span className="tm-label">{t("defaultAddress")}</span>}
              </div>
              <p>
                {a.full_name}
                <br />
                {a.address}
                <br />
                <bdi dir="ltr">{a.phone}</bdi>
              </p>
              <div className="row">
                {!a.is_default && (
                  <Confirm
                    label={t("setAsDefaultAddress")}
                    title={t("setAsDefaultAddress")}
                    text={t("setAsDefaultAddressWarning")}
                    yes={t("set")}
                    no={t("cancel")}
                    safe
                    onYes={act(() => axiosInstance.post(`addresses/${a.id}/set-default`))}
                  />
                )}
                <Confirm
                  className="btn ghost ac-danger"
                  label={t("remove")}
                  title={t("removeAddress")}
                  text={t("removeAddressWarning")}
                  yes={t("remove")}
                  no={t("cancel")}
                  onYes={act(() => axiosInstance.delete(`addresses/${a.id}`))}
                />
              </div>
            </li>
          ))}
        </ul>
      )}
      <Modal open={adding} onClose={() => setAdding(false)}>
        <AddressForm onDone={() => setAdding(false)} />
      </Modal>
    </>
  );
}
