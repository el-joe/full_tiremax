import { getTranslations } from "next-intl/server";
import { AxiosError } from "axios";
import Orders from "@/components/tm/account/Orders";
import { IApiMetaRes, IOrder } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

export default async function page() {
  try {
    const { data } = await axiosInstance.get<{ data: IOrder[]; meta: IApiMetaRes }>("orders");
    return <Orders data={data.data} meta={data.meta} />;
  } catch (error: unknown) {
    if (error instanceof AxiosError) return <Orders data={[]} />;
    return <div>{(await getTranslations())("unexpectedError")}</div>;
  }
}
