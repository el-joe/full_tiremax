import type { NextConfig } from "next";
import createNextIntlPlugin from "next-intl/plugin";

const nextConfig: NextConfig = {
  allowedDevOrigins: ["127.0.0.1",'tiremaxiq.com','api.tiremaxiq.com'],
  poweredByHeader: false, // audit H-05: don't advertise the stack
  // audit H-03: product photos are uploaded at 2000px+; serve resized WebP/AVIF through next/image
  images: {
    formats: ["image/avif", "image/webp"],
    qualities: [75],
    remotePatterns: [
      { protocol: "https", hostname: "api.tiremaxiq.com", pathname: "/storage/**" },
      { protocol: "http", hostname: "localhost", port: "8000", pathname: "/storage/**" },
      { protocol: "http", hostname: "localhost", port: "8001", pathname: "/storage/**" },
    ],
    // local API only in dev (ALLOW_LOCAL_IMAGES=1 lets tools/lighthouse.sh measure a local production build)
    dangerouslyAllowLocalIP: process.env.NODE_ENV === "development" || process.env.ALLOW_LOCAL_IMAGES === "1",
  },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          { key: "Strict-Transport-Security", value: "max-age=31536000; includeSubDomains" },
          { key: "X-Frame-Options", value: "SAMEORIGIN" },
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
          { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=(self)" },
          // shortcut: no script-src allowlist yet (marketing pixels are admin-configurable); tighten once they are fixed
          { key: "Content-Security-Policy", value: "frame-ancestors 'self'; base-uri 'self'; object-src 'none'; form-action 'self'" },
        ],
      },
    ];
  },
};

const withNextIntl = createNextIntlPlugin();
export default withNextIntl(nextConfig);
