import { pageMeta } from "@/helpers/seo";
import Alerts from "@/components/tm/pages/Alerts";

export const generateMetadata = () => pageMeta("notifications", "/notifications");

export default function page() {
  return <Alerts />;
}
