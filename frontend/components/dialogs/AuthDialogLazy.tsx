"use client";
import dynamic from "next/dynamic";
import { useState } from "react";
import { useAuthContext } from "@/providers/AuthProvider";

// the login/register forms (zod + react-hook-form) are downloaded the first time the dialog opens, not with every page
const AuthDialog = dynamic(() => import("./AuthDialog"), { ssr: false });

export default function AuthDialogLazy() {
  const { authDialog } = useAuthContext();
  const [used, setUsed] = useState(false);
  if (authDialog.open && !used) setUsed(true);
  return used ? <AuthDialog /> : null;
}
