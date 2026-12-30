// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'אלום פרו';

  @override
  String get loginWelcome => 'ברוך שובך';

  @override
  String get loginSubtitle => 'התחבר כדי לנהל את מלאי האלומיניום שלך.';

  @override
  String get emailHint => 'אימייל';

  @override
  String get passwordHint => 'סיסמה';

  @override
  String get signInButton => 'התחבר';

  @override
  String get plantOnlineStatus => 'מפעל 04 · ריאד מחובר';

  @override
  String get loginWelcomeBack => 'ברוך שובך';

  @override
  String get loginDescription =>
      'התחבר כדי לגשת למלאי, להזمנות מכירה ולכלי ליווי רצפת הייצור.';

  @override
  String get versionBadge => 'אלבאר תעשייתי v4.2';

  @override
  String get corporateEmail => 'דוא\"ל ארגוני';

  @override
  String get corporateEmailHint => 'you@company.com';

  @override
  String get passwordLabel => 'סיסמה';

  @override
  String get forgotPassword => 'שכחת?';

  @override
  String get rememberThisDevice => 'זכור מכשיר זה';

  @override
  String get tlsVersion => 'TLS 1.3';

  @override
  String get useBiometrics => 'שימוש בזיהוי ביומטרי (FaceID / טביעת אצבע)';

  @override
  String get corporateSso => 'כניסה אחודה ארגונית (SSO)';

  @override
  String get quickSwitchRoles => 'החלפה מהירה לתפקידי בדיקה:';

  @override
  String get roleAdmin => 'מנהל מערכת';

  @override
  String get roleProcurement => 'רכש';

  @override
  String get rolePlantQc => 'בקרת איכות';

  @override
  String get securityFooter => 'מוגן בהצפנת TLS 256-bit • אלום פרו v4.2';

  @override
  String get invalidEmailError => 'הזן כתובת דוא\"ל ארגונית תקינה';

  @override
  String get emptyEmailError => 'דוא\"ל ארגוני נדרش';

  @override
  String get emptyPasswordError => 'סיسמה נדרשת';

  @override
  String get dashboard => 'לוח בקרה';

  @override
  String get inventory => 'מלאי';

  @override
  String get salesOrders => 'הזמנות לקוח';

  @override
  String get purchaseOrders => 'הזמנות רכש';

  @override
  String get customers => 'לקוחות';

  @override
  String get suppliers => 'ספקים';

  @override
  String get alerts => 'התראות';

  @override
  String get notifications => 'התראות';

  @override
  String get settings => 'הגדרות';

  @override
  String get users => 'משתמשים';

  @override
  String get logOut => 'התנתק';

  @override
  String get totalItems => 'סך הכל פריטים';

  @override
  String get totalStock => 'סך הכל מלאי';

  @override
  String get lowStock => 'מלאי נמוך';

  @override
  String get systems => 'מערכות';

  @override
  String get inventoryByLocation => 'מלאי לפי מיקום';

  @override
  String get distributionBySystem => 'חלוקה לפי מערכת';

  @override
  String get recentAlerts => 'התראות אחרונות';

  @override
  String get noRecentAlerts => 'אין התראות אחרונות';

  @override
  String get qty => 'כמות';

  @override
  String get threshold => 'סף:';

  @override
  String errorLoadingAlerts(String error) {
    return 'שגיאה בטעינת התראות: $error';
  }

  @override
  String errorLoadingDashboard(String error) {
    return 'שגיאה בטעינת לוח הבקרה: $error';
  }

  @override
  String get warehouseA => 'מחסן א׳';

  @override
  String get warehouseB => 'מחסן ב׳';

  @override
  String get showroom => 'אולם תצוגה';

  @override
  String get factory => 'מפעל';

  @override
  String get storage => 'אחסון';

  @override
  String get sliding => 'הזזה';

  @override
  String get casement => 'ציר';

  @override
  String get fixed => 'קבוע';

  @override
  String get folding => 'מתקפל';

  @override
  String get other => 'אחר';

  @override
  String get filterAll => 'הכל';

  @override
  String get filterLocation => 'מיקום ▾';

  @override
  String get filterSystem => 'מערכת ▾';

  @override
  String get filterColor => 'צבע ▾';

  @override
  String get filterGroup => 'קבוצה ▾';

  @override
  String get noItemsFound => 'לא נמצאו פריטים';

  @override
  String errorLoadingInventory(String error) {
    return 'שגיאה בטעינת מלאי: $error';
  }

  @override
  String get itemDetails => 'פרטי פריט';

  @override
  String get details => 'פרטים';

  @override
  String get history => 'היסטוריה';

  @override
  String get newItem => 'פריט חדש';

  @override
  String get uploadImage => 'העלה תמונה';

  @override
  String get itemCode => 'קוד פריט';

  @override
  String get itemNumber => 'מספר פריט';

  @override
  String get nameEnglish => 'שם (אנגלית)';

  @override
  String get nameArabic => 'שם (ערבית)';

  @override
  String get nameHebrew => 'שם (עברית)';

  @override
  String get system => 'מערכת';

  @override
  String get location => 'מיקום';

  @override
  String get color => 'צבע';

  @override
  String get group => 'קבוצה';

  @override
  String get height => 'גובה (מ׳)';

  @override
  String get currentQuantity => 'כמות נוכחית';

  @override
  String get lowStockThreshold => 'סף מלאי נמוך';

  @override
  String get stockHealthy => 'רמת המלאי תקינה';

  @override
  String get cancel => 'ביטול';

  @override
  String get saveItem => 'שמור פריט';

  @override
  String get frames => 'מסגרות';

  @override
  String get glass => 'זכוכית';

  @override
  String get hardware => 'פרזול';

  @override
  String get naturalAluminum => 'אלומיניום טבעי';

  @override
  String get white => 'לבן';

  @override
  String get clear => 'נקה';

  @override
  String errorLoadingOrders(String error) {
    return 'שגיאה בטעינת הזמנות: $error';
  }

  @override
  String get noOrdersFound => 'לא נמצאו הזמנות.';

  @override
  String get noPurchaseOrdersFound => 'לא נמצאו הזמנות רכש.';

  @override
  String get unknownLocation => 'מיקום לא ידוע';

  @override
  String get prep => 'הכנה:';

  @override
  String get dateLabel => 'תאריך:';

  @override
  String get edit => 'ערוך';

  @override
  String get submit => 'שלח';

  @override
  String get orderItems => 'פריטי הזמנה';

  @override
  String get addItems => 'הוסף פריטים';

  @override
  String get total => 'סה״כ:';

  @override
  String get estWeight => 'משקל משוער:';

  @override
  String get requirePainting => 'דורש צביעה?';

  @override
  String get saveDraft => 'שמור טיוטה';

  @override
  String get preparation => 'הכנה';

  @override
  String get customer => 'לקוח:';

  @override
  String get preparer => 'מכין:';

  @override
  String get note => 'הערה:';

  @override
  String get notes => 'הערות:';

  @override
  String get framesGroup => 'קבוצת מסגרות';

  @override
  String get groupTotal => 'סה״כ קבוצה:';

  @override
  String get glassGroup => 'קבוצת זכוכית';

  @override
  String get readyForReview => 'מוכן לביקורת';

  @override
  String get painting => 'צביעה';

  @override
  String get itemsForPainting => 'פריטים לצביעה';

  @override
  String get markReturned => 'סמן כהוחזר';

  @override
  String get review => 'ביקורת';

  @override
  String get totalItemsLabel => 'סה״כ פריטים:';

  @override
  String get totalWeightLabel => 'סה״כ משקל:';

  @override
  String get itemLabel => 'פריט';

  @override
  String get reqQty => 'כמות נדרשת';

  @override
  String get weightLabel => 'משקל';

  @override
  String get estDelivery => 'מסירה משוערת';

  @override
  String get markReceived => 'סמן שהתקבל';

  @override
  String get submitToSupplier => 'שלח לספק';

  @override
  String get editSalesOrder => 'ערוך הזמנת לקוח';

  @override
  String get newSalesOrder => 'הזמנת לקוח חדשה';

  @override
  String get editPurchaseOrder => 'ערוך הזמנת רכש';

  @override
  String get newPurchaseOrder => 'הזמנת רכש חדשה';

  @override
  String get deliveryLocation => 'מיקום מסירה';

  @override
  String get supplier => 'ספק';

  @override
  String get expectedDeliveryDate => 'תאריך מסירה משוער';

  @override
  String get ralColor => 'צבע RAL';

  @override
  String get editProfile => 'ערוך פרופיל';

  @override
  String get newOrder => 'הזמנה חדשה';

  @override
  String get newPO => 'הזמנת רכש חדשה';

  @override
  String get customerSavedSuccessfully => 'הלקוח נשמר בהצלחה';

  @override
  String get supplierSavedSuccessfully => 'הספק נשמר בהצלחה';

  @override
  String get saveCustomer => 'שמור לקוח';

  @override
  String get saveSupplier => 'שמור ספק';

  @override
  String get firstName => 'שם פרטי';

  @override
  String get lastName => 'שם משפחה';

  @override
  String get email => 'אימייל';

  @override
  String get description => 'תיאור';

  @override
  String get companyName => 'שם חברה';

  @override
  String get aluminumGlassSupplier => 'ספק אלומיניום וזכוכית';

  @override
  String get addCustomer => 'הוסף לקוח';

  @override
  String get editCustomer => 'ערוך לקוח';

  @override
  String get addSupplier => 'הוסף ספק';

  @override
  String get editSupplier => 'ערוך ספק';

  @override
  String get general => 'כללי';

  @override
  String get language => 'שפה';

  @override
  String get english => 'אנגלית';

  @override
  String get darkMode => 'מצב כהה';

  @override
  String get darkModeDesc => 'מעבר בין נושאים בהירים וכהים';

  @override
  String get pushNotifications => 'התראות פוש';

  @override
  String get pushNotificationsDesc => 'קבל התראות במכשיר שלך';

  @override
  String get emailSummaries => 'תקצירי אימייל';

  @override
  String get emailSummariesDesc => 'תקציר יומי של פעילות';

  @override
  String get systemData => 'מערכת ונתונים';

  @override
  String get dataSync => 'סנכרון נתונים';

  @override
  String get lastSynced => 'סונכרן לאחרונה: היום, 10:45 בבוקר';

  @override
  String get syncNow => 'סנכרן עכשיו';

  @override
  String get clearCache => 'נקה מטמון';

  @override
  String get clearCacheDesc => 'פנה שטח אחסון מקומי';

  @override
  String get saveSettings => 'שמור הגדרות';

  @override
  String get createWorkspace => 'צור סביבת עבודה';

  @override
  String get setupTenantDesc => 'הקם דייר חדש והזמן את מנהל המערכת שלו.';

  @override
  String get workspaceId => 'מזהה סביבת עבודה';

  @override
  String get adminFullName => 'שם מלא של מנהל המערכת';

  @override
  String get adminEmail => 'אימייל של מנהל המערכת';

  @override
  String get workspaceCreatedSuccessfully => 'סביבת עבודה נוצרה בהצלחה';

  @override
  String get lowStockAlerts => 'התראות מלאי נמוך';

  @override
  String get currentStock => 'מלאי נוכחי';

  @override
  String get dismiss => 'התעלם';

  @override
  String get createPO => 'צור הזמנת רכש';

  @override
  String get today => 'היום';

  @override
  String get yesterday => 'אתמול';

  @override
  String get inventoryItems => 'פריטי מלאי';

  @override
  String get stockAdjustments => 'התאמות מלאי';

  @override
  String get requestStockAdjustment => 'בקשת התאמת מלאי';

  @override
  String get adjustmentApprovalNotice =>
      'שינוי זה לא יעדכן את רמות המלאי עד שיאושר על ידי מנהל.';

  @override
  String get addRemoveDelta => 'הוספה / הפחתה (+/-)';

  @override
  String get setExactCount => 'קביעת כמות מדויקת';

  @override
  String get reasonCategory => 'קטגוריית סיבה';

  @override
  String get reasonPhysicalCount => 'ספירת מלאי פיזית';

  @override
  String get reasonDamagedScrap => 'פגום / גרוטאות';

  @override
  String get reasonReturn => 'החזרה';

  @override
  String get reasonDataCorrection => 'תיקון נתונים';

  @override
  String get reasonOther => 'אחר';

  @override
  String get auditNotes => 'הערות ביקורת';

  @override
  String get submitRequest => 'שלח בקשה';

  @override
  String get staleStockWarning => 'המלאי השתנה מאז הגשת בקשה זו.';

  @override
  String get lockedOnEditHint =>
      'השתמש בהתאמת כמות (נדרש אישור מנהל) לשינוי מלאי.';

  @override
  String get checkAll => 'סמן הכל';

  @override
  String get uncheckAll => 'בטל סימון הכל';

  @override
  String get autoFillEstWeight => 'מלא משקל משוער';

  @override
  String get referenceOrder => 'הזמנת ייחוס';

  @override
  String get relatedOrders => 'הזמנות קשורות';

  @override
  String get orderUpdatedBannerTitle => 'ההזמנה עודכנה במהלך העבודה';

  @override
  String get orderModifiedConflict =>
      'הזמנה זו שונתה על ידי משתמש אחר. טוען נתונים עדכניים.';

  @override
  String get editingActiveOrder => 'עריכת הזמנה פעילה';

  @override
  String get returnToDraft => 'החזר לטיוטה';

  @override
  String get submitForReview => 'שלח לבדיקה';

  @override
  String get topFinishBatches => 'צבעים מובילים';

  @override
  String get warehouseLocations => 'מיקומי מחסן';

  @override
  String get recentActivity => 'פעילות אחרונה';

  @override
  String get selectCountry => 'בחר מדינה';

  @override
  String get saveAndIssuePO => 'שמור והפק הזמנת רכש';
}
