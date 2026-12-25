import { getLocale } from "next-intl/server";
import { redirect } from "next/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { IOrder } from "@/types";
import Thanks from "@/components/tm/checkout/Thanks";

export default async function page({ params, searchParams }: { params: Promise<{ orderId: string }>; searchParams: Promise<{ phone?: string }> }) {
  const { orderId } = await params;
  // a guest order also opens by reference + the phone used at checkout (the API checks both)
  const { phone } = await searchParams;
  const locale = await getLocale();
  let order: IOrder;
  try {
    order = (await axiosInstance<{ data: IOrder }>(`orders/${orderId}`, { params: phone ? { phone } : undefined })).data.data;
  } catch {
    redirect(`/${locale}`);
  }
  return (
    <div className="tm tm-page">
      <Thanks order={order} />
    </div>
  );
}
