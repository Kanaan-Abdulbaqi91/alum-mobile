// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ألوم برو';

  @override
  String get loginWelcome => 'مرحباً بعودتك';

  @override
  String get loginSubtitle =>
      'قم بتسجيل الدخول لإدارة مخزون الألمنيوم الخاص بك.';

  @override
  String get emailHint => 'البريد الإلكتروني';

  @override
  String get passwordHint => 'كلمة المرور';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get plantOnlineStatus => 'المصنع ٠٤ · الرياض متصل';

  @override
  String get loginWelcomeBack => 'مرحباً بك مجدداً';

  @override
  String get loginDescription =>
      'سجّل الدخول للوصول إلى المخزون وأوامر البيع وأدوات رفيق أرضية المصنع.';

  @override
  String get versionBadge => 'ألوم برو v4.2';

  @override
  String get corporateEmail => 'البريد الإلكتروني للشركة';

  @override
  String get corporateEmailHint => 'you@company.com';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت؟';

  @override
  String get rememberThisDevice => 'تذكر هذا الجهاز';

  @override
  String get tlsVersion => 'TLS 1.3';

  @override
  String get useBiometrics => 'استخدام البصمة الحيوية (FaceID / بصمة الإصبع)';

  @override
  String get corporateSso => 'تسجيل الدخول الموحد للشركات (SSO)';

  @override
  String get quickSwitchRoles => 'تبديل سريع لأدوار الاختبار:';

  @override
  String get roleAdmin => 'مسؤول';

  @override
  String get roleProcurement => 'المشتريات';

  @override
  String get rolePlantQc => 'مراقبة الجودة';

  @override
  String get securityFooter => 'محمي بتشفير TLS 256-بت • ألوم برو v4.2';

  @override
  String get invalidEmailError => 'أدخل بريداً إلكترونياً صالحاً للشركة';

  @override
  String get emptyEmailError => 'البريد الإلكتروني للشركة مطلوب';

  @override
  String get emptyPasswordError => 'كلمة المرور مطلوبة';

  @override
  String get dashboard => 'لوحة القيادة';

  @override
  String get inventory => 'المخزون';

  @override
  String get salesOrders => 'أوامر البيع';

  @override
  String get purchaseOrders => 'أوامر الشراء';

  @override
  String get customers => 'العملاء';

  @override
  String get suppliers => 'الموردين';

  @override
  String get alerts => 'تنبيهات';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get users => 'المستخدمين';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get totalItems => 'إجمالي العناصر';

  @override
  String get totalStock => 'إجمالي المخزون';

  @override
  String get lowStock => 'مخزون منخفض';

  @override
  String get systems => 'الأنظمة';

  @override
  String get inventoryByLocation => 'المخزون حسب الموقع';

  @override
  String get distributionBySystem => 'التوزيع حسب النظام';

  @override
  String get recentAlerts => 'التنبيهات الأخيرة';

  @override
  String get noRecentAlerts => 'لا توجد تنبيهات حديثة';

  @override
  String get qty => 'الكمية';

  @override
  String get threshold => 'الحد:';

  @override
  String errorLoadingAlerts(String error) {
    return 'خطأ في تحميل التنبيهات: $error';
  }

  @override
  String errorLoadingDashboard(String error) {
    return 'خطأ في تحميل لوحة القيادة: $error';
  }

  @override
  String get warehouseA => 'مستودع أ';

  @override
  String get warehouseB => 'مستودع ب';

  @override
  String get showroom => 'صالة العرض';

  @override
  String get factory => 'المصنع';

  @override
  String get storage => 'التخزين';

  @override
  String get sliding => 'سحاب';

  @override
  String get casement => 'مفصلي';

  @override
  String get fixed => 'ثابت';

  @override
  String get folding => 'قابل للطي';

  @override
  String get other => 'أخرى';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterLocation => 'الموقع ▾';

  @override
  String get filterSystem => 'النظام ▾';

  @override
  String get filterColor => 'اللون ▾';

  @override
  String get filterGroup => 'المجموعة ▾';

  @override
  String get noItemsFound => 'لم يتم العثور على عناصر';

  @override
  String errorLoadingInventory(String error) {
    return 'خطأ في تحميل المخزون: $error';
  }

  @override
  String get itemDetails => 'تفاصيل العنصر';

  @override
  String get details => 'التفاصيل';

  @override
  String get history => 'السجل';

  @override
  String get newItem => 'عنصر جديد';

  @override
  String get uploadImage => 'رفع صورة';

  @override
  String get itemCode => 'رمز العنصر';

  @override
  String get itemNumber => 'رقم العنصر';

  @override
  String get nameEnglish => 'الاسم (بالإنجليزية)';

  @override
  String get nameArabic => 'الاسم (بالعربية)';

  @override
  String get nameHebrew => 'الاسم (بالعبرية)';

  @override
  String get system => 'النظام';

  @override
  String get location => 'الموقع';

  @override
  String get color => 'اللون';

  @override
  String get group => 'المجموعة';

  @override
  String get height => 'الارتفاع (م)';

  @override
  String get currentQuantity => 'الكمية الحالية';

  @override
  String get lowStockThreshold => 'حد المخزون المنخفض';

  @override
  String get stockHealthy => 'مستوى المخزون صحي';

  @override
  String get cancel => 'إلغاء';

  @override
  String get saveItem => 'حفظ العنصر';

  @override
  String get frames => 'إطارات';

  @override
  String get glass => 'زجاج';

  @override
  String get hardware => 'أدوات';

  @override
  String get naturalAluminum => 'ألمنيوم طبيعي';

  @override
  String get white => 'أبيض';

  @override
  String get clear => 'مسح';

  @override
  String errorLoadingOrders(String error) {
    return 'خطأ في تحميل الأوامر: $error';
  }

  @override
  String get noOrdersFound => 'لم يتم العثور على أوامر.';

  @override
  String get noPurchaseOrdersFound => 'لم يتم العثور على أوامر شراء.';

  @override
  String get unknownLocation => 'موقع غير معروف';

  @override
  String get prep => 'إعداد:';

  @override
  String get dateLabel => 'التاريخ:';

  @override
  String get edit => 'تعديل';

  @override
  String get submit => 'إرسال';

  @override
  String get orderItems => 'عناصر الطلب';

  @override
  String get addItems => 'إضافة عناصر';

  @override
  String get total => 'المجموع:';

  @override
  String get estWeight => 'الوزن التقديري:';

  @override
  String get requirePainting => 'هل يتطلب طلاء؟';

  @override
  String get saveDraft => 'حفظ كمسودة';

  @override
  String get preparation => 'إعداد';

  @override
  String get customer => 'العميل:';

  @override
  String get preparer => 'المُعِد:';

  @override
  String get note => 'ملاحظة:';

  @override
  String get notes => 'ملاحظات:';

  @override
  String get framesGroup => 'مجموعة الإطارات';

  @override
  String get groupTotal => 'إجمالي المجموعة:';

  @override
  String get glassGroup => 'مجموعة الزجاج';

  @override
  String get readyForReview => 'جاهز للمراجعة';

  @override
  String get painting => 'طلاء';

  @override
  String get itemsForPainting => 'عناصر الطلاء';

  @override
  String get markReturned => 'تحديد كمُعاد';

  @override
  String get review => 'مراجعة';

  @override
  String get totalItemsLabel => 'إجمالي العناصر:';

  @override
  String get totalWeightLabel => 'إجمالي الوزن:';

  @override
  String get itemLabel => 'العنصر';

  @override
  String get reqQty => 'الكمية المطلوبة';

  @override
  String get weightLabel => 'الوزن';

  @override
  String get estDelivery => 'التسليم المقدر';

  @override
  String get markReceived => 'تحديد كمُستلم';

  @override
  String get submitToSupplier => 'إرسال للمورد';

  @override
  String get editSalesOrder => 'تعديل أمر البيع';

  @override
  String get newSalesOrder => 'أمر بيع جديد';

  @override
  String get editPurchaseOrder => 'تعديل أمر الشراء';

  @override
  String get newPurchaseOrder => 'أمر شراء جديد';

  @override
  String get deliveryLocation => 'موقع التسليم';

  @override
  String get supplier => 'المورد';

  @override
  String get expectedDeliveryDate => 'تاريخ التسليم المتوقع';

  @override
  String get ralColor => 'لون RAL';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get newOrder => 'طلب جديد';

  @override
  String get newPO => 'أمر شراء جديد';

  @override
  String get customerSavedSuccessfully => 'تم حفظ العميل بنجاح';

  @override
  String get supplierSavedSuccessfully => 'تم حفظ المورد بنجاح';

  @override
  String get saveCustomer => 'حفظ العميل';

  @override
  String get saveSupplier => 'حفظ المورد';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get lastName => 'الاسم الأخير';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get description => 'الوصف';

  @override
  String get companyName => 'اسم الشركة';

  @override
  String get aluminumGlassSupplier => 'مورد ألمنيوم وزجاج';

  @override
  String get addCustomer => 'إضافة عميل';

  @override
  String get editCustomer => 'تعديل عميل';

  @override
  String get addSupplier => 'إضافة مورد';

  @override
  String get editSupplier => 'تعديل مورد';

  @override
  String get general => 'عام';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get darkModeDesc => 'التبديل بين السمة الفاتحة والداكنة';

  @override
  String get pushNotifications => 'إشعارات الدفع';

  @override
  String get pushNotificationsDesc => 'تلقي تنبيهات على جهازك';

  @override
  String get emailSummaries => 'ملخصات البريد الإلكتروني';

  @override
  String get emailSummariesDesc => 'ملخص يومي للنشاط';

  @override
  String get systemData => 'النظام والبيانات';

  @override
  String get dataSync => 'مزامنة البيانات';

  @override
  String get lastSynced => 'آخر مزامنة: اليوم، 10:45 صباحًا';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get clearCache => 'مسح ذاكرة التخزين المؤقت';

  @override
  String get clearCacheDesc => 'تحرير مساحة التخزين المحلية';

  @override
  String get saveSettings => 'حفظ الإعدادات';

  @override
  String get createWorkspace => 'إنشاء مساحة عمل';

  @override
  String get setupTenantDesc => 'إعداد مستأجر جديد ودعوة المشرف الخاص به.';

  @override
  String get workspaceId => 'معرف مساحة العمل';

  @override
  String get adminFullName => 'الاسم الكامل للمشرف';

  @override
  String get adminEmail => 'البريد الإلكتروني للمشرف';

  @override
  String get workspaceCreatedSuccessfully => 'تم إنشاء مساحة العمل بنجاح';

  @override
  String get lowStockAlerts => 'تنبيهات انخفاض المخزون';

  @override
  String get currentStock => 'المخزون الحالي';

  @override
  String get dismiss => 'تجاهل';

  @override
  String get createPO => 'إنشاء أمر شراء';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get inventoryItems => 'أصناف المخزون';

  @override
  String get stockAdjustments => 'تعديلات المخزون';

  @override
  String get requestStockAdjustment => 'طلب تعديل المخزون';

  @override
  String get adjustmentApprovalNotice =>
      'لن يؤدي هذا التغيير إلى تحديث مستويات المخزون حتى يوافق عليه المدير.';

  @override
  String get addRemoveDelta => 'إضافة / خصم (+/-)';

  @override
  String get setExactCount => 'تعيين العدد الدقيق';

  @override
  String get reasonCategory => 'فئة السبب';

  @override
  String get reasonPhysicalCount => 'جرد فعلي';

  @override
  String get reasonDamagedScrap => 'تالف / خردة';

  @override
  String get reasonReturn => 'مرتجع';

  @override
  String get reasonDataCorrection => 'تصحيح بيانات';

  @override
  String get reasonOther => 'أخرى';

  @override
  String get auditNotes => 'ملاحظات التدقيق';

  @override
  String get submitRequest => 'إرسال الطلب';

  @override
  String get staleStockWarning => 'تغير المخزون منذ تقديم هذا الطلب.';

  @override
  String get lockedOnEditHint =>
      'استخدم تعديل الكمية (يتطلب موافقة المدير) لتغيير المخزون.';

  @override
  String get checkAll => 'تحديد الكل';

  @override
  String get uncheckAll => 'إلغاء تحديد الكل';

  @override
  String get autoFillEstWeight => 'تعبئة الوزن التقديري';

  @override
  String get referenceOrder => 'الطلب المرجعي';

  @override
  String get relatedOrders => 'الطلبات المرتبطة';

  @override
  String get orderUpdatedBannerTitle => 'تم تحديث الطلب أثناء التنفيذ';

  @override
  String get orderModifiedConflict =>
      'تم تعديل هذا الطلب من قبل مستخدم آخر. جارٍ إعادة تحميل أحدث البيانات.';

  @override
  String get editingActiveOrder => 'تعديل طلب نشط';

  @override
  String get returnToDraft => 'إرجاع إلى مسودة';

  @override
  String get submitForReview => 'إرسال للمراجعة';

  @override
  String get topFinishBatches => 'أبرز ألوان الطلاء';

  @override
  String get warehouseLocations => 'مواقع المستودع';

  @override
  String get recentActivity => 'النشاط الأخير';

  @override
  String get selectCountry => 'اختر الدولة';

  @override
  String get saveAndIssuePO => 'حفظ وإصدار أمر شراء';
}
