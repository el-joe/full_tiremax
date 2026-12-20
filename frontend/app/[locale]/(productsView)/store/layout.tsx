import { pageMeta } from "@/helpers/seo";

export const generateMetadata = () => pageMeta("store", "/store");

export default function Layout({ children }: { children: React.ReactNode }) {
  return children;
}
