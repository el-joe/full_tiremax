import { Box } from "@chakra-ui/react";
import type { IProduct } from "@/types";

/** Per-product promo strips (admin → Products): red e.g. "نصف السعر", yellow e.g. "تركيب مجاني". Empty = hidden. */
export default function CardStrips({ product, size = "md" }: { product: IProduct; size?: "sm" | "md" }) {
  const strips = [
    { text: product?.promo_red, bg: "#D32F2F", color: "white" },
    { text: product?.promo_yellow, bg: "#FFB300", color: "#0E0E0E" },
  ].filter((s) => s.text?.trim());
  if (!strips.length) return null;
  return (
    <Box display="flex" flexDirection="column" gap="4px" mt="6px" data-testid="card-strips">
      {strips.map((s) => (
        <Box
          key={s.bg}
          bg={s.bg}
          color={s.color}
          fontWeight="800"
          fontSize={size === "sm" ? "11px" : { base: "12px", md: "14px" }}
          lineHeight="1.3"
          px="10px"
          py={size === "sm" ? "3px" : "6px"}
          rounded="6px"
          textAlign="center"
          lineClamp={1}
        >
          {s.text}
        </Box>
      ))}
    </Box>
  );
}
