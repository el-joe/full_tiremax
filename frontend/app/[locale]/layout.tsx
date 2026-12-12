import type { Metadata } from "next";
import { Geist, Geist_Mono, Almarai } from "next/font/google";
import "./globals.css";
import { getLocale, getTranslations } from "next-intl/server";
import { SITE_URL } from "@/helpers/seo";
import { NextIntlClientProvider } from "next-intl";
import ReactQueryProvider from "@/providers/ReactQueryProvider";
import { Toaster } from "react-hot-toast";
import { NuqsAdapter } from "nuqs/adapters/next/app";
import "swiper/css";
import "swiper/css/pagination";
import "swiper/css/navigation";
import "swiper/css/thumbs";
import "swiper/css/free-mode";
import Header from "@/components/layout/Header";
import { ChakraUiProvider } from "@/providers/ChakraUiProvider";
import Footer from "@/components/layout/Footer";
import { CartProvider } from "@/providers/CartProvider";
import { AuthProvider } from "@/providers/AuthProvider";
import { FavProvider } from "@/providers/FavProvider";
import { ProductFilterProvider } from "@/providers/ProductFilterProvider";
import AuthDialog from "@/components/dialogs/AuthDialog";
import getDir from "@/helpers/getDir";
import { getPublicSettings } from "@/helpers/getPublicSettings";
import { getBrands } from "@/helpers/getBrands";
import { SettingsProvider } from "@/providers/SettingsProvider";
import WhatsappFloatingButton from "@/components/shared/WhatsappFloatingButton";
import { BottomNav, MobileHeader } from "@/components/mobile/MobileShell";
import MobileFooter from "@/components/mobile/MobileFooter";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});
// arabic font
const almarai = Almarai({
  weight: ["300", "400", "700", "800"],
  variable: "--font-almarai",
  subsets: ["latin"],
});
import AnnouncementBar from "@/components/layout/AnnouncementBar";
import ExpertChatButton from "@/components/shared/ExpertChatButton";
import TrackingScripts from "@/components/shared/TrackingScripts";

export async function generateMetadata(): Promise<Metadata> {
  const locale = await getLocale();
  const t = await getTranslations("seo.home");
  return {
    metadataBase: new URL(SITE_URL),
    title: { default: t("title"), template: locale === "ar" ? "%s | تاير ماكس العراق" : "%s | TireMax Iraq" },
    description: t("description"),
    icons: { icon: "/images/logo.svg" },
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
  const settings = await getPublicSettings();
  const brands = await getBrands();
  return (
    <html
      lang={locale}
      dir={dir}
      suppressHydrationWarning
      className={`${geistSans.variable} ${geistMono.variable} ${almarai.variable} h-full antialiased`}
    >
      <body suppressHydrationWarning className="bg-black">
        <NuqsAdapter>
          <SettingsProvider value={settings}>
          <NextIntlClientProvider>
            <ReactQueryProvider>
              <ChakraUiProvider>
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
                        <AnnouncementBar settings={settings} />
                        <Header settings={settings} brands={brands} />
                        <MobileHeader settings={settings} />
                        <main className="lg:pt-26">{children}</main>
                        <Footer settings={settings} />
                        <MobileFooter settings={settings} />
                        <BottomNav />
                        <WhatsappFloatingButton settings={settings} />
                        <ExpertChatButton settings={settings} />
                        <TrackingScripts settings={settings} />
                        {/* dialogs */}
                        <AuthDialog />
                      </ProductFilterProvider>
                    </CartProvider>
                  </FavProvider>
                </AuthProvider>
              </ChakraUiProvider>
            </ReactQueryProvider>
          </NextIntlClientProvider>
          </SettingsProvider>
        </NuqsAdapter>
      </body>
    </html>
  );
}
