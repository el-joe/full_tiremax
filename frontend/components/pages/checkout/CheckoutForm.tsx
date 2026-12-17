"use client";
import CheckoutSummary from "./CheckoutSummary";
import { label } from "@/helpers/label";
import {
  Box,
  Center,
  Heading,
  HStack,
  Icon,
  RadioCard,
  Skeleton,
  Spinner,
  Text,
  VStack,
} from "@chakra-ui/react";
import { SubmitHandler, useForm, useWatch } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import {
  type CreateOrderInput,
  createOrderSchema,
} from "@/Schemas/createOrderSchemas";
import { useLocale, useTranslations } from "next-intl";
import { useCartContext } from "@/providers/CartProvider";
import { Checkbox } from "@chakra-ui/react";
import { Link } from "@/i18n/navigation";
import { MdOutlineMail } from "react-icons/md";
import { FaLock } from "react-icons/fa";
import Input from "@/components/ui/Input";
import { FaPhoneAlt, FaRegUserCircle } from "react-icons/fa";
import DropSelectList from "@/components/ui/DropSelectList";
import Textarea from "@/components/ui/Textarea";
import { useMutation, useQuery } from "@tanstack/react-query";
import axiosInstance from "@/utils/axiosInstance";
import {
  IBranch,
  IGovernorate,
  IOrder,
  IPayment,
  IPaymentMethod,
} from "@/types";
import { LuMapPin } from "react-icons/lu";
import { MdOutlineLocalShipping } from "react-icons/md";
import CurrencySymbol from "@/components/ui/CurrencySymbol";
import { FaMoneyBills } from "react-icons/fa6";
import { AxiosError } from "axios";
import toast from "react-hot-toast";
import useDir from "@/hooks/useDir";
import { useAuthContext } from "@/providers/AuthProvider";
import { useRouter } from "@/i18n/navigation";
import { useEffect, useState } from "react";
import InstallmentSection, { IInstallmentConfig, MAX_PROOF_MB } from "./InstallmentSection";
import { IAddress } from "@/types";
import {
  CheckoutSteps,
  MobileAddressCards,
  MobileCheckoutBar,
  MobileOrderSummary,
  MobileRadioVisual,
  mRadioItem,
} from "@/components/mobile/checkout/MobileCheckout";
// shown when the governorate has no delivery estimate configured
const DEFAULT_DELIVERY_DAYS = 3;

export default function CheckoutForm() {
  const t = useTranslations("cartAndPayment");
  const tc = useTranslations();
  const tm = useTranslations("mobileCheckout");
  const tl = useTranslations("labels");
  const router = useRouter();
  const locale = useLocale();
  const {
    customer,
    isLogged,
    register: registerUser,
    authDialog,
  } = useAuthContext();
  const { appliedOffer, applyOffer, refetchCart, cart } = useCartContext();
  const [downPayment, setDownPayment] = useState(0);
  const [monthsState, setMonths] = useState(0);
  const [proof, setProof] = useState<File | null>(null);
  const [instError, setInstError] = useState<string>();
  const dir = useDir();
  const [isRedirectingToPayment, setIsRedirectingToPayment] = useState(false);
  const {
    register,
    handleSubmit,
    control,
    setValue,
    watch,
    getValues,
    formState: { errors },
  } = useForm<CreateOrderInput>({
    resolver: zodResolver(createOrderSchema),
  });
  //   fetch governorate data
  const { data: governorateData, isLoading: governorateIsLoading } = useQuery({
    queryKey: ["governorate"],
    queryFn: async () => {
      const { data } = await axiosInstance<{ data: IGovernorate[] }>(
        "governorates",
      );
      return data.data;
    },
  });
  // global installment settings (admin-controlled)
  const { data: installmentConfig } = useQuery({
    queryKey: ["installment-config"],
    queryFn: async () => {
      const { data } = await axiosInstance<{ installments: IInstallmentConfig }>("payment-gateways");
      return data.installments;
    },
  });
  const months = monthsState || installmentConfig?.months?.[0] || 6;
  //   fetch payment methods data
  const { data: paymentMethods, isLoading: paymentMethodsIsLoading } = useQuery(
    {
      queryKey: ["payment-gateways"],
      queryFn: async () => {
        const { data } = await axiosInstance<{ data: IPaymentMethod[] }>(
          "payment-gateways",
        );
        return data.data;
      },
    },
  );
  // saved addresses (mobile quick-pick; fills the same governorate/address fields)
  const { data: addresses } = useQuery({
    queryKey: ["checkout-addresses"],
    enabled: isLogged,
    queryFn: async () => {
      const { data } = await axiosInstance<{ data: IAddress[] }>("addresses");
      return data.data;
    },
  });
  //   fetch branches data
  const { data: branchesData, isLoading: branchesIsLoading } = useQuery({
    queryKey: ["branches"],
    queryFn: async () => {
      const { data } = await axiosInstance<{ data: IBranch[] }>("branches");
      return data.data;
    },
  });

  const orderType = useWatch({ control, name: "type" });
  const createAccount = useWatch({ control, name: "create_account" });
  const paymentMethod = useWatch({ control, name: "payment_method" });
  const governorateId = useWatch({ control, name: "governorate_id" });
  const isInstallment = paymentMethod === "installment";
  const bankGateway = paymentMethods?.find((m) => m.driver === "bank_transfer");
  const shippingFee =
    orderType === "basra"
      ? 0
      : (governorateData?.find((g) => g.id === +(governorateId ?? 0))?.shipping_fee ?? 0);
  const orderTotal = Math.max(0, cart.subtotal - (appliedOffer?.discount ?? 0)) + shippingFee;
  const minDown = Math.ceil((orderTotal * (installmentConfig?.min_down_percent ?? 30)) / 100);
  // default the down payment to the minimum until the customer edits it
  useEffect(() => {
    if (isInstallment && downPayment === 0 && minDown > 0) setDownPayment(minDown);
  }, [isInstallment, minDown, downPayment]);

  const offerCode = appliedOffer?.offer.code;
  useEffect(() => {
    if (offerCode && orderType === "delivery" && governorateId) applyOffer({ code: offerCode, governorateId: +governorateId });
  }, [offerCode, orderType, governorateId, applyOffer]);

  // prefill contact details for logged-in customers
  useEffect(() => {
    if (!customer) return;
    setValue("customer_name", customer.name ?? "");
    setValue("customer_phone", customer.phone ?? "");
    setValue("customer_email", customer.email ?? "");
  }, [customer, setValue]);

  useEffect(() => {
    if (!orderType) {
      setValue("type", "delivery");
    }
  }, [orderType, setValue]);

  const { mutate: createOrder, isPending: isCreatingOrder } = useMutation({
    mutationKey: ["createOrder"],
    mutationFn: async (data: CreateOrderInput) => {
      const body: Record<string, unknown> = {
        type: data.type,
        payment_method: data.payment_method,
        customer_name: data.customer_name,
        customer_phone: data.customer_phone,
        customer_email: data.customer_email || undefined,
        notes: data.notes,
        locale,
        offer_code: appliedOffer?.offer.code,
        ...(data.type === "basra"
          ? { branch_id: data.branch_id ? +data.branch_id : undefined }
          : {
              governorate_id: data.governorate_id
                ? +data.governorate_id
                : undefined,
              shipping_address: data.shipping_address,
            }),
      };
      let payload: unknown = body;
      if (data.payment_method === "installment") {
        const fd = new FormData();
        Object.entries({ ...body, down_payment: downPayment, installment_months: months })
          .filter(([, v]) => v !== undefined && v !== null)
          .forEach(([k, v]) => fd.append(k, String(v)));
        if (proof) fd.append("payment_proof", proof);
        payload = fd;
      }
      const { data: res } = await axiosInstance.post<{
        success: boolean;
        message: string;
        data: IOrder;
      }>("orders", payload);
      return res;
    },
    onSuccess: async (res) => {
      toast.success(res.message);
      refetchCart(); // server cart is emptied by the order; reset the local count
      const orderId = res.data.id;
      const form = getValues();
      // optional: create an account with this order (server links the guest order via X-Guest-Token)
      if (!isLogged && form.create_account && form.password) {
        registerUser(
          {
            name: form.customer_name,
            phone: form.customer_phone,
            email: form.customer_email || undefined,
            password: form.password,
            password_confirmation: form.password,
            locale,
          },
          {
            onError: (err: unknown) => {
              const msg = (err as AxiosError<{ message?: string }>)?.response
                ?.data?.message;
              toast(
                msg
                  ? `${t("accountNotCreated")} ${msg}`
                  : t("accountNotCreated"),
                { icon: "ℹ️" },
              );
            },
          },
        );
      }

      try {
        setIsRedirectingToPayment(true);
        const { data: paymentRes } = await axiosInstance.get<{
          data: IPayment;
        }>(`orders/${orderId}/payment`);
        const payment = paymentRes.data;

        if (payment.gateway.driver === "paymob" && payment.redirect_url) {
          window.location.href = payment.redirect_url;
          return;
        }

        router.push(`/checkout/confirm/${orderId}`);
      } catch {
        // no payment record yet (e.g. COD) or fetch failed — proceed to confirmation
        router.push(`/checkout/confirm/${orderId}`);
      } finally {
        setIsRedirectingToPayment(false);
      }
    },
    onError: (err: AxiosError<{ message: string }>) => {
      if (err.status === 401) return;
      const errMes =
        err?.response?.data?.message ?? tc("somethingWentWrong");
      toast.error(errMes);
    },
  });

  const onSubmit: SubmitHandler<CreateOrderInput> = async (data) => {
    if (data.payment_method === "installment") {
      const err =
        downPayment < minDown || downPayment >= orderTotal
          ? t("invalidDownPayment", { percent: installmentConfig?.min_down_percent ?? 30 })
          : !proof
            ? t("proofRequired")
            : proof.size > MAX_PROOF_MB * 1024 * 1024
              ? t("proofTooLarge", { mb: MAX_PROOF_MB })
              : undefined;
      setInstError(err);
      if (err) return;
    }
    createOrder(data);
  };

  return (
    <>
    <Box
      flex={1}
      w={{ base: "full", lg: "880px" }}
      minW={{ base: "0", lg: "420px" }}
      maxW={{ base: "720px", lg: "none" }}
      mx={{ base: "auto", lg: "0" }}
    >
      {isCreatingOrder && (
        <Center position={"fixed"} inset={0} zIndex={"10"} bg={"black/20"}>
          <Spinner size={"xl"} />
        </Center>
      )}
      {isRedirectingToPayment && (
        <Center
          position={"fixed"}
          inset={0}
          zIndex={"10"}
          bg={"black/20"}
          flexDirection={"column"}
          gap={"16px"}
        >
          <Spinner size={"xl"} />
          <Text>{tc("redirectingToPayment")}</Text>
        </Center>
      )}
      <CheckoutSteps step={paymentMethod ? 3 : 2} />
      <form id="checkoutForm" onSubmit={handleSubmit(onSubmit)}>
        <VStack gap={{ base: "20px", lg: "32px", xl: "80px" }} align={"stretch"}>
          {/* order type */}
          <GroupContainer flat>
            <RadioCard.Root
              value={orderType}
              onValueChange={(e) => {
                setValue("type", e.value as CreateOrderInput["type"]);
              }}
              dir={dir}
            >
              <RadioCard.Label dir={dir} gap="8px">
                <Heading fontSize={{ base: "16px", lg: "24px" }} fontWeight={"extrabold"}>
                  <Box as="span" hideBelow="lg">{t("orderType")}</Box>
                  <Box as="span" hideFrom="lg">{tm("receivingMethod")}</Box>
                </Heading>
                {!!errors?.type?.message && (
                  <Text mt="6px" color="red">
                    {t(errors?.type?.message ?? "")}
                  </Text>
                )}
              </RadioCard.Label>
              <HStack
                align="stretch"
                gapX={"40px"}
                gapY={{ base: "10px", lg: "24px" }}
                flexWrap={"wrap"}
              >
                <RadioCard.Item
                  value="delivery"
                  minW={{ base: "0", lg: "200px" }}
                  w={{ base: "full", lg: "calc((100% - 40px) / 2)" }}
                  flex={"auto"}
                  rounded={{ base: "16px", lg: "24px" }}
                  dir={dir}
                  {...mRadioItem}
                >
                  <RadioCard.ItemHiddenInput />
                  <RadioCard.ItemControl>
                    <RadioCard.ItemContent>
                      <MobileRadioVisual kind="delivery">
                        <RadioCard.ItemText fontWeight={"bold"}>
                          {t("delivery")}
                        </RadioCard.ItemText>
                      </MobileRadioVisual>
                    </RadioCard.ItemContent>
                    <RadioCard.ItemIndicator />
                  </RadioCard.ItemControl>
                </RadioCard.Item>
                <RadioCard.Item
                  value="basra"
                  minW={{ base: "0", lg: "200px" }}
                  w={{ base: "full", lg: "calc((100% - 40px) / 2)" }}
                  flex={"auto"}
                  rounded={{ base: "16px", lg: "24px" }}
                  dir={dir}
                  {...mRadioItem}
                >
                  <RadioCard.ItemHiddenInput />
                  <RadioCard.ItemControl>
                    <RadioCard.ItemContent>
                      <MobileRadioVisual kind="basra">
                        <RadioCard.ItemText fontWeight={"bold"}>
                          {t("branchPickup")}
                        </RadioCard.ItemText>
                      </MobileRadioVisual>
                    </RadioCard.ItemContent>
                    <RadioCard.ItemIndicator />
                  </RadioCard.ItemControl>
                </RadioCard.Item>
              </HStack>
            </RadioCard.Root>
          </GroupContainer>
          {/* personal information */}
          <GroupContainer>
            <Heading fontSize={{ lgDown: "16px" }}>{t("personalInformation")}</Heading>
            {!isLogged && (
              <Text fontSize={"14px"} color={"gray-2"}>
                {t("haveAnAccount")}{" "}
                <Link
                  href="#"
                  onClick={(e) => {
                    e.preventDefault();
                    authDialog.setOpen(true);
                  }}
                  style={{
                    color: "var(--chakra-colors-primary)",
                    fontWeight: 700,
                  }}
                >
                  {t("logIn")}
                </Link>
              </Text>
            )}
            <HStack
              gap={{ base: "14px", lg: "26px", xl: "40px" }}
              align={{ base: "stretch", lg: "start" }}
              flexDirection={{ base: "column", lg: "row" }}
            >
              <Input
                label={t("fullName")}
                placeholder={t("enterYourFullName")}
                startElement={<FaRegUserCircle />}
                register={register("customer_name")}
                err={!!errors?.customer_name?.message}
                errMes={
                  !!errors?.customer_name?.message
                    ? t(errors?.customer_name?.message)
                    : ""
                }
                h={"auto"}
                p="16px"
              />
              <Input
                label={t("phoneNumber")}
                placeholder={t("phoneNumberPlaceholder")}
                startElement={<FaPhoneAlt />}
                register={register("customer_phone")}
                err={!!errors?.customer_phone?.message}
                errMes={
                  !!errors.customer_phone?.message
                    ? t(errors?.customer_phone?.message)
                    : ""
                }
                h="auto"
                p="16px"
              />
            </HStack>
            <HStack
              gap={{ base: "14px", lg: "26px", xl: "40px" }}
              align={{ base: "stretch", lg: "start" }}
              flexDirection={{ base: "column", lg: "row" }}
            >
              <Input
                label={t("emailOptional")}
                placeholder={t("emailPlaceholder")}
                startElement={<MdOutlineMail />}
                register={register("customer_email")}
                err={!!errors?.customer_email?.message}
                errMes={
                  !!errors.customer_email?.message
                    ? t(errors?.customer_email?.message)
                    : ""
                }
                h="auto"
                p="16px"
              />
            </HStack>
            {!isLogged && (
              <VStack align={"stretch"} gap={"12px"}>
                <Checkbox.Root
                  checked={!!createAccount}
                  onCheckedChange={(e) =>
                    setValue("create_account", !!e.checked)
                  }
                >
                  <Checkbox.HiddenInput />
                  <Checkbox.Control />
                  <Checkbox.Label>{t("createAccountWithOrder")}</Checkbox.Label>
                </Checkbox.Root>
                {createAccount && (
                  <Input
                    label={t("password")}
                    placeholder={t("passwordPlaceholder")}
                    startElement={<FaLock />}
                    type="password"
                    register={register("password")}
                    err={!!errors?.password?.message}
                    errMes={
                      !!errors.password?.message
                        ? t(errors?.password?.message)
                        : ""
                    }
                    h="auto"
                    p="16px"
                  />
                )}
              </VStack>
            )}
            <HStack
              gap={{ base: "14px", lg: "26px", xl: "40px" }}
              align={{ base: "stretch", lg: "start" }}
              flexDirection={{ base: "column", lg: "row" }}
            >
              {orderType !== "basra" && !!addresses?.length && (
                <MobileAddressCards
                  addresses={addresses}
                  governorateId={governorateId}
                  onPick={(a) => {
                    setValue("governorate_id", String(a.governorate?.id ?? ""), { shouldValidate: true });
                    setValue("shipping_address", a.address, { shouldValidate: true });
                  }}
                  onNew={() => {
                    setValue("shipping_address", "");
                    document.querySelector<HTMLTextAreaElement>('textarea[name="shipping_address"]')?.focus();
                  }}
                />
              )}
              {orderType === "basra" ? (
                /* branch pickup */
                <DropSelectList
                  label={t("branch")}
                  placeholder={t("selectBranch")}
                  isLoading={branchesIsLoading}
                  control={control}
                  list={
                    branchesData?.map((e) => ({
                      label: e?.name,
                      value: String(e?.id),
                    })) || []
                  }
                  name="branch_id"
                  err={!!errors?.branch_id?.message}
                  errMes={
                    !!errors.branch_id?.message
                      ? t(errors?.branch_id?.message)
                      : ""
                  }
                  triggerProps={{
                    bg: "#F9FAFB",
                    h: "auto",
                    p: "16px",
                    rounded: "16px",
                  }}
                />
              ) : (
                /* governorate */
                <DropSelectList
                  label={t("governorate")}
                  placeholder={t("selectGovernorate")}
                  isLoading={governorateIsLoading}
                  control={control}
                  list={
                    governorateData?.map((e) => ({
                      label: e?.name,
                      value: String(e?.id),
                    })) || []
                  }
                  name="governorate_id"
                  err={!!errors?.governorate_id?.message}
                  errMes={
                    !!errors.governorate_id?.message
                      ? t(errors?.governorate_id?.message)
                      : ""
                  }
                  triggerProps={{
                    bg: "#F9FAFB",
                    h: "auto",
                    p: "16px",
                    rounded: "16px",
                  }}
                />
              )}
            </HStack>
            <HStack
              gap={{ base: "14px", lg: "26px", xl: "40px" }}
              align={"start"}
              flexWrap={"wrap"}
            >
              {/* address input */}
              {orderType !== "basra" && (
                <Textarea
                  register={register("shipping_address")}
                  label={t("fullAddress")}
                  placeholder={t("fullAddressPlaceholder")}
                  err={!!errors?.shipping_address?.message}
                  errMes={
                    !!errors?.shipping_address?.message
                      ? t(errors?.shipping_address?.message)
                      : ""
                  }
                  containerProps={{
                    w: { base: "full", lg: "calc((100% - 40px) / 2)" },
                    minW: { base: "0", lg: "220px" },
                    flex: { base: "auto", lg: 1 },
                  }}
                />
              )}
              <Textarea
                register={register("notes")}
                label={t("notes")}
                placeholder={t("notesPlaceholder")}
                err={!!errors?.notes?.message}
                errMes={
                  !!errors?.notes?.message ? t(errors?.notes?.message) : ""
                }
                containerProps={{
                  w: { base: "full", lg: "calc((100% - 40px) / 2)" },
                  minW: { base: "0", lg: "200px" },
                  flex: { base: "auto", lg: 1 },
                }}
              />
            </HStack>
          </GroupContainer>
          {/* shipping details */}
          {orderType !== "basra" && (
            <GroupContainer>
              {watch("governorate_id") ? (
                // if governorate selected
                <VStack gap={{ base: "16px", lg: "40px" }} align={"stretch"}>
                  <Box>
                    <Heading fontSize={{ base: "16px", lg: "24px" }} fontWeight={"extrabold"}>
                      <Icon color={"primary"} size={"xl"} me={"8px"}>
                        <MdOutlineLocalShipping />
                      </Icon>
                      {t("deliveryService")}
                    </Heading>
                    <Text mt={"8px"} fontSize={"14px"} color={"gray-2"}>
                      {t("deliveryDescription")}
                    </Text>
                  </Box>
                  <VStack gap={"16px"} align={"stretch"}>
                    {/* estimated delivery */}
                    <HStack
                      justify={"space-between"}
                      bg={"#F9FAFB"}
                      p={"16px"}
                      rounded={"12px"}
                      border={"1px solid #D1D5DC"}
                    >
                      <Text color={"gray-2"}>{t("estimatedDeliveryTime")}</Text>
                      <Text>
                        {governorateData?.find(
                          (e) => e.id === +(watch("governorate_id") ?? 0),
                        )?.delivery_days || DEFAULT_DELIVERY_DAYS}{" "}
                        {t("businessDays")}
                      </Text>
                    </HStack>
                    {/* shipping fee */}
                    <HStack
                      justify={"space-between"}
                      bg={"#F9FAFB"}
                      p={"16px"}
                      rounded={"12px"}
                      border={"1px solid #D1D5DC"}
                    >
                      <Text color={"gray-2"}>{t("deliveryFee")}</Text>
                      <Text fontWeight={"bold"} color={"primary"}>
                        {(governorateData?.find(
                          // eslint-disable-next-line react-hooks/incompatible-library
                          (e) => e.id === +(watch("governorate_id") ?? 0),
                        )?.shipping_fee ?? 0) < 1 ? (
                          t("freeDelivery")
                        ) : (
                          <>
                            {
                              governorateData?.find(
                                (e) => e.id === +(watch("governorate_id") ?? 0),
                              )?.shipping_fee?.toLocaleString("en-US")
                            }{" "}
                            <CurrencySymbol />
                          </>
                        )}
                      </Text>
                    </HStack>
                  </VStack>
                </VStack>
              ) : (
                // if no selected governorate
                <VStack>
                  <Icon color={"#4A5565"} size={"2xl"}>
                    <LuMapPin />
                  </Icon>
                  <Text color={"#99A1AF"}>
                    {t("selectYourAddressToShowTheAvailableServices")}
                  </Text>
                </VStack>
              )}
            </GroupContainer>
          )}
          {/* payment methods */}
          <GroupContainer flat>
            <RadioCard.Root
              onValueChange={(e) => {
                setValue(
                  "payment_method",
                  e.value as CreateOrderInput["payment_method"],
                );
              }}
              dir={dir}
            >
              <RadioCard.Label dir={dir} gap="8px">
                <Heading mb={{ base: "4px", lg: "40px" }} fontSize={{ base: "16px", lg: "24px" }} fontWeight={"extrabold"}>
                  {t("paymentMethod")}
                </Heading>
                {!!errors?.payment_method?.message && (
                  <Text mt="6px" color="red">
                    {t(errors?.payment_method?.message ?? "")}
                  </Text>
                )}
              </RadioCard.Label>
              <HStack
                align="stretch"
                gapX={"40px"}
                gapY={{ base: "10px", lg: "24px" }}
                flexWrap={"wrap"}
              >
                {paymentMethodsIsLoading &&
                  Array.from({ length: 4 }).map((e, i) => (
                    <Skeleton
                      key={i}
                      minW={"200px"}
                      w={"calc((100% - 40px) / 2)"}
                      h="56px"
                      rounded="24px"
                    />
                  ))}
                {!paymentMethods?.length && (
                  <Heading textAlign={"center"}>
                    {t("noPaymentMethodsAvailable")}
                  </Heading>
                )}
                {paymentMethods?.map((item) => (
                  <RadioCard.Item
                    key={item.id}
                    value={item.name}
                    minW={{ base: "0", lg: "200px" }}
                    w={{ base: "full", lg: "calc((100% - 40px) / 2)" }}
                    // maxW={"calc((100% - 40px) / 2)"}
                    flex={"auto"}
                    rounded={{ base: "16px", lg: "24px" }}
                    dir={dir}
                    {...mRadioItem}
                  >
                    <RadioCard.ItemHiddenInput />
                    <RadioCard.ItemControl>
                      <RadioCard.ItemContent>
                        <MobileRadioVisual kind={item.driver} fallback={item.display_name} months={installmentConfig?.months} />
                        <HStack gap="12px" hideBelow="lg">
                          <Center
                            minW={"48px"}
                            h={"48px"}
                            bg={"primary"}
                            rounded={"12px"}
                            color={"white"}
                          >
                            <Icon size={"lg"}>
                              <FaMoneyBills />
                            </Icon>
                          </Center>
                          <Box>
                            <RadioCard.ItemText fontWeight={"bold"}>
                              {label(tl, item.driver, item.display_name)}
                            </RadioCard.ItemText>
                            {/* <RadioCard.ItemDescription
                              fontSize={"12px"}
                              color={"gray-2"}
                            >
                              {t(item.description)}
                            </RadioCard.ItemDescription> */}
                          </Box>
                        </HStack>
                      </RadioCard.ItemContent>
                      <RadioCard.ItemIndicator />
                    </RadioCard.ItemControl>
                  </RadioCard.Item>
                ))}
                {bankGateway && installmentConfig?.enabled && (
                  <RadioCard.Item
                    value="installment"
                    minW={{ base: "0", lg: "200px" }}
                    w={{ base: "full", lg: "calc((100% - 40px) / 2)" }}
                    flex={"auto"}
                    rounded={{ base: "16px", lg: "24px" }}
                    dir={dir}
                    data-testid="pay-installment"
                    {...mRadioItem}
                  >
                    <RadioCard.ItemHiddenInput />
                    <RadioCard.ItemControl>
                      <RadioCard.ItemContent>
                        <MobileRadioVisual kind="installment" months={installmentConfig?.months} />
                        <HStack gap="12px" hideBelow="lg">
                          <Center minW={"48px"} h={"48px"} bg={"primary"} rounded={"12px"} color={"white"}>
                            <Icon size={"lg"}><FaMoneyBills /></Icon>
                          </Center>
                          <Box>
                            <RadioCard.ItemText fontWeight={"bold"}>{t("payInInstallments")}</RadioCard.ItemText>
                            <RadioCard.ItemDescription fontSize={"12px"} color={"gray-2"}>
                              {t("installmentsDescription")}
                            </RadioCard.ItemDescription>
                          </Box>
                        </HStack>
                      </RadioCard.ItemContent>
                      <RadioCard.ItemIndicator />
                    </RadioCard.ItemControl>
                  </RadioCard.Item>
                )}
              </HStack>
            </RadioCard.Root>

            <HStack hideBelow="lg"></HStack>
          </GroupContainer>
          {isInstallment && installmentConfig?.enabled && (
            <InstallmentSection
              config={installmentConfig}
              total={orderTotal}
              downPayment={downPayment}
              setDownPayment={setDownPayment}
              months={months}
              setMonths={setMonths}
              proof={proof}
              setProof={setProof}
              bank={bankGateway?.bank_details}
              error={instError}
            />
          )}
          <MobileOrderSummary shippingFee={shippingFee} total={orderTotal} />
        </VStack>
      </form>
      <MobileCheckoutBar total={orderTotal} busy={isCreatingOrder || isRedirectingToPayment} />
    </Box>
    {/* audit H-07: the summary shows the delivery fee and the real total before confirming */}
    <CheckoutSummary shippingFee={shippingFee} total={orderTotal} />
    </>
  );
}

// desktop: bordered box. mobile: white card, or no frame at all (`flat`) when it only holds radio cards
const GroupContainer = ({ children, flat }: { children: React.ReactNode; flat?: boolean }) => (
  <VStack
    gap={{ base: "12px", xl: "24px" }}
    align={"stretch"}
    p={{ base: flat ? "0" : "16px", lg: "32px" }}
    rounded={{ base: "18px", lg: "16px" }}
    border={{ base: flat ? "none" : "1px solid #E7E7EA", lg: "1px solid #E5E7EB" }}
    bg={{ base: flat ? "transparent" : "white", lg: "transparent" }}
  >
    {children}
  </VStack>
);
