import { pageMeta } from "@/helpers/seo";
import { Text } from "@chakra-ui/react";

import React, { Suspense } from "react";

export const generateMetadata = () => pageMeta("offers", "/offers");

type props = {
  allOffersList: React.ReactNode;
};

const page = async ({ allOffersList }: props) => {
  return (
    <Suspense fallback={<Text fontSize={"48px"}>...</Text>}>
      {allOffersList}
    </Suspense>
  );
};

export default page;
