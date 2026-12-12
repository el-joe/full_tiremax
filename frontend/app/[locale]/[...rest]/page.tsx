import { notFound } from "next/navigation";

// unknown paths under a locale render the branded [locale]/not-found page (audit M-05)
export default function CatchAll() {
  notFound();
}
