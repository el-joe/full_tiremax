import { pageMeta } from "@/helpers/seo";
import ContactUsSection from "@/components/shared/ContactUsSection";

export const generateMetadata = () => pageMeta("contact", "/contact");

export default function page() {
  return <ContactUsSection />;
}
