export interface IService {
    id: number;
    slug: string;
    name: string;
    description: string;
    icon: string;
    image_url: string;
    duration_minutes: number;
    price: number;
    // redesign 2026-12
    long_description?: string | null;
    video?: { url: string; poster: string | null } | null;
    faqs?: { question: string; answer: string }[];
}
