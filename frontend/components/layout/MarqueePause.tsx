"use client";
import { useState } from "react";
import { LuPause, LuPlay } from "react-icons/lu";

/** WCAG 2.2.2: moving content needs a pause control (audit M-08/L-02). Toggles [data-paused] on the bar. */
export default function MarqueePause({ label }: { label: string }) {
  const [paused, setPaused] = useState(false);
  return (
    <button
      type="button"
      aria-label={label}
      aria-pressed={paused}
      onClick={(e) => {
        const bar = e.currentTarget.parentElement!;
        bar.toggleAttribute("data-paused", !paused);
        setPaused(!paused);
      }}
      style={{ position: "absolute", insetInlineEnd: 8, top: "50%", transform: "translateY(-50%)", zIndex: 2, width: 28, height: 28, borderRadius: 999, background: "rgba(0,0,0,.85)", color: "#fff", display: "grid", placeItems: "center" }}
    >
      {paused ? <LuPlay size={14} /> : <LuPause size={14} />}
    </button>
  );
}
