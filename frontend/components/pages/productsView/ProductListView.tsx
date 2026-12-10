import ProductCard from "@/components/shared/ProductCard";
import { useTranslations } from "next-intl";
import Pagination from "@/components/ui/Pagination";
import { IApiMetaRes, IProduct } from "@/types";
import { Box, Center, HStack, Image } from "@chakra-ui/react";
import { MobileLoadMore, MobileResultsBar } from "@/components/mobile/store/MobileStoreList";

type Props = {
  data: IProduct[];
  paginationInfo: IApiMetaRes;
};

const ProductListView = ({ data, paginationInfo }: Props) => {
  const t = useTranslations();
  return (
    <Box>
      <MobileResultsBar hideFrom="lg" mb="10px" total={paginationInfo?.pagination?.total ?? data.length} />
      {!data.length && (
        <Center>
          <Image
            src="/images/no_products.webp"
            alt={t("noProductsAvailable")}
            maxW={{ base: "100%", lg: "400px" }}
          />
          {/* <Text fontSize={"80px"}>Oops! No Data here</Text> */}
        </Center>
      )}
      <HStack
        flexWrap={"wrap"}
        gapX={{ base: "14px", md: "14px", xl: "18px", "2xl": "24px" }}
        gapY={{ base: "14px", lg: "48px" }}
        alignItems={"stretch"}
      >
        {data.map((product) => (
          <ProductCard key={product.id} product={product} />
        ))}
      </HStack>
      <MobileLoadMore hideFrom="lg" mt="20px" shown={data.length} total={paginationInfo?.pagination?.total ?? 0} />
      <Box hideBelow="lg" justifySelf={"center"} mt={"68px"}>
        <Pagination
          currentPage={paginationInfo?.pagination?.current_page}
          itemsCount={paginationInfo?.pagination?.total}
          pageSize={paginationInfo?.pagination?.per_page}
        />
      </Box>
    </Box>
  );
};

export default ProductListView;
