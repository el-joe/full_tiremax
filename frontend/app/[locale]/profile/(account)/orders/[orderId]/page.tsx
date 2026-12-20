import { getLocale } from "next-intl/server";
import { redirect } from "next/navigation";
import OrderDetail from "@/components/tm/account/OrderDetail";
import { IOrder } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

export default async function page({ params }: { params: Promise<{ orderId: string }> }) {
  const { orderId } = await params;
  const order = await axiosInstance<{ data: IOrder }>(`orders/${orderId}`)
    .then((r) => r.data.data)
    .catch(() => null);
  if (!order) redirect(`/${await getLocale()}`);
  return <OrderDetail order={order} />;
}
