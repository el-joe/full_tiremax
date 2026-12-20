"use client";
import { useTm } from "@/components/tm/TmProvider";
import { WaIcon } from "@/components/tm/ui";

/** Green WhatsApp pill (prototype `waButton`). */
export function WaButton({ label, lead }: { label: string; lead?: string }) {
  const { help } = useTm();
  return (
    <button type="button" className="waLink" onClick={() => help(lead)}>
      <WaIcon />
      {label}
    </button>
  );
}

export function AskButton({ label }: { label: string }) {
  const { help } = useTm();
  return (
    <button type="button" className="btn ghost" onClick={() => help()}>
      {label}
    </button>
  );
}
