"use client";
import { Tabs } from "@chakra-ui/react";
import Dialog from "../ui/Dialog";
import LoginForm from "../auth/LoginForm";
import RegisterForm from "../auth/RegisterForm";
import { LuLogIn, LuUserPlus } from "react-icons/lu";
import useDir from "@/hooks/useDir";
import { useTranslations } from "next-intl";
import { useAuthContext } from "@/providers/AuthProvider";
import { useQueryState } from "nuqs";
import { useSearchParams } from "next/navigation";

export default function AuthDialog() {
  const dir = useDir();
  const t = useTranslations("auth");
  const { authDialog } = useAuthContext();
  const hasPhone = !!useSearchParams().get("phone");
  const [, setAuthDialogPram] = useQueryState("authDialog");
  return (
    <Dialog
      value={authDialog}
      closeIconButton
      onExitComplete={() => setAuthDialogPram(null)}
      // below md: full-width bottom sheet; md+ values equal the Dialog/recipe defaults
      contentProps={{
        maxW: { base: "100%", md: "lg" },
        w: { base: "100%", md: "unset" },
        minW: { base: "0", md: "320px" },
        mt: { base: "auto", md: "var(--dialog-margin, var(--dialog-base-margin))" },
        mb: { base: "0", md: "var(--dialog-margin, var(--dialog-base-margin))" },
        borderRadius: { base: "24px 24px 0 0", md: "l3" },
        maxH: { base: "92dvh", md: "none" },
        overflowY: { base: "auto", md: "visible" },
        pb: { base: "env(safe-area-inset-bottom)", md: "0" },
      }}
    >
      <Tabs.Root defaultValue={hasPhone ? "register" : "login"}>
        <Tabs.List dir={dir}>
          <Tabs.Trigger value="login">
            <LuLogIn />
            {t("login")}
          </Tabs.Trigger>
          <Tabs.Trigger value="register">
            <LuUserPlus />
            {t("register")}
          </Tabs.Trigger>
        </Tabs.List>
        <Tabs.Content value="login" dir={dir} minW={{ base: "0", md: "440px" }}>
          {" "}
          <LoginForm />
        </Tabs.Content>
        <Tabs.Content value="register" dir={dir} minW={{ base: "0", md: "440px" }}>
          {" "}
          <RegisterForm />
        </Tabs.Content>
      </Tabs.Root>
    </Dialog>
  );
}
