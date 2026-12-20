import { pageMeta } from "@/helpers/seo";
import CartPanel from "@/components/tm/checkout/CartPanel";

export const generateMetadata = () => pageMeta("cart", "/cart");

export default function page() {
  return (
    <div className="tm tm-page">
      <CartPanel />
    </div>
  );
}
