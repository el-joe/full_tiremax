"use client";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import formatTimeRange from "@/helpers/formatTimeRange";
import { useReservationContext } from "@/providers/ReservationProvider";
import { Box, Button, Center, HStack, Spinner, Text, VStack } from "@chakra-ui/react";
import { useLocale, useTranslations } from "next-intl";
import React, { useMemo } from "react";
import { LuArrowLeft, LuArrowRight, LuCheck, LuClock, LuMapPin, LuPhone, LuWrench } from "react-icons/lu";
import { ActionBar, card } from "./ui";

/**
 * Mobile/tablet (< lg) booking flow, one task per step (design system M06 pattern):
 * compact step indicator, selectable cards, date/time chips and a fixed next bar above the tab bar.
 * Uses the same ReservationProvider state as the desktop steps.
 */

const hideScrollbar = { scrollbarWidth: "none", "&::-webkit-scrollbar": { display: "none" } } as const;

export const MobileStepper = () => {
  const { steps, useSteps } = useReservationContext();
  const t = useTranslations("reservation");
  const current = useSteps.value;
  return (
    <HStack hideFrom="lg" maxW="720px" mx="auto" mb="16px" gap="6px" align="start" data-testid="m-stepper">
      {steps.map((s, i) => {
        const done = i < current;
        const on = i === current;
        return (
          <React.Fragment key={s.id}>
            {i > 0 && <Box flex="1" h="2px" mt="15px" rounded="full" bg={i <= current ? "#0E0E0E" : "#E7E7EA"} />}
            <VStack gap="4px" w="64px" flexShrink={0}>
              <Center w="32px" h="32px" rounded="full" fontSize="14px" fontWeight="800" bg={done ? "#0E0E0E" : on ? "primary" : "white"} color={done ? "primary" : "#0E0E0E"} border={done || on ? "none" : "1px solid #E7E7EA"}>
                {done ? <LuCheck size={18} /> : i + 1}
              </Center>
              <Text fontSize="11px" lineHeight="1.3" textAlign="center" fontWeight={on ? "800" : "400"} color={on || done ? "#18181B" : "#71717A"}>
                {t(s.stepName)}
              </Text>
            </VStack>
          </React.Fragment>
        );
      })}
    </HStack>
  );
};

const StepHead = ({ title, sub }: { title: string; sub?: React.ReactNode }) => (
  <Box mb="12px">
    <Text as="h2" fontSize="18px" fontWeight="800" color="#18181B">{title}</Text>
    {sub && <Text fontSize="13px" color="#71717A" mt="2px">{sub}</Text>}
  </Box>
);

/** Radio-style selectable card. */
const Choice = ({ selected, onSelect, children }: { selected: boolean; onSelect: () => void; children: React.ReactNode }) => (
  <HStack
    as="button"
    {...{ type: "button" }}
    role="radio"
    aria-checked={selected}
    onClick={onSelect}
    {...card}
    w="full"
    textAlign="start"
    align="center"
    gap="12px"
    p="14px"
    borderWidth={selected ? "2px" : "1px"}
    borderColor={selected ? "primary" : "#E7E7EA"}
    bg={selected ? "#FFFCF2" : "white"}
    data-testid="m-choice"
  >
    {children}
    <Center w="22px" h="22px" rounded="full" border={selected ? "7px solid" : "2px solid"} borderColor={selected ? "primary" : "#D4D4D8"} flexShrink={0} />
  </HStack>
);

const NextBar = ({ disabled, label, onNext, loading }: { disabled?: boolean; label: string; onNext: () => void; loading?: boolean }) => {
  const { useSteps } = useReservationContext();
  const tm = useTranslations("mobilePages");
  const rtl = useLocale() === "ar";
  return (
    <ActionBar>
      <HStack gap="10px">
        {useSteps.value > 0 && (
          <Button aria-label={tm("back")} variant="outline" w="52px" h="52px" minW="52px" rounded="14px" borderColor="#E7E7EA" color="#0E0E0E" bg="white" onClick={() => useSteps.goToPrevStep()}>
            {rtl ? <LuArrowRight /> : <LuArrowLeft />}
          </Button>
        )}
        <Button flex="1" h="52px" rounded="14px" fontWeight="800" fontSize="16px" color="#0E0E0E" disabled={disabled} loading={loading} onClick={onNext} data-testid="m-next">
          {label}
        </Button>
      </HStack>
    </ActionBar>
  );
};

export const MobileChooseService = () => {
  const t = useTranslations("reservation");
  const tm = useTranslations("mobilePages");
  const { servicesList, isServicesListLoading, reservationData, setService, useSteps } = useReservationContext();
  return (
    <Box hideFrom="lg" maxW="720px" mx="auto">
      <StepHead title={t("chooseRequiredService")} sub={t("chooseRequiredServiceDescription")} />
      {isServicesListLoading ? (
        <Center py="40px"><Spinner size="lg" /></Center>
      ) : (
        <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2, 1fr)" }} gap="10px" role="radiogroup">
          {servicesList.map((s) => (
            <Choice key={s.id} selected={reservationData.service?.id === s.id} onSelect={() => setService(s.id)}>
              <Center w="44px" h="44px" rounded="12px" bg="#FFF6DB" fontSize="20px" flexShrink={0}><LuWrench /></Center>
              <Box flex="1" minW="0">
                <Text fontSize="15px" fontWeight="800" color="#18181B">{s.name}</Text>
                <HStack gap="10px" fontSize="12px" color="#71717A" mt="2px">
                  <HStack gap="4px"><LuClock size={13} />{s.duration_minutes} {t("minute")}</HStack>
                  <Text fontWeight="800" color="#18181B">{s.price < 1 ? t("free") : <>{s.price.toLocaleString("en-US")} <CurrencySymbol /></>}</Text>
                </HStack>
              </Box>
            </Choice>
          ))}
        </Box>
      )}
      <NextBar label={tm("next")} disabled={!reservationData.service} onNext={() => useSteps.goToNextStep()} />
    </Box>
  );
};

export const MobileChooseBranch = () => {
  const t = useTranslations("reservation");
  const tm = useTranslations("mobilePages");
  const locale = useLocale();
  const { branchesList, isBranchesListLoading, reservationData, setBrach, useSteps } = useReservationContext();
  return (
    <Box hideFrom="lg" maxW="720px" mx="auto">
      <StepHead title={t("chooseNearestBranch")} sub={<>{t("selectedService")}: <b>{reservationData.service?.name}</b></>} />
      {isBranchesListLoading ? (
        <Center py="40px"><Spinner size="lg" /></Center>
      ) : (
        <Box display="grid" gridTemplateColumns={{ base: "1fr", md: "repeat(2, 1fr)" }} gap="10px" role="radiogroup">
          {branchesList.map((b) => (
            <Choice key={b.id} selected={reservationData.branch?.id === b.id} onSelect={() => setBrach(b.id)}>
              <Center w="44px" h="44px" rounded="12px" bg="#FFF6DB" fontSize="20px" flexShrink={0}><LuMapPin /></Center>
              <VStack flex="1" minW="0" align="stretch" gap="2px" fontSize="12px" color="#71717A">
                <Text fontSize="15px" fontWeight="800" color="#18181B">{b.name}</Text>
                <Text>{b.address}</Text>
                <HStack gap="12px" flexWrap="wrap">
                  {b.phone && <HStack gap="4px" dir="ltr"><LuPhone size={13} />{b.phone}</HStack>}
                  {b.schedules[0]?.opens_at && (
                    <HStack gap="4px"><LuClock size={13} />{formatTimeRange(b.schedules[0].opens_at ?? "", b.schedules[0].closes_at ?? "", locale)}</HStack>
                  )}
                </HStack>
              </VStack>
            </Choice>
          ))}
        </Box>
      )}
      <NextBar label={tm("next")} disabled={!reservationData.branch} onNext={() => useSteps.goToNextStep()} />
    </Box>
  );
};

const pad = (n: number) => String(n).padStart(2, "0");

export const MobileChooseAppointment = () => {
  const t = useTranslations("reservation");
  const locale = useLocale();
  const { reservationData, setDate, setTime, availableTimeSlots, isAvailableTimeSlotsLoading, useSteps } = useReservationContext();
  const schedules = reservationData.branch?.schedules;
  const closedDates = reservationData.branch?.closed_dates;
  // next 30 days, same window and closed-day rule as the desktop date picker
  const days = useMemo(() => {
    const out: { value: string; date: Date; closed: boolean }[] = [];
    const d = new Date();
    for (let i = 0; i <= 30; i++) {
      const day = new Date(d.getFullYear(), d.getMonth(), d.getDate() + i);
      const sch = schedules?.find((x) => x.day_of_week == day.getDay());
      const value = `${day.getFullYear()}-${pad(day.getMonth() + 1)}-${pad(day.getDate())}`;
      out.push({ value, date: day, closed: !sch || sch.is_closed || !!closedDates?.includes(value) });
    }
    return out;
  }, [schedules, closedDates]);
  const fmt = (d: Date, o: Intl.DateTimeFormatOptions) => new Intl.DateTimeFormat(locale === "ar" ? "ar-IQ-u-nu-latn" : "en-GB", o).format(d);

  return (
    <Box hideFrom="lg" maxW="720px" mx="auto">
      <StepHead title={t("chooseDateAndTime")} sub={<>{t("selectedBranch")}: <b>{reservationData.branch?.name}</b></>} />
      <Box {...card} p="14px" mb="12px">
        <Text fontWeight="800" fontSize="14px" mb="10px">{t("chooseDate")}</Text>
        <HStack gap="8px" overflowX="auto" mx="-14px" px="14px" pb="2px" css={hideScrollbar} data-scroll-x role="radiogroup" aria-label={t("chooseDate")}>
          {days.map((d) => {
            const on = reservationData.date === d.value;
            return (
              <VStack
                key={d.value}
                as="button"
                {...{ type: "button", disabled: d.closed }}
                role="radio"
                aria-checked={on}
                aria-label={fmt(d.date, { weekday: "long", day: "numeric", month: "long" })}
                onClick={() => setDate(d.value)}
                flexShrink={0}
                w="58px"
                h="72px"
                gap="2px"
                justify="center"
                rounded="14px"
                border="1px solid"
                borderColor={on ? "primary" : "#E7E7EA"}
                bg={on ? "primary" : d.closed ? "#F5F5F6" : "white"}
                color={d.closed ? "#A1A1AA" : "#18181B"}
                textDecoration={d.closed ? "line-through" : "none"}
                data-testid="m-date-chip"
              >
                <Text fontSize="11px" fontWeight="700">{fmt(d.date, { weekday: "short" })}</Text>
                <Text fontSize="18px" fontWeight="800" lineHeight="1.1">{d.date.getDate()}</Text>
                <Text fontSize="11px">{fmt(d.date, { month: "short" })}</Text>
              </VStack>
            );
          })}
        </HStack>
        <Text fontSize="12px" color="#71717A" mt="10px">{t("bookUpTo30DaysAhead")}</Text>
      </Box>
      <Box {...card} p="14px">
        <Text fontWeight="800" fontSize="14px" mb="10px">{t("chooseTime")}</Text>
        {!reservationData.date ? (
          <Text fontSize="13px" color="#71717A" py="12px" textAlign="center">{t("chooseDateFirst")}</Text>
        ) : isAvailableTimeSlotsLoading ? (
          <Center py="16px"><Spinner /></Center>
        ) : !availableTimeSlots.length ? (
          <Text fontSize="13px" color="#DC2626" bg="#FDECEC" rounded="12px" p="12px">{t("noTimeAvailable")}</Text>
        ) : (
          <Box display="grid" gridTemplateColumns={{ base: "repeat(3, 1fr)", md: "repeat(5, 1fr)" }} gap="8px" role="radiogroup" aria-label={t("chooseTime")}>
            {availableTimeSlots.map((s) => {
              const on = reservationData.time === s.time;
              return (
                <Box
                  key={s.time}
                  as="button"
                  {...{ type: "button", disabled: !s.available }}
                  role="radio"
                  aria-checked={on}
                  onClick={() => setTime(s.time)}
                  h="44px"
                  rounded="12px"
                  fontSize="14px"
                  fontWeight="700"
                  dir="ltr"
                  border="1px solid"
                  borderColor={on ? "primary" : "#E7E7EA"}
                  bg={on ? "primary" : s.available ? "white" : "#F5F5F6"}
                  color={s.available ? "#18181B" : "#A1A1AA"}
                  data-testid="m-time-chip"
                >
                  {s.time}
                </Box>
              );
            })}
          </Box>
        )}
      </Box>
      <NextBar label={t("continueToConfirmation")} disabled={!reservationData.date || !reservationData.time} onNext={() => useSteps.goToNextStep()} />
    </Box>
  );
};

/** Confirm step bar; the summary cards themselves are the shared ConfirmBooking markup. */
export const MobileConfirmBar = () => {
  const t = useTranslations("reservation");
  const { createBooking, isCreatingBooking } = useReservationContext();
  return <NextBar label={t("confirmBookingButton")} onNext={() => createBooking()} loading={isCreatingBooking} />;
};
