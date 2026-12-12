"use client";

import React from "react";
import { Button, Box, VStack, Badge } from "@chakra-ui/react";
import { SubmitHandler, useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import Input from "../ui/Input";
import { LoginFormValues, loginSchema } from "@/Schemas/authSchemas";
import { useTranslations } from "next-intl";
import { useAuthContext } from "@/providers/AuthProvider";
import { useSettings } from "@/providers/SettingsProvider";

export default function LoginForm() {
  const t = useTranslations("auth");
  const { login, isLogging, loginIsError, loginError } = useAuthContext();
  const settings = useSettings();
  // shortcut: no self-service reset API yet — support resets it over WhatsApp; replace with an OTP flow when the API has one
  const resetUrl = settings?.whatsapp_url
    ? `${settings.whatsapp_url.split("?")[0]}?text=${encodeURIComponent(t("forgotPasswordMessage"))}`
    : settings?.site_phone ? `tel:${settings.site_phone}` : null;

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
    defaultValues: { identifier: "", password: "" },
  });

  const onSubmit: SubmitHandler<LoginFormValues> = async (data) => {
    // delegate to auth provider
    login({ login: data.identifier, password: data.password });
  };

  const getErrorMessage = React.useCallback(
    (errorMessage?: string) => (errorMessage ? t(errorMessage) : ""),
    [t],
  );

  return (
    <Box minW={{ base: "0", md: "320px" }} w="full">
      <form onSubmit={handleSubmit(onSubmit)}>
        <VStack gap="20px" alignItems="stretch">
          <Input
            label={t("emailOrPhoneNumber")}
            placeholder={t("enterEmailOrPhoneNumber")}
            register={register("identifier")}
            err={!!errors.identifier?.message}
            errMes={getErrorMessage(errors.identifier?.message?.toString())}
            type="text"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "16px" }}
          />

          <Input
            label={t("password")}
            placeholder={t("enterPassword")}
            register={register("password")}
            err={!!errors.password?.message}
            errMes={getErrorMessage(errors.password?.message?.toString())}
            type="password"
            h="auto"
            p={{ base: "14px", md: "16px" }}
            fontSize={{ base: "16px", md: "sm" }}
          />

          {resetUrl && (
            <Box asChild alignSelf="end" fontSize="14px" fontWeight="bold" color="#B7791F" mt="-6px" minH="32px">
              <a href={resetUrl} target="_blank" rel="noopener noreferrer" data-testid="forgot-password">
                {t("forgotPassword")}
              </a>
            </Box>
          )}

          {loginIsError && (
            <Badge
              p="12px"
              rounded="12px"
              fontWeight="semibold"
              colorPalette="red"
              aria-live="polite"
            >
              {/* API messages may be translation keys or plain strings; call t() for keys */}
              {loginError?.message}
            </Badge>
          )}

          <Button
            type="submit"
            size="lg"
            rounded={{ base: "14px", md: "16px" }}
            h={{ base: "52px", md: "11" }}
            color={{ base: "#0E0E0E", md: "white" }}
            fontWeight={{ base: "800", md: "medium" }}
            loading={isLogging}
            w="full"
          >
            {t("signIn")}
          </Button>
        </VStack>
      </form>
    </Box>
  );
}
