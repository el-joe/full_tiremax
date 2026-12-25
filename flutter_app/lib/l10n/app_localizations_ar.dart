// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تايرماكس';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navStore => 'المتجر';

  @override
  String get navServices => 'الخدمات';

  @override
  String get navReservation => 'الحجز';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authEmailOrPhone => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get authEmailOrPhoneRequired =>
      'البريد الإلكتروني أو رقم الهاتف مطلوب';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authPasswordMinLength =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authFullNameRequired => 'الاسم الكامل مطلوب';

  @override
  String get authNameTooLong => 'الاسم طويل جدًا';

  @override
  String get authPhoneNumber => 'رقم الهاتف';

  @override
  String get authPhoneNumberRequired => 'رقم الهاتف مطلوب';

  @override
  String get authPhoneTooLong => 'رقم الهاتف طويل جدًا';

  @override
  String get authEmailOptional => 'البريد الإلكتروني (اختياري)';

  @override
  String get authEmailTooLong => 'البريد الإلكتروني طويل جدًا';

  @override
  String get authInvalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authConfirmPasswordRequired => 'يرجى تأكيد كلمة المرور';

  @override
  String get authPasswordsMustMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authAddressOptional => 'العنوان (اختياري)';

  @override
  String get authAddressTooLong => 'العنوان طويل جدًا';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String profileWelcome(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profileAddresses => 'العناوين';

  @override
  String get profileMyOrders => 'طلباتي';

  @override
  String get profileMyBookings => 'حجوزاتي';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageArabic => 'العربية';

  @override
  String get profilePrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get profileTerms => 'الشروط والأحكام';

  @override
  String get profileLogOut => 'تسجيل الخروج';

  @override
  String get profileLogOutConfirm => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonOk => 'حسنًا';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonLoading => 'جارٍ التحميل...';

  @override
  String get commonError => 'حدث خطأ ما';

  @override
  String get commonEmpty => 'لا يوجد شيء لعرضه هنا بعد';

  @override
  String get commonSeeAll => 'عرض الكل';

  @override
  String get commonAddToCart => 'أضف إلى السلة';

  @override
  String get commonBuyNow => 'اشترِ الآن';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonDone => 'تم';

  @override
  String get commonSubmit => 'إرسال';

  @override
  String get commonRemove => 'إزالة';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSearch => 'بحث';

  @override
  String get cartTitle => 'السلة';

  @override
  String get cartEmpty => 'سلتك فارغة';

  @override
  String get cartCheckout => 'الدفع';

  @override
  String get cartSubtotal => 'المجموع الفرعي';

  @override
  String get cartTotal => 'الإجمالي';

  @override
  String get cartQuantity => 'الكمية';

  @override
  String get checkoutTitle => 'الدفع';

  @override
  String get checkoutShippingAddress => 'عنوان الشحن';

  @override
  String get checkoutPaymentMethod => 'طريقة الدفع';

  @override
  String get checkoutPlaceOrder => 'تأكيد الطلب';

  @override
  String get checkoutOrderConfirmed => 'تم تأكيد الطلب';

  @override
  String get favoritesTitle => 'المفضلة';

  @override
  String get favoritesEmpty => 'لم تقم بإضافة أي عناصر إلى المفضلة بعد';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmpty => 'لا توجد لديك إشعارات';

  @override
  String get homeGreeting => 'اعثر على الإطارات المناسبة لسيارتك';

  @override
  String get storeTitle => 'المتجر';

  @override
  String get servicesTitle => 'الخدمات';

  @override
  String get reservationTitle => 'الحجز';

  @override
  String get whatsappChat => 'تواصل عبر واتساب';

  @override
  String guestLinkedMessage(int orders, int bookings) {
    return 'تم ربط $orders طلب و$bookings حجز سابق بحسابك.';
  }

  @override
  String get controlStartsWith => 'التحكم يبدأ من';

  @override
  String get theRightTire => 'الإطار المناسب';

  @override
  String get heroSubtitle =>
      'تسوّق واحجز وقم بالتركيب — كل ذلك في مكان واحد، مدعوم بأحدث تقنيات خدمات الإطارات العالمية';

  @override
  String get watchVideo => 'شاهد الفيديو';

  @override
  String get chooseYourTireNow => 'اختر إطارك الآن';

  @override
  String get searchByVehicle => 'البحث بالسيارة';

  @override
  String get searchBySize => 'البحث بالمقاس';

  @override
  String get model => 'الموديل';

  @override
  String get selectModel => 'اختر الموديل';

  @override
  String get year => 'سنة الصنع';

  @override
  String get selectYear => 'اختر سنة الصنع';

  @override
  String get make => 'الماركة';

  @override
  String get selectMake => 'اختر النوع';

  @override
  String get width => 'العرض';

  @override
  String get selectWidth => 'اختر العرض';

  @override
  String get aspectRatio => 'نسبة الارتفاع';

  @override
  String get selectAspectRatio => 'اختر نسبة الارتفاع';

  @override
  String get rimDiameter => 'قطر الجنط';

  @override
  String get selectRimDiameter => 'اختر قطر الجنط';

  @override
  String get findYourTireNow => 'اعثر على إطارك الآن';

  @override
  String get recommendedTiresForYou => 'إطارات مختارة لك';

  @override
  String get recommendedOffersForYou => 'عروض مختارة لك';

  @override
  String get showAll => 'عرض الكل';

  @override
  String get allInOneSolutionsForYourVehicle => 'حلول متكاملة لسيارتك';

  @override
  String get allInOneDescription =>
      'نوفر لك كل ما تحتاجه لسيارتك في مكان واحد، من إطارات عالية الجودة وبطاريات موثوقة إلى خدمات الصيانة والتركيب بأعلى مستوى من الاحترافية.';

  @override
  String get maintenanceServices => 'خدمات الصيانه';

  @override
  String get batteryInstallation => 'تركيب البطاريات';

  @override
  String get tireInstallation => 'تركيب الإطارات';

  @override
  String get quickAndEasyBooking => 'حجز سريع وسهل';

  @override
  String get bookYourCarServiceNow => 'احجز صيانة سيارتك الآن!';

  @override
  String get bookServiceDescription =>
      'احصل على موعد فوري لصيانة سيارتك مع فريقنا المتخصص';

  @override
  String get smartBookingSystemWithoutConflicts => 'نظام حجز ذكي بدون تداخل';

  @override
  String get professionalMaintenanceBySpecializedTeam =>
      'صيانة احترافية من فريق متخصص';

  @override
  String get chooseAppointmentAndBranch => 'اختر الموعد والفرع المناسب لك';

  @override
  String get bookServiceNow => 'احجز موعد الصيانة الآن';

  @override
  String get whyChooseTireMax => 'لماذا تختار TireMax';

  @override
  String get tireMax => 'TireMax';

  @override
  String get genuineWarranty => 'ضمان حقيقي';

  @override
  String get genuineWarrantyDescription =>
      'ضمان استبدال فوري يصل لثلاث سنوات على جميع الإطارات والبطاريات.';

  @override
  String get routineMaintenance => 'صيانه دوريه';

  @override
  String get quickTurnaround => 'سرعة الإنجاز';

  @override
  String get fastServiceDescription =>
      'فريق عمل مدرب وأجهزة حديثة لضمان تركيب الإطارات في دقائق معدودة.';

  @override
  String get whatOurCustomersSay => 'آراء عملائنا';

  @override
  String get testimonialName => 'أحمد محمد';

  @override
  String get testimonialCity => 'بغداد';

  @override
  String get contactUs => 'تواصل معنا';

  @override
  String get contactUsDescription =>
      'هل لديك استفسار أو ترغب في حجز خدمة؟ فريقنا المتخصص متواجد دائماً لمساعدتك وضمان أفضل أداء لسيارتك.';

  @override
  String get customerServiceNumber => 'الرقم الموحد';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get headOffice => 'المقر الرئيسي';

  @override
  String get trackOrder => 'تتبع الطلب';

  @override
  String get store => 'المتجر';

  @override
  String get productCatalog => 'كتالوج المنتجات';

  @override
  String get offers => 'العروض';

  @override
  String get productCatalogDescription =>
      'اكتشف أفضل الإطارات والبطاريات المناسبة لسيارتك بسهولة.';

  @override
  String get filters => 'الفلاتر';

  @override
  String get clearFilters => 'مسح الكل';

  @override
  String get filtersDescription =>
      'استخدم الفلاتر لاختيار المنتج المناسب حسب المقاس، السعر، والماركة';

  @override
  String get priceRange => 'النطاق السعري';

  @override
  String get brand => 'العلامة التجارية';

  @override
  String get searchPlaceholder =>
      'ابحث عن إطارات، بطاريات، أو علامات تجارية...';

  @override
  String get search => 'بحث';

  @override
  String get filterBy => 'فلترحسب';

  @override
  String get all => 'الكل';

  @override
  String get tires => 'الإطارات';

  @override
  String get batteries => 'البطاريات';

  @override
  String get bestSeller => 'الأكثر مبيعًا';

  @override
  String get newBadge => 'جديد';

  @override
  String get bestChoice => 'الاختيار الأفضل';

  @override
  String get specialOffer => 'عرض خاص';

  @override
  String get noProducts => 'لا توجد منتجات متاحة';

  @override
  String get unexpectedError => 'حدث خطأ غير متوقع';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get addedToCart => 'تمت الإضافة إلى سلة التسوق';

  @override
  String get priceIncludesInstallationAndBalancing =>
      'السعر يشمل التركيب والترصيص داخل البصرة';

  @override
  String get shippingAvailableAllGovernorates =>
      'تتوفر خدمة الشحن لكافة المحافظات';

  @override
  String get size => 'القياس';

  @override
  String get countryOfOrigin => 'بلد المنشأ';

  @override
  String get treadPattern => 'النقشة';

  @override
  String get manufactureYear => 'سنة الإنتاج';

  @override
  String get usageType => 'نوع الاستخدام';

  @override
  String get loadAndSpeed => 'الحمولة والسرعة';

  @override
  String get availability => 'حالة التوفر';

  @override
  String get availableNow => 'متوفر الآن';

  @override
  String get notAvailable => 'غير متوفر';

  @override
  String get dualWarrantySystem => 'نظام الضمان المزدوج';

  @override
  String get cca => 'تيار بدء التشغيل البارد (CCA)';

  @override
  String get sizeCode => 'رمز المقاس';

  @override
  String get batteryType => 'نوع البطارية';

  @override
  String get voltageAndCapacity => 'الجهد والسعة';

  @override
  String get manufacturesWarranty => 'ضمان مصنعي';

  @override
  String get manufacturesWarrantyDescription =>
      'ضمان من الشركة المصنعة ضد عيوب التصنيع لمدة';

  @override
  String get months => 'شهر';

  @override
  String get authorizedWarranty => 'ضمان وكالة';

  @override
  String get tireMaxExclusiveMaintenance =>
      'خدمة صيانة ومتابعة دورية مقدمة حصرياً من وكاله TireMax.';

  @override
  String get userReviews => 'تقييمات المستخدمين';

  @override
  String get total => 'المجموع الكلي';

  @override
  String get iraqiDinar => 'دينار عراقي';

  @override
  String get addToCart => 'إضافة إلى السلة';

  @override
  String get completeVehicleServices => 'خدمات وصيانة متكاملة لسيارتك';

  @override
  String get completeVehicleServicesDescription =>
      'نقدم لك جميع خدمات صيانة السيارات بأعلى جودة تحت سقف واحد في تير ماكس العراق. دقة، سرعة، وضمان حقيقي لكل خدمة نقدمها.';

  @override
  String get bookNow => 'احجز الآن';

  @override
  String get modernTechnology => 'تكنولوجيا حديثة';

  @override
  String get modernTechnologyDescription => 'دقة لا تضاهى في كل فحص رقمي.';

  @override
  String get serviceJourneyTitle => 'رحلة خدمتك في 4 خطوات';

  @override
  String get whyChooseTireMaxServices => 'لماذا تختار Tire Max؟';

  @override
  String get dedicatedSupport => 'دعم مخصص';

  @override
  String get dedicatedSupportDescription => 'رعاية تمتد لما بعد البيع.';

  @override
  String get dedicatedSupportDescriptionHighlight => 'لما بعد البيع.';

  @override
  String get customerCareDescription =>
      'في تاير ماكس، نهتم بسيارتك وكأنها سيارتنا. نظامنا المتطور يضمن لك المتابعة المستمرة لتبقى دائماً في أمان على الطريق.';

  @override
  String get customerSatisfaction => 'رضا العملاء';

  @override
  String get ctaTitle => 'جاهز تخلي سيارتك في أفضل حالة؟';

  @override
  String get ctaDescription =>
      'لا تنتظر حدوث عطل، بادر بحجز موعد صيانة اليوم واستمتع براحة البال والقيادة الآمنة على الطريق.';

  @override
  String get bookYourAppointmentNow => 'احجز موعدك الآن';

  @override
  String get myOrders => 'طلباتي';

  @override
  String get youHave => 'لديك';

  @override
  String get orderWord => 'طلبات';

  @override
  String get reservationWord => 'الحجوزات';

  @override
  String get processing => 'قيد المعالجة';

  @override
  String get onTheWay => 'في الطريق';

  @override
  String get delivered => 'تم التوصيل';

  @override
  String get cancelled => 'ملغي';

  @override
  String get noOrdersYet => 'لا توجد طلبات بعد';

  @override
  String get orderNumber => 'رقم الطلب';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get myBookings => 'حجوزاتي';

  @override
  String get manageBookingsDescription => 'إدارة جميع حجوزات الخدمات الخاصة بك';

  @override
  String get noBookingYet => 'لا توجد حجوزات بعد';

  @override
  String get bookingNumber => 'رقم الحجز';

  @override
  String get reschedule => 'إعادة الجدولة';

  @override
  String get cancelBooking => 'إلغاء الحجز';

  @override
  String get orderSummary => 'ملخص الطلب';

  @override
  String get grandTotal => 'الإجمالي';

  @override
  String get shippingFee => 'رسوم الشحن';

  @override
  String get subtotal => 'الإجمالي الفرعي';

  @override
  String get discount => 'الخصم';

  @override
  String get needHelp => 'تحتاج مساعدة؟';

  @override
  String get supportDescription =>
      'فريق الدعم الفني جاهز للإجابة على استفساراتكم على مدار الساعة.';

  @override
  String get chatWithAnExpert => 'تحدث مع خبير';

  @override
  String get orderConfirmedSuccessfully => 'تم تأكيد طلبك بنجاح';

  @override
  String get orderConfirmationMessage =>
      'شكراً لثقتك بـ Tire Max. لقد تم استلام طلبك وبدأنا في تجهيزه بكل عناية.';

  @override
  String get orderReference => 'رقم الطلب';

  @override
  String get createAccountToTrack =>
      'أنشئ حساباً لتتبع طلباتك وإتمام الشراء بسرعة في المرة القادمة.';

  @override
  String get createAccountCta => 'إنشاء حساب';

  @override
  String get branchPickup => 'استلام من الفرع';

  @override
  String get estimatedDeliveryDate => 'موعد التوصيل المتوقع';

  @override
  String get deliveryStatus => 'حالة التوصيل';

  @override
  String get businessDays => 'أيام عمل';

  @override
  String get readyForPickup => 'جاهز للاستلام';

  @override
  String get paymentMethod => 'طرق الدفع';

  @override
  String get deliveryAddress => 'عنوان التوصيل';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get orderDetailsDescription =>
      'استعرض جميع تفاصيل طلبك وحالة التوصيل ومعلومات الدفع.';

  @override
  String get cancelOrder => 'إلغاء الطلب';

  @override
  String get keepOrder => 'الاحتفاظ بالطلب';

  @override
  String get cancelOrderWarning => 'لن تتمكن من استعادة الطلب بعد إلغائه.';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String get shoppingCart => 'سلة التسوق';

  @override
  String get emptyCart => 'السلة فارغة';

  @override
  String get goToShopping => 'الذهاب للتسوق';

  @override
  String get enterOfferCode => 'أدخل كود الخصم';

  @override
  String get apply => 'تطبيق';

  @override
  String get offerApplied => 'تم تطبيق العرض';

  @override
  String get proceedToCheckout => 'تابع عملية الشراء';

  @override
  String get flexible72HourReturnGuarantee => 'ضمان استرجاع مرن خلال 72 ساعة';

  @override
  String get easyReturnsAndExchangesDescription =>
      'حقك محفوظ! إمكانية الإرجاع والتبديل بكل سهولة.';

  @override
  String get sixMonthAfterSalesSupport => 'دعم ما بعد البيع لمدة 6 شهور';

  @override
  String get afterSalesSupportDescription =>
      'نحن معك دائماً! خدمات ما بعد البيع المتميزة.';

  @override
  String get checkout => 'إتمام الشراء';

  @override
  String get orderType => 'نوع الطلب';

  @override
  String get delivery => 'توصيل';

  @override
  String get personalInformation => 'البيانات الشخصية';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get enterYourFullName => 'أدخل اسمك الثلاثي';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get phoneNumberPlaceholder => '+98560054';

  @override
  String get emailOptional => 'البريد الإلكتروني (اختياري)';

  @override
  String get emailPlaceholder => 'name@example.com';

  @override
  String get haveAnAccount => 'لديك حساب؟';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get createAccountWithOrder => 'إنشاء حساب مع هذا الطلب';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordPlaceholder => 'اختر كلمة مرور (6 أحرف على الأقل)';

  @override
  String get branchLabel => 'الفرع';

  @override
  String get selectBranch => 'اختر الفرع';

  @override
  String get governorate => 'المحافظة';

  @override
  String get selectGovernorate => 'أختر المحافظة';

  @override
  String get fullAddress => 'العنوان بالتفصيل';

  @override
  String get fullAddressPlaceholder =>
      'أدخل الشارع، رقم الدار، أقرب نقطة دالة لموقعك...';

  @override
  String get notes => 'الملاحظات';

  @override
  String get notesPlaceholder => 'ادخل الملاحظات';

  @override
  String get noPaymentMethodsAvailable => 'لا توجد طرق دفع متاحة';

  @override
  String get confirmOrder => 'تأكيد الطلب';

  @override
  String get confirmOrderDisclaimer =>
      'بالنقر على \'تأكيد الطلب\'، فإنك توافق على الشروط والأحكام.';

  @override
  String get accountNotCreated => 'تم تسجيل طلبك، لكن تعذّر إنشاء الحساب.';

  @override
  String get somethingWentWrong => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get bookServiceAppointment => 'احجز موعد الصيانة';

  @override
  String get bookServiceAppointmentDescription =>
      'اختر الخدمة والوقت المناسب لك. نحن نضمن لك أفضل رعاية لسيارتك بدقة وكفاءة عالية.';

  @override
  String get chooseRequiredService => 'اختر الخدمة التي تحتاجها';

  @override
  String get chooseNearestBranch => 'اختر الفرع الأقرب لك';

  @override
  String get chooseDateAndTime => 'اختر التاريخ والوقت المناسب';

  @override
  String get chooseDate => 'اختر التاريخ';

  @override
  String get chooseTime => 'اختر الوقت';

  @override
  String get chooseDateFirst => 'اختر التاريخ أولاً لعرض الأوقات المتاحة';

  @override
  String get noTimeAvailable =>
      'لا توجد أوقات متاحة لهذا التاريخ. يرجى اختيار تاريخ آخر.';

  @override
  String get continueToConfirmation => 'متابعة للتأكيد';

  @override
  String get bookingConfirmation => 'تأكيد الحجز';

  @override
  String get reviewBookingDetails => 'راجع تفاصيل حجزك قبل التأكيد';

  @override
  String get bookingSummary => 'ملخص الحجز';

  @override
  String get service => 'الخدمة';

  @override
  String get branch => 'الفرع';

  @override
  String get date => 'التاريخ';

  @override
  String get time => 'الوقت';

  @override
  String get estimatedCost => 'التكلفة المتوقعة';

  @override
  String get minute => 'دقيقة';

  @override
  String get free => 'مجاني';

  @override
  String get contactInformation => 'معلومات التواصل';

  @override
  String get confirmBookingButton => 'تأكيد الحجز';

  @override
  String get fullNameRequired => 'الاسم الكامل مطلوب';

  @override
  String get phoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get phoneInvalid => 'أدخل رقم هاتف عراقي صحيح (مثال 07701234567)';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get bookingDateInPast => 'يرجى اختيار تاريخ ووقت في المستقبل';

  @override
  String get bookingSuccess => 'تم تأكيد الحجز!';

  @override
  String get bookingReference => 'رقم الحجز';

  @override
  String get viewBooking => 'عرض الحجز';

  @override
  String get createAccountToTrackBookings =>
      'أنشئ حساباً لتتبع حجوزاتك وإدارتها.';

  @override
  String get importantNotes => 'ملاحظات هامة';

  @override
  String get arriveEarlyNote => 'يرجى الحضور قبل الموعد بـ 10 دقائق';

  @override
  String get lateArrivalNote => 'في حالة التأخير، قد يتم تأجيل الموعد';

  @override
  String get modifyBookingNote => 'يمكنك إلغاء أو تعديل الحجز قبل 24 ساعة';

  @override
  String get chooseService => 'اختر الخدمة';

  @override
  String get chooseBranch => 'اختر الفرع';

  @override
  String get chooseAppointment => 'اختر الموعد';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get step1 => 'خطوة 1';

  @override
  String get step2 => 'خطوة 2';

  @override
  String get step3 => 'خطوة 3';

  @override
  String get step4 => 'خطوة 4';

  @override
  String get chooseRequiredServiceDescription =>
      'حدد نوع الخدمة المطلوبة لسيارتك';

  @override
  String get chooseThisService => 'اختر هذه الخدمة';

  @override
  String get chooseThisBranch => 'اختر هذا الفرع';

  @override
  String get selectedService => 'الخدمة المحددة';

  @override
  String get selectedBranch => 'الفرع المحدد';

  @override
  String get branchInformation => 'معلومات الفرع';

  @override
  String get rate => 'تقييم';

  @override
  String get km => 'كم';

  @override
  String get cost => 'السعر';

  @override
  String get duration => 'المدة';

  @override
  String get favorites => 'المفضلة';

  @override
  String get savedProductsDescription =>
      'المنتجات التي قمت بحفظها لشرائها لاحقاً';

  @override
  String get noFavoriteProducts => 'ليس لديك منتجات مفضلة بعد';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsHeadingDescription =>
      'ابقَ على اطلاع بأحدث تحديثات طلباتك وحجوزاتك';

  @override
  String get bestTiresInIraq => 'أفضل إطارات في العراق';

  @override
  String get chooseYourPerfectTire => 'اختر إطارك المناسب لصيف العراق';

  @override
  String get chooseYourPerfectTireDescription =>
      'اختيارات مدروسة تمنحك قيادة آمنة ومريحة طوال الصيف.';

  @override
  String get youDontHaveNotifications => 'ليس لديك أي إشعارات';

  @override
  String get markAsRead => 'تعليم كمقروء';

  @override
  String get markAllAsRead => 'تعليم الكل كمقروء';

  @override
  String get webProfileWelcome => 'مرحبا';

  @override
  String get webProfileAddresses => 'العناوين';

  @override
  String get webProfileSettings => 'الإعدادات';

  @override
  String get profileLogout => 'تسجيل الخروج';

  @override
  String get bookNewService => 'حجز خدمة جديدة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get upcomingBookings => 'الحجوزات القادمة';

  @override
  String get primaryAddress => 'العنوان الأساسي';

  @override
  String get profileFullName => 'الاسم الكامل';

  @override
  String get profilePhoneNumber => 'رقم الهاتف';

  @override
  String get edit => 'تعديل';

  @override
  String get profilePersonalInformation => 'البيانات الشخصية';

  @override
  String get recentOrders => 'آخر الطلبات';

  @override
  String get noReservationYet => 'لا توجد حجوزات بعد';

  @override
  String get noAddressYet => 'لم تقم بإضافة عنوان بعد';

  @override
  String get manageAddressesDescription => 'إدارة عناوين التوصيل الخاصة بك';

  @override
  String get savedAddresses => 'العناوين المحفوظة';

  @override
  String get addAddress => 'إضافة عنوان';

  @override
  String get defaultAddress => 'عنوان افتراضي';

  @override
  String get setAsDefaultAddress => 'تعيين كعنوان افتراضي';

  @override
  String get setAsDefaultAddressWarning =>
      'هل أنت متأكد من تعيين هذا العنوان كعنوان افتراضي؟';

  @override
  String get set => 'تعيين';

  @override
  String get removeAddress => 'حذف العنوان';

  @override
  String get removeAddressWarning =>
      'هل أنت متأكد من حذف هذا العنوان؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get remove => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get city => 'المدينة';

  @override
  String get selectCity => 'اختر المدينة';

  @override
  String get selectCityIsRequired => 'اختيار المدينة مطلوب';

  @override
  String get selectGovernorateIsRequired => 'اختيار المحافظة مطلوب';

  @override
  String get theAddressIsRequired => 'العنوان مطلوب';

  @override
  String get theAddressMustBeMoreThen12Character =>
      'يجب أن يكون العنوان أكثر من 12 حرفًا';

  @override
  String get profileFullAddress => 'العنوان بالتفصيل';

  @override
  String get profileFullAddressPlaceholder =>
      'أدخل الشارع، رقم الدار، أقرب نقطة دالة لموقعك...';

  @override
  String get createAddress => 'إضافة عنوان';

  @override
  String get accountSettings => 'إعدادات الحساب';

  @override
  String get accountSettingsDescription =>
      'إدارة معلوماتك الشخصية وإعدادات الأمان';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get securityAndPassword => 'الأمان وكلمة المرور';

  @override
  String get profileConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get notificationSettings => 'إعدادات الإشعارات';

  @override
  String get orderUpdates => 'تحديثات الطلبات';

  @override
  String get orderUpdatesDescription => 'احصل على إشعارات حول حالة طلباتك';

  @override
  String get offersAndDiscounts => 'العروض والتخفيضات';

  @override
  String get offersAndDiscountsDescription =>
      'استقبل إشعارات حول العروض الخاصة';

  @override
  String get newsletter => 'النشرة البريدية';

  @override
  String get newsletterDescription => 'احصل على أحدث الأخبار والمنتجات';

  @override
  String get smsMessages => 'رسائل SMS';

  @override
  String get smsMessagesDescription => 'استقبل رسائل نصية للتحديثات المهمة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get passwordsMustMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get passwordConfirmationRequired => 'تأكيد كلمة المرور مطلوب';

  @override
  String get passwordMinLength =>
      'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل';

  @override
  String get emailMaxLength => 'يجب ألا يزيد البريد الإلكتروني عن 120 حرفًا';

  @override
  String get nameMaxLength => 'يجب ألا يزيد الاسم عن 120 حرفًا';

  @override
  String get nameMinLength => 'يجب أن يتكون الاسم من 6 أحرف على الأقل';

  @override
  String get emailPlaceholderProfile => 'example@example.com';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get authLogin => 'تسجيل الدخول';

  @override
  String get authRegister => 'إنشاء حساب';

  @override
  String get authWelcome => 'مرحبا';

  @override
  String get enterEmailOrPhoneNumber => 'أدخل بريدك الإلكتروني أو رقم هاتفك';

  @override
  String get enterPassword => 'أدخل كلمة المرور';

  @override
  String get enterFullName => 'أدخل اسمك الكامل';

  @override
  String get enterPhoneNumber => 'أدخل رقم هاتفك';

  @override
  String get enterEmail => 'أدخل بريدك الإلكتروني';

  @override
  String get confirmYourPassword => 'أكد كلمة المرور';

  @override
  String get enterAddress => 'أدخل عنوانك';

  @override
  String get logoutTitle => 'تسجيل الخروج';

  @override
  String get logoutWarning =>
      'هل أنت متأكد أنك تريد تسجيل الخروج؟ ستتم إعادة توجيهك إلى الصفحة الرئيسية.';

  @override
  String get logoutConfirm => 'تسجيل الخروج';

  @override
  String get logoutCancel => 'إلغاء';

  @override
  String get testimonials0 =>
      'أفضل خدمة إطارات في بغداد. دقة في المواعيد وأسعار منافسة جداً. الموازنة بالليزر فرقت كتير في قيادة السيارة.';

  @override
  String get testimonials1 =>
      'الضمان حقيقي فعلاً. كان عندي مشكلة بسيطة في أحد الإطارات وتم استبداله فوراً بدون أي تعقيدات. أنصح بالتعامل معهم';

  @override
  String get testimonials2 =>
      'تجربة شراء سهلة جداً من الموقع الإلكتروني. حجزت الموعد ورحت الفرع ركبت في أقل من ربع ساعة. شكراً تير ماكس';

  @override
  String get journey0Title => 'اختر الخدمة';

  @override
  String get journey0Desc => 'تصفح خدماتنا وحدد ما تحتاجه.';

  @override
  String get journey1Title => 'حدد الموعد';

  @override
  String get journey1Desc => 'اختر الوقت المناسب لك بدقة.';

  @override
  String get journey2Title => 'احضر لمركزنا';

  @override
  String get journey2Desc => 'سنكون بانتظارك في مركز الخدمة.';

  @override
  String get journey3Title => 'استلم سيارتك';

  @override
  String get journey3Desc => 'استلم سيارتك جاهزة مع ضمان الخدمة.';

  @override
  String get whyChoose0Title => 'خبراء معتمدون';

  @override
  String get whyChoose0Desc => 'فريق عمل مدرب دولياً.';

  @override
  String get whyChoose1Title => 'أجهزة حديثة';

  @override
  String get whyChoose1Desc => 'أحدث تكنولوجيا الفحص.';

  @override
  String get whyChoose2Title => 'سرعة في التنفيذ';

  @override
  String get whyChoose2Desc => 'نحترم وقتك الثمين.';

  @override
  String get whyChoose3Title => 'ضمان على الخدمة';

  @override
  String get whyChoose3Desc => 'ثقة تمتد لما بعد الصيانة.';

  @override
  String get whyChoose4Title => 'دقة عالية';

  @override
  String get whyChoose4Desc => 'إتقان في أدق التفاصيل.';

  @override
  String get features0Title => 'تذكيرات ذكية';

  @override
  String get features0Desc => 'ننبهك بمواعيد تبديل الزيت والإطارات تلقائياً.';

  @override
  String get features1Title => 'دعم فني 24/7';

  @override
  String get features1Desc => 'خبراء جاهزون للرد على استفساراتك في أي وقت.';

  @override
  String get features2Title => 'فحوصات مجانية';

  @override
  String get features2Desc => 'فحص ضغط الهواء وسلامة الإطارات مجاناً لعملائنا.';

  @override
  String get features3Title => 'ضمان ممتد';

  @override
  String get features3Desc => 'نوفر لك راحة البال مع باقات الضمان الحقيقية.';

  @override
  String get privacyPolicyDescription =>
      'في Tire Max Iraq، نلتزم بحماية خصوصيتك وضمان أمان بياناتك الشخصية. توضح هذه السياسة كيفية تعاملنا مع معلوماتك بكل شفافية ودقة.';

  @override
  String get dataCollection => 'جمع البيانات';

  @override
  String get dataCollectionDescription =>
      'نقوم بجمع المعلومات التي تقدمها لنا مباشرة عند استخدام خدماتنا، بما في ذلك:';

  @override
  String get vehicleData =>
      'بيانات المركبة: نوع السيارة، قياس الإطارات، وتاريخ الصيانة.';

  @override
  String get paymentInformation =>
      'معلومات الدفع: تفاصيل المعاملات المالية (تتم معالجتها عبر قنوات مشفرة).';

  @override
  String get locationData =>
      'الموقع الجغرافي: لتقديم خدمات المساعدة على الطريق وتحديد أقرب فرع.';

  @override
  String get howWeUseInformation => 'كيفية استخدام المعلومات';

  @override
  String get howWeUseInformationDescription =>
      'نستخدم بياناتك لتحسين تجربة قيادتك، وتخصيص العروض التقنية، وضمان سلامة إطاراتك من خلال تنبيهات الصيانة الدورية. نحن لا نقوم ببيع بياناتك لأطراف ثالثة لأغراض تسويقية.';

  @override
  String get dataProtection => 'حماية البيانات';

  @override
  String get dataProtectionDescription =>
      'نطبق بروتوكولات تشفير عسكرية (AES-256) لحماية قواعد بياناتنا. يتم تقييد الوصول إلى المعلومات الشخصية فقط للموظفين الذين يحتاجون إليها لخدمتك.';

  @override
  String get userRights => 'حقوق المستخدم';

  @override
  String get userRightsDescription =>
      'لديك الحق الكامل في الوصول إلى بياناتك، تصحيحها، أو طلب مسحها نهائياً من أنظمتنا. يمكنك أيضاً الاعتراض على معالجة بياناتك في أي وقت.';

  @override
  String get havePrivacyQuestions => 'هل لديك استفسارات حول الخصوصية؟';

  @override
  String get havePrivacyQuestionsDescription =>
      'فريقنا القانوني والتقني جاهز للإجابة على جميع تساؤلاتك.';

  @override
  String get termsAndConditionsDescription =>
      'مرحباً بكم في تاير ماكس العراق. تحكم هذه الشروط والأحكام استخدامك لموقعنا وخدماتنا. من خلال الوصول إلى خدماتنا، فإنك توافق على الالتزام بهذه البنود بالكامل.';

  @override
  String get introductionParagraph1 =>
      'هذه الاتفاقية تبرم بينك وبين \"تاير ماكس العراق\". تسري هذه الشروط على جميع الزوار والمستخدمين وغيرهم ممن يصلون إلى الخدمة أو يستخدمونها.';

  @override
  String get introductionParagraph2 =>
      'يرجى قراءة هذه الشروط بعناية قبل البدء في استخدام الموقع. إذا كنت لا توافق على أي جزء من الشروط، فلا يجوز لك الوصول إلى الخدمة.';

  @override
  String get informationAccuracy => 'دقة المعلومات';

  @override
  String get informationAccuracyDescription =>
      'يجب أن تكون جميع المعلومات المقدمة عند التسجيل دقيقة وحديثة وكاملة.';

  @override
  String get accountSecurity => 'أمن الحساب';

  @override
  String get accountSecurityDescription =>
      'أنت مسؤول عن الحفاظ على سرية كلمة المرور الخاصة بك وعن جميع الأنشطة التي تحدث تحت حسابك.';

  @override
  String get purchasesAndPaymentsParagraph1 =>
      'نحن نحتفظ بالحق في رفض أو إلغاء طلبك في أي وقت لأسباب معينة بما في ذلك على سبيل المثال لا الحصر: توفر المنتج، أخطاء في وصف أو سعر المنتج، أو خطأ في طلبك.';

  @override
  String get purchasesAndPaymentsParagraph2 =>
      'يتم الدفع بالدينار العراقي حسب سعر الصرف المعلن في المتجر.';

  @override
  String get purchasesAndPaymentsParagraph3 =>
      'نستخدم بوابات دفع آمنة ومشفرة لضمان حماية بياناتك المالية.';

  @override
  String get warrantiesDescription =>
      'جميع الإطارات المباعة من خلال تاير ماكس العراق تأتي مع ضمان المصنع ضد العيوب المصنعية. مدة الضمان وشروطه تختلف حسب العلامة التجارية والموديل. لا يشمل الضمان الأضرار الناتجة عن:';

  @override
  String get misuse => 'سوء الاستخدام';

  @override
  String get incorrectInstallation => 'التركيب الخاطئ خارج مراكزنا';

  @override
  String get improperStorage => 'التخزين غير السليم';

  @override
  String get limitationOfLiabilityParagraph1 =>
      'في أي حال من الأحوال، لن تكون تاير ماكس العراق أو مدراؤها أو موظفوها أو شركاؤها مسؤولين عن أي أضرار غير مباشرة أو عرضية أو خاصة أو تبعية أو عقابية، بما في ذلك على سبيل المثال لا الحصر، خسارة الأرباح أو البيانات أو الاستخدام أو السمعة الطيبة.';

  @override
  String get limitationOfLiabilityParagraph2 =>
      'نحن نسعى لتقديم أدق المعلومات، ولكننا لا نضمن خلو الموقع من الأخطاء التقنية أو المطبعية.';

  @override
  String get lastUpdated => 'تاريخ آخر تحديث: 20 مايو 2024';

  @override
  String get contactMessageSent => 'تم إرسال رسالتك. سنتواصل معك قريباً.';

  @override
  String get inquirySubject => 'موضوع الاستفسار';

  @override
  String get inquiryAboutPrices => 'استفسار عن الأسعار';

  @override
  String get message => 'الرسالة';

  @override
  String get howCanWeHelpYouToday => 'كيف يمكننا مساعدتك اليوم؟';

  @override
  String get sendMessage => 'إرسال الرسالة';

  @override
  String get orContactImmediatelyVia => 'أو تواصل فوراً عبر:';

  @override
  String get required => 'الرقم المرجعي ورقم الهاتف مطلوبان';

  @override
  String get notFound => 'لا يوجد طلب أو حجز بهذه البيانات';

  @override
  String get error => 'حدث خطأ، يرجى المحاولة مرة أخرى';

  @override
  String get title => 'تتبع طلبك أو حجزك';

  @override
  String get description =>
      'أدخل الرقم المرجعي ورقم الهاتف المستخدم عند الطلب.';

  @override
  String get reference => 'الرقم المرجعي';

  @override
  String get track => 'تتبع';

  @override
  String get address => 'العنوان';

  @override
  String get price => 'السعر';

  @override
  String get cancelBookingWarning => 'لن تتمكن من استعادة الحجز بعد إلغائه.';

  @override
  String get keepBooking => 'الاحتفاظ بالحجز';

  @override
  String get rescheduleBooking => 'إعادة جدولة الحجز';

  @override
  String get rescheduleBookingWarning =>
      'ستؤدي إعادة الجدولة إلى إلغاء حجزك الحالي. هل أنت متأكد؟';

  @override
  String get status => 'الحالة';

  @override
  String get headerBookNow => 'احجز الآن';

  @override
  String get now => 'الآن!';

  @override
  String get phoneNumberMaxLength => 'يجب ألا يزيد رقم الهاتف عن 20 رقمًا';

  @override
  String get clearCartQuestion => 'تفريغ السلة؟';

  @override
  String get clearCartBody => 'سيتم إزالة جميع المنتجات من سلتك.';

  @override
  String get clear => 'تفريغ';

  @override
  String get clearCartTooltip => 'تفريغ السلة';

  @override
  String get bookYourCarService => 'احجز خدمة سيارتك';

  @override
  String get whyChoosePrefix => 'لماذا تختار ';

  @override
  String get bookingDetail => 'تفاصيل الحجز';

  @override
  String get phoneLabel => 'الهاتف';

  @override
  String get dateAndTime => 'التاريخ والوقت';

  @override
  String get couldNotCancelBooking => 'تعذّر إلغاء الحجز.';

  @override
  String get couldNotRescheduleBooking => 'تعذّرت إعادة جدولة الحجز.';

  @override
  String get noServicesAvailable => 'لا توجد خدمات متاحة.';

  @override
  String get noBranchesAvailable => 'لا توجد فروع متاحة.';

  @override
  String get selectADate => 'اختر التاريخ';

  @override
  String get ongoingAssistancePrefix => 'دعم مستمر، ';

  @override
  String get privacyPersonalInformation =>
      'المعلومات الشخصية: الاسم، عنوان البريد الإلكتروني، ورقم الهاتف.';

  @override
  String get legalSectionIntroduction => 'مقدمة';

  @override
  String get legalSectionUserObligations => 'التزامات المستخدم';

  @override
  String get legalSectionPurchasesAndPayments => 'المشتريات والمدفوعات';

  @override
  String get legalSectionWarranties => 'الضمانات';

  @override
  String get legalSectionLimitationOfLiability => 'حدود المسؤولية';

  @override
  String minutesCount(int count) {
    return '$count دقيقة';
  }

  @override
  String get couldNotCancelOrder => 'تعذّر إلغاء الطلب.';

  @override
  String get bookingFailed => 'فشل الحجز.';

  @override
  String get couldNotPlaceOrder => 'تعذّر إتمام الطلب.';

  @override
  String get pleaseFillRequiredFields => 'يرجى ملء جميع الحقول المطلوبة.';

  @override
  String get phoneMax20 => 'يجب ألا يتجاوز رقم الهاتف 20 رقماً';

  @override
  String get addressMax255 => 'يجب ألا يتجاوز العنوان 255 حرفاً';

  @override
  String get setAsDefault => 'تعيين كافتراضي';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get nameMax120 => 'يجب ألا يتجاوز الاسم 120 حرفاً';

  @override
  String get phoneMax30 => 'يجب ألا يتجاوز رقم الهاتف 30 حرفاً';

  @override
  String get subjectRequired => 'الموضوع مطلوب';

  @override
  String get subjectMax190 => 'يجب ألا يتجاوز الموضوع 190 حرفاً';

  @override
  String get messageRequired => 'الرسالة مطلوبة';

  @override
  String get messageMax5000 => 'يجب ألا تتجاوز الرسالة 5000 حرف';

  @override
  String get errTimeout => 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.';

  @override
  String get errConnection =>
      'تعذّر الاتصال بالخادم. تحقق من اتصالك بالإنترنت.';

  @override
  String get errCancelled => 'تم إلغاء الطلب.';

  @override
  String get errBadCertificate => 'تعذّر إنشاء اتصال آمن.';

  @override
  String get errSomethingWrongTryAgain => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get errUnexpected => 'حدث خطأ غير متوقع.';

  @override
  String get somethingWentWrongPeriod => 'حدث خطأ ما.';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusConfirmed => 'مؤكد';

  @override
  String get statusComplete => 'مكتمل';

  @override
  String get statusRescheduled => 'أعيدت جدولته';

  @override
  String get statusPaid => 'مدفوع';

  @override
  String get statusFailed => 'فشل';

  @override
  String get iqdLabel => 'د.ع';

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String get bookingNotesHint => 'مثال: يرجى فحص توازن العجلات أيضاً';

  @override
  String get trafficAccidents => 'الحوادث المرورية';

  @override
  String get viewCart => 'عرض السلة';

  @override
  String get addToFavoritesLabel => 'أضف إلى المفضلة';

  @override
  String get removeFromFavoritesLabel => 'إزالة من المفضلة';

  @override
  String get emptyStateDefaultTitle => 'لا يوجد شيء هنا بعد';

  @override
  String resultsCount(int count) {
    return '$count نتيجة';
  }

  @override
  String get sectionDescription => 'الوصف';

  @override
  String get sectionSpecs => 'المواصفات';

  @override
  String get sectionWarranty => 'الضمان';

  @override
  String get noReviews => 'لا توجد تقييمات بعد';

  @override
  String get productCopied => 'تم نسخ تفاصيل المنتج';

  @override
  String get shareProduct => 'مشاركة';

  @override
  String durationMinutes(int n) {
    return '$n دقيقة';
  }

  @override
  String get loadMoreFailed => 'تعذر تحميل المزيد من المنتجات';

  @override
  String get next => 'التالي';

  @override
  String get copyReference => 'نسخ';

  @override
  String get referenceCopied => 'تم نسخ الرقم المرجعي';

  @override
  String get undo => 'تراجع';

  @override
  String get itemRemoved => 'تمت إزالة المنتج';

  @override
  String get haveOfferCode => 'لديك رمز عرض؟';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجات',
      one: 'منتج واحد',
    );
    return '$_temp0';
  }

  @override
  String stepProgress(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get viewOrder => 'عرض الطلب';

  @override
  String get profileSectionActivity => 'نشاطي';

  @override
  String get profileSectionAccount => 'الحساب';

  @override
  String get profileSectionSupport => 'الدعم والمعلومات القانونية';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsEarlier => 'سابقاً';

  @override
  String get filterUpcoming => 'القادمة';

  @override
  String get orderProgress => 'تقدّم الطلب';

  @override
  String get bookingProgress => 'تقدّم الحجز';

  @override
  String get orderStepPlaced => 'تم الطلب';

  @override
  String get splashTagline => 'إطارات وبطاريات وخدمة احترافية';

  @override
  String get onbTitle1 => 'أفضل الإطارات بأفضل الأسعار';

  @override
  String get onbBody1 =>
      'تصفح أفضل الماركات واعثر على الإطار المناسب لسيارتك حسب المقاس أو المركبة.';

  @override
  String get onbTitle2 => 'احجز الخدمة في دقائق';

  @override
  String get onbBody2 => 'احجز تركيب الإطارات والبطاريات في أقرب فرع إليك.';

  @override
  String get onbTitle3 => 'توصيل سريع أو استلام من الفرع';

  @override
  String get onbBody3 => 'ادفع أونلاين أو بالتقسيط وتابع كل طلب لحظة بلحظة.';

  @override
  String get onbSkip => 'تخطي';

  @override
  String get onbNext => 'التالي';

  @override
  String get onbGetStarted => 'ابدأ الآن';

  @override
  String get compareTitle => 'المقارنة';

  @override
  String get compareEmpty => 'أضف منتجات لمقارنتها جنباً إلى جنب.';

  @override
  String get compareBrowse => 'تصفح المنتجات';

  @override
  String get compareClear => 'مسح الكل';

  @override
  String get compareRemove => 'إزالة';

  @override
  String get compareAdd => 'أضف للمقارنة';

  @override
  String get compareRemoveLabel => 'إزالة من المقارنة';

  @override
  String get compareFull => 'قارن 3 إطارات كحد أقصى';

  @override
  String get compareBrand => 'الماركة';

  @override
  String get compareSize => 'المقاس';

  @override
  String get comparePrice => 'السعر';

  @override
  String get compareLoadIndex => 'مؤشر الحمولة';

  @override
  String get compareSpeedRating => 'تصنيف السرعة';

  @override
  String get compareUsage => 'الاستخدام';

  @override
  String get compareStock => 'التوفر';

  @override
  String get compareWarranty => 'الضمان';

  @override
  String get compareInStock => 'متوفر';

  @override
  String get compareOutOfStock => 'غير متوفر';

  @override
  String get payInInstallments => 'الدفع بالتقسيط';

  @override
  String get installmentsDescription => 'ادفع مقدماً والباقي شهرياً';

  @override
  String get installmentPlan => 'خطة التقسيط';

  @override
  String get downPayment => 'الدفعة المقدمة';

  @override
  String get numberOfMonths => 'عدد الأشهر';

  @override
  String get dueToday => 'المستحق اليوم';

  @override
  String get proofOfDownPayment => 'إثبات الدفعة المقدمة';

  @override
  String get transferDownPaymentTo =>
      'حوّل الدفعة المقدمة إلى الحساب أدناه ثم ارفع الإيصال.';

  @override
  String transferTotalTo(String amount) {
    return 'حوّل مبلغ $amount إلى هذا الحساب ثم أرسل الإيصال عبر واتساب.';
  }

  @override
  String get bankName => 'اسم البنك';

  @override
  String get accountName => 'اسم الحساب';

  @override
  String get accountNumber => 'رقم الحساب';

  @override
  String get uploadProof => 'ارفع الإيصال (JPG / PNG)';

  @override
  String get bankDetailsUnavailable => 'بيانات الحساب البنكي غير متاحة حالياً.';

  @override
  String get proofRequired => 'يرجى رفع إيصال التحويل';

  @override
  String get proofTooLarge => 'يجب ألا يتجاوز حجم الإيصال 5 ميجابايت';

  @override
  String monthsCount(int count) {
    return '$count شهر';
  }

  @override
  String monthlyTimes(int months) {
    return '$months × شهرياً';
  }

  @override
  String invalidDownPayment(int percent) {
    return 'يجب أن تكون الدفعة المقدمة $percent% على الأقل وأقل من الإجمالي';
  }

  @override
  String minDownPayment(String amount) {
    return 'الحد الأدنى: $amount';
  }

  @override
  String get journeyChooseService => 'اختر الخدمة';

  @override
  String get journeyChooseServiceDesc => 'تصفح خدماتنا وحدد ما تحتاجه.';

  @override
  String get journeySchedule => 'حدد الموعد';

  @override
  String get journeyScheduleDesc => 'اختر الوقت المناسب لك بدقة.';

  @override
  String get journeyVisit => 'احضر لمركزنا';

  @override
  String get journeyVisitDesc => 'سنكون بانتظارك في مركز الخدمة.';

  @override
  String get journeyPickUp => 'استلم سيارتك';

  @override
  String get journeyPickUpDesc => 'استلم سيارتك جاهزة مع ضمان الخدمة.';

  @override
  String get certifiedExperts => 'خبراء معتمدون';

  @override
  String get certifiedExpertsDescription => 'فريق عمل مدرب دولياً.';

  @override
  String get advancedEquipment => 'أجهزة حديثة';

  @override
  String get advancedEquipmentDescription => 'أحدث تكنولوجيا الفحص.';

  @override
  String get fastTurnaround => 'سرعة في التنفيذ';

  @override
  String get fastTurnaroundDescription => 'نحترم وقتك الثمين.';

  @override
  String get serviceWarranty => 'ضمان على الخدمة';

  @override
  String get serviceWarrantyDescription => 'ثقة تمتد لما بعد الصيانة.';

  @override
  String get exceptionalPrecision => 'دقة عالية';

  @override
  String get exceptionalPrecisionDescription => 'إتقان في أدق التفاصيل.';

  @override
  String get testimonial1 =>
      'أفضل خدمة إطارات في بغداد. دقة في المواعيد وأسعار منافسة جداً. الموازنة بالليزر فرقت كتير في قيادة السيارة.';

  @override
  String get testimonial2 =>
      'الضمان حقيقي فعلاً. كان عندي مشكلة بسيطة في أحد الإطارات وتم استبداله فوراً بدون أي تعقيدات. أنصح بالتعامل معهم';

  @override
  String get testimonial3 =>
      'تجربة شراء سهلة جداً من الموقع الإلكتروني. حجزت الموعد ورحت الفرع ركبت في أقل من ربع ساعة. شكراً تير ماكس';

  @override
  String get testimonialName1 => 'أحمد محمد';

  @override
  String get testimonialName2 => 'أحمد محمد';

  @override
  String get testimonialName3 => 'أحمد محمد';

  @override
  String get testimonialCity1 => 'بغداد';

  @override
  String get testimonialCity2 => 'بغداد';

  @override
  String get testimonialCity3 => 'بغداد';

  @override
  String get payCod => 'الدفع عند الاستلام';

  @override
  String get payBankTransfer => 'تحويل بنكي';

  @override
  String get payOnline => 'الدفع الإلكتروني';

  @override
  String get writeAReview => 'أضف تقييمك';

  @override
  String get yourRating => 'تقييمك';

  @override
  String get yourComment => 'تعليقك';

  @override
  String get commentPlaceholder => 'شاركنا رأيك حول هذا المنتج...';

  @override
  String get submitReview => 'إرسال التقييم';

  @override
  String get reviewSubmittedPendingApproval =>
      'تم إرسال التقييم وهو بانتظار الموافقة';

  @override
  String get footerCompanyDescription =>
      'نحن ملتزمون بتقديم أعلى مستويات الجودة في خدمات الإطارات وصيانة السيارات لعملائنا في العراق، مع ماركات عالمية وأداء مضمون.';

  @override
  String get quickLinks => 'روابط سريعة';

  @override
  String get aboutUs => 'من نحن';

  @override
  String get serviceCenter => 'مركز الصيانة';

  @override
  String get footerAddress => 'بغداد، الكرادة، شارع السعدون';

  @override
  String get allRightsReserved =>
      '© ٢٠٢٤ تایير ماكس العراق. جميع الحقوق محفوظة';

  @override
  String get aboutTireMax => 'عن تايرماكس';

  @override
  String get followUs => 'تابعنا';

  @override
  String get explore => 'استكشف';

  @override
  String get bookAtTheCenter => 'احجز في المركز';

  @override
  String get compareProfileEntry => 'مقارنة المنتجات';

  @override
  String installmentPlanMonths(int months) {
    return 'خطة التقسيط · $months شهر';
  }

  @override
  String get monthlyInstallment => 'القسط الشهري';

  @override
  String get viewPaymentProof => 'عرض إثبات الدفع';

  @override
  String get workingHours => 'ساعات العمل';

  @override
  String get paymentMethodRequired => 'اختيار طريقة الدفع مطلوب';

  @override
  String get notesMax500 => 'يجب ألا تتجاوز الملاحظات 500 حرف';

  @override
  String get whyPointsTitle => 'ليش تختار تاير ماكس؟';

  @override
  String get whyQualityTitle => 'جودة المنتجات';

  @override
  String get whyQualityText =>
      'إطارات وبطاريات أصلية من أفضل الماركات العالمية.';

  @override
  String get whyPricesTitle => 'أسعار منافسة';

  @override
  String get whyPricesText => 'أسعار عادلة وخصومات حقيقية وإمكانية التقسيط.';

  @override
  String get whyWarrantyTitle => 'ضمان حقيقي';

  @override
  String get whyWarrantyText => 'ضمان المصنع والوكالة على كل منتج.';

  @override
  String get whyEquipmentTitle => 'أجهزة أمريكية';

  @override
  String get whyEquipmentText => 'تركيب وموازنة بأحدث الأجهزة الأمريكية.';

  @override
  String get whyInstallTitle => 'تركيب وبلص مجاني';

  @override
  String get whyInstallText => 'تركيب احترافي وموازنة (بلص) مجانية.';

  @override
  String get whyAfterSalesTitle => 'خدمات ما بعد البيع';

  @override
  String get whyAfterSalesText => 'نبقى وياك بعد الشراء للفحص والمتابعة.';

  @override
  String get brandsTitle => 'العلامات التجارية';

  @override
  String get installTitle => 'اشترِ الآن وقسّط على أشهر';

  @override
  String installDesc(String months) {
    return 'قسّط مشترياتك على $months أشهر. احسب قسطك الشهري من الأسفل.';
  }

  @override
  String get installPrice => 'سعر المشتريات';

  @override
  String get installMonths => 'عدد الأشهر';

  @override
  String get installDown => 'الدفعة الأولى';

  @override
  String get installMonthly => 'القسط الشهري';

  @override
  String get installNote =>
      'تقدير تقريبي؛ تُؤكَّد الشروط النهائية عند إتمام الطلب.';

  @override
  String get hotOffers => 'أقوى العروض والخصومات';

  @override
  String get bestSellers => 'الأكثر مبيعاً';

  @override
  String get ourServices => 'خدمات تاير ماكس';

  @override
  String get bookAppointment => 'احجز موعد';

  @override
  String get ourBranches => 'فروعنا';

  @override
  String get viewMap => 'عرض على الخريطة';

  @override
  String get reviewsTitle => 'آراء زبائننا';

  @override
  String get googleReviews => 'شاهد تقييماتنا على Google';

  @override
  String get articlesTitle => 'مقالات وفيديوهات';

  @override
  String get readMore => 'اقرأ المزيد';

  @override
  String get saveAmount => 'وفّر';

  @override
  String get endsIn => 'ينتهي خلال';

  @override
  String get unitDays => 'ي';

  @override
  String get unitHours => 'س';

  @override
  String get unitMinutes => 'د';

  @override
  String get unitSeconds => 'ث';

  @override
  String get expertTitle => 'تحدث مع خبير الإطارات';

  @override
  String get callNow => 'اتصل الآن';

  @override
  String get whatsappLabel => 'واتساب';

  @override
  String get noArticles => 'لا توجد مقالات بعد';

  @override
  String get productionYear => 'سنة الإنتاج';

  @override
  String reviewsCount(int count) {
    return '$count تقييم';
  }

  @override
  String get selectQuantity => 'اختر الكمية';

  @override
  String get buyNow => 'اشترِ الآن';

  @override
  String get aboutTagline =>
      'تاير ماكس — شريكك الموثوق للإطارات والبطاريات وخدمات التركيب في العراق';

  @override
  String get aboutStoryTitle => 'قصتنا';

  @override
  String get aboutStatYears => 'سنوات خبرة';

  @override
  String get aboutStatBrands => 'علامة تجارية';

  @override
  String get aboutStatCustomers => 'عميل سعيد';

  @override
  String get aboutStatGovernorates => 'محافظة نخدمها';

  @override
  String get aboutVisionTitle => 'رؤيتنا';

  @override
  String get aboutVisionText =>
      'أن نكون الوجهة الأولى للعناية بالمركبة في العراق.';

  @override
  String get aboutQualityTitle => 'الجودة والضمان';

  @override
  String get aboutQualityText =>
      'منتجات أصلية بضمان الوكيل وخدمة ما بعد البيع.';

  @override
  String get aboutExpertsTitle => 'خبراء التركيب';

  @override
  String get aboutExpertsText =>
      'فنيون مدربون وأجهزة أمريكية حديثة لتركيب دقيق.';

  @override
  String get aboutCtaTitle => 'جاهز لتجهيز سيارتك؟';

  @override
  String get aboutShop => 'تسوّق الإطارات';

  @override
  String get aboutBook => 'احجز موعد';

  @override
  String get aboutUsTitle => 'من نحن';

  @override
  String get freeInstallation => 'تركيب مجاني';

  @override
  String get homeHeadline => 'ما الذي تحتاجه لسيارتك اليوم؟';

  @override
  String get homeOffers => 'العروض';

  @override
  String get homeLimitedTime => 'لفترة محدودة';

  @override
  String get homeFreeInstallDesc => 'عند شراء أربعة إطارات';

  @override
  String get homeBookInMinute => 'احجز خلال دقيقة';

  @override
  String get homeBookServiceTitle => 'احجز صيانة سيارتك';

  @override
  String get homeBookServiceDesc =>
      'اختر الخدمة والفرع والموعد المناسب — بدون انتظار.';

  @override
  String get homeTrackOrderDesc => 'أدخل رقم الطلب ورقم الهاتف';

  @override
  String get homeWelcome => 'أهلاً بك في TireMax';

  @override
  String productWarrantyMonths(int months) {
    return 'ضمان $months شهر';
  }

  @override
  String get productFastDelivery => 'توصيل سريع';

  @override
  String get noiseLevel => 'مستوى الضوضاء';

  @override
  String get tireWeight => 'الوزن';

  @override
  String get customerRating => 'تقييم العملاء';

  @override
  String get inStockOnly => 'المتوفر فقط';

  @override
  String get usageSummer => 'صيفي';

  @override
  String get usageWinter => 'شتوي';

  @override
  String get usageAllSeason => 'لجميع الفصول';

  @override
  String get usageAllTerrain => 'لجميع التضاريس';

  @override
  String get expertOpinion => 'رأي الخبير';

  @override
  String upToDb(String n) {
    return 'حتى $n ديسيبل';
  }

  @override
  String starsUp(String n) {
    return '$n نجوم فأكثر';
  }

  @override
  String soldCount(String n) {
    return 'بيع منه $n';
  }

  @override
  String viewsCount(String n) {
    return '$n مشاهدة';
  }

  @override
  String fittingTime(int n) {
    return 'التركيب نحو $n دقيقة';
  }

  @override
  String get tmShellMyCar => 'سيارتي';

  @override
  String get tmShellAccount => 'حسابي';

  @override
  String get tmShellCompare => 'المقارنة';

  @override
  String get tmShellFavorites => 'المفضلة';

  @override
  String get tmShellNotifications => 'التنبيهات';

  @override
  String get tmShellClose => 'إغلاق';

  @override
  String get tmShellNeedHelp => 'تحتاج مساعدة؟';

  @override
  String get tmHelpTitle => 'شلون نكدر نساعدك؟';

  @override
  String get tmHelpBody =>
      'إذا محتار بالقياس، دز صورة الأرقام على جنب التاير للخبير.';

  @override
  String get tmHelpOpen => 'فتح واتساب';

  @override
  String get tmHelpNote =>
      'راح يفتح رقم تاير ماكس الفعلي. تقدر تعدل الرسالة قبل الإرسال.';

  @override
  String get tmHelpHello => 'هلا تاير ماكس، ';

  @override
  String get tmHelpDefault => 'أريد مساعدة باختيار التاير المناسب';

  @override
  String tmHelpMyCar(String car) {
    return '، سيارتي $car';
  }

  @override
  String get tmCarShow => 'اعرض الإطارات';

  @override
  String get tmCarEdit => 'تعديل';

  @override
  String get tmCarDelete => 'حذف';

  @override
  String get tmCarDeleted => 'حذفنا سيارتك';

  @override
  String get tmCmpAdd => '+ قارن';

  @override
  String get tmCmpAdded => '✓ في المقارنة';

  @override
  String get tmCardInStock => 'متوفر';

  @override
  String get tmCardOutOfStock => 'غير متوفر';

  @override
  String get tmCardPerUnit => 'للقطعة';

  @override
  String get tmCardPriceLater => 'السعر عند التوفر';

  @override
  String get tmCardChooseQty => 'اختار الكمية';

  @override
  String get tmCardAddToCart => 'أضف للسلة';

  @override
  String get tmCardDetails => 'التفاصيل';

  @override
  String get tmCardAskNote => 'السعر غير معروض حاليا';

  @override
  String get tmCardAskPrice => 'اسأل عن السعر';

  @override
  String tmCardAskLead(String name, String size) {
    return 'أريد أسأل عن $name $size، شكد سعره؟';
  }

  @override
  String get tmFinderMake => 'الماركة';

  @override
  String get tmFinderModel => 'الموديل';

  @override
  String get tmFinderYear => 'السنة';

  @override
  String get tmFinderConfirmed => 'المقاس المؤكد';

  @override
  String get tmFinderChoose => 'اختار';

  @override
  String get tmFinderSave => 'احفظ وابحث';

  @override
  String get tmFinderNote =>
      'اختار المقاس من دليل السيارة. الموديل وحده ما يكفي لتأكيد التوافق.';

  @override
  String get tmAlertStock => 'بلغني لما يتوفر';

  @override
  String get tmAlertPrice => 'نبهني لو السعر نزل';

  @override
  String get tmAlertActive => 'تنبيه مفعّل · إدارة';

  @override
  String get tmAlertUnavailable => 'غير متوفر';

  @override
  String get tmAlertPriceSoon => 'السعر قيد التحديث';

  @override
  String get tmAlertAsk => 'توافق تستلم تنبيه على واتساب لهذا المنتج بس؟';

  @override
  String get tmAlertAskSize =>
      'توافق تستلم تنبيه على واتساب لهذا المنتج بنفس المقاس بس؟';

  @override
  String get tmAlertPhone => 'رقم واتساب';

  @override
  String get tmAlertPhoneInvalid => 'اكتب رقم موبايل عراقي صحيح';

  @override
  String get tmAlertNote => 'رسالة وحدة فقط، وبعدها ينغلق التنبيه.';

  @override
  String get tmAlertAgree => 'أوافق على التنبيه';

  @override
  String get tmAlertDone => 'تم الاشتراك بالتنبيه';

  @override
  String get tmAlertDoneStock => 'نبلغك على واتساب أول ما يرجع للمخزون.';

  @override
  String get tmAlertDonePrice => 'نبلغك على واتساب إذا نزل السعر.';

  @override
  String get tmAlertCancelled => 'تم إلغاء الاشتراك';

  @override
  String get tmAlertCancel => 'إلغاء الاشتراك';

  @override
  String get tmAlertOk => 'تم';

  @override
  String get tmAlertError => 'تعذر حفظ التنبيه. حاول مرة ثانية.';

  @override
  String get tmPagesHome => 'الرئيسية';

  @override
  String get tmPagesWa => 'احچي ويانا على واتساب';

  @override
  String get tmPagesShopTires => 'تسوق الإطارات';

  @override
  String get tmPagesBranchServices => 'خدمات الفرع';

  @override
  String get tmPagesContactUs => 'تواصل معنا';

  @override
  String get tmPagesAskTeam => 'اسأل الفريق';

  @override
  String get tmPagesServicesCrumb => 'الخدمات';

  @override
  String get tmPagesServicesTitle => 'خدمات الصيانة والتركيب';

  @override
  String get tmPagesServicesAll => 'الكل';

  @override
  String get tmPagesServicesTires => 'إطارات';

  @override
  String get tmPagesServicesBatteries => 'بطاريات';

  @override
  String get tmPagesServicesCheck => 'فحص';

  @override
  String tmPagesServicesMinutes(Object n) {
    return '$n دقيقة';
  }

  @override
  String get tmPagesServicesBook => 'احجز الآن';

  @override
  String get tmPagesServicesDetails => 'تفاصيل الخدمة';

  @override
  String tmPagesServicesDetailsOf(Object name) {
    return 'تفاصيل $name';
  }

  @override
  String get tmPagesServicesIncludes => 'شنو تشمل الخدمة؟';

  @override
  String get tmPagesServicesBrowseTires => 'تصفح الإطارات';

  @override
  String get tmPagesServicesBrowseBatteries => 'تصفح البطاريات';

  @override
  String get tmPagesServicesBookYours => 'احجز موعدك';

  @override
  String get tmPagesServicesAllServices => 'كل الخدمات';

  @override
  String tmPagesServicesToday(Object from, Object to) {
    return 'اليوم $from – $to';
  }

  @override
  String get tmPagesServicesClosedToday => 'مغلق اليوم';

  @override
  String get tmPagesServicesEmpty => 'ماكو خدمات متاحة حاليا.';

  @override
  String get tmPagesServicesLead => 'أريد أحجز خدمة بالفرع';

  @override
  String tmPagesServicesLeadOne(Object name) {
    return 'أريد أستفسر عن خدمة $name';
  }

  @override
  String get tmPagesServicesEmptyGroup => 'ماكو خدمات بهذا القسم حاليا.';

  @override
  String get tmPagesBookBranch => 'الفرع';

  @override
  String get tmPagesBookName => 'الاسم الكامل';

  @override
  String get tmPagesBookNamePh => 'مثال، علي أحمد';

  @override
  String get tmPagesBookPhone => 'رقم الموبايل';

  @override
  String get tmPagesBookDay => 'اليوم';

  @override
  String get tmPagesBookHour => 'الساعة بتوقيت البصرة';

  @override
  String get tmPagesBookPickHour => 'اختار الساعة';

  @override
  String get tmPagesBookNoSlots =>
      'ماكو مواعيد متاحة بهذا اليوم. اختار يوم ثاني.';

  @override
  String get tmPagesBookConfirm => 'تأكيد الحجز';

  @override
  String get tmPagesBookSending => 'جاري الحجز…';

  @override
  String get tmPagesBookPendingTitle => 'حجزك بانتظار تأكيد الفرع';

  @override
  String get tmPagesBookReference => 'رقم الحجز';

  @override
  String get tmPagesBookDone => 'تم';

  @override
  String get tmPagesAboutCareTitle => 'العناية بالإطارات';

  @override
  String get tmPagesAboutCareText =>
      'فريقنا يراجع القياس وياك ويقدم خدمات التركيب والموازنة وضبط الزوايا بأجهزة أمريكية. شوف تفاصيل كل خدمة قبل حجز موعدك.';

  @override
  String get tmPagesAboutBatteryTitle => 'البطاريات وخدمة ما بعد البيع';

  @override
  String get tmPagesAboutBatteryText =>
      'نساعدك تتأكد من مواصفات بطاريتك قبل الشراء. ولأي سؤال عن الضمان، جهز اسم المنتج ورقم طلبك حتى يقدر الفريق يتابع وياك.';

  @override
  String get tmPagesAboutIntro =>
      'من فرعنا في الشارع التجاري بالبصرة، نساعدك تختار الإطارات والبطاريات المناسبة لسيارتك. نوفر التركيب في المركز والتوصيل لمحافظات العراق.';

  @override
  String get tmPagesArticlesTitle => 'المقالات';

  @override
  String get tmPagesArticlesLabel => 'مقالات ونصائح';

  @override
  String get tmPagesArticlesReadGuide => 'اقرأ الدليل';

  @override
  String get tmPagesArticlesRead => 'اقرأ المقال';

  @override
  String get tmPagesArticlesEmpty => 'ماكو مقالات منشورة حاليا.';

  @override
  String get tmPagesArticlesWatch => 'شوف الفيديو';

  @override
  String get tmPagesArticlesCrumb => 'دليل السائق';

  @override
  String get tmPagesArticlesCatTires => 'دليل الإطارات';

  @override
  String get tmPagesArticlesCatBatteries => 'دليل البطاريات';

  @override
  String get tmPagesArticlesCatGuide => 'دليل سريع';

  @override
  String get tmPagesContactTitle => 'تواصل معنا';

  @override
  String get tmPagesContactBranch => 'الفرع الرئيسي';

  @override
  String get tmPagesContactMap => 'افتح الخريطة';

  @override
  String get tmPagesContactPhone => 'الرقم الموحد';

  @override
  String get tmPagesContactWhatsapp => 'واتساب';

  @override
  String get tmPagesContactEmail => 'البريد الإلكتروني';

  @override
  String get tmPagesContactFormTitle => 'شنو تحب تسألنا؟';

  @override
  String get tmPagesContactFormNote =>
      'اكتب استفسارك ويرجع لك فريق الفرع بأقرب وقت.';

  @override
  String get tmPagesContactName => 'الاسم الكامل';

  @override
  String get tmPagesContactNamePh => 'مثال، علي أحمد';

  @override
  String get tmPagesContactPhoneField => 'رقم الهاتف';

  @override
  String get tmPagesContactSubject => 'موضوع الاستفسار';

  @override
  String get tmPagesContactMessage => 'الرسالة';

  @override
  String get tmPagesContactMessagePh =>
      'اذكر موديل السيارة وسنة الصنع أو رقم الطلب';

  @override
  String get tmPagesContactSend => 'إرسال الرسالة';

  @override
  String get tmPagesContactSending => 'جاري الإرسال…';

  @override
  String get tmPagesContactSentTitle => 'وصلتنا رسالتك';

  @override
  String get tmPagesContactSentText =>
      'راح يتواصل وياك فريق تاير ماكس بأقرب وقت.';

  @override
  String get tmPagesContactAnother => 'إرسال رسالة ثانية';

  @override
  String get tmPagesContactTopicsSize => 'اختيار قياس الإطار';

  @override
  String get tmPagesContactTopicsBattery => 'بطارية السيارة';

  @override
  String get tmPagesContactTopicsOrder => 'طلب سابق أو ضمان';

  @override
  String get tmPagesContactTopicsBooking => 'حجز خدمة';

  @override
  String get tmPagesContactTopicsOther => 'استفسار آخر';

  @override
  String get tmPagesAlertsTitle => 'تنبيهاتي';

  @override
  String get tmPagesAlertsIntro =>
      'هنا تشوف تنبيهات التوفر ونزول السعر للمقاسات اللي اخترتها.';

  @override
  String get tmPagesAlertsEmpty => 'ما عندك تنبيهات مفعلة حاليا.';

  @override
  String get tmPagesAlertsStock => 'تنبيه التوفر مفعّل';

  @override
  String get tmPagesAlertsPrice => 'تنبيه نزول السعر مفعّل';

  @override
  String get tmPagesAlertsCancelFailed =>
      'ما قدرنا نلغي التنبيه. جرّب مرة ثانية.';

  @override
  String get tmPagesAlertsAccount => 'إشعارات الحساب';

  @override
  String get tmPagesAlertsNoAccount => 'ما عندك إشعارات بحسابك.';

  @override
  String get tmPagesAlertsMarkAll => 'تعليم الكل كمقروء';

  @override
  String get tmPagesAlertsUnread => 'جديد';

  @override
  String get tmPagesAlertsManage => 'إدارة التنبيهات والتذكيرات';

  @override
  String get tmPagesAlertsManageTitle => 'التذكيرات والتنبيهات';

  @override
  String get tmPagesAlertsCartTitle => 'السلة المتروكة';

  @override
  String get tmPagesAlertsCartRemind => 'ذكرني بسلتي على واتساب بعد يوم';

  @override
  String get tmPagesAlertsCartPhone => 'رقم الواتساب';

  @override
  String get tmPagesAlertsCartEmpty => 'ما عندك سلة بانتظار الشراء.';

  @override
  String get tmPagesAlertsCartNote =>
      'التذكير قبل إنشاء الطلب فقط. الطلب قيد التأكيد إله متابعة منفصلة.';

  @override
  String get tmPagesAlertsProductsTitle => 'تنبيهات المنتجات';

  @override
  String get tmPagesAlertsManageOne => 'إدارة التنبيه';

  @override
  String get tmPagesAccountTitle => 'حسابي';

  @override
  String get tmPagesAccountGuestTitle => 'حساب ضيف';

  @override
  String get tmPagesAccountGuestText =>
      'اختياراتك محفوظة بهالمتصفح. تقدر تشتري كضيف.';

  @override
  String get tmPagesAccountLogin => 'تسجيل الدخول';

  @override
  String get tmPagesAccountProducts => 'شوف المنتجات';

  @override
  String get tmPagesAccountFavorites => 'المفضلة';

  @override
  String get tmPagesAccountAlerts => 'تنبيهاتي';

  @override
  String get tmPagesAccountMyCar => 'سيارتي';

  @override
  String get tmPagesAccountTrack => 'تتبع طلبك';

  @override
  String get tmPagesAccountOrders => 'طلباتي';

  @override
  String get tmPagesAccountBookings => 'حجوزاتي';

  @override
  String get tmPagesAccountAddresses => 'عناويني';

  @override
  String get tmPagesAccountSettings => 'إعدادات الحساب';

  @override
  String get tmPagesAccountLogout => 'تسجيل الخروج';

  @override
  String get tmAccountHome => 'حسابي';

  @override
  String get tmAccountBack => 'رجوع';

  @override
  String get tmAccountPrev => 'السابق';

  @override
  String get tmAccountNext => 'التالي';

  @override
  String tmAccountPage(Object n, Object total) {
    return 'صفحة $n من $total';
  }

  @override
  String get tmAccountLoading => 'لحظة…';

  @override
  String tmAccountMoreItems(Object n) {
    return '+$n منتجات أخرى';
  }

  @override
  String get tmAccountNoOrdersHint => 'طلباتك تظهر هنا بعد ما تتسوق.';

  @override
  String get tmAccountShopNow => 'تسوق هسه';

  @override
  String get tmAccountNoBookingsHint => 'احجز خدمة وتابعها من هنا.';

  @override
  String get tmAccountUpcoming => 'القادمة';

  @override
  String get tmAccountPast => 'السابقة';

  @override
  String get tmAccountNothingHere => 'ماكو شي هنا بعد';

  @override
  String get tmAccountTracking => 'حالة الطلب';

  @override
  String get tmAccountBookingStatus => 'حالة الحجز';

  @override
  String get tmAccountTime => 'الوقت';

  @override
  String tmAccountStars(Object n) {
    return '$n من 5';
  }

  @override
  String get tmAccountNeedHelp => 'تحتاج مساعدة؟';

  @override
  String get tmAccountContact => 'تواصل ويانا';

  @override
  String get tmAccountSoon => 'قريبا';

  @override
  String get tmPagesVideo => 'شوف الفيديو';

  @override
  String get tmAccountLanguage => 'English';

  @override
  String get tmAccountOffers => 'العروض';

  @override
  String get tmAccountArticles => 'المقالات';

  @override
  String get tmAccountAbout => 'من نحن';

  @override
  String get tmAccountContactUs => 'تواصل معنا';

  @override
  String get tmAccountPrivacy => 'سياسة الخصوصية';

  @override
  String get tmAccountTerms => 'الشروط والأحكام';

  @override
  String get tmAccountFavorites => 'المفضلة';

  @override
  String get tmAccountAlerts => 'تنبيهاتي';

  @override
  String get tmAccountMyCar => 'سيارتي';

  @override
  String get tmAccountTrack => 'تتبع طلبك';

  @override
  String get tmAccountCompare => 'المقارنة';

  @override
  String get tmProductZoom => 'تكبير الصورة';

  @override
  String tmProductPhoto(int n) {
    return 'صورة $n';
  }

  @override
  String get tmProductPlay => '▶ عرض الصور';

  @override
  String get tmProductStop => 'إيقاف العرض';

  @override
  String get tmProductInStock => 'متوفر';

  @override
  String get tmProductOutOfStock => 'غير متوفر';

  @override
  String get tmProductFavorite => 'المفضلة';

  @override
  String get tmProductInCompare => '✓ في المقارنة';

  @override
  String get tmProductAddCompare => '+ قارن';

  @override
  String tmProductWarranty(int months) {
    return 'ضمان $months شهر';
  }

  @override
  String get tmProductPerPiece => 'للقطعة';

  @override
  String get tmProductPriceLater => 'السعر عند التوفر';

  @override
  String get tmProductQty => 'الكمية';

  @override
  String get tmProductFitIncluded => 'يشمل التركيب مجانا بالفرع';

  @override
  String get tmProductFitFree => 'تركيب مجاني بالفرع عند شراء 4 إطارات';

  @override
  String tmProductFitLeft(int stock) {
    return 'المتبقي $stock من هذا القياس';
  }

  @override
  String get tmProductGauge => 'اطلب الإطار مع مقياس ضغط الإطارات';

  @override
  String get tmProductGaugeNote => 'مقياس رقمي واحد للطلب';

  @override
  String get tmProductGaugeInCart => 'المقياس موجود بالسلة';

  @override
  String get tmProductGaugeAdded => 'مضاف';

  @override
  String get tmProductBatteryNote =>
      'تأكد من الأبعاد واتجاه الأقطاب قبل إتمام الطلب.';

  @override
  String get tmProductTotal => 'إجمالي الاختيار';

  @override
  String get tmProductBuyNow => 'اشتر الآن';

  @override
  String get tmProductAddToCart => 'أضف للسلة';

  @override
  String get tmProductSoldOut =>
      'هذا القياس نافد. نبلغك على واتساب من يرجع للمخزون.';

  @override
  String get tmProductOverStock =>
      'الكمية مع ما في السلة تتجاوز المخزون. عدّل الكمية هنا.';

  @override
  String get tmProductError => 'صار خطأ، حاول مرة ثانية.';

  @override
  String get tmProductWaTalk => 'احچي ويانا على واتساب';

  @override
  String get tmProductWaExpert => 'احچي ويا خبير';

  @override
  String get tmProductWaTire => 'احچي ويا خبير الإطارات';

  @override
  String get tmProductWaBattery => 'احچي ويا خبير البطاريات';

  @override
  String tmProductWaLead(String name, String size) {
    return 'أريد أسأل عن $name $size';
  }

  @override
  String tmProductWaQty(int q) {
    return '، العدد $q';
  }

  @override
  String get tmProductWaWhen => '، شوكت يتوفر؟';

  @override
  String get tmProductSame => 'أكو خيار ثاني بنفس المقاس';

  @override
  String get tmProductSameCompare => 'قارن السعر والضمان';

  @override
  String get tmProductJumpDesc => 'الوصف';

  @override
  String get tmProductJumpSpecs => 'المواصفات';

  @override
  String get tmProductJumpVideo => 'فيديو المنتج';

  @override
  String get tmProductJumpReviews => 'آراء الزبائن';

  @override
  String tmProductAbout(String name) {
    return 'عن $name';
  }

  @override
  String get tmProductStatWidth => 'عرض الإطار';

  @override
  String get tmProductStatAspect => 'نسبة ارتفاع الجنب';

  @override
  String get tmProductStatRim => 'رمز البناء والجنط';

  @override
  String get tmProductStatLoad => 'الحمولة والسرعة';

  @override
  String get tmProductStatVoltage => 'الجهد';

  @override
  String get tmProductStatCapacity => 'السعة';

  @override
  String get tmProductStatCca => 'تيار التشغيل البارد';

  @override
  String get tmProductStatCode => 'رمز الموديل';

  @override
  String get tmProductVideoTire => 'شوف التاير عن قرب';

  @override
  String get tmProductVideoBattery => 'تعرف على البطارية';

  @override
  String get tmProductVideoTireBody =>
      'طابق القياس المكتوب على ملصق باب السائق ويا الأرقام المعروضة هنا. إذا اختلفت الأرقام دز صورة الملصق حتى يساعدك الخبير.';

  @override
  String get tmProductVideoBatteryBody =>
      'دز صورة البطارية ومعلومات سيارتك حتى نراجع الأبعاد والأقطاب وياك.';

  @override
  String get tmProductSpecs => 'المواصفات والضمان';

  @override
  String get tmProductSpecSize => 'المقاس';

  @override
  String get tmProductSpecLoad => 'الحمولة والسرعة';

  @override
  String get tmProductSpecCapacity => 'السعة';

  @override
  String get tmProductSpecCca => 'تيار التشغيل';

  @override
  String get tmProductSpecWarranty => 'الضمان';

  @override
  String tmProductMonths(int months) {
    return '$months شهر';
  }

  @override
  String get tmProductDelivery => 'التوصيل والاستلام';

  @override
  String get tmProductDeliveryBody =>
      'حدد المحافظة لمعرفة أجور التوصيل، أو اختار موعدك بفرع البصرة.';

  @override
  String get tmProductDeliveryFit => 'تركيب 4 إطارات مجاني.';

  @override
  String get tmProductBranchDetails => 'تفاصيل الفرع';

  @override
  String get tmProductSvcTire => 'من التركيب إلى الميزانية';

  @override
  String get tmProductSvcTireBody =>
      'تختار الاستلام بالفرع؟ حدد موعد التركيب ويا طلبك، وشوف شنو يشمله العرض قبل إضافة خدمة ثانية.';

  @override
  String get tmProductSvcBattery => 'خدمات البطارية';

  @override
  String get tmProductSvcBatteryBody =>
      'احجز فحص النظام الكهربائي أو اختر خدمة تبديل البطارية من الفرع.';

  @override
  String get tmProductSvcGo => 'شوف الخدمة';

  @override
  String get tmProductPinBack => 'ارجع لاختيار الكمية';

  @override
  String tmProductPinQty(int q) {
    return 'الكمية $q';
  }

  @override
  String get tmProductPinGauge => ' + مقياس';

  @override
  String get tmProductPinEdit => ' · تعديل';

  @override
  String get tmProductRvTitle => 'تجارب الزبائن';

  @override
  String get tmProductRvAdd => '+ أضف تجربة';

  @override
  String get tmProductRvTabsLabel => 'نوع التجربة';

  @override
  String get tmProductRvTabsAll => 'الكل';

  @override
  String get tmProductRvTabsText => 'آراء مكتوبة';

  @override
  String get tmProductRvTabsChat => 'محادثات';

  @override
  String get tmProductRvTabsPhoto => 'صور';

  @override
  String get tmProductRvTabsVideo => 'فيديو';

  @override
  String get tmProductRvEmpty =>
      'بعد ماكو تجارب هنا. إذا اشتريت هذا المنتج، شاركنا تجربتك.';

  @override
  String tmProductRvStars(int n) {
    return '$n من 5';
  }

  @override
  String get tmProductRvZoom => 'تكبير ↗';

  @override
  String get tmProductRvChatCap => 'لقطة محادثة';

  @override
  String get tmProductRvPhotoCap => 'صورة من زبون';

  @override
  String get tmProductRvVideoCap => 'فيديو من زبون';

  @override
  String get tmProductRvCustomer => 'زبون تاير ماكس';

  @override
  String get tmProductRvClose => 'إغلاق';

  @override
  String get tmProductRvAddTitle => 'أضف تجربة';

  @override
  String get tmProductRvKind => 'نوع المحتوى';

  @override
  String get tmProductRvKindsText => 'رأي مكتوب';

  @override
  String get tmProductRvKindsChat => 'لقطة محادثة';

  @override
  String get tmProductRvKindsPhoto => 'صورة';

  @override
  String get tmProductRvKindsVideo => 'فيديو';

  @override
  String get tmProductRvRating => 'التقييم';

  @override
  String get tmProductRvBody => 'تجربتك';

  @override
  String get tmProductRvImage => 'اختر صورة JPG أو PNG أو WebP';

  @override
  String get tmProductRvVideo => 'اختر فيديو MP4 أو WebM';

  @override
  String get tmProductRvConsent =>
      'تأكد من موافقة صاحب المحتوى وإخفاء الأرقام والبيانات الشخصية قبل الإرسال.';

  @override
  String get tmProductRvPending =>
      'تجربتك تظهر على الموقع بعد مراجعتها من فريق تاير ماكس.';

  @override
  String get tmProductRvSubmit => 'إرسال التجربة';

  @override
  String get tmProductRvNeedBody => 'اكتب تجربتك أولا';

  @override
  String get tmProductRvBadFile => 'اختر ملف من الصيغ المذكورة';

  @override
  String get tmProductRvNotBought =>
      'إضافة التجربة متاحة للزبائن اللي استلموا هذا المنتج بطلب سابق.';

  @override
  String get tmProductRvSent => 'وصلتنا تجربتك. تظهر بعد المراجعة.';

  @override
  String get tmProductRvFailed => 'تعذر الإرسال. حاول مرة ثانية.';

  @override
  String get tmProductHelpBattery =>
      'دز صورة البطارية القديمة حتى نراجع المواصفات وياك.';

  @override
  String get tmProductSvcAll => 'كل الخدمات';

  @override
  String get tmProductFilm => 'فيديو المنتج';

  @override
  String get tmProductAskNote => 'السعر غير معروض حاليا';

  @override
  String get tmProductAskPrice => 'اسأل عن السعر';

  @override
  String get tmProductWaPrice => '، شكد سعره؟';

  @override
  String get tmProductAltsTitle => 'متوفر الآن بنفس المقاس';

  @override
  String get tmProductFaqTitle => 'أسئلة متكررة';

  @override
  String get tmProductFaqQ1 => 'شلون أتأكد من القياس؟';

  @override
  String get tmProductFaqA1 =>
      'طابق المقاس ومؤشري الحمولة والسرعة مع دليل السيارة أو ملصق باب السائق.';

  @override
  String get tmProductFaqAsk => 'اسأل الفريق';

  @override
  String get tmProductFaqQ2 => 'شلون أحجز تركيب؟';

  @override
  String get tmProductFaqA2 =>
      'اختار الاستلام والتركيب بالفرع عند إتمام الطلب، وحدد اليوم والساعة. يصير الحجز نهائي بعد تأكيد الفرع.';

  @override
  String get tmProductFaqQ3 => 'شكد أجور التوصيل؟';

  @override
  String get tmProductFaqA3 =>
      'اختار المحافظة وقت إتمام الطلب حتى تظهر الأجور قبل التأكيد.';

  @override
  String get tmProductRecent => 'شفت مؤخرا';

  @override
  String get tmCheckoutTitle => 'إتمام الطلب كضيف';

  @override
  String tmCheckoutTitleFor(Object name) {
    return 'إتمام الطلب · $name';
  }

  @override
  String get tmCheckoutHaveAccount => 'عندك حساب؟';

  @override
  String get tmCheckoutLogin => 'تسجيل الدخول';

  @override
  String get tmCheckoutN1 => '١';

  @override
  String get tmCheckoutN2 => '٢';

  @override
  String get tmCheckoutYourDetails => 'بياناتك';

  @override
  String get tmCheckoutName => 'الاسم';

  @override
  String get tmCheckoutNamePh => 'الاسم الكامل';

  @override
  String get tmCheckoutPhone => 'رقم الموبايل';

  @override
  String get tmCheckoutMethod => 'طريقة الاستلام';

  @override
  String get tmCheckoutShip => 'توصيل للعنوان';

  @override
  String get tmCheckoutBranchFit => 'استلام وتركيب بالفرع';

  @override
  String get tmCheckoutBranchPickup => 'استلام من الفرع';

  @override
  String get tmCheckoutBranch => 'الفرع';

  @override
  String get tmCheckoutDay => 'يوم الزيارة';

  @override
  String get tmCheckoutHour => 'الساعة';

  @override
  String get tmCheckoutLoading => 'لحظة…';

  @override
  String get tmCheckoutNoSlots => 'ماكو مواعيد متاحة بهاليوم، اختار يوم ثاني';

  @override
  String get tmCheckoutSlotNote => 'نثبت الموعد بعد مراجعة طلبك.';

  @override
  String tmCheckoutFitNote(Object fee) {
    return 'التركيب $fee للإطار ومجاني عند شراء ٤ إطارات.';
  }

  @override
  String get tmCheckoutSaved => 'عناويني المحفوظة';

  @override
  String get tmCheckoutSavedPick => 'اختر عنوان محفوظ';

  @override
  String get tmCheckoutGovernorate => 'المحافظة';

  @override
  String get tmCheckoutGovernoratePick => 'اختر المحافظة';

  @override
  String get tmCheckoutAddress => 'العنوان';

  @override
  String get tmCheckoutAddressPh => 'المنطقة والشارع وأقرب نقطة دالة';

  @override
  String tmCheckoutDeliveryDays(Object n) {
    return 'التوصيل المتوقع خلال $n أيام عمل.';
  }

  @override
  String get tmCheckoutSummary => 'ملخص الطلب';

  @override
  String get tmCheckoutEditCart => 'تعديل السلة';

  @override
  String get tmCheckoutCoupon => 'كوبون الخصم';

  @override
  String get tmCheckoutCouponApply => 'تطبيق';

  @override
  String get tmCheckoutCouponRemove => 'إزالة';

  @override
  String tmCheckoutCouponApplied(Object title) {
    return 'تم تطبيق الكود: $title';
  }

  @override
  String tmCheckoutCouponHint(Object code, Object percent) {
    return 'استخدم $code لخصم $percent٪ على الإطارات والبطاريات بأول طلب';
  }

  @override
  String get tmCheckoutCouponHintNext => 'أدخل كود الخصم إذا عندك';

  @override
  String get tmCheckoutSubtotal => 'المجموع الفرعي';

  @override
  String get tmCheckoutDiscount => 'الخصم';

  @override
  String get tmCheckoutShipping => 'الشحن';

  @override
  String get tmCheckoutFromBranch => 'استلام من الفرع';

  @override
  String get tmCheckoutPickGovernorate => 'اختر المحافظة';

  @override
  String get tmCheckoutFree => 'مجاني';

  @override
  String get tmCheckoutFitting => 'التركيب';

  @override
  String get tmCheckoutBeforeShipping => 'الإجمالي قبل الشحن';

  @override
  String get tmCheckoutTotal => 'الإجمالي';

  @override
  String get tmCheckoutPayment => 'طريقة الدفع';

  @override
  String get tmCheckoutCashDelivery => 'نقدا عند التسليم';

  @override
  String get tmCheckoutCashBranch => 'نقدا بالفرع';

  @override
  String get tmCheckoutBankAfter =>
      'حوّل المبلغ بعد تأكيد الطلب، وتلكى تفاصيل الحساب بصفحة الطلب.';

  @override
  String get tmCheckoutDueNow => 'المبلغ المطلوب';

  @override
  String get tmCheckoutDueDelivery => 'تدفعه عند التسليم';

  @override
  String get tmCheckoutDueBranch => 'تدفعه بالفرع';

  @override
  String get tmCheckoutDueInstallment => 'الدفعة الأولى اليوم';

  @override
  String get tmCheckoutConfirm => 'تأكيد الطلب';

  @override
  String get tmCheckoutSending => 'جاري إرسال الطلب…';

  @override
  String get tmCheckoutPaymobNote => 'بعد التأكيد نحولك لصفحة الدفع الآمن.';

  @override
  String get tmCheckoutFinishing => 'وصل طلبك، لحظة ونعرض لك التفاصيل…';

  @override
  String get tmCheckoutEmpty => 'سلتك فارغة';

  @override
  String get tmCheckoutBrowse => 'تصفح المتجر';

  @override
  String tmCheckoutServiceNotBooked(Object reason) {
    return 'تم الطلب، بس ما كدرنا نحجز الخدمة المضافة. $reason';
  }

  @override
  String get tmCheckoutFailed => 'صار خطأ، حاول مرة ثانية.';

  @override
  String tmCheckoutCouponAppliedWelcome(Object percent) {
    return 'تم تطبيق خصم $percent٪ على الإطارات والبطاريات';
  }

  @override
  String get tmCheckoutRemoveGauge => 'إزالة المقياس';

  @override
  String get tmCheckoutOfferOptional => 'إضافة اختيارية';

  @override
  String get tmCheckoutOfferBeforePrep => 'قبل تجهيز طلبك';

  @override
  String get tmCheckoutOfferNextTime => 'يفيدك ويا طلبك';

  @override
  String get tmCheckoutOfferAdded => 'تمت الإضافة';

  @override
  String get tmCheckoutOfferRemove => 'إزالة الإضافة';

  @override
  String get tmCheckoutOfferWithout => 'بدون الإضافة';

  @override
  String get tmCheckoutOfferWith => 'مع الإضافة';

  @override
  String get tmCheckoutOfferPass => 'متابعة الطلب بدون إضافات';

  @override
  String get tmCheckoutOfferNone => 'طلبك بدون إضافات';

  @override
  String get tmCheckoutOfferShow => 'عرض الإضافة';

  @override
  String get tmCheckoutOfferSetTitle => 'كمّل الطقم إلى ٤ إطارات';

  @override
  String tmCheckoutOfferAddSame(Object n) {
    return 'أضف $n من نفس الإطار';
  }

  @override
  String get tmCheckoutOfferAdd => 'أضف إلى الطلب';

  @override
  String get tmCheckoutOfferAddAfter => 'أضف إلى طلبي وأعد حساب الإجمالي';

  @override
  String get tmCheckoutOfferAlignSub =>
      'نضبط زوايا العجلات مع التركيب بنفس الموعد';

  @override
  String get tmCheckoutOfferElectricSub =>
      'اطمئن على نظام الشحن وقت استلام البطارية';

  @override
  String get tmCheckoutOfferGaugeSub => 'افحص ضغط الإطارات بنفسك قبل السفر';

  @override
  String get tmCheckoutOfferPayAtBranch => 'تدفع بالفرع';

  @override
  String get tmCheckoutOfferServicesHint => 'تحتاج خدمة ثانية بالفرع؟';

  @override
  String get tmCheckoutOfferServices => 'خدمات الفرع';

  @override
  String get tmCheckoutOfferViewGauge => 'شوف المنتج';

  @override
  String get tmCheckoutErrPhoneInvalid =>
      'أدخل رقم عراقي من 11 رقما يبدأ بـ 07 أو برمز +964';

  @override
  String get tmTrackStepReceived => 'استلمنا طلبك';

  @override
  String get tmTrackStepWaiting => 'بانتظار التأكيد';

  @override
  String get tmTrackStepConfirmed => 'تم تأكيد الطلب';

  @override
  String get tmTrackStepWaitingBranch =>
      'نراجع توفر المنتجات ونأكد وياك موعدك بالفرع.';

  @override
  String get tmTrackStepWaitingDelivery =>
      'نراجع توفر المنتجات ونأكد وياك عنوان التوصيل.';

  @override
  String get tmTrackStepPreparing => 'تجهيز الطلب';

  @override
  String get tmTrackStepPickup => 'الاستلام بالفرع';

  @override
  String get tmTrackStepDelivery => 'التوصيل لعنوانك';

  @override
  String get tmTrackTitle => 'تتبع طلبك';

  @override
  String get tmTrackIntro => 'اكتب رقم الطلب ورقم الموبايل حتى تشوف حالته.';

  @override
  String get tmTrackReference => 'رقم الطلب';

  @override
  String get tmTrackPhone => 'رقم الموبايل';

  @override
  String get tmTrackNotFound => 'ما لقينا طلب بهذا الرقم ورقم الموبايل.';

  @override
  String get tmTrackTracking => 'رقم الشحنة:';

  @override
  String get tmThanksTitle => 'تسلم على ثقتك بتاير ماكس';

  @override
  String get tmThanksReceived => 'طلبك وصلنا';

  @override
  String get tmThanksConfirmed => 'طلبك مؤكد';

  @override
  String get tmThanksCancelled => 'هذا الطلب ملغي';

  @override
  String get tmThanksNumber => 'طلب رقم';

  @override
  String get tmThanksPickupFit => 'استلام وتركيب';

  @override
  String get tmThanksPickup => 'استلام من الفرع';

  @override
  String tmThanksDeliverTo(Object place) {
    return 'توصيل إلى $place';
  }

  @override
  String get tmThanksTrack => 'تتبع الطلب';

  @override
  String get tmThanksHideTrack => 'إخفاء التتبع';

  @override
  String get tmThanksContinue => 'متابعة التسوق';

  @override
  String get tmThanksSignup => 'إنشاء حساب';

  @override
  String get tmThanksAccount => 'حسابي';

  @override
  String tmThanksVoucherTitle(Object percent) {
    return 'خصم $percent٪ لطلبك الجاي';
  }

  @override
  String get tmThanksVoucherCopy => 'نسخ الكوبون';

  @override
  String get tmThanksVoucherCopied => 'تم نسخ الكوبون';

  @override
  String get tmThanksVoucherManual => 'حدد الكود أعلاه وانسخه يدويا';

  @override
  String tmThanksVoucherTerms(Object date) {
    return 'على الإطارات والبطاريات مرة واحدة حتى $date، بدون جمعه مع خصم آخر.';
  }

  @override
  String get tmCartRemindCart => 'ذكرني بسلتي على واتساب بعد يوم';

  @override
  String get tmCartRemindPhone => 'رقم الواتساب';

  @override
  String get tmCartRemindPreview => 'معاينة التذكير';

  @override
  String get tmCartRemindTitle => 'التذكيرات والتنبيهات';

  @override
  String get tmCartRemindClose => 'إغلاق';

  @override
  String get tmCartRemindAbandoned => 'السلة المتروكة';

  @override
  String get tmCartRemindNoCart => 'ما عندك سلة بانتظار الشراء.';

  @override
  String get tmCartRemindBeforeOrder =>
      'التذكير قبل إنشاء الطلب فقط. الطلب قيد التأكيد إله متابعة منفصلة.';

  @override
  String get tmCartRemindFrom => 'تاير ماكس · واتساب';

  @override
  String get tmCartRemindStill => 'بعدك مهتم؟ حفظنا لك سلتك.';

  @override
  String get tmCartRemindBeforeShipping => 'الإجمالي قبل الشحن';

  @override
  String get tmCartRemindRestore => 'استرجاع السلة';

  @override
  String get tmCartRemindAlerts => 'تنبيهات المنتجات';

  @override
  String get tmCartRemindManage => 'إدارة التنبيه';

  @override
  String get tmCartRemindNoAlerts => 'ما عندك تنبيهات مفعلة حاليا.';

  @override
  String get tmCartTitle => 'سلة التسوق';

  @override
  String get tmCartEmpty => 'سلتك فارغة';

  @override
  String get tmCartRemove => 'حذف';

  @override
  String get tmCartCoupon => 'كوبون الخصم';

  @override
  String get tmCartApply => 'تطبيق';

  @override
  String get tmCartRemoveCoupon => 'إزالة';

  @override
  String tmCartDiscount(Object amount) {
    return 'خصم $amount';
  }

  @override
  String get tmCartBeforeShipping => 'الإجمالي قبل الشحن';

  @override
  String get tmCartCheckout => 'إتمام الطلب';

  @override
  String get tmCartContinue => 'متابعة التسوق';

  @override
  String get tmCartOverStock =>
      'الكمية مع ما في السلة تتجاوز المخزون. عدّل الكمية هنا.';

  @override
  String get tmCartUnavailable => 'غير متوفر حاليا، احذفه حتى تكمل الطلب';

  @override
  String tmThanksHelp(Object ref) {
    return 'أريد أسأل عن طلبي رقم $ref';
  }

  @override
  String get tmThanksWhatsapp => 'مساعدة عبر واتساب';

  @override
  String get tmCheckoutAddressShort =>
      'اكتب العنوان بتفصيل أكثر (أكثر من 12 حرف)';

  @override
  String get tmCheckoutRequired => 'هذا الحقل مطلوب';

  @override
  String get tmHomeEyebrow => 'تاير ماكس العراق';

  @override
  String get tmHomeTitle => 'تاير سيارتك';

  @override
  String get tmHomeTitleEm => 'على قياسك';

  @override
  String get tmHomeAdvDelivery => 'توصيل لكل العراق';

  @override
  String get tmHomeAdvFit => 'تركيب مجاني';

  @override
  String get tmHomeAdvWarranty => 'ضمان على الإطارات';

  @override
  String get tmHomeAvailable => 'إطارات متوفرة';

  @override
  String get tmHomeViewAll => 'عرض الكل';

  @override
  String get tmHomePromoFit => 'ركب إطاراتك بالفرع';

  @override
  String get tmHomePromoFitCta => 'احجز مع الطلب';

  @override
  String get tmHomePromoBattery => 'بطارية سيارتك';

  @override
  String get tmHomePromoBatteryCta => 'تصفح البطاريات';

  @override
  String get tmHomeGuide => 'دليل تاير ماكس';

  @override
  String get tmHomeAllArticles => 'كل المقالات';

  @override
  String get tmHomeArticleTag => 'دليل الإطارات';

  @override
  String get tmHomeTalkTitle => 'تريد نساعدك بالاختيار؟';

  @override
  String get tmHomeTalkBody => 'دز لنا صورة قياس التاير ونوع سيارتك.';

  @override
  String get tmHomeTalkCta => 'احچي ويا خبير الإطارات';

  @override
  String get tmHomeBySize => 'بالمقاس';

  @override
  String get tmHomeByVehicle => 'بالسيارة';

  @override
  String get tmHomeWhere => 'وين ألقى المقاس؟';

  @override
  String get tmHomeWidth => 'العرض';

  @override
  String get tmHomeRatio => 'الارتفاع';

  @override
  String get tmHomeRim => 'الجنط';

  @override
  String get tmHomeSearch => 'ابحث عن إطارات';

  @override
  String get tmHomeGuideTitle => 'على جانب التاير';

  @override
  String get tmHomeGuideBody =>
      'العرض 205 ملم، الارتفاع 55% من العرض والجنط 16 إنش. طابق المقاس والحمولة والسرعة مع دليل سيارتك.';

  @override
  String tmHomeWelcome(Object percent) {
    return 'خصم $percent% على أول طلب';
  }

  @override
  String tmHomeWelcomeActive(Object percent) {
    return 'تم تفعيل خصم $percent%';
  }

  @override
  String get tmHomeWelcomeActivate => 'فعّل الخصم';

  @override
  String get tmHomeWelcomeRemove => 'إزالة الخصم';

  @override
  String get tmHomeWelcomeDismiss => 'إغلاق العرض';

  @override
  String tmHomeWelcomeActivated(Object percent) {
    return 'خصم $percent% مفعّل لأول طلب';
  }

  @override
  String get tmHomeRecent => 'شفت مؤخرا';

  @override
  String get tmHomeFaqTitle => 'أسئلة متكررة';

  @override
  String get tmHomeFaqQ1 => 'شلون أتأكد من القياس؟';

  @override
  String get tmHomeFaqA1 =>
      'طابق المقاس ومؤشري الحمولة والسرعة مع دليل السيارة أو ملصق باب السائق.';

  @override
  String get tmHomeFaqAsk => 'اسأل الفريق';

  @override
  String get tmHomeFaqQ2 => 'شلون أحجز تركيب؟';

  @override
  String get tmHomeFaqA2 =>
      'اختار الاستلام والتركيب بالفرع عند إتمام الطلب، وحدد اليوم والساعة. يصير الحجز نهائي بعد تأكيد الفرع.';

  @override
  String get tmHomeFaqQ3 => 'شكد أجور التوصيل؟';

  @override
  String get tmHomeFaqA3 =>
      'اختار المحافظة وقت إتمام الطلب حتى تظهر الأجور قبل التأكيد.';

  @override
  String get tmStoreTiresOf => 'إطارات';

  @override
  String get tmStoreChangeSize => 'تغيير المقاس';

  @override
  String get tmStoreSortLabel => 'ترتيب النتائج';

  @override
  String get tmStoreSortDefault => 'كل النتائج';

  @override
  String get tmStoreSortPrice => 'الأقل سعرا';

  @override
  String get tmStoreSortStock => 'المتوفر فقط';

  @override
  String get tmStoreEmpty => 'ماكو منتج متوفر بهذا القياس.';

  @override
  String get tmStoreShowAll => 'عرض تنبيه التوفر';

  @override
  String get tmStoreBrowse => 'تصفح المتجر';

  @override
  String get tmStoreCmpTitle => 'مقارنة الإطارات';

  @override
  String get tmStoreCmpProduct => 'المنتج';

  @override
  String get tmStoreCmpSize => 'المقاس';

  @override
  String get tmStoreCmpRating => 'الحمولة والسرعة';

  @override
  String get tmStoreCmpWarranty => 'الضمان';

  @override
  String tmStoreCmpMonths(Object n) {
    return '$n أشهر';
  }

  @override
  String get tmStoreCmpUnitPrice => 'سعر القطعة';

  @override
  String get tmStoreCmpUnavailable => 'غير متوفر';

  @override
  String get tmStoreCmpView => 'عرض';

  @override
  String get tmStoreCmpMismatch =>
      'المقاسات مختلفة، راجع دليل السيارة قبل الاختيار.';

  @override
  String get tmStoreCmpMatch =>
      'طابق الحمولة والسرعة مع دليل السيارة قبل الشراء.';

  @override
  String get tmStoreCmpClear => 'مسح المقارنة';

  @override
  String get tmStoreCmpEmpty =>
      'اختار قارن على بطاقتين في المتجر حتى تشوف الفرق.';

  @override
  String get tmStoreCmpAll => 'كل الإطارات';

  @override
  String get tmFavEmpty =>
      'بعدك ما حفظت أي منتج. اضغط على القلب حتى ترجع له هنا.';

  @override
  String get tmFavBrowse => 'تصفح المتجر';

  @override
  String get tmFavAdded => 'انضاف للمفضلة';

  @override
  String get tmFavRemoved => 'انحذف من المفضلة';

  @override
  String get tmStoreTires => 'إطارات';

  @override
  String get tmStoreBatteries => 'بطاريات';

  @override
  String get tmPagesBrand => 'تاير ماكس العراق';

  @override
  String get tmAccountOrdersUnit => 'طلبات';

  @override
  String get tmAccountCancelReason => 'سبب الإلغاء';

  @override
  String get tmAccountRateTitle => 'قيّم منتجاتك';

  @override
  String get tmAccountRateText => 'تم تسليم طلبك. شاركنا رأيك في كل منتج.';

  @override
  String get tmAccountRated => 'تم التقييم';

  @override
  String get tmAccountRate => 'قيّم';

  @override
  String get tmAccountBookingText =>
      'استعرض جميع تفاصيل حجزك والخدمة وموعد الحجز.';

  @override
  String get tmAccountCarrier => 'شركة الشحن';

  @override
  String get tmAccountTrackingNo => 'رقم التتبع';

  @override
  String get tmAccountPhonePh => '07XX XXX XXXX';

  @override
  String get tmAccountPersonalInfo => 'المعلومات الشخصية';

  @override
  String get tmAccountNotes => 'ملاحظات';

  @override
  String get tmAccountForgot => 'نسيت كلمة المرور؟';

  @override
  String get tmAccountForgotMessage =>
      'مرحباً، نسيت كلمة مرور حسابي في موقع تاير ماكس وأحتاج مساعدة لإعادة تعيينها.';

  @override
  String tmCheckoutInstMin(Object percent) {
    return 'الحد الأدنى $percent%';
  }

  @override
  String get tmCheckoutInstMonthly => 'شهرياً';

  @override
  String tmCheckoutInstTransfer(Object amount) {
    return 'حوّل مبلغ $amount إلى الحساب أدناه ثم ارفع الإيصال.';
  }

  @override
  String get tmProductTitle => 'تفاصيل المنتج';
}
