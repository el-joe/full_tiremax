"use client";
import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import axiosInstance from "@/utils/axiosInstance";
import { StarInput, useApiError } from "./bits";

export interface IOrderReview {
  reference: string;
  can_review: boolean;
  items: { product_id: number; name: string; image: string | null; reviewed: boolean }[];
}

function ItemForm({ item, reference, token }: { item: IOrderReview["items"][number]; reference: string; token: string }) {
  const t = useTranslations("orderReview");
  const apiError = useApiError();
  const [rating, setRating] = useState(0);
  const [comment, setComment] = useState("");
  const [done, setDone] = useState(item.reviewed);
  const { mutate, isPending, error } = useMutation({
    mutationFn: () =>
      axiosInstance.post(`order-reviews/${encodeURIComponent(reference)}`, { t: token, product_id: item.product_id, rating, comment: comment.trim() || undefined }),
    onSuccess: () => setDone(true),
  });
  return (
    <li className="panel stack" data-testid="order-review-item">
      <div className="ac-card">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        {item.image && <img src={item.image} alt="" />}
        <b dir="auto">{item.name}</b>
      </div>
      {done ? (
        <b className="tm-ok" role="status">
          ✓ {t("done")}
        </b>
      ) : (
        <form
          className="inf-form stack"
          onSubmit={(e) => {
            e.preventDefault();
            mutate();
          }}
        >
          <StarInput label={t("rate", { name: item.name })} value={rating} onChange={setRating} />
          <label>
            {t("comment")}
            <textarea rows={3} maxLength={1000} value={comment} onChange={(e) => setComment(e.target.value)} />
          </label>
          {error && (
            <p className="inf-err" role="alert">
              {apiError(error)}
            </p>
          )}
          <button className="btn" type="submit" disabled={!rating || isPending}>
            {t("send")}
          </button>
        </form>
      )}
    </li>
  );
}

/** Token-signed review page opened from the WhatsApp message: one form per product of the order. */
export default function OrderReview({ order, token }: { order: IOrderReview; token: string }) {
  const t = useTranslations("orderReview");
  return (
    <>
      <p>{t("intro", { ref: order.reference })}</p>
      <ul className="ac-list">
        {order.items.map((i) => (
          <ItemForm key={i.product_id} item={i} reference={order.reference} token={token} />
        ))}
      </ul>
    </>
  );
}
