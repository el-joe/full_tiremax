// Shared by server and client components (so it cannot live in the "use client" ui.tsx).
const PIC = { thumb: [96, 256], card: [256, 384], wide: [384, 828], big: [640, 1200] } as const;
/** URL of an image resized by the Next optimizer (AVIF/WebP by browser). SVGs and data URLs pass through. */
export const sized = (url: string, w: number) =>
  !url || url.startsWith("data:") || /\.svg($|\?)/.test(url) ? url : `/_next/image?url=${encodeURIComponent(url)}&w=${w}&q=75`;
/** `<img {...pic(url, "card")} />`: 1x/2x variants sized for the slot instead of the full upload. `first` = above the fold. */
export const pic = (url: string, slot: keyof typeof PIC, first = false) => ({
  src: sized(url, PIC[slot][0]),
  srcSet: `${sized(url, PIC[slot][0])} 1x, ${sized(url, PIC[slot][1])} 2x`,
  decoding: "async" as const,
  ...(first ? { fetchPriority: "high" as const } : { loading: "lazy" as const }),
});
