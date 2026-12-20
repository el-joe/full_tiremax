"use client";
import { useForm, useWatch } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import toast from "react-hot-toast";
import { useTranslations } from "next-intl";
import { CreateReviewInput, createReviewSchema } from "@/Schemas/createReviewSchema";
import { useAuthContext } from "@/providers/AuthProvider";
import axiosInstance from "@/utils/axiosInstance";
import { StarInput, useApiError } from "./bits";

/** Review of one product bought in a delivered order (the API requires the order). */
export default function ReviewForm({ productId, orderId, onSuccess }: { productId: number; orderId: number; onSuccess?: () => void }) {
  const t = useTranslations("productView");
  const apiError = useApiError();
  const { protectedWithAuth } = useAuthContext();
  const queryClient = useQueryClient();
  const {
    handleSubmit,
    register,
    setValue,
    control,
    reset,
    formState: { errors },
  } = useForm<CreateReviewInput>({ resolver: zodResolver(createReviewSchema), defaultValues: { rating: 0, comment: "" } });

  const rating = useWatch({ control, name: "rating" });

  const { mutate, isPending, error } = useMutation({
    mutationKey: ["createReview", productId],
    mutationFn: (data: CreateReviewInput) => axiosInstance.post(`reviews/${productId}`, { ...data, order_id: orderId }),
    onSuccess: () => {
      toast.success(t("reviewSubmittedPendingApproval"));
      reset();
      queryClient.invalidateQueries({ queryKey: ["reviews", productId] });
      onSuccess?.();
    },
  });

  return (
    <form className="inf-form stack" noValidate onSubmit={handleSubmit((d) => protectedWithAuth(() => mutate(d)))}>
      <div>
        <b>{t("yourRating")}</b>
        <StarInput label={t("yourRating")} value={rating} onChange={(n) => setValue("rating", n, { shouldValidate: true })} />
        {errors.rating?.message && (
          <small className="inf-err" role="alert">
            {t(errors.rating.message)}
          </small>
        )}
      </div>
      <label>
        {t("yourComment")}
        <textarea {...register("comment")} rows={4} maxLength={1000} placeholder={t("commentPlaceholder")} aria-invalid={!!errors.comment} />
        {errors.comment?.message && (
          <small className="inf-err" role="alert">
            {t(errors.comment.message)}
          </small>
        )}
      </label>
      {error && (
        <p className="inf-err" role="alert">
          {apiError(error)}
        </p>
      )}
      <button className="btn" type="submit" disabled={isPending}>
        {t("submitReview")}
      </button>
    </form>
  );
}
