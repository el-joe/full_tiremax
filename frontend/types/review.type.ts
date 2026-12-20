export interface IReview {
    id: number;
    type: string;
    rating: number;
    comment: string;
    created_at: Date;
    customer: Customer;
    // redesign 2026-12: customer experiences (text, chat screenshot, photo, video)
    kind?: "text" | "chat" | "photo" | "video";
    media_url?: string | null;
    poster_url?: string | null;
    author_name?: string | null;
}

export interface Customer {
    id: number;
    name: string;
}
