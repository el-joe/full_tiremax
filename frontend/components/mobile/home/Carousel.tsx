"use client";
import { Box, HStack } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import React, { useRef, useState } from "react";
import { hideScrollbar } from "./ui";

/** Full-width swipe carousel with dots (promo banners, reviews). */
const Carousel = ({ slides, dark }: { slides: React.ReactNode[]; dark?: boolean }) => {
  const t = useTranslations("mobileHome");
  const ref = useRef<HTMLDivElement>(null);
  const [active, setActive] = useState(0);
  // one slide per view on phones, two on tablets
  const slideW = (el: HTMLElement) => (el.firstElementChild as HTMLElement | null)?.offsetWidth || el.clientWidth;
  // scrollLeft is negative in RTL, so work with its magnitude
  const go = (k: number) => {
    const el = ref.current;
    if (!el) return;
    const sign = getComputedStyle(el).direction === "rtl" ? -1 : 1;
    el.scrollTo({ left: sign * k * slideW(el), behavior: "smooth" });
  };
  return (
    <Box maxW={{ md: "768px" }} mx="auto">
      <HStack
        ref={ref}
        gap="0"
        align="stretch"
        overflowX="auto"
        scrollSnapType="x mandatory"
        px={{ md: "18px" }}
        scrollPaddingInline={{ md: "18px" }}
        css={hideScrollbar}
        onScroll={(e) => {
          const el = e.currentTarget;
          setActive(Math.round(Math.abs(el.scrollLeft) / slideW(el)));
        }}
      >
        {slides.map((s, k) => (
          <Box key={k} flex={{ base: "0 0 100%", md: "0 0 50%" }} px={{ base: "16px", md: "6px" }} scrollSnapAlign="start" display="flex">
            {s}
          </Box>
        ))}
      </HStack>
      {slides.length > 1 && (
        <HStack justify="center" gap="0" mt="4px" hideFrom={slides.length > 2 ? undefined : "md"}>
          {slides.map((_, k) => (
            <Box
              key={k}
              as="button"
              {...{ type: "button" }}
              aria-label={t("slide", { n: k + 1 })}
              aria-current={k === active}
              onClick={() => go(k)}
              h="24px"
              px="3px"
              display="flex"
              alignItems="center"
            >
              <Box
                h="6px"
                w={k === active ? "20px" : "6px"}
                rounded="full"
                bg={k === active ? "primary" : dark ? "#3F3F46" : "#D4D4D8"}
                transition="width .2s"
              />
            </Box>
          ))}
        </HStack>
      )}
    </Box>
  );
};

export default Carousel;
