"use client";
import { Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useEffect, useState } from "react";

const Countdown = ({ endsAt }: { endsAt: string }) => {
  const t = useTranslations("newHome");
  const [left, setLeft] = useState<number | null>(null);
  useEffect(() => {
    const tick = () => setLeft(Math.max(0, Math.floor((new Date(endsAt).getTime() - Date.now()) / 1000)));
    tick();
    const id = setInterval(tick, 1000);
    return () => clearInterval(id);
  }, [endsAt]);
  if (left === null) return null;
  const d = Math.floor(left / 86400), h = Math.floor((left % 86400) / 3600), m = Math.floor((left % 3600) / 60), s = left % 60;
  const p = (n: number) => String(n).padStart(2, "0");
  return (
    <Text fontSize="12px" fontWeight="bold" bg="black" color="white" rounded="10px" py="6px" px="10px" textAlign="center" dir="ltr" data-testid="countdown">
      {t("endsIn")} {d > 0 && `${d}${t("d")} `}{p(h)}{t("h")} {p(m)}{t("m")} {p(s)}{t("s")}
    </Text>
  );
};

export default Countdown;
