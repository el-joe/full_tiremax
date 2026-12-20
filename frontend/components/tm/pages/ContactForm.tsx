"use client";
import { useState } from "react";
import { useTranslations } from "next-intl";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation } from "@tanstack/react-query";
import { AxiosError } from "axios";
import { ContactInput, contactSchema } from "@/Schemas/contactSchema";
import axiosInstance from "@/utils/axiosInstance";

const TOPICS = ["size", "battery", "order", "booking", "other"] as const;

/** Real contact form (POST contact-messages) in the prototype's `.inf-form` style. */
export default function ContactForm() {
  const t = useTranslations("tm.pages.contact");
  const th = useTranslations("home"); // zod messages are keys of the "home" namespace
  const tc = useTranslations();
  const [sent, setSent] = useState(false);
  const {
    register,
    handleSubmit,
    reset,
    setError,
    formState: { errors },
  } = useForm<ContactInput>({
    resolver: zodResolver(contactSchema),
    defaultValues: { name: "", phone: "", subject: t(`topics.${TOPICS[0]}`), message: "" },
  });

  const { mutate, isPending, error } = useMutation({
    mutationKey: ["contactMessage"],
    mutationFn: (data: ContactInput) => axiosInstance.post("contact-messages", data),
    onSuccess: () => {
      reset();
      setSent(true);
    },
    onError: (err: AxiosError<{ message?: string; errors?: Record<string, string[]> }>) => {
      const fieldErrors = err.response?.data?.errors;
      if (err.response?.status === 422 && fieldErrors)
        Object.keys(fieldErrors).forEach((key) => {
          if (key in contactSchema.shape)
            setError(key as keyof ContactInput, { type: "server", message: fieldErrors[key]?.[0] });
        });
    },
  });

  // Client (zod) errors are i18n keys; server errors are already messages.
  const err = (k: keyof ContactInput) => {
    const e = errors[k];
    return (
      e?.message && (
        <small className="inf-err" role="alert">
          {e.type === "server" ? e.message : th(e.message)}
        </small>
      )
    );
  };

  if (sent)
    return (
      <section className="panel inf-card inf-form" role="status">
        <h2>{t("sentTitle")}</h2>
        <p>{t("sentText")}</p>
        <button className="btn ghost" onClick={() => setSent(false)}>
          {t("another")}
        </button>
      </section>
    );

  return (
    <form className="panel inf-card inf-form" noValidate onSubmit={handleSubmit((d) => mutate(d))}>
      <h2>{t("formTitle")}</h2>
      <p>{t("formNote")}</p>
      <label>
        {t("name")}
        <input {...register("name")} maxLength={75} autoComplete="name" placeholder={t("namePh")} aria-invalid={!!errors.name} />
        {err("name")}
      </label>
      <label>
        {t("phoneField")}
        <input {...register("phone")} type="tel" dir="ltr" autoComplete="tel" placeholder="07XXXXXXXXX" aria-invalid={!!errors.phone} />
        {err("phone")}
      </label>
      <label>
        {t("subject")}
        <select {...register("subject")}>
          {TOPICS.map((k) => (
            <option key={k}>{t(`topics.${k}`)}</option>
          ))}
        </select>
        {err("subject")}
      </label>
      <label>
        {t("message")}
        <textarea {...register("message")} rows={4} maxLength={600} placeholder={t("messagePh")} aria-invalid={!!errors.message} />
        {err("message")}
      </label>
      {error && (
        <p className="inf-err" role="alert">
          {error.response?.data?.message ?? tc("somethingWentWrong")}
        </p>
      )}
      <button className="btn" type="submit" disabled={isPending}>
        {isPending ? t("sending") : t("send")}
      </button>
    </form>
  );
}
