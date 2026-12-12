import { Box, HStack, Text } from "@chakra-ui/react";
import { Link } from "@/i18n/navigation";
import { getLocale } from "next-intl/server";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { HiSparkles } from "react-icons/hi2";
import MarqueePause from "./MarqueePause";

/**
 * Top promo strip (admin → Settings → home). Several messages can be separated by "|" or new lines.
 * Scrolls forever in the reading direction of the current language; pauses on hover.
 */
const AnnouncementBar = async ({ settings }: { settings: PublicSettings | null }) => {
  if (!settings?.announcement_enabled || !settings.announcement_text) return null;
  const locale = await getLocale();
  const rtl = locale === "ar";
  const items = settings.announcement_text.split(/\||\n/).map((s) => s.trim()).filter(Boolean);
  const link = settings.announcement_link;
  // repeat so one half always fills wide screens; the track is two identical halves for a seamless loop
  const half = Array.from({ length: Math.max(2, Math.ceil(8 / items.length)) }, () => items).flat();

  const track = () => (
    <HStack as="ul" gap="0" flexShrink={0} aria-hidden>
      {half.map((s, i) => (
        <HStack as="li" key={i} gap="12px" px="20px" whiteSpace="nowrap">
          <HiSparkles aria-hidden />
          <Text as="span" fontSize={{ base: "12px", md: "14px" }} fontWeight="bold">{s}</Text>
        </HStack>
      ))}
    </HStack>
  );

  const content = (
    <Box className={`marquee ${rtl ? "marquee-rtl" : "marquee-ltr"}`} style={{ ["--marquee-duration" as string]: `${half.length * 5}s` }}>
      {track()}
      {track()}
    </Box>
  );

  return (
    <Box hideBelow="lg" bg="primary" color="black" py="8px" overflow="hidden" data-testid="announcement-bar" dir={rtl ? "rtl" : "ltr"} position="relative" pe="44px">
      <Box srOnly>{items.join(" — ")}</Box>
      <MarqueePause label={rtl ? "إيقاف/تشغيل الشريط المتحرك" : "Pause/play the moving banner"} />
      {link ? (
        /^https?:\/\//.test(link) ? (
          <a href={link} target="_blank" rel="noopener noreferrer">{content}</a>
        ) : (
          <Link href={link}>{content}</Link>
        )
      ) : (
        content
      )}
    </Box>
  );
};

export default AnnouncementBar;
