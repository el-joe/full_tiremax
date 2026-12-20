import { pageMeta } from "@/helpers/seo";

export const generateMetadata = () => pageMeta("offers", "/offers");

export default function Layout({ allOffersList }: { allOffersList: React.ReactNode }) {
  return allOffersList;
}
