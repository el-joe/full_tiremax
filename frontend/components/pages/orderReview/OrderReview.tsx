"use client";
import Textarea from "@/components/ui/Textarea";
import useDir from "@/hooks/useDir";
import axiosInstance from "@/utils/axiosInstance";
import { Box, Button, HStack, Image, RatingGroup, Text, VStack } from "@chakra-ui/react";
import { useMutation } from "@tanstack/react-query";
import { AxiosError } from "axios";
import { useTranslations } from "next-intl";
import { useState } from "react";
import toast from "react-hot-toast";
import { LuCircleCheck } from "react-icons/lu";

export interface IOrderReview {
  reference: string;
  can_review: boolean;
  items: { product_id: number; name: string; image: string | null; reviewed: boolean }[];
}

const ItemForm = ({ item, reference, token }: { item: IOrderReview["items"][number]; reference: string; token: string }) => {
  const t = useTranslations("orderReview");
  const tc = useTranslations();
  const dir = useDir();
  const [rating, setRating] = useState(0);
  const [comment, setComment] = useState("");
  const [done, setDone] = useState(item.reviewed);
  const { mutate, isPending } = useMutation({
    mutationFn: () => axiosInstance.post(`order-reviews/${encodeURIComponent(reference)}`, { t: token, product_id: item.product_id, rating, comment: comment.trim() || undefined }),
    onSuccess: () => setDone(true),
    onError: (e: AxiosError<{ message?: string }>) => {
      toast.error(e.response?.data?.message ?? tc("somethingWentWrong"));
    },
  });
  return (
    <Box bg="white" border="1px solid #E7E7EA" rounded="16px" p="16px" data-testid="order-review-item">
      <HStack gap="14px" align="center">
        {item.image && <Image src={item.image} alt="" w="64px" h="64px" objectFit="contain" flexShrink={0} />}
        <Text fontWeight="800">{item.name}</Text>
      </HStack>
      {done ? (
        <HStack mt="14px" gap="8px" color="#15803D" fontWeight="700" role="status"><LuCircleCheck size={20} /><Text>{t("done")}</Text></HStack>
      ) : (
        <VStack as="form" align="stretch" gap="14px" mt="14px" onSubmit={(e) => { e.preventDefault(); mutate(); }}>
          <RatingGroup.Root count={5} value={rating} onValueChange={(e) => setRating(e.value)} size="lg" colorPalette="yellow">
            <RatingGroup.Label srOnly>{t("rate", { name: item.name })}</RatingGroup.Label>
            <RatingGroup.HiddenInput />
            <RatingGroup.Control dir={dir} />
          </RatingGroup.Root>
          <Textarea label={t("comment")} maxLength={1000} value={comment} onChange={(e) => setComment(e.target.value)} />
          <Button type="submit" loading={isPending} disabled={!rating} h="48px" rounded="14px" bg="primary" color="#0E0E0E" fontWeight="800" alignSelf={{ lg: "start" }} px="28px">{t("send")}</Button>
        </VStack>
      )}
    </Box>
  );
};

const OrderReview = ({ order, token }: { order: IOrderReview; token: string }) => {
  const t = useTranslations("orderReview");
  return (
    <VStack align="stretch" gap="14px" maxW="640px" mx={{ base: "auto", lg: "0" }}>
      <Text color="#52525B">{t("intro", { ref: order.reference })}</Text>
      {order.items.map((i) => <ItemForm key={i.product_id} item={i} reference={order.reference} token={token} />)}
    </VStack>
  );
};

export default OrderReview;
