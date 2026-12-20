<?php

namespace Database\Seeders;

use App\Models\WhatsappTemplate;
use Illuminate\Database\Seeder;

class WhatsappTemplateSeeder extends Seeder
{
    public function run(): void
    {
        $templates = [
            // ── Transactional ─────────────────────────────────────────────
            [
                'key' => 'order_confirmed',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'order_ref', 'total', 'items_count'],
                'en' => [
                    'subject' => 'Order Confirmed ✅',
                    'body' => "Hello {{customer_name}},\n\nYour order *{{order_ref}}* has been confirmed.\nTotal: *{{total}} IQD* ({{items_count}} item(s))\n\nWe'll notify you once it's on the way.\n\nIraq Max Tire 🔧",
                ],
                'ar' => [
                    'subject' => 'تم تأكيد طلبك ✅',
                    'body' => "مرحباً {{customer_name}}،\n\nتم تأكيد طلبك *{{order_ref}}* بنجاح.\nالإجمالي: *{{total}} دينار* ({{items_count}} منتج)\n\nسنُعلمك فور إرساله.\n\nتاير ماكس العراق 🔧",
                ],
            ],
            [
                'key' => 'order_shipped',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'order_ref', 'tracking_number', 'shipping_company'],
                'en' => [
                    'subject' => 'Your Order is on the Way 🚚',
                    'body' => "Hi {{customer_name}},\n\nGreat news! Your order *{{order_ref}}* has been shipped.\nTracking No: *{{tracking_number}}*\n\nExpected delivery: 2–5 business days.\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'طلبك في الطريق 🚚',
                    'body' => "مرحباً {{customer_name}}،\n\nبشرى! تم شحن طلبك *{{order_ref}}*.\nرقم التتبع: *{{tracking_number}}*\n\nالتسليم المتوقع: 2–5 أيام عمل.\n\nتاير ماكس العراق",
                ],
            ],
            [
                'key' => 'order_delivered',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'order_ref', 'review_url'],
                'en' => [
                    'subject' => 'Order Delivered 🎉',
                    'body' => "Hello {{customer_name}},\n\nYour order *{{order_ref}}* has been delivered successfully! 🎉\n\nWe hope you're satisfied. Please leave us a review:\n👉 {{review_url}}\n\nThank you for choosing Iraq Max Tire!",
                ],
                'ar' => [
                    'subject' => 'تم تسليم طلبك 🎉',
                    'body' => "مرحباً {{customer_name}}،\n\nتم تسليم طلبك *{{order_ref}}* بنجاح! 🎉\n\nنأمل أنك راضٍ عن طلبك. شاركنا رأيك:\n👉 {{review_url}}\n\nشكراً لاختيارك تاير ماكس العراق!",
                ],
            ],
            [
                'key' => 'booking_confirmed',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'booking_ref', 'service_name', 'scheduled_at', 'branch_name'],
                'en' => [
                    'subject' => 'Booking Confirmed 📅',
                    'body' => "Hi {{customer_name}},\n\nYour booking *{{booking_ref}}* is confirmed.\n\n📋 Service: *{{service_name}}*\n📅 Date: *{{scheduled_at}}*\n📍 Branch: *{{branch_name}}*\n\nPlease arrive 5 minutes early. See you soon!\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'تم تأكيد الحجز 📅',
                    'body' => "مرحباً {{customer_name}}،\n\nتم تأكيد حجزك *{{booking_ref}}*.\n\n📋 الخدمة: *{{service_name}}*\n📅 التاريخ: *{{scheduled_at}}*\n📍 الفرع: *{{branch_name}}*\n\nنرجو الحضور قبل 5 دقائق. نراك قريباً!\n\nتاير ماكس العراق",
                ],
            ],
            [
                'key' => 'booking_reminder',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'booking_ref', 'service_name', 'scheduled_at'],
                'en' => [
                    'subject' => 'Booking Reminder ⏰',
                    'body' => "Hi {{customer_name}},\n\nReminder: your *{{service_name}}* appointment is scheduled for *{{scheduled_at}}*.\n\nBooking Ref: {{booking_ref}}\n\nWe look forward to seeing you!\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'تذكير بالحجز ⏰',
                    'body' => "مرحباً {{customer_name}}،\n\nتذكير: موعدك لـ *{{service_name}}* مقرر في *{{scheduled_at}}*.\n\nرقم الحجز: {{booking_ref}}\n\nنتطلع لرؤيتك!\n\nتاير ماكس العراق",
                ],
            ],

            [
                'key' => 'order_placed',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'order_ref', 'total', 'items_count', 'track_url'],
                'en' => [
                    'subject' => 'Order Received 🛒',
                    'body' => "Hello {{customer_name}},\n\nWe received your order *{{order_ref}}*.\nTotal: *{{total}} IQD* ({{items_count}} item(s))\n\nTrack it: {{track_url}}\n\nIraq Max Tire 🔧",
                ],
                'ar' => [
                    'subject' => 'تم استلام طلبك 🛒',
                    'body' => "مرحباً {{customer_name}}،\n\nاستلمنا طلبك *{{order_ref}}*.\nالإجمالي: *{{total}} دينار* ({{items_count}} منتج)\n\nتتبع الطلب: {{track_url}}\n\nتاير ماكس العراق 🔧",
                ],
            ],
            [
                'key' => 'order_cancelled',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'order_ref', 'cancellation_reason'],
                'en' => [
                    'subject' => 'Order Cancelled',
                    'body' => "Hello {{customer_name}},\n\nYour order *{{order_ref}}* has been cancelled.\n\n*Reason:* {{cancellation_reason}}\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'تم إلغاء طلبك',
                    'body' => "مرحباً {{customer_name}}،\n\nتم إلغاء طلبك *{{order_ref}}*.\n\n*السبب:* {{cancellation_reason}}\n\nتاير ماكس العراق",
                ],
            ],
            [
                'key' => 'booking_created',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'booking_ref', 'service', 'branch', 'date', 'time'],
                'en' => [
                    'subject' => 'Booking Received 📅',
                    'body' => "Hi {{customer_name}},\n\nWe received your booking *{{booking_ref}}*.\n\n📋 Service: *{{service}}*\n📅 {{date}} at {{time}}\n📍 Branch: *{{branch}}*\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'تم استلام حجزك 📅',
                    'body' => "مرحباً {{customer_name}}،\n\nاستلمنا حجزك *{{booking_ref}}*.\n\n📋 الخدمة: *{{service}}*\n📅 {{date}} الساعة {{time}}\n📍 الفرع: *{{branch}}*\n\nتاير ماكس العراق",
                ],
            ],
            [
                'key' => 'booking_cancelled',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'booking_ref', 'service', 'branch', 'date', 'time'],
                'en' => [
                    'subject' => 'Booking Cancelled',
                    'body' => "Hi {{customer_name}},\n\nYour booking *{{booking_ref}}* ({{service}}, {{date}} {{time}}) has been cancelled.\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'تم إلغاء الحجز',
                    'body' => "مرحباً {{customer_name}}،\n\nتم إلغاء حجزك *{{booking_ref}}* ({{service}}، {{date}} {{time}}).\n\nتاير ماكس العراق",
                ],
            ],

            [
                'key' => 'invoice',
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'order_ref', 'total', 'order_date', 'invoice_url'],
                'en' => [
                    'subject' => 'Your invoice 🧾',
                    'body' => "Hello {{customer_name}},\n\nThank you for your order *{{order_ref}}*.\nTotal: *{{total}} IQD*\nDate: {{order_date}}\n\n🧾 Your invoice:\n{{invoice_url}}\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'فاتورة طلبك 🧾',
                    'body' => "مرحباً {{customer_name}}،\n\nشكراً لطلبك *{{order_ref}}*.\nالإجمالي: *{{total}} دينار*\nالتاريخ: {{order_date}}\n\n🧾 فاتورتك:\n{{invoice_url}}\n\nتاير ماكس العراق",
                ],
            ],

            // ── Automated follow-ups ──────────────────────────────────────
            ...self::followUps(),
            [
                'key' => 'cart_abandonment',
                'trigger_after_days' => 1,
                'is_active' => true,
                'variables' => ['customer_name', 'cart_total', 'cart_url'],
                'en' => [
                    'subject' => 'You left something behind! 🛒',
                    'body' => "Hi {{customer_name}},\n\nYou left items worth *{{cart_total}} IQD* in your cart.\n\nComplete your order now and get them delivered fast:\n👉 {{cart_url}}\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'نسيت شيئاً! 🛒',
                    'body' => "مرحباً {{customer_name}}،\n\nتركت منتجات بقيمة *{{cart_total}} دينار* في سلة التسوق.\n\nأكمل طلبك الآن واستلمه بسرعة:\n👉 {{cart_url}}\n\nتاير ماكس العراق",
                ],
            ],
            // ── Product alerts (one message per subscription) ─────────────
            [
                'key' => WhatsappTemplate::PRODUCT_BACK_IN_STOCK,
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'product_name', 'price', 'product_url'],
                'en' => [
                    'subject' => 'Back in stock ✅',
                    'body' => "Hi {{customer_name}},\n\n*{{product_name}}* is back in stock at *{{price}} IQD*.\n\nOrder it before it sells out:\n👉 {{product_url}}\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'توفر المنتج ✅',
                    'body' => "مرحباً {{customer_name}}،\n\nتوفر *{{product_name}}* من جديد بسعر *{{price}} دينار*.\n\nاطلبه قبل نفاد الكمية:\n👉 {{product_url}}\n\nتاير ماكس العراق",
                ],
            ],
            [
                'key' => WhatsappTemplate::PRODUCT_PRICE_DROP,
                'trigger_after_days' => null,
                'is_active' => true,
                'variables' => ['customer_name', 'product_name', 'price', 'old_price', 'product_url'],
                'en' => [
                    'subject' => 'Price drop 🔻',
                    'body' => "Hi {{customer_name}},\n\nThe price of *{{product_name}}* dropped from {{old_price}} to *{{price}} IQD*.\n\n👉 {{product_url}}\n\nIraq Max Tire",
                ],
                'ar' => [
                    'subject' => 'نزل السعر 🔻',
                    'body' => "مرحباً {{customer_name}}،\n\nنزل سعر *{{product_name}}* من {{old_price}} إلى *{{price}} دينار*.\n\n👉 {{product_url}}\n\nتاير ماكس العراق",
                ],
            ],
        ];

        foreach ($templates as $data) {
            if (WhatsappTemplate::where('key', $data['key'])->exists()) {
                continue; // never overwrite admin edits
            }
            self::store(new WhatsappTemplate(), $data);
        }
    }

    public static function store(WhatsappTemplate $template, array $data): void
    {
        $template->fill([
            'key' => $data['key'],
            'trigger_after_days' => $data['trigger_after_days'],
            'is_active' => $data['is_active'],
            'variables' => $data['variables'],
            'product_type' => $data['product_type'] ?? null,
        ])->save();
        $template->translateOrNew('en')->fill($data['en']);
        $template->translateOrNew('ar')->fill($data['ar']);
        $template->save();
    }

    /** The five messages agreed with the client; days count from the delivery date. */
    public static function followUps(): array
    {
        $vars = ['customer_name', 'order_ref', 'product_name', 'product_type', 'purchase_date', 'review_url', 'booking_url', 'shop_url'];
        $row = fn (string $key, int $days, ?string $type, string $subjectAr, string $bodyAr, string $subjectEn, string $bodyEn) => [
            'key' => $key, 'trigger_after_days' => $days, 'is_active' => true, 'variables' => $vars, 'product_type' => $type,
            'ar' => ['subject' => $subjectAr, 'body' => "مرحباً {{customer_name}}،\n\n{$bodyAr}\n\nتاير ماكس العراق"],
            'en' => ['subject' => $subjectEn, 'body' => "Hi {{customer_name}},\n\n{$bodyEn}\n\nIraq Max Tire"],
        ];

        return [
            $row('review_request', 3, null,
                'كيف كانت تجربتك؟ ⭐', "نأمل أن *{{product_name}}* نال رضاك (طلب *{{order_ref}}*).\nرأيك يهمنا ويساعد غيرك على الاختيار، قيّمنا من هنا:\n👉 {{review_url}}",
                'How was your experience? ⭐', "We hope you are happy with *{{product_name}}* (order *{{order_ref}}*).\nYour opinion matters to us, please rate it here:\n👉 {{review_url}}"),
            $row('seasonal_tire_reminder', 90, 'tire',
                'ميزانية مجانية لإطاراتك 🎁', "مرّت 3 أشهر على شراء *{{product_name}}* بتاريخ {{purchase_date}}.\nلك عندنا *ميزانية عجلات مجانية* 🎁\nاحجز موعدك:\n👉 {{booking_url}}",
                'Free wheel balancing 🎁', "It has been 3 months since you bought *{{product_name}}* on {{purchase_date}}.\nYou have a *free wheel balancing* with us 🎁\nBook your visit:\n👉 {{booking_url}}"),
            $row('balance_check', 180, 'tire',
                'تعبئة نيتروجين مجانية 🎁', "مرّت 6 أشهر على طلبك *{{order_ref}}*.\nلك عندنا *تعبئة نيتروجين مجانية* للإطارات 🎁\nاحجز موعدك:\n👉 {{booking_url}}",
                'Free nitrogen fill 🎁', "It has been 6 months since your order *{{order_ref}}*.\nYou have a *free nitrogen fill* for your tyres 🎁\nBook your visit:\n👉 {{booking_url}}"),
            $row('offer_proposal', 270, 'tire',
                'خصم 50% على الميزانية 🔧', "مرّت 9 أشهر على طلبك *{{order_ref}}*.\nنقدّم لك *خصم 50% على ميزانية العجلات* 🔧\nاحجز موعدك:\n👉 {{booking_url}}",
                '50% off wheel balancing 🔧', "It has been 9 months since your order *{{order_ref}}*.\nEnjoy *50% off wheel balancing* 🔧\nBook your visit:\n👉 {{booking_url}}"),
            $row('tire_change_reminder', 365, 'tire',
                'حان وقت فحص إطاراتك ⏰', "مرّت سنة على شراء *{{product_name}}*.\nننصحك بفحص الإطارات وتبديلها عند الحاجة حفاظاً على سلامتك.\nاحجز فحصاً أو تصفّح أحدث الإطارات:\n👉 {{booking_url}}\n👉 {{shop_url}}",
                'Time to check your tyres ⏰', "It has been a year since you bought *{{product_name}}*.\nWe recommend checking your tyres and replacing them if needed.\nBook a check or browse new tyres:\n👉 {{booking_url}}\n👉 {{shop_url}}"),
        ];
    }
}
