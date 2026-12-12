import { pageMeta } from "@/helpers/seo";
import ProfileNav from "@/components/pages/profile/ProfileNav";
import Container from "@/components/ui/Container";
import { MobileProfileTitle } from "@/components/mobile/pages/MobileProfile";
import { sheet } from "@/components/mobile/pages/ui";
import { Box, HStack } from "@chakra-ui/react";
import React from "react";

export const generateMetadata = () => pageMeta("profile", "/profile");

type Props = {
  children: React.ReactNode;
};

export default function layout({ children }: Props) {
  return (
    <>
    <MobileProfileTitle />
    <Container {...sheet}>
      <HStack gap={0} align={"stretch"} flexDir={{ base: "column", md: "row" }}>
        <ProfileNav />
        <Box px={{ base: "0", lg: "40px", "2xl": "60px" }} flex={1} minW="0">
          {children}
        </Box>
      </HStack>
    </Container>
    </>
  );
}
