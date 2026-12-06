import Script from "next/script";
import type { PublicSettings } from "@/helpers/getPublicSettings";

/** Meta Pixel, Google Analytics 4 and Search Console verification — IDs are set in admin → Settings → tracking. */
const TrackingScripts = ({ settings }: { settings: PublicSettings | null }) => {
  const pixel = /^\d{5,20}$/.test(settings?.meta_pixel_id ?? "") ? settings!.meta_pixel_id : null;
  const ga = /^G-[A-Z0-9]{4,15}$/.test(settings?.ga4_measurement_id ?? "") ? settings!.ga4_measurement_id : null;
  const gsc = /^[\w-]{10,100}$/.test(settings?.gsc_verification ?? "") ? settings!.gsc_verification : null;
  return (
    <>
      {gsc && <meta name="google-site-verification" content={gsc} />}
      {pixel && (
        <Script id="meta-pixel" strategy="afterInteractive">{`!function(f,b,e,v,n,t,s){if(f.fbq)return;n=f.fbq=function(){n.callMethod?n.callMethod.apply(n,arguments):n.queue.push(arguments)};if(!f._fbq)f._fbq=n;n.push=n;n.loaded=!0;n.version='2.0';n.queue=[];t=b.createElement(e);t.async=!0;t.src=v;s=b.getElementsByTagName(e)[0];s.parentNode.insertBefore(t,s)}(window,document,'script','https://connect.facebook.net/en_US/fbevents.js');fbq('init','${pixel}');fbq('track','PageView');`}</Script>
      )}
      {ga && (
        <>
          <Script src={`https://www.googletagmanager.com/gtag/js?id=${ga}`} strategy="afterInteractive" />
          <Script id="ga4" strategy="afterInteractive">{`window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments)}gtag('js',new Date());gtag('config','${ga}');`}</Script>
        </>
      )}
    </>
  );
};

export default TrackingScripts;
