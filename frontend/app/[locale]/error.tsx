"use client";

import { Box, Button, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";

/** Route error boundary: translated message + retry instead of a bare "error". */
const ErrorPage = ({ reset }: { error: Error & { digest?: string }; reset: () => void }) => {
  const t = useTranslations("errorPage");
  return (
    <Box bg="white" color="black" rounded="24px" mx="auto" my="48px" maxW="560px" px="24px" py="40px" textAlign="center">
      <Text fontSize={{ base: "22px", md: "28px" }} fontWeight="bold" mb="20px">
        {t("title")}
      </Text>
      <Button onClick={reset}>{t("retry")}</Button>
    </Box>
  );
};

export default ErrorPage;
