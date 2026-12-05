export interface IBankDetails {
  bank_name?: string;
  account_name?: string;
  account_number?: string;
  iban?: string;
  swift?: string;
}

export interface IPaymentMethod {
  bank_details?: IBankDetails;
  id: number;
  name: string;
  display_name: string;
  driver: string;
  is_active: boolean;
}
