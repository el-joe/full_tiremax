"use client";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { useSearchParams } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import type { AxiosError } from "axios";
import { RegisterFormValues, registerSchema } from "@/Schemas/authSchemas";
import { useAuthContext } from "@/providers/AuthProvider";

type TApiValidationError = { message?: string; errors?: Record<string, string[]> };

export default function RegisterForm() {
  const t = useTranslations("auth");
  const locale = useLocale();
  const searchParams = useSearchParams();
  const { register: registerUser, isRegistering, registerIsError, registerError } = useAuthContext();
  const {
    register,
    handleSubmit,
    setError,
    formState: { errors },
  } = useForm<RegisterFormValues>({
    resolver: zodResolver(registerSchema),
    defaultValues: {
      name: "",
      phone: searchParams.get("phone") ?? "",
      email: searchParams.get("email") ?? "",
      password: "",
      password_confirmation: "",
      address: "",
    },
  });

  const onSubmit = (data: RegisterFormValues) =>
    registerUser(
      { ...data, locale },
      {
        // map the API's per-field validation errors onto the matching inputs
        onError: (err: unknown) => {
          const fieldErrors = (err as AxiosError<TApiValidationError>)?.response?.data?.errors;
          if (!fieldErrors) return;
          let focused = false;
          Object.entries(fieldErrors).forEach(([field, messages]) => {
            if (!(field in data) || !messages?.length) return;
            setError(field as keyof RegisterFormValues, { type: "server", message: messages[0] }, { shouldFocus: !focused });
            focused = true;
          });
        },
      },
    );

  // hide the generic banner when field-level errors already explain the failure
  const hasFieldErrors = Object.values(errors).some((e) => e?.type === "server");
  const field = (k: keyof RegisterFormValues, label: string, props: React.InputHTMLAttributes<HTMLInputElement>) => (
    <label>
      {label}
      <input {...register(k)} {...props} aria-invalid={!!errors[k]} />
      {errors[k]?.message && (
        <small className="inf-err" role="alert">
          {/* client (zod) errors are translation keys; server errors are already translated by the API */}
          {errors[k].type === "server" ? errors[k].message : t(errors[k].message)}
        </small>
      )}
    </label>
  );

  return (
    <form className="inf-form stack" noValidate onSubmit={handleSubmit(onSubmit)}>
      {field("name", t("fullName"), { autoComplete: "name", placeholder: t("enterFullName") })}
      {field("phone", t("phoneNumber"), { type: "tel", dir: "ltr", autoComplete: "tel", placeholder: t("enterPhoneNumber") })}
      {field("email", t("emailOptional"), { type: "email", dir: "ltr", autoComplete: "email", placeholder: t("enterEmail") })}
      {field("password", t("password"), { type: "password", autoComplete: "new-password", placeholder: t("enterPassword") })}
      {field("password_confirmation", t("confirmPassword"), { type: "password", autoComplete: "new-password", placeholder: t("confirmYourPassword") })}
      {field("address", t("addressOptional"), { autoComplete: "street-address", placeholder: t("enterAddress") })}
      {registerIsError && !hasFieldErrors && (
        <p className="inf-err" role="alert" aria-live="polite">
          {registerError?.message}
        </p>
      )}
      <button className="btn" type="submit" disabled={isRegistering}>
        {t("createAccount")}
      </button>
    </form>
  );
}
