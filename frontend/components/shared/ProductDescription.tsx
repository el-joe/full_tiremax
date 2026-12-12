"use client";
import { Box, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useState } from "react";

/** Audit M-04: descriptions arrive as one block with inline "▪/•" bullets; show paragraphs + bullets, clamped with "read more". */
export function splitDescription(raw: string) {
  const text = raw.replace(/<[^>]+>/g, " ").replace(/\r/g, "");
  const parts = text.split(/\n+|\s*[▪•●■◾]\s*/).map((s) => s.trim()).filter(Boolean);
  // first chunk is the intro paragraph; following chunks were bullets in the source
  return { intro: parts[0] ?? "", bullets: parts.slice(1) };
}

export default function ProductDescription({ text, fontSize = "15px" }: { text?: string | null; fontSize?: string | object }) {
  const t = useTranslations("productView");
  const [open, setOpen] = useState(false);
  if (!text?.trim()) return null;
  const { intro, bullets } = splitDescription(text);
  const long = intro.length > 280 || bullets.length > 4;
  return (
    <Box fontSize={fontSize as string} lineHeight="1.8" color="#3F3F46" data-testid="product-description">
      <Text lineClamp={!open && long ? 4 : undefined}>{intro}</Text>
      {bullets.length > 0 && (
        <Box as="ul" ps="1.2em" mt="6px" css={{ listStyle: "disc" }}>
          {(open ? bullets : bullets.slice(0, 4)).map((b, i) => (
            <li key={i}>{b}</li>
          ))}
        </Box>
      )}
      {long && (
        <Box as="button" {...{ type: "button" }} aria-expanded={open} onClick={() => setOpen(!open)} mt="6px" color="#B7791F" fontWeight="bold" minH="32px">
          {open ? t("readLess") : t("readMore")}
        </Box>
      )}
    </Box>
  );
}
