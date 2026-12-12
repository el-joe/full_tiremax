import { getHomeArticles } from "@/components/pages/home/ArticlesSection";
import { getBranches, hhmm } from "@/components/pages/home/BranchesSection";
import { getServices } from "@/components/pages/home/ServicesShowcase";
import type { PublicSettings } from "@/helpers/getPublicSettings";
import { Link } from "@/i18n/navigation";
import { Box, Grid, HStack, Image, Link as CLink, Text, VStack } from "@chakra-ui/react";
import { getLocale, getTranslations } from "next-intl/server";
import { LuArrowLeft, LuArrowRight, LuClock, LuMapPin, LuPhone, LuPlay } from "react-icons/lu";
import { Inner, Rail, SectionHead } from "./ui";

/** White block after the booking section: service tiles, services, branches and articles rails. */
const MobileServices = async ({ settings }: { settings: PublicSettings | null }) => {
  const rtl = (await getLocale()) === "ar";
  const th = await getTranslations("home");
  const tn = await getTranslations("newHome");
  const tmh = await getTranslations("mobileHome");
  const tm = await getTranslations("mobile");
  const [services, branches, articles] = await Promise.all([getServices(), getBranches(), getHomeArticles()]);
  const Arrow = rtl ? LuArrowLeft : LuArrowRight;
  const tiles = [
    { label: th("tireInstallation"), img: settings?.service_image_tire || "/images/tireInstallationBg.jpg", href: "/services" },
    { label: th("batteryInstallation"), img: settings?.service_image_battery || "/images/battaryInstallationBg.jpg", href: "/services" },
    { label: th("maintenanceServices"), img: settings?.service_image_maintenance || "/images/maintenanceServicesBg.jpg", href: "/services" },
    { label: th("bookAtServiceCenter"), img: settings?.service_image_booking || "/images/bookAtTheCenterBg.jpg", href: "/services/reservation" },
  ];
  const card = { bg: "white", border: "1px solid #E7E7EA", rounded: "16px", overflow: "hidden" } as const;

  return (
    <Box bg="white" py="28px">
      <Inner mb="28px">
        <SectionHead title={th("allInOneSolutionsForYourVehicle")} href="/services" more={tmh("allServices")} rtl={rtl} />
        <Grid templateColumns={{ base: "repeat(2, minmax(0,1fr))", md: "repeat(4, minmax(0,1fr))" }} gap="12px">
          {tiles.map((s) => (
            <Link key={s.label} href={s.href}>
              <Box position="relative" h={{ base: "150px", md: "170px" }} rounded="16px" overflow="hidden" bg="#1C1C1E">
                <Image src={s.img} alt="" position="absolute" inset="0" w="full" h="full" objectFit="cover" loading="lazy" />
                <Box position="absolute" inset="0" bgGradient="to-b" gradientFrom="transparent" gradientVia="transparent" gradientTo="rgba(0,0,0,.85)" />
                <HStack position="absolute" bottom="12px" insetInline="12px" justify="space-between" color="white" gap="6px">
                  <Text fontWeight="800" fontSize="14px" lineClamp={1}>{s.label}</Text>
                  <Box color="primary" flexShrink={0}><Arrow size={18} /></Box>
                </HStack>
              </Box>
            </Link>
          ))}
        </Grid>
      </Inner>

      {!!services.length && (
        <Box mb="28px" data-testid="m-services">
          <Inner><SectionHead title={tn("ourServices")} href="/services" more={tm("seeAll")} rtl={rtl} /></Inner>
          <Rail>
            {services.slice(0, 6).map((s) => (
              <VStack key={s.id} {...card} w={{ base: "240px", md: "260px" }} align="stretch" gap="0">
                <Image src={s.image_url || "/images/maintenanceServicesBg.jpg"} alt={s.name} h="120px" w="full" objectFit="cover" loading="lazy" />
                <VStack align="stretch" p="12px" gap="6px" flex="1">
                  <Text fontWeight="800" fontSize="15px" lineClamp={1}>{s.name}</Text>
                  <Text fontSize="12px" color="#71717A" lineClamp={2} flex="1">{s.description}</Text>
                  <Link href="/services/reservation">
                    <Box h="44px" rounded="14px" bg="primary" color="black" fontWeight="800" fontSize="14px" display="flex" alignItems="center" justifyContent="center">
                      {tn("bookNow")}
                    </Box>
                  </Link>
                </VStack>
              </VStack>
            ))}
          </Rail>
        </Box>
      )}

      {!!branches.length && (
        <Box mb="28px" data-testid="m-branches">
          <Inner><SectionHead title={tn("ourBranches")} rtl={rtl} /></Inner>
          <Rail>
            {branches.map((b) => {
              const open = b.schedules?.find((s) => !s.is_closed && s.opens_at);
              // no coordinates yet -> locate by address so the card still has a map (audit M-03)
              const map = b.latitude && b.longitude ? `${b.latitude},${b.longitude}` : b.address ? encodeURIComponent(`${b.name} ${b.address}`) : null;
              return (
                <VStack key={b.id} {...card} w={branches.length === 1 ? "full" : { base: "280px", md: "300px" }} align="stretch" gap="0">
                  {map && (
                    <iframe
                      title={b.name} loading="lazy" width="100%" height="130" style={{ border: 0, display: "block" }}
                      src={`https://www.google.com/maps?q=${map}&z=15&output=embed`}
                    />
                  )}
                  <VStack align="stretch" p="12px" gap="6px" flex="1" fontSize="13px">
                    <Text fontWeight="800" fontSize="15px">{b.name}</Text>
                    <HStack align="start" gap="6px" color="#71717A"><Box mt="2px"><LuMapPin size={14} /></Box><Text lineClamp={2}>{b.address}</Text></HStack>
                    {open && <HStack gap="6px" color="#71717A"><LuClock size={14} /><Text>{tn("openNow")}: {hhmm(open.opens_at)} - {hhmm(open.closes_at)}</Text></HStack>}
                    {b.description && <Text fontSize="12px" color="#71717A" lineClamp={2}>{b.description}</Text>}
                    <HStack gap="8px" mt="auto" pt="4px">
                      {b.phone && (
                        <CLink href={`tel:${b.phone}`} flex="1" h="44px" rounded="14px" border="1px solid #E7E7EA" justifyContent="center" gap="6px" fontWeight="700" dir="ltr" textDecoration="none">
                          <LuPhone size={16} />{b.phone}
                        </CLink>
                      )}
                      {map && (
                        <CLink href={`https://www.google.com/maps?q=${map}`} target="_blank" rel="noopener noreferrer" flex="1" h="44px" rounded="14px" bg="#0E0E0E" color="white" justifyContent="center" fontWeight="700" textDecoration="none">
                          {tn("viewMap")}
                        </CLink>
                      )}
                    </HStack>
                  </VStack>
                </VStack>
              );
            })}
          </Rail>
        </Box>
      )}

      {!!articles.length && (
        <Box data-testid="m-articles">
          <Inner><SectionHead title={tn("articlesTitle")} href="/articles" more={tm("seeAll")} rtl={rtl} /></Inner>
          <Rail>
            {articles.map((a) => (
              <Link key={a.id} href={`/articles/${a.slug}`}>
                <VStack {...card} w={{ base: "240px", md: "260px" }} h="full" align="stretch" gap="0">
                  <Box position="relative">
                    <Image src={a.cover || "/images/maintenanceServicesBg.jpg"} alt={a.title} h="130px" w="full" objectFit="cover" loading="lazy" />
                    {a.video_url && (
                      <Box position="absolute" inset="0" display="flex" alignItems="center" justifyContent="center">
                        <Box w="44px" h="44px" rounded="full" bg="rgba(0,0,0,.6)" color="white" display="flex" alignItems="center" justifyContent="center"><LuPlay size={20} /></Box>
                      </Box>
                    )}
                  </Box>
                  <VStack align="stretch" p="12px" gap="6px" flex="1">
                    <Text fontWeight="800" fontSize="15px" lineClamp={2}>{a.title}</Text>
                    {a.excerpt && <Text fontSize="12px" color="#71717A" lineClamp={2}>{a.excerpt}</Text>}
                    <Text color="#8A6100" fontWeight="800" fontSize="13px" mt="auto">{tn("readMore")}</Text>
                  </VStack>
                </VStack>
              </Link>
            ))}
          </Rail>
        </Box>
      )}
    </Box>
  );
};

export default MobileServices;
