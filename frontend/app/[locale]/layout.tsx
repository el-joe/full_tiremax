import axiosInstance from "@/utils/axiosInstance";
import type { Metadata } from "next";
import { Readex_Pro } from "next/font/google";
import AuthDialog from "@/components/dialogs/AuthDialogLazy";
import "./globals.css";
import "@/styles/tm.css";
import "@/styles/tm-extra.css";
import { getLocale, getMessages, getTranslations } from "next-intl/server";
import { SITE_URL } from "@/helpers/seo";
import { NextIntlClientProvider } from "next-intl";
import ReactQueryProvider from "@/providers/ReactQueryProvider";
import { Toaster } from "react-hot-toast";
import { NuqsAdapter } from "nuqs/adapters/next/app";
import { CartProvider } from "@/providers/CartProvider";
import { AuthProvider } from "@/providers/AuthProvider";
import { FavProvider } from "@/providers/FavProvider";
import { ProductFilterProvider } from "@/providers/ProductFilterProvider";
import getDir from "@/helpers/getDir";
import { getPublicSettings } from "@/helpers/getPublicSettings";
import { SettingsProvider } from "@/providers/SettingsProvider";
import { TmProvider } from "@/components/tm/TmProvider";
import { TmFooter, TmHeader, WaFloat, WelcomeBar } from "@/components/tm/TmShell";

// redesign 2026-12: Readex Pro everywhere (client spec p.1)
const readex = Readex_Pro({
  weight: ["400", "500", "600", "700"],
  variable: "--font-readex",
  subsets: ["arabic", "latin"],
  display: "swap",
});

import TrackingScripts from "@/components/shared/TrackingScripts";

// Content first: when the web server marks the page scripts as type="tm/late" (nginx rule in IMAGES_PAGESPEED_PLAN.md §9),
// this starts them right after the first paint and the main image, or at once on a tap, a key press or a hidden tab.
// Without that rule there is nothing to start and the page loads the usual way.
const LATE_SCRIPTS = `(function(){var d=document,on=0;function go(){d.querySelectorAll('script[type="tm/late"]').forEach(function(o){var s=d.createElement("script"),a=o.attributes,i;for(i=0;i<a.length;i++)if(a[i].name!="type"&&a[i].name!="data-src")s.setAttribute(a[i].name,a[i].value);s.src=o.getAttribute("data-src");s.async=true;o.replaceWith(s)})}function run(){if(on)return;on=1;go();new MutationObserver(go).observe(d.documentElement,{childList:true,subtree:true})}function painted(){var w=[].filter.call(d.querySelectorAll('img[fetchpriority="high"]'),function(i){return !i.complete});d.querySelectorAll('link[rel="preload"][as="image"][fetchpriority="high"][href]').forEach(function(l){if(l.media&&!matchMedia(l.media).matches)return;var i=new Image();i.src=l.href;if(!i.complete)w.push(i)});var n=w.length;if(!n)return run();function one(){if(!--n)requestAnimationFrame(function(){setTimeout(run,0)})}w.forEach(function(i){i.addEventListener("load",one);i.addEventListener("error",one)});setTimeout(run,2500)}if(d.visibilityState=="hidden")return run();try{new PerformanceObserver(function(l){if(l.getEntriesByName("first-contentful-paint").length)painted()}).observe({type:"paint",buffered:true})}catch(e){run()}["pointerdown","keydown","touchstart"].forEach(function(e){addEventListener(e,run,{once:true,passive:true})});d.addEventListener("visibilitychange",run);setTimeout(run,4000)})()`;

const SERVER_ONLY_MESSAGES = new Set([
  "aboutPage", "privacyPolicy", "termsAndConditions", "seo", "newHome", "mobile", "mobileCheckout", "mobileHome", "mobileStore",
  "store", "services", "footer", "header", "filtersExtra", "notFoundPage", "productInsights", "trackOrder", "compare",
  "favorites", "notifications", "cart", "productCard", "common", "whatsapp",
]);

export async function generateMetadata(): Promise<Metadata> {
  const locale = await getLocale();
  const t = await getTranslations("seo.home");
  return {
    metadataBase: new URL(SITE_URL),
    title: { default: t("title"), template: locale === "ar" ? "%s | تاير ماكس العراق" : "%s | TireMax Iraq" },
    description: t("description"),
    icons: { icon: "/images/icon.png" },
    openGraph: {
      type: "website",
      siteName: locale === "ar" ? "تاير ماكس العراق" : "TireMax Iraq",
      locale: locale === "ar" ? "ar_IQ" : "en_US",
      images: [{ url: "/images/og-cover.jpg", width: 1200, height: 630 }],
    },
    twitter: { card: "summary_large_image" },
  };
}

export default async function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  const locale = await getLocale();
  const dir = await getDir();
  // fetched on the server so the first-order bar is in the first paint (no layout shift)
  const [settings, welcome] = await Promise.all([
    getPublicSettings(),
    axiosInstance.get("offers/welcome").then((r) => r.data.data ?? null, () => null),
  ]);
  // page-level texts that only server components read stay on the server (about 30 KB less HTML on every page)
  const clientMessages = Object.fromEntries(Object.entries(await getMessages()).filter(([k]) => !SERVER_ONLY_MESSAGES.has(k)));
  return (
    <html
      lang={locale}
      dir={dir}
      suppressHydrationWarning
      className={`${readex.variable} h-full antialiased`}
    >
      <body suppressHydrationWarning>
        <script dangerouslySetInnerHTML={{ __html: LATE_SCRIPTS }} />
        <NuqsAdapter>
          <SettingsProvider value={settings}>
          <NextIntlClientProvider messages={clientMessages}>
            <ReactQueryProvider>
                <AuthProvider>
                  <FavProvider>
                    <CartProvider>
                      <ProductFilterProvider>
                        {/* top-center: bottom corners hold the WhatsApp/expert buttons and the mobile tab bar (audit M-14) */}
                        <Toaster
                          position="top-center"
                          containerStyle={{ top: 80 }}
                          toastOptions={{ duration: 4000 }}
                        />
                        <TmProvider welcome={welcome}>
                          <TmHeader />
                          <WelcomeBar />
                          <main>{children}</main>
                          <TmFooter />
                          <WaFloat />
                        </TmProvider>
                        <TrackingScripts settings={settings} />
                        {/* dialogs */}
                        <AuthDialog />
                      </ProductFilterProvider>
                    </CartProvider>
                  </FavProvider>
                </AuthProvider>
            </ReactQueryProvider>
          </NextIntlClientProvider>
          </SettingsProvider>
        </NuqsAdapter>
      </body>
    </html>
  );
}
