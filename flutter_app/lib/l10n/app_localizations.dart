import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TireMax'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get navStore;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navReservation.
  ///
  /// In en, this message translates to:
  /// **'Reservation'**
  String get navReservation;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get authEmailOrPhone;

  /// No description provided for @authEmailOrPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number is required'**
  String get authEmailOrPhoneRequired;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authPasswordMinLength;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get authFullNameRequired;

  /// No description provided for @authNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long'**
  String get authNameTooLong;

  /// No description provided for @authPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneNumber;

  /// No description provided for @authPhoneNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get authPhoneNumberRequired;

  /// No description provided for @authPhoneTooLong.
  ///
  /// In en, this message translates to:
  /// **'Phone number is too long'**
  String get authPhoneTooLong;

  /// No description provided for @authEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get authEmailOptional;

  /// No description provided for @authEmailTooLong.
  ///
  /// In en, this message translates to:
  /// **'Email is too long'**
  String get authEmailTooLong;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get authInvalidEmail;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get authConfirmPasswordRequired;

  /// No description provided for @authPasswordsMustMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords must match'**
  String get authPasswordsMustMatch;

  /// No description provided for @authAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get authAddressOptional;

  /// No description provided for @authAddressTooLong.
  ///
  /// In en, this message translates to:
  /// **'Address is too long'**
  String get authAddressTooLong;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String profileWelcome(String name);

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get profileAddresses;

  /// No description provided for @profileMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get profileMyOrders;

  /// No description provided for @profileMyBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get profileMyBookings;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileLanguageEnglish;

  /// No description provided for @profileLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get profileLanguageArabic;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get profilePrivacyPolicy;

  /// No description provided for @profileTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get profileTerms;

  /// No description provided for @profileLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogOut;

  /// No description provided for @profileLogOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get profileLogOutConfirm;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonError;

  /// No description provided for @commonEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show here yet'**
  String get commonEmpty;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get commonAddToCart;

  /// No description provided for @commonBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get commonBuyNow;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @cartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get cartCheckout;

  /// No description provided for @cartSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cartSubtotal;

  /// No description provided for @cartTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get cartTotal;

  /// No description provided for @cartQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get cartQuantity;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @checkoutShippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping address'**
  String get checkoutShippingAddress;

  /// No description provided for @checkoutPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get checkoutPaymentMethod;

  /// No description provided for @checkoutPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get checkoutPlaceOrder;

  /// No description provided for @checkoutOrderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get checkoutOrderConfirmed;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any favorites yet'**
  String get favoritesEmpty;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no notifications'**
  String get notificationsEmpty;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Find the right tires for your car'**
  String get homeGreeting;

  /// No description provided for @storeTitle.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeTitle;

  /// No description provided for @servicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get servicesTitle;

  /// No description provided for @reservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservation'**
  String get reservationTitle;

  /// No description provided for @whatsappChat.
  ///
  /// In en, this message translates to:
  /// **'Chat on WhatsApp'**
  String get whatsappChat;

  /// No description provided for @guestLinkedMessage.
  ///
  /// In en, this message translates to:
  /// **'We linked {orders} previous order(s) and {bookings} booking(s) to your account.'**
  String guestLinkedMessage(int orders, int bookings);

  /// No description provided for @controlStartsWith.
  ///
  /// In en, this message translates to:
  /// **'Control starts with'**
  String get controlStartsWith;

  /// No description provided for @theRightTire.
  ///
  /// In en, this message translates to:
  /// **'The right tire'**
  String get theRightTire;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shop, book, and install—all in one place, Powered by the latest global tire service technologies'**
  String get heroSubtitle;

  /// No description provided for @watchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch Video'**
  String get watchVideo;

  /// No description provided for @chooseYourTireNow.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Tire Now'**
  String get chooseYourTireNow;

  /// No description provided for @searchByVehicle.
  ///
  /// In en, this message translates to:
  /// **'Search by Vehicle'**
  String get searchByVehicle;

  /// No description provided for @searchBySize.
  ///
  /// In en, this message translates to:
  /// **'Search by Size'**
  String get searchBySize;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @selectModel.
  ///
  /// In en, this message translates to:
  /// **'Select Model'**
  String get selectModel;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @selectYear.
  ///
  /// In en, this message translates to:
  /// **'Select year'**
  String get selectYear;

  /// No description provided for @make.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get make;

  /// No description provided for @selectMake.
  ///
  /// In en, this message translates to:
  /// **'Select Make'**
  String get selectMake;

  /// No description provided for @width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// No description provided for @selectWidth.
  ///
  /// In en, this message translates to:
  /// **'Select width'**
  String get selectWidth;

  /// No description provided for @aspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Aspect Ratio'**
  String get aspectRatio;

  /// No description provided for @selectAspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Select Aspect Ratio'**
  String get selectAspectRatio;

  /// No description provided for @rimDiameter.
  ///
  /// In en, this message translates to:
  /// **'Rim Diameter'**
  String get rimDiameter;

  /// No description provided for @selectRimDiameter.
  ///
  /// In en, this message translates to:
  /// **'Select Rim Diameter'**
  String get selectRimDiameter;

  /// No description provided for @findYourTireNow.
  ///
  /// In en, this message translates to:
  /// **'Find Your Tire Now'**
  String get findYourTireNow;

  /// No description provided for @recommendedTiresForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended Tires for You'**
  String get recommendedTiresForYou;

  /// No description provided for @recommendedOffersForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended Offers for You'**
  String get recommendedOffersForYou;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @allInOneSolutionsForYourVehicle.
  ///
  /// In en, this message translates to:
  /// **'All-in-One Solutions for Your Vehicle'**
  String get allInOneSolutionsForYourVehicle;

  /// No description provided for @allInOneDescription.
  ///
  /// In en, this message translates to:
  /// **'Find everything your vehicle needs in one place, from premium tires and dependable batteries to expert maintenance and installation services.'**
  String get allInOneDescription;

  /// No description provided for @maintenanceServices.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Services'**
  String get maintenanceServices;

  /// No description provided for @batteryInstallation.
  ///
  /// In en, this message translates to:
  /// **'Battery Installation'**
  String get batteryInstallation;

  /// No description provided for @tireInstallation.
  ///
  /// In en, this message translates to:
  /// **'Tire Installation'**
  String get tireInstallation;

  /// No description provided for @quickAndEasyBooking.
  ///
  /// In en, this message translates to:
  /// **'Quick and Easy Booking'**
  String get quickAndEasyBooking;

  /// No description provided for @bookYourCarServiceNow.
  ///
  /// In en, this message translates to:
  /// **'Book Your Car Service Now!'**
  String get bookYourCarServiceNow;

  /// No description provided for @bookServiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Schedule your vehicle service instantly with our professional team.'**
  String get bookServiceDescription;

  /// No description provided for @smartBookingSystemWithoutConflicts.
  ///
  /// In en, this message translates to:
  /// **'Smart Booking System with No Scheduling Conflicts'**
  String get smartBookingSystemWithoutConflicts;

  /// No description provided for @professionalMaintenanceBySpecializedTeam.
  ///
  /// In en, this message translates to:
  /// **'Professional Maintenance by a Specialized Team'**
  String get professionalMaintenanceBySpecializedTeam;

  /// No description provided for @chooseAppointmentAndBranch.
  ///
  /// In en, this message translates to:
  /// **'Select the Appointment Time and Branch That Suit You Best'**
  String get chooseAppointmentAndBranch;

  /// No description provided for @bookServiceNow.
  ///
  /// In en, this message translates to:
  /// **'Book Your Service Now'**
  String get bookServiceNow;

  /// No description provided for @whyChooseTireMax.
  ///
  /// In en, this message translates to:
  /// **'Why Choose TireMax'**
  String get whyChooseTireMax;

  /// No description provided for @tireMax.
  ///
  /// In en, this message translates to:
  /// **'TireMax'**
  String get tireMax;

  /// No description provided for @genuineWarranty.
  ///
  /// In en, this message translates to:
  /// **'Genuine Warranty'**
  String get genuineWarranty;

  /// No description provided for @genuineWarrantyDescription.
  ///
  /// In en, this message translates to:
  /// **'Get up to three years of instant replacement warranty on all tires and batteries.'**
  String get genuineWarrantyDescription;

  /// No description provided for @routineMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Routine Maintenance'**
  String get routineMaintenance;

  /// No description provided for @quickTurnaround.
  ///
  /// In en, this message translates to:
  /// **'Quick Turnaround'**
  String get quickTurnaround;

  /// No description provided for @fastServiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Our experienced technicians and state-of-the-art equipment guarantee tire installation within minutes.'**
  String get fastServiceDescription;

  /// No description provided for @whatOurCustomersSay.
  ///
  /// In en, this message translates to:
  /// **'What Our Customers Say'**
  String get whatOurCustomersSay;

  /// No description provided for @testimonialName.
  ///
  /// In en, this message translates to:
  /// **'Ahmad Mohamed'**
  String get testimonialName;

  /// No description provided for @testimonialCity.
  ///
  /// In en, this message translates to:
  /// **'Baghdad'**
  String get testimonialCity;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @contactUsDescription.
  ///
  /// In en, this message translates to:
  /// **'Do you have a question or want to book a service? Our expert team is always here to help you and ensure your vehicle performs at its best.'**
  String get contactUsDescription;

  /// No description provided for @customerServiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Customer Service Number'**
  String get customerServiceNumber;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @headOffice.
  ///
  /// In en, this message translates to:
  /// **'Head Office'**
  String get headOffice;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrder;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @productCatalog.
  ///
  /// In en, this message translates to:
  /// **'Product Catalog'**
  String get productCatalog;

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers;

  /// No description provided for @productCatalogDescription.
  ///
  /// In en, this message translates to:
  /// **'Easily find the right tires and batteries for your vehicle.'**
  String get productCatalogDescription;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @filtersDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the filters to find the right product based on size, price, and brand.'**
  String get filtersDescription;

  /// No description provided for @priceRange.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get priceRange;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search for tires, batteries, or brands...'**
  String get searchPlaceholder;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filterBy.
  ///
  /// In en, this message translates to:
  /// **'Filter by'**
  String get filterBy;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @tires.
  ///
  /// In en, this message translates to:
  /// **'Tires'**
  String get tires;

  /// No description provided for @batteries.
  ///
  /// In en, this message translates to:
  /// **'Batteries'**
  String get batteries;

  /// No description provided for @bestSeller.
  ///
  /// In en, this message translates to:
  /// **'Best seller'**
  String get bestSeller;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newBadge;

  /// No description provided for @bestChoice.
  ///
  /// In en, this message translates to:
  /// **'Best choice'**
  String get bestChoice;

  /// No description provided for @specialOffer.
  ///
  /// In en, this message translates to:
  /// **'Special offer'**
  String get specialOffer;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProducts;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get unexpectedError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get addedToCart;

  /// No description provided for @priceIncludesInstallationAndBalancing.
  ///
  /// In en, this message translates to:
  /// **'The price includes installation and wheel balancing in Basra.'**
  String get priceIncludesInstallationAndBalancing;

  /// No description provided for @shippingAvailableAllGovernorates.
  ///
  /// In en, this message translates to:
  /// **'Shipping is available to all governorates.'**
  String get shippingAvailableAllGovernorates;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @countryOfOrigin.
  ///
  /// In en, this message translates to:
  /// **'Country of Origin'**
  String get countryOfOrigin;

  /// No description provided for @treadPattern.
  ///
  /// In en, this message translates to:
  /// **'Tread Pattern'**
  String get treadPattern;

  /// No description provided for @manufactureYear.
  ///
  /// In en, this message translates to:
  /// **'Manufacture year'**
  String get manufactureYear;

  /// No description provided for @usageType.
  ///
  /// In en, this message translates to:
  /// **'Usage type'**
  String get usageType;

  /// No description provided for @loadAndSpeed.
  ///
  /// In en, this message translates to:
  /// **'Load and speed'**
  String get loadAndSpeed;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availability;

  /// No description provided for @availableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNow;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @dualWarrantySystem.
  ///
  /// In en, this message translates to:
  /// **'Dual warranty system'**
  String get dualWarrantySystem;

  /// No description provided for @cca.
  ///
  /// In en, this message translates to:
  /// **'CCA'**
  String get cca;

  /// No description provided for @sizeCode.
  ///
  /// In en, this message translates to:
  /// **'Size code'**
  String get sizeCode;

  /// No description provided for @batteryType.
  ///
  /// In en, this message translates to:
  /// **'Battery type'**
  String get batteryType;

  /// No description provided for @voltageAndCapacity.
  ///
  /// In en, this message translates to:
  /// **'Voltage and capacity'**
  String get voltageAndCapacity;

  /// No description provided for @manufacturesWarranty.
  ///
  /// In en, this message translates to:
  /// **'Manufacture\'s warranty'**
  String get manufacturesWarranty;

  /// No description provided for @manufacturesWarrantyDescription.
  ///
  /// In en, this message translates to:
  /// **'warranty against manufacturing defects for a'**
  String get manufacturesWarrantyDescription;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get months;

  /// No description provided for @authorizedWarranty.
  ///
  /// In en, this message translates to:
  /// **'Authorized Warranty'**
  String get authorizedWarranty;

  /// No description provided for @tireMaxExclusiveMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Exclusive periodic maintenance and follow-up services provided by TireMax agency.'**
  String get tireMaxExclusiveMaintenance;

  /// No description provided for @userReviews.
  ///
  /// In en, this message translates to:
  /// **'User reviews'**
  String get userReviews;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @iraqiDinar.
  ///
  /// In en, this message translates to:
  /// **'Iraqi Dinar'**
  String get iraqiDinar;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @completeVehicleServices.
  ///
  /// In en, this message translates to:
  /// **'Complete Vehicle Services & Maintenance'**
  String get completeVehicleServices;

  /// No description provided for @completeVehicleServicesDescription.
  ///
  /// In en, this message translates to:
  /// **'We provide all your vehicle maintenance needs under one roof at Tire Max Iraq, delivering premium quality, precision, speed, and a genuine warranty with every service.'**
  String get completeVehicleServicesDescription;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get bookNow;

  /// No description provided for @modernTechnology.
  ///
  /// In en, this message translates to:
  /// **'Modern Technology'**
  String get modernTechnology;

  /// No description provided for @modernTechnologyDescription.
  ///
  /// In en, this message translates to:
  /// **'Unmatched precision in every digital inspection.'**
  String get modernTechnologyDescription;

  /// No description provided for @serviceJourneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Service Journey in 4 Simple Steps'**
  String get serviceJourneyTitle;

  /// No description provided for @whyChooseTireMaxServices.
  ///
  /// In en, this message translates to:
  /// **'Why Choose Tire Max?'**
  String get whyChooseTireMaxServices;

  /// No description provided for @dedicatedSupport.
  ///
  /// In en, this message translates to:
  /// **'Dedicated Support'**
  String get dedicatedSupport;

  /// No description provided for @dedicatedSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'Ongoing assistance, even after purchase.'**
  String get dedicatedSupportDescription;

  /// No description provided for @dedicatedSupportDescriptionHighlight.
  ///
  /// In en, this message translates to:
  /// **'even after purchase.'**
  String get dedicatedSupportDescriptionHighlight;

  /// No description provided for @customerCareDescription.
  ///
  /// In en, this message translates to:
  /// **'At Tire Max, we treat your vehicle as if it were our own. Our advanced system keeps you informed and supported, helping you stay safe on the road.'**
  String get customerCareDescription;

  /// No description provided for @customerSatisfaction.
  ///
  /// In en, this message translates to:
  /// **'Customer Satisfaction'**
  String get customerSatisfaction;

  /// No description provided for @ctaTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to Keep Your Vehicle in Top Condition?'**
  String get ctaTitle;

  /// No description provided for @ctaDescription.
  ///
  /// In en, this message translates to:
  /// **'Don\'t wait for a breakdown. Book your service appointment today and enjoy peace of mind and safer driving on the road.'**
  String get ctaDescription;

  /// No description provided for @bookYourAppointmentNow.
  ///
  /// In en, this message translates to:
  /// **'Book Your Appointment Now'**
  String get bookYourAppointmentNow;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @youHave.
  ///
  /// In en, this message translates to:
  /// **'You Have'**
  String get youHave;

  /// No description provided for @orderWord.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orderWord;

  /// No description provided for @reservationWord.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservationWord;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @onTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the Way'**
  String get onTheWay;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumber;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @manageBookingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage all your service bookings'**
  String get manageBookingsDescription;

  /// No description provided for @noBookingYet.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get noBookingYet;

  /// No description provided for @bookingNumber.
  ///
  /// In en, this message translates to:
  /// **'Booking Number'**
  String get bookingNumber;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking'**
  String get cancelBooking;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummary;

  /// No description provided for @grandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand total'**
  String get grandTotal;

  /// No description provided for @shippingFee.
  ///
  /// In en, this message translates to:
  /// **'Shipping fee'**
  String get shippingFee;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @needHelp.
  ///
  /// In en, this message translates to:
  /// **'Need Help?'**
  String get needHelp;

  /// No description provided for @supportDescription.
  ///
  /// In en, this message translates to:
  /// **'Our support team is available around the clock to answer your questions and assist you.'**
  String get supportDescription;

  /// No description provided for @chatWithAnExpert.
  ///
  /// In en, this message translates to:
  /// **'Talk to an Expert'**
  String get chatWithAnExpert;

  /// No description provided for @orderConfirmedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your order has been confirmed successfully.'**
  String get orderConfirmedSuccessfully;

  /// No description provided for @orderConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you for choosing Tire Max. We have received your order and are preparing it with the utmost care.'**
  String get orderConfirmationMessage;

  /// No description provided for @orderReference.
  ///
  /// In en, this message translates to:
  /// **'Order reference'**
  String get orderReference;

  /// No description provided for @createAccountToTrack.
  ///
  /// In en, this message translates to:
  /// **'Create an account to track your orders and get faster checkout next time.'**
  String get createAccountToTrack;

  /// No description provided for @createAccountCta.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountCta;

  /// No description provided for @branchPickup.
  ///
  /// In en, this message translates to:
  /// **'Branch Pickup'**
  String get branchPickup;

  /// No description provided for @estimatedDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Estimated Delivery Date'**
  String get estimatedDeliveryDate;

  /// No description provided for @deliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Delivery status'**
  String get deliveryStatus;

  /// No description provided for @businessDays.
  ///
  /// In en, this message translates to:
  /// **'Business Days'**
  String get businessDays;

  /// No description provided for @readyForPickup.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get readyForPickup;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @orderDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'View all your order details, delivery status, and payment information.'**
  String get orderDetailsDescription;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrder;

  /// No description provided for @keepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep Order'**
  String get keepOrder;

  /// No description provided for @cancelOrderWarning.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to restore the order once it has been canceled.'**
  String get cancelOrderWarning;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @shoppingCart.
  ///
  /// In en, this message translates to:
  /// **'Shopping cart'**
  String get shoppingCart;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get emptyCart;

  /// No description provided for @goToShopping.
  ///
  /// In en, this message translates to:
  /// **'Go to shopping'**
  String get goToShopping;

  /// No description provided for @enterOfferCode.
  ///
  /// In en, this message translates to:
  /// **'Enter offer code'**
  String get enterOfferCode;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @offerApplied.
  ///
  /// In en, this message translates to:
  /// **'Offer applied'**
  String get offerApplied;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to checkout'**
  String get proceedToCheckout;

  /// No description provided for @flexible72HourReturnGuarantee.
  ///
  /// In en, this message translates to:
  /// **'Flexible 72-Hour Return Guarantee'**
  String get flexible72HourReturnGuarantee;

  /// No description provided for @easyReturnsAndExchangesDescription.
  ///
  /// In en, this message translates to:
  /// **'Your satisfaction is protected! Enjoy easy returns and exchanges.'**
  String get easyReturnsAndExchangesDescription;

  /// No description provided for @sixMonthAfterSalesSupport.
  ///
  /// In en, this message translates to:
  /// **'6-Month After-Sales Support'**
  String get sixMonthAfterSalesSupport;

  /// No description provided for @afterSalesSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'We\'re always here for you! Enjoy exceptional after-sales service.'**
  String get afterSalesSupportDescription;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @orderType.
  ///
  /// In en, this message translates to:
  /// **'Order Type'**
  String get orderType;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourFullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @phoneNumberPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'+98560054'**
  String get phoneNumberPlaceholder;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailOptional;

  /// No description provided for @emailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailPlaceholder;

  /// No description provided for @haveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account?'**
  String get haveAnAccount;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @createAccountWithOrder.
  ///
  /// In en, this message translates to:
  /// **'Create an account with this order'**
  String get createAccountWithOrder;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a password (min 6 characters)'**
  String get passwordPlaceholder;

  /// No description provided for @branchLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branchLabel;

  /// No description provided for @selectBranch.
  ///
  /// In en, this message translates to:
  /// **'Select branch'**
  String get selectBranch;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// No description provided for @selectGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Select governorate'**
  String get selectGovernorate;

  /// No description provided for @fullAddress.
  ///
  /// In en, this message translates to:
  /// **'Full address'**
  String get fullAddress;

  /// No description provided for @fullAddressPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your street name, building or house number, and the nearest landmark...'**
  String get fullAddressPlaceholder;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add notes'**
  String get notesPlaceholder;

  /// No description provided for @noPaymentMethodsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No payment methods available'**
  String get noPaymentMethodsAvailable;

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get confirmOrder;

  /// No description provided for @confirmOrderDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'By clicking \'Confirm Order,\' you agree to the Terms and Conditions.'**
  String get confirmOrderDisclaimer;

  /// No description provided for @accountNotCreated.
  ///
  /// In en, this message translates to:
  /// **'Your order was placed, but we couldn\'t create the account.'**
  String get accountNotCreated;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @bookServiceAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book a Service Appointment'**
  String get bookServiceAppointment;

  /// No description provided for @bookServiceAppointmentDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the service and time that work best for you. We provide your vehicle with the highest level of care, precision, and efficiency.'**
  String get bookServiceAppointmentDescription;

  /// No description provided for @chooseRequiredService.
  ///
  /// In en, this message translates to:
  /// **'Choose the Service You Need'**
  String get chooseRequiredService;

  /// No description provided for @chooseNearestBranch.
  ///
  /// In en, this message translates to:
  /// **'Choose the Branch Closest to You'**
  String get chooseNearestBranch;

  /// No description provided for @chooseDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Preferred Date and Time'**
  String get chooseDateAndTime;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a Date'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a Time'**
  String get chooseTime;

  /// No description provided for @chooseDateFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a date first to view available time slots.'**
  String get chooseDateFirst;

  /// No description provided for @noTimeAvailable.
  ///
  /// In en, this message translates to:
  /// **'No available slots for this date. Please choose another date.'**
  String get noTimeAvailable;

  /// No description provided for @continueToConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Continue to Confirmation'**
  String get continueToConfirmation;

  /// No description provided for @bookingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Booking Confirmation'**
  String get bookingConfirmation;

  /// No description provided for @reviewBookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Review your booking details before confirming.'**
  String get reviewBookingDetails;

  /// No description provided for @bookingSummary.
  ///
  /// In en, this message translates to:
  /// **'Booking Summary'**
  String get bookingSummary;

  /// No description provided for @service.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get service;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branch;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @estimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated Cost'**
  String get estimatedCost;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get minute;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact information'**
  String get contactInformation;

  /// No description provided for @confirmBookingButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBookingButton;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get fullNameRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Iraqi phone number (e.g. 07701234567)'**
  String get phoneInvalid;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @bookingDateInPast.
  ///
  /// In en, this message translates to:
  /// **'Please choose a date and time in the future'**
  String get bookingDateInPast;

  /// No description provided for @bookingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get bookingSuccess;

  /// No description provided for @bookingReference.
  ///
  /// In en, this message translates to:
  /// **'Booking reference'**
  String get bookingReference;

  /// No description provided for @viewBooking.
  ///
  /// In en, this message translates to:
  /// **'View booking'**
  String get viewBooking;

  /// No description provided for @createAccountToTrackBookings.
  ///
  /// In en, this message translates to:
  /// **'Create an account to track and manage your bookings.'**
  String get createAccountToTrackBookings;

  /// No description provided for @importantNotes.
  ///
  /// In en, this message translates to:
  /// **'Important Notes'**
  String get importantNotes;

  /// No description provided for @arriveEarlyNote.
  ///
  /// In en, this message translates to:
  /// **'Please arrive 10 minutes before your scheduled appointment.'**
  String get arriveEarlyNote;

  /// No description provided for @lateArrivalNote.
  ///
  /// In en, this message translates to:
  /// **'Late arrivals may result in your appointment being rescheduled.'**
  String get lateArrivalNote;

  /// No description provided for @modifyBookingNote.
  ///
  /// In en, this message translates to:
  /// **'You may cancel or modify your booking up to 24 hours in advance.'**
  String get modifyBookingNote;

  /// No description provided for @chooseService.
  ///
  /// In en, this message translates to:
  /// **'Choose a Service'**
  String get chooseService;

  /// No description provided for @chooseBranch.
  ///
  /// In en, this message translates to:
  /// **'Choose a Branch'**
  String get chooseBranch;

  /// No description provided for @chooseAppointment.
  ///
  /// In en, this message translates to:
  /// **'Choose an Appointment'**
  String get chooseAppointment;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm Booking'**
  String get confirmBooking;

  /// No description provided for @step1.
  ///
  /// In en, this message translates to:
  /// **'Step 1'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In en, this message translates to:
  /// **'Step 2'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In en, this message translates to:
  /// **'Step 3'**
  String get step3;

  /// No description provided for @step4.
  ///
  /// In en, this message translates to:
  /// **'Step 4'**
  String get step4;

  /// No description provided for @chooseRequiredServiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Select the type of service required for your vehicle.'**
  String get chooseRequiredServiceDescription;

  /// No description provided for @chooseThisService.
  ///
  /// In en, this message translates to:
  /// **'Choose this service'**
  String get chooseThisService;

  /// No description provided for @chooseThisBranch.
  ///
  /// In en, this message translates to:
  /// **'Choose this branch'**
  String get chooseThisBranch;

  /// No description provided for @selectedService.
  ///
  /// In en, this message translates to:
  /// **'Selected Service'**
  String get selectedService;

  /// No description provided for @selectedBranch.
  ///
  /// In en, this message translates to:
  /// **'Selected Branch'**
  String get selectedBranch;

  /// No description provided for @branchInformation.
  ///
  /// In en, this message translates to:
  /// **'Branch Information'**
  String get branchInformation;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @km.
  ///
  /// In en, this message translates to:
  /// **'KM'**
  String get km;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @savedProductsDescription.
  ///
  /// In en, this message translates to:
  /// **'Products you\'ve saved for later.'**
  String get savedProductsDescription;

  /// No description provided for @noFavoriteProducts.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have favorite products yet'**
  String get noFavoriteProducts;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsHeadingDescription.
  ///
  /// In en, this message translates to:
  /// **'Stay up to date with the latest updates on your orders and bookings'**
  String get notificationsHeadingDescription;

  /// No description provided for @bestTiresInIraq.
  ///
  /// In en, this message translates to:
  /// **'Best Tires in Iraq'**
  String get bestTiresInIraq;

  /// No description provided for @chooseYourPerfectTire.
  ///
  /// In en, this message translates to:
  /// **'Choose the Right Tire for Iraq\'s Summer'**
  String get chooseYourPerfectTire;

  /// No description provided for @chooseYourPerfectTireDescription.
  ///
  /// In en, this message translates to:
  /// **'Carefully selected options that provide a safe and comfortable driving experience throughout the summer.'**
  String get chooseYourPerfectTireDescription;

  /// No description provided for @youDontHaveNotifications.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any notifications'**
  String get youDontHaveNotifications;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsRead;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @webProfileWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get webProfileWelcome;

  /// No description provided for @webProfileAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get webProfileAddresses;

  /// No description provided for @webProfileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get webProfileSettings;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profileLogout;

  /// No description provided for @bookNewService.
  ///
  /// In en, this message translates to:
  /// **'Book a New Service'**
  String get bookNewService;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @upcomingBookings.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Bookings'**
  String get upcomingBookings;

  /// No description provided for @primaryAddress.
  ///
  /// In en, this message translates to:
  /// **'Primary Address'**
  String get primaryAddress;

  /// No description provided for @profileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileFullName;

  /// No description provided for @profilePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get profilePhoneNumber;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @profilePersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get profilePersonalInformation;

  /// No description provided for @recentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent Orders'**
  String get recentOrders;

  /// No description provided for @noReservationYet.
  ///
  /// In en, this message translates to:
  /// **'No reservation yet'**
  String get noReservationYet;

  /// No description provided for @noAddressYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added an address yet'**
  String get noAddressYet;

  /// No description provided for @manageAddressesDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your delivery addresses'**
  String get manageAddressesDescription;

  /// No description provided for @savedAddresses.
  ///
  /// In en, this message translates to:
  /// **'Saved Addresses'**
  String get savedAddresses;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Address'**
  String get addAddress;

  /// No description provided for @defaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Default Address'**
  String get defaultAddress;

  /// No description provided for @setAsDefaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Set as Default Address'**
  String get setAsDefaultAddress;

  /// No description provided for @setAsDefaultAddressWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to set this address as your default address?'**
  String get setAsDefaultAddressWarning;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @removeAddress.
  ///
  /// In en, this message translates to:
  /// **'Remove Address'**
  String get removeAddress;

  /// No description provided for @removeAddressWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this address? This action cannot be undone.'**
  String get removeAddressWarning;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get selectCity;

  /// No description provided for @selectCityIsRequired.
  ///
  /// In en, this message translates to:
  /// **'City selection is required'**
  String get selectCityIsRequired;

  /// No description provided for @selectGovernorateIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Governorate selection is required'**
  String get selectGovernorateIsRequired;

  /// No description provided for @theAddressIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Address is required'**
  String get theAddressIsRequired;

  /// No description provided for @theAddressMustBeMoreThen12Character.
  ///
  /// In en, this message translates to:
  /// **'The address must be more than 12 characters'**
  String get theAddressMustBeMoreThen12Character;

  /// No description provided for @profileFullAddress.
  ///
  /// In en, this message translates to:
  /// **'Full Address'**
  String get profileFullAddress;

  /// No description provided for @profileFullAddressPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your street name, house number, and nearest landmark...'**
  String get profileFullAddressPlaceholder;

  /// No description provided for @createAddress.
  ///
  /// In en, this message translates to:
  /// **'Add Address'**
  String get createAddress;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @accountSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your personal information and security settings'**
  String get accountSettingsDescription;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get profileEmail;

  /// No description provided for @securityAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Security & Password'**
  String get securityAndPassword;

  /// No description provided for @profileConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get profileConfirmPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @orderUpdates.
  ///
  /// In en, this message translates to:
  /// **'Order Updates'**
  String get orderUpdates;

  /// No description provided for @orderUpdatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications about your order status'**
  String get orderUpdatesDescription;

  /// No description provided for @offersAndDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Offers & Discounts'**
  String get offersAndDiscounts;

  /// No description provided for @offersAndDiscountsDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications about special offers'**
  String get offersAndDiscountsDescription;

  /// No description provided for @newsletter.
  ///
  /// In en, this message translates to:
  /// **'Newsletter'**
  String get newsletter;

  /// No description provided for @newsletterDescription.
  ///
  /// In en, this message translates to:
  /// **'Get the latest news and product updates'**
  String get newsletterDescription;

  /// No description provided for @smsMessages.
  ///
  /// In en, this message translates to:
  /// **'SMS Messages'**
  String get smsMessages;

  /// No description provided for @smsMessagesDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive text messages for important updates'**
  String get smsMessagesDescription;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @passwordsMustMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords must match'**
  String get passwordsMustMatch;

  /// No description provided for @passwordConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Password confirmation is required'**
  String get passwordConfirmationRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long'**
  String get passwordMinLength;

  /// No description provided for @emailMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Email must not exceed 120 characters'**
  String get emailMaxLength;

  /// No description provided for @nameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Name must not exceed 120 characters'**
  String get nameMaxLength;

  /// No description provided for @nameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 6 characters long'**
  String get nameMinLength;

  /// No description provided for @emailPlaceholderProfile.
  ///
  /// In en, this message translates to:
  /// **'example@example.com'**
  String get emailPlaceholderProfile;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegister;

  /// No description provided for @authWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get authWelcome;

  /// No description provided for @enterEmailOrPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone number'**
  String get enterEmailOrPhoneNumber;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterPhoneNumber;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @confirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get confirmYourPassword;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your address'**
  String get enterAddress;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutTitle;

  /// No description provided for @logoutWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out? You\'ll be redirected to the home page.'**
  String get logoutWarning;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutConfirm;

  /// No description provided for @logoutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get logoutCancel;

  /// No description provided for @testimonials0.
  ///
  /// In en, this message translates to:
  /// **'The best tire service in Baghdad. Punctual appointments, highly competitive prices, and the laser wheel balancing made a noticeable difference in my driving experience.'**
  String get testimonials0;

  /// No description provided for @testimonials1.
  ///
  /// In en, this message translates to:
  /// **'The warranty is truly genuine. I had a minor issue with one of the tires, and it was replaced immediately with no hassle at all. I highly recommend them.'**
  String get testimonials1;

  /// No description provided for @testimonials2.
  ///
  /// In en, this message translates to:
  /// **'A very smooth purchase experience on the website. I booked an appointment and went to the branch, and my tires were installed in less than 15 minutes. Thank you, TireMax.'**
  String get testimonials2;

  /// No description provided for @journey0Title.
  ///
  /// In en, this message translates to:
  /// **'Choose a Service'**
  String get journey0Title;

  /// No description provided for @journey0Desc.
  ///
  /// In en, this message translates to:
  /// **'Browse our services and select the one you need.'**
  String get journey0Desc;

  /// No description provided for @journey1Title.
  ///
  /// In en, this message translates to:
  /// **'Schedule Your Appointment'**
  String get journey1Title;

  /// No description provided for @journey1Desc.
  ///
  /// In en, this message translates to:
  /// **'Pick the date and time that work best for you.'**
  String get journey1Desc;

  /// No description provided for @journey2Title.
  ///
  /// In en, this message translates to:
  /// **'Visit Our Service Center'**
  String get journey2Title;

  /// No description provided for @journey2Desc.
  ///
  /// In en, this message translates to:
  /// **'Our team will be ready to welcome you.'**
  String get journey2Desc;

  /// No description provided for @journey3Title.
  ///
  /// In en, this message translates to:
  /// **'Pick Up Your Vehicle'**
  String get journey3Title;

  /// No description provided for @journey3Desc.
  ///
  /// In en, this message translates to:
  /// **'Collect your vehicle, fully serviced and backed by our service warranty.'**
  String get journey3Desc;

  /// No description provided for @whyChoose0Title.
  ///
  /// In en, this message translates to:
  /// **'Certified Experts'**
  String get whyChoose0Title;

  /// No description provided for @whyChoose0Desc.
  ///
  /// In en, this message translates to:
  /// **'Our internationally trained technicians deliver trusted expertise.'**
  String get whyChoose0Desc;

  /// No description provided for @whyChoose1Title.
  ///
  /// In en, this message translates to:
  /// **'Advanced Equipment'**
  String get whyChoose1Title;

  /// No description provided for @whyChoose1Desc.
  ///
  /// In en, this message translates to:
  /// **'Powered by the latest inspection technology.'**
  String get whyChoose1Desc;

  /// No description provided for @whyChoose2Title.
  ///
  /// In en, this message translates to:
  /// **'Fast Turnaround'**
  String get whyChoose2Title;

  /// No description provided for @whyChoose2Desc.
  ///
  /// In en, this message translates to:
  /// **'We value your time and complete services efficiently.'**
  String get whyChoose2Desc;

  /// No description provided for @whyChoose3Title.
  ///
  /// In en, this message translates to:
  /// **'Service Warranty'**
  String get whyChoose3Title;

  /// No description provided for @whyChoose3Desc.
  ///
  /// In en, this message translates to:
  /// **'Confidence that extends beyond the repair.'**
  String get whyChoose3Desc;

  /// No description provided for @whyChoose4Title.
  ///
  /// In en, this message translates to:
  /// **'Exceptional Precision'**
  String get whyChoose4Title;

  /// No description provided for @whyChoose4Desc.
  ///
  /// In en, this message translates to:
  /// **'Attention to every detail for outstanding results.'**
  String get whyChoose4Desc;

  /// No description provided for @features0Title.
  ///
  /// In en, this message translates to:
  /// **'Smart Reminders'**
  String get features0Title;

  /// No description provided for @features0Desc.
  ///
  /// In en, this message translates to:
  /// **'Automatic reminders for oil changes and tire replacements.'**
  String get features0Desc;

  /// No description provided for @features1Title.
  ///
  /// In en, this message translates to:
  /// **'24/7 Technical Support'**
  String get features1Title;

  /// No description provided for @features1Desc.
  ///
  /// In en, this message translates to:
  /// **'Our experts are available anytime to answer your questions.'**
  String get features1Desc;

  /// No description provided for @features2Title.
  ///
  /// In en, this message translates to:
  /// **'Free Inspections'**
  String get features2Title;

  /// No description provided for @features2Desc.
  ///
  /// In en, this message translates to:
  /// **'Complimentary tire pressure and tire safety checks for our customers.'**
  String get features2Desc;

  /// No description provided for @features3Title.
  ///
  /// In en, this message translates to:
  /// **'Extended Warranty'**
  String get features3Title;

  /// No description provided for @features3Desc.
  ///
  /// In en, this message translates to:
  /// **'Enjoy added peace of mind with our genuine warranty plans.'**
  String get features3Desc;

  /// No description provided for @privacyPolicyDescription.
  ///
  /// In en, this message translates to:
  /// **'At Tire Max Iraq, we are committed to protecting your privacy and ensuring the security of your personal data. This policy explains how we handle your information with transparency and care.'**
  String get privacyPolicyDescription;

  /// No description provided for @dataCollection.
  ///
  /// In en, this message translates to:
  /// **'Data Collection'**
  String get dataCollection;

  /// No description provided for @dataCollectionDescription.
  ///
  /// In en, this message translates to:
  /// **'We collect information that you provide directly to us when using our services, including:'**
  String get dataCollectionDescription;

  /// No description provided for @vehicleData.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Data: Vehicle type, tire size, and maintenance history.'**
  String get vehicleData;

  /// No description provided for @paymentInformation.
  ///
  /// In en, this message translates to:
  /// **'Payment Information: Financial transaction details (processed through encrypted channels).'**
  String get paymentInformation;

  /// No description provided for @locationData.
  ///
  /// In en, this message translates to:
  /// **'Location Data: To provide roadside assistance services and locate the nearest branch.'**
  String get locationData;

  /// No description provided for @howWeUseInformation.
  ///
  /// In en, this message translates to:
  /// **'How We Use Information'**
  String get howWeUseInformation;

  /// No description provided for @howWeUseInformationDescription.
  ///
  /// In en, this message translates to:
  /// **'We use your data to improve your driving experience, personalize technical offers, and ensure tire safety through regular maintenance reminders. We do not sell your data to third parties for marketing purposes.'**
  String get howWeUseInformationDescription;

  /// No description provided for @dataProtection.
  ///
  /// In en, this message translates to:
  /// **'Data Protection'**
  String get dataProtection;

  /// No description provided for @dataProtectionDescription.
  ///
  /// In en, this message translates to:
  /// **'We implement military-grade encryption protocols (AES-256) to protect our databases. Access to personal information is restricted to employees who need it to serve you.'**
  String get dataProtectionDescription;

  /// No description provided for @userRights.
  ///
  /// In en, this message translates to:
  /// **'User Rights'**
  String get userRights;

  /// No description provided for @userRightsDescription.
  ///
  /// In en, this message translates to:
  /// **'You have the full right to access your data, correct it, or request its permanent deletion from our systems. You may also object to the processing of your data at any time.'**
  String get userRightsDescription;

  /// No description provided for @havePrivacyQuestions.
  ///
  /// In en, this message translates to:
  /// **'Have Questions About Privacy?'**
  String get havePrivacyQuestions;

  /// No description provided for @havePrivacyQuestionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Our legal and technical teams are ready to answer all your questions.'**
  String get havePrivacyQuestionsDescription;

  /// No description provided for @termsAndConditionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Tire Max Iraq. These Terms and Conditions govern your use of our website and services. By accessing our services, you agree to be bound by these terms in full.'**
  String get termsAndConditionsDescription;

  /// No description provided for @introductionParagraph1.
  ///
  /// In en, this message translates to:
  /// **'This agreement is entered into between you and Tire Max Iraq. These terms apply to all visitors, users, and others who access or use the service.'**
  String get introductionParagraph1;

  /// No description provided for @introductionParagraph2.
  ///
  /// In en, this message translates to:
  /// **'Please read these terms carefully before using the website. If you do not agree to any part of these terms, you may not access the service.'**
  String get introductionParagraph2;

  /// No description provided for @informationAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Information Accuracy'**
  String get informationAccuracy;

  /// No description provided for @informationAccuracyDescription.
  ///
  /// In en, this message translates to:
  /// **'All information provided during registration must be accurate, current, and complete.'**
  String get informationAccuracyDescription;

  /// No description provided for @accountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account Security'**
  String get accountSecurity;

  /// No description provided for @accountSecurityDescription.
  ///
  /// In en, this message translates to:
  /// **'You are responsible for maintaining the confidentiality of your password and for all activities that occur under your account.'**
  String get accountSecurityDescription;

  /// No description provided for @purchasesAndPaymentsParagraph1.
  ///
  /// In en, this message translates to:
  /// **'We reserve the right to refuse or cancel your order at any time for certain reasons, including but not limited to product availability, errors in product descriptions or pricing, or errors in your order.'**
  String get purchasesAndPaymentsParagraph1;

  /// No description provided for @purchasesAndPaymentsParagraph2.
  ///
  /// In en, this message translates to:
  /// **'Payments are made in Iraqi Dinar according to the exchange rate announced by the store.'**
  String get purchasesAndPaymentsParagraph2;

  /// No description provided for @purchasesAndPaymentsParagraph3.
  ///
  /// In en, this message translates to:
  /// **'We use secure and encrypted payment gateways to protect your financial information.'**
  String get purchasesAndPaymentsParagraph3;

  /// No description provided for @warrantiesDescription.
  ///
  /// In en, this message translates to:
  /// **'All tires sold through Tire Max Iraq come with a manufacturer\'s warranty against manufacturing defects. Warranty periods and conditions vary by brand and model. The warranty does not cover damage resulting from:'**
  String get warrantiesDescription;

  /// No description provided for @misuse.
  ///
  /// In en, this message translates to:
  /// **'Misuse'**
  String get misuse;

  /// No description provided for @incorrectInstallation.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Installation Outside Our Centers'**
  String get incorrectInstallation;

  /// No description provided for @improperStorage.
  ///
  /// In en, this message translates to:
  /// **'Improper Storage'**
  String get improperStorage;

  /// No description provided for @limitationOfLiabilityParagraph1.
  ///
  /// In en, this message translates to:
  /// **'Under no circumstances shall Tire Max Iraq, its directors, employees, or partners be liable for any indirect, incidental, special, consequential, or punitive damages, including but not limited to loss of profits, data, use, or goodwill.'**
  String get limitationOfLiabilityParagraph1;

  /// No description provided for @limitationOfLiabilityParagraph2.
  ///
  /// In en, this message translates to:
  /// **'We strive to provide the most accurate information, but we do not guarantee that the website will be free from technical or typographical errors.'**
  String get limitationOfLiabilityParagraph2;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated: May 20, 2024'**
  String get lastUpdated;

  /// No description provided for @contactMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Your message has been sent. We will get back to you soon.'**
  String get contactMessageSent;

  /// No description provided for @inquirySubject.
  ///
  /// In en, this message translates to:
  /// **'Inquiry Subject'**
  String get inquirySubject;

  /// No description provided for @inquiryAboutPrices.
  ///
  /// In en, this message translates to:
  /// **'Inquiry about prices'**
  String get inquiryAboutPrices;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @howCanWeHelpYouToday.
  ///
  /// In en, this message translates to:
  /// **'How can we help you today'**
  String get howCanWeHelpYouToday;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @orContactImmediatelyVia.
  ///
  /// In en, this message translates to:
  /// **'Or contact us instantly via:'**
  String get orContactImmediatelyVia;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Reference and phone number are required'**
  String get required;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'No order or booking found for these details'**
  String get notFound;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again'**
  String get error;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Track your order or booking'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Enter your reference number and the phone number used when ordering.'**
  String get description;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get track;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @cancelBookingWarning.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to restore the booking once it has been canceled.'**
  String get cancelBookingWarning;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep Booking'**
  String get keepBooking;

  /// No description provided for @rescheduleBooking.
  ///
  /// In en, this message translates to:
  /// **'Reschedule Booking'**
  String get rescheduleBooking;

  /// No description provided for @rescheduleBookingWarning.
  ///
  /// In en, this message translates to:
  /// **'Rescheduling will cancel your current booking. Are you sure?'**
  String get rescheduleBookingWarning;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @headerBookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get headerBookNow;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now!'**
  String get now;

  /// No description provided for @phoneNumberMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Phone number must not exceed 20 digits'**
  String get phoneNumberMaxLength;

  /// No description provided for @clearCartQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear cart?'**
  String get clearCartQuestion;

  /// No description provided for @clearCartBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove all items from your cart.'**
  String get clearCartBody;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearCartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear cart'**
  String get clearCartTooltip;

  /// No description provided for @bookYourCarService.
  ///
  /// In en, this message translates to:
  /// **'Book Your Car Service'**
  String get bookYourCarService;

  /// No description provided for @whyChoosePrefix.
  ///
  /// In en, this message translates to:
  /// **'Why Choose '**
  String get whyChoosePrefix;

  /// No description provided for @bookingDetail.
  ///
  /// In en, this message translates to:
  /// **'Booking Detail'**
  String get bookingDetail;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @dateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateAndTime;

  /// No description provided for @couldNotCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel the booking.'**
  String get couldNotCancelBooking;

  /// No description provided for @couldNotRescheduleBooking.
  ///
  /// In en, this message translates to:
  /// **'Could not reschedule the booking.'**
  String get couldNotRescheduleBooking;

  /// No description provided for @noServicesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No services available.'**
  String get noServicesAvailable;

  /// No description provided for @noBranchesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No branches available.'**
  String get noBranchesAvailable;

  /// No description provided for @selectADate.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get selectADate;

  /// No description provided for @ongoingAssistancePrefix.
  ///
  /// In en, this message translates to:
  /// **'Ongoing assistance, '**
  String get ongoingAssistancePrefix;

  /// No description provided for @privacyPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information: Name, email address, and phone number.'**
  String get privacyPersonalInformation;

  /// No description provided for @legalSectionIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get legalSectionIntroduction;

  /// No description provided for @legalSectionUserObligations.
  ///
  /// In en, this message translates to:
  /// **'User Obligations'**
  String get legalSectionUserObligations;

  /// No description provided for @legalSectionPurchasesAndPayments.
  ///
  /// In en, this message translates to:
  /// **'Purchases & Payments'**
  String get legalSectionPurchasesAndPayments;

  /// No description provided for @legalSectionWarranties.
  ///
  /// In en, this message translates to:
  /// **'Warranties'**
  String get legalSectionWarranties;

  /// No description provided for @legalSectionLimitationOfLiability.
  ///
  /// In en, this message translates to:
  /// **'Limitation of Liability'**
  String get legalSectionLimitationOfLiability;

  /// No description provided for @minutesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesCount(int count);

  /// No description provided for @couldNotCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel the order.'**
  String get couldNotCancelOrder;

  /// No description provided for @bookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Booking failed.'**
  String get bookingFailed;

  /// No description provided for @couldNotPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Could not place order.'**
  String get couldNotPlaceOrder;

  /// No description provided for @pleaseFillRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields.'**
  String get pleaseFillRequiredFields;

  /// No description provided for @phoneMax20.
  ///
  /// In en, this message translates to:
  /// **'Phone number must not exceed 20 digits'**
  String get phoneMax20;

  /// No description provided for @addressMax255.
  ///
  /// In en, this message translates to:
  /// **'The address must not exceed 255 characters'**
  String get addressMax255;

  /// No description provided for @setAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get setAsDefault;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @nameMax120.
  ///
  /// In en, this message translates to:
  /// **'Name must be at most 120 characters'**
  String get nameMax120;

  /// No description provided for @phoneMax30.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at most 30 characters'**
  String get phoneMax30;

  /// No description provided for @subjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Subject is required'**
  String get subjectRequired;

  /// No description provided for @subjectMax190.
  ///
  /// In en, this message translates to:
  /// **'Subject must be at most 190 characters'**
  String get subjectMax190;

  /// No description provided for @messageRequired.
  ///
  /// In en, this message translates to:
  /// **'Message is required'**
  String get messageRequired;

  /// No description provided for @messageMax5000.
  ///
  /// In en, this message translates to:
  /// **'Message must be at most 5000 characters'**
  String get messageMax5000;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The connection timed out. Please try again.'**
  String get errTimeout;

  /// No description provided for @errConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server. Check your internet connection.'**
  String get errConnection;

  /// No description provided for @errCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get errCancelled;

  /// No description provided for @errBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'A secure connection could not be established.'**
  String get errBadCertificate;

  /// No description provided for @errSomethingWrongTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errSomethingWrongTryAgain;

  /// No description provided for @errUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errUnexpected;

  /// No description provided for @somethingWentWrongPeriod.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrongPeriod;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusComplete;

  /// No description provided for @statusRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled'**
  String get statusRescheduled;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @iqdLabel.
  ///
  /// In en, this message translates to:
  /// **'IQD'**
  String get iqdLabel;

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// No description provided for @bookingNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Please check wheel balance too'**
  String get bookingNotesHint;

  /// No description provided for @trafficAccidents.
  ///
  /// In en, this message translates to:
  /// **'Traffic Accidents'**
  String get trafficAccidents;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// No description provided for @addToFavoritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavoritesLabel;

  /// No description provided for @removeFromFavoritesLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavoritesLabel;

  /// No description provided for @emptyStateDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyStateDefaultTitle;

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String resultsCount(int count);

  /// No description provided for @sectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sectionDescription;

  /// No description provided for @sectionSpecs.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get sectionSpecs;

  /// No description provided for @sectionWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get sectionWarranty;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @productCopied.
  ///
  /// In en, this message translates to:
  /// **'Product details copied'**
  String get productCopied;

  /// No description provided for @shareProduct.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareProduct;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String durationMinutes(int n);

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more products'**
  String get loadMoreFailed;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @copyReference.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyReference;

  /// No description provided for @referenceCopied.
  ///
  /// In en, this message translates to:
  /// **'Reference copied'**
  String get referenceCopied;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @itemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Item removed'**
  String get itemRemoved;

  /// No description provided for @haveOfferCode.
  ///
  /// In en, this message translates to:
  /// **'Have an offer code?'**
  String get haveOfferCode;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @stepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @viewOrder.
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get viewOrder;

  /// No description provided for @profileSectionActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get profileSectionActivity;

  /// No description provided for @profileSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// No description provided for @profileSectionSupport.
  ///
  /// In en, this message translates to:
  /// **'Support & legal'**
  String get profileSectionSupport;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @filterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get filterUpcoming;

  /// No description provided for @orderProgress.
  ///
  /// In en, this message translates to:
  /// **'Order progress'**
  String get orderProgress;

  /// No description provided for @bookingProgress.
  ///
  /// In en, this message translates to:
  /// **'Booking progress'**
  String get bookingProgress;

  /// No description provided for @orderStepPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get orderStepPlaced;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Tires, batteries & expert service'**
  String get splashTagline;

  /// No description provided for @onbTitle1.
  ///
  /// In en, this message translates to:
  /// **'Premium tires, best prices'**
  String get onbTitle1;

  /// No description provided for @onbBody1.
  ///
  /// In en, this message translates to:
  /// **'Browse top brands and find the exact tire for your car by size or vehicle.'**
  String get onbBody1;

  /// No description provided for @onbTitle2.
  ///
  /// In en, this message translates to:
  /// **'Book service in minutes'**
  String get onbTitle2;

  /// No description provided for @onbBody2.
  ///
  /// In en, this message translates to:
  /// **'Reserve tire fitting and battery installation at the branch nearest to you.'**
  String get onbBody2;

  /// No description provided for @onbTitle3.
  ///
  /// In en, this message translates to:
  /// **'Fast delivery or pick-up'**
  String get onbTitle3;

  /// No description provided for @onbBody3.
  ///
  /// In en, this message translates to:
  /// **'Pay online or in installments and track every order in real time.'**
  String get onbBody3;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbGetStarted;

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareTitle;

  /// No description provided for @compareEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add products to compare them side by side.'**
  String get compareEmpty;

  /// No description provided for @compareBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse products'**
  String get compareBrowse;

  /// No description provided for @compareClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get compareClear;

  /// No description provided for @compareRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get compareRemove;

  /// No description provided for @compareAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to compare'**
  String get compareAdd;

  /// No description provided for @compareRemoveLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove from compare'**
  String get compareRemoveLabel;

  /// No description provided for @compareFull.
  ///
  /// In en, this message translates to:
  /// **'Compare up to 3 tyres'**
  String get compareFull;

  /// No description provided for @compareBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get compareBrand;

  /// No description provided for @compareSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get compareSize;

  /// No description provided for @comparePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get comparePrice;

  /// No description provided for @compareLoadIndex.
  ///
  /// In en, this message translates to:
  /// **'Load index'**
  String get compareLoadIndex;

  /// No description provided for @compareSpeedRating.
  ///
  /// In en, this message translates to:
  /// **'Speed rating'**
  String get compareSpeedRating;

  /// No description provided for @compareUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get compareUsage;

  /// No description provided for @compareStock.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get compareStock;

  /// No description provided for @compareWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get compareWarranty;

  /// No description provided for @compareInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get compareInStock;

  /// No description provided for @compareOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get compareOutOfStock;

  /// No description provided for @payInInstallments.
  ///
  /// In en, this message translates to:
  /// **'Pay in installments'**
  String get payInInstallments;

  /// No description provided for @installmentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Pay a down payment now, the rest monthly'**
  String get installmentsDescription;

  /// No description provided for @installmentPlan.
  ///
  /// In en, this message translates to:
  /// **'Installment plan'**
  String get installmentPlan;

  /// No description provided for @downPayment.
  ///
  /// In en, this message translates to:
  /// **'Down payment'**
  String get downPayment;

  /// No description provided for @numberOfMonths.
  ///
  /// In en, this message translates to:
  /// **'Number of months'**
  String get numberOfMonths;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @proofOfDownPayment.
  ///
  /// In en, this message translates to:
  /// **'Proof of down payment'**
  String get proofOfDownPayment;

  /// No description provided for @transferDownPaymentTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer the down payment to the account below, then upload the receipt.'**
  String get transferDownPaymentTo;

  /// No description provided for @transferTotalTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer {amount} to this account, then send us the receipt on WhatsApp.'**
  String transferTotalTo(String amount);

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get bankName;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumber;

  /// No description provided for @uploadProof.
  ///
  /// In en, this message translates to:
  /// **'Upload receipt (JPG / PNG)'**
  String get uploadProof;

  /// No description provided for @bankDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Bank details are not available right now.'**
  String get bankDetailsUnavailable;

  /// No description provided for @proofRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload the transfer receipt'**
  String get proofRequired;

  /// No description provided for @proofTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The receipt must be 5MB or smaller'**
  String get proofTooLarge;

  /// No description provided for @monthsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String monthsCount(int count);

  /// No description provided for @monthlyTimes.
  ///
  /// In en, this message translates to:
  /// **'{months} × monthly'**
  String monthlyTimes(int months);

  /// No description provided for @invalidDownPayment.
  ///
  /// In en, this message translates to:
  /// **'Down payment must be at least {percent}% and less than the total'**
  String invalidDownPayment(int percent);

  /// No description provided for @minDownPayment.
  ///
  /// In en, this message translates to:
  /// **'Minimum: {amount}'**
  String minDownPayment(String amount);

  /// No description provided for @journeyChooseService.
  ///
  /// In en, this message translates to:
  /// **'Choose a Service'**
  String get journeyChooseService;

  /// No description provided for @journeyChooseServiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse our services and select the one you need.'**
  String get journeyChooseServiceDesc;

  /// No description provided for @journeySchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule Your Appointment'**
  String get journeySchedule;

  /// No description provided for @journeyScheduleDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick the date and time that work best for you.'**
  String get journeyScheduleDesc;

  /// No description provided for @journeyVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit Our Service Center'**
  String get journeyVisit;

  /// No description provided for @journeyVisitDesc.
  ///
  /// In en, this message translates to:
  /// **'Our team will be ready to welcome you.'**
  String get journeyVisitDesc;

  /// No description provided for @journeyPickUp.
  ///
  /// In en, this message translates to:
  /// **'Pick Up Your Vehicle'**
  String get journeyPickUp;

  /// No description provided for @journeyPickUpDesc.
  ///
  /// In en, this message translates to:
  /// **'Collect your vehicle, fully serviced and backed by our service warranty.'**
  String get journeyPickUpDesc;

  /// No description provided for @certifiedExperts.
  ///
  /// In en, this message translates to:
  /// **'Certified Experts'**
  String get certifiedExperts;

  /// No description provided for @certifiedExpertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Our internationally trained technicians deliver trusted expertise.'**
  String get certifiedExpertsDescription;

  /// No description provided for @advancedEquipment.
  ///
  /// In en, this message translates to:
  /// **'Advanced Equipment'**
  String get advancedEquipment;

  /// No description provided for @advancedEquipmentDescription.
  ///
  /// In en, this message translates to:
  /// **'Powered by the latest inspection technology.'**
  String get advancedEquipmentDescription;

  /// No description provided for @fastTurnaround.
  ///
  /// In en, this message translates to:
  /// **'Fast Turnaround'**
  String get fastTurnaround;

  /// No description provided for @fastTurnaroundDescription.
  ///
  /// In en, this message translates to:
  /// **'We value your time and complete services efficiently.'**
  String get fastTurnaroundDescription;

  /// No description provided for @serviceWarranty.
  ///
  /// In en, this message translates to:
  /// **'Service Warranty'**
  String get serviceWarranty;

  /// No description provided for @serviceWarrantyDescription.
  ///
  /// In en, this message translates to:
  /// **'Confidence that extends beyond the repair.'**
  String get serviceWarrantyDescription;

  /// No description provided for @exceptionalPrecision.
  ///
  /// In en, this message translates to:
  /// **'Exceptional Precision'**
  String get exceptionalPrecision;

  /// No description provided for @exceptionalPrecisionDescription.
  ///
  /// In en, this message translates to:
  /// **'Attention to every detail for outstanding results.'**
  String get exceptionalPrecisionDescription;

  /// No description provided for @testimonial1.
  ///
  /// In en, this message translates to:
  /// **'The best tire service in Baghdad. Punctual appointments, highly competitive prices, and the laser wheel balancing made a noticeable difference in my driving experience.'**
  String get testimonial1;

  /// No description provided for @testimonial2.
  ///
  /// In en, this message translates to:
  /// **'The warranty is truly genuine. I had a minor issue with one of the tires, and it was replaced immediately with no hassle at all. I highly recommend them.'**
  String get testimonial2;

  /// No description provided for @testimonial3.
  ///
  /// In en, this message translates to:
  /// **'A very smooth purchase experience on the website. I booked an appointment and went to the branch, and my tires were installed in less than 15 minutes. Thank you, TireMax.'**
  String get testimonial3;

  /// No description provided for @testimonialName1.
  ///
  /// In en, this message translates to:
  /// **'Ahmad Mohamed'**
  String get testimonialName1;

  /// No description provided for @testimonialName2.
  ///
  /// In en, this message translates to:
  /// **'Ahmad Mohamed'**
  String get testimonialName2;

  /// No description provided for @testimonialName3.
  ///
  /// In en, this message translates to:
  /// **'Ahmad Mohamed'**
  String get testimonialName3;

  /// No description provided for @testimonialCity1.
  ///
  /// In en, this message translates to:
  /// **'Baghdad'**
  String get testimonialCity1;

  /// No description provided for @testimonialCity2.
  ///
  /// In en, this message translates to:
  /// **'Baghdad'**
  String get testimonialCity2;

  /// No description provided for @testimonialCity3.
  ///
  /// In en, this message translates to:
  /// **'Baghdad'**
  String get testimonialCity3;

  /// No description provided for @payCod.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get payCod;

  /// No description provided for @payBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get payBankTransfer;

  /// No description provided for @payOnline.
  ///
  /// In en, this message translates to:
  /// **'Online payment'**
  String get payOnline;

  /// No description provided for @writeAReview.
  ///
  /// In en, this message translates to:
  /// **'Write a Review'**
  String get writeAReview;

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRating;

  /// No description provided for @yourComment.
  ///
  /// In en, this message translates to:
  /// **'Your comment'**
  String get yourComment;

  /// No description provided for @commentPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts about this product...'**
  String get commentPlaceholder;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get submitReview;

  /// No description provided for @reviewSubmittedPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Review submitted and pending approval'**
  String get reviewSubmittedPendingApproval;

  /// No description provided for @footerCompanyDescription.
  ///
  /// In en, this message translates to:
  /// **'We are committed to delivering the highest standards of quality in tire and vehicle maintenance services to our customers across Iraq, offering world-class brands and guaranteed performance.'**
  String get footerCompanyDescription;

  /// No description provided for @quickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick links'**
  String get quickLinks;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get aboutUs;

  /// No description provided for @serviceCenter.
  ///
  /// In en, this message translates to:
  /// **'Service center'**
  String get serviceCenter;

  /// No description provided for @footerAddress.
  ///
  /// In en, this message translates to:
  /// **'Baghdad, Karrada, Al-Saadoun Street'**
  String get footerAddress;

  /// No description provided for @allRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'© 2024 TiraMax Iraq. All rights reserved'**
  String get allRightsReserved;

  /// No description provided for @aboutTireMax.
  ///
  /// In en, this message translates to:
  /// **'About TireMax'**
  String get aboutTireMax;

  /// No description provided for @followUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get followUs;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @bookAtTheCenter.
  ///
  /// In en, this message translates to:
  /// **'Book at the center'**
  String get bookAtTheCenter;

  /// No description provided for @compareProfileEntry.
  ///
  /// In en, this message translates to:
  /// **'Compare products'**
  String get compareProfileEntry;

  /// No description provided for @installmentPlanMonths.
  ///
  /// In en, this message translates to:
  /// **'Installment plan · {months} months'**
  String installmentPlanMonths(int months);

  /// No description provided for @monthlyInstallment.
  ///
  /// In en, this message translates to:
  /// **'Monthly installment'**
  String get monthlyInstallment;

  /// No description provided for @viewPaymentProof.
  ///
  /// In en, this message translates to:
  /// **'View payment proof'**
  String get viewPaymentProof;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get workingHours;

  /// No description provided for @paymentMethodRequired.
  ///
  /// In en, this message translates to:
  /// **'Payment method selection is required'**
  String get paymentMethodRequired;

  /// No description provided for @notesMax500.
  ///
  /// In en, this message translates to:
  /// **'Notes must not exceed 500 characters'**
  String get notesMax500;

  /// No description provided for @whyPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'What makes Tire Max different'**
  String get whyPointsTitle;

  /// No description provided for @whyQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Product quality'**
  String get whyQualityTitle;

  /// No description provided for @whyQualityText.
  ///
  /// In en, this message translates to:
  /// **'Original tires and batteries from trusted global brands.'**
  String get whyQualityText;

  /// No description provided for @whyPricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Competitive prices'**
  String get whyPricesTitle;

  /// No description provided for @whyPricesText.
  ///
  /// In en, this message translates to:
  /// **'Fair prices, real discounts and installment options.'**
  String get whyPricesText;

  /// No description provided for @whyWarrantyTitle.
  ///
  /// In en, this message translates to:
  /// **'Real warranty'**
  String get whyWarrantyTitle;

  /// No description provided for @whyWarrantyText.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer and agency warranty on every product.'**
  String get whyWarrantyText;

  /// No description provided for @whyEquipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'American equipment'**
  String get whyEquipmentTitle;

  /// No description provided for @whyEquipmentText.
  ///
  /// In en, this message translates to:
  /// **'Fitting and balancing with the latest American machines.'**
  String get whyEquipmentText;

  /// No description provided for @whyInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Free fitting & balancing'**
  String get whyInstallTitle;

  /// No description provided for @whyInstallText.
  ///
  /// In en, this message translates to:
  /// **'Professional installation and free wheel balancing.'**
  String get whyInstallText;

  /// No description provided for @whyAfterSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'After-sales service'**
  String get whyAfterSalesTitle;

  /// No description provided for @whyAfterSalesText.
  ///
  /// In en, this message translates to:
  /// **'We stay with you after the purchase for checks and support.'**
  String get whyAfterSalesText;

  /// No description provided for @brandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Our brands'**
  String get brandsTitle;

  /// No description provided for @installTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy now, pay in installments'**
  String get installTitle;

  /// No description provided for @installDesc.
  ///
  /// In en, this message translates to:
  /// **'Split your purchase over {months} months. Calculate your monthly payment below.'**
  String installDesc(String months);

  /// No description provided for @installPrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get installPrice;

  /// No description provided for @installMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get installMonths;

  /// No description provided for @installDown.
  ///
  /// In en, this message translates to:
  /// **'Down payment'**
  String get installDown;

  /// No description provided for @installMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly installment'**
  String get installMonthly;

  /// No description provided for @installNote.
  ///
  /// In en, this message translates to:
  /// **'Estimate only; final terms are confirmed at checkout.'**
  String get installNote;

  /// No description provided for @hotOffers.
  ///
  /// In en, this message translates to:
  /// **'Hottest offers & discounts'**
  String get hotOffers;

  /// No description provided for @bestSellers.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get bestSellers;

  /// No description provided for @ourServices.
  ///
  /// In en, this message translates to:
  /// **'Tire Max services'**
  String get ourServices;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book an appointment'**
  String get bookAppointment;

  /// No description provided for @ourBranches.
  ///
  /// In en, this message translates to:
  /// **'Our branches'**
  String get ourBranches;

  /// No description provided for @viewMap.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get viewMap;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'What our customers say'**
  String get reviewsTitle;

  /// No description provided for @googleReviews.
  ///
  /// In en, this message translates to:
  /// **'See our Google reviews'**
  String get googleReviews;

  /// No description provided for @articlesTitle.
  ///
  /// In en, this message translates to:
  /// **'Articles & videos'**
  String get articlesTitle;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @saveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAmount;

  /// No description provided for @endsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in'**
  String get endsIn;

  /// No description provided for @unitDays.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get unitDays;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get unitHours;

  /// No description provided for @unitMinutes.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get unitMinutes;

  /// No description provided for @unitSeconds.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get unitSeconds;

  /// No description provided for @expertTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to a tire expert'**
  String get expertTitle;

  /// No description provided for @callNow.
  ///
  /// In en, this message translates to:
  /// **'Call now'**
  String get callNow;

  /// No description provided for @whatsappLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappLabel;

  /// No description provided for @noArticles.
  ///
  /// In en, this message translates to:
  /// **'No articles yet'**
  String get noArticles;

  /// No description provided for @productionYear.
  ///
  /// In en, this message translates to:
  /// **'Production year'**
  String get productionYear;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewsCount(int count);

  /// No description provided for @selectQuantity.
  ///
  /// In en, this message translates to:
  /// **'Select quantity'**
  String get selectQuantity;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get buyNow;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'TireMax — your trusted partner for tires, batteries and fitting services in Iraq'**
  String get aboutTagline;

  /// No description provided for @aboutStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Our story'**
  String get aboutStoryTitle;

  /// No description provided for @aboutStatYears.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get aboutStatYears;

  /// No description provided for @aboutStatBrands.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get aboutStatBrands;

  /// No description provided for @aboutStatCustomers.
  ///
  /// In en, this message translates to:
  /// **'Happy customers'**
  String get aboutStatCustomers;

  /// No description provided for @aboutStatGovernorates.
  ///
  /// In en, this message translates to:
  /// **'Governorates served'**
  String get aboutStatGovernorates;

  /// No description provided for @aboutVisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Our vision'**
  String get aboutVisionTitle;

  /// No description provided for @aboutVisionText.
  ///
  /// In en, this message translates to:
  /// **'To be the first destination for vehicle care in Iraq.'**
  String get aboutVisionText;

  /// No description provided for @aboutQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Quality & warranty'**
  String get aboutQualityTitle;

  /// No description provided for @aboutQualityText.
  ///
  /// In en, this message translates to:
  /// **'Genuine products with agency warranty and after-sales care.'**
  String get aboutQualityText;

  /// No description provided for @aboutExpertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitting experts'**
  String get aboutExpertsTitle;

  /// No description provided for @aboutExpertsText.
  ///
  /// In en, this message translates to:
  /// **'Trained technicians and modern American equipment for precise fitting.'**
  String get aboutExpertsText;

  /// No description provided for @aboutCtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to equip your car?'**
  String get aboutCtaTitle;

  /// No description provided for @aboutShop.
  ///
  /// In en, this message translates to:
  /// **'Shop tires'**
  String get aboutShop;

  /// No description provided for @aboutBook.
  ///
  /// In en, this message translates to:
  /// **'Book an appointment'**
  String get aboutBook;

  /// No description provided for @aboutUsTitle.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get aboutUsTitle;

  /// No description provided for @freeInstallation.
  ///
  /// In en, this message translates to:
  /// **'Free installation'**
  String get freeInstallation;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'What does your car need today?'**
  String get homeHeadline;

  /// No description provided for @homeOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get homeOffers;

  /// No description provided for @homeLimitedTime.
  ///
  /// In en, this message translates to:
  /// **'Limited time'**
  String get homeLimitedTime;

  /// No description provided for @homeFreeInstallDesc.
  ///
  /// In en, this message translates to:
  /// **'When you buy 4 tires'**
  String get homeFreeInstallDesc;

  /// No description provided for @homeBookInMinute.
  ///
  /// In en, this message translates to:
  /// **'Book in a minute'**
  String get homeBookInMinute;

  /// No description provided for @homeBookServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Book your car service'**
  String get homeBookServiceTitle;

  /// No description provided for @homeBookServiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick the service, branch and time that suit you — no waiting.'**
  String get homeBookServiceDesc;

  /// No description provided for @homeTrackOrderDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your order number and phone'**
  String get homeTrackOrderDesc;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to TireMax'**
  String get homeWelcome;

  /// No description provided for @productWarrantyMonths.
  ///
  /// In en, this message translates to:
  /// **'{months}-month warranty'**
  String productWarrantyMonths(int months);

  /// No description provided for @productFastDelivery.
  ///
  /// In en, this message translates to:
  /// **'Fast delivery'**
  String get productFastDelivery;

  /// No description provided for @noiseLevel.
  ///
  /// In en, this message translates to:
  /// **'Noise level'**
  String get noiseLevel;

  /// No description provided for @tireWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get tireWeight;

  /// No description provided for @customerRating.
  ///
  /// In en, this message translates to:
  /// **'Customer rating'**
  String get customerRating;

  /// No description provided for @inStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get inStockOnly;

  /// No description provided for @usageSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get usageSummer;

  /// No description provided for @usageWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get usageWinter;

  /// No description provided for @usageAllSeason.
  ///
  /// In en, this message translates to:
  /// **'All season'**
  String get usageAllSeason;

  /// No description provided for @usageAllTerrain.
  ///
  /// In en, this message translates to:
  /// **'All terrain'**
  String get usageAllTerrain;

  /// No description provided for @expertOpinion.
  ///
  /// In en, this message translates to:
  /// **'Expert opinion'**
  String get expertOpinion;

  /// No description provided for @upToDb.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} dB'**
  String upToDb(String n);

  /// No description provided for @starsUp.
  ///
  /// In en, this message translates to:
  /// **'{n} stars and up'**
  String starsUp(String n);

  /// No description provided for @soldCount.
  ///
  /// In en, this message translates to:
  /// **'{n} sold'**
  String soldCount(String n);

  /// No description provided for @viewsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} views'**
  String viewsCount(String n);

  /// No description provided for @fittingTime.
  ///
  /// In en, this message translates to:
  /// **'Fitting about {n} min'**
  String fittingTime(int n);

  /// No description provided for @tmShellMyCar.
  ///
  /// In en, this message translates to:
  /// **'My car'**
  String get tmShellMyCar;

  /// No description provided for @tmShellAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get tmShellAccount;

  /// No description provided for @tmShellCompare.
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get tmShellCompare;

  /// No description provided for @tmShellFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get tmShellFavorites;

  /// No description provided for @tmShellNotifications.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get tmShellNotifications;

  /// No description provided for @tmShellClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tmShellClose;

  /// No description provided for @tmShellNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get tmShellNeedHelp;

  /// No description provided for @tmHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get tmHelpTitle;

  /// No description provided for @tmHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Not sure about the size? Send a photo of the numbers on the tyre sidewall to our expert.'**
  String get tmHelpBody;

  /// No description provided for @tmHelpOpen.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get tmHelpOpen;

  /// No description provided for @tmHelpNote.
  ///
  /// In en, this message translates to:
  /// **'This opens TireMax on WhatsApp. You can edit the message before sending.'**
  String get tmHelpNote;

  /// No description provided for @tmHelpHello.
  ///
  /// In en, this message translates to:
  /// **'Hello TireMax, '**
  String get tmHelpHello;

  /// No description provided for @tmHelpDefault.
  ///
  /// In en, this message translates to:
  /// **'I need help choosing the right tyre'**
  String get tmHelpDefault;

  /// No description provided for @tmHelpMyCar.
  ///
  /// In en, this message translates to:
  /// **', my car is {car}'**
  String tmHelpMyCar(String car);

  /// No description provided for @tmCarShow.
  ///
  /// In en, this message translates to:
  /// **'Show tyres'**
  String get tmCarShow;

  /// No description provided for @tmCarEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tmCarEdit;

  /// No description provided for @tmCarDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get tmCarDelete;

  /// No description provided for @tmCarDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your car was removed'**
  String get tmCarDeleted;

  /// No description provided for @tmCmpAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Compare'**
  String get tmCmpAdd;

  /// No description provided for @tmCmpAdded.
  ///
  /// In en, this message translates to:
  /// **'✓ In comparison'**
  String get tmCmpAdded;

  /// No description provided for @tmCardInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get tmCardInStock;

  /// No description provided for @tmCardOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get tmCardOutOfStock;

  /// No description provided for @tmCardPerUnit.
  ///
  /// In en, this message translates to:
  /// **'per tyre'**
  String get tmCardPerUnit;

  /// No description provided for @tmCardPriceLater.
  ///
  /// In en, this message translates to:
  /// **'Price when available'**
  String get tmCardPriceLater;

  /// No description provided for @tmCardChooseQty.
  ///
  /// In en, this message translates to:
  /// **'Choose quantity'**
  String get tmCardChooseQty;

  /// No description provided for @tmCardAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get tmCardAddToCart;

  /// No description provided for @tmCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tmCardDetails;

  /// No description provided for @tmCardAskNote.
  ///
  /// In en, this message translates to:
  /// **'Price not listed yet'**
  String get tmCardAskNote;

  /// No description provided for @tmCardAskPrice.
  ///
  /// In en, this message translates to:
  /// **'Ask about the price'**
  String get tmCardAskPrice;

  /// No description provided for @tmCardAskLead.
  ///
  /// In en, this message translates to:
  /// **'I want to ask about {name} {size}, what is the price?'**
  String tmCardAskLead(String name, String size);

  /// No description provided for @tmFinderMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get tmFinderMake;

  /// No description provided for @tmFinderModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get tmFinderModel;

  /// No description provided for @tmFinderYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get tmFinderYear;

  /// No description provided for @tmFinderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed size'**
  String get tmFinderConfirmed;

  /// No description provided for @tmFinderChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get tmFinderChoose;

  /// No description provided for @tmFinderSave.
  ///
  /// In en, this message translates to:
  /// **'Save and search'**
  String get tmFinderSave;

  /// No description provided for @tmFinderNote.
  ///
  /// In en, this message translates to:
  /// **'Pick the size from your car\'s manual. The model alone is not enough to confirm fitment.'**
  String get tmFinderNote;

  /// No description provided for @tmAlertStock.
  ///
  /// In en, this message translates to:
  /// **'Notify me when available'**
  String get tmAlertStock;

  /// No description provided for @tmAlertPrice.
  ///
  /// In en, this message translates to:
  /// **'Alert me if the price drops'**
  String get tmAlertPrice;

  /// No description provided for @tmAlertActive.
  ///
  /// In en, this message translates to:
  /// **'Alert on · manage'**
  String get tmAlertActive;

  /// No description provided for @tmAlertUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get tmAlertUnavailable;

  /// No description provided for @tmAlertPriceSoon.
  ///
  /// In en, this message translates to:
  /// **'Price being updated'**
  String get tmAlertPriceSoon;

  /// No description provided for @tmAlertAsk.
  ///
  /// In en, this message translates to:
  /// **'Do you agree to get one WhatsApp alert for this product only?'**
  String get tmAlertAsk;

  /// No description provided for @tmAlertAskSize.
  ///
  /// In en, this message translates to:
  /// **'Do you agree to get one WhatsApp alert for this product in this size only?'**
  String get tmAlertAskSize;

  /// No description provided for @tmAlertPhone.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get tmAlertPhone;

  /// No description provided for @tmAlertPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Iraqi mobile number'**
  String get tmAlertPhoneInvalid;

  /// No description provided for @tmAlertNote.
  ///
  /// In en, this message translates to:
  /// **'One message only, then the alert closes.'**
  String get tmAlertNote;

  /// No description provided for @tmAlertAgree.
  ///
  /// In en, this message translates to:
  /// **'Yes, alert me'**
  String get tmAlertAgree;

  /// No description provided for @tmAlertDone.
  ///
  /// In en, this message translates to:
  /// **'Alert saved'**
  String get tmAlertDone;

  /// No description provided for @tmAlertDoneStock.
  ///
  /// In en, this message translates to:
  /// **'We will message you on WhatsApp as soon as it is back in stock.'**
  String get tmAlertDoneStock;

  /// No description provided for @tmAlertDonePrice.
  ///
  /// In en, this message translates to:
  /// **'We will message you on WhatsApp if the price drops.'**
  String get tmAlertDonePrice;

  /// No description provided for @tmAlertCancelled.
  ///
  /// In en, this message translates to:
  /// **'Alert cancelled'**
  String get tmAlertCancelled;

  /// No description provided for @tmAlertCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel alert'**
  String get tmAlertCancel;

  /// No description provided for @tmAlertOk.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tmAlertOk;

  /// No description provided for @tmAlertError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the alert. Please try again.'**
  String get tmAlertError;

  /// No description provided for @tmPagesHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tmPagesHome;

  /// No description provided for @tmPagesWa.
  ///
  /// In en, this message translates to:
  /// **'Chat with us on WhatsApp'**
  String get tmPagesWa;

  /// No description provided for @tmPagesShopTires.
  ///
  /// In en, this message translates to:
  /// **'Shop tires'**
  String get tmPagesShopTires;

  /// No description provided for @tmPagesBranchServices.
  ///
  /// In en, this message translates to:
  /// **'Branch services'**
  String get tmPagesBranchServices;

  /// No description provided for @tmPagesContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get tmPagesContactUs;

  /// No description provided for @tmPagesAskTeam.
  ///
  /// In en, this message translates to:
  /// **'Ask the team'**
  String get tmPagesAskTeam;

  /// No description provided for @tmPagesServicesCrumb.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get tmPagesServicesCrumb;

  /// No description provided for @tmPagesServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance and fitting services'**
  String get tmPagesServicesTitle;

  /// No description provided for @tmPagesServicesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tmPagesServicesAll;

  /// No description provided for @tmPagesServicesTires.
  ///
  /// In en, this message translates to:
  /// **'Tires'**
  String get tmPagesServicesTires;

  /// No description provided for @tmPagesServicesBatteries.
  ///
  /// In en, this message translates to:
  /// **'Batteries'**
  String get tmPagesServicesBatteries;

  /// No description provided for @tmPagesServicesCheck.
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get tmPagesServicesCheck;

  /// No description provided for @tmPagesServicesMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String tmPagesServicesMinutes(Object n);

  /// No description provided for @tmPagesServicesBook.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get tmPagesServicesBook;

  /// No description provided for @tmPagesServicesDetails.
  ///
  /// In en, this message translates to:
  /// **'Service details'**
  String get tmPagesServicesDetails;

  /// No description provided for @tmPagesServicesDetailsOf.
  ///
  /// In en, this message translates to:
  /// **'Details of {name}'**
  String tmPagesServicesDetailsOf(Object name);

  /// No description provided for @tmPagesServicesIncludes.
  ///
  /// In en, this message translates to:
  /// **'What does the service include?'**
  String get tmPagesServicesIncludes;

  /// No description provided for @tmPagesServicesBrowseTires.
  ///
  /// In en, this message translates to:
  /// **'Browse tires'**
  String get tmPagesServicesBrowseTires;

  /// No description provided for @tmPagesServicesBrowseBatteries.
  ///
  /// In en, this message translates to:
  /// **'Browse batteries'**
  String get tmPagesServicesBrowseBatteries;

  /// No description provided for @tmPagesServicesBookYours.
  ///
  /// In en, this message translates to:
  /// **'Book your appointment'**
  String get tmPagesServicesBookYours;

  /// No description provided for @tmPagesServicesAllServices.
  ///
  /// In en, this message translates to:
  /// **'All services'**
  String get tmPagesServicesAllServices;

  /// No description provided for @tmPagesServicesToday.
  ///
  /// In en, this message translates to:
  /// **'Today {from} – {to}'**
  String tmPagesServicesToday(Object from, Object to);

  /// No description provided for @tmPagesServicesClosedToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get tmPagesServicesClosedToday;

  /// No description provided for @tmPagesServicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No services are available right now.'**
  String get tmPagesServicesEmpty;

  /// No description provided for @tmPagesServicesLead.
  ///
  /// In en, this message translates to:
  /// **'I want to book a service at the branch'**
  String get tmPagesServicesLead;

  /// No description provided for @tmPagesServicesLeadOne.
  ///
  /// In en, this message translates to:
  /// **'I have a question about the service {name}'**
  String tmPagesServicesLeadOne(Object name);

  /// No description provided for @tmPagesServicesEmptyGroup.
  ///
  /// In en, this message translates to:
  /// **'No services in this category right now.'**
  String get tmPagesServicesEmptyGroup;

  /// No description provided for @tmPagesBookBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get tmPagesBookBranch;

  /// No description provided for @tmPagesBookName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get tmPagesBookName;

  /// No description provided for @tmPagesBookNamePh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ali Ahmed'**
  String get tmPagesBookNamePh;

  /// No description provided for @tmPagesBookPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get tmPagesBookPhone;

  /// No description provided for @tmPagesBookDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get tmPagesBookDay;

  /// No description provided for @tmPagesBookHour.
  ///
  /// In en, this message translates to:
  /// **'Time (Basra time)'**
  String get tmPagesBookHour;

  /// No description provided for @tmPagesBookPickHour.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get tmPagesBookPickHour;

  /// No description provided for @tmPagesBookNoSlots.
  ///
  /// In en, this message translates to:
  /// **'No appointments are available on this day. Pick another day.'**
  String get tmPagesBookNoSlots;

  /// No description provided for @tmPagesBookConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get tmPagesBookConfirm;

  /// No description provided for @tmPagesBookSending.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get tmPagesBookSending;

  /// No description provided for @tmPagesBookPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your booking is awaiting branch confirmation'**
  String get tmPagesBookPendingTitle;

  /// No description provided for @tmPagesBookReference.
  ///
  /// In en, this message translates to:
  /// **'Booking reference'**
  String get tmPagesBookReference;

  /// No description provided for @tmPagesBookDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tmPagesBookDone;

  /// No description provided for @tmPagesAboutCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Tire care'**
  String get tmPagesAboutCareTitle;

  /// No description provided for @tmPagesAboutCareText.
  ///
  /// In en, this message translates to:
  /// **'Our team checks the size with you and offers fitting, balancing and alignment on American equipment. See each service\'s details before you book.'**
  String get tmPagesAboutCareText;

  /// No description provided for @tmPagesAboutBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Batteries and after-sales service'**
  String get tmPagesAboutBatteryTitle;

  /// No description provided for @tmPagesAboutBatteryText.
  ///
  /// In en, this message translates to:
  /// **'We help you confirm your battery\'s specifications before you buy. For any warranty question, have the product name and your order number ready so the team can follow up with you.'**
  String get tmPagesAboutBatteryText;

  /// No description provided for @tmPagesAboutIntro.
  ///
  /// In en, this message translates to:
  /// **'From our branch on Al-Tijari Street in Basra, we help you pick the right tires and batteries for your car. We fit them at the center and deliver across Iraq.'**
  String get tmPagesAboutIntro;

  /// No description provided for @tmPagesArticlesTitle.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get tmPagesArticlesTitle;

  /// No description provided for @tmPagesArticlesLabel.
  ///
  /// In en, this message translates to:
  /// **'Articles and tips'**
  String get tmPagesArticlesLabel;

  /// No description provided for @tmPagesArticlesReadGuide.
  ///
  /// In en, this message translates to:
  /// **'Read the guide'**
  String get tmPagesArticlesReadGuide;

  /// No description provided for @tmPagesArticlesRead.
  ///
  /// In en, this message translates to:
  /// **'Read the article'**
  String get tmPagesArticlesRead;

  /// No description provided for @tmPagesArticlesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No articles have been published yet.'**
  String get tmPagesArticlesEmpty;

  /// No description provided for @tmPagesArticlesWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch the video'**
  String get tmPagesArticlesWatch;

  /// No description provided for @tmPagesArticlesCrumb.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s guide'**
  String get tmPagesArticlesCrumb;

  /// No description provided for @tmPagesArticlesCatTires.
  ///
  /// In en, this message translates to:
  /// **'Tire guide'**
  String get tmPagesArticlesCatTires;

  /// No description provided for @tmPagesArticlesCatBatteries.
  ///
  /// In en, this message translates to:
  /// **'Battery guide'**
  String get tmPagesArticlesCatBatteries;

  /// No description provided for @tmPagesArticlesCatGuide.
  ///
  /// In en, this message translates to:
  /// **'Quick guide'**
  String get tmPagesArticlesCatGuide;

  /// No description provided for @tmPagesContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get tmPagesContactTitle;

  /// No description provided for @tmPagesContactBranch.
  ///
  /// In en, this message translates to:
  /// **'Main branch'**
  String get tmPagesContactBranch;

  /// No description provided for @tmPagesContactMap.
  ///
  /// In en, this message translates to:
  /// **'Open the map'**
  String get tmPagesContactMap;

  /// No description provided for @tmPagesContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Hotline'**
  String get tmPagesContactPhone;

  /// No description provided for @tmPagesContactWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get tmPagesContactWhatsapp;

  /// No description provided for @tmPagesContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get tmPagesContactEmail;

  /// No description provided for @tmPagesContactFormTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to ask us?'**
  String get tmPagesContactFormTitle;

  /// No description provided for @tmPagesContactFormNote.
  ///
  /// In en, this message translates to:
  /// **'Write your question and the branch team will get back to you shortly.'**
  String get tmPagesContactFormNote;

  /// No description provided for @tmPagesContactName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get tmPagesContactName;

  /// No description provided for @tmPagesContactNamePh.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ali Ahmed'**
  String get tmPagesContactNamePh;

  /// No description provided for @tmPagesContactPhoneField.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get tmPagesContactPhoneField;

  /// No description provided for @tmPagesContactSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get tmPagesContactSubject;

  /// No description provided for @tmPagesContactMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get tmPagesContactMessage;

  /// No description provided for @tmPagesContactMessagePh.
  ///
  /// In en, this message translates to:
  /// **'Mention the car model and year, or your order number'**
  String get tmPagesContactMessagePh;

  /// No description provided for @tmPagesContactSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get tmPagesContactSend;

  /// No description provided for @tmPagesContactSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get tmPagesContactSending;

  /// No description provided for @tmPagesContactSentTitle.
  ///
  /// In en, this message translates to:
  /// **'We received your message'**
  String get tmPagesContactSentTitle;

  /// No description provided for @tmPagesContactSentText.
  ///
  /// In en, this message translates to:
  /// **'The TireMax team will contact you shortly.'**
  String get tmPagesContactSentText;

  /// No description provided for @tmPagesContactAnother.
  ///
  /// In en, this message translates to:
  /// **'Send another message'**
  String get tmPagesContactAnother;

  /// No description provided for @tmPagesContactTopicsSize.
  ///
  /// In en, this message translates to:
  /// **'Choosing a tire size'**
  String get tmPagesContactTopicsSize;

  /// No description provided for @tmPagesContactTopicsBattery.
  ///
  /// In en, this message translates to:
  /// **'Car battery'**
  String get tmPagesContactTopicsBattery;

  /// No description provided for @tmPagesContactTopicsOrder.
  ///
  /// In en, this message translates to:
  /// **'Previous order or warranty'**
  String get tmPagesContactTopicsOrder;

  /// No description provided for @tmPagesContactTopicsBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking a service'**
  String get tmPagesContactTopicsBooking;

  /// No description provided for @tmPagesContactTopicsOther.
  ///
  /// In en, this message translates to:
  /// **'Other question'**
  String get tmPagesContactTopicsOther;

  /// No description provided for @tmPagesAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'My alerts'**
  String get tmPagesAlertsTitle;

  /// No description provided for @tmPagesAlertsIntro.
  ///
  /// In en, this message translates to:
  /// **'Here you see the availability and price-drop alerts for the sizes you chose.'**
  String get tmPagesAlertsIntro;

  /// No description provided for @tmPagesAlertsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no active alerts right now.'**
  String get tmPagesAlertsEmpty;

  /// No description provided for @tmPagesAlertsStock.
  ///
  /// In en, this message translates to:
  /// **'Back-in-stock alert is on'**
  String get tmPagesAlertsStock;

  /// No description provided for @tmPagesAlertsPrice.
  ///
  /// In en, this message translates to:
  /// **'Price-drop alert is on'**
  String get tmPagesAlertsPrice;

  /// No description provided for @tmPagesAlertsCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not cancel the alert. Please try again.'**
  String get tmPagesAlertsCancelFailed;

  /// No description provided for @tmPagesAlertsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account notifications'**
  String get tmPagesAlertsAccount;

  /// No description provided for @tmPagesAlertsNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account has no notifications.'**
  String get tmPagesAlertsNoAccount;

  /// No description provided for @tmPagesAlertsMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get tmPagesAlertsMarkAll;

  /// No description provided for @tmPagesAlertsUnread.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get tmPagesAlertsUnread;

  /// No description provided for @tmPagesAlertsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage alerts and reminders'**
  String get tmPagesAlertsManage;

  /// No description provided for @tmPagesAlertsManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders and alerts'**
  String get tmPagesAlertsManageTitle;

  /// No description provided for @tmPagesAlertsCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Abandoned cart'**
  String get tmPagesAlertsCartTitle;

  /// No description provided for @tmPagesAlertsCartRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me about my cart on WhatsApp after a day'**
  String get tmPagesAlertsCartRemind;

  /// No description provided for @tmPagesAlertsCartPhone.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get tmPagesAlertsCartPhone;

  /// No description provided for @tmPagesAlertsCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no cart waiting for checkout.'**
  String get tmPagesAlertsCartEmpty;

  /// No description provided for @tmPagesAlertsCartNote.
  ///
  /// In en, this message translates to:
  /// **'The reminder is sent before an order is created only. Orders awaiting confirmation are followed up separately.'**
  String get tmPagesAlertsCartNote;

  /// No description provided for @tmPagesAlertsProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product alerts'**
  String get tmPagesAlertsProductsTitle;

  /// No description provided for @tmPagesAlertsManageOne.
  ///
  /// In en, this message translates to:
  /// **'Manage alert'**
  String get tmPagesAlertsManageOne;

  /// No description provided for @tmPagesAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get tmPagesAccountTitle;

  /// No description provided for @tmPagesAccountGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get tmPagesAccountGuestTitle;

  /// No description provided for @tmPagesAccountGuestText.
  ///
  /// In en, this message translates to:
  /// **'Your choices are saved in this browser. You can buy as a guest.'**
  String get tmPagesAccountGuestText;

  /// No description provided for @tmPagesAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get tmPagesAccountLogin;

  /// No description provided for @tmPagesAccountProducts.
  ///
  /// In en, this message translates to:
  /// **'See the products'**
  String get tmPagesAccountProducts;

  /// No description provided for @tmPagesAccountFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get tmPagesAccountFavorites;

  /// No description provided for @tmPagesAccountAlerts.
  ///
  /// In en, this message translates to:
  /// **'My alerts'**
  String get tmPagesAccountAlerts;

  /// No description provided for @tmPagesAccountMyCar.
  ///
  /// In en, this message translates to:
  /// **'My car'**
  String get tmPagesAccountMyCar;

  /// No description provided for @tmPagesAccountTrack.
  ///
  /// In en, this message translates to:
  /// **'Track your order'**
  String get tmPagesAccountTrack;

  /// No description provided for @tmPagesAccountOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get tmPagesAccountOrders;

  /// No description provided for @tmPagesAccountBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get tmPagesAccountBookings;

  /// No description provided for @tmPagesAccountAddresses.
  ///
  /// In en, this message translates to:
  /// **'My addresses'**
  String get tmPagesAccountAddresses;

  /// No description provided for @tmPagesAccountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account settings'**
  String get tmPagesAccountSettings;

  /// No description provided for @tmPagesAccountLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get tmPagesAccountLogout;

  /// No description provided for @tmAccountHome.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get tmAccountHome;

  /// No description provided for @tmAccountBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tmAccountBack;

  /// No description provided for @tmAccountPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get tmAccountPrev;

  /// No description provided for @tmAccountNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tmAccountNext;

  /// No description provided for @tmAccountPage.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String tmAccountPage(Object n, Object total);

  /// No description provided for @tmAccountLoading.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get tmAccountLoading;

  /// No description provided for @tmAccountMoreItems.
  ///
  /// In en, this message translates to:
  /// **'+{n} more items'**
  String tmAccountMoreItems(Object n);

  /// No description provided for @tmAccountNoOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'Your orders will show up here after you shop.'**
  String get tmAccountNoOrdersHint;

  /// No description provided for @tmAccountShopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get tmAccountShopNow;

  /// No description provided for @tmAccountNoBookingsHint.
  ///
  /// In en, this message translates to:
  /// **'Book a service and follow it from here.'**
  String get tmAccountNoBookingsHint;

  /// No description provided for @tmAccountUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tmAccountUpcoming;

  /// No description provided for @tmAccountPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tmAccountPast;

  /// No description provided for @tmAccountNothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get tmAccountNothingHere;

  /// No description provided for @tmAccountTracking.
  ///
  /// In en, this message translates to:
  /// **'Order status'**
  String get tmAccountTracking;

  /// No description provided for @tmAccountBookingStatus.
  ///
  /// In en, this message translates to:
  /// **'Booking status'**
  String get tmAccountBookingStatus;

  /// No description provided for @tmAccountTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get tmAccountTime;

  /// No description provided for @tmAccountStars.
  ///
  /// In en, this message translates to:
  /// **'{n} of 5'**
  String tmAccountStars(Object n);

  /// No description provided for @tmAccountNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get tmAccountNeedHelp;

  /// No description provided for @tmAccountContact.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get tmAccountContact;

  /// No description provided for @tmAccountSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get tmAccountSoon;

  /// No description provided for @tmPagesVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch the video'**
  String get tmPagesVideo;

  /// No description provided for @tmAccountLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get tmAccountLanguage;

  /// No description provided for @tmAccountOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get tmAccountOffers;

  /// No description provided for @tmAccountArticles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get tmAccountArticles;

  /// No description provided for @tmAccountAbout.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get tmAccountAbout;

  /// No description provided for @tmAccountContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get tmAccountContactUs;

  /// No description provided for @tmAccountPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get tmAccountPrivacy;

  /// No description provided for @tmAccountTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get tmAccountTerms;

  /// No description provided for @tmAccountFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get tmAccountFavorites;

  /// No description provided for @tmAccountAlerts.
  ///
  /// In en, this message translates to:
  /// **'My alerts'**
  String get tmAccountAlerts;

  /// No description provided for @tmAccountMyCar.
  ///
  /// In en, this message translates to:
  /// **'My car'**
  String get tmAccountMyCar;

  /// No description provided for @tmAccountTrack.
  ///
  /// In en, this message translates to:
  /// **'Track your order'**
  String get tmAccountTrack;

  /// No description provided for @tmAccountCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get tmAccountCompare;

  /// No description provided for @tmProductZoom.
  ///
  /// In en, this message translates to:
  /// **'Enlarge image'**
  String get tmProductZoom;

  /// No description provided for @tmProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {n}'**
  String tmProductPhoto(int n);

  /// No description provided for @tmProductPlay.
  ///
  /// In en, this message translates to:
  /// **'▶ Slideshow'**
  String get tmProductPlay;

  /// No description provided for @tmProductStop.
  ///
  /// In en, this message translates to:
  /// **'Stop slideshow'**
  String get tmProductStop;

  /// No description provided for @tmProductInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get tmProductInStock;

  /// No description provided for @tmProductOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get tmProductOutOfStock;

  /// No description provided for @tmProductFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get tmProductFavorite;

  /// No description provided for @tmProductInCompare.
  ///
  /// In en, this message translates to:
  /// **'✓ In compare'**
  String get tmProductInCompare;

  /// No description provided for @tmProductAddCompare.
  ///
  /// In en, this message translates to:
  /// **'+ Compare'**
  String get tmProductAddCompare;

  /// No description provided for @tmProductWarranty.
  ///
  /// In en, this message translates to:
  /// **'{months}-month warranty'**
  String tmProductWarranty(int months);

  /// No description provided for @tmProductPerPiece.
  ///
  /// In en, this message translates to:
  /// **'each'**
  String get tmProductPerPiece;

  /// No description provided for @tmProductPriceLater.
  ///
  /// In en, this message translates to:
  /// **'Price when available'**
  String get tmProductPriceLater;

  /// No description provided for @tmProductQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get tmProductQty;

  /// No description provided for @tmProductFitIncluded.
  ///
  /// In en, this message translates to:
  /// **'Free fitting at the branch included'**
  String get tmProductFitIncluded;

  /// No description provided for @tmProductFitFree.
  ///
  /// In en, this message translates to:
  /// **'Free fitting at the branch when you buy 4 tyres'**
  String get tmProductFitFree;

  /// No description provided for @tmProductFitLeft.
  ///
  /// In en, this message translates to:
  /// **'{stock} left in this size'**
  String tmProductFitLeft(int stock);

  /// No description provided for @tmProductGauge.
  ///
  /// In en, this message translates to:
  /// **'Add a tyre pressure gauge to your order'**
  String get tmProductGauge;

  /// No description provided for @tmProductGaugeNote.
  ///
  /// In en, this message translates to:
  /// **'One digital gauge per order'**
  String get tmProductGaugeNote;

  /// No description provided for @tmProductGaugeInCart.
  ///
  /// In en, this message translates to:
  /// **'The gauge is already in your cart'**
  String get tmProductGaugeInCart;

  /// No description provided for @tmProductGaugeAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get tmProductGaugeAdded;

  /// No description provided for @tmProductBatteryNote.
  ///
  /// In en, this message translates to:
  /// **'Check the dimensions and terminal layout before you order.'**
  String get tmProductBatteryNote;

  /// No description provided for @tmProductTotal.
  ///
  /// In en, this message translates to:
  /// **'Selection total'**
  String get tmProductTotal;

  /// No description provided for @tmProductBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy now'**
  String get tmProductBuyNow;

  /// No description provided for @tmProductAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get tmProductAddToCart;

  /// No description provided for @tmProductSoldOut.
  ///
  /// In en, this message translates to:
  /// **'This size is sold out. We will message you on WhatsApp when it is back in stock.'**
  String get tmProductSoldOut;

  /// No description provided for @tmProductOverStock.
  ///
  /// In en, this message translates to:
  /// **'This quantity plus what is in your cart is more than we have. Adjust it here.'**
  String get tmProductOverStock;

  /// No description provided for @tmProductError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again.'**
  String get tmProductError;

  /// No description provided for @tmProductWaTalk.
  ///
  /// In en, this message translates to:
  /// **'Chat with us on WhatsApp'**
  String get tmProductWaTalk;

  /// No description provided for @tmProductWaExpert.
  ///
  /// In en, this message translates to:
  /// **'Ask an expert'**
  String get tmProductWaExpert;

  /// No description provided for @tmProductWaTire.
  ///
  /// In en, this message translates to:
  /// **'Talk to a tyre expert'**
  String get tmProductWaTire;

  /// No description provided for @tmProductWaBattery.
  ///
  /// In en, this message translates to:
  /// **'Talk to a battery expert'**
  String get tmProductWaBattery;

  /// No description provided for @tmProductWaLead.
  ///
  /// In en, this message translates to:
  /// **'I want to ask about {name} {size}'**
  String tmProductWaLead(String name, String size);

  /// No description provided for @tmProductWaQty.
  ///
  /// In en, this message translates to:
  /// **', quantity {q}'**
  String tmProductWaQty(int q);

  /// No description provided for @tmProductWaWhen.
  ///
  /// In en, this message translates to:
  /// **', when will it be available?'**
  String get tmProductWaWhen;

  /// No description provided for @tmProductSame.
  ///
  /// In en, this message translates to:
  /// **'There is another option in the same size'**
  String get tmProductSame;

  /// No description provided for @tmProductSameCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare price and warranty'**
  String get tmProductSameCompare;

  /// No description provided for @tmProductJumpDesc.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get tmProductJumpDesc;

  /// No description provided for @tmProductJumpSpecs.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get tmProductJumpSpecs;

  /// No description provided for @tmProductJumpVideo.
  ///
  /// In en, this message translates to:
  /// **'Product video'**
  String get tmProductJumpVideo;

  /// No description provided for @tmProductJumpReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get tmProductJumpReviews;

  /// No description provided for @tmProductAbout.
  ///
  /// In en, this message translates to:
  /// **'About {name}'**
  String tmProductAbout(String name);

  /// No description provided for @tmProductStatWidth.
  ///
  /// In en, this message translates to:
  /// **'Tyre width'**
  String get tmProductStatWidth;

  /// No description provided for @tmProductStatAspect.
  ///
  /// In en, this message translates to:
  /// **'Aspect ratio'**
  String get tmProductStatAspect;

  /// No description provided for @tmProductStatRim.
  ///
  /// In en, this message translates to:
  /// **'Construction and rim'**
  String get tmProductStatRim;

  /// No description provided for @tmProductStatLoad.
  ///
  /// In en, this message translates to:
  /// **'Load and speed'**
  String get tmProductStatLoad;

  /// No description provided for @tmProductStatVoltage.
  ///
  /// In en, this message translates to:
  /// **'Voltage'**
  String get tmProductStatVoltage;

  /// No description provided for @tmProductStatCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get tmProductStatCapacity;

  /// No description provided for @tmProductStatCca.
  ///
  /// In en, this message translates to:
  /// **'Cold cranking current'**
  String get tmProductStatCca;

  /// No description provided for @tmProductStatCode.
  ///
  /// In en, this message translates to:
  /// **'Model code'**
  String get tmProductStatCode;

  /// No description provided for @tmProductVideoTire.
  ///
  /// In en, this message translates to:
  /// **'See the tyre up close'**
  String get tmProductVideoTire;

  /// No description provided for @tmProductVideoBattery.
  ///
  /// In en, this message translates to:
  /// **'Get to know the battery'**
  String get tmProductVideoBattery;

  /// No description provided for @tmProductVideoTireBody.
  ///
  /// In en, this message translates to:
  /// **'Match the size printed on the driver\'s door sticker with the numbers shown here. If they differ, send a photo of the sticker and our expert will help.'**
  String get tmProductVideoTireBody;

  /// No description provided for @tmProductVideoBatteryBody.
  ///
  /// In en, this message translates to:
  /// **'Send a photo of your battery and your car details so we can check the dimensions and terminals with you.'**
  String get tmProductVideoBatteryBody;

  /// No description provided for @tmProductSpecs.
  ///
  /// In en, this message translates to:
  /// **'Specifications and warranty'**
  String get tmProductSpecs;

  /// No description provided for @tmProductSpecSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get tmProductSpecSize;

  /// No description provided for @tmProductSpecLoad.
  ///
  /// In en, this message translates to:
  /// **'Load and speed'**
  String get tmProductSpecLoad;

  /// No description provided for @tmProductSpecCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get tmProductSpecCapacity;

  /// No description provided for @tmProductSpecCca.
  ///
  /// In en, this message translates to:
  /// **'Cranking current'**
  String get tmProductSpecCca;

  /// No description provided for @tmProductSpecWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get tmProductSpecWarranty;

  /// No description provided for @tmProductMonths.
  ///
  /// In en, this message translates to:
  /// **'{months} months'**
  String tmProductMonths(int months);

  /// No description provided for @tmProductDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery and pickup'**
  String get tmProductDelivery;

  /// No description provided for @tmProductDeliveryBody.
  ///
  /// In en, this message translates to:
  /// **'Choose your governorate to see the delivery fee, or pick a time at the Basra branch.'**
  String get tmProductDeliveryBody;

  /// No description provided for @tmProductDeliveryFit.
  ///
  /// In en, this message translates to:
  /// **'Fitting 4 tyres is free.'**
  String get tmProductDeliveryFit;

  /// No description provided for @tmProductBranchDetails.
  ///
  /// In en, this message translates to:
  /// **'Branch details'**
  String get tmProductBranchDetails;

  /// No description provided for @tmProductSvcTire.
  ///
  /// In en, this message translates to:
  /// **'From fitting to alignment'**
  String get tmProductSvcTire;

  /// No description provided for @tmProductSvcTireBody.
  ///
  /// In en, this message translates to:
  /// **'Picking up at the branch? Book the fitting time with your order and see what the offer includes before adding another service.'**
  String get tmProductSvcTireBody;

  /// No description provided for @tmProductSvcBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery services'**
  String get tmProductSvcBattery;

  /// No description provided for @tmProductSvcBatteryBody.
  ///
  /// In en, this message translates to:
  /// **'Book an electrical system check or a battery replacement at the branch.'**
  String get tmProductSvcBatteryBody;

  /// No description provided for @tmProductSvcGo.
  ///
  /// In en, this message translates to:
  /// **'See the service'**
  String get tmProductSvcGo;

  /// No description provided for @tmProductPinBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the quantity'**
  String get tmProductPinBack;

  /// No description provided for @tmProductPinQty.
  ///
  /// In en, this message translates to:
  /// **'Qty {q}'**
  String tmProductPinQty(int q);

  /// No description provided for @tmProductPinGauge.
  ///
  /// In en, this message translates to:
  /// **' + gauge'**
  String get tmProductPinGauge;

  /// No description provided for @tmProductPinEdit.
  ///
  /// In en, this message translates to:
  /// **' · edit'**
  String get tmProductPinEdit;

  /// No description provided for @tmProductRvTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer experiences'**
  String get tmProductRvTitle;

  /// No description provided for @tmProductRvAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add yours'**
  String get tmProductRvAdd;

  /// No description provided for @tmProductRvTabsLabel.
  ///
  /// In en, this message translates to:
  /// **'Type of experience'**
  String get tmProductRvTabsLabel;

  /// No description provided for @tmProductRvTabsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tmProductRvTabsAll;

  /// No description provided for @tmProductRvTabsText.
  ///
  /// In en, this message translates to:
  /// **'Written reviews'**
  String get tmProductRvTabsText;

  /// No description provided for @tmProductRvTabsChat.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get tmProductRvTabsChat;

  /// No description provided for @tmProductRvTabsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get tmProductRvTabsPhoto;

  /// No description provided for @tmProductRvTabsVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get tmProductRvTabsVideo;

  /// No description provided for @tmProductRvEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. If you bought this product, share your experience.'**
  String get tmProductRvEmpty;

  /// No description provided for @tmProductRvStars.
  ///
  /// In en, this message translates to:
  /// **'{n} out of 5'**
  String tmProductRvStars(int n);

  /// No description provided for @tmProductRvZoom.
  ///
  /// In en, this message translates to:
  /// **'Enlarge ↗'**
  String get tmProductRvZoom;

  /// No description provided for @tmProductRvChatCap.
  ///
  /// In en, this message translates to:
  /// **'Chat screenshot'**
  String get tmProductRvChatCap;

  /// No description provided for @tmProductRvPhotoCap.
  ///
  /// In en, this message translates to:
  /// **'Customer photo'**
  String get tmProductRvPhotoCap;

  /// No description provided for @tmProductRvVideoCap.
  ///
  /// In en, this message translates to:
  /// **'Customer video'**
  String get tmProductRvVideoCap;

  /// No description provided for @tmProductRvCustomer.
  ///
  /// In en, this message translates to:
  /// **'TireMax customer'**
  String get tmProductRvCustomer;

  /// No description provided for @tmProductRvClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tmProductRvClose;

  /// No description provided for @tmProductRvAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your experience'**
  String get tmProductRvAddTitle;

  /// No description provided for @tmProductRvKind.
  ///
  /// In en, this message translates to:
  /// **'Content type'**
  String get tmProductRvKind;

  /// No description provided for @tmProductRvKindsText.
  ///
  /// In en, this message translates to:
  /// **'Written review'**
  String get tmProductRvKindsText;

  /// No description provided for @tmProductRvKindsChat.
  ///
  /// In en, this message translates to:
  /// **'Chat screenshot'**
  String get tmProductRvKindsChat;

  /// No description provided for @tmProductRvKindsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get tmProductRvKindsPhoto;

  /// No description provided for @tmProductRvKindsVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get tmProductRvKindsVideo;

  /// No description provided for @tmProductRvRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get tmProductRvRating;

  /// No description provided for @tmProductRvBody.
  ///
  /// In en, this message translates to:
  /// **'Your experience'**
  String get tmProductRvBody;

  /// No description provided for @tmProductRvImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG, PNG or WebP image'**
  String get tmProductRvImage;

  /// No description provided for @tmProductRvVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose an MP4 or WebM video'**
  String get tmProductRvVideo;

  /// No description provided for @tmProductRvConsent.
  ///
  /// In en, this message translates to:
  /// **'Make sure the owner of the content agrees, and hide phone numbers and personal data before sending.'**
  String get tmProductRvConsent;

  /// No description provided for @tmProductRvPending.
  ///
  /// In en, this message translates to:
  /// **'Your experience appears on the site after the TireMax team reviews it.'**
  String get tmProductRvPending;

  /// No description provided for @tmProductRvSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get tmProductRvSubmit;

  /// No description provided for @tmProductRvNeedBody.
  ///
  /// In en, this message translates to:
  /// **'Write your experience first'**
  String get tmProductRvNeedBody;

  /// No description provided for @tmProductRvBadFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file in one of the listed formats'**
  String get tmProductRvBadFile;

  /// No description provided for @tmProductRvNotBought.
  ///
  /// In en, this message translates to:
  /// **'Adding an experience is open to customers who received this product in an earlier order.'**
  String get tmProductRvNotBought;

  /// No description provided for @tmProductRvSent.
  ///
  /// In en, this message translates to:
  /// **'We received your experience. It appears after review.'**
  String get tmProductRvSent;

  /// No description provided for @tmProductRvFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Please try again.'**
  String get tmProductRvFailed;

  /// No description provided for @tmProductHelpBattery.
  ///
  /// In en, this message translates to:
  /// **'Send a photo of the old battery so we can check the specs with you.'**
  String get tmProductHelpBattery;

  /// No description provided for @tmProductSvcAll.
  ///
  /// In en, this message translates to:
  /// **'All services'**
  String get tmProductSvcAll;

  /// No description provided for @tmProductFilm.
  ///
  /// In en, this message translates to:
  /// **'Product video'**
  String get tmProductFilm;

  /// No description provided for @tmProductAskNote.
  ///
  /// In en, this message translates to:
  /// **'Price not listed yet'**
  String get tmProductAskNote;

  /// No description provided for @tmProductAskPrice.
  ///
  /// In en, this message translates to:
  /// **'Ask about the price'**
  String get tmProductAskPrice;

  /// No description provided for @tmProductWaPrice.
  ///
  /// In en, this message translates to:
  /// **', what is the price?'**
  String get tmProductWaPrice;

  /// No description provided for @tmProductAltsTitle.
  ///
  /// In en, this message translates to:
  /// **'Available now in the same size'**
  String get tmProductAltsTitle;

  /// No description provided for @tmProductFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get tmProductFaqTitle;

  /// No description provided for @tmProductFaqQ1.
  ///
  /// In en, this message translates to:
  /// **'How do I confirm the size?'**
  String get tmProductFaqQ1;

  /// No description provided for @tmProductFaqA1.
  ///
  /// In en, this message translates to:
  /// **'Match the size and the load and speed ratings with your vehicle manual or the driver\'s door sticker.'**
  String get tmProductFaqA1;

  /// No description provided for @tmProductFaqAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask the team'**
  String get tmProductFaqAsk;

  /// No description provided for @tmProductFaqQ2.
  ///
  /// In en, this message translates to:
  /// **'How do I book fitting?'**
  String get tmProductFaqQ2;

  /// No description provided for @tmProductFaqA2.
  ///
  /// In en, this message translates to:
  /// **'Choose pickup and fitting at the branch during checkout, then pick the day and time. The booking is final once the branch confirms it.'**
  String get tmProductFaqA2;

  /// No description provided for @tmProductFaqQ3.
  ///
  /// In en, this message translates to:
  /// **'How much is delivery?'**
  String get tmProductFaqQ3;

  /// No description provided for @tmProductFaqA3.
  ///
  /// In en, this message translates to:
  /// **'Choose your governorate at checkout to see the delivery fee before you confirm.'**
  String get tmProductFaqA3;

  /// No description provided for @tmProductRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get tmProductRecent;

  /// No description provided for @tmCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest checkout'**
  String get tmCheckoutTitle;

  /// No description provided for @tmCheckoutTitleFor.
  ///
  /// In en, this message translates to:
  /// **'Checkout · {name}'**
  String tmCheckoutTitleFor(Object name);

  /// No description provided for @tmCheckoutHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account?'**
  String get tmCheckoutHaveAccount;

  /// No description provided for @tmCheckoutLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get tmCheckoutLogin;

  /// No description provided for @tmCheckoutN1.
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get tmCheckoutN1;

  /// No description provided for @tmCheckoutN2.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get tmCheckoutN2;

  /// No description provided for @tmCheckoutYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get tmCheckoutYourDetails;

  /// No description provided for @tmCheckoutName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get tmCheckoutName;

  /// No description provided for @tmCheckoutNamePh.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get tmCheckoutNamePh;

  /// No description provided for @tmCheckoutPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get tmCheckoutPhone;

  /// No description provided for @tmCheckoutMethod.
  ///
  /// In en, this message translates to:
  /// **'How to receive it'**
  String get tmCheckoutMethod;

  /// No description provided for @tmCheckoutShip.
  ///
  /// In en, this message translates to:
  /// **'Deliver to my address'**
  String get tmCheckoutShip;

  /// No description provided for @tmCheckoutBranchFit.
  ///
  /// In en, this message translates to:
  /// **'Pick up & fit at the branch'**
  String get tmCheckoutBranchFit;

  /// No description provided for @tmCheckoutBranchPickup.
  ///
  /// In en, this message translates to:
  /// **'Pick up at the branch'**
  String get tmCheckoutBranchPickup;

  /// No description provided for @tmCheckoutBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get tmCheckoutBranch;

  /// No description provided for @tmCheckoutDay.
  ///
  /// In en, this message translates to:
  /// **'Visit day'**
  String get tmCheckoutDay;

  /// No description provided for @tmCheckoutHour.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get tmCheckoutHour;

  /// No description provided for @tmCheckoutLoading.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get tmCheckoutLoading;

  /// No description provided for @tmCheckoutNoSlots.
  ///
  /// In en, this message translates to:
  /// **'No free slots on this day, pick another day'**
  String get tmCheckoutNoSlots;

  /// No description provided for @tmCheckoutSlotNote.
  ///
  /// In en, this message translates to:
  /// **'We confirm the appointment after reviewing your order.'**
  String get tmCheckoutSlotNote;

  /// No description provided for @tmCheckoutFitNote.
  ///
  /// In en, this message translates to:
  /// **'Fitting is {fee} per tyre and free when you buy 4 tyres.'**
  String tmCheckoutFitNote(Object fee);

  /// No description provided for @tmCheckoutSaved.
  ///
  /// In en, this message translates to:
  /// **'My saved addresses'**
  String get tmCheckoutSaved;

  /// No description provided for @tmCheckoutSavedPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved address'**
  String get tmCheckoutSavedPick;

  /// No description provided for @tmCheckoutGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get tmCheckoutGovernorate;

  /// No description provided for @tmCheckoutGovernoratePick.
  ///
  /// In en, this message translates to:
  /// **'Choose the governorate'**
  String get tmCheckoutGovernoratePick;

  /// No description provided for @tmCheckoutAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get tmCheckoutAddress;

  /// No description provided for @tmCheckoutAddressPh.
  ///
  /// In en, this message translates to:
  /// **'Area, street and nearest landmark'**
  String get tmCheckoutAddressPh;

  /// No description provided for @tmCheckoutDeliveryDays.
  ///
  /// In en, this message translates to:
  /// **'Expected delivery within {n} business days.'**
  String tmCheckoutDeliveryDays(Object n);

  /// No description provided for @tmCheckoutSummary.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get tmCheckoutSummary;

  /// No description provided for @tmCheckoutEditCart.
  ///
  /// In en, this message translates to:
  /// **'Edit cart'**
  String get tmCheckoutEditCart;

  /// No description provided for @tmCheckoutCoupon.
  ///
  /// In en, this message translates to:
  /// **'Discount coupon'**
  String get tmCheckoutCoupon;

  /// No description provided for @tmCheckoutCouponApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get tmCheckoutCouponApply;

  /// No description provided for @tmCheckoutCouponRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get tmCheckoutCouponRemove;

  /// No description provided for @tmCheckoutCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'Code applied: {title}'**
  String tmCheckoutCouponApplied(Object title);

  /// No description provided for @tmCheckoutCouponHint.
  ///
  /// In en, this message translates to:
  /// **'Use {code} for {percent}% off tyres and batteries on your first order'**
  String tmCheckoutCouponHint(Object code, Object percent);

  /// No description provided for @tmCheckoutCouponHintNext.
  ///
  /// In en, this message translates to:
  /// **'Enter a discount code if you have one'**
  String get tmCheckoutCouponHintNext;

  /// No description provided for @tmCheckoutSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get tmCheckoutSubtotal;

  /// No description provided for @tmCheckoutDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get tmCheckoutDiscount;

  /// No description provided for @tmCheckoutShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get tmCheckoutShipping;

  /// No description provided for @tmCheckoutFromBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch pickup'**
  String get tmCheckoutFromBranch;

  /// No description provided for @tmCheckoutPickGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Choose the governorate'**
  String get tmCheckoutPickGovernorate;

  /// No description provided for @tmCheckoutFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get tmCheckoutFree;

  /// No description provided for @tmCheckoutFitting.
  ///
  /// In en, this message translates to:
  /// **'Fitting'**
  String get tmCheckoutFitting;

  /// No description provided for @tmCheckoutBeforeShipping.
  ///
  /// In en, this message translates to:
  /// **'Total before shipping'**
  String get tmCheckoutBeforeShipping;

  /// No description provided for @tmCheckoutTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get tmCheckoutTotal;

  /// No description provided for @tmCheckoutPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get tmCheckoutPayment;

  /// No description provided for @tmCheckoutCashDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get tmCheckoutCashDelivery;

  /// No description provided for @tmCheckoutCashBranch.
  ///
  /// In en, this message translates to:
  /// **'Cash at the branch'**
  String get tmCheckoutCashBranch;

  /// No description provided for @tmCheckoutBankAfter.
  ///
  /// In en, this message translates to:
  /// **'Transfer the amount after confirming; the account details are on the order page.'**
  String get tmCheckoutBankAfter;

  /// No description provided for @tmCheckoutDueNow.
  ///
  /// In en, this message translates to:
  /// **'Amount to pay'**
  String get tmCheckoutDueNow;

  /// No description provided for @tmCheckoutDueDelivery.
  ///
  /// In en, this message translates to:
  /// **'You pay on delivery'**
  String get tmCheckoutDueDelivery;

  /// No description provided for @tmCheckoutDueBranch.
  ///
  /// In en, this message translates to:
  /// **'You pay at the branch'**
  String get tmCheckoutDueBranch;

  /// No description provided for @tmCheckoutDueInstallment.
  ///
  /// In en, this message translates to:
  /// **'Down payment today'**
  String get tmCheckoutDueInstallment;

  /// No description provided for @tmCheckoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get tmCheckoutConfirm;

  /// No description provided for @tmCheckoutSending.
  ///
  /// In en, this message translates to:
  /// **'Sending your order…'**
  String get tmCheckoutSending;

  /// No description provided for @tmCheckoutPaymobNote.
  ///
  /// In en, this message translates to:
  /// **'After confirming you are taken to the secure payment page.'**
  String get tmCheckoutPaymobNote;

  /// No description provided for @tmCheckoutFinishing.
  ///
  /// In en, this message translates to:
  /// **'Order received, loading the details…'**
  String get tmCheckoutFinishing;

  /// No description provided for @tmCheckoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get tmCheckoutEmpty;

  /// No description provided for @tmCheckoutBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse the store'**
  String get tmCheckoutBrowse;

  /// No description provided for @tmCheckoutServiceNotBooked.
  ///
  /// In en, this message translates to:
  /// **'Order placed, but the added service could not be booked. {reason}'**
  String tmCheckoutServiceNotBooked(Object reason);

  /// No description provided for @tmCheckoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again.'**
  String get tmCheckoutFailed;

  /// No description provided for @tmCheckoutCouponAppliedWelcome.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off tyres and batteries applied'**
  String tmCheckoutCouponAppliedWelcome(Object percent);

  /// No description provided for @tmCheckoutRemoveGauge.
  ///
  /// In en, this message translates to:
  /// **'Remove gauge'**
  String get tmCheckoutRemoveGauge;

  /// No description provided for @tmCheckoutOfferOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional add-on'**
  String get tmCheckoutOfferOptional;

  /// No description provided for @tmCheckoutOfferBeforePrep.
  ///
  /// In en, this message translates to:
  /// **'Before we prepare your order'**
  String get tmCheckoutOfferBeforePrep;

  /// No description provided for @tmCheckoutOfferNextTime.
  ///
  /// In en, this message translates to:
  /// **'Goes well with your order'**
  String get tmCheckoutOfferNextTime;

  /// No description provided for @tmCheckoutOfferAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get tmCheckoutOfferAdded;

  /// No description provided for @tmCheckoutOfferRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove add-on'**
  String get tmCheckoutOfferRemove;

  /// No description provided for @tmCheckoutOfferWithout.
  ///
  /// In en, this message translates to:
  /// **'Without add-on'**
  String get tmCheckoutOfferWithout;

  /// No description provided for @tmCheckoutOfferWith.
  ///
  /// In en, this message translates to:
  /// **'With add-on'**
  String get tmCheckoutOfferWith;

  /// No description provided for @tmCheckoutOfferPass.
  ///
  /// In en, this message translates to:
  /// **'Continue without add-ons'**
  String get tmCheckoutOfferPass;

  /// No description provided for @tmCheckoutOfferNone.
  ///
  /// In en, this message translates to:
  /// **'Your order has no add-ons'**
  String get tmCheckoutOfferNone;

  /// No description provided for @tmCheckoutOfferShow.
  ///
  /// In en, this message translates to:
  /// **'Show add-on'**
  String get tmCheckoutOfferShow;

  /// No description provided for @tmCheckoutOfferSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete the set of 4 tyres'**
  String get tmCheckoutOfferSetTitle;

  /// No description provided for @tmCheckoutOfferAddSame.
  ///
  /// In en, this message translates to:
  /// **'Add {n} more of the same tyre'**
  String tmCheckoutOfferAddSame(Object n);

  /// No description provided for @tmCheckoutOfferAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to order'**
  String get tmCheckoutOfferAdd;

  /// No description provided for @tmCheckoutOfferAddAfter.
  ///
  /// In en, this message translates to:
  /// **'Add to my order and update the total'**
  String get tmCheckoutOfferAddAfter;

  /// No description provided for @tmCheckoutOfferAlignSub.
  ///
  /// In en, this message translates to:
  /// **'We align the wheels with the fitting, in the same visit'**
  String get tmCheckoutOfferAlignSub;

  /// No description provided for @tmCheckoutOfferElectricSub.
  ///
  /// In en, this message translates to:
  /// **'Have the charging system checked when you collect the battery'**
  String get tmCheckoutOfferElectricSub;

  /// No description provided for @tmCheckoutOfferGaugeSub.
  ///
  /// In en, this message translates to:
  /// **'Check your tyre pressure yourself before a trip'**
  String get tmCheckoutOfferGaugeSub;

  /// No description provided for @tmCheckoutOfferPayAtBranch.
  ///
  /// In en, this message translates to:
  /// **'paid at the branch'**
  String get tmCheckoutOfferPayAtBranch;

  /// No description provided for @tmCheckoutOfferServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Need another service at the branch?'**
  String get tmCheckoutOfferServicesHint;

  /// No description provided for @tmCheckoutOfferServices.
  ///
  /// In en, this message translates to:
  /// **'Branch services'**
  String get tmCheckoutOfferServices;

  /// No description provided for @tmCheckoutOfferViewGauge.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get tmCheckoutOfferViewGauge;

  /// No description provided for @tmCheckoutErrPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an 11-digit Iraqi number starting with 07 or +964'**
  String get tmCheckoutErrPhoneInvalid;

  /// No description provided for @tmTrackStepReceived.
  ///
  /// In en, this message translates to:
  /// **'We received your order'**
  String get tmTrackStepReceived;

  /// No description provided for @tmTrackStepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get tmTrackStepWaiting;

  /// No description provided for @tmTrackStepConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get tmTrackStepConfirmed;

  /// No description provided for @tmTrackStepWaitingBranch.
  ///
  /// In en, this message translates to:
  /// **'We check stock and confirm your branch appointment with you.'**
  String get tmTrackStepWaitingBranch;

  /// No description provided for @tmTrackStepWaitingDelivery.
  ///
  /// In en, this message translates to:
  /// **'We check stock and confirm your delivery address with you.'**
  String get tmTrackStepWaitingDelivery;

  /// No description provided for @tmTrackStepPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the order'**
  String get tmTrackStepPreparing;

  /// No description provided for @tmTrackStepPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup at the branch'**
  String get tmTrackStepPickup;

  /// No description provided for @tmTrackStepDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery to your address'**
  String get tmTrackStepDelivery;

  /// No description provided for @tmTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your order'**
  String get tmTrackTitle;

  /// No description provided for @tmTrackIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the order number and mobile number to see its status.'**
  String get tmTrackIntro;

  /// No description provided for @tmTrackReference.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get tmTrackReference;

  /// No description provided for @tmTrackPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get tmTrackPhone;

  /// No description provided for @tmTrackNotFound.
  ///
  /// In en, this message translates to:
  /// **'No order matches this number and mobile.'**
  String get tmTrackNotFound;

  /// No description provided for @tmTrackTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking no.:'**
  String get tmTrackTracking;

  /// No description provided for @tmThanksTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you for trusting Tire Max'**
  String get tmThanksTitle;

  /// No description provided for @tmThanksReceived.
  ///
  /// In en, this message translates to:
  /// **'We got your order'**
  String get tmThanksReceived;

  /// No description provided for @tmThanksConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your order is confirmed'**
  String get tmThanksConfirmed;

  /// No description provided for @tmThanksCancelled.
  ///
  /// In en, this message translates to:
  /// **'This order is cancelled'**
  String get tmThanksCancelled;

  /// No description provided for @tmThanksNumber.
  ///
  /// In en, this message translates to:
  /// **'Order no.'**
  String get tmThanksNumber;

  /// No description provided for @tmThanksPickupFit.
  ///
  /// In en, this message translates to:
  /// **'Pickup & fitting'**
  String get tmThanksPickupFit;

  /// No description provided for @tmThanksPickup.
  ///
  /// In en, this message translates to:
  /// **'Branch pickup'**
  String get tmThanksPickup;

  /// No description provided for @tmThanksDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Delivery to {place}'**
  String tmThanksDeliverTo(Object place);

  /// No description provided for @tmThanksTrack.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get tmThanksTrack;

  /// No description provided for @tmThanksHideTrack.
  ///
  /// In en, this message translates to:
  /// **'Hide tracking'**
  String get tmThanksHideTrack;

  /// No description provided for @tmThanksContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get tmThanksContinue;

  /// No description provided for @tmThanksSignup.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get tmThanksSignup;

  /// No description provided for @tmThanksAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get tmThanksAccount;

  /// No description provided for @tmThanksVoucherTitle.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off your next order'**
  String tmThanksVoucherTitle(Object percent);

  /// No description provided for @tmThanksVoucherCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy coupon'**
  String get tmThanksVoucherCopy;

  /// No description provided for @tmThanksVoucherCopied.
  ///
  /// In en, this message translates to:
  /// **'Coupon copied'**
  String get tmThanksVoucherCopied;

  /// No description provided for @tmThanksVoucherManual.
  ///
  /// In en, this message translates to:
  /// **'Select the code above and copy it manually'**
  String get tmThanksVoucherManual;

  /// No description provided for @tmThanksVoucherTerms.
  ///
  /// In en, this message translates to:
  /// **'On tyres and batteries, once, until {date}. Cannot be combined with another discount.'**
  String tmThanksVoucherTerms(Object date);

  /// No description provided for @tmCartRemindCart.
  ///
  /// In en, this message translates to:
  /// **'Remind me about my cart on WhatsApp after a day'**
  String get tmCartRemindCart;

  /// No description provided for @tmCartRemindPhone.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get tmCartRemindPhone;

  /// No description provided for @tmCartRemindPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview the reminder'**
  String get tmCartRemindPreview;

  /// No description provided for @tmCartRemindTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders and alerts'**
  String get tmCartRemindTitle;

  /// No description provided for @tmCartRemindClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tmCartRemindClose;

  /// No description provided for @tmCartRemindAbandoned.
  ///
  /// In en, this message translates to:
  /// **'Abandoned cart'**
  String get tmCartRemindAbandoned;

  /// No description provided for @tmCartRemindNoCart.
  ///
  /// In en, this message translates to:
  /// **'You have no cart waiting to be bought.'**
  String get tmCartRemindNoCart;

  /// No description provided for @tmCartRemindBeforeOrder.
  ///
  /// In en, this message translates to:
  /// **'The reminder is only sent before an order exists. An order awaiting confirmation is followed up separately.'**
  String get tmCartRemindBeforeOrder;

  /// No description provided for @tmCartRemindFrom.
  ///
  /// In en, this message translates to:
  /// **'TireMax · WhatsApp'**
  String get tmCartRemindFrom;

  /// No description provided for @tmCartRemindStill.
  ///
  /// In en, this message translates to:
  /// **'Still interested? We saved your cart.'**
  String get tmCartRemindStill;

  /// No description provided for @tmCartRemindBeforeShipping.
  ///
  /// In en, this message translates to:
  /// **'Total before shipping'**
  String get tmCartRemindBeforeShipping;

  /// No description provided for @tmCartRemindRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore the cart'**
  String get tmCartRemindRestore;

  /// No description provided for @tmCartRemindAlerts.
  ///
  /// In en, this message translates to:
  /// **'Product alerts'**
  String get tmCartRemindAlerts;

  /// No description provided for @tmCartRemindManage.
  ///
  /// In en, this message translates to:
  /// **'Manage alert'**
  String get tmCartRemindManage;

  /// No description provided for @tmCartRemindNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'You have no active alerts right now.'**
  String get tmCartRemindNoAlerts;

  /// No description provided for @tmCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping cart'**
  String get tmCartTitle;

  /// No description provided for @tmCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get tmCartEmpty;

  /// No description provided for @tmCartRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get tmCartRemove;

  /// No description provided for @tmCartCoupon.
  ///
  /// In en, this message translates to:
  /// **'Discount coupon'**
  String get tmCartCoupon;

  /// No description provided for @tmCartApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get tmCartApply;

  /// No description provided for @tmCartRemoveCoupon.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get tmCartRemoveCoupon;

  /// No description provided for @tmCartDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount {amount}'**
  String tmCartDiscount(Object amount);

  /// No description provided for @tmCartBeforeShipping.
  ///
  /// In en, this message translates to:
  /// **'Total before shipping'**
  String get tmCartBeforeShipping;

  /// No description provided for @tmCartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get tmCartCheckout;

  /// No description provided for @tmCartContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get tmCartContinue;

  /// No description provided for @tmCartOverStock.
  ///
  /// In en, this message translates to:
  /// **'This quantity plus what is in your cart exceeds stock. Adjust it here.'**
  String get tmCartOverStock;

  /// No description provided for @tmCartUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Currently unavailable, remove it to complete your order'**
  String get tmCartUnavailable;

  /// No description provided for @tmThanksHelp.
  ///
  /// In en, this message translates to:
  /// **'I want to ask about my order {ref}'**
  String tmThanksHelp(Object ref);

  /// No description provided for @tmThanksWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Help on WhatsApp'**
  String get tmThanksWhatsapp;

  /// No description provided for @tmCheckoutAddressShort.
  ///
  /// In en, this message translates to:
  /// **'Write a more detailed address (more than 12 characters)'**
  String get tmCheckoutAddressShort;

  /// No description provided for @tmCheckoutRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get tmCheckoutRequired;

  /// No description provided for @tmHomeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'TireMax Iraq'**
  String get tmHomeEyebrow;

  /// No description provided for @tmHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyres for your car,'**
  String get tmHomeTitle;

  /// No description provided for @tmHomeTitleEm.
  ///
  /// In en, this message translates to:
  /// **'in your size'**
  String get tmHomeTitleEm;

  /// No description provided for @tmHomeAdvDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery across Iraq'**
  String get tmHomeAdvDelivery;

  /// No description provided for @tmHomeAdvFit.
  ///
  /// In en, this message translates to:
  /// **'Free fitting'**
  String get tmHomeAdvFit;

  /// No description provided for @tmHomeAdvWarranty.
  ///
  /// In en, this message translates to:
  /// **'Tyre warranty'**
  String get tmHomeAdvWarranty;

  /// No description provided for @tmHomeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Tyres in stock'**
  String get tmHomeAvailable;

  /// No description provided for @tmHomeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get tmHomeViewAll;

  /// No description provided for @tmHomePromoFit.
  ///
  /// In en, this message translates to:
  /// **'Fit your tyres at the branch'**
  String get tmHomePromoFit;

  /// No description provided for @tmHomePromoFitCta.
  ///
  /// In en, this message translates to:
  /// **'Book with your order'**
  String get tmHomePromoFitCta;

  /// No description provided for @tmHomePromoBattery.
  ///
  /// In en, this message translates to:
  /// **'Your car battery'**
  String get tmHomePromoBattery;

  /// No description provided for @tmHomePromoBatteryCta.
  ///
  /// In en, this message translates to:
  /// **'Browse batteries'**
  String get tmHomePromoBatteryCta;

  /// No description provided for @tmHomeGuide.
  ///
  /// In en, this message translates to:
  /// **'TireMax guide'**
  String get tmHomeGuide;

  /// No description provided for @tmHomeAllArticles.
  ///
  /// In en, this message translates to:
  /// **'All articles'**
  String get tmHomeAllArticles;

  /// No description provided for @tmHomeArticleTag.
  ///
  /// In en, this message translates to:
  /// **'Tyre guide'**
  String get tmHomeArticleTag;

  /// No description provided for @tmHomeTalkTitle.
  ///
  /// In en, this message translates to:
  /// **'Need help choosing?'**
  String get tmHomeTalkTitle;

  /// No description provided for @tmHomeTalkBody.
  ///
  /// In en, this message translates to:
  /// **'Send us a photo of your tyre size and your car model.'**
  String get tmHomeTalkBody;

  /// No description provided for @tmHomeTalkCta.
  ///
  /// In en, this message translates to:
  /// **'Talk to a tyre expert'**
  String get tmHomeTalkCta;

  /// No description provided for @tmHomeBySize.
  ///
  /// In en, this message translates to:
  /// **'By size'**
  String get tmHomeBySize;

  /// No description provided for @tmHomeByVehicle.
  ///
  /// In en, this message translates to:
  /// **'By vehicle'**
  String get tmHomeByVehicle;

  /// No description provided for @tmHomeWhere.
  ///
  /// In en, this message translates to:
  /// **'Where do I find the size?'**
  String get tmHomeWhere;

  /// No description provided for @tmHomeWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get tmHomeWidth;

  /// No description provided for @tmHomeRatio.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tmHomeRatio;

  /// No description provided for @tmHomeRim.
  ///
  /// In en, this message translates to:
  /// **'Rim'**
  String get tmHomeRim;

  /// No description provided for @tmHomeSearch.
  ///
  /// In en, this message translates to:
  /// **'Find tyres'**
  String get tmHomeSearch;

  /// No description provided for @tmHomeGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'On the tyre sidewall'**
  String get tmHomeGuideTitle;

  /// No description provided for @tmHomeGuideBody.
  ///
  /// In en, this message translates to:
  /// **'Width 205 mm, profile 55% of the width and a 16-inch rim. Match the size, load and speed rating with your car\'s manual.'**
  String get tmHomeGuideBody;

  /// No description provided for @tmHomeWelcome.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off your first order'**
  String tmHomeWelcome(Object percent);

  /// No description provided for @tmHomeWelcomeActive.
  ///
  /// In en, this message translates to:
  /// **'{percent}% discount activated'**
  String tmHomeWelcomeActive(Object percent);

  /// No description provided for @tmHomeWelcomeActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate discount'**
  String get tmHomeWelcomeActivate;

  /// No description provided for @tmHomeWelcomeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove discount'**
  String get tmHomeWelcomeRemove;

  /// No description provided for @tmHomeWelcomeDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss offer'**
  String get tmHomeWelcomeDismiss;

  /// No description provided for @tmHomeWelcomeActivated.
  ///
  /// In en, this message translates to:
  /// **'{percent}% first-order discount activated'**
  String tmHomeWelcomeActivated(Object percent);

  /// No description provided for @tmHomeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get tmHomeRecent;

  /// No description provided for @tmHomeFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get tmHomeFaqTitle;

  /// No description provided for @tmHomeFaqQ1.
  ///
  /// In en, this message translates to:
  /// **'How do I confirm the size?'**
  String get tmHomeFaqQ1;

  /// No description provided for @tmHomeFaqA1.
  ///
  /// In en, this message translates to:
  /// **'Match the size and the load and speed ratings with your vehicle manual or the driver\'s door sticker.'**
  String get tmHomeFaqA1;

  /// No description provided for @tmHomeFaqAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask the team'**
  String get tmHomeFaqAsk;

  /// No description provided for @tmHomeFaqQ2.
  ///
  /// In en, this message translates to:
  /// **'How do I book fitting?'**
  String get tmHomeFaqQ2;

  /// No description provided for @tmHomeFaqA2.
  ///
  /// In en, this message translates to:
  /// **'Choose pickup and fitting at the branch during checkout, then pick the day and time. The booking is final once the branch confirms it.'**
  String get tmHomeFaqA2;

  /// No description provided for @tmHomeFaqQ3.
  ///
  /// In en, this message translates to:
  /// **'How much is delivery?'**
  String get tmHomeFaqQ3;

  /// No description provided for @tmHomeFaqA3.
  ///
  /// In en, this message translates to:
  /// **'Choose your governorate at checkout to see the delivery fee before you confirm.'**
  String get tmHomeFaqA3;

  /// No description provided for @tmStoreTiresOf.
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get tmStoreTiresOf;

  /// No description provided for @tmStoreChangeSize.
  ///
  /// In en, this message translates to:
  /// **'Change size'**
  String get tmStoreChangeSize;

  /// No description provided for @tmStoreSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort results'**
  String get tmStoreSortLabel;

  /// No description provided for @tmStoreSortDefault.
  ///
  /// In en, this message translates to:
  /// **'All results'**
  String get tmStoreSortDefault;

  /// No description provided for @tmStoreSortPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get tmStoreSortPrice;

  /// No description provided for @tmStoreSortStock.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get tmStoreSortStock;

  /// No description provided for @tmStoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No product available in this size.'**
  String get tmStoreEmpty;

  /// No description provided for @tmStoreShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show stock alerts'**
  String get tmStoreShowAll;

  /// No description provided for @tmStoreBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse the store'**
  String get tmStoreBrowse;

  /// No description provided for @tmStoreCmpTitle.
  ///
  /// In en, this message translates to:
  /// **'Tyre comparison'**
  String get tmStoreCmpTitle;

  /// No description provided for @tmStoreCmpProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get tmStoreCmpProduct;

  /// No description provided for @tmStoreCmpSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get tmStoreCmpSize;

  /// No description provided for @tmStoreCmpRating.
  ///
  /// In en, this message translates to:
  /// **'Load & speed'**
  String get tmStoreCmpRating;

  /// No description provided for @tmStoreCmpWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get tmStoreCmpWarranty;

  /// No description provided for @tmStoreCmpMonths.
  ///
  /// In en, this message translates to:
  /// **'{n} months'**
  String tmStoreCmpMonths(Object n);

  /// No description provided for @tmStoreCmpUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get tmStoreCmpUnitPrice;

  /// No description provided for @tmStoreCmpUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get tmStoreCmpUnavailable;

  /// No description provided for @tmStoreCmpView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get tmStoreCmpView;

  /// No description provided for @tmStoreCmpMismatch.
  ///
  /// In en, this message translates to:
  /// **'Sizes differ. Check your vehicle manual before choosing.'**
  String get tmStoreCmpMismatch;

  /// No description provided for @tmStoreCmpMatch.
  ///
  /// In en, this message translates to:
  /// **'Match load and speed ratings with your vehicle manual before buying.'**
  String get tmStoreCmpMatch;

  /// No description provided for @tmStoreCmpClear.
  ///
  /// In en, this message translates to:
  /// **'Clear comparison'**
  String get tmStoreCmpClear;

  /// No description provided for @tmStoreCmpEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap Compare on two cards in the store to see the difference.'**
  String get tmStoreCmpEmpty;

  /// No description provided for @tmStoreCmpAll.
  ///
  /// In en, this message translates to:
  /// **'All tyres'**
  String get tmStoreCmpAll;

  /// No description provided for @tmFavEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any product yet. Tap the heart to find it here later.'**
  String get tmFavEmpty;

  /// No description provided for @tmFavBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse the store'**
  String get tmFavBrowse;

  /// No description provided for @tmFavAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to favourites'**
  String get tmFavAdded;

  /// No description provided for @tmFavRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from favourites'**
  String get tmFavRemoved;

  /// No description provided for @tmStoreTires.
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get tmStoreTires;

  /// No description provided for @tmStoreBatteries.
  ///
  /// In en, this message translates to:
  /// **'Batteries'**
  String get tmStoreBatteries;

  /// No description provided for @tmPagesBrand.
  ///
  /// In en, this message translates to:
  /// **'TireMax Iraq'**
  String get tmPagesBrand;

  /// No description provided for @tmAccountOrdersUnit.
  ///
  /// In en, this message translates to:
  /// **'orders'**
  String get tmAccountOrdersUnit;

  /// No description provided for @tmAccountCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Cancellation reason'**
  String get tmAccountCancelReason;

  /// No description provided for @tmAccountRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your products'**
  String get tmAccountRateTitle;

  /// No description provided for @tmAccountRateText.
  ///
  /// In en, this message translates to:
  /// **'Your order was delivered. Tell us what you think about each product.'**
  String get tmAccountRateText;

  /// No description provided for @tmAccountRated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get tmAccountRated;

  /// No description provided for @tmAccountRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get tmAccountRate;

  /// No description provided for @tmAccountBookingText.
  ///
  /// In en, this message translates to:
  /// **'View all your booking details, service, and appointment information.'**
  String get tmAccountBookingText;

  /// No description provided for @tmAccountCarrier.
  ///
  /// In en, this message translates to:
  /// **'Carrier'**
  String get tmAccountCarrier;

  /// No description provided for @tmAccountTrackingNo.
  ///
  /// In en, this message translates to:
  /// **'Tracking number'**
  String get tmAccountTrackingNo;

  /// No description provided for @tmAccountPhonePh.
  ///
  /// In en, this message translates to:
  /// **'07XX XXX XXXX'**
  String get tmAccountPhonePh;

  /// No description provided for @tmAccountPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get tmAccountPersonalInfo;

  /// No description provided for @tmAccountNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get tmAccountNotes;

  /// No description provided for @tmAccountForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get tmAccountForgot;

  /// No description provided for @tmAccountForgotMessage.
  ///
  /// In en, this message translates to:
  /// **'Hello, I forgot my TireMax account password and need help resetting it.'**
  String get tmAccountForgotMessage;

  /// No description provided for @tmCheckoutInstMin.
  ///
  /// In en, this message translates to:
  /// **'min {percent}%'**
  String tmCheckoutInstMin(Object percent);

  /// No description provided for @tmCheckoutInstMonthly.
  ///
  /// In en, this message translates to:
  /// **'monthly'**
  String get tmCheckoutInstMonthly;

  /// No description provided for @tmCheckoutInstTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer {amount} to the account below, then upload the receipt.'**
  String tmCheckoutInstTransfer(Object amount);

  /// No description provided for @tmProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get tmProductTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
