import { Box, Text } from "@chakra-ui/react";
import { Link } from "@/i18n/navigation";
import type { PublicSettings } from "@/helpers/getPublicSettings";

/** Top promo strip, fully controlled from admin → Settings → home. */
const AnnouncementBar = ({ settings }: { settings: PublicSettings | null }) => {
  if (!settings?.announcement_enabled || !settings.announcement_text) return null;
  const link = settings.announcement_link;
  const text = (
    <Text fontSize={{ base: "12px", md: "14px" }} fontWeight="bold" textAlign="center" color="black">
      {settings.announcement_text}
    </Text>
  );
  return (
    <Box bg="primary" py="8px" px="12px" data-testid="announcement-bar">
      {link ? (
        /^https?:\/\//.test(link) ? (
          <a href={link} target="_blank" rel="noopener noreferrer">{text}</a>
        ) : (
          <Link href={link}>{text}</Link>
        )
      ) : (
        text
      )}
    </Box>
  );
};

export default AnnouncementBar;
