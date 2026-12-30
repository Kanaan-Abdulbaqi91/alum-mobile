import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_he.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('he'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Alum Pro'**
  String get appTitle;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to manage your aluminum inventory.'**
  String get loginSubtitle;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @plantOnlineStatus.
  ///
  /// In en, this message translates to:
  /// **'PLANT 04 · RIYADH ONLINE'**
  String get plantOnlineStatus;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginWelcomeBack;

  /// No description provided for @loginDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access inventory, sales orders, and shop-floor companion tools.'**
  String get loginDescription;

  /// No description provided for @versionBadge.
  ///
  /// In en, this message translates to:
  /// **'Alum Pro v4.2'**
  String get versionBadge;

  /// No description provided for @corporateEmail.
  ///
  /// In en, this message translates to:
  /// **'CORPORATE EMAIL'**
  String get corporateEmail;

  /// No description provided for @corporateEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@company.com'**
  String get corporateEmailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'PASSWORD'**
  String get passwordLabel;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot?'**
  String get forgotPassword;

  /// No description provided for @rememberThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Remember this device'**
  String get rememberThisDevice;

  /// No description provided for @tlsVersion.
  ///
  /// In en, this message translates to:
  /// **'TLS 1.3'**
  String get tlsVersion;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use Biometrics (FaceID / Fingerprint)'**
  String get useBiometrics;

  /// No description provided for @corporateSso.
  ///
  /// In en, this message translates to:
  /// **'Corporate Single Sign-On (SSO)'**
  String get corporateSso;

  /// No description provided for @quickSwitchRoles.
  ///
  /// In en, this message translates to:
  /// **'QUICK SWITCH TEST ROLES:'**
  String get quickSwitchRoles;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleProcurement.
  ///
  /// In en, this message translates to:
  /// **'Procurement'**
  String get roleProcurement;

  /// No description provided for @rolePlantQc.
  ///
  /// In en, this message translates to:
  /// **'Plant QC'**
  String get rolePlantQc;

  /// No description provided for @securityFooter.
  ///
  /// In en, this message translates to:
  /// **'Protected by 256-bit TLS encryption • Alum Pro v4.2'**
  String get securityFooter;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid corporate email'**
  String get invalidEmailError;

  /// No description provided for @emptyEmailError.
  ///
  /// In en, this message translates to:
  /// **'Corporate email is required'**
  String get emptyEmailError;

  /// No description provided for @emptyPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get emptyPasswordError;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @salesOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders'**
  String get salesOrders;

  /// No description provided for @purchaseOrders.
  ///
  /// In en, this message translates to:
  /// **'Purchase Orders'**
  String get purchaseOrders;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @totalStock.
  ///
  /// In en, this message translates to:
  /// **'Total Stock'**
  String get totalStock;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStock;

  /// No description provided for @systems.
  ///
  /// In en, this message translates to:
  /// **'Systems'**
  String get systems;

  /// No description provided for @inventoryByLocation.
  ///
  /// In en, this message translates to:
  /// **'Inventory by Location'**
  String get inventoryByLocation;

  /// No description provided for @distributionBySystem.
  ///
  /// In en, this message translates to:
  /// **'Distribution by System'**
  String get distributionBySystem;

  /// No description provided for @recentAlerts.
  ///
  /// In en, this message translates to:
  /// **'Recent Alerts'**
  String get recentAlerts;

  /// No description provided for @noRecentAlerts.
  ///
  /// In en, this message translates to:
  /// **'No recent alerts'**
  String get noRecentAlerts;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @threshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold:'**
  String get threshold;

  /// No description provided for @errorLoadingAlerts.
  ///
  /// In en, this message translates to:
  /// **'Error loading alerts: {error}'**
  String errorLoadingAlerts(String error);

  /// No description provided for @errorLoadingDashboard.
  ///
  /// In en, this message translates to:
  /// **'Error loading dashboard: {error}'**
  String errorLoadingDashboard(String error);

  /// No description provided for @warehouseA.
  ///
  /// In en, this message translates to:
  /// **'Warehouse A'**
  String get warehouseA;

  /// No description provided for @warehouseB.
  ///
  /// In en, this message translates to:
  /// **'Warehouse B'**
  String get warehouseB;

  /// No description provided for @showroom.
  ///
  /// In en, this message translates to:
  /// **'Showroom'**
  String get showroom;

  /// No description provided for @factory.
  ///
  /// In en, this message translates to:
  /// **'Factory'**
  String get factory;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @sliding.
  ///
  /// In en, this message translates to:
  /// **'Sliding'**
  String get sliding;

  /// No description provided for @casement.
  ///
  /// In en, this message translates to:
  /// **'Casement'**
  String get casement;

  /// No description provided for @fixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get fixed;

  /// No description provided for @folding.
  ///
  /// In en, this message translates to:
  /// **'Folding'**
  String get folding;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterLocation.
  ///
  /// In en, this message translates to:
  /// **'Location ▾'**
  String get filterLocation;

  /// No description provided for @filterSystem.
  ///
  /// In en, this message translates to:
  /// **'System ▾'**
  String get filterSystem;

  /// No description provided for @filterColor.
  ///
  /// In en, this message translates to:
  /// **'Color ▾'**
  String get filterColor;

  /// No description provided for @filterGroup.
  ///
  /// In en, this message translates to:
  /// **'Group ▾'**
  String get filterGroup;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;

  /// No description provided for @errorLoadingInventory.
  ///
  /// In en, this message translates to:
  /// **'Error loading inventory: {error}'**
  String errorLoadingInventory(String error);

  /// No description provided for @itemDetails.
  ///
  /// In en, this message translates to:
  /// **'Item Details'**
  String get itemDetails;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New Item'**
  String get newItem;

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImage;

  /// No description provided for @itemCode.
  ///
  /// In en, this message translates to:
  /// **'Item Code'**
  String get itemCode;

  /// No description provided for @itemNumber.
  ///
  /// In en, this message translates to:
  /// **'Item Number'**
  String get itemNumber;

  /// No description provided for @nameEnglish.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get nameEnglish;

  /// No description provided for @nameArabic.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get nameArabic;

  /// No description provided for @nameHebrew.
  ///
  /// In en, this message translates to:
  /// **'Name (Hebrew)'**
  String get nameHebrew;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height (m)'**
  String get height;

  /// No description provided for @currentQuantity.
  ///
  /// In en, this message translates to:
  /// **'Current Quantity'**
  String get currentQuantity;

  /// No description provided for @lowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Threshold'**
  String get lowStockThreshold;

  /// No description provided for @stockHealthy.
  ///
  /// In en, this message translates to:
  /// **'Stock level is healthy'**
  String get stockHealthy;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveItem.
  ///
  /// In en, this message translates to:
  /// **'Save Item'**
  String get saveItem;

  /// No description provided for @frames.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get frames;

  /// No description provided for @glass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get glass;

  /// No description provided for @hardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware'**
  String get hardware;

  /// No description provided for @naturalAluminum.
  ///
  /// In en, this message translates to:
  /// **'Natural Aluminum'**
  String get naturalAluminum;

  /// No description provided for @white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get white;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @errorLoadingOrders.
  ///
  /// In en, this message translates to:
  /// **'Error loading orders: {error}'**
  String errorLoadingOrders(String error);

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found.'**
  String get noOrdersFound;

  /// No description provided for @noPurchaseOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No purchase orders found.'**
  String get noPurchaseOrdersFound;

  /// No description provided for @unknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown Location'**
  String get unknownLocation;

  /// No description provided for @prep.
  ///
  /// In en, this message translates to:
  /// **'Prep:'**
  String get prep;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date:'**
  String get dateLabel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @orderItems.
  ///
  /// In en, this message translates to:
  /// **'Order Items'**
  String get orderItems;

  /// No description provided for @addItems.
  ///
  /// In en, this message translates to:
  /// **'Add Items'**
  String get addItems;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total:'**
  String get total;

  /// No description provided for @estWeight.
  ///
  /// In en, this message translates to:
  /// **'Est. Weight:'**
  String get estWeight;

  /// No description provided for @requirePainting.
  ///
  /// In en, this message translates to:
  /// **'Require Painting?'**
  String get requirePainting;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save Draft'**
  String get saveDraft;

  /// No description provided for @preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get preparation;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer:'**
  String get customer;

  /// No description provided for @preparer.
  ///
  /// In en, this message translates to:
  /// **'Preparer:'**
  String get preparer;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note:'**
  String get note;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes:'**
  String get notes;

  /// No description provided for @framesGroup.
  ///
  /// In en, this message translates to:
  /// **'Frames Group'**
  String get framesGroup;

  /// No description provided for @groupTotal.
  ///
  /// In en, this message translates to:
  /// **'Group Total:'**
  String get groupTotal;

  /// No description provided for @glassGroup.
  ///
  /// In en, this message translates to:
  /// **'Glass Group'**
  String get glassGroup;

  /// No description provided for @readyForReview.
  ///
  /// In en, this message translates to:
  /// **'Ready for Review'**
  String get readyForReview;

  /// No description provided for @painting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get painting;

  /// No description provided for @itemsForPainting.
  ///
  /// In en, this message translates to:
  /// **'Items for Painting'**
  String get itemsForPainting;

  /// No description provided for @markReturned.
  ///
  /// In en, this message translates to:
  /// **'Mark Returned'**
  String get markReturned;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @totalItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Items:'**
  String get totalItemsLabel;

  /// No description provided for @totalWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Weight:'**
  String get totalWeightLabel;

  /// No description provided for @itemLabel.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemLabel;

  /// No description provided for @reqQty.
  ///
  /// In en, this message translates to:
  /// **'Req Qty'**
  String get reqQty;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLabel;

  /// No description provided for @estDelivery.
  ///
  /// In en, this message translates to:
  /// **'Est. Delivery'**
  String get estDelivery;

  /// No description provided for @markReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark Received'**
  String get markReceived;

  /// No description provided for @submitToSupplier.
  ///
  /// In en, this message translates to:
  /// **'Submit to Supplier'**
  String get submitToSupplier;

  /// No description provided for @editSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Edit Sales Order'**
  String get editSalesOrder;

  /// No description provided for @newSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'New Sales Order'**
  String get newSalesOrder;

  /// No description provided for @editPurchaseOrder.
  ///
  /// In en, this message translates to:
  /// **'Edit Purchase Order'**
  String get editPurchaseOrder;

  /// No description provided for @newPurchaseOrder.
  ///
  /// In en, this message translates to:
  /// **'New Purchase Order'**
  String get newPurchaseOrder;

  /// No description provided for @deliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Delivery Location'**
  String get deliveryLocation;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @expectedDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Expected Delivery Date'**
  String get expectedDeliveryDate;

  /// No description provided for @ralColor.
  ///
  /// In en, this message translates to:
  /// **'RAL Color'**
  String get ralColor;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @newOrder.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get newOrder;

  /// No description provided for @newPO.
  ///
  /// In en, this message translates to:
  /// **'New PO'**
  String get newPO;

  /// No description provided for @customerSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Customer saved successfully'**
  String get customerSavedSuccessfully;

  /// No description provided for @supplierSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Supplier saved successfully'**
  String get supplierSavedSuccessfully;

  /// No description provided for @saveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Save Customer'**
  String get saveCustomer;

  /// No description provided for @saveSupplier.
  ///
  /// In en, this message translates to:
  /// **'Save Supplier'**
  String get saveSupplier;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @aluminumGlassSupplier.
  ///
  /// In en, this message translates to:
  /// **'Aluminum & Glass Supplier'**
  String get aluminumGlassSupplier;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomer;

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add Supplier'**
  String get addSupplier;

  /// No description provided for @editSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit Supplier'**
  String get editSupplier;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @darkModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch between light and dark themes'**
  String get darkModeDesc;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @pushNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive alerts on your device'**
  String get pushNotificationsDesc;

  /// No description provided for @emailSummaries.
  ///
  /// In en, this message translates to:
  /// **'Email Summaries'**
  String get emailSummaries;

  /// No description provided for @emailSummariesDesc.
  ///
  /// In en, this message translates to:
  /// **'Daily digest of activity'**
  String get emailSummariesDesc;

  /// No description provided for @systemData.
  ///
  /// In en, this message translates to:
  /// **'System & Data'**
  String get systemData;

  /// No description provided for @dataSync.
  ///
  /// In en, this message translates to:
  /// **'Data Synchronization'**
  String get dataSync;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: Today, 10:45 AM'**
  String get lastSynced;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCache;

  /// No description provided for @clearCacheDesc.
  ///
  /// In en, this message translates to:
  /// **'Free up local storage space'**
  String get clearCacheDesc;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @createWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Create a workspace'**
  String get createWorkspace;

  /// No description provided for @setupTenantDesc.
  ///
  /// In en, this message translates to:
  /// **'Set up a new tenant and invite their admin.'**
  String get setupTenantDesc;

  /// No description provided for @workspaceId.
  ///
  /// In en, this message translates to:
  /// **'Workspace ID'**
  String get workspaceId;

  /// No description provided for @adminFullName.
  ///
  /// In en, this message translates to:
  /// **'Admin Full Name'**
  String get adminFullName;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Admin Email'**
  String get adminEmail;

  /// No description provided for @workspaceCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Workspace created successfully'**
  String get workspaceCreatedSuccessfully;

  /// No description provided for @lowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alerts'**
  String get lowStockAlerts;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current Stock'**
  String get currentStock;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @createPO.
  ///
  /// In en, this message translates to:
  /// **'Create PO'**
  String get createPO;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @inventoryItems.
  ///
  /// In en, this message translates to:
  /// **'Inventory Items'**
  String get inventoryItems;

  /// No description provided for @stockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Stock Adjustments'**
  String get stockAdjustments;

  /// No description provided for @requestStockAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Request Stock Adjustment'**
  String get requestStockAdjustment;

  /// No description provided for @adjustmentApprovalNotice.
  ///
  /// In en, this message translates to:
  /// **'This change will NOT update stock levels until approved by a manager.'**
  String get adjustmentApprovalNotice;

  /// No description provided for @addRemoveDelta.
  ///
  /// In en, this message translates to:
  /// **'Add / Remove (+/-)'**
  String get addRemoveDelta;

  /// No description provided for @setExactCount.
  ///
  /// In en, this message translates to:
  /// **'Set Exact Count'**
  String get setExactCount;

  /// No description provided for @reasonCategory.
  ///
  /// In en, this message translates to:
  /// **'Reason Category'**
  String get reasonCategory;

  /// No description provided for @reasonPhysicalCount.
  ///
  /// In en, this message translates to:
  /// **'Physical Count'**
  String get reasonPhysicalCount;

  /// No description provided for @reasonDamagedScrap.
  ///
  /// In en, this message translates to:
  /// **'Damaged / Scrap'**
  String get reasonDamagedScrap;

  /// No description provided for @reasonReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get reasonReturn;

  /// No description provided for @reasonDataCorrection.
  ///
  /// In en, this message translates to:
  /// **'Data Correction'**
  String get reasonDataCorrection;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @auditNotes.
  ///
  /// In en, this message translates to:
  /// **'Audit Notes'**
  String get auditNotes;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @staleStockWarning.
  ///
  /// In en, this message translates to:
  /// **'Stock changed since this request was submitted.'**
  String get staleStockWarning;

  /// No description provided for @lockedOnEditHint.
  ///
  /// In en, this message translates to:
  /// **'Use Adjust Qty (manager approval required) to change stock.'**
  String get lockedOnEditHint;

  /// No description provided for @checkAll.
  ///
  /// In en, this message translates to:
  /// **'Check All'**
  String get checkAll;

  /// No description provided for @uncheckAll.
  ///
  /// In en, this message translates to:
  /// **'Uncheck All'**
  String get uncheckAll;

  /// No description provided for @autoFillEstWeight.
  ///
  /// In en, this message translates to:
  /// **'Auto-Fill Est. Weight'**
  String get autoFillEstWeight;

  /// No description provided for @referenceOrder.
  ///
  /// In en, this message translates to:
  /// **'Reference Order'**
  String get referenceOrder;

  /// No description provided for @relatedOrders.
  ///
  /// In en, this message translates to:
  /// **'Related Orders'**
  String get relatedOrders;

  /// No description provided for @orderUpdatedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Order updated while in progress'**
  String get orderUpdatedBannerTitle;

  /// No description provided for @orderModifiedConflict.
  ///
  /// In en, this message translates to:
  /// **'This order was modified by another user. Reloading latest data.'**
  String get orderModifiedConflict;

  /// No description provided for @editingActiveOrder.
  ///
  /// In en, this message translates to:
  /// **'Editing Active Order'**
  String get editingActiveOrder;

  /// No description provided for @returnToDraft.
  ///
  /// In en, this message translates to:
  /// **'Return to Draft'**
  String get returnToDraft;

  /// No description provided for @submitForReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for Review'**
  String get submitForReview;

  /// No description provided for @topFinishBatches.
  ///
  /// In en, this message translates to:
  /// **'Top Finish Batches'**
  String get topFinishBatches;

  /// No description provided for @warehouseLocations.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Locations'**
  String get warehouseLocations;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountry;

  /// No description provided for @saveAndIssuePO.
  ///
  /// In en, this message translates to:
  /// **'Save & Issue PO'**
  String get saveAndIssuePO;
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
      <String>['ar', 'en', 'he'].contains(locale.languageCode);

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
    case 'he':
      return AppLocalizationsHe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
