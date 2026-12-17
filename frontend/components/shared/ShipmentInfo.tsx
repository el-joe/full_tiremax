import { Box, Text } from "@chakra-ui/react";
import { useTranslations } from "next-intl";
import { IOrder } from "@/types";

/** Carrier and tracking number, once the store has entered them. */
const ShipmentInfo = ({ order }: { order: IOrder }) => {
  const t = useTranslations("shipment");
  if (!order.tracking_number && !order.shipping_company) return null;
  return (
    <Box fontSize="14px" color="gray-2" data-testid="shipment-info">
      {order.shipping_company && <Text>{t("company")}: <b>{order.shipping_company}</b></Text>}
      {order.tracking_number && <Text>{t("number")}: <b><bdi dir="ltr" style={{ userSelect: "all" }}>{order.tracking_number}</bdi></b></Text>}
    </Box>
  );
};

export default ShipmentInfo;
