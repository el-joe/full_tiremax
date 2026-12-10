import { Link } from "@/i18n/navigation";
import { Box, Center, Heading, HStack, Text, VStack } from "@chakra-ui/react";
import React from "react";
import { LuArrowLeft, LuArrowRight, LuChevronLeft, LuChevronRight } from "react-icons/lu";

/**
 * Shared bits for the mobile/tablet (< lg) versions of the secondary pages
 * (services, booking, profile, legal...). Server-safe: no hooks.
 */

// sticky action bars sit above the fixed bottom tab bar (MobileShell MOBILE_NAV_H)
export const MOBILE_BAR_BOTTOM = "calc(76px + env(safe-area-inset-bottom))";

/**
 * Props for the shared <Container>: below lg the page body becomes the light #F5F5F6 sheet;
 * every lg+ value equals what Container + its recipe resolved to before, so desktop is unchanged.
 */
export const sheet = {
  bg: { base: "#F5F5F6", lg: "white" },
  roundedTop: { base: "28px", lg: "50px" },
  py: { base: "16px", md: "24px", lg: "42px", xl: "80px" },
  px: { base: "16px", md: "24px", lg: "30px", xl: "40px", "2xl": "60px" },
} as const;

// tablet keeps the phone layout, centred
export const Inner = (props: React.ComponentProps<typeof Box>) => <Box maxW="720px" mx="auto" w="full" {...props} />;

export const card = { bg: "white", border: "1px solid #E7E7EA", rounded: "16px" } as const;

/** Dark title area shown above the sheet (mobile/tablet only). */
export const MTitle = ({
  title,
  sub,
  back,
  backLabel,
  rtl,
  children,
}: {
  title: React.ReactNode;
  sub?: React.ReactNode;
  back?: string;
  backLabel?: string;
  rtl: boolean;
  children?: React.ReactNode;
}) => (
  <Box hideFrom="lg" bg="#0E0E0E" color="white" px="16px" pt="4px" pb="22px" data-testid="m-page-title">
    <Inner>
      <HStack gap="12px" align="center">
        {back && (
          <Link href={back} aria-label={backLabel}>
            <Center w="44px" h="44px" rounded="full" bg="#1C1C1E" fontSize="20px" flexShrink={0}>
              {rtl ? <LuArrowRight /> : <LuArrowLeft />}
            </Center>
          </Link>
        )}
        <Box minW="0" flex="1">
          <Heading as="h1" fontSize="24px" fontWeight="800" lineHeight="1.3">
            {title}
          </Heading>
          {sub && (
            <Text fontSize="13px" color="#A1A1AA" mt="4px" lineHeight="1.6">
              {sub}
            </Text>
          )}
        </Box>
      </HStack>
      {children}
    </Inner>
  </Box>
);

export const SectionTitle = ({ children, end }: { children: React.ReactNode; end?: React.ReactNode }) => (
  <HStack justify="space-between" gap="12px" mb="12px">
    <HStack gap="8px" minW="0">
      <Box w="4px" h="20px" rounded="full" bg="primary" flexShrink={0} />
      <Heading as="h2" fontSize="18px" fontWeight="800" color="#18181B" lineHeight="1.3">
        {children}
      </Heading>
    </HStack>
    {end}
  </HStack>
);

const TONES = {
  success: { bg: "#E8F7EE", color: "#16A34A" },
  danger: { bg: "#FDECEC", color: "#DC2626" },
  warn: { bg: "#FFF6DB", color: "#A16207" },
  muted: { bg: "#F5F5F6", color: "#71717A" },
} as const;

export const statusTone = (s: string): keyof typeof TONES =>
  /deliver|complet|confirm|paid|success/.test(s) ? "success" : /cancel|fail|reject|refund/.test(s) ? "danger" : /pend|process|way|ship|progress/.test(s) ? "warn" : "muted";

export const Pill = ({ tone = "muted", children }: { tone?: keyof typeof TONES; children: React.ReactNode }) => (
  <Box as="span" display="inline-flex" alignItems="center" h="26px" px="10px" rounded="full" fontSize="12px" fontWeight="700" whiteSpace="nowrap" flexShrink={0} {...TONES[tone]}>
    {children}
  </Box>
);

export const EmptyState = ({
  icon,
  title,
  text,
  cta,
}: {
  icon: React.ReactNode;
  title: React.ReactNode;
  text?: React.ReactNode;
  cta?: React.ReactNode;
}) => (
  <VStack {...card} gap="10px" p="32px 20px" textAlign="center" data-testid="m-empty">
    <Center w="80px" h="80px" rounded="full" bg="#FFF6DB" color="#0E0E0E" fontSize="34px">
      {icon}
    </Center>
    <Text fontSize="17px" fontWeight="800" color="#18181B">
      {title}
    </Text>
    {text && (
      <Text fontSize="14px" color="#71717A">
        {text}
      </Text>
    )}
    {cta}
  </VStack>
);

/** One row of a grouped list (profile menu, settings). */
export const Tile = ({
  icon,
  label,
  value,
  href,
  danger,
  rtl,
  ...rest
}: {
  icon: React.ReactNode;
  label: React.ReactNode;
  value?: React.ReactNode;
  href?: string;
  danger?: boolean;
  rtl: boolean;
} & React.ComponentProps<typeof HStack>) => {
  const row = (
    <HStack minH="56px" px="14px" gap="12px" color={danger ? "#DC2626" : "#18181B"} w="full" textAlign="start" {...rest}>
      <Center w="36px" h="36px" rounded="10px" bg={danger ? "#FDECEC" : "#F5F5F6"} fontSize="18px" flexShrink={0}>
        {icon}
      </Center>
      <Text flex="1" fontSize="14px" fontWeight="700" minW="0">
        {label}
      </Text>
      {value}
      {!danger && <Box color="#A1A1AA">{rtl ? <LuChevronLeft size={18} /> : <LuChevronRight size={18} />}</Box>}
    </HStack>
  );
  return href ? <Link href={href}>{row}</Link> : row;
};

/** White card holding tiles separated by hairlines. */
export const TileGroup = ({ children }: { children: React.ReactNode }) => (
  <VStack {...card} gap="0" align="stretch" overflow="hidden" css={{ "& > * + *": { borderTop: "1px solid #F0F0F2" } }}>
    {children}
  </VStack>
);

/** Fixed action bar above the tab bar; renders a spacer so content is never covered. */
export const ActionBar = ({ children, ...rest }: React.ComponentProps<typeof Box>) => (
  <>
    <Box hideFrom="lg" h="84px" />
    <Box hideFrom="lg" position="fixed" insetX="0" bottom={MOBILE_BAR_BOTTOM} zIndex={20} bg="white" borderTop="1px solid #E7E7EA" boxShadow="0 -4px 16px rgba(14,14,14,.06)" px="16px" py="12px" data-testid="m-action-bar" {...rest}>
      <Inner>{children}</Inner>
    </Box>
  </>
);
