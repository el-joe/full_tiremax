import { pageMeta } from "@/helpers/seo";
export const generateMetadata = () => pageMeta("home", "/");
import BannersGridSection from "@/components/pages/home/BannersGridSection";
import ContactUsSection from "@/components/shared/ContactUsSection";
import HeroSection from "@/components/pages/home/HeroSection";
import RecommendedOffersSection from "@/components/pages/home/RecommendedOffersSection";
import RecommendedSection from "@/components/pages/home/RecommendedSection";
import ReservationSection from "@/components/pages/home/ReservationSection";
import WhyUsSection from "@/components/pages/home/WhyUsSection";
import WhyTiremaxPoints from "@/components/pages/home/WhyTiremaxPoints";
import BrandsStrip from "@/components/pages/home/BrandsStrip";
import InstallmentBanner from "@/components/pages/home/InstallmentBanner";
import HotOffersSection from "@/components/pages/home/HotOffersSection";
import BestSellersSection from "@/components/pages/home/BestSellersSection";
import ServicesShowcase from "@/components/pages/home/ServicesShowcase";
import BranchesSection from "@/components/pages/home/BranchesSection";
import ReviewsSection from "@/components/pages/home/ReviewsSection";
import ArticlesSection from "@/components/pages/home/ArticlesSection";
import MobileHome from "@/components/mobile/home/MobileHome";
import { Box } from "@chakra-ui/react";
import { getPublicSettings } from "@/helpers/getPublicSettings";
import { IHomeResponse } from "@/types";
import axiosInstance from "@/utils/axiosInstance";

export default async function Home() {
  const endpoint = "home";
  const { data } = await axiosInstance<{ data: IHomeResponse }>(endpoint);
  const settings = await getPublicSettings();
  return (
    <>
      {/* mobile + tablet (< lg): app-style home; desktop keeps the original sections untouched */}
      <MobileHome data={data.data} settings={settings} />
      <Box hideBelow="lg" data-desktop-home>
        <HeroSection settings={settings} />
        {/* Recommended Tires for You section */}
        <RecommendedSection data={data.data.featured} />
        <BannersGridSection settings={settings} />
        <ReservationSection />
        <RecommendedOffersSection data={data.data.offers} />
        <WhyUsSection settings={settings} />
        {/* new sections */}
        <WhyTiremaxPoints />
        <BrandsStrip brands={data.data.brands} />
        <InstallmentBanner />
        <HotOffersSection data={data.data.hot_offers} />
        <BestSellersSection data={data.data.top_sellers} />
        <ServicesShowcase />
        <BranchesSection />
        <ReviewsSection settings={settings} />
        <ArticlesSection />
        <ContactUsSection />
      </Box>
    </>
  );
}
