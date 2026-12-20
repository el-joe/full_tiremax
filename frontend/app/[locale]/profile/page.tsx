import { pageMeta } from "@/helpers/seo";
export const generateMetadata = () => pageMeta("profile", "/profile");
import Account from "@/components/tm/pages/Account";

export default function page() {
  return <Account />;
}
