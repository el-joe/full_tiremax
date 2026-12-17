"use client";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { useCartContext } from "@/providers/CartProvider";
import { Box, Button, HStack, Input, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useState } from "react";
import { LuTag } from "react-icons/lu";

// mobile: same logic, card-style presentation from the mobile redesign (M05)
const ApplyOfferInput = ({ mobile }: { mobile?: boolean }) => {
  const t = useTranslations("cartAndPayment");
  const { applyOffer, removeOffer, appliedOffer, applyOfferError, isApplyingOffer } =
    useCartContext();
  const [code, setCode] = useState("");

  const handleApply = () => {
    if (!code.trim()) return;
    applyOffer({ code: code.trim() });
  };

  const handleRemove = () => {
    removeOffer();
    setCode("");
  };

  if (mobile) {
    return (
      <Box w="full" bg="white" border="1px solid #E7E7EA" rounded="16px" p="8px" data-testid="m-coupon">
        <HStack gap="8px" ps="8px">
          <Box color="#A1A1AA" fontSize="20px" flexShrink={0}><LuTag /></Box>
          <Input
            value={code}
            onChange={(e) => setCode(e.target.value)}
            placeholder={t("enterOfferCode")}
            border="none"
            px="4px"
            h="44px"
            fontSize="16px"
            _focusVisible={{ outline: "none" }}
            disabled={!!appliedOffer}
          />
          <Button
            onClick={appliedOffer ? handleRemove : handleApply}
            loading={!appliedOffer && isApplyingOffer}
            h="44px"
            px="18px"
            rounded="12px"
            bg="#0E0E0E"
            color="white"
            fontWeight="800"
            fontSize="14px"
          >
            {appliedOffer ? t("removeOffer") : t("apply")}
          </Button>
        </HStack>
        {appliedOffer && (
          <Text px="8px" pt="6px" fontSize="13px" fontWeight="bold" color="#16A34A">
            {t("offerApplied", { title: appliedOffer.offer.title })} (-
            {appliedOffer.discount.toLocaleString("en-US")} <CurrencySymbol />)
          </Text>
        )}
        {!appliedOffer && applyOfferError && (
          <Text px="8px" pt="6px" fontSize="13px" color="#DC2626">{applyOfferError}</Text>
        )}
      </Box>
    );
  }

  return (
    <Box w={"full"}>
      <HStack gap={"8px"}>
        <Input
          value={code}
          onChange={(e) => setCode(e.target.value)}
          placeholder={t("enterOfferCode")}
          rounded={"16px"}
          bg="#F9FAFB"
          fontSize={{ base: "12px", md: "16px" }}
          disabled={!!appliedOffer}
        />
        {appliedOffer ? (
          <Button
            onClick={handleRemove}
            rounded={"16px"}
            fontWeight={"bold"}
            px={"20px"}
          >
            {t("removeOffer")}
          </Button>
        ) : (
          <Button
            onClick={handleApply}
            loading={isApplyingOffer}
            rounded={"16px"}
            fontWeight={"bold"}
            px={"20px"}
          >
            {t("apply")}
          </Button>
        )}
      </HStack>
      {appliedOffer && (
        <Text mt="8px" fontSize={"14px"} fontWeight={"bold"} color={"green"}>
          {t("offerApplied", { title: appliedOffer.offer.title })} (-
          {appliedOffer.discount.toLocaleString("en-US")}
          <CurrencySymbol />)
        </Text>
      )}
      {!appliedOffer && applyOfferError && (
        <Text mt="8px" fontSize={"14px"} color={"red"}>
          {applyOfferError}
        </Text>
      )}
    </Box>
  );
};

export default ApplyOfferInput;
