// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TireMax';

  @override
  String get navHome => 'Home';

  @override
  String get navStore => 'Store';

  @override
  String get navServices => 'Services';

  @override
  String get navReservation => 'Reservation';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authEmailOrPhone => 'Email or phone number';

  @override
  String get authEmailOrPhoneRequired => 'Email or phone number is required';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordMinLength => 'Password must be at least 6 characters';

  @override
  String get authFullName => 'Full name';

  @override
  String get authFullNameRequired => 'Full name is required';

  @override
  String get authNameTooLong => 'Name is too long';

  @override
  String get authPhoneNumber => 'Phone number';

  @override
  String get authPhoneNumberRequired => 'Phone number is required';

  @override
  String get authPhoneTooLong => 'Phone number is too long';

  @override
  String get authEmailOptional => 'Email (optional)';

  @override
  String get authEmailTooLong => 'Email is too long';

  @override
  String get authInvalidEmail => 'Invalid email address';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authConfirmPasswordRequired => 'Please confirm your password';

  @override
  String get authPasswordsMustMatch => 'Passwords must match';

  @override
  String get authAddressOptional => 'Address (optional)';

  @override
  String get authAddressTooLong => 'Address is too long';

  @override
  String get profileTitle => 'Profile';

  @override
  String profileWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileAddresses => 'Addresses';

  @override
  String get profileMyOrders => 'My Orders';

  @override
  String get profileMyBookings => 'My Bookings';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageArabic => 'العربية';

  @override
  String get profilePrivacyPolicy => 'Privacy Policy';

  @override
  String get profileTerms => 'Terms & Conditions';

  @override
  String get profileLogOut => 'Log Out';

  @override
  String get profileLogOutConfirm => 'Are you sure you want to log out?';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonError => 'Something went wrong';

  @override
  String get commonEmpty => 'Nothing to show here yet';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonAddToCart => 'Add to cart';

  @override
  String get commonBuyNow => 'Buy now';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonBack => 'Back';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSubmit => 'Submit';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSearch => 'Search';

  @override
  String get cartTitle => 'Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartCheckout => 'Checkout';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartTotal => 'Total';

  @override
  String get cartQuantity => 'Quantity';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutShippingAddress => 'Shipping address';

  @override
  String get checkoutPaymentMethod => 'Payment method';

  @override
  String get checkoutPlaceOrder => 'Place order';

  @override
  String get checkoutOrderConfirmed => 'Order confirmed';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmpty => 'You haven\'t added any favorites yet';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'You have no notifications';

  @override
  String get homeGreeting => 'Find the right tires for your car';

  @override
  String get storeTitle => 'Store';

  @override
  String get servicesTitle => 'Services';

  @override
  String get reservationTitle => 'Reservation';

  @override
  String get whatsappChat => 'Chat on WhatsApp';

  @override
  String guestLinkedMessage(int orders, int bookings) {
    return 'We linked $orders previous order(s) and $bookings booking(s) to your account.';
  }

  @override
  String get controlStartsWith => 'Control starts with';

  @override
  String get theRightTire => 'The right tire';

  @override
  String get heroSubtitle =>
      'Shop, book, and install—all in one place, Powered by the latest global tire service technologies';

  @override
  String get watchVideo => 'Watch Video';

  @override
  String get chooseYourTireNow => 'Choose Your Tire Now';

  @override
  String get searchByVehicle => 'Search by Vehicle';

  @override
  String get searchBySize => 'Search by Size';

  @override
  String get model => 'Model';

  @override
  String get selectModel => 'Select Model';

  @override
  String get year => 'Year';

  @override
  String get selectYear => 'Select year';

  @override
  String get make => 'Make';

  @override
  String get selectMake => 'Select Make';

  @override
  String get width => 'Width';

  @override
  String get selectWidth => 'Select width';

  @override
  String get aspectRatio => 'Aspect Ratio';

  @override
  String get selectAspectRatio => 'Select Aspect Ratio';

  @override
  String get rimDiameter => 'Rim Diameter';

  @override
  String get selectRimDiameter => 'Select Rim Diameter';

  @override
  String get findYourTireNow => 'Find Your Tire Now';

  @override
  String get recommendedTiresForYou => 'Recommended Tires for You';

  @override
  String get recommendedOffersForYou => 'Recommended Offers for You';

  @override
  String get showAll => 'Show all';

  @override
  String get allInOneSolutionsForYourVehicle =>
      'All-in-One Solutions for Your Vehicle';

  @override
  String get allInOneDescription =>
      'Find everything your vehicle needs in one place, from premium tires and dependable batteries to expert maintenance and installation services.';

  @override
  String get maintenanceServices => 'Maintenance Services';

  @override
  String get batteryInstallation => 'Battery Installation';

  @override
  String get tireInstallation => 'Tire Installation';

  @override
  String get quickAndEasyBooking => 'Quick and Easy Booking';

  @override
  String get bookYourCarServiceNow => 'Book Your Car Service Now!';

  @override
  String get bookServiceDescription =>
      'Schedule your vehicle service instantly with our professional team.';

  @override
  String get smartBookingSystemWithoutConflicts =>
      'Smart Booking System with No Scheduling Conflicts';

  @override
  String get professionalMaintenanceBySpecializedTeam =>
      'Professional Maintenance by a Specialized Team';

  @override
  String get chooseAppointmentAndBranch =>
      'Select the Appointment Time and Branch That Suit You Best';

  @override
  String get bookServiceNow => 'Book Your Service Now';

  @override
  String get whyChooseTireMax => 'Why Choose TireMax';

  @override
  String get tireMax => 'TireMax';

  @override
  String get genuineWarranty => 'Genuine Warranty';

  @override
  String get genuineWarrantyDescription =>
      'Get up to three years of instant replacement warranty on all tires and batteries.';

  @override
  String get routineMaintenance => 'Routine Maintenance';

  @override
  String get quickTurnaround => 'Quick Turnaround';

  @override
  String get fastServiceDescription =>
      'Our experienced technicians and state-of-the-art equipment guarantee tire installation within minutes.';

  @override
  String get whatOurCustomersSay => 'What Our Customers Say';

  @override
  String get testimonialName => 'Ahmad Mohamed';

  @override
  String get testimonialCity => 'Baghdad';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get contactUsDescription =>
      'Do you have a question or want to book a service? Our expert team is always here to help you and ensure your vehicle performs at its best.';

  @override
  String get customerServiceNumber => 'Customer Service Number';

  @override
  String get email => 'Email';

  @override
  String get headOffice => 'Head Office';

  @override
  String get trackOrder => 'Track Order';

  @override
  String get store => 'Store';

  @override
  String get productCatalog => 'Product Catalog';

  @override
  String get offers => 'Offers';

  @override
  String get productCatalogDescription =>
      'Easily find the right tires and batteries for your vehicle.';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get filtersDescription =>
      'Use the filters to find the right product based on size, price, and brand.';

  @override
  String get priceRange => 'Price range';

  @override
  String get brand => 'Brand';

  @override
  String get searchPlaceholder => 'Search for tires, batteries, or brands...';

  @override
  String get search => 'Search';

  @override
  String get filterBy => 'Filter by';

  @override
  String get all => 'All';

  @override
  String get tires => 'Tires';

  @override
  String get batteries => 'Batteries';

  @override
  String get bestSeller => 'Best seller';

  @override
  String get newBadge => 'New';

  @override
  String get bestChoice => 'Best choice';

  @override
  String get specialOffer => 'Special offer';

  @override
  String get noProducts => 'No products available';

  @override
  String get unexpectedError => 'An unexpected error occurred';

  @override
  String get retry => 'Retry';

  @override
  String get addedToCart => 'Added to cart';

  @override
  String get priceIncludesInstallationAndBalancing =>
      'The price includes installation and wheel balancing in Basra.';

  @override
  String get shippingAvailableAllGovernorates =>
      'Shipping is available to all governorates.';

  @override
  String get size => 'Size';

  @override
  String get countryOfOrigin => 'Country of Origin';

  @override
  String get treadPattern => 'Tread Pattern';

  @override
  String get manufactureYear => 'Manufacture year';

  @override
  String get usageType => 'Usage type';

  @override
  String get loadAndSpeed => 'Load and speed';

  @override
  String get availability => 'Availability';

  @override
  String get availableNow => 'Available now';

  @override
  String get notAvailable => 'Not available';

  @override
  String get dualWarrantySystem => 'Dual warranty system';

  @override
  String get cca => 'CCA';

  @override
  String get sizeCode => 'Size code';

  @override
  String get batteryType => 'Battery type';

  @override
  String get voltageAndCapacity => 'Voltage and capacity';

  @override
  String get manufacturesWarranty => 'Manufacture\'s warranty';

  @override
  String get manufacturesWarrantyDescription =>
      'warranty against manufacturing defects for a';

  @override
  String get months => 'months';

  @override
  String get authorizedWarranty => 'Authorized Warranty';

  @override
  String get tireMaxExclusiveMaintenance =>
      'Exclusive periodic maintenance and follow-up services provided by TireMax agency.';

  @override
  String get userReviews => 'User reviews';

  @override
  String get total => 'Total';

  @override
  String get iraqiDinar => 'Iraqi Dinar';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get completeVehicleServices =>
      'Complete Vehicle Services & Maintenance';

  @override
  String get completeVehicleServicesDescription =>
      'We provide all your vehicle maintenance needs under one roof at Tire Max Iraq, delivering premium quality, precision, speed, and a genuine warranty with every service.';

  @override
  String get bookNow => 'Book Now';

  @override
  String get modernTechnology => 'Modern Technology';

  @override
  String get modernTechnologyDescription =>
      'Unmatched precision in every digital inspection.';

  @override
  String get serviceJourneyTitle => 'Your Service Journey in 4 Simple Steps';

  @override
  String get whyChooseTireMaxServices => 'Why Choose Tire Max?';

  @override
  String get dedicatedSupport => 'Dedicated Support';

  @override
  String get dedicatedSupportDescription =>
      'Ongoing assistance, even after purchase.';

  @override
  String get dedicatedSupportDescriptionHighlight => 'even after purchase.';

  @override
  String get customerCareDescription =>
      'At Tire Max, we treat your vehicle as if it were our own. Our advanced system keeps you informed and supported, helping you stay safe on the road.';

  @override
  String get customerSatisfaction => 'Customer Satisfaction';

  @override
  String get ctaTitle => 'Ready to Keep Your Vehicle in Top Condition?';

  @override
  String get ctaDescription =>
      'Don\'t wait for a breakdown. Book your service appointment today and enjoy peace of mind and safer driving on the road.';

  @override
  String get bookYourAppointmentNow => 'Book Your Appointment Now';

  @override
  String get myOrders => 'My Orders';

  @override
  String get youHave => 'You Have';

  @override
  String get orderWord => 'Orders';

  @override
  String get reservationWord => 'Reservations';

  @override
  String get processing => 'Processing';

  @override
  String get onTheWay => 'On the Way';

  @override
  String get delivered => 'Delivered';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get orderNumber => 'Order Number';

  @override
  String get viewDetails => 'View Details';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get manageBookingsDescription => 'Manage all your service bookings';

  @override
  String get noBookingYet => 'No bookings yet';

  @override
  String get bookingNumber => 'Booking Number';

  @override
  String get reschedule => 'Reschedule';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String get orderSummary => 'Order summary';

  @override
  String get grandTotal => 'Grand total';

  @override
  String get shippingFee => 'Shipping fee';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get needHelp => 'Need Help?';

  @override
  String get supportDescription =>
      'Our support team is available around the clock to answer your questions and assist you.';

  @override
  String get chatWithAnExpert => 'Talk to an Expert';

  @override
  String get orderConfirmedSuccessfully =>
      'Your order has been confirmed successfully.';

  @override
  String get orderConfirmationMessage =>
      'Thank you for choosing Tire Max. We have received your order and are preparing it with the utmost care.';

  @override
  String get orderReference => 'Order reference';

  @override
  String get createAccountToTrack =>
      'Create an account to track your orders and get faster checkout next time.';

  @override
  String get createAccountCta => 'Create an account';

  @override
  String get branchPickup => 'Branch Pickup';

  @override
  String get estimatedDeliveryDate => 'Estimated Delivery Date';

  @override
  String get deliveryStatus => 'Delivery status';

  @override
  String get businessDays => 'Business Days';

  @override
  String get readyForPickup => 'Ready for pickup';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get deliveryAddress => 'Delivery Address';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get orderDetailsDescription =>
      'View all your order details, delivery status, and payment information.';

  @override
  String get cancelOrder => 'Cancel Order';

  @override
  String get keepOrder => 'Keep Order';

  @override
  String get cancelOrderWarning =>
      'You won\'t be able to restore the order once it has been canceled.';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get shoppingCart => 'Shopping cart';

  @override
  String get emptyCart => 'Your cart is empty';

  @override
  String get goToShopping => 'Go to shopping';

  @override
  String get enterOfferCode => 'Enter offer code';

  @override
  String get apply => 'Apply';

  @override
  String get offerApplied => 'Offer applied';

  @override
  String get proceedToCheckout => 'Proceed to checkout';

  @override
  String get flexible72HourReturnGuarantee =>
      'Flexible 72-Hour Return Guarantee';

  @override
  String get easyReturnsAndExchangesDescription =>
      'Your satisfaction is protected! Enjoy easy returns and exchanges.';

  @override
  String get sixMonthAfterSalesSupport => '6-Month After-Sales Support';

  @override
  String get afterSalesSupportDescription =>
      'We\'re always here for you! Enjoy exceptional after-sales service.';

  @override
  String get checkout => 'Checkout';

  @override
  String get orderType => 'Order Type';

  @override
  String get delivery => 'Delivery';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get fullName => 'Full name';

  @override
  String get enterYourFullName => 'Enter your full name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get phoneNumberPlaceholder => '+98560054';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get emailPlaceholder => 'name@example.com';

  @override
  String get haveAnAccount => 'Have an account?';

  @override
  String get logIn => 'Log in';

  @override
  String get createAccountWithOrder => 'Create an account with this order';

  @override
  String get password => 'Password';

  @override
  String get passwordPlaceholder => 'Choose a password (min 6 characters)';

  @override
  String get branchLabel => 'Branch';

  @override
  String get selectBranch => 'Select branch';

  @override
  String get governorate => 'Governorate';

  @override
  String get selectGovernorate => 'Select governorate';

  @override
  String get fullAddress => 'Full address';

  @override
  String get fullAddressPlaceholder =>
      'Enter your street name, building or house number, and the nearest landmark...';

  @override
  String get notes => 'Notes';

  @override
  String get notesPlaceholder => 'Add notes';

  @override
  String get noPaymentMethodsAvailable => 'No payment methods available';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get confirmOrderDisclaimer =>
      'By clicking \'Confirm Order,\' you agree to the Terms and Conditions.';

  @override
  String get accountNotCreated =>
      'Your order was placed, but we couldn\'t create the account.';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get bookServiceAppointment => 'Book a Service Appointment';

  @override
  String get bookServiceAppointmentDescription =>
      'Choose the service and time that work best for you. We provide your vehicle with the highest level of care, precision, and efficiency.';

  @override
  String get chooseRequiredService => 'Choose the Service You Need';

  @override
  String get chooseNearestBranch => 'Choose the Branch Closest to You';

  @override
  String get chooseDateAndTime => 'Choose Your Preferred Date and Time';

  @override
  String get chooseDate => 'Choose a Date';

  @override
  String get chooseTime => 'Choose a Time';

  @override
  String get chooseDateFirst =>
      'Please select a date first to view available time slots.';

  @override
  String get noTimeAvailable =>
      'No available slots for this date. Please choose another date.';

  @override
  String get continueToConfirmation => 'Continue to Confirmation';

  @override
  String get bookingConfirmation => 'Booking Confirmation';

  @override
  String get reviewBookingDetails =>
      'Review your booking details before confirming.';

  @override
  String get bookingSummary => 'Booking Summary';

  @override
  String get service => 'Service';

  @override
  String get branch => 'Branch';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get estimatedCost => 'Estimated Cost';

  @override
  String get minute => 'Minute';

  @override
  String get free => 'Free';

  @override
  String get contactInformation => 'Contact information';

  @override
  String get confirmBookingButton => 'Confirm Booking';

  @override
  String get fullNameRequired => 'Full name is required';

  @override
  String get phoneRequired => 'Phone number is required';

  @override
  String get phoneInvalid =>
      'Enter a valid Iraqi phone number (e.g. 07701234567)';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get bookingDateInPast => 'Please choose a date and time in the future';

  @override
  String get bookingSuccess => 'Booking confirmed!';

  @override
  String get bookingReference => 'Booking reference';

  @override
  String get viewBooking => 'View booking';

  @override
  String get createAccountToTrackBookings =>
      'Create an account to track and manage your bookings.';

  @override
  String get importantNotes => 'Important Notes';

  @override
  String get arriveEarlyNote =>
      'Please arrive 10 minutes before your scheduled appointment.';

  @override
  String get lateArrivalNote =>
      'Late arrivals may result in your appointment being rescheduled.';

  @override
  String get modifyBookingNote =>
      'You may cancel or modify your booking up to 24 hours in advance.';

  @override
  String get chooseService => 'Choose a Service';

  @override
  String get chooseBranch => 'Choose a Branch';

  @override
  String get chooseAppointment => 'Choose an Appointment';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get step1 => 'Step 1';

  @override
  String get step2 => 'Step 2';

  @override
  String get step3 => 'Step 3';

  @override
  String get step4 => 'Step 4';

  @override
  String get chooseRequiredServiceDescription =>
      'Select the type of service required for your vehicle.';

  @override
  String get chooseThisService => 'Choose this service';

  @override
  String get chooseThisBranch => 'Choose this branch';

  @override
  String get selectedService => 'Selected Service';

  @override
  String get selectedBranch => 'Selected Branch';

  @override
  String get branchInformation => 'Branch Information';

  @override
  String get rate => 'Rate';

  @override
  String get km => 'KM';

  @override
  String get cost => 'Cost';

  @override
  String get duration => 'Duration';

  @override
  String get favorites => 'Favorites';

  @override
  String get savedProductsDescription => 'Products you\'ve saved for later.';

  @override
  String get noFavoriteProducts => 'You don\'t have favorite products yet';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsHeadingDescription =>
      'Stay up to date with the latest updates on your orders and bookings';

  @override
  String get bestTiresInIraq => 'Best Tires in Iraq';

  @override
  String get chooseYourPerfectTire =>
      'Choose the Right Tire for Iraq\'s Summer';

  @override
  String get chooseYourPerfectTireDescription =>
      'Carefully selected options that provide a safe and comfortable driving experience throughout the summer.';

  @override
  String get youDontHaveNotifications => 'You don\'t have any notifications';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get webProfileWelcome => 'Welcome';

  @override
  String get webProfileAddresses => 'Addresses';

  @override
  String get webProfileSettings => 'Settings';

  @override
  String get profileLogout => 'Log Out';

  @override
  String get bookNewService => 'Book a New Service';

  @override
  String get viewAll => 'View All';

  @override
  String get upcomingBookings => 'Upcoming Bookings';

  @override
  String get primaryAddress => 'Primary Address';

  @override
  String get profileFullName => 'Full Name';

  @override
  String get profilePhoneNumber => 'Phone Number';

  @override
  String get edit => 'Edit';

  @override
  String get profilePersonalInformation => 'Personal Information';

  @override
  String get recentOrders => 'Recent Orders';

  @override
  String get noReservationYet => 'No reservation yet';

  @override
  String get noAddressYet => 'You haven\'t added an address yet';

  @override
  String get manageAddressesDescription => 'Manage your delivery addresses';

  @override
  String get savedAddresses => 'Saved Addresses';

  @override
  String get addAddress => 'Add Address';

  @override
  String get defaultAddress => 'Default Address';

  @override
  String get setAsDefaultAddress => 'Set as Default Address';

  @override
  String get setAsDefaultAddressWarning =>
      'Are you sure you want to set this address as your default address?';

  @override
  String get set => 'Set';

  @override
  String get removeAddress => 'Remove Address';

  @override
  String get removeAddressWarning =>
      'Are you sure you want to remove this address? This action cannot be undone.';

  @override
  String get remove => 'Remove';

  @override
  String get cancel => 'Cancel';

  @override
  String get city => 'City';

  @override
  String get selectCity => 'Select City';

  @override
  String get selectCityIsRequired => 'City selection is required';

  @override
  String get selectGovernorateIsRequired => 'Governorate selection is required';

  @override
  String get theAddressIsRequired => 'Address is required';

  @override
  String get theAddressMustBeMoreThen12Character =>
      'The address must be more than 12 characters';

  @override
  String get profileFullAddress => 'Full Address';

  @override
  String get profileFullAddressPlaceholder =>
      'Enter your street name, house number, and nearest landmark...';

  @override
  String get createAddress => 'Add Address';

  @override
  String get accountSettings => 'Account Settings';

  @override
  String get accountSettingsDescription =>
      'Manage your personal information and security settings';

  @override
  String get profileEmail => 'Email Address';

  @override
  String get securityAndPassword => 'Security & Password';

  @override
  String get profileConfirmPassword => 'Confirm Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get orderUpdates => 'Order Updates';

  @override
  String get orderUpdatesDescription =>
      'Receive notifications about your order status';

  @override
  String get offersAndDiscounts => 'Offers & Discounts';

  @override
  String get offersAndDiscountsDescription =>
      'Receive notifications about special offers';

  @override
  String get newsletter => 'Newsletter';

  @override
  String get newsletterDescription => 'Get the latest news and product updates';

  @override
  String get smsMessages => 'SMS Messages';

  @override
  String get smsMessagesDescription =>
      'Receive text messages for important updates';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get passwordsMustMatch => 'Passwords must match';

  @override
  String get passwordConfirmationRequired =>
      'Password confirmation is required';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters long';

  @override
  String get emailMaxLength => 'Email must not exceed 120 characters';

  @override
  String get nameMaxLength => 'Name must not exceed 120 characters';

  @override
  String get nameMinLength => 'Name must be at least 6 characters long';

  @override
  String get emailPlaceholderProfile => 'example@example.com';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get authLogin => 'Login';

  @override
  String get authRegister => 'Register';

  @override
  String get authWelcome => 'Welcome';

  @override
  String get enterEmailOrPhoneNumber => 'Enter your email or phone number';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get enterFullName => 'Enter your full name';

  @override
  String get enterPhoneNumber => 'Enter your phone number';

  @override
  String get enterEmail => 'Enter your email';

  @override
  String get confirmYourPassword => 'Confirm your password';

  @override
  String get enterAddress => 'Enter your address';

  @override
  String get logoutTitle => 'Log out';

  @override
  String get logoutWarning =>
      'Are you sure you want to log out? You\'ll be redirected to the home page.';

  @override
  String get logoutConfirm => 'Log out';

  @override
  String get logoutCancel => 'Cancel';

  @override
  String get testimonials0 =>
      'The best tire service in Baghdad. Punctual appointments, highly competitive prices, and the laser wheel balancing made a noticeable difference in my driving experience.';

  @override
  String get testimonials1 =>
      'The warranty is truly genuine. I had a minor issue with one of the tires, and it was replaced immediately with no hassle at all. I highly recommend them.';

  @override
  String get testimonials2 =>
      'A very smooth purchase experience on the website. I booked an appointment and went to the branch, and my tires were installed in less than 15 minutes. Thank you, TireMax.';

  @override
  String get journey0Title => 'Choose a Service';

  @override
  String get journey0Desc => 'Browse our services and select the one you need.';

  @override
  String get journey1Title => 'Schedule Your Appointment';

  @override
  String get journey1Desc => 'Pick the date and time that work best for you.';

  @override
  String get journey2Title => 'Visit Our Service Center';

  @override
  String get journey2Desc => 'Our team will be ready to welcome you.';

  @override
  String get journey3Title => 'Pick Up Your Vehicle';

  @override
  String get journey3Desc =>
      'Collect your vehicle, fully serviced and backed by our service warranty.';

  @override
  String get whyChoose0Title => 'Certified Experts';

  @override
  String get whyChoose0Desc =>
      'Our internationally trained technicians deliver trusted expertise.';

  @override
  String get whyChoose1Title => 'Advanced Equipment';

  @override
  String get whyChoose1Desc => 'Powered by the latest inspection technology.';

  @override
  String get whyChoose2Title => 'Fast Turnaround';

  @override
  String get whyChoose2Desc =>
      'We value your time and complete services efficiently.';

  @override
  String get whyChoose3Title => 'Service Warranty';

  @override
  String get whyChoose3Desc => 'Confidence that extends beyond the repair.';

  @override
  String get whyChoose4Title => 'Exceptional Precision';

  @override
  String get whyChoose4Desc =>
      'Attention to every detail for outstanding results.';

  @override
  String get features0Title => 'Smart Reminders';

  @override
  String get features0Desc =>
      'Automatic reminders for oil changes and tire replacements.';

  @override
  String get features1Title => '24/7 Technical Support';

  @override
  String get features1Desc =>
      'Our experts are available anytime to answer your questions.';

  @override
  String get features2Title => 'Free Inspections';

  @override
  String get features2Desc =>
      'Complimentary tire pressure and tire safety checks for our customers.';

  @override
  String get features3Title => 'Extended Warranty';

  @override
  String get features3Desc =>
      'Enjoy added peace of mind with our genuine warranty plans.';

  @override
  String get privacyPolicyDescription =>
      'At Tire Max Iraq, we are committed to protecting your privacy and ensuring the security of your personal data. This policy explains how we handle your information with transparency and care.';

  @override
  String get dataCollection => 'Data Collection';

  @override
  String get dataCollectionDescription =>
      'We collect information that you provide directly to us when using our services, including:';

  @override
  String get vehicleData =>
      'Vehicle Data: Vehicle type, tire size, and maintenance history.';

  @override
  String get paymentInformation =>
      'Payment Information: Financial transaction details (processed through encrypted channels).';

  @override
  String get locationData =>
      'Location Data: To provide roadside assistance services and locate the nearest branch.';

  @override
  String get howWeUseInformation => 'How We Use Information';

  @override
  String get howWeUseInformationDescription =>
      'We use your data to improve your driving experience, personalize technical offers, and ensure tire safety through regular maintenance reminders. We do not sell your data to third parties for marketing purposes.';

  @override
  String get dataProtection => 'Data Protection';

  @override
  String get dataProtectionDescription =>
      'We implement military-grade encryption protocols (AES-256) to protect our databases. Access to personal information is restricted to employees who need it to serve you.';

  @override
  String get userRights => 'User Rights';

  @override
  String get userRightsDescription =>
      'You have the full right to access your data, correct it, or request its permanent deletion from our systems. You may also object to the processing of your data at any time.';

  @override
  String get havePrivacyQuestions => 'Have Questions About Privacy?';

  @override
  String get havePrivacyQuestionsDescription =>
      'Our legal and technical teams are ready to answer all your questions.';

  @override
  String get termsAndConditionsDescription =>
      'Welcome to Tire Max Iraq. These Terms and Conditions govern your use of our website and services. By accessing our services, you agree to be bound by these terms in full.';

  @override
  String get introductionParagraph1 =>
      'This agreement is entered into between you and Tire Max Iraq. These terms apply to all visitors, users, and others who access or use the service.';

  @override
  String get introductionParagraph2 =>
      'Please read these terms carefully before using the website. If you do not agree to any part of these terms, you may not access the service.';

  @override
  String get informationAccuracy => 'Information Accuracy';

  @override
  String get informationAccuracyDescription =>
      'All information provided during registration must be accurate, current, and complete.';

  @override
  String get accountSecurity => 'Account Security';

  @override
  String get accountSecurityDescription =>
      'You are responsible for maintaining the confidentiality of your password and for all activities that occur under your account.';

  @override
  String get purchasesAndPaymentsParagraph1 =>
      'We reserve the right to refuse or cancel your order at any time for certain reasons, including but not limited to product availability, errors in product descriptions or pricing, or errors in your order.';

  @override
  String get purchasesAndPaymentsParagraph2 =>
      'Payments are made in Iraqi Dinar according to the exchange rate announced by the store.';

  @override
  String get purchasesAndPaymentsParagraph3 =>
      'We use secure and encrypted payment gateways to protect your financial information.';

  @override
  String get warrantiesDescription =>
      'All tires sold through Tire Max Iraq come with a manufacturer\'s warranty against manufacturing defects. Warranty periods and conditions vary by brand and model. The warranty does not cover damage resulting from:';

  @override
  String get misuse => 'Misuse';

  @override
  String get incorrectInstallation =>
      'Incorrect Installation Outside Our Centers';

  @override
  String get improperStorage => 'Improper Storage';

  @override
  String get limitationOfLiabilityParagraph1 =>
      'Under no circumstances shall Tire Max Iraq, its directors, employees, or partners be liable for any indirect, incidental, special, consequential, or punitive damages, including but not limited to loss of profits, data, use, or goodwill.';

  @override
  String get limitationOfLiabilityParagraph2 =>
      'We strive to provide the most accurate information, but we do not guarantee that the website will be free from technical or typographical errors.';

  @override
  String get lastUpdated => 'Last Updated: May 20, 2024';

  @override
  String get contactMessageSent =>
      'Your message has been sent. We will get back to you soon.';

  @override
  String get inquirySubject => 'Inquiry Subject';

  @override
  String get inquiryAboutPrices => 'Inquiry about prices';

  @override
  String get message => 'Message';

  @override
  String get howCanWeHelpYouToday => 'How can we help you today';

  @override
  String get sendMessage => 'Send message';

  @override
  String get orContactImmediatelyVia => 'Or contact us instantly via:';

  @override
  String get required => 'Reference and phone number are required';

  @override
  String get notFound => 'No order or booking found for these details';

  @override
  String get error => 'Something went wrong, please try again';

  @override
  String get title => 'Track your order or booking';

  @override
  String get description =>
      'Enter your reference number and the phone number used when ordering.';

  @override
  String get reference => 'Reference';

  @override
  String get track => 'Track';

  @override
  String get address => 'Address';

  @override
  String get price => 'Price';

  @override
  String get cancelBookingWarning =>
      'You won\'t be able to restore the booking once it has been canceled.';

  @override
  String get keepBooking => 'Keep Booking';

  @override
  String get rescheduleBooking => 'Reschedule Booking';

  @override
  String get rescheduleBookingWarning =>
      'Rescheduling will cancel your current booking. Are you sure?';

  @override
  String get status => 'Status';

  @override
  String get headerBookNow => 'Book now';

  @override
  String get now => 'Now!';

  @override
  String get phoneNumberMaxLength => 'Phone number must not exceed 20 digits';

  @override
  String get clearCartQuestion => 'Clear cart?';

  @override
  String get clearCartBody => 'This will remove all items from your cart.';

  @override
  String get clear => 'Clear';

  @override
  String get clearCartTooltip => 'Clear cart';

  @override
  String get bookYourCarService => 'Book Your Car Service';

  @override
  String get whyChoosePrefix => 'Why Choose ';

  @override
  String get bookingDetail => 'Booking Detail';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get dateAndTime => 'Date & Time';

  @override
  String get couldNotCancelBooking => 'Could not cancel the booking.';

  @override
  String get couldNotRescheduleBooking => 'Could not reschedule the booking.';

  @override
  String get noServicesAvailable => 'No services available.';

  @override
  String get noBranchesAvailable => 'No branches available.';

  @override
  String get selectADate => 'Select a date';

  @override
  String get ongoingAssistancePrefix => 'Ongoing assistance, ';

  @override
  String get privacyPersonalInformation =>
      'Personal Information: Name, email address, and phone number.';

  @override
  String get legalSectionIntroduction => 'Introduction';

  @override
  String get legalSectionUserObligations => 'User Obligations';

  @override
  String get legalSectionPurchasesAndPayments => 'Purchases & Payments';

  @override
  String get legalSectionWarranties => 'Warranties';

  @override
  String get legalSectionLimitationOfLiability => 'Limitation of Liability';

  @override
  String minutesCount(int count) {
    return '$count min';
  }

  @override
  String get couldNotCancelOrder => 'Could not cancel the order.';

  @override
  String get bookingFailed => 'Booking failed.';

  @override
  String get couldNotPlaceOrder => 'Could not place order.';

  @override
  String get pleaseFillRequiredFields => 'Please fill in all required fields.';

  @override
  String get phoneMax20 => 'Phone number must not exceed 20 digits';

  @override
  String get addressMax255 => 'The address must not exceed 255 characters';

  @override
  String get setAsDefault => 'Set as default';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get nameMax120 => 'Name must be at most 120 characters';

  @override
  String get phoneMax30 => 'Phone number must be at most 30 characters';

  @override
  String get subjectRequired => 'Subject is required';

  @override
  String get subjectMax190 => 'Subject must be at most 190 characters';

  @override
  String get messageRequired => 'Message is required';

  @override
  String get messageMax5000 => 'Message must be at most 5000 characters';

  @override
  String get errTimeout => 'The connection timed out. Please try again.';

  @override
  String get errConnection =>
      'Could not connect to the server. Check your internet connection.';

  @override
  String get errCancelled => 'The request was cancelled.';

  @override
  String get errBadCertificate =>
      'A secure connection could not be established.';

  @override
  String get errSomethingWrongTryAgain =>
      'Something went wrong. Please try again.';

  @override
  String get errUnexpected => 'An unexpected error occurred.';

  @override
  String get somethingWentWrongPeriod => 'Something went wrong.';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusComplete => 'Completed';

  @override
  String get statusRescheduled => 'Rescheduled';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusFailed => 'Failed';

  @override
  String get iqdLabel => 'IQD';

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get bookingNotesHint => 'e.g. Please check wheel balance too';

  @override
  String get trafficAccidents => 'Traffic Accidents';

  @override
  String get viewCart => 'View cart';

  @override
  String get addToFavoritesLabel => 'Add to favorites';

  @override
  String get removeFromFavoritesLabel => 'Remove from favorites';

  @override
  String get emptyStateDefaultTitle => 'Nothing here yet';

  @override
  String resultsCount(int count) {
    return '$count results';
  }

  @override
  String get sectionDescription => 'Description';

  @override
  String get sectionSpecs => 'Specifications';

  @override
  String get sectionWarranty => 'Warranty';

  @override
  String get noReviews => 'No reviews yet';

  @override
  String get productCopied => 'Product details copied';

  @override
  String get shareProduct => 'Share';

  @override
  String durationMinutes(int n) {
    return '$n min';
  }

  @override
  String get loadMoreFailed => 'Could not load more products';

  @override
  String get next => 'Next';

  @override
  String get copyReference => 'Copy';

  @override
  String get referenceCopied => 'Reference copied';

  @override
  String get undo => 'Undo';

  @override
  String get itemRemoved => 'Item removed';

  @override
  String get haveOfferCode => 'Have an offer code?';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String stepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get viewOrder => 'View order';

  @override
  String get profileSectionActivity => 'Activity';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileSectionSupport => 'Support & legal';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get filterUpcoming => 'Upcoming';

  @override
  String get orderProgress => 'Order progress';

  @override
  String get bookingProgress => 'Booking progress';

  @override
  String get orderStepPlaced => 'Placed';

  @override
  String get splashTagline => 'Tires, batteries & expert service';

  @override
  String get onbTitle1 => 'Premium tires, best prices';

  @override
  String get onbBody1 =>
      'Browse top brands and find the exact tire for your car by size or vehicle.';

  @override
  String get onbTitle2 => 'Book service in minutes';

  @override
  String get onbBody2 =>
      'Reserve tire fitting and battery installation at the branch nearest to you.';

  @override
  String get onbTitle3 => 'Fast delivery or pick-up';

  @override
  String get onbBody3 =>
      'Pay online or in installments and track every order in real time.';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbNext => 'Next';

  @override
  String get onbGetStarted => 'Get started';

  @override
  String get compareTitle => 'Compare';

  @override
  String get compareEmpty => 'Add products to compare them side by side.';

  @override
  String get compareBrowse => 'Browse products';

  @override
  String get compareClear => 'Clear all';

  @override
  String get compareRemove => 'Remove';

  @override
  String get compareAdd => 'Add to compare';

  @override
  String get compareRemoveLabel => 'Remove from compare';

  @override
  String get compareFull => 'Compare up to 3 tyres';

  @override
  String get compareBrand => 'Brand';

  @override
  String get compareSize => 'Size';

  @override
  String get comparePrice => 'Price';

  @override
  String get compareLoadIndex => 'Load index';

  @override
  String get compareSpeedRating => 'Speed rating';

  @override
  String get compareUsage => 'Usage';

  @override
  String get compareStock => 'Availability';

  @override
  String get compareWarranty => 'Warranty';

  @override
  String get compareInStock => 'In stock';

  @override
  String get compareOutOfStock => 'Out of stock';

  @override
  String get payInInstallments => 'Pay in installments';

  @override
  String get installmentsDescription =>
      'Pay a down payment now, the rest monthly';

  @override
  String get installmentPlan => 'Installment plan';

  @override
  String get downPayment => 'Down payment';

  @override
  String get numberOfMonths => 'Number of months';

  @override
  String get dueToday => 'Due today';

  @override
  String get proofOfDownPayment => 'Proof of down payment';

  @override
  String get transferDownPaymentTo =>
      'Transfer the down payment to the account below, then upload the receipt.';

  @override
  String transferTotalTo(String amount) {
    return 'Transfer $amount to this account, then send us the receipt on WhatsApp.';
  }

  @override
  String get bankName => 'Bank name';

  @override
  String get accountName => 'Account name';

  @override
  String get accountNumber => 'Account number';

  @override
  String get uploadProof => 'Upload receipt (JPG / PNG)';

  @override
  String get bankDetailsUnavailable =>
      'Bank details are not available right now.';

  @override
  String get proofRequired => 'Please upload the transfer receipt';

  @override
  String get proofTooLarge => 'The receipt must be 5MB or smaller';

  @override
  String monthsCount(int count) {
    return '$count months';
  }

  @override
  String monthlyTimes(int months) {
    return '$months × monthly';
  }

  @override
  String invalidDownPayment(int percent) {
    return 'Down payment must be at least $percent% and less than the total';
  }

  @override
  String minDownPayment(String amount) {
    return 'Minimum: $amount';
  }

  @override
  String get journeyChooseService => 'Choose a Service';

  @override
  String get journeyChooseServiceDesc =>
      'Browse our services and select the one you need.';

  @override
  String get journeySchedule => 'Schedule Your Appointment';

  @override
  String get journeyScheduleDesc =>
      'Pick the date and time that work best for you.';

  @override
  String get journeyVisit => 'Visit Our Service Center';

  @override
  String get journeyVisitDesc => 'Our team will be ready to welcome you.';

  @override
  String get journeyPickUp => 'Pick Up Your Vehicle';

  @override
  String get journeyPickUpDesc =>
      'Collect your vehicle, fully serviced and backed by our service warranty.';

  @override
  String get certifiedExperts => 'Certified Experts';

  @override
  String get certifiedExpertsDescription =>
      'Our internationally trained technicians deliver trusted expertise.';

  @override
  String get advancedEquipment => 'Advanced Equipment';

  @override
  String get advancedEquipmentDescription =>
      'Powered by the latest inspection technology.';

  @override
  String get fastTurnaround => 'Fast Turnaround';

  @override
  String get fastTurnaroundDescription =>
      'We value your time and complete services efficiently.';

  @override
  String get serviceWarranty => 'Service Warranty';

  @override
  String get serviceWarrantyDescription =>
      'Confidence that extends beyond the repair.';

  @override
  String get exceptionalPrecision => 'Exceptional Precision';

  @override
  String get exceptionalPrecisionDescription =>
      'Attention to every detail for outstanding results.';

  @override
  String get testimonial1 =>
      'The best tire service in Baghdad. Punctual appointments, highly competitive prices, and the laser wheel balancing made a noticeable difference in my driving experience.';

  @override
  String get testimonial2 =>
      'The warranty is truly genuine. I had a minor issue with one of the tires, and it was replaced immediately with no hassle at all. I highly recommend them.';

  @override
  String get testimonial3 =>
      'A very smooth purchase experience on the website. I booked an appointment and went to the branch, and my tires were installed in less than 15 minutes. Thank you, TireMax.';

  @override
  String get testimonialName1 => 'Ahmad Mohamed';

  @override
  String get testimonialName2 => 'Ahmad Mohamed';

  @override
  String get testimonialName3 => 'Ahmad Mohamed';

  @override
  String get testimonialCity1 => 'Baghdad';

  @override
  String get testimonialCity2 => 'Baghdad';

  @override
  String get testimonialCity3 => 'Baghdad';

  @override
  String get payCod => 'Cash on delivery';

  @override
  String get payBankTransfer => 'Bank transfer';

  @override
  String get payOnline => 'Online payment';

  @override
  String get writeAReview => 'Write a Review';

  @override
  String get yourRating => 'Your rating';

  @override
  String get yourComment => 'Your comment';

  @override
  String get commentPlaceholder => 'Share your thoughts about this product...';

  @override
  String get submitReview => 'Submit review';

  @override
  String get reviewSubmittedPendingApproval =>
      'Review submitted and pending approval';

  @override
  String get footerCompanyDescription =>
      'We are committed to delivering the highest standards of quality in tire and vehicle maintenance services to our customers across Iraq, offering world-class brands and guaranteed performance.';

  @override
  String get quickLinks => 'Quick links';

  @override
  String get aboutUs => 'About us';

  @override
  String get serviceCenter => 'Service center';

  @override
  String get footerAddress => 'Baghdad, Karrada, Al-Saadoun Street';

  @override
  String get allRightsReserved => '© 2024 TiraMax Iraq. All rights reserved';

  @override
  String get aboutTireMax => 'About TireMax';

  @override
  String get followUs => 'Follow us';

  @override
  String get explore => 'Explore';

  @override
  String get bookAtTheCenter => 'Book at the center';

  @override
  String get compareProfileEntry => 'Compare products';

  @override
  String installmentPlanMonths(int months) {
    return 'Installment plan · $months months';
  }

  @override
  String get monthlyInstallment => 'Monthly installment';

  @override
  String get viewPaymentProof => 'View payment proof';

  @override
  String get workingHours => 'Working hours';

  @override
  String get paymentMethodRequired => 'Payment method selection is required';

  @override
  String get notesMax500 => 'Notes must not exceed 500 characters';

  @override
  String get whyPointsTitle => 'What makes Tire Max different';

  @override
  String get whyQualityTitle => 'Product quality';

  @override
  String get whyQualityText =>
      'Original tires and batteries from trusted global brands.';

  @override
  String get whyPricesTitle => 'Competitive prices';

  @override
  String get whyPricesText =>
      'Fair prices, real discounts and installment options.';

  @override
  String get whyWarrantyTitle => 'Real warranty';

  @override
  String get whyWarrantyText =>
      'Manufacturer and agency warranty on every product.';

  @override
  String get whyEquipmentTitle => 'American equipment';

  @override
  String get whyEquipmentText =>
      'Fitting and balancing with the latest American machines.';

  @override
  String get whyInstallTitle => 'Free fitting & balancing';

  @override
  String get whyInstallText =>
      'Professional installation and free wheel balancing.';

  @override
  String get whyAfterSalesTitle => 'After-sales service';

  @override
  String get whyAfterSalesText =>
      'We stay with you after the purchase for checks and support.';

  @override
  String get brandsTitle => 'Our brands';

  @override
  String get installTitle => 'Buy now, pay in installments';

  @override
  String installDesc(String months) {
    return 'Split your purchase over $months months. Calculate your monthly payment below.';
  }

  @override
  String get installPrice => 'Purchase price';

  @override
  String get installMonths => 'Months';

  @override
  String get installDown => 'Down payment';

  @override
  String get installMonthly => 'Monthly installment';

  @override
  String get installNote =>
      'Estimate only; final terms are confirmed at checkout.';

  @override
  String get hotOffers => 'Hottest offers & discounts';

  @override
  String get bestSellers => 'Best sellers';

  @override
  String get ourServices => 'Tire Max services';

  @override
  String get bookAppointment => 'Book an appointment';

  @override
  String get ourBranches => 'Our branches';

  @override
  String get viewMap => 'View on map';

  @override
  String get reviewsTitle => 'What our customers say';

  @override
  String get googleReviews => 'See our Google reviews';

  @override
  String get articlesTitle => 'Articles & videos';

  @override
  String get readMore => 'Read more';

  @override
  String get saveAmount => 'Save';

  @override
  String get endsIn => 'Ends in';

  @override
  String get unitDays => 'd';

  @override
  String get unitHours => 'h';

  @override
  String get unitMinutes => 'm';

  @override
  String get unitSeconds => 's';

  @override
  String get expertTitle => 'Talk to a tire expert';

  @override
  String get callNow => 'Call now';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get noArticles => 'No articles yet';

  @override
  String get productionYear => 'Production year';

  @override
  String reviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String get selectQuantity => 'Select quantity';

  @override
  String get buyNow => 'Buy now';

  @override
  String get aboutTagline =>
      'TireMax — your trusted partner for tires, batteries and fitting services in Iraq';

  @override
  String get aboutStoryTitle => 'Our story';

  @override
  String get aboutStatYears => 'Years of experience';

  @override
  String get aboutStatBrands => 'Brands';

  @override
  String get aboutStatCustomers => 'Happy customers';

  @override
  String get aboutStatGovernorates => 'Governorates served';

  @override
  String get aboutVisionTitle => 'Our vision';

  @override
  String get aboutVisionText =>
      'To be the first destination for vehicle care in Iraq.';

  @override
  String get aboutQualityTitle => 'Quality & warranty';

  @override
  String get aboutQualityText =>
      'Genuine products with agency warranty and after-sales care.';

  @override
  String get aboutExpertsTitle => 'Fitting experts';

  @override
  String get aboutExpertsText =>
      'Trained technicians and modern American equipment for precise fitting.';

  @override
  String get aboutCtaTitle => 'Ready to equip your car?';

  @override
  String get aboutShop => 'Shop tires';

  @override
  String get aboutBook => 'Book an appointment';

  @override
  String get aboutUsTitle => 'About us';

  @override
  String get freeInstallation => 'Free installation';

  @override
  String get homeHeadline => 'What does your car need today?';

  @override
  String get homeOffers => 'Offers';

  @override
  String get homeLimitedTime => 'Limited time';

  @override
  String get homeFreeInstallDesc => 'When you buy 4 tires';

  @override
  String get homeBookInMinute => 'Book in a minute';

  @override
  String get homeBookServiceTitle => 'Book your car service';

  @override
  String get homeBookServiceDesc =>
      'Pick the service, branch and time that suit you — no waiting.';

  @override
  String get homeTrackOrderDesc => 'Enter your order number and phone';

  @override
  String get homeWelcome => 'Welcome to TireMax';

  @override
  String productWarrantyMonths(int months) {
    return '$months-month warranty';
  }

  @override
  String get productFastDelivery => 'Fast delivery';

  @override
  String get noiseLevel => 'Noise level';

  @override
  String get tireWeight => 'Weight';

  @override
  String get customerRating => 'Customer rating';

  @override
  String get inStockOnly => 'In stock only';

  @override
  String get usageSummer => 'Summer';

  @override
  String get usageWinter => 'Winter';

  @override
  String get usageAllSeason => 'All season';

  @override
  String get usageAllTerrain => 'All terrain';

  @override
  String get expertOpinion => 'Expert opinion';

  @override
  String upToDb(String n) {
    return 'Up to $n dB';
  }

  @override
  String starsUp(String n) {
    return '$n stars and up';
  }

  @override
  String soldCount(String n) {
    return '$n sold';
  }

  @override
  String viewsCount(String n) {
    return '$n views';
  }

  @override
  String fittingTime(int n) {
    return 'Fitting about $n min';
  }

  @override
  String get tmShellMyCar => 'My car';

  @override
  String get tmShellAccount => 'My account';

  @override
  String get tmShellCompare => 'Comparison';

  @override
  String get tmShellFavorites => 'Favorites';

  @override
  String get tmShellNotifications => 'Alerts';

  @override
  String get tmShellClose => 'Close';

  @override
  String get tmShellNeedHelp => 'Need help?';

  @override
  String get tmHelpTitle => 'How can we help?';

  @override
  String get tmHelpBody =>
      'Not sure about the size? Send a photo of the numbers on the tyre sidewall to our expert.';

  @override
  String get tmHelpOpen => 'Open WhatsApp';

  @override
  String get tmHelpNote =>
      'This opens TireMax on WhatsApp. You can edit the message before sending.';

  @override
  String get tmHelpHello => 'Hello TireMax, ';

  @override
  String get tmHelpDefault => 'I need help choosing the right tyre';

  @override
  String tmHelpMyCar(String car) {
    return ', my car is $car';
  }

  @override
  String get tmCarShow => 'Show tyres';

  @override
  String get tmCarEdit => 'Edit';

  @override
  String get tmCarDelete => 'Delete';

  @override
  String get tmCarDeleted => 'Your car was removed';

  @override
  String get tmCmpAdd => '+ Compare';

  @override
  String get tmCmpAdded => '✓ In comparison';

  @override
  String get tmCardInStock => 'In stock';

  @override
  String get tmCardOutOfStock => 'Out of stock';

  @override
  String get tmCardPerUnit => 'per tyre';

  @override
  String get tmCardPriceLater => 'Price when available';

  @override
  String get tmCardChooseQty => 'Choose quantity';

  @override
  String get tmCardAddToCart => 'Add to cart';

  @override
  String get tmCardDetails => 'Details';

  @override
  String get tmCardAskNote => 'Price not listed yet';

  @override
  String get tmCardAskPrice => 'Ask about the price';

  @override
  String tmCardAskLead(String name, String size) {
    return 'I want to ask about $name $size, what is the price?';
  }

  @override
  String get tmFinderMake => 'Make';

  @override
  String get tmFinderModel => 'Model';

  @override
  String get tmFinderYear => 'Year';

  @override
  String get tmFinderConfirmed => 'Confirmed size';

  @override
  String get tmFinderChoose => 'Choose';

  @override
  String get tmFinderSave => 'Save and search';

  @override
  String get tmFinderNote =>
      'Pick the size from your car\'s manual. The model alone is not enough to confirm fitment.';

  @override
  String get tmAlertStock => 'Notify me when available';

  @override
  String get tmAlertPrice => 'Alert me if the price drops';

  @override
  String get tmAlertActive => 'Alert on · manage';

  @override
  String get tmAlertUnavailable => 'Out of stock';

  @override
  String get tmAlertPriceSoon => 'Price being updated';

  @override
  String get tmAlertAsk =>
      'Do you agree to get one WhatsApp alert for this product only?';

  @override
  String get tmAlertAskSize =>
      'Do you agree to get one WhatsApp alert for this product in this size only?';

  @override
  String get tmAlertPhone => 'WhatsApp number';

  @override
  String get tmAlertPhoneInvalid => 'Enter a valid Iraqi mobile number';

  @override
  String get tmAlertNote => 'One message only, then the alert closes.';

  @override
  String get tmAlertAgree => 'Yes, alert me';

  @override
  String get tmAlertDone => 'Alert saved';

  @override
  String get tmAlertDoneStock =>
      'We will message you on WhatsApp as soon as it is back in stock.';

  @override
  String get tmAlertDonePrice =>
      'We will message you on WhatsApp if the price drops.';

  @override
  String get tmAlertCancelled => 'Alert cancelled';

  @override
  String get tmAlertCancel => 'Cancel alert';

  @override
  String get tmAlertOk => 'Done';

  @override
  String get tmAlertError => 'Could not save the alert. Please try again.';

  @override
  String get tmPagesHome => 'Home';

  @override
  String get tmPagesWa => 'Chat with us on WhatsApp';

  @override
  String get tmPagesShopTires => 'Shop tires';

  @override
  String get tmPagesBranchServices => 'Branch services';

  @override
  String get tmPagesContactUs => 'Contact us';

  @override
  String get tmPagesAskTeam => 'Ask the team';

  @override
  String get tmPagesServicesCrumb => 'Services';

  @override
  String get tmPagesServicesTitle => 'Maintenance and fitting services';

  @override
  String get tmPagesServicesAll => 'All';

  @override
  String get tmPagesServicesTires => 'Tires';

  @override
  String get tmPagesServicesBatteries => 'Batteries';

  @override
  String get tmPagesServicesCheck => 'Inspection';

  @override
  String tmPagesServicesMinutes(Object n) {
    return '$n min';
  }

  @override
  String get tmPagesServicesBook => 'Book now';

  @override
  String get tmPagesServicesDetails => 'Service details';

  @override
  String tmPagesServicesDetailsOf(Object name) {
    return 'Details of $name';
  }

  @override
  String get tmPagesServicesIncludes => 'What does the service include?';

  @override
  String get tmPagesServicesBrowseTires => 'Browse tires';

  @override
  String get tmPagesServicesBrowseBatteries => 'Browse batteries';

  @override
  String get tmPagesServicesBookYours => 'Book your appointment';

  @override
  String get tmPagesServicesAllServices => 'All services';

  @override
  String tmPagesServicesToday(Object from, Object to) {
    return 'Today $from – $to';
  }

  @override
  String get tmPagesServicesClosedToday => 'Closed today';

  @override
  String get tmPagesServicesEmpty => 'No services are available right now.';

  @override
  String get tmPagesServicesLead => 'I want to book a service at the branch';

  @override
  String tmPagesServicesLeadOne(Object name) {
    return 'I have a question about the service $name';
  }

  @override
  String get tmPagesServicesEmptyGroup =>
      'No services in this category right now.';

  @override
  String get tmPagesBookBranch => 'Branch';

  @override
  String get tmPagesBookName => 'Full name';

  @override
  String get tmPagesBookNamePh => 'e.g. Ali Ahmed';

  @override
  String get tmPagesBookPhone => 'Mobile number';

  @override
  String get tmPagesBookDay => 'Day';

  @override
  String get tmPagesBookHour => 'Time (Basra time)';

  @override
  String get tmPagesBookPickHour => 'Choose a time';

  @override
  String get tmPagesBookNoSlots =>
      'No appointments are available on this day. Pick another day.';

  @override
  String get tmPagesBookConfirm => 'Confirm booking';

  @override
  String get tmPagesBookSending => 'Booking…';

  @override
  String get tmPagesBookPendingTitle =>
      'Your booking is awaiting branch confirmation';

  @override
  String get tmPagesBookReference => 'Booking reference';

  @override
  String get tmPagesBookDone => 'Done';

  @override
  String get tmPagesAboutCareTitle => 'Tire care';

  @override
  String get tmPagesAboutCareText =>
      'Our team checks the size with you and offers fitting, balancing and alignment on American equipment. See each service\'s details before you book.';

  @override
  String get tmPagesAboutBatteryTitle => 'Batteries and after-sales service';

  @override
  String get tmPagesAboutBatteryText =>
      'We help you confirm your battery\'s specifications before you buy. For any warranty question, have the product name and your order number ready so the team can follow up with you.';

  @override
  String get tmPagesAboutIntro =>
      'From our branch on Al-Tijari Street in Basra, we help you pick the right tires and batteries for your car. We fit them at the center and deliver across Iraq.';

  @override
  String get tmPagesArticlesTitle => 'Articles';

  @override
  String get tmPagesArticlesLabel => 'Articles and tips';

  @override
  String get tmPagesArticlesReadGuide => 'Read the guide';

  @override
  String get tmPagesArticlesRead => 'Read the article';

  @override
  String get tmPagesArticlesEmpty => 'No articles have been published yet.';

  @override
  String get tmPagesArticlesWatch => 'Watch the video';

  @override
  String get tmPagesArticlesCrumb => 'Driver\'s guide';

  @override
  String get tmPagesArticlesCatTires => 'Tire guide';

  @override
  String get tmPagesArticlesCatBatteries => 'Battery guide';

  @override
  String get tmPagesArticlesCatGuide => 'Quick guide';

  @override
  String get tmPagesContactTitle => 'Contact us';

  @override
  String get tmPagesContactBranch => 'Main branch';

  @override
  String get tmPagesContactMap => 'Open the map';

  @override
  String get tmPagesContactPhone => 'Hotline';

  @override
  String get tmPagesContactWhatsapp => 'WhatsApp';

  @override
  String get tmPagesContactEmail => 'Email';

  @override
  String get tmPagesContactFormTitle => 'What would you like to ask us?';

  @override
  String get tmPagesContactFormNote =>
      'Write your question and the branch team will get back to you shortly.';

  @override
  String get tmPagesContactName => 'Full name';

  @override
  String get tmPagesContactNamePh => 'e.g. Ali Ahmed';

  @override
  String get tmPagesContactPhoneField => 'Phone number';

  @override
  String get tmPagesContactSubject => 'Subject';

  @override
  String get tmPagesContactMessage => 'Message';

  @override
  String get tmPagesContactMessagePh =>
      'Mention the car model and year, or your order number';

  @override
  String get tmPagesContactSend => 'Send message';

  @override
  String get tmPagesContactSending => 'Sending…';

  @override
  String get tmPagesContactSentTitle => 'We received your message';

  @override
  String get tmPagesContactSentText =>
      'The TireMax team will contact you shortly.';

  @override
  String get tmPagesContactAnother => 'Send another message';

  @override
  String get tmPagesContactTopicsSize => 'Choosing a tire size';

  @override
  String get tmPagesContactTopicsBattery => 'Car battery';

  @override
  String get tmPagesContactTopicsOrder => 'Previous order or warranty';

  @override
  String get tmPagesContactTopicsBooking => 'Booking a service';

  @override
  String get tmPagesContactTopicsOther => 'Other question';

  @override
  String get tmPagesAlertsTitle => 'My alerts';

  @override
  String get tmPagesAlertsIntro =>
      'Here you see the availability and price-drop alerts for the sizes you chose.';

  @override
  String get tmPagesAlertsEmpty => 'You have no active alerts right now.';

  @override
  String get tmPagesAlertsStock => 'Back-in-stock alert is on';

  @override
  String get tmPagesAlertsPrice => 'Price-drop alert is on';

  @override
  String get tmPagesAlertsCancelFailed =>
      'We could not cancel the alert. Please try again.';

  @override
  String get tmPagesAlertsAccount => 'Account notifications';

  @override
  String get tmPagesAlertsNoAccount => 'Your account has no notifications.';

  @override
  String get tmPagesAlertsMarkAll => 'Mark all as read';

  @override
  String get tmPagesAlertsUnread => 'New';

  @override
  String get tmPagesAlertsManage => 'Manage alerts and reminders';

  @override
  String get tmPagesAlertsManageTitle => 'Reminders and alerts';

  @override
  String get tmPagesAlertsCartTitle => 'Abandoned cart';

  @override
  String get tmPagesAlertsCartRemind =>
      'Remind me about my cart on WhatsApp after a day';

  @override
  String get tmPagesAlertsCartPhone => 'WhatsApp number';

  @override
  String get tmPagesAlertsCartEmpty => 'You have no cart waiting for checkout.';

  @override
  String get tmPagesAlertsCartNote =>
      'The reminder is sent before an order is created only. Orders awaiting confirmation are followed up separately.';

  @override
  String get tmPagesAlertsProductsTitle => 'Product alerts';

  @override
  String get tmPagesAlertsManageOne => 'Manage alert';

  @override
  String get tmPagesAccountTitle => 'My account';

  @override
  String get tmPagesAccountGuestTitle => 'Guest account';

  @override
  String get tmPagesAccountGuestText =>
      'Your choices are saved in this browser. You can buy as a guest.';

  @override
  String get tmPagesAccountLogin => 'Sign in';

  @override
  String get tmPagesAccountProducts => 'See the products';

  @override
  String get tmPagesAccountFavorites => 'Favorites';

  @override
  String get tmPagesAccountAlerts => 'My alerts';

  @override
  String get tmPagesAccountMyCar => 'My car';

  @override
  String get tmPagesAccountTrack => 'Track your order';

  @override
  String get tmPagesAccountOrders => 'My orders';

  @override
  String get tmPagesAccountBookings => 'My bookings';

  @override
  String get tmPagesAccountAddresses => 'My addresses';

  @override
  String get tmPagesAccountSettings => 'Account settings';

  @override
  String get tmPagesAccountLogout => 'Sign out';

  @override
  String get tmAccountHome => 'My account';

  @override
  String get tmAccountBack => 'Back';

  @override
  String get tmAccountPrev => 'Previous';

  @override
  String get tmAccountNext => 'Next';

  @override
  String tmAccountPage(Object n, Object total) {
    return 'Page $n of $total';
  }

  @override
  String get tmAccountLoading => 'One moment…';

  @override
  String tmAccountMoreItems(Object n) {
    return '+$n more items';
  }

  @override
  String get tmAccountNoOrdersHint =>
      'Your orders will show up here after you shop.';

  @override
  String get tmAccountShopNow => 'Shop now';

  @override
  String get tmAccountNoBookingsHint =>
      'Book a service and follow it from here.';

  @override
  String get tmAccountUpcoming => 'Upcoming';

  @override
  String get tmAccountPast => 'Past';

  @override
  String get tmAccountNothingHere => 'Nothing here yet';

  @override
  String get tmAccountTracking => 'Order status';

  @override
  String get tmAccountBookingStatus => 'Booking status';

  @override
  String get tmAccountTime => 'Time';

  @override
  String tmAccountStars(Object n) {
    return '$n of 5';
  }

  @override
  String get tmAccountNeedHelp => 'Need help?';

  @override
  String get tmAccountContact => 'Contact us';

  @override
  String get tmAccountSoon => 'Soon';

  @override
  String get tmPagesVideo => 'Watch the video';

  @override
  String get tmAccountLanguage => 'العربية';

  @override
  String get tmAccountOffers => 'Offers';

  @override
  String get tmAccountArticles => 'Articles';

  @override
  String get tmAccountAbout => 'About us';

  @override
  String get tmAccountContactUs => 'Contact us';

  @override
  String get tmAccountPrivacy => 'Privacy policy';

  @override
  String get tmAccountTerms => 'Terms and conditions';

  @override
  String get tmAccountFavorites => 'Favourites';

  @override
  String get tmAccountAlerts => 'My alerts';

  @override
  String get tmAccountMyCar => 'My car';

  @override
  String get tmAccountTrack => 'Track your order';

  @override
  String get tmAccountCompare => 'Compare';

  @override
  String get tmProductZoom => 'Enlarge image';

  @override
  String tmProductPhoto(int n) {
    return 'Photo $n';
  }

  @override
  String get tmProductPlay => '▶ Slideshow';

  @override
  String get tmProductStop => 'Stop slideshow';

  @override
  String get tmProductInStock => 'In stock';

  @override
  String get tmProductOutOfStock => 'Out of stock';

  @override
  String get tmProductFavorite => 'Favourite';

  @override
  String get tmProductInCompare => '✓ In compare';

  @override
  String get tmProductAddCompare => '+ Compare';

  @override
  String tmProductWarranty(int months) {
    return '$months-month warranty';
  }

  @override
  String get tmProductPerPiece => 'each';

  @override
  String get tmProductPriceLater => 'Price when available';

  @override
  String get tmProductQty => 'Quantity';

  @override
  String get tmProductFitIncluded => 'Free fitting at the branch included';

  @override
  String get tmProductFitFree =>
      'Free fitting at the branch when you buy 4 tyres';

  @override
  String tmProductFitLeft(int stock) {
    return '$stock left in this size';
  }

  @override
  String get tmProductGauge => 'Add a tyre pressure gauge to your order';

  @override
  String get tmProductGaugeNote => 'One digital gauge per order';

  @override
  String get tmProductGaugeInCart => 'The gauge is already in your cart';

  @override
  String get tmProductGaugeAdded => 'Added';

  @override
  String get tmProductBatteryNote =>
      'Check the dimensions and terminal layout before you order.';

  @override
  String get tmProductTotal => 'Selection total';

  @override
  String get tmProductBuyNow => 'Buy now';

  @override
  String get tmProductAddToCart => 'Add to cart';

  @override
  String get tmProductSoldOut =>
      'This size is sold out. We will message you on WhatsApp when it is back in stock.';

  @override
  String get tmProductOverStock =>
      'This quantity plus what is in your cart is more than we have. Adjust it here.';

  @override
  String get tmProductError => 'Something went wrong, please try again.';

  @override
  String get tmProductWaTalk => 'Chat with us on WhatsApp';

  @override
  String get tmProductWaExpert => 'Ask an expert';

  @override
  String get tmProductWaTire => 'Talk to a tyre expert';

  @override
  String get tmProductWaBattery => 'Talk to a battery expert';

  @override
  String tmProductWaLead(String name, String size) {
    return 'I want to ask about $name $size';
  }

  @override
  String tmProductWaQty(int q) {
    return ', quantity $q';
  }

  @override
  String get tmProductWaWhen => ', when will it be available?';

  @override
  String get tmProductSame => 'There is another option in the same size';

  @override
  String get tmProductSameCompare => 'Compare price and warranty';

  @override
  String get tmProductJumpDesc => 'Description';

  @override
  String get tmProductJumpSpecs => 'Specifications';

  @override
  String get tmProductJumpVideo => 'Product video';

  @override
  String get tmProductJumpReviews => 'Reviews';

  @override
  String tmProductAbout(String name) {
    return 'About $name';
  }

  @override
  String get tmProductStatWidth => 'Tyre width';

  @override
  String get tmProductStatAspect => 'Aspect ratio';

  @override
  String get tmProductStatRim => 'Construction and rim';

  @override
  String get tmProductStatLoad => 'Load and speed';

  @override
  String get tmProductStatVoltage => 'Voltage';

  @override
  String get tmProductStatCapacity => 'Capacity';

  @override
  String get tmProductStatCca => 'Cold cranking current';

  @override
  String get tmProductStatCode => 'Model code';

  @override
  String get tmProductVideoTire => 'See the tyre up close';

  @override
  String get tmProductVideoBattery => 'Get to know the battery';

  @override
  String get tmProductVideoTireBody =>
      'Match the size printed on the driver\'s door sticker with the numbers shown here. If they differ, send a photo of the sticker and our expert will help.';

  @override
  String get tmProductVideoBatteryBody =>
      'Send a photo of your battery and your car details so we can check the dimensions and terminals with you.';

  @override
  String get tmProductSpecs => 'Specifications and warranty';

  @override
  String get tmProductSpecSize => 'Size';

  @override
  String get tmProductSpecLoad => 'Load and speed';

  @override
  String get tmProductSpecCapacity => 'Capacity';

  @override
  String get tmProductSpecCca => 'Cranking current';

  @override
  String get tmProductSpecWarranty => 'Warranty';

  @override
  String tmProductMonths(int months) {
    return '$months months';
  }

  @override
  String get tmProductDelivery => 'Delivery and pickup';

  @override
  String get tmProductDeliveryBody =>
      'Choose your governorate to see the delivery fee, or pick a time at the Basra branch.';

  @override
  String get tmProductDeliveryFit => 'Fitting 4 tyres is free.';

  @override
  String get tmProductBranchDetails => 'Branch details';

  @override
  String get tmProductSvcTire => 'From fitting to alignment';

  @override
  String get tmProductSvcTireBody =>
      'Picking up at the branch? Book the fitting time with your order and see what the offer includes before adding another service.';

  @override
  String get tmProductSvcBattery => 'Battery services';

  @override
  String get tmProductSvcBatteryBody =>
      'Book an electrical system check or a battery replacement at the branch.';

  @override
  String get tmProductSvcGo => 'See the service';

  @override
  String get tmProductPinBack => 'Back to the quantity';

  @override
  String tmProductPinQty(int q) {
    return 'Qty $q';
  }

  @override
  String get tmProductPinGauge => ' + gauge';

  @override
  String get tmProductPinEdit => ' · edit';

  @override
  String get tmProductRvTitle => 'Customer experiences';

  @override
  String get tmProductRvAdd => '+ Add yours';

  @override
  String get tmProductRvTabsLabel => 'Type of experience';

  @override
  String get tmProductRvTabsAll => 'All';

  @override
  String get tmProductRvTabsText => 'Written reviews';

  @override
  String get tmProductRvTabsChat => 'Chats';

  @override
  String get tmProductRvTabsPhoto => 'Photos';

  @override
  String get tmProductRvTabsVideo => 'Video';

  @override
  String get tmProductRvEmpty =>
      'Nothing here yet. If you bought this product, share your experience.';

  @override
  String tmProductRvStars(int n) {
    return '$n out of 5';
  }

  @override
  String get tmProductRvZoom => 'Enlarge ↗';

  @override
  String get tmProductRvChatCap => 'Chat screenshot';

  @override
  String get tmProductRvPhotoCap => 'Customer photo';

  @override
  String get tmProductRvVideoCap => 'Customer video';

  @override
  String get tmProductRvCustomer => 'TireMax customer';

  @override
  String get tmProductRvClose => 'Close';

  @override
  String get tmProductRvAddTitle => 'Add your experience';

  @override
  String get tmProductRvKind => 'Content type';

  @override
  String get tmProductRvKindsText => 'Written review';

  @override
  String get tmProductRvKindsChat => 'Chat screenshot';

  @override
  String get tmProductRvKindsPhoto => 'Photo';

  @override
  String get tmProductRvKindsVideo => 'Video';

  @override
  String get tmProductRvRating => 'Rating';

  @override
  String get tmProductRvBody => 'Your experience';

  @override
  String get tmProductRvImage => 'Choose a JPG, PNG or WebP image';

  @override
  String get tmProductRvVideo => 'Choose an MP4 or WebM video';

  @override
  String get tmProductRvConsent =>
      'Make sure the owner of the content agrees, and hide phone numbers and personal data before sending.';

  @override
  String get tmProductRvPending =>
      'Your experience appears on the site after the TireMax team reviews it.';

  @override
  String get tmProductRvSubmit => 'Send';

  @override
  String get tmProductRvNeedBody => 'Write your experience first';

  @override
  String get tmProductRvBadFile => 'Choose a file in one of the listed formats';

  @override
  String get tmProductRvNotBought =>
      'Adding an experience is open to customers who received this product in an earlier order.';

  @override
  String get tmProductRvSent =>
      'We received your experience. It appears after review.';

  @override
  String get tmProductRvFailed => 'Could not send. Please try again.';

  @override
  String get tmProductHelpBattery =>
      'Send a photo of the old battery so we can check the specs with you.';

  @override
  String get tmProductSvcAll => 'All services';

  @override
  String get tmProductFilm => 'Product video';

  @override
  String get tmProductAskNote => 'Price not listed yet';

  @override
  String get tmProductAskPrice => 'Ask about the price';

  @override
  String get tmProductWaPrice => ', what is the price?';

  @override
  String get tmProductAltsTitle => 'Available now in the same size';

  @override
  String get tmProductFaqTitle => 'Frequently asked questions';

  @override
  String get tmProductFaqQ1 => 'How do I confirm the size?';

  @override
  String get tmProductFaqA1 =>
      'Match the size and the load and speed ratings with your vehicle manual or the driver\'s door sticker.';

  @override
  String get tmProductFaqAsk => 'Ask the team';

  @override
  String get tmProductFaqQ2 => 'How do I book fitting?';

  @override
  String get tmProductFaqA2 =>
      'Choose pickup and fitting at the branch during checkout, then pick the day and time. The booking is final once the branch confirms it.';

  @override
  String get tmProductFaqQ3 => 'How much is delivery?';

  @override
  String get tmProductFaqA3 =>
      'Choose your governorate at checkout to see the delivery fee before you confirm.';

  @override
  String get tmProductRecent => 'Recently viewed';

  @override
  String get tmCheckoutTitle => 'Guest checkout';

  @override
  String tmCheckoutTitleFor(Object name) {
    return 'Checkout · $name';
  }

  @override
  String get tmCheckoutHaveAccount => 'Have an account?';

  @override
  String get tmCheckoutLogin => 'Log in';

  @override
  String get tmCheckoutN1 => '1';

  @override
  String get tmCheckoutN2 => '2';

  @override
  String get tmCheckoutYourDetails => 'Your details';

  @override
  String get tmCheckoutName => 'Name';

  @override
  String get tmCheckoutNamePh => 'Full name';

  @override
  String get tmCheckoutPhone => 'Mobile number';

  @override
  String get tmCheckoutMethod => 'How to receive it';

  @override
  String get tmCheckoutShip => 'Deliver to my address';

  @override
  String get tmCheckoutBranchFit => 'Pick up & fit at the branch';

  @override
  String get tmCheckoutBranchPickup => 'Pick up at the branch';

  @override
  String get tmCheckoutBranch => 'Branch';

  @override
  String get tmCheckoutDay => 'Visit day';

  @override
  String get tmCheckoutHour => 'Time';

  @override
  String get tmCheckoutLoading => 'One moment…';

  @override
  String get tmCheckoutNoSlots => 'No free slots on this day, pick another day';

  @override
  String get tmCheckoutSlotNote =>
      'We confirm the appointment after reviewing your order.';

  @override
  String tmCheckoutFitNote(Object fee) {
    return 'Fitting is $fee per tyre and free when you buy 4 tyres.';
  }

  @override
  String get tmCheckoutSaved => 'My saved addresses';

  @override
  String get tmCheckoutSavedPick => 'Choose a saved address';

  @override
  String get tmCheckoutGovernorate => 'Governorate';

  @override
  String get tmCheckoutGovernoratePick => 'Choose the governorate';

  @override
  String get tmCheckoutAddress => 'Address';

  @override
  String get tmCheckoutAddressPh => 'Area, street and nearest landmark';

  @override
  String tmCheckoutDeliveryDays(Object n) {
    return 'Expected delivery within $n business days.';
  }

  @override
  String get tmCheckoutSummary => 'Order summary';

  @override
  String get tmCheckoutEditCart => 'Edit cart';

  @override
  String get tmCheckoutCoupon => 'Discount coupon';

  @override
  String get tmCheckoutCouponApply => 'Apply';

  @override
  String get tmCheckoutCouponRemove => 'Remove';

  @override
  String tmCheckoutCouponApplied(Object title) {
    return 'Code applied: $title';
  }

  @override
  String tmCheckoutCouponHint(Object code, Object percent) {
    return 'Use $code for $percent% off tyres and batteries on your first order';
  }

  @override
  String get tmCheckoutCouponHintNext =>
      'Enter a discount code if you have one';

  @override
  String get tmCheckoutSubtotal => 'Subtotal';

  @override
  String get tmCheckoutDiscount => 'Discount';

  @override
  String get tmCheckoutShipping => 'Shipping';

  @override
  String get tmCheckoutFromBranch => 'Branch pickup';

  @override
  String get tmCheckoutPickGovernorate => 'Choose the governorate';

  @override
  String get tmCheckoutFree => 'Free';

  @override
  String get tmCheckoutFitting => 'Fitting';

  @override
  String get tmCheckoutBeforeShipping => 'Total before shipping';

  @override
  String get tmCheckoutTotal => 'Total';

  @override
  String get tmCheckoutPayment => 'Payment method';

  @override
  String get tmCheckoutCashDelivery => 'Cash on delivery';

  @override
  String get tmCheckoutCashBranch => 'Cash at the branch';

  @override
  String get tmCheckoutBankAfter =>
      'Transfer the amount after confirming; the account details are on the order page.';

  @override
  String get tmCheckoutDueNow => 'Amount to pay';

  @override
  String get tmCheckoutDueDelivery => 'You pay on delivery';

  @override
  String get tmCheckoutDueBranch => 'You pay at the branch';

  @override
  String get tmCheckoutDueInstallment => 'Down payment today';

  @override
  String get tmCheckoutConfirm => 'Confirm order';

  @override
  String get tmCheckoutSending => 'Sending your order…';

  @override
  String get tmCheckoutPaymobNote =>
      'After confirming you are taken to the secure payment page.';

  @override
  String get tmCheckoutFinishing => 'Order received, loading the details…';

  @override
  String get tmCheckoutEmpty => 'Your cart is empty';

  @override
  String get tmCheckoutBrowse => 'Browse the store';

  @override
  String tmCheckoutServiceNotBooked(Object reason) {
    return 'Order placed, but the added service could not be booked. $reason';
  }

  @override
  String get tmCheckoutFailed => 'Something went wrong, please try again.';

  @override
  String tmCheckoutCouponAppliedWelcome(Object percent) {
    return '$percent% off tyres and batteries applied';
  }

  @override
  String get tmCheckoutRemoveGauge => 'Remove gauge';

  @override
  String get tmCheckoutOfferOptional => 'Optional add-on';

  @override
  String get tmCheckoutOfferBeforePrep => 'Before we prepare your order';

  @override
  String get tmCheckoutOfferNextTime => 'Goes well with your order';

  @override
  String get tmCheckoutOfferAdded => 'Added';

  @override
  String get tmCheckoutOfferRemove => 'Remove add-on';

  @override
  String get tmCheckoutOfferWithout => 'Without add-on';

  @override
  String get tmCheckoutOfferWith => 'With add-on';

  @override
  String get tmCheckoutOfferPass => 'Continue without add-ons';

  @override
  String get tmCheckoutOfferNone => 'Your order has no add-ons';

  @override
  String get tmCheckoutOfferShow => 'Show add-on';

  @override
  String get tmCheckoutOfferSetTitle => 'Complete the set of 4 tyres';

  @override
  String tmCheckoutOfferAddSame(Object n) {
    return 'Add $n more of the same tyre';
  }

  @override
  String get tmCheckoutOfferAdd => 'Add to order';

  @override
  String get tmCheckoutOfferAddAfter => 'Add to my order and update the total';

  @override
  String get tmCheckoutOfferAlignSub =>
      'We align the wheels with the fitting, in the same visit';

  @override
  String get tmCheckoutOfferElectricSub =>
      'Have the charging system checked when you collect the battery';

  @override
  String get tmCheckoutOfferGaugeSub =>
      'Check your tyre pressure yourself before a trip';

  @override
  String get tmCheckoutOfferPayAtBranch => 'paid at the branch';

  @override
  String get tmCheckoutOfferServicesHint =>
      'Need another service at the branch?';

  @override
  String get tmCheckoutOfferServices => 'Branch services';

  @override
  String get tmCheckoutOfferViewGauge => 'View product';

  @override
  String get tmCheckoutErrPhoneInvalid =>
      'Enter an 11-digit Iraqi number starting with 07 or +964';

  @override
  String get tmTrackStepReceived => 'We received your order';

  @override
  String get tmTrackStepWaiting => 'Awaiting confirmation';

  @override
  String get tmTrackStepConfirmed => 'Order confirmed';

  @override
  String get tmTrackStepWaitingBranch =>
      'We check stock and confirm your branch appointment with you.';

  @override
  String get tmTrackStepWaitingDelivery =>
      'We check stock and confirm your delivery address with you.';

  @override
  String get tmTrackStepPreparing => 'Preparing the order';

  @override
  String get tmTrackStepPickup => 'Pickup at the branch';

  @override
  String get tmTrackStepDelivery => 'Delivery to your address';

  @override
  String get tmTrackTitle => 'Track your order';

  @override
  String get tmTrackIntro =>
      'Enter the order number and mobile number to see its status.';

  @override
  String get tmTrackReference => 'Order number';

  @override
  String get tmTrackPhone => 'Mobile number';

  @override
  String get tmTrackNotFound => 'No order matches this number and mobile.';

  @override
  String get tmTrackTracking => 'Tracking no.:';

  @override
  String get tmThanksTitle => 'Thank you for trusting Tire Max';

  @override
  String get tmThanksReceived => 'We got your order';

  @override
  String get tmThanksConfirmed => 'Your order is confirmed';

  @override
  String get tmThanksCancelled => 'This order is cancelled';

  @override
  String get tmThanksNumber => 'Order no.';

  @override
  String get tmThanksPickupFit => 'Pickup & fitting';

  @override
  String get tmThanksPickup => 'Branch pickup';

  @override
  String tmThanksDeliverTo(Object place) {
    return 'Delivery to $place';
  }

  @override
  String get tmThanksTrack => 'Track order';

  @override
  String get tmThanksHideTrack => 'Hide tracking';

  @override
  String get tmThanksContinue => 'Continue shopping';

  @override
  String get tmThanksSignup => 'Create account';

  @override
  String get tmThanksAccount => 'My account';

  @override
  String tmThanksVoucherTitle(Object percent) {
    return '$percent% off your next order';
  }

  @override
  String get tmThanksVoucherCopy => 'Copy coupon';

  @override
  String get tmThanksVoucherCopied => 'Coupon copied';

  @override
  String get tmThanksVoucherManual =>
      'Select the code above and copy it manually';

  @override
  String tmThanksVoucherTerms(Object date) {
    return 'On tyres and batteries, once, until $date. Cannot be combined with another discount.';
  }

  @override
  String get tmCartRemindCart =>
      'Remind me about my cart on WhatsApp after a day';

  @override
  String get tmCartRemindPhone => 'WhatsApp number';

  @override
  String get tmCartRemindPreview => 'Preview the reminder';

  @override
  String get tmCartRemindTitle => 'Reminders and alerts';

  @override
  String get tmCartRemindClose => 'Close';

  @override
  String get tmCartRemindAbandoned => 'Abandoned cart';

  @override
  String get tmCartRemindNoCart => 'You have no cart waiting to be bought.';

  @override
  String get tmCartRemindBeforeOrder =>
      'The reminder is only sent before an order exists. An order awaiting confirmation is followed up separately.';

  @override
  String get tmCartRemindFrom => 'TireMax · WhatsApp';

  @override
  String get tmCartRemindStill => 'Still interested? We saved your cart.';

  @override
  String get tmCartRemindBeforeShipping => 'Total before shipping';

  @override
  String get tmCartRemindRestore => 'Restore the cart';

  @override
  String get tmCartRemindAlerts => 'Product alerts';

  @override
  String get tmCartRemindManage => 'Manage alert';

  @override
  String get tmCartRemindNoAlerts => 'You have no active alerts right now.';

  @override
  String get tmCartTitle => 'Shopping cart';

  @override
  String get tmCartEmpty => 'Your cart is empty';

  @override
  String get tmCartRemove => 'Remove';

  @override
  String get tmCartCoupon => 'Discount coupon';

  @override
  String get tmCartApply => 'Apply';

  @override
  String get tmCartRemoveCoupon => 'Remove';

  @override
  String tmCartDiscount(Object amount) {
    return 'Discount $amount';
  }

  @override
  String get tmCartBeforeShipping => 'Total before shipping';

  @override
  String get tmCartCheckout => 'Checkout';

  @override
  String get tmCartContinue => 'Continue shopping';

  @override
  String get tmCartOverStock =>
      'This quantity plus what is in your cart exceeds stock. Adjust it here.';

  @override
  String get tmCartUnavailable =>
      'Currently unavailable, remove it to complete your order';

  @override
  String tmThanksHelp(Object ref) {
    return 'I want to ask about my order $ref';
  }

  @override
  String get tmThanksWhatsapp => 'Help on WhatsApp';

  @override
  String get tmCheckoutAddressShort =>
      'Write a more detailed address (more than 12 characters)';

  @override
  String get tmCheckoutRequired => 'This field is required';

  @override
  String get tmHomeEyebrow => 'TireMax Iraq';

  @override
  String get tmHomeTitle => 'Tyres for your car,';

  @override
  String get tmHomeTitleEm => 'in your size';

  @override
  String get tmHomeAdvDelivery => 'Delivery across Iraq';

  @override
  String get tmHomeAdvFit => 'Free fitting';

  @override
  String get tmHomeAdvWarranty => 'Tyre warranty';

  @override
  String get tmHomeAvailable => 'Tyres in stock';

  @override
  String get tmHomeViewAll => 'View all';

  @override
  String get tmHomePromoFit => 'Fit your tyres at the branch';

  @override
  String get tmHomePromoFitCta => 'Book with your order';

  @override
  String get tmHomePromoBattery => 'Your car battery';

  @override
  String get tmHomePromoBatteryCta => 'Browse batteries';

  @override
  String get tmHomeGuide => 'TireMax guide';

  @override
  String get tmHomeAllArticles => 'All articles';

  @override
  String get tmHomeArticleTag => 'Tyre guide';

  @override
  String get tmHomeTalkTitle => 'Need help choosing?';

  @override
  String get tmHomeTalkBody =>
      'Send us a photo of your tyre size and your car model.';

  @override
  String get tmHomeTalkCta => 'Talk to a tyre expert';

  @override
  String get tmHomeBySize => 'By size';

  @override
  String get tmHomeByVehicle => 'By vehicle';

  @override
  String get tmHomeWhere => 'Where do I find the size?';

  @override
  String get tmHomeWidth => 'Width';

  @override
  String get tmHomeRatio => 'Profile';

  @override
  String get tmHomeRim => 'Rim';

  @override
  String get tmHomeSearch => 'Find tyres';

  @override
  String get tmHomeGuideTitle => 'On the tyre sidewall';

  @override
  String get tmHomeGuideBody =>
      'Width 205 mm, profile 55% of the width and a 16-inch rim. Match the size, load and speed rating with your car\'s manual.';

  @override
  String tmHomeWelcome(Object percent) {
    return '$percent% off your first order';
  }

  @override
  String tmHomeWelcomeActive(Object percent) {
    return '$percent% discount activated';
  }

  @override
  String get tmHomeWelcomeActivate => 'Activate discount';

  @override
  String get tmHomeWelcomeRemove => 'Remove discount';

  @override
  String get tmHomeWelcomeDismiss => 'Dismiss offer';

  @override
  String tmHomeWelcomeActivated(Object percent) {
    return '$percent% first-order discount activated';
  }

  @override
  String get tmHomeRecent => 'Recently viewed';

  @override
  String get tmHomeFaqTitle => 'Frequently asked questions';

  @override
  String get tmHomeFaqQ1 => 'How do I confirm the size?';

  @override
  String get tmHomeFaqA1 =>
      'Match the size and the load and speed ratings with your vehicle manual or the driver\'s door sticker.';

  @override
  String get tmHomeFaqAsk => 'Ask the team';

  @override
  String get tmHomeFaqQ2 => 'How do I book fitting?';

  @override
  String get tmHomeFaqA2 =>
      'Choose pickup and fitting at the branch during checkout, then pick the day and time. The booking is final once the branch confirms it.';

  @override
  String get tmHomeFaqQ3 => 'How much is delivery?';

  @override
  String get tmHomeFaqA3 =>
      'Choose your governorate at checkout to see the delivery fee before you confirm.';

  @override
  String get tmStoreTiresOf => 'Tyres';

  @override
  String get tmStoreChangeSize => 'Change size';

  @override
  String get tmStoreSortLabel => 'Sort results';

  @override
  String get tmStoreSortDefault => 'All results';

  @override
  String get tmStoreSortPrice => 'Lowest price';

  @override
  String get tmStoreSortStock => 'In stock only';

  @override
  String get tmStoreEmpty => 'No product available in this size.';

  @override
  String get tmStoreShowAll => 'Show stock alerts';

  @override
  String get tmStoreBrowse => 'Browse the store';

  @override
  String get tmStoreCmpTitle => 'Tyre comparison';

  @override
  String get tmStoreCmpProduct => 'Product';

  @override
  String get tmStoreCmpSize => 'Size';

  @override
  String get tmStoreCmpRating => 'Load & speed';

  @override
  String get tmStoreCmpWarranty => 'Warranty';

  @override
  String tmStoreCmpMonths(Object n) {
    return '$n months';
  }

  @override
  String get tmStoreCmpUnitPrice => 'Unit price';

  @override
  String get tmStoreCmpUnavailable => 'Unavailable';

  @override
  String get tmStoreCmpView => 'View';

  @override
  String get tmStoreCmpMismatch =>
      'Sizes differ. Check your vehicle manual before choosing.';

  @override
  String get tmStoreCmpMatch =>
      'Match load and speed ratings with your vehicle manual before buying.';

  @override
  String get tmStoreCmpClear => 'Clear comparison';

  @override
  String get tmStoreCmpEmpty =>
      'Tap Compare on two cards in the store to see the difference.';

  @override
  String get tmStoreCmpAll => 'All tyres';

  @override
  String get tmFavEmpty =>
      'You haven\'t saved any product yet. Tap the heart to find it here later.';

  @override
  String get tmFavBrowse => 'Browse the store';

  @override
  String get tmFavAdded => 'Added to favourites';

  @override
  String get tmFavRemoved => 'Removed from favourites';

  @override
  String get tmStoreTires => 'Tyres';

  @override
  String get tmStoreBatteries => 'Batteries';

  @override
  String get tmPagesBrand => 'TireMax Iraq';

  @override
  String get tmAccountOrdersUnit => 'orders';

  @override
  String get tmAccountCancelReason => 'Cancellation reason';

  @override
  String get tmAccountRateTitle => 'Rate your products';

  @override
  String get tmAccountRateText =>
      'Your order was delivered. Tell us what you think about each product.';

  @override
  String get tmAccountRated => 'Rated';

  @override
  String get tmAccountRate => 'Rate';

  @override
  String get tmAccountBookingText =>
      'View all your booking details, service, and appointment information.';

  @override
  String get tmAccountCarrier => 'Carrier';

  @override
  String get tmAccountTrackingNo => 'Tracking number';

  @override
  String get tmAccountPhonePh => '07XX XXX XXXX';

  @override
  String get tmAccountPersonalInfo => 'Personal Information';

  @override
  String get tmAccountNotes => 'Notes';

  @override
  String get tmAccountForgot => 'Forgot password?';

  @override
  String get tmAccountForgotMessage =>
      'Hello, I forgot my TireMax account password and need help resetting it.';

  @override
  String tmCheckoutInstMin(Object percent) {
    return 'min $percent%';
  }

  @override
  String get tmCheckoutInstMonthly => 'monthly';

  @override
  String tmCheckoutInstTransfer(Object amount) {
    return 'Transfer $amount to the account below, then upload the receipt.';
  }

  @override
  String get tmProductTitle => 'Product details';
}
