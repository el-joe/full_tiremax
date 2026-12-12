import { pageMeta } from "@/helpers/seo";
import { ReservationProvider } from "@/providers/ReservationProvider";
import React from "react";

export const generateMetadata = () => pageMeta("reservation", "/services/reservation");

export default function layout({ children }: { children: React.ReactNode }) {
  return <ReservationProvider>{children}</ReservationProvider>;
}
