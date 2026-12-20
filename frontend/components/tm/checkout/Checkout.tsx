"use client";
import { useEffect, useState } from "react";
import { useMutation, useQuery } from "@tanstack/react-query";
import { AxiosError } from "axios";
import toast from "react-hot-toast";
import { useLocale, useTranslations } from "next-intl";
import { Link, useRouter } from "@/i18n/navigation";
import axiosInstance from "@/utils/axiosInstance";
import { createOrderSchema } from "@/Schemas/createOrderSchemas";
import { label } from "@/helpers/label";
import { useCartContext } from "@/providers/CartProvider";
import { useAuthContext } from "@/providers/AuthProvider";
import { useSettings } from "@/providers/SettingsProvider";
import { readLocal, useLocalStore } from "@/hooks/useLocalStore";
import type { IAddress, IBranch, IGovernorate, IOrder, IPayment, IPaymentMethod, IProduct, IReservation, IService } from "@/types";
import { useTm } from "../TmProvider";
import { Ico, imageOf, sizeOf, useMoney } from "../ui";
import { ReminderOpt } from "./Reminders";
import { ALIGNMENT, baghdad, ELECTRICAL, EXTRA_KEY, findService, OfferCard, type OrderExtra } from "./shared";

interface IInstallmentConfig {
  enabled: boolean;
  min_down_percent: number;
  months: number[];
}
const MAX_PROOF_MB = 5;

type Addon = { kind: "set"; id: number; prev: number } | { kind: "gauge"; id: number } | { kind: "service"; id: number };
/** Everything the customer typed; kept on the device so editing the cart or a reload never loses it (spec p.4). */
type Draft = {
  type?: "delivery" | "basra";
  customer_name?: string;
  customer_phone?: string;
  governorate_id?: string;
  shipping_address?: string;
  branch_id?: string;
  day?: string;
  time?: string;
  payment_method?: string;
  addon?: Addon | null;
  /** cart signature the offer was declined for: a changed cart shows it again (prototype) */
  skipOffer?: string | false;
};
const EMPTY: Draft = {};

const dayFromNow = (n: number) => {
  const d = new Date();
  d.setDate(d.getDate() + n);
  return [d.getFullYear(), String(d.getMonth() + 1).padStart(2, "0"), String(d.getDate()).padStart(2, "0")].join("-");
};

const Field = ({ label, error, children }: { label: string; error?: string; children: React.ReactNode }) => (
  <label>
    {label}
    {children}
    {error && (
      <small role="alert" className="tm-err">
        {error}
      </small>
    )}
  </label>
);

export default function Checkout() {
  const t = useTranslations("tm.checkout");
  const te = useTranslations("cartAndPayment");
  const tl = useTranslations("labels");
  const tc = useTranslations();
  const locale = useLocale();
  const money = useMoney();
  const router = useRouter();
  const settings = useSettings();
  const { open, coupon, setCoupon, welcome } = useTm();
  const { customer, isLogged, authDialog } = useAuthContext();
  const { cart, cartIsLoading, appliedOffer, applyOffer, removeOffer, applyOfferError, refetchCart, addItem, addOrUpdateItem, removeItem, isAdding, isUpdating, isRemoving } =
    useCartContext();
  const [d, setD] = useLocalStore<Draft>("tm_checkout_draft", EMPTY);
  // merge into the stored draft, not this render's copy: browser autofill changes several fields in one tick
  const set = (patch: Draft) => setD({ ...readLocal<Draft>("tm_checkout_draft", EMPTY), ...patch });
  const [, setExtra] = useLocalStore<OrderExtra>(EXTRA_KEY, null);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [code, setCode] = useState<string | null>(null);
  const [downPayment, setDownPayment] = useState(0);
  const [monthsState, setMonths] = useState(0);
  const [proof, setProof] = useState<File | null>(null);
  const [instError, setInstError] = useState<string>();
  const [finishing, setFinishing] = useState(false);
  const [minDay] = useState(() => dayFromNow(1));

  const branch = d.type === "basra";
  const name = d.customer_name ?? customer?.name ?? "";
  const phone = d.customer_phone ?? customer?.phone ?? "";
  const day = d.day && d.day >= minDay ? d.day : minDay;

  const { data: governorates } = useQuery({
    queryKey: ["governorate"],
    queryFn: async () => (await axiosInstance<{ data: IGovernorate[] }>("governorates")).data.data,
  });
  const { data: gateways } = useQuery({
    queryKey: ["payment-gateways-full"],
    queryFn: async () => (await axiosInstance<{ data: IPaymentMethod[]; installments?: IInstallmentConfig }>("payment-gateways")).data,
  });
  const { data: addresses } = useQuery({
    queryKey: ["checkout-addresses"],
    enabled: isLogged,
    queryFn: async () => (await axiosInstance<{ data: IAddress[] }>("addresses")).data.data,
  });
  const { data: branches } = useQuery({
    queryKey: ["branches"],
    queryFn: async () => (await axiosInstance<{ data: IBranch[] }>("branches")).data.data,
  });
  const { data: services } = useQuery({
    queryKey: ["services"],
    enabled: branch,
    queryFn: async () => (await axiosInstance<{ data: IService[] }>("services")).data.data,
  });
  const branchId = d.branch_id ?? String((branches?.find((b) => b.is_main) ?? branches?.[0])?.id ?? "");
  const { data: slots, isFetching: slotsLoading } = useQuery({
    queryKey: ["slots", branchId, day],
    enabled: branch && !!branchId,
    queryFn: async () =>
      (await axiosInstance<{ data: { time: string; available: boolean }[] }>(`bookings/branch/${branchId}/slots`, { params: { date: day } })).data.data
        .filter((s) => s.available)
        .map((s) => s.time),
  });
  const time = slots?.includes(d.time ?? "") ? d.time : slots?.[0];

  const methods = gateways?.data;
  const installmentConfig = gateways?.installments;
  const bankGateway = methods?.find((m) => m.driver === "bank_transfer");
  const canInstall = !!bankGateway && !!installmentConfig?.enabled;
  const pay =
    d.payment_method && (methods?.some((m) => m.name === d.payment_method) || (d.payment_method === "installment" && canInstall))
      ? d.payment_method
      : methods?.[0]?.name;
  const isInstallment = pay === "installment";
  const months = monthsState || installmentConfig?.months?.[0] || 6;

  // money: shipping and fitting are never charged together (spec p.4)
  const gov = governorates?.find((g) => g.id === +(d.governorate_id ?? 0));
  const tyreLines = cart.items.filter((i) => i.product.type === "tire");
  const tyres = tyreLines.reduce((n, i) => n + i.quantity, 0);
  const fitFee = settings?.installation_fee_per_tire ?? 0;
  const fitFor = (n: number) => (branch && n > 0 && n < 4 ? n * fitFee : 0);
  const off = appliedOffer?.discount ?? 0;
  const ship = branch ? 0 : gov?.shipping_fee;
  const totalWith = (extraTyres = 0, extraAmount = 0) => Math.max(0, cart.subtotal - off) + (ship ?? 0) + extraAmount + fitFor(tyres + extraTyres);
  const fit = fitFor(tyres);
  const total = totalWith();
  const minDown = Math.ceil((total * (installmentConfig?.min_down_percent ?? 30)) / 100);
  const down = downPayment || minDown;

  // a code that depends on the governorate is checked again as soon as one is picked
  const offerCode = appliedOffer?.offer.code;
  useEffect(() => {
    if (offerCode && !branch && gov?.id) applyOffer({ code: offerCode, governorateId: gov.id });
  }, [offerCode, branch, gov?.id, applyOffer]);

  // ── the one optional add-on (spec p.5) ──
  const cartBusy = isAdding || isUpdating || isRemoving;
  const gauge = settings?.addon_product;
  const inCart = (id: number) => cart.items.some((i) => i.product_id === id);
  const lineOf = (id: number) => cart.items.find((i) => i.product_id === id);
  const service = branch
    ? tyreLines.length
      ? findService(services, ALIGNMENT)
      : cart.items.length && cart.items.every((i) => i.product.type === "battery")
        ? findService(services, ELECTRICAL)
        : undefined
    : undefined;
  // an accepted add-on only counts while the cart still shows it
  const addon =
    d.addon &&
    ((d.addon.kind === "set" && lineOf(d.addon.id)?.quantity === 4) ||
      (d.addon.kind === "gauge" && inCart(d.addon.id)) ||
      (d.addon.kind === "service" && service?.id === d.addon.id))
      ? d.addon
      : null;
  const single = tyreLines.length === 1 ? tyreLines[0] : undefined;
  const sig = cart.items.map((i) => `${i.product_id}:${i.quantity}`).join();
  const skipped = d.skipOffer === sig;
  const suggestion: Addon | null = service
    ? { kind: "service", id: service.id }
    : gauge && inCart(gauge.id)
      ? null // the gauge is already in the cart: nothing more is offered on delivery (prototype)
      : single && tyres <= 2 && single.product.stock >= 4
      ? { kind: "set", id: single.product_id, prev: single.quantity }
      : gauge && tyreLines.length && gauge.stock > 0 && gauge.price > 0 && !inCart(gauge.id)
        ? { kind: "gauge", id: gauge.id }
        : null;
  const shown = addon ?? (skipped ? null : suggestion);

  const accept = (a: Addon) => {
    if (a.kind === "set") addOrUpdateItem(lineOf(a.id)!.product, 4);
    if (a.kind === "gauge") addItem({ id: a.id } as IProduct);
    set({ addon: a });
  };
  const undo = (a: Addon) => {
    const line = lineOf(a.id);
    if (a.kind === "set" && line) addOrUpdateItem(line.product, a.prev);
    if (a.kind === "gauge") removeItem(a.id);
    set({ addon: null });
  };

  const offerCard = () => {
    if (!shown) return null;
    const added = !!addon;
    const common = {
      tag: t("offer.optional"),
      added,
      busy: cartBusy,
      note: ship === undefined ? t("beforeShipping") : undefined,
      onAction: () => accept(shown),
      onRemove: () => undo(shown),
      onPass: () => set({ skipOffer: sig }),
    };
    if (shown.kind === "service" && service) {
      return (
        <OfferCard
          {...common}
          title={service.name}
          sub={t(tyreLines.length ? "offer.alignSub" : "offer.electricSub")}
          // eslint-disable-next-line @next/next/no-img-element
          img={service.image_url ? <img src={service.image_url} alt="" /> : <Ico k="wheel" />}
          price={
            <>
              <b>{money(service.price)}</b> <small>{t("offer.payAtBranch")}</small>
            </>
          }
          before={money(total)}
          after={money(total + service.price)}
          action={t("offer.add")}
        />
      );
    }
    if (shown.kind === "set") {
      const line = lineOf(shown.id);
      if (!line) return null;
      const n = 4 - shown.prev;
      return (
        <OfferCard
          {...common}
          title={added ? line.product.name : t("offer.setTitle")}
          sub={
            <>
              {line.product.name}
              {sizeOf(line.product) && (
                <>
                  {" · "}
                  <bdi dir="ltr">{sizeOf(line.product)}</bdi>
                </>
              )}
            </>
          }
          // eslint-disable-next-line @next/next/no-img-element
          img={<img src={imageOf(line.product)} alt="" />}
          price={
            added ? (
              `${n} × ${money(line.unit_price)}`
            ) : (
              <>
                <b>{money(line.unit_price * n)}</b>{" "}
                <small>
                  ({n} × {money(line.unit_price)})
                </small>
              </>
            )
          }
          before={money(added ? totalWith(-n, -n * line.unit_price) : total)}
          after={money(added ? total : totalWith(n, n * line.unit_price))}
          action={t("offer.addSame", { n })}
        />
      );
    }
    if (shown.kind === "gauge" && gauge) {
      // shortcut: a percent coupon is not re-estimated for the add-on preview; the summary shows the real figure once added
      return (
        <OfferCard
          {...common}
          title={gauge.name}
          sub={t("offer.gaugeSub")}
          // eslint-disable-next-line @next/next/no-img-element
          img={gauge.image ? <img src={gauge.image} alt="" /> : <Ico k="wheel" />}
          price={added ? `1 × ${money(gauge.price)}` : <b>{money(gauge.price)}</b>}
          before={money(added ? total - gauge.price : total)}
          after={money(added ? total : total + gauge.price)}
          action={t("offer.add")}
        />
      );
    }
    return null;
  };

  // ── coupon (inside the summary) ──
  const active = !!appliedOffer;
  const applyCoupon = () => {
    if (active) {
      removeOffer();
      setCoupon(null);
      setCode("");
      return;
    }
    const c = (code ?? coupon ?? "").trim().toUpperCase();
    if (!c) return;
    setCoupon(c);
    applyOffer({ code: c, governorateId: branch ? undefined : gov?.id, silent: true });
  };

  const { mutate: createOrder, isPending } = useMutation({
    mutationFn: async () => {
      const body: Record<string, unknown> = {
        type: branch ? "basra" : "delivery",
        payment_method: pay,
        customer_name: name.trim(),
        customer_phone: phone.trim(),
        locale,
        offer_code: appliedOffer?.offer.code,
        ...(branch
          ? { branch_id: +branchId, booking_at: baghdad(day, time!) }
          : { governorate_id: gov?.id, shipping_address: d.shipping_address?.trim() }),
      };
      let payload: unknown = body;
      if (isInstallment) {
        const fd = new FormData();
        Object.entries({ ...body, down_payment: down, installment_months: months })
          .filter(([, v]) => v !== undefined && v !== null)
          .forEach(([k, v]) => fd.append(k, String(v)));
        if (proof) fd.append("payment_proof", proof);
        payload = fd;
      }
      return (await axiosInstance.post<{ message: string; data: IOrder }>("orders", payload)).data;
    },
    onSuccess: async (res) => {
      setFinishing(true);
      toast.success(res.message);
      const order = res.data;
      const extra: NonNullable<OrderExtra> = { id: order.id, reference: order.reference, booking_at: branch ? baghdad(day, time!) : undefined };
      // the accepted branch service is a booking linked to this order, at the same visit
      if (branch && addon?.kind === "service" && service) {
        try {
          const { data: b } = await axiosInstance.post<{ data: IReservation }>("bookings", {
            branch_id: +branchId,
            service_id: service.id,
            order_id: order.id,
            scheduled_at: extra.booking_at,
            customer_name: name.trim(),
            customer_phone: phone.trim(),
            locale,
          });
          extra.service = { id: service.id, name: service.name, price: service.price, booking_id: b.data.id };
        } catch (e) {
          toast.error(t("serviceNotBooked", { reason: (e as AxiosError<{ message?: string }>).response?.data?.message ?? "" }));
        }
      }
      setExtra(extra);
      setCoupon(null);
      setD(null);
      refetchCart(); // the order emptied the server cart
      try {
        const payment = (await axiosInstance.get<{ data: IPayment }>(`orders/${order.id}/payment`)).data.data;
        if (payment.gateway.driver === "paymob" && payment.redirect_url) {
          window.location.assign(payment.redirect_url);
          return;
        }
      } catch {
        // no payment record (e.g. cash): go straight to the confirmation
      }
      router.push(`/checkout/confirm/${order.id}`);
    },
    onError: (err: AxiosError<{ message: string }>) => {
      if (err.status === 401) return;
      toast.error(err?.response?.data?.message ?? tc("somethingWentWrong"));
    },
  });

  const submit = (e: React.FormEvent) => {
    e.preventDefault();
    const parsed = createOrderSchema.safeParse({
      type: branch ? "basra" : "delivery",
      branch_id: branch ? branchId || undefined : undefined,
      governorate_id: d.governorate_id || undefined,
      shipping_address: d.shipping_address ?? "",
      payment_method: pay,
      customer_name: name,
      customer_phone: phone,
    });
    const errs: Record<string, string> = {};
    if (!parsed.success)
      for (const i of parsed.error.issues) {
        const k = String(i.path[0]);
        errs[k] ??= t.has(`errors.${i.message}`) ? t(`errors.${i.message}`) : te.has(i.message) ? te(i.message) : i.message;
      }
    if (branch && !time) errs.time = t("noSlots");
    setErrors(errs);
    if (Object.keys(errs).length) return void toast.error(Object.values(errs)[0]);
    if (isInstallment) {
      const err =
        down < minDown || down >= total
          ? te("invalidDownPayment", { percent: installmentConfig?.min_down_percent ?? 30 })
          : !proof
            ? te("proofRequired")
            : proof.size > MAX_PROOF_MB * 1024 * 1024
              ? te("proofTooLarge", { mb: MAX_PROOF_MB })
              : undefined;
      setInstError(err);
      if (err) return;
    }
    createOrder();
  };

  if (finishing || cartIsLoading)
    return (
      <div className="tm-flow tm-center" role="status">
        <p>{finishing ? t("finishing") : t("loading")}</p>
      </div>
    );
  if (!cart.items.length)
    return (
      <div className="tm-flow tm-center">
        <h2>{t("empty")}</h2>
        <Link className="b tm-go" href="/store" style={{ display: "inline-block" }}>
          {t("browse")}
        </Link>
      </div>
    );

  const bank = bankGateway?.bank_details;
  const bankRows = [
    [te("bankName"), bank?.bank_name],
    [te("accountName"), bank?.account_name],
    [te("accountNumber"), bank?.account_number],
    ["IBAN", bank?.iban],
  ].filter(([, v]) => v);
  const row = (key: string, val: React.ReactNode, c = "") => (
    <div className={`tm-row ${c}`}>
      <span>{key}</span>
      <b className="tm-price">{val}</b>
    </div>
  );
  const busy = isPending;
  // the prototype writes these figures in Arabic-Indic digits
  const num = (n: number) => n.toLocaleString(locale === "ar" ? "ar-EG" : "en-US");
  const onlyMethod = methods?.length === 1 && !canInstall ? methods[0] : undefined;

  return (
    <div className="tm-flow">
      <div className="tm-row" style={{ marginBottom: 18 }}>
        <h2 className="tm-title" style={{ margin: 0 }}>
          {isLogged && customer?.name ? t("titleFor", { name: customer.name }) : t("title")}
        </h2>
        {!isLogged && (
          <small>
            {t("haveAccount")}{" "}
            <button type="button" className="tm-drop" onClick={() => authDialog.setOpen(true)}>
              {t("login")}
            </button>
          </small>
        )}
      </div>
      <form className="tm-grid" onSubmit={submit} noValidate>
        <div className="tm-stack">
          <section className="tm-box tm-stack">
            <h3>
              <span className="tm-step">{t("n1")}</span>
              {t("yourDetails")}
            </h3>
            <div className="tm-pair tm-contact">
              <Field label={t("name")} error={errors.customer_name}>
                <input value={name} onChange={(e) => set({ customer_name: e.target.value })} autoComplete="name" placeholder={t("namePh")} />
              </Field>
              <Field label={t("phone")} error={errors.customer_phone}>
                <input
                  value={phone}
                  onChange={(e) => set({ customer_phone: e.target.value })}
                  type="tel"
                  dir="ltr"
                  inputMode="tel"
                  autoComplete="tel"
                  placeholder="07XXXXXXXXX"
                />
              </Field>
            </div>
          </section>

          <section className="tm-box tm-stack">
            <h3>
              <span className="tm-step">{t("n2")}</span>
              {t("method")}
            </h3>
            <div className="tm-pair">
              {(
                [
                  ["delivery", t("ship")],
                  ["basra", t(tyres ? "branchFit" : "branchPickup")],
                ] as const
              ).map(([k, l]) => (
                <button
                  key={k}
                  type="button"
                  aria-pressed={branch === (k === "basra")}
                  className={branch === (k === "basra") ? "tm-selected" : ""}
                  onClick={() => branch !== (k === "basra") && set({ type: k, skipOffer: false })}
                >
                  {l}
                </button>
              ))}
            </div>
            {branch ? (
              <>
                <Field label={t("branch")} error={errors.branch_id}>
                  <select value={branchId} onChange={(e) => set({ branch_id: e.target.value })}>
                    {branches?.map((b) => (
                      <option key={b.id} value={b.id}>
                        {b.name}
                      </option>
                    ))}
                  </select>
                </Field>
                <div className="tm-pair tm-time">
                  <Field label={t("day")}>
                    <input type="date" min={minDay} value={day} onChange={(e) => set({ day: e.target.value })} />
                  </Field>
                  <Field label={t("hour")} error={errors.time}>
                    <select value={time ?? ""} onChange={(e) => set({ time: e.target.value })} disabled={!slots?.length}>
                      {!slots?.length && <option value="">{slotsLoading ? t("loading") : t("noSlots")}</option>}
                      {slots?.map((s) => (
                        <option key={s}>{s}</option>
                      ))}
                    </select>
                  </Field>
                </div>
                <small>
                  {t("slotNote")} {tyres > 0 && fitFee > 0 && t("fitNote", { fee: locale === "ar" ? `${num(fitFee)} د.ع` : money(fitFee) })}
                </small>
              </>
            ) : (
              <>
                {!!addresses?.length && (
                  <Field label={t("saved")}>
                    <select
                      value=""
                      onChange={(e) => {
                        const a = addresses.find((x) => x.id === +e.target.value);
                        if (a) set({ governorate_id: String(a.governorate?.id ?? ""), shipping_address: a.address });
                      }}
                    >
                      <option value="">{t("savedPick")}</option>
                      {addresses.map((a) => (
                        <option key={a.id} value={a.id}>
                          {a.governorate?.name} · {a.address}
                        </option>
                      ))}
                    </select>
                  </Field>
                )}
                <Field label={t("governorate")} error={errors.governorate_id}>
                  <select value={d.governorate_id ?? ""} onChange={(e) => set({ governorate_id: e.target.value })}>
                    <option value="">{t("governoratePick")}</option>
                    {governorates?.map((g) => (
                      <option key={g.id} value={g.id}>
                        {g.name}
                      </option>
                    ))}
                  </select>
                </Field>
                <Field label={t("address")} error={errors.shipping_address}>
                  <input
                    value={d.shipping_address ?? ""}
                    onChange={(e) => set({ shipping_address: e.target.value })}
                    maxLength={255}
                    autoComplete="street-address"
                    placeholder={t("addressPh")}
                  />
                </Field>
                {gov && <small>{t("deliveryDays", { n: gov.delivery_days || 3 })}</small>}
              </>
            )}
          </section>

          {offerCard() ??
            (skipped && suggestion && (
              <div className="tm-row">
                <small>{t("offer.none")}</small>
                <button type="button" onClick={() => set({ skipOffer: false })}>
                  {t("offer.show")}
                </button>
              </div>
            ))}

          <div>
            <ReminderOpt phone={phone} />
          </div>
        </div>

        <section className="tm-box tm-stack">
          <div className="tm-row">
            <h3 className="tm-title">{t("summary")}</h3>
            <button type="button" className="tm-drop" onClick={() => open("cart")}>
              {t("editCart")}
            </button>
          </div>
          {cart.items.map((i) => (
            <div className="tm-item" key={i.id}>
              <span className="tm-img">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={imageOf(i.product)} alt="" />
              </span>
              <div>
                <b dir="auto">{i.product.name}</b>
                {sizeOf(i.product) && (
                  <>
                    <br />
                    <small dir="ltr">{sizeOf(i.product)}</small>
                  </>
                )}
                <br />
                <small>
                  {i.quantity} × {money(i.unit_price)}
                </small>
              </div>
              <b className="tm-price">
                {money(i.total)}
                {i.product_id === gauge?.id && addon?.kind !== "gauge" && (
                  <>
                    <br />
                    <button className="tm-drop" type="button" disabled={cartBusy} onClick={() => removeItem(i.product_id)}>
                      {t("removeGauge")}
                    </button>
                  </>
                )}
              </b>
            </div>
          ))}
          {addon?.kind === "service" && service && (
            <div className="tm-row">
              <span>
                {service.name} <small>{t("offer.payAtBranch")}</small>
              </span>
              <b className="tm-price">{money(service.price)}</b>
            </div>
          )}

          <div>
            <label htmlFor="tm-code">{t("coupon")}</label>
            <div style={{ display: "flex", gap: 8, alignItems: "end" }}>
              <input
                id="tm-code"
                dir="ltr"
                placeholder={welcome?.code ?? "MAX5"}
                readOnly={active}
                value={active ? appliedOffer.offer.code : (code ?? coupon ?? "")}
                onChange={(e) => setCode(e.target.value)}
                onKeyDown={(e) => {
                  if (e.key === "Enter") {
                    e.preventDefault();
                    applyCoupon();
                  }
                }}
              />
              <button type="button" className="tm-dark" onClick={applyCoupon}>
                {active ? t("couponRemove") : t("couponApply")}
              </button>
            </div>
            <small role="status" style={{ color: active ? "#166446" : applyOfferError ? "#a12918" : "#575757" }}>
              {active
                ? appliedOffer.offer.code === welcome?.code
                  ? t("couponAppliedWelcome", { percent: num(welcome.discount_percent) })
                  : t("couponApplied", { title: appliedOffer.offer.title })
                : applyOfferError ||
                  (welcome?.eligible ? t("couponHint", { code: welcome.code, percent: num(welcome.discount_percent) }) : t("couponHintNext"))}
            </small>
          </div>

          {row(t("subtotal"), money(cart.subtotal))}
          {row(t("discount") + (off ? ` · ${appliedOffer?.offer.code}` : ""), off ? `− ${money(off)}` : money(0), off ? "tm-ok" : "")}
          {row(t("shipping"), branch ? t("fromBranch") : ship === undefined ? t("pickGovernorate") : ship ? money(ship) : t("free"))}
          {branch && tyres > 0 && row(t("fitting"), fit ? money(fit) : t("free"))}
          {row(ship === undefined ? t("beforeShipping") : t("total"), money(total), "tm-sum")}

          {onlyMethod ? (
            row(t("payment"), onlyMethod.driver === "cod" ? t(branch ? "cashBranch" : "cashDelivery") : label(tl, onlyMethod.driver, onlyMethod.display_name))
          ) : (
            <div className="tm-stack" style={{ gap: 8 }}>
              <b>{t("payment")}</b>
              {errors.payment_method && (
                <small role="alert" className="tm-err">
                  {errors.payment_method}
                </small>
              )}
              {methods?.map((m) => (
                <button key={m.id} type="button" aria-pressed={pay === m.name} className={pay === m.name ? "tm-selected" : ""} onClick={() => set({ payment_method: m.name })}>
                  {m.driver === "cod" ? t(branch ? "cashBranch" : "cashDelivery") : label(tl, m.driver, m.display_name)}
                </button>
              ))}
              {canInstall && (
                <button
                  type="button"
                  data-testid="pay-installment"
                  aria-pressed={isInstallment}
                  className={isInstallment ? "tm-selected" : ""}
                  onClick={() => set({ payment_method: "installment" })}
                >
                  {te("payInInstallments")}
                </button>
              )}
              {methods && !methods.length && <small>{te("noPaymentMethodsAvailable")}</small>}
            </div>
          )}

          {isInstallment && installmentConfig && (
            <div className="tm-stack" data-testid="installment-plan" style={{ gap: 10 }}>
              <Field label={`${te("downPayment")} (${te("minDownPayment", { percent: installmentConfig.min_down_percent })}: ${money(minDown)})`}>
                <input
                  type="number"
                  dir="ltr"
                  data-testid="down-payment"
                  value={down || ""}
                  min={minDown}
                  max={Math.max(total - 1, minDown)}
                  onChange={(e) => setDownPayment(Number(e.target.value))}
                />
              </Field>
              <b>{te("numberOfMonths")}</b>
              <div className="tm-row" style={{ justifyContent: "start" }}>
                {installmentConfig.months.map((m) => (
                  <button key={m} type="button" aria-pressed={m === months} className={m === months ? "tm-selected" : ""} onClick={() => setMonths(m)}>
                    {m} {te("months")}
                  </button>
                ))}
              </div>
              {row(`${months} × ${te("monthly")}`, money(Math.round(Math.max(0, total - down) / months)))}
              <small>{te("transferDownPaymentTo", { amount: Math.round(down).toLocaleString("en-US") })}</small>
            </div>
          )}
          {(isInstallment || pay === bankGateway?.name) && (
            <div className="tm-bank" data-testid="bank-details">
              {bankRows.map(([l, v]) => (
                <div className="tm-row" key={l}>
                  <small>{l}</small>
                  <b dir="ltr">{v}</b>
                </div>
              ))}
              {!bank && <small>{te("bankDetailsUnavailable")}</small>}
              {!isInstallment && <small>{t("bankAfter")}</small>}
            </div>
          )}
          {isInstallment && (
            <label data-testid="down-payment-proof">
              {te("proofOfDownPayment")}
              <input type="file" data-testid="proof-input" accept="image/png,image/jpeg,application/pdf" onChange={(e) => setProof(e.target.files?.[0] ?? null)} />
              <small>JPG, PNG, PDF · max {MAX_PROOF_MB}MB</small>
              {instError && (
                <small role="alert" className="tm-err">
                  {instError}
                </small>
              )}
            </label>
          )}

          {!onlyMethod && row(t(isInstallment ? "dueInstallment" : pay === "cod" ? (branch ? "dueBranch" : "dueDelivery") : "dueNow"), money(isInstallment ? down : total))}
          <button className="tm-go" type="submit" disabled={busy}>
            {busy ? t("sending") : t("confirm")}
          </button>
          {pay === "paymob" && <small className="tm-center">{t("paymobNote")}</small>}
        </section>
      </form>
    </div>
  );
}
