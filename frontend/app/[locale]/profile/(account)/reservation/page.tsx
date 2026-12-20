import { getTranslations } from "next-intl/server";
import { AxiosError } from "axios";
import Bookings from "@/components/tm/account/Bookings";
import { IApiMetaRes, IReservation } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

export default async function page() {
  try {
    const { data } = await axiosInstance.get<{ data: IReservation[]; meta: IApiMetaRes }>("bookings");
    return <Bookings data={data.data} meta={data.meta} />;
  } catch (error: unknown) {
    if (error instanceof AxiosError) return <Bookings data={[]} />;
    return <div>{(await getTranslations())("unexpectedError")}</div>;
  }
}
