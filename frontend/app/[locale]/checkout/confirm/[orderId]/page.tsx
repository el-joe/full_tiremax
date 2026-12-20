import { getLocale } from "next-intl/server";
import { redirect } from "next/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { IOrder } from "@/types";
import Thanks from "@/components/tm/checkout/Thanks";

export default async function page({ params }: { params: Promise<{ orderId: string }> }) {
  const { orderId } = await params;
  const locale = await getLocale();
  let order: IOrder;
  try {
    order = (await axiosInstance<{ data: IOrder }>(`orders/${orderId}`)).data.data;
  } catch {
    redirect(`/${locale}`);
  }
  return (
    <div className="tm tm-page">
      <Thanks order={order} />
    </div>
  );
}
