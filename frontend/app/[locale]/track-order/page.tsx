import { pageMeta } from "@/helpers/seo";
import TrackOrder from "@/components/tm/checkout/TrackOrder";

export const generateMetadata = () => pageMeta("trackOrder", "/track-order");

export default async function page({ searchParams }: { searchParams: Promise<{ reference?: string; phone?: string; type?: string }> }) {
  const { reference, phone, type } = await searchParams;
  return (
    <div className="tm tm-page">
      <TrackOrder reference={reference} phone={phone} type={type} />
    </div>
  );
}
