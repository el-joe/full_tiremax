"use client";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { LoginFormValues, loginSchema } from "@/Schemas/authSchemas";
import { useAuthContext } from "@/providers/AuthProvider";
import { useSettings } from "@/providers/SettingsProvider";

export default function LoginForm() {
  const t = useTranslations("auth");
  const { login, isLogging, loginIsError, loginError } = useAuthContext();
  const settings = useSettings();
  // shortcut: no self-service reset API yet — support resets it over WhatsApp; replace with an OTP flow when the API has one
  const resetUrl = settings?.whatsapp_url
    ? `${settings.whatsapp_url.split("?")[0]}?text=${encodeURIComponent(t("forgotPasswordMessage"))}`
    : settings?.site_phone
      ? `tel:${settings.site_phone}`
      : null;
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<LoginFormValues>({ resolver: zodResolver(loginSchema), defaultValues: { identifier: "", password: "" } });
  const err = (k: keyof LoginFormValues) =>
    errors[k]?.message && (
      <small className="inf-err" role="alert">
        {t(errors[k].message)}
      </small>
    );
  return (
    <form className="inf-form stack" noValidate onSubmit={handleSubmit((d) => login({ login: d.identifier, password: d.password }))}>
      <label>
        {t("emailOrPhoneNumber")}
        <input {...register("identifier")} autoComplete="username" placeholder={t("enterEmailOrPhoneNumber")} aria-invalid={!!errors.identifier} />
        {err("identifier")}
      </label>
      <label>
        {t("password")}
        <input {...register("password")} type="password" autoComplete="current-password" placeholder={t("enterPassword")} aria-invalid={!!errors.password} />
        {err("password")}
      </label>
      {resetUrl && (
        <a className="ac-forgot" href={resetUrl} target="_blank" rel="noopener noreferrer" data-testid="forgot-password">
          {t("forgotPassword")}
        </a>
      )}
      {loginIsError && (
        <p className="inf-err" role="alert" aria-live="polite">
          {loginError?.message}
        </p>
      )}
      <button className="btn" type="submit" disabled={isLogging}>
        {t("signIn")}
      </button>
    </form>
  );
}
