import { getTranslations } from "next-intl/server";
import { AxiosError } from "axios";
import Addresses from "@/components/tm/account/Addresses";
import { IAddress } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

export default async function page() {
  try {
    const { data } = await axiosInstance.get<{ data: IAddress[] }>("addresses");
    return <Addresses data={data.data} />;
  } catch (error: unknown) {
    if (error instanceof AxiosError) return <Addresses data={[]} />;
    return <div>{(await getTranslations())("unexpectedError")}</div>;
  }
}
