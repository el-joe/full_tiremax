import { LeftArrowIcon, PlayCircleIcon } from "@/components/Icons";
import {
  Box,
  Button,
  Container,
  HStack,
  Span,
  Text,
  VStack,
} from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import React from "react";
import TabsFilterBy from "../../shared/TabsFilterBy";
import { Link } from "@/i18n/navigation";
import type { PublicSettings } from "@/helpers/getPublicSettings";

const HeroSection = async ({ settings }: { settings?: PublicSettings | null }) => {
  const t = await getTranslations("home");
  const local = await getLocale();
  return (
    <Container
      rounded={"50px"}
      overflow={"hidden"}
      pt={{ base: "22px", md: "43px", xl: "83px" }}
      pb={"22px"}
      zIndex={1}
    >
      <Box
        bgSize={"cover"}
        bgImage={"url(/images/hero-clean.jpg)"}
        position={"absolute"}
        inset={0}
        zIndex={-1}
      >
        {/* optional admin-controlled media (Settings → home); falls back to the default background */}
        {settings?.hero_media_type === "video" && (settings.hero_video || (settings.hero_video_url && /\.(mp4|webm)(\?|$)/i.test(settings.hero_video_url))) ? (
          <video src={settings.hero_video || settings.hero_video_url || undefined} poster={settings.hero_poster ?? undefined} autoPlay muted loop playsInline style={{ position: "absolute", inset: 0, width: "100%", height: "100%", objectFit: "cover" }} />
        ) : settings?.hero_image ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={settings.hero_image} alt={settings.site_name ?? "TireMax"} style={{ position: "absolute", inset: 0, width: "100%", height: "100%", objectFit: "cover" }} />
        ) : null}
        <Box
          className={`inset-0 absolute ${local === "en" ? "bg-linear-to-r" : "bg-linear-to-l"} from-black via-black/40 to-black/0`}
        />
      </Box>
      <VStack
        gap={{ base: "18px", md: "28px", xl: "39px" }}
        alignItems={"start"}
        maxW={"575px"}
        mb={{ base: "44px", md: "70px", xl: "120px", "2xl": "156px" }}
      >
        <Text
          fontSize={
            local === "en"
              ? { base: "48px", md: "65px", xl: "75px" }
              : { base: "52px", sm: "72px", md: "90px", "2xl": "123px" }
          }
          fontWeight={"800"}
          color={"white"}
          lineHeight={
            local === "en"
              ? { base: "48px", md: "75px", xl: "85px" }
              : { base: "84px", md: "104px", "2xl": "144px" }
          }
        >
          {t("controlStartsWith")}{" "}
          <Span color={"primary"}>{t("theRightTire")}</Span>
        </Text>
        <Text
          fontSize={{ base: "14px", md: "16px", xl: "20px" }}
          color={"white"}
          maxW={"530px"}
        >
          {t(
            "shop,book,andInstall—allInOnePlace,PoweredByTheLatestGlobalTireServiceTechnologies",
          )}
        </Text>
        <HStack gap={{ base: "8px", md: "12px", xl: "16px" }}>
          <Link
            href={"https://www.facebook.com/share/r/1JqGzYrFZD/"}
            target={"_blank"}
          >
            <Button
              variant={"outline"}
              fontSize={{ base: "14px", xl: "18px" }}
              py={{ base: "15px", xl: "20pxx" }}
              px={{ base: "6px", md: "15px", xl: "" }}
              h={"auto"}
            >
              {t("watchVideo")}
              <PlayCircleIcon />
            </Button>
          </Link>
          <Link href={"/store"}>
            <Button
              fontSize={{ base: "14px", xl: "18px" }}
              py={{ base: "15px", xl: "20pxx" }}
              px={{ base: "6px", md: "15px", xl: "" }}
              h={"auto"}
            >
              {t("chooseYourTireNow")}
              <LeftArrowIcon rotate={local === "en" ? "180deg" : ""} />
            </Button>
          </Link>
        </HStack>
      </VStack>
      <TabsFilterBy showButton />
    </Container>
  );
};

export default HeroSection;
