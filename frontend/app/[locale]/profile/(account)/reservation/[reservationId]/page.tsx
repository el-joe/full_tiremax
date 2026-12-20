import { getLocale } from "next-intl/server";
import { redirect } from "next/navigation";
import BookingDetail from "@/components/tm/account/BookingDetail";
import { IReservation } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

export default async function page({ params }: { params: Promise<{ reservationId: string }> }) {
  const { reservationId } = await params;
  const booking = await axiosInstance<{ data: IReservation }>(`bookings/${reservationId}`)
    .then((r) => r.data.data)
    .catch(() => null);
  if (!booking) redirect(`/${await getLocale()}/profile/reservation`);
  return <BookingDetail booking={booking} />;
}
