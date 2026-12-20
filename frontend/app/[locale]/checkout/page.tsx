import { pageMeta } from "@/helpers/seo";
import Checkout from "@/components/tm/checkout/Checkout";

export const generateMetadata = () => pageMeta("checkout", "/checkout");

export default function page() {
  return (
    <div className="tm tm-page">
      <Checkout />
    </div>
  );
}
