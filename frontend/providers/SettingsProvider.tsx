"use client";
import { createContext, useContext } from "react";
import type { PublicSettings } from "@/helpers/getPublicSettings";

const SettingsContext = createContext<PublicSettings | null>(null);

/** Public admin settings (fetched once in the root layout) for client components. */
export const SettingsProvider = ({ value, children }: { value: PublicSettings | null; children: React.ReactNode }) => (
  <SettingsContext.Provider value={value}>{children}</SettingsContext.Provider>
);

export const useSettings = () => useContext(SettingsContext);
