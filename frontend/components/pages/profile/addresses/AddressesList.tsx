"use client";
import RemoveAddressDialog from "@/components/dialogs/RemoveAddressDialog";
import SetAsDefaultAddressDialog from "@/components/dialogs/SetDefaultAddressDialog";
import { IAddress } from "@/types";
import { EmptyState } from "@/components/mobile/pages/ui";
import { LuMapPin } from "react-icons/lu";
import {
  Badge,
  Box,
  Button,
  Center,
  Heading,
  HStack,
  Icon,
  IconButton,
  Text,
  VStack,
} from "@chakra-ui/react";
import { useLocale } from "next-intl";
import React from "react";
import { FaMapLocationDot } from "react-icons/fa6";
import { FiCheckCircle, FiMapPin } from "react-icons/fi";
import { RiDeleteBin6Line } from "react-icons/ri";
import { useTranslations } from "use-intl";

type Props = {
  data: IAddress[];
};

export default function AddressesList({ data }: Props) {
  const t = useTranslations("profile");
  const locale = useLocale();
  if (!data.length)
    return (
      <>
        <Box hideFrom="lg" maxW="720px" mx="auto" mt="16px">
          <EmptyState icon={<LuMapPin />} title={t("noAddressYet")} />
        </Box>
        <Center hideBelow="lg">
          <Text py="40px" fontSize={"28px"} fontWeight={"bold"}>
            {t("noAddressYet")}
          </Text>
        </Center>
      </>
    );
  return (
    <HStack
      justify={"space-between"}
      mt={{ base: "28px", lg: "24px" }}
      align={"stretch"}
      flexWrap={"wrap"}
      gap={{ base: "24px", md: "16px" }}
      maxW={{ base: "720px", lg: "none" }}
      mx={{ base: "auto", lg: "0" }}
    >
      {data.map((address) => (
        <VStack
          key={address.id}
          position={"relative"}
          w={{ base: "full", md: "calc((100% - 16px) / 2)" }}
          maxW={{ base: "none", lg: "420px" }}
          rounded="16px"
          p={{ base: "16px", lg: "24px" }}
          bg={{ base: "white", lg: "transparent" }}
          border={"1px solid"}
          borderColor={address.is_default ? "primary" : "#E5E7EB"}
          align={"stretch"}
          gap={"20px"}
          boxShadow={
            address.is_default
              ? "0 4px 6px -4px #FDB60433, 0 10px 15px -3px #FDB60433"
              : "unset"
          }
        >
          <HStack>
            <Center
              bg={address.is_default ? "#FDB6041A" : "#F3F4F6"}
              rounded={"14px"}
              w="48px"
              h="48px"
            >
              <Icon
                size={"md"}
                color={address.is_default ? "primary" : "black"}
              >
                <FaMapLocationDot />
              </Icon>
            </Center>
            <Box>
              <Heading>{address.governorate.name}</Heading>
              <Text fontSize={"14px"} color="gray-2">
                {address.full_name}
              </Text>
            </Box>
            <RemoveAddressDialog
              trigger={
                <IconButton
                  variant={"ghost"}
                  color={"black"}
                  size={{ base: "xs", lg: "sm", xl: "md" }}
                  minW={{ base: "44px", lg: "auto" }}
                  h={{ base: "44px", lg: "auto" }}
                  ms={"auto"}
                >
                  <RiDeleteBin6Line className="w-3! lg:w-4! xl:w-8!" />
                </IconButton>
              }
              addressId={address.id}
            />
          </HStack>
          <HStack align={"start"}>
            <Icon color={"primary"}>
              <FiMapPin />
            </Icon>
            <Box>
              <Text fontSize={"14px"} fontWeight={"medium"}>
                {address.governorate.name}
                {locale === "ar" ? address.city.name_ar : address.city.name_en}
              </Text>
              <Text fontSize={"14px"} color={"gray-2"}>
                {address.address}
              </Text>
              <Text mt="16px" fontSize={"14px"} color={"gray-2"}>
                {address.phone}
              </Text>
            </Box>
          </HStack>
          {/* set default button */}
          {!address.is_default && (
            <SetAsDefaultAddressDialog
              addressId={address.id}
              trigger={
                <Button variant={"surface"} h="48px" rounded={"14px"}>
                  {t("setAsDefaultAddress")}
                </Button>
              }
            />
          )}
          {/* default address badge */}
          {address.is_default && (
            <Badge
              position={"absolute"}
              top={"-15px"}
              right={"20px"}
              h="30px"
              rounded="14px"
              bg={"primary"}
              px="16px"
            >
              <Icon size={"sm"}>
                <FiCheckCircle />
              </Icon>
              <Text fontSize={"12px"} fontWeight={"bold"}>
                {t("defaultAddress")}
              </Text>
            </Badge>
          )}
        </VStack>
      ))}
    </HStack>
  );
}
