<?php

namespace Database\Seeders;

use App\Models\Article;
use App\Models\Brand;
use App\Models\Offer;
use App\Models\Product;
use App\Models\Service;
use App\Models\Setting;
use Illuminate\Database\Seeder;

/** Local data for the 2026-12 redesign: first-order offer, pressure-gauge add-on, fitting fee, the prototype's services and articles. Safe to run again. */
class RedesignDemoSeeder extends Seeder
{
    public function run(): void
    {
        if (!Offer::where('code', 'MAX5')->exists()) {
            Offer::create([
                'code' => 'MAX5', 'discount_type' => 'percent', 'discount_value' => 5, 'min_subtotal' => 0, 'is_active' => true, 'first_order_only' => true,
                'ar' => ['title' => 'خصم 5% على أول طلب', 'description' => 'للإطارات والبطاريات، مرة واحدة لكل عميل.'],
                'en' => ['title' => '5% off your first order', 'description' => 'Tyres and batteries, once per customer.'],
            ]);
        }

        // products need a brand; this one is inactive so it never shows in the brand filters
        $brand = Brand::firstOrCreate(['slug' => 'tiremax-accessories'], ['is_active' => false, 'ar' => ['name' => 'تاير ماكس'], 'en' => ['name' => 'TireMax']]);
        $gauge = Product::withTrashed()->firstOrCreate(['sku' => 'ACC-GAUGE-01'], [
            'type' => Product::TYPE_ACCESSORY, 'brand_id' => $brand->id, 'price' => 12000, 'stock' => 50, 'is_active' => true,
            'ar' => ['name' => 'مقياس ضغط رقمي', 'short_description' => 'مقياس رقمي لضغط الإطارات'],
            'en' => ['name' => 'Digital pressure gauge', 'short_description' => 'Digital tyre pressure gauge'],
        ]);

        foreach (['welcome_offer_code' => 'MAX5', 'addon_product_id' => (string) $gauge->id, 'installation_fee_per_tire' => '5000'] as $key => $value) {
            $setting = Setting::where('key', $key)->firstOrFail(); // created by the 2026_12_19 migration
            foreach (['ar', 'en'] as $locale) {
                $setting->translateOrNew($locale)->value = $value;
            }
            $setting->save();
        }

        $this->services();
        $this->articles();
    }

    /** The prototype's service copy. An existing service keeps its name, price and duration; only the texts are filled. */
    private function services(): void
    {
        // slug => [name, price, minutes, description, long_description, faq question, faq answer] as [ar, en]
        // the two inspection slugs carry "check" so the storefront files them under its "فحص" tab
        $rows = [
            'tire-installation' => [['تركيب الإطارات', 'Tyre fitting'], 5000, 30,
                ['تركيب التايرات الجديدة على جنوط سيارتك.', 'Fitting your new tyres on your car\'s rims.'],
                ['يفحص الفني المقاس والجنط، ويركب الإطار الجديد ويضبط ضغط الهواء حسب مواصفات السيارة.', 'The technician checks the size and the rim, fits the new tyre and sets the air pressure to the car\'s specification.'],
                ['أريد أشتري طقم كامل، أحجز هنا؟', 'I want to buy a full set. Do I book here?'],
                ['إذا تطلب 4 إطارات من المتجر اختار الاستلام والتركيب بالفرع وقت الدفع حتى تستفيد من التركيب المجاني. ما تحتاج حجز ثاني.', 'If you order 4 tyres from the store, choose pickup and fitting at the branch at checkout to get free fitting. You do not need a second booking.']],
            'suspension-check-egma' => [['فحص حدادة السيارة بجهاز EGMA', 'EGMA suspension check'], 15000, 30,
                ['تسمع طقطقة بالمطبات؟ نساعدك تحدد مصدر الصوت.', 'Hearing a knock over bumps? We help you find where it comes from.'],
                ['جهاز محاكاة الطريق يحرك العجلات داخل المركز حتى يقدر الفني يفحص أجزاء التعليق ويحدد موضع الاهتزاز أو الصوت.', 'A road simulator moves the wheels inside the centre so the technician can inspect the suspension parts and locate the vibration or noise.'],
                ['شنو أوضح للفني قبل الفحص؟', 'What should I tell the technician before the check?'],
                ['اذكر الجهة اللي يطلع منها الصوت، وإذا يظهر بالمطبات أو عند الالتفاف. السعر للفحص فقط.', 'Say which side the noise comes from, and whether it shows over bumps or when turning. The price covers the check only.']],
            'wheel-balancing' => [['البلنص الإلكتروني HUNTER', 'HUNTER electronic wheel balancing'], 5000, 15,
                ['موازنة وزن العجلة لتقليل الرجفة أثناء السير.', 'Balancing the wheel\'s weight to reduce vibration while driving.'],
                ['يقيس جهاز هانتر توزيع الوزن على الإطار والجنط. يحدد الفني مكان أوزان الموازنة ويراجع النتيجة على الجهاز.', 'The Hunter machine measures how weight is spread across the tyre and rim. The technician places the balancing weights and checks the result on the machine.'],
                ['شنو الفرق بين البلنص والميزانية؟', 'What is the difference between balancing and alignment?'],
                ['البلنص يوازن وزن العجلة وهي تدور. الميزانية تضبط زوايا العجلات بالنسبة للسيارة.', 'Balancing evens out the wheel\'s weight as it spins. Alignment sets the wheel angles relative to the car.']],
            'wheel-alignment' => [['الميزانية الإلكترونية ثلاثية الأبعاد', '3D electronic wheel alignment'], 15000, 15,
                ['ضبط زوايا العجلات حسب مواصفات سيارتك.', 'Setting the wheel angles to your car\'s specification.'],
                ['يقيس الفني زوايا العجلات بجهاز هانتر ثلاثي الأبعاد ويقارنها بمواصفات السيارة، ثم يضبط الزوايا القابلة للتعديل.', 'The technician measures the wheel angles on a Hunter 3D machine, compares them with the car\'s specification, then adjusts the angles that can be adjusted.'],
                ['أكدر أضيفها ويا طلب الإطارات؟', 'Can I add it to my tyre order?'],
                ['إي، اختار التركيب بالفرع وقت الدفع وأضف الميزانية إذا ظهر لك الخيار. راجع الملخص حتى تتأكد من إضافتها مرة وحدة.', 'Yes. Choose fitting at the branch at checkout and add alignment if the option appears. Check the summary to make sure it was added only once.']],
            'battery-replacement' => [['تبديل البطارية', 'Battery replacement'], 5000, 20,
                ['تبديل البطارية القديمة وتركيب البديلة المناسبة.', 'Removing the old battery and fitting the right replacement.'],
                ['يراجع الفني أبعاد البطارية واتجاه الأقطاب قبل التركيب، ويتأكد من ثباتها وتوصيلها بعد التبديل.', 'The technician checks the battery\'s dimensions and terminal layout before fitting, and makes sure it is secure and connected after the swap.'],
                ['السعر يشمل بطارية جديدة؟', 'Does the price include a new battery?'],
                ['هذا أجور التبديل فقط. سعر البطارية يختلف حسب النوع والسعة المطلوبة لسيارتك.', 'This is the fitting fee only. The battery price depends on the type and capacity your car needs.']],
            'tire-rotation' => [['دوران الإطارات', 'Tyre rotation'], 5000, 30,
                ['تبديل مواقع الإطارات حتى يتوزع التآكل بينها.', 'Swapping tyre positions so wear is spread evenly.'],
                ['يفحص الفني حالة التايرات ومقاساتها واتجاه دورانها، ويبدل مواقعها بالطريقة المناسبة حسب دليل السيارة.', 'The technician checks the tyres\' condition, sizes and rotation direction, and swaps their positions the way the car\'s manual recommends.'],
                ['كل السيارات يناسبها نفس التبديل؟', 'Does the same rotation suit every car?'],
                ['طريقة التبديل تعتمد على المقاسات ونوع الإطار. إذا اختلف مقاس الأمام والخلف، يتأكد الفني من الخيارات المناسبة أولا.', 'The pattern depends on the sizes and the tyre type. If front and rear sizes differ, the technician checks the suitable options first.']],
            'puncture-repair' => [['تصليح الإطار', 'Tyre repair'], 3000, 25,
                ['فحص مكان تسريب الهواء وتقييم إمكانية التصليح.', 'Finding the air leak and assessing whether it can be repaired.'],
                ['يفحص الفني الإطار من الداخل والخارج حتى يحدد مكان الضرر وحجمه. إذا كان قابلا للإصلاح، يتم التصليح وفحص التسريب.', 'The technician inspects the tyre inside and out to find the damage and its size. If it can be repaired, it is repaired and tested for leaks.'],
                ['هل ممكن تصليح كل ثقب؟', 'Can every puncture be repaired?'],
                ['يتحدد حسب مكان الضرر وحجمه وحالة الإطار. يوضح لك الفني النتيجة قبل أي تبديل.', 'It depends on where the damage is, its size and the tyre\'s condition. The technician explains the result before any replacement.']],
            'electrical-system-check' => [['فحص النظام الكهربائي', 'Electrical system check'], 10000, 20,
                ['فحص أداء البطارية ومنظومة الشحن.', 'Checking the battery\'s performance and the charging system.'],
                ['يراجع الفني حالة البطارية وقراءات الشحن للمساعدة في تحديد سبب صعوبة تشغيل السيارة.', 'The technician reviews the battery\'s condition and the charging readings to help find why the car is hard to start.'],
                ['الفحص يشمل تبديل البطارية؟', 'Does the check include replacing the battery?'],
                ['الحجز للفحص فقط. أي تبديل يحتاج موافقتك بعد معرفة النتيجة والسعر.', 'The booking is for the check only. Any replacement needs your approval once you know the result and the price.']],
        ];

        $order = 0;
        foreach ($rows as $slug => [$name, $price, $minutes, $intro, $body, $question, $answer]) {
            $order++;
            $service = Service::firstOrNew(['slug' => $slug]);
            $isNew = !$service->exists;
            if ($isNew) {
                $service->fill(['price' => $price, 'duration_minutes' => $minutes, 'is_active' => true, 'sort_order' => $order]);
            }
            foreach (['ar', 'en'] as $i => $locale) {
                $service->translateOrNew($locale)->fill(($isNew ? ['name' => $name[$i]] : []) + [
                    'description' => $intro[$i],
                    'long_description' => $body[$i],
                    'faqs' => [['question' => $question[$i], 'answer' => $answer[$i]]],
                ]);
            }
            $service->save();
        }
    }

    /** The prototype's three guides. Matched by Arabic title first so an existing article is reused, not duplicated. */
    private function articles(): void
    {
        // slug => [category, days ago (the first is the newest, so it leads the list), [ar, en] title, [ar, en] excerpt, [[ar, en] heading, [ar, en] text]...]
        $rows = [
            'how-to-choose-the-right-tire-for-your-car' => ['tires', 1,
                ['كيف تختار الإطار المناسب لسيارتك؟', 'How to choose the right tyre for your car'],
                ['من قراءة القياس على باب السائق إلى مقارنة الإطارات حسب طبيعة مشاويرك وحرارة الجو في العراق.', 'From reading the size on the driver\'s door to comparing tyres by the way you drive and Iraq\'s heat.'],
                [
                    [['ابدأ من ملصق السيارة', 'Start with the car\'s sticker'], ['افتح باب السائق ودوّر على ملصق قياسات الإطارات، أو راجع دليل السيارة. إذا شفت أكثر من قياس، تأكد من فئة سيارتك وحجم الجنط. بعض السيارات تختلف قياساتها بين الأمام والخلف.', 'Open the driver\'s door and look for the tyre size sticker, or check the owner\'s manual. If you see more than one size, confirm your trim and rim size. Some cars use different sizes front and rear.']],
                    [['شنو تعني الأرقام؟', 'What do the numbers mean?'], ["225/55 R18 98V\nفي هذا المثال، عرض الإطار 225 ملم وارتفاع جانبه يساوي 55٪ من العرض. الحرف R يعني أن البناء شعاعي، والرقم 18 هو قطر الجنط بالإنش. الرقم 98 يمثل مؤشر الحمولة والحرف V يمثل فئة السرعة. طابق الاثنين مع توصيات الشركة المصنعة.", "225/55 R18 98V\nIn this example the tyre is 225 mm wide and its sidewall height is 55% of the width. R means radial construction and 18 is the rim diameter in inches. 98 is the load index and V is the speed rating. Match both to the manufacturer's recommendation."]],
                    [['وين تسوق أكثر شي؟', 'Where do you drive most?'], ['لمشاوير المدينة، قارن بين إطارات Touring من ناحية الهدوء والراحة. إذا عندك سيارة دفع رباعي وتستخدم طرق معبدة أغلب الوقت، شوف فئة H/T. وإذا مشاويرك تجمع بين الشارع والطرق الوعرة، اسأل عن فئة A/T ضمن القياسات المعتمدة لسيارتك.', 'For city trips, compare Touring tyres on quietness and comfort. If you drive a 4x4 mostly on paved roads, look at the H/T class. If your trips mix tarmac and rough tracks, ask about the A/T class within the sizes approved for your car.']],
                    [['قبل ما تحسم اختيارك', 'Before you decide'], ['قارن سعر العدد اللي تحتاجه وكلفة التركيب والضمان. اسأل عن موديل الإطار وتاريخ إنتاجه وملاءمته لاستخدامك. بلد المنشأ وحده ما يكفي حتى تختار.', 'Compare the price for the quantity you need, the fitting cost and the warranty. Ask about the tyre model, its production date and how well it suits your use. Country of origin alone is not enough to choose by.']],
                ]],
            'how-to-read-tire-production-date' => ['guide', 2,
                ['شلون تقرأ تاريخ إنتاج التاير؟', 'How to read a tyre\'s production date'],
                ['أربع خانات على جدار الإطار توضح أسبوع وسنة الإنتاج. هذا مثال عملي حتى تعرف وين تدور.', 'Four digits on the sidewall give the week and year of production. Here is a worked example so you know where to look.'],
                [
                    [['دور على رمز DOT', 'Look for the DOT code'], ['على جانب الإطار راح تلقى مجموعة حروف وأرقام تبدأ برمز DOT. تاريخ الإنتاج هو آخر أربعة أرقام من الرمز الكامل، وأحيانا يكون مطبوع على جانب واحد فقط.', 'On the side of the tyre you will find a group of letters and numbers starting with DOT. The production date is the last four digits of the full code, and sometimes it is printed on one side only.']],
                    [['مثال على قراءة التاريخ', 'Reading the date: an example'], ["2326\nأول رقمين هنا 23، يعني الأسبوع الثالث والعشرين. آخر رقمين 26، يعني سنة 2026. هذا تاريخ التصنيع وليس تاريخ انتهاء الضمان.", "2326\nThe first two digits are 23, meaning week twenty-three. The last two are 26, meaning the year 2026. This is the manufacturing date, not the warranty end date."]],
                    [['شنو تسأل قبل الشراء؟', 'What to ask before buying'], ['اطلب تاريخ الإنتاج للكمية المتوفرة من نفس الموديل والقياس، واسأل عن ظروف التخزين وبداية الضمان. إذا كانت الكتابة مو واضحة، خلي فني يفحص الإطار وياك.', 'Ask for the production date of the available stock in the same model and size, and ask about storage conditions and when the warranty starts. If the marking is unclear, have a technician check the tyre with you.']],
                ]],
            'checking-tire-pressure-in-iraqi-summer' => ['tires', 3,
                ['فحص ضغط الإطارات بصيف العراق', 'Checking tyre pressure in the Iraqi summer'],
                ['وين تلقى الضغط الموصى به، وشنو الوقت الأنسب للقياس قبل السفر؟', 'Where to find the recommended pressure, and the best time to measure before a trip.'],
                [
                    [['اقرأ توصية السيارة', 'Read the car\'s recommendation'], ['راجع ملصق باب السائق أو دليل السيارة. انتبه لاختلاف القيم بين الإطارات الأمامية والخلفية، وراجع القيمة المناسبة للحمولة إذا كنت مسافر ويا العائلة.', 'Check the driver\'s door sticker or the owner\'s manual. Note that front and rear values can differ, and use the value for a full load if you are travelling with the family.']],
                    [['افحص قبل المشوار', 'Check before you set off'], ['قِس الضغط والإطارات باردة، قبل ما تبدأ مشوارك. تأكد أن وحدة القياس على الجهاز تطابق وحدة القياس بالملصق. الضغط يرتفع مع حرارة القيادة، فلا تنقصه لمجرد أنه ارتفع بعد المشوار.', 'Measure while the tyres are cold, before you start driving. Make sure the unit on the gauge matches the unit on the sticker. Pressure rises with driving heat, so do not let air out just because it went up after a trip.']],
                    [['إذا تكرر نقص الضغط', 'If pressure keeps dropping'], ['سجل القراءة ومكان الإطار، واطلب من فني يفحص الإطار والصمام. اذكر للفني إذا لاحظت فرق بالضغط بعد تركيب جديد أو بعد المرور بحفرة.', 'Note the reading and which tyre it is, and ask a technician to check the tyre and the valve. Tell them if you noticed a pressure change after a new fitting or after hitting a pothole.']],
                ]],
        ];

        foreach ($rows as $slug => [$category, $daysAgo, $title, $excerpt, $sections]) {
            $article = Article::withTrashed()->whereTranslation('title', $title[0], 'ar')->first() ?? Article::withTrashed()->firstOrNew(['slug' => $slug]);
            $article->fill(['category' => $category, 'is_published' => true, 'published_at' => today()->subDays($daysAgo)]);
            foreach (['ar', 'en'] as $i => $locale) {
                $article->translateOrNew($locale)->fill([
                    'title' => $title[$i],
                    'excerpt' => $excerpt[$i],
                    // the article page turns a line starting with "## " into a section heading
                    'body' => implode("\n\n", array_map(fn ($s) => "## {$s[0][$i]}\n{$s[1][$i]}", $sections)),
                ]);
            }
            $article->save();
        }
    }
}
