"use client";
import { Resolver, useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { useAuthContext } from "@/providers/AuthProvider";
import { settingsSchema, TSettingsSchema } from "@/Schemas/updateProfileSchemas";
import { Head } from "./bits";

// not wired to the API yet: shown switched off, as before
const NOTIFICATIONS = ["orderUpdates", "offersAndDiscounts", "newsletter", "smsMessages"] as const;

/** /profile/settings: name, email and password of the signed-in customer. */
export default function Settings() {
  const t = useTranslations("profile");
  const tm = useTranslations("tm.account");
  const { updateCustomer, updateCustomerError, updateCustomerIsPending, updateCustomerIsError, customer } = useAuthContext();
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<TSettingsSchema>({
    resolver: zodResolver(settingsSchema) as Resolver<TSettingsSchema>,
    // the session is read after hydration, so the fields follow the customer once it arrives
    values: { name: customer?.name ?? "", email: customer?.email ?? "", password: "", password_confirmation: "" },
  });
  const field = (k: keyof TSettingsSchema, label: string, props: React.InputHTMLAttributes<HTMLInputElement>) => (
    <label>
      {label}
      <input {...register(k)} {...props} aria-invalid={!!errors[k]} />
      {errors[k]?.message && (
        <small className="inf-err" role="alert">
          {t(errors[k].message)}
        </small>
      )}
    </label>
  );
  return (
    <>
      <Head title={t("accountSettings")} text={t("accountSettingsDescription")} />
      <form className="inf-form stack ac-form" noValidate onSubmit={handleSubmit((d) => updateCustomer(d))}>
        <section className="panel stack">
          <h2>{t("personalInformation")}</h2>
          {field("name", t("fullName"), { autoComplete: "name", placeholder: t("enterYourFullName") })}
          {field("email", t("email"), { type: "email", dir: "ltr", autoComplete: "email", placeholder: t("emailPlaceholder") })}
        </section>
        <section className="panel stack">
          <h2>{t("securityAndPassword")}</h2>
          <div className="tm-pair">
            {field("password", t("newPassword"), { type: "password", autoComplete: "new-password" })}
            {field("password_confirmation", t("confirmPassword"), { type: "password", autoComplete: "new-password" })}
          </div>
        </section>
        <section className="panel stack">
          <h2>{t("notificationSettings")}</h2>
          {NOTIFICATIONS.map((k) => (
            <label key={k} className="ac-switch">
              <input type="checkbox" disabled />
              <span>
                {t(k)} <small className="tag">{tm("soon")}</small>
                <br />
                <small>{t(`${k}Description`)}</small>
              </span>
            </label>
          ))}
        </section>
        {updateCustomerIsError && (
          <p className="inf-err" role="alert" aria-live="polite">
            {updateCustomerError?.message}
          </p>
        )}
        <button className="btn" type="submit" disabled={updateCustomerIsPending}>
          {t("saveChanges")}
        </button>
      </form>
    </>
  );
}
