"use client";
import toast from "react-hot-toast";
import { useTranslations } from "next-intl";
import { useRouter } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import type { IReservation } from "@/types";
import { Confirm } from "./bits";

export const isActive = (s: string) => s === "pending" || s === "confirmed";

/** Reschedule (cancel, then book the same service again) and cancel, for a booking that can still change. */
export default function BookingActions({ booking, className = "btn ghost" }: { booking: IReservation; className?: string }) {
  const t = useTranslations("profile");
  const tc = useTranslations();
  const router = useRouter();
  if (!isActive(booking.status)) return null;
  const cancel = () => axiosInstance.post(`bookings/${booking.id}/cancel`);
  return (
    <>
      <Confirm
        className={className}
        label={t("reschedule")}
        title={t("rescheduleBooking")}
        text={t("rescheduleBookingWarning")}
        yes={t("continue")}
        no={t("keepBooking")}
        safe
        onYes={async () => {
          await cancel();
          router.push(`/services/reservation?service_id=${booking.service.id}&branch_id=${booking.branch.id}`);
        }}
      />
      <Confirm
        className={className === "btn ghost" ? "btn ghost ac-danger" : "tm-drop"}
        label={t("cancelBooking")}
        title={t("cancelBooking")}
        text={t("cancelBookingWarning")}
        yes={t("cancelBooking")}
        no={t("keepBooking")}
        onYes={async () => {
          await cancel();
          toast.success(tc("bookingCancelled"));
          router.refresh();
        }}
      />
    </>
  );
}
