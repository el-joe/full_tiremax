"use client";
import CancelReservationDialog from "@/components/dialogs/CancelReservationDialog";
import RescheduleReservationDialog from "@/components/dialogs/RescheduleReservationDialog";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import useApiFilter from "@/hooks/useApiFilter";
import { Link, useRouter } from "@/i18n/navigation";
import { IOrder, IReservation } from "@/types";
import { Box, Button, Center, HStack, Image, Text, VStack } from "@chakra-ui/react";
import { useLocale, useTranslations } from "next-intl";
import React, { useState } from "react";
import { LuCalendar, LuCalendarClock, LuClock, LuMapPin, LuPackage, LuWrench, LuX } from "react-icons/lu";
import { card, EmptyState, Pill, statusTone } from "./ui";

const hideScrollbar = { scrollbarWidth: "none", "&::-webkit-scrollbar": { display: "none" } } as const;

export const useStatusLabel = () => {
  const t = useTranslations("mobilePages.status");
  return (s: string) => (t.has(s) ? t(s) : s);
};

export const Chips = ({ items, value, onChange }: { items: { value: string; label: string }[]; value: string; onChange: (v: string) => void }) => (
  <HStack gap="8px" overflowX="auto" mx="-16px" px="16px" mb="12px" css={hideScrollbar} data-scroll-x role="tablist">
    {items.map((c) => {
      const on = c.value === value;
      return (
        <Box
          key={c.value}
          as="button"
          {...{ type: "button" }}
          role="tab"
          aria-selected={on}
          onClick={() => onChange(c.value)}
          flexShrink={0}
          h="40px"
          px="16px"
          rounded="full"
          fontSize="13px"
          fontWeight="700"
          bg={on ? "#0E0E0E" : "white"}
          color={on ? "white" : "#18181B"}
          border="1px solid"
          borderColor={on ? "#0E0E0E" : "#E7E7EA"}
          data-testid="m-chip"
        >
          {c.label}
        </Box>
      );
    })}
  </HStack>
);

const fmtDate = (d: Date | string, locale: string, o: Intl.DateTimeFormatOptions = { day: "numeric", month: "short", year: "numeric" }) =>
  new Intl.DateTimeFormat(locale === "ar" ? "ar-IQ-u-nu-latn" : "en-GB", o).format(new Date(d));

/** Order status chips; same filter mechanism as the desktop OrdersHeader. */
export const MobileOrderChips = () => {
  const t = useTranslations("profile");
  const { applyFilter, filters } = useApiFilter();
  const active = filters.find((e) => e.filterBy === "status")?.query ?? "";
  const items = [
    { value: "", label: t("all") },
    { value: "processing", label: t("processing") },
    { value: "on_the_way", label: t("onTheWay") },
    { value: "delivered", label: t("delivered") },
    { value: "cancelled", label: t("cancelled") },
  ];
  return (
    <Box hideFrom="lg" maxW="720px" mx="auto">
      <Chips items={items} value={active} onChange={(v) => applyFilter({ filterBy: "status", query: v, targetEndpoint: "orders" })} />
    </Box>
  );
};

export const MobileOrderCards = ({ data }: { data: IOrder[] }) => {
  const t = useTranslations("profile");
  const tm = useTranslations("mobilePages");
  const locale = useLocale();
  const label = useStatusLabel();
  if (!data.length)
    return (
      <Box hideFrom="lg" maxW="720px" mx="auto">
        <EmptyState
          icon={<LuPackage />}
          title={t("noOrdersYet")}
          text={tm("noOrdersHint")}
          cta={
            <Link href="/store">
              <Button mt="6px" h="48px" px="28px" rounded="14px" fontWeight="800" color="#0E0E0E">{tm("shopNow")}</Button>
            </Link>
          }
        />
      </Box>
    );
  return (
    <Box hideFrom="lg" maxW="960px" mx="auto" display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2, 1fr)" }} gap="10px" data-testid="m-orders">
      {data.map((o) => {
        const first = o.items[0];
        return (
          <Link key={o.id} href={`/profile/orders/${o.id}`}>
            <VStack {...card} align="stretch" gap="12px" p="14px" h="full" data-testid="m-order-card">
              <HStack justify="space-between" gap="8px">
                <Text fontSize="13px" fontWeight="800" color="#18181B" dir="ltr">{o.reference}</Text>
                <Pill tone={statusTone(o.status)}>{label(o.status)}</Pill>
              </HStack>
              <HStack gap="12px" align="center">
                <Image src={first?.image || "/images/product-image.jpg"} alt="" w="56px" h="56px" rounded="12px" objectFit="cover" bg="#F5F5F6" flexShrink={0} />
                <Box flex="1" minW="0">
                  <Text fontSize="14px" fontWeight="700" lineClamp={2}>{first?.product_name} × {first?.quantity}</Text>
                  {o.items.length > 1 && <Text fontSize="12px" color="#71717A">{tm("moreItems", { n: o.items.length - 1 })}</Text>}
                </Box>
              </HStack>
              <HStack justify="space-between" pt="10px" borderTop="1px solid #F0F0F2">
                <Text fontSize="12px" color="#71717A">{fmtDate(o.placed_at, locale)}</Text>
                <Text fontWeight="800" fontSize="15px" whiteSpace="nowrap">{o.total.toLocaleString("en-US")} <CurrencySymbol fontSize="12px" /></Text>
              </HStack>
            </VStack>
          </Link>
        );
      })}
    </Box>
  );
};

const isActive = (s: string) => s === "pending" || s === "confirmed";

export const MobileReservationCards = ({ data }: { data: IReservation[] }) => {
  const t = useTranslations("profile");
  const tm = useTranslations("mobilePages");
  const locale = useLocale();
  const router = useRouter();
  const label = useStatusLabel();
  const [filter, setFilter] = useState("all");
  const shown = data.filter((r) => filter === "all" || (filter === "upcoming" ? isActive(r.status) : filter === "cancelled" ? r.status === "cancelled" : !isActive(r.status) && r.status !== "cancelled"));
  const chips = [
    { value: "all", label: t("all") },
    { value: "upcoming", label: tm("upcoming") },
    { value: "past", label: tm("past") },
    { value: "cancelled", label: t("cancelled") },
  ];
  const btn = { h: "44px", rounded: "12px", fontSize: "13px", fontWeight: "700", gap: "6px", flex: "1", px: "8px" } as const;

  return (
    <Box hideFrom="lg" maxW="960px" mx="auto" data-testid="m-reservations">
      {!data.length ? (
        <Box maxW="720px" mx="auto">
          <EmptyState
            icon={<LuCalendarClock />}
            title={t("noBookingYet")}
            text={tm("noBookingsHint")}
            cta={
              <Link href="/services/reservation">
                <Button mt="6px" h="48px" px="28px" rounded="14px" fontWeight="800" color="#0E0E0E">{t("bookNewService")}</Button>
              </Link>
            }
          />
        </Box>
      ) : (
        <>
          <Chips items={chips} value={filter} onChange={setFilter} />
          {!shown.length && <Text textAlign="center" color="#71717A" fontSize="14px" py="24px">{tm("nothingHere")}</Text>}
          <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2, 1fr)" }} gap="10px">
            {shown.map((r) => (
              <VStack key={r.id} {...card} align="stretch" gap="12px" p="14px" data-testid="m-reservation-card">
                <Link href={`/profile/reservation/${r.id}`}>
                  <HStack gap="12px" align="start">
                    <Center w="44px" h="44px" rounded="12px" bg={isActive(r.status) ? "primary" : "#F5F5F6"} fontSize="20px" flexShrink={0}>
                      <LuWrench />
                    </Center>
                    <Box flex="1" minW="0">
                      <Text fontSize="15px" fontWeight="800" color="#18181B">{r.service.name}</Text>
                      <Text fontSize="12px" color="#71717A" dir="ltr" textAlign="start">{r.reference}</Text>
                    </Box>
                    <Pill tone={statusTone(r.status)}>{label(r.status)}</Pill>
                  </HStack>
                  <VStack align="stretch" gap="6px" mt="12px" fontSize="13px" color="#71717A">
                    <HStack gap="16px" flexWrap="wrap">
                      {/* slots are branch wall-clock times stored as UTC by the API, so show them in UTC */}
                      <HStack gap="6px"><LuCalendar size={15} />{fmtDate(r.scheduled_at, locale, { weekday: "short", day: "numeric", month: "short", timeZone: "UTC" })}</HStack>
                      <HStack gap="6px" dir="ltr"><LuClock size={15} />{fmtDate(r.scheduled_at, locale, { hour: "2-digit", minute: "2-digit", hour12: false, timeZone: "UTC" })}</HStack>
                    </HStack>
                    <HStack gap="6px" align="start"><Box pt="2px"><LuMapPin size={15} /></Box><Text>{r.branch.name} · {r.branch.address}</Text></HStack>
                  </VStack>
                </Link>
                {isActive(r.status) && (
                  <HStack gap="8px" pt="10px" borderTop="1px solid #F0F0F2">
                    <RescheduleReservationDialog
                      reservation={r}
                      trigger={
                        <Button {...btn} bg="#F5F5F6" color="#18181B" data-testid="m-reschedule">
                          <LuCalendarClock /> {t("reschedule")}
                        </Button>
                      }
                    />
                    <CancelReservationDialog
                      reservationId={r.id}
                      onSuccess={() => router.refresh()}
                      trigger={
                        <Button {...btn} bg="#FDECEC" color="#DC2626" data-testid="m-cancel">
                          <LuX /> {t("cancelBooking")}
                        </Button>
                      }
                    />
                  </HStack>
                )}
              </VStack>
            ))}
          </Box>
        </>
      )}
    </Box>
  );
};
