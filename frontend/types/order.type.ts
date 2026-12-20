import { IBranch } from "./branch.type";
import { IGovernorate } from "./governorate.type";
import { IBankDetails } from "./paymentMethod.type";

export interface IOrder {
    id: number;
    reference: string;
    is_guest?: boolean;
    customer_id?: number | null;
    type: "delivery" | "basra";
    status: string;
    payment_method: string;
    payment_status: string;
    subtotal: number;
    discount: number;
    shipping_fee: number;
    installation_fee: number;
    // redesign 2026-12: single-use coupon issued for the next order
    next_order_coupon?: { code: string; discount_percent: number; expires_at: string } | null;
    total: number;
    down_payment?: number | null;
    installment_months?: number | null;
    installment_amount?: number | null;
    payment_proof_url?: string | null;
    bank_details?: IBankDetails | null;
    customer_name: string;
    customer_phone: string;
    customer_email: string;
    shipping_address: string;
    cancellation_reason: string | null;
    tracking_number: string | null;
    shipping_company?: string | null;
    placed_at: Date | string;
    governorate: IGovernorate | null;
    branch: IBranch | null;
    items: Item[];
}

export interface Item {
    id: number;
    product_id: number;
    product_name: string;
    product_sku: string;
    quantity: number;
    unit_price: number;
    total: number;
    reviewed?: boolean;
    image?: string | null;
}
