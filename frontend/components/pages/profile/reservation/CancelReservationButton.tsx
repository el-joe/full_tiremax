"use client";
import CancelReservationDialog from "@/components/dialogs/CancelReservationDialog";
import { Button, Icon } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { useRouter } from "@/i18n/navigation";
import { IoMdClose } from "react-icons/io";

type props = {
  reservationId: number;
};

export default function CancelReservationButton({ reservationId }: props) {
  const t = useTranslations("profile");
  const router = useRouter();

  return (
    <CancelReservationDialog
      reservationId={reservationId}
      onSuccess={() => router.refresh()}
      trigger={
        <Button
          border="1px solid #FFC9C9"
          color="#E7000B"
          rounded="12px"
          minW="auto"
          p={{ base: "12px", md: "12px" }}
          fontSize={{ base: "15px", lg: "16px" }}
          fontWeight={{ base: "700", lg: "medium" }}
          gap={{ base: "8px", md: "8px" }}
          h={{ base: "48px", lg: "auto" }}
          w={{ base: "full", lg: "auto" }}
          bg={{ base: "white", lg: "transparent" }}
        >
          <Icon size={{ base: "md", md: "md" }}>
            <IoMdClose />
          </Icon>
          {t("cancelBooking")}
        </Button>
      }
    />
  );
}
