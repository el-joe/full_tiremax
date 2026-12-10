import { Link } from "@/i18n/navigation";
import { Box, HStack, Heading } from "@chakra-ui/react";
import React from "react";
import { LuChevronLeft, LuChevronRight } from "react-icons/lu";

/** Shared bits of the mobile/tablet home (design board M01). Server-safe: no hooks. */

export const hideScrollbar = { scrollbarWidth: "none", "&::-webkit-scrollbar": { display: "none" } } as const;

// tablet (design T01): 24px gutter, 720px content column
export const Inner = (props: React.ComponentProps<typeof Box>) => <Box maxW={{ md: "768px" }} mx="auto" px={{ base: "16px", md: "24px" }} {...props} />;

export const SectionHead = ({
  title,
  href,
  more,
  rtl,
  dark,
}: {
  title: React.ReactNode;
  href?: string;
  more?: string;
  rtl: boolean;
  dark?: boolean;
}) => (
  <HStack justify="space-between" mb="14px" gap="12px">
    <HStack gap="8px" minW="0">
      <Box w="4px" h="20px" rounded="full" bg="primary" flexShrink={0} />
      <Heading as="h2" fontSize="18px" fontWeight="800" color={dark ? "white" : "#18181B"} lineHeight="1.3">
        {title}
      </Heading>
    </HStack>
    {href && more && (
      <Link href={href} className="shrink-0">
        <HStack gap="2px" color={dark ? "#A1A1AA" : "#71717A"} fontSize="13px" fontWeight="700" minH="44px">
          {more}
          {rtl ? <LuChevronLeft size={16} /> : <LuChevronRight size={16} />}
        </HStack>
      </Link>
    )}
  </HStack>
);

const RAIL_PAD = { base: "16px", md: "max(24px, calc((100% - 720px) / 2))" };

/** Horizontal scroll-snap row; children keep their own width. */
export const Rail = ({ children, ...rest }: React.ComponentProps<typeof HStack>) => (
  <HStack
    gap="12px"
    align="stretch"
    overflowX="auto"
    scrollSnapType="x mandatory"
    // on tablet the first card lines up with the centred 720px column but the row runs edge to edge
    px={RAIL_PAD}
    scrollPaddingInline={RAIL_PAD}
    css={{ ...hideScrollbar, "& > *": { scrollSnapAlign: "start", flexShrink: 0 } }}
    {...rest}
  >
    {children}
  </HStack>
);
