import { Link } from "@/i18n/navigation";
import { Box, Heading, HStack, Text, VStack } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import {
  LuArrowLeft,
  LuArrowRight,
  LuCalendarCheck,
  LuCircleCheck,
  LuMapPin,
  LuWrench,
  LuZap,
} from "react-icons/lu";
import { Inner } from "./ui";

/** Yellow "book a service" section, design board M01b. */
const MobileBooking = async () => {
  const t = await getTranslations("mobile");
  const rtl = (await getLocale()) === "ar";
  const Arrow = rtl ? LuArrowLeft : LuArrowRight;
  const benefits = [
    [LuCalendarCheck, t("bookB1")],
    [LuWrench, t("bookB2")],
    [LuMapPin, t("bookB3")],
  ] as const;
  const steps = [
    [t("bookS1"), t("bookS1d")],
    [t("bookS2"), t("bookS2d")],
    [t("bookS3"), t("bookS3d")],
  ];
  return (
    <Box bg="primary" color="#0E0E0E" py="32px" data-testid="m-booking">
      {/* phones stack copy / steps / CTA; tablets (T01) put copy + CTA beside the steps card */}
      <Inner
        display="grid"
        gridTemplateColumns={{
          base: "minmax(0,1fr)",
          md: "minmax(0,1fr) minmax(0,1fr)",
        }}
        gridTemplateAreas={{
          base: '"copy" "card" "cta"',
          md: '"copy card" "cta card"',
        }}
        columnGap="24px"
        alignItems="start"
      >
        <Box gridArea="copy">
          <HStack
            display="inline-flex"
            gap="6px"
            bg="#0E0E0E"
            color="primary"
            rounded="full"
            h="32px"
            px="12px"
            fontSize="12px"
            fontWeight="700"
            mb="14px"
          >
            <LuZap size={16} />
            {t("quickBook")}
          </HStack>
          <Heading
            as="h2"
            fontSize="26px"
            fontWeight="800"
            lineHeight="1.3"
            mb="8px"
          >
            {t("bookTitle")}
          </Heading>
          <Text fontSize="14px" color="#1C1C1E" mb="18px">
            {t("bookDesc")}
          </Text>
          <VStack align="stretch" gap="12px" mb={{ base: "44px", md: "0" }}>
            {benefits.map(([Icon, label]) => (
              <HStack key={label} gap="10px">
                <Box
                  w="32px"
                  h="32px"
                  rounded="full"
                  bg="rgba(255,255,255,.55)"
                  display="flex"
                  alignItems="center"
                  justifyContent="center"
                  flexShrink={0}
                >
                  <Icon size={18} />
                </Box>
                <Text fontSize="14px" fontWeight="700">
                  {label}
                </Text>
              </HStack>
            ))}
          </VStack>
        </Box>

        <Box
          gridArea="card"
          mt={{ md: "40px" }}
          position="relative"
          bg="white"
          rounded="16px"
          p="16px"
          pt="20px"
          boxShadow="0 8px 24px rgba(0,0,0,.08)"
        >
          <Box
            position="absolute"
            top="-24px"
            insetInlineEnd="16px"
            bg="#0E0E0E"
            color="white"
            rounded="14px"
            px="16px"
            py="8px"
            textAlign="center"
          >
            <Text
              fontSize="20px"
              fontWeight="800"
              color="primary"
              lineHeight="1.2"
              dir="ltr"
            >
              +500
            </Text>
            <Text fontSize="11px" color="#D4D4D8">
              {t("bookStat")}
            </Text>
          </Box>
          <Heading as="h3" fontSize="17px" fontWeight="800" mb="16px">
            {t("bookStepsTitle")}
          </Heading>
          <VStack align="stretch" gap="0">
            {steps.map(([title, desc], i) => (
              <HStack key={title} align="stretch" gap="12px">
                <VStack gap="0" align="center" flexShrink={0}>
                  <Box
                    w="36px"
                    h="36px"
                    rounded="full"
                    bg={i === 0 ? "primary" : "#FFF6DB"}
                    border="1px solid #FDB604"
                    display="flex"
                    alignItems="center"
                    justifyContent="center"
                    fontSize="13px"
                    fontWeight="800"
                    dir="ltr"
                  >
                    0{i + 1}
                  </Box>
                  {i < steps.length - 1 && (
                    <Box
                      w="2px"
                      flex="1"
                      minH="20px"
                      bg="#FDB604"
                      opacity={0.6}
                    />
                  )}
                </VStack>
                <Box pb={i < steps.length - 1 ? "16px" : "0"} pt="2px">
                  <Text fontSize="15px" fontWeight="800">
                    {title}
                  </Text>
                  <Text fontSize="12px" color="#71717A">
                    {desc}
                  </Text>
                </Box>
              </HStack>
            ))}
          </VStack>
          <HStack
            mt="16px"
            bg="#E8F6EE"
            color="#16A34A"
            rounded="12px"
            px="12px"
            py="10px"
            gap="8px"
          >
            <LuCircleCheck size={20} />
            <Text fontSize="13px" fontWeight="700">
              {t("bookAvg")}
            </Text>
          </HStack>
        </Box>

        <Box gridArea="cta">
          <Link href="/services/reservation">
            <HStack
              justify="center"
              gap="10px"
              mt="20px"
              h="56px"
              rounded="14px"
              bg="#0E0E0E"
              color="white"
              fontSize="16px"
              fontWeight="800"
            >
              <LuCalendarCheck size={20} />
              {t("bookCta")}
              <Arrow size={20} />
            </HStack>
          </Link>
        </Box>
      </Inner>
    </Box>
  );
};

export default MobileBooking;
