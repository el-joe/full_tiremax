"use client";

import React from "react";
import { Button, Box, VStack, Badge } from "@chakra-ui/react";
import { SubmitHandler, useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import Input from "../ui/Input";
import { RegisterFormValues, registerSchema } from "@/Schemas/authSchemas";
import { useSearchParams } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useAuthContext } from "@/providers/AuthProvider";
import type { AxiosError } from "axios";

type TApiValidationError = {
  message?: string;
  errors?: Record<string, string[]>;
};

export default function RegisterForm() {
  const t = useTranslations("auth");
  const locale = useLocale();
  const searchParams = useSearchParams();

  const {
    register: registerUser,
    isRegistering,
    registerIsError,
    registerError,
  } = useAuthContext();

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

  const onSubmit: SubmitHandler<RegisterFormValues> = async (data) => {
    registerUser(
      {
        name: data.name,
        phone: data.phone,
        password: data.password,
        password_confirmation: data.password_confirmation,
        address: data?.address,
        email: data?.email,
        locale,
      },
      {
        // map the API's per-field validation errors onto the matching inputs
        onError: (err: unknown) => {
          const fieldErrors = (err as AxiosError<TApiValidationError>)?.response
            ?.data?.errors;
          if (!fieldErrors) return;
          let focused = false;
          Object.entries(fieldErrors).forEach(([field, messages]) => {
            if (!(field in data) || !messages?.length) return;
            setError(
              field as keyof RegisterFormValues,
              { type: "server", message: messages[0] },
              { shouldFocus: !focused },
            );
            focused = true;
          });
        },
      },
    );
  };

  // client (zod) errors are translation keys; server errors are already translated by the API
  const getErrorMessage = React.useCallback(
    (error?: { message?: string; type?: string }) => {
      if (!error?.message) return "";
      return error.type === "server" ? error.message : t(error.message);
    },
    [t],
  );
  // hide the generic banner when field-level errors already explain the failure
  const hasFieldErrors = Object.values(errors).some(
    (e) => (e as { type?: string })?.type === "server",
  );

  return (
    <Box minW={{ base: "0", md: "320px" }} w="full">
      <form onSubmit={handleSubmit(onSubmit)}>
        <VStack gap="20px" alignItems="stretch">
          <Input
            label={t("fullName")}
            placeholder={t("enterFullName")}
            register={register("name")}
            err={!!errors.name?.message}
            errMes={getErrorMessage(errors.name)}
            type="text"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "16px" }}
          />

          <Input
            label={t("phoneNumber")}
            placeholder={t("enterPhoneNumber")}
            register={register("phone")}
            err={!!errors.phone?.message}
            errMes={getErrorMessage(errors.phone)}
            type="tel"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "16px" }}
          />

          <Input
            label={t("emailOptional")}
            placeholder={t("enterEmail")}
            register={register("email")}
            err={!!errors.email?.message}
            errMes={getErrorMessage(errors.email)}
            type="email"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "16px" }}
          />

          <Input
            label={t("password")}
            placeholder={t("enterPassword")}
            register={register("password")}
            err={!!errors.password?.message}
            errMes={getErrorMessage(errors.password)}
            type="password"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "sm" }}
          />

          <Input
            label={t("confirmPassword")}
            placeholder={t("confirmYourPassword")}
            register={register("password_confirmation")}
            err={!!errors.password_confirmation?.message}
            errMes={getErrorMessage(errors.password_confirmation)}
            type="password"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "sm" }}
          />

          <Input
            label={t("addressOptional")}
            placeholder={t("enterAddress")}
            register={register("address")}
            err={!!errors.address?.message}
            errMes={getErrorMessage(errors.address)}
            type="text"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "16px" }}
          />

          {registerIsError && !hasFieldErrors && (
            <Badge
              p="12px"
              rounded="12px"
              fontWeight="semibold"
              colorPalette="red"
              aria-live="polite"
            >
              {registerError?.message}
            </Badge>
          )}

          <Button
            type="submit"
            size="lg"
            rounded={{ base: "14px", md: "16px" }}
            h={{ base: "52px", md: "11" }}
            color={{ base: "#0E0E0E", md: "white" }}
            fontWeight={{ base: "800", md: "medium" }}
            loading={isRegistering}
            w="full"
          >
            {t("createAccount")}
          </Button>
        </VStack>
      </form>
    </Box>
  );
}
