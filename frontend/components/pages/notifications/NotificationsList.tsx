"use client";
import { EmptyState } from "@/components/mobile/pages/ui";
import { LuBellOff } from "react-icons/lu";
import { INotification } from "@/types";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Button, Center, Heading, HStack, Icon, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useMemo, useState } from "react";
import { FaRegBell } from "react-icons/fa";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import toast from "react-hot-toast";
import { AxiosError } from "axios";
import { NOTIFICATIONS_UNREAD_COUNT_KEY } from "@/hooks/useNotifications";

type Props = { initialNotifications: INotification[] };

const NotificationsList = ({ initialNotifications }: Props) => {
  const t = useTranslations("notifications");
  const tc = useTranslations();
  const queryClient = useQueryClient();
  const [notifications, setNotifications] = useState(initialNotifications);
  const hasUnread = useMemo(
    () => notifications.some((n) => !n.read_at),
    [notifications],
  );

  const onError = (err: AxiosError<{ message: string }>) => {
    if (err.status === 401) return;
    const errMes = err?.response?.data?.message ?? tc("somethingWentWrong");
    toast.error(errMes);
  };

  const { mutate: markAsRead } = useMutation({
    mutationFn: async (id: string) => {
      const { data } = await axiosInstance.post<{ message: string }>(
        `notifications/${id}/read`,
      );
      return data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: NOTIFICATIONS_UNREAD_COUNT_KEY });
    },
    onError,
  });

  const { mutate: markAllAsRead, isPending: isMarkingAll } = useMutation({
    mutationFn: async () => {
      const { data } = await axiosInstance.post<{ message: string }>(
        "notifications/read-all",
      );
      return data;
    },
    onSuccess: () => {
      const now = new Date().toISOString();
      setNotifications((prev) => prev.map((n) => ({ ...n, read_at: n.read_at ?? now })));
      queryClient.invalidateQueries({ queryKey: NOTIFICATIONS_UNREAD_COUNT_KEY });
    },
    onError,
  });

  const handleClick = (n: INotification) => {
    if (n.read_at) return;
    const now = new Date().toISOString();
    setNotifications((prev) =>
      prev.map((item) => (item.id === n.id ? { ...item, read_at: now } : item)),
    );
    markAsRead(n.id);
  };

  if (!notifications.length) {
    return (
      <>
        <Box hideFrom="lg">
          <EmptyState icon={<LuBellOff />} title={t("youDontHaveNotifications")} />
        </Box>
        <Heading textAlign={"center"} hideBelow="lg">{t("youDontHaveNotifications")}</Heading>
      </>
    );
  }

  return (
    <>
      {hasUnread && (
        <Button
          alignSelf={"flex-end"}
          variant={"ghost"}
          bg={"primary"}
          color={"white"}
          _hover={{ bg: "primary", filter: "brightness(1.15)" }}
          onClick={() => markAllAsRead()}
          loading={isMarkingAll}
        >
          {t("markAllAsRead")}
        </Button>
      )}
      {notifications.map((n) => (
        <HStack
          key={n.id}
          p={{ base: "14px", lg: "24px" }}
          rounded={{ base: "16px", lg: "8px" }}
          boxShadow={{ base: "none", lg: !n.read_at ? "0 12px 24px 0 #1A1C1C0F" : "" }}
          gap={{ base: "12px", lg: "24px" }}
          bg={{ base: "white", lg: !!n.read_at ? "gray-4" : "white" }}
          border={{ base: `1px solid ${n.read_at ? "#E7E7EA" : "#FDB604"}`, lg: "none" }}
          align={{ base: "start", lg: "center" }}
          data-testid="m-notification"
          cursor={n.read_at ? "default" : "pointer"}
          onClick={() => handleClick(n)}
        >
          <Center w={{ base: "44px", lg: "56px" }} h={{ base: "44px", lg: "56px" }} flexShrink={0} bg={{ base: n.read_at ? "#F5F5F6" : "primary", lg: "primary" }} rounded={{ base: "12px", lg: "8px" }}>
            <Icon color={{ base: n.read_at ? "#71717A" : "#0E0E0E", lg: "white" }}>
              <FaRegBell />
            </Icon>
          </Center>
          <Box flex={1}>
            <Heading fontSize={{ base: "15px", lg: "20px" }} fontWeight={"bold"}>
              {n.title}
            </Heading>
            <Text color={{ base: "#71717A", lg: "gray" }} fontSize={{ base: "13px", lg: "inherit" }}>{n.body}</Text>
          </Box>
          {!n.read_at && (
            <Button
              hideBelow="lg"
              size={"sm"}
              variant={"ghost"}
              bg={"primary"}
              color={"white"}
              _hover={{ bg: "primary", filter: "brightness(1.15)" }}
              onClick={(e) => {
                e.stopPropagation();
                handleClick(n);
              }}
            >
              {t("markAsRead")}
            </Button>
          )}
        </HStack>
      ))}
    </>
  );
};

export default NotificationsList;
