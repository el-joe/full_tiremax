import Actions from "@/components/pages/productView/Actions";
import ProductDetails from "@/components/pages/productView/ProductDetails";
import ProductImagesPreview from "@/components/pages/productView/ProductImagesPreview";
import { IProduct, IProductReviewMeta, IReview } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { Box, HStack } from "@chakra-ui/react";
import MobileProductView from "@/components/mobile/store/MobileProductView";

interface props {
  params: Promise<{ slug: string }>;
}

const page = async ({ params }: props) => {
  const slug = (await params).slug;
  const { data } = await axiosInstance<{ data: IProduct }>(`products/${slug}`);
  const { data: reviewsData } = await axiosInstance<{
    data: IReview[];
    meta: IProductReviewMeta;
  }>(`reviews/${slug}`);
  const related = await axiosInstance<{ data: IProduct[] }>(`products/${slug}/related`)
    .then((r) => r.data.data ?? [])
    .catch(() => [] as IProduct[]);
  return (
    <>
      <MobileProductView hideFrom="lg" product={data.data} reviews={reviewsData} related={related} />
      <Box hideBelow="lg">
      <HStack
        gap={{ base: "16px", md: "26px", lg: "32px", xl: "40px" }}
        flexWrap={"wrap"}
        align={"start"}
        pb={{ base: "66px", "2xl": "36px" }}
      >
        <ProductImagesPreview product={data.data} />
        <ProductDetails product={data.data} reviews={reviewsData} />
      </HStack>
      <Actions product={data.data} />
      </Box>
    </>
  );
};

export default page;
