import { pageMeta } from "@/helpers/seo";
import CompareView from "@/components/tm/catalog/CompareView";

export const generateMetadata = () => pageMeta("compare", "/compare");

export default function Page() {
  return (
    <div className="tm tm-page">
      <CompareView />
    </div>
  );
}
