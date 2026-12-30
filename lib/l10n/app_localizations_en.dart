// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Alum Pro';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to manage your aluminum inventory.';

  @override
  String get emailHint => 'Email Address';

  @override
  String get passwordHint => 'Password';

  @override
  String get signInButton => 'Sign In';

  @override
  String get plantOnlineStatus => 'PLANT 04 · RIYADH ONLINE';

  @override
  String get loginWelcomeBack => 'Welcome Back';

  @override
  String get loginDescription =>
      'Sign in to access inventory, sales orders, and shop-floor companion tools.';

  @override
  String get versionBadge => 'Alum Pro v4.2';

  @override
  String get corporateEmail => 'CORPORATE EMAIL';

  @override
  String get corporateEmailHint => 'you@company.com';

  @override
  String get passwordLabel => 'PASSWORD';

  @override
  String get forgotPassword => 'Forgot?';

  @override
  String get rememberThisDevice => 'Remember this device';

  @override
  String get tlsVersion => 'TLS 1.3';

  @override
  String get useBiometrics => 'Use Biometrics (FaceID / Fingerprint)';

  @override
  String get corporateSso => 'Corporate Single Sign-On (SSO)';

  @override
  String get quickSwitchRoles => 'QUICK SWITCH TEST ROLES:';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleProcurement => 'Procurement';

  @override
  String get rolePlantQc => 'Plant QC';

  @override
  String get securityFooter =>
      'Protected by 256-bit TLS encryption • Alum Pro v4.2';

  @override
  String get invalidEmailError => 'Enter a valid corporate email';

  @override
  String get emptyEmailError => 'Corporate email is required';

  @override
  String get emptyPasswordError => 'Password is required';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get inventory => 'Inventory';

  @override
  String get salesOrders => 'Sales Orders';

  @override
  String get purchaseOrders => 'Purchase Orders';

  @override
  String get customers => 'Customers';

  @override
  String get suppliers => 'Suppliers';

  @override
  String get alerts => 'Alerts';

  @override
  String get notifications => 'Notifications';

  @override
  String get settings => 'Settings';

  @override
  String get users => 'Users';

  @override
  String get logOut => 'Log Out';

  @override
  String get totalItems => 'Total Items';

  @override
  String get totalStock => 'Total Stock';

  @override
  String get lowStock => 'Low Stock';

  @override
  String get systems => 'Systems';

  @override
  String get inventoryByLocation => 'Inventory by Location';

  @override
  String get distributionBySystem => 'Distribution by System';

  @override
  String get recentAlerts => 'Recent Alerts';

  @override
  String get noRecentAlerts => 'No recent alerts';

  @override
  String get qty => 'Qty';

  @override
  String get threshold => 'Threshold:';

  @override
  String errorLoadingAlerts(String error) {
    return 'Error loading alerts: $error';
  }

  @override
  String errorLoadingDashboard(String error) {
    return 'Error loading dashboard: $error';
  }

  @override
  String get warehouseA => 'Warehouse A';

  @override
  String get warehouseB => 'Warehouse B';

  @override
  String get showroom => 'Showroom';

  @override
  String get factory => 'Factory';

  @override
  String get storage => 'Storage';

  @override
  String get sliding => 'Sliding';

  @override
  String get casement => 'Casement';

  @override
  String get fixed => 'Fixed';

  @override
  String get folding => 'Folding';

  @override
  String get other => 'Other';

  @override
  String get filterAll => 'All';

  @override
  String get filterLocation => 'Location ▾';

  @override
  String get filterSystem => 'System ▾';

  @override
  String get filterColor => 'Color ▾';

  @override
  String get filterGroup => 'Group ▾';

  @override
  String get noItemsFound => 'No items found';

  @override
  String errorLoadingInventory(String error) {
    return 'Error loading inventory: $error';
  }

  @override
  String get itemDetails => 'Item Details';

  @override
  String get details => 'Details';

  @override
  String get history => 'History';

  @override
  String get newItem => 'New Item';

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get itemCode => 'Item Code';

  @override
  String get itemNumber => 'Item Number';

  @override
  String get nameEnglish => 'Name (English)';

  @override
  String get nameArabic => 'Name (Arabic)';

  @override
  String get nameHebrew => 'Name (Hebrew)';

  @override
  String get system => 'System';

  @override
  String get location => 'Location';

  @override
  String get color => 'Color';

  @override
  String get group => 'Group';

  @override
  String get height => 'Height (m)';

  @override
  String get currentQuantity => 'Current Quantity';

  @override
  String get lowStockThreshold => 'Low Stock Threshold';

  @override
  String get stockHealthy => 'Stock level is healthy';

  @override
  String get cancel => 'Cancel';

  @override
  String get saveItem => 'Save Item';

  @override
  String get frames => 'Frames';

  @override
  String get glass => 'Glass';

  @override
  String get hardware => 'Hardware';

  @override
  String get naturalAluminum => 'Natural Aluminum';

  @override
  String get white => 'White';

  @override
  String get clear => 'Clear';

  @override
  String errorLoadingOrders(String error) {
    return 'Error loading orders: $error';
  }

  @override
  String get noOrdersFound => 'No orders found.';

  @override
  String get noPurchaseOrdersFound => 'No purchase orders found.';

  @override
  String get unknownLocation => 'Unknown Location';

  @override
  String get prep => 'Prep:';

  @override
  String get dateLabel => 'Date:';

  @override
  String get edit => 'Edit';

  @override
  String get submit => 'Submit';

  @override
  String get orderItems => 'Order Items';

  @override
  String get addItems => 'Add Items';

  @override
  String get total => 'Total:';

  @override
  String get estWeight => 'Est. Weight:';

  @override
  String get requirePainting => 'Require Painting?';

  @override
  String get saveDraft => 'Save Draft';

  @override
  String get preparation => 'Preparation';

  @override
  String get customer => 'Customer:';

  @override
  String get preparer => 'Preparer:';

  @override
  String get note => 'Note:';

  @override
  String get notes => 'Notes:';

  @override
  String get framesGroup => 'Frames Group';

  @override
  String get groupTotal => 'Group Total:';

  @override
  String get glassGroup => 'Glass Group';

  @override
  String get readyForReview => 'Ready for Review';

  @override
  String get painting => 'Painting';

  @override
  String get itemsForPainting => 'Items for Painting';

  @override
  String get markReturned => 'Mark Returned';

  @override
  String get review => 'Review';

  @override
  String get totalItemsLabel => 'Total Items:';

  @override
  String get totalWeightLabel => 'Total Weight:';

  @override
  String get itemLabel => 'Item';

  @override
  String get reqQty => 'Req Qty';

  @override
  String get weightLabel => 'Weight';

  @override
  String get estDelivery => 'Est. Delivery';

  @override
  String get markReceived => 'Mark Received';

  @override
  String get submitToSupplier => 'Submit to Supplier';

  @override
  String get editSalesOrder => 'Edit Sales Order';

  @override
  String get newSalesOrder => 'New Sales Order';

  @override
  String get editPurchaseOrder => 'Edit Purchase Order';

  @override
  String get newPurchaseOrder => 'New Purchase Order';

  @override
  String get deliveryLocation => 'Delivery Location';

  @override
  String get supplier => 'Supplier';

  @override
  String get expectedDeliveryDate => 'Expected Delivery Date';

  @override
  String get ralColor => 'RAL Color';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get newOrder => 'New Order';

  @override
  String get newPO => 'New PO';

  @override
  String get customerSavedSuccessfully => 'Customer saved successfully';

  @override
  String get supplierSavedSuccessfully => 'Supplier saved successfully';

  @override
  String get saveCustomer => 'Save Customer';

  @override
  String get saveSupplier => 'Save Supplier';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get email => 'Email';

  @override
  String get description => 'Description';

  @override
  String get companyName => 'Company Name';

  @override
  String get aluminumGlassSupplier => 'Aluminum & Glass Supplier';

  @override
  String get addCustomer => 'Add Customer';

  @override
  String get editCustomer => 'Edit Customer';

  @override
  String get addSupplier => 'Add Supplier';

  @override
  String get editSupplier => 'Edit Supplier';

  @override
  String get general => 'General';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get darkModeDesc => 'Switch between light and dark themes';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get pushNotificationsDesc => 'Receive alerts on your device';

  @override
  String get emailSummaries => 'Email Summaries';

  @override
  String get emailSummariesDesc => 'Daily digest of activity';

  @override
  String get systemData => 'System & Data';

  @override
  String get dataSync => 'Data Synchronization';

  @override
  String get lastSynced => 'Last synced: Today, 10:45 AM';

  @override
  String get syncNow => 'Sync Now';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String get clearCacheDesc => 'Free up local storage space';

  @override
  String get saveSettings => 'Save Settings';

  @override
  String get createWorkspace => 'Create a workspace';

  @override
  String get setupTenantDesc => 'Set up a new tenant and invite their admin.';

  @override
  String get workspaceId => 'Workspace ID';

  @override
  String get adminFullName => 'Admin Full Name';

  @override
  String get adminEmail => 'Admin Email';

  @override
  String get workspaceCreatedSuccessfully => 'Workspace created successfully';

  @override
  String get lowStockAlerts => 'Low Stock Alerts';

  @override
  String get currentStock => 'Current Stock';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get createPO => 'Create PO';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get inventoryItems => 'Inventory Items';

  @override
  String get stockAdjustments => 'Stock Adjustments';

  @override
  String get requestStockAdjustment => 'Request Stock Adjustment';

  @override
  String get adjustmentApprovalNotice =>
      'This change will NOT update stock levels until approved by a manager.';

  @override
  String get addRemoveDelta => 'Add / Remove (+/-)';

  @override
  String get setExactCount => 'Set Exact Count';

  @override
  String get reasonCategory => 'Reason Category';

  @override
  String get reasonPhysicalCount => 'Physical Count';

  @override
  String get reasonDamagedScrap => 'Damaged / Scrap';

  @override
  String get reasonReturn => 'Return';

  @override
  String get reasonDataCorrection => 'Data Correction';

  @override
  String get reasonOther => 'Other';

  @override
  String get auditNotes => 'Audit Notes';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String get staleStockWarning =>
      'Stock changed since this request was submitted.';

  @override
  String get lockedOnEditHint =>
      'Use Adjust Qty (manager approval required) to change stock.';

  @override
  String get checkAll => 'Check All';

  @override
  String get uncheckAll => 'Uncheck All';

  @override
  String get autoFillEstWeight => 'Auto-Fill Est. Weight';

  @override
  String get referenceOrder => 'Reference Order';

  @override
  String get relatedOrders => 'Related Orders';

  @override
  String get orderUpdatedBannerTitle => 'Order updated while in progress';

  @override
  String get orderModifiedConflict =>
      'This order was modified by another user. Reloading latest data.';

  @override
  String get editingActiveOrder => 'Editing Active Order';

  @override
  String get returnToDraft => 'Return to Draft';

  @override
  String get submitForReview => 'Submit for Review';

  @override
  String get topFinishBatches => 'Top Finish Batches';

  @override
  String get warehouseLocations => 'Warehouse Locations';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get selectCountry => 'Select Country';

  @override
  String get saveAndIssuePO => 'Save & Issue PO';
}
