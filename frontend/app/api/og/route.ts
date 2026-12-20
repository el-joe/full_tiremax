import sharp from "sharp";
import type { NextRequest } from "next/server";

// Uploaded images are stored as AVIF, which WhatsApp, Facebook and X cannot show in link previews:
// this serves a 1200x630 JPEG copy of one uploaded image for og:image.
const API_ORIGIN = new URL(process.env.NEXT_PUBLIC_BASE_API_URL || "https://api.tiremaxiq.com/api/v1").origin;

export async function GET(request: NextRequest) {
  const src = request.nextUrl.searchParams.get("src") || "";
  // only files of our own API storage, never an arbitrary URL
  if (!/^\/storage\/[\w\-./]+$/.test(src) || src.includes("..")) return new Response(null, { status: 400 });
  const upstream = await fetch(API_ORIGIN + src);
  if (!upstream.ok) return new Response(null, { status: 404 });
  const jpeg = await sharp(Buffer.from(await upstream.arrayBuffer()))
    .resize(1200, 630, { fit: "contain", background: "#ffffff" })
    .flatten({ background: "#ffffff" })
    .jpeg({ quality: 80, mozjpeg: true })
    .toBuffer();
  return new Response(new Uint8Array(jpeg), {
    headers: { "Content-Type": "image/jpeg", "Cache-Control": "public, max-age=86400, s-maxage=2592000" },
  });
}
