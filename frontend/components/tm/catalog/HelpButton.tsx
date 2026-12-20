"use client";
import { useTm } from "../TmProvider";
import { WaIcon } from "../ui";

export default function HelpButton({ label }: { label: string }) {
  const { help } = useTm();
  return (
    <button className="waLink" onClick={() => help()}>
      <WaIcon />
      {label}
    </button>
  );
}
