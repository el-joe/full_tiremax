import Container from "@/components/ui/Container";
import { Text } from "@chakra-ui/react";
import { Metadata } from "next";
import React, { Suspense } from "react";

export const metadata: Metadata = {
  title: "store",
};

type Props = {
  children: React.ReactNode;
};

const layout = ({ children }: Props) => {
  return (
    <Container
      px={{ base: "0", lg: "30px", xl: "40px", "2xl": "60px" }}
      py={{ base: "0", lg: "42px", xl: "80px" }}
      roundedTop={{ base: "0", lg: "50px" }}
      overflow={{ base: "visible", lg: "hidden" }}
    >
      <Suspense fallback={<Text fontSize={"48px"}>...</Text>}>
        {children}
      </Suspense>
    </Container>
  );
};

export default layout;
