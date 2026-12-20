"use client";
import { useEffect, useRef } from "react";
import { createPortal } from "react-dom";

/** Native <dialog> for the prototype's own dialogs (#rxbox, .rvLight), which bring their own header. */
export default function Dlg({
  open,
  onClose,
  id,
  className = "",
  children,
}: {
  open: boolean;
  onClose: () => void;
  id?: string;
  className?: string;
  children: React.ReactNode;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) {
      d.showModal();
      d.scrollTop = 0;
    }
    if (!open && d.open) d.close();
  }, [open]);
  // on <body>, like the prototype's dialogs: card and section rules must not reach inside
  if (!open) return null;
  return createPortal(
    <dialog
      ref={ref}
      id={id}
      className={`tm ${className}`}
      onClose={onClose}
      onClick={(e) => e.target === ref.current && onClose()}
    >
      {children}
    </dialog>,
    document.body,
  );
}

/** Only one video plays at a time on the page. */
export const soloPlay = (e: React.SyntheticEvent<HTMLVideoElement>) =>
  document.querySelectorAll("video").forEach((v) => v !== e.currentTarget && v.pause());
