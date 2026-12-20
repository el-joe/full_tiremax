"use client";
import { useState } from "react";
import { useSearchParams } from "next/navigation";
import { useQueryState } from "nuqs";
import { useTranslations } from "next-intl";
import { useAuthContext } from "@/providers/AuthProvider";
import { Modal } from "../tm/ui";
import LoginForm from "../auth/LoginForm";
import RegisterForm from "../auth/RegisterForm";

/** Sign-in / sign-up dialog; opened by `authDialog.setOpen(true)` or the `?authDialog=on` query. */
export default function AuthDialog() {
  const t = useTranslations("auth");
  const { authDialog } = useAuthContext();
  const hasPhone = !!useSearchParams().get("phone");
  const [, setAuthDialogParam] = useQueryState("authDialog");
  // a link that carries the customer's phone is an invitation to create the account
  const [picked, setTab] = useState<"login" | "register">();
  const tab = picked ?? (hasPhone ? "register" : "login");
  return (
    <Modal
      open={authDialog.open}
      onClose={() => {
        authDialog.setOpen(false);
        setAuthDialogParam(null);
      }}
    >
      <div className="tabs ac-auth" role="tablist">
        {(["login", "register"] as const).map((k) => (
          <button key={k} type="button" role="tab" aria-selected={tab === k} className={tab === k ? "active" : undefined} onClick={() => setTab(k)}>
            {t(k)}
          </button>
        ))}
      </div>
      {tab === "login" ? <LoginForm /> : <RegisterForm />}
    </Modal>
  );
}
