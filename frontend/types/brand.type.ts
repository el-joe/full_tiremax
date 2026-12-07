export interface IBrand {
  id: number;
  slug: string;
  name: string;
  description: null;
  logo: string | null;
  card_banner?: string | null;
  country: string;
  is_active: boolean;
}
