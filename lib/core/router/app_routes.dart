/// Centralized route paths and URL builders so no raw route strings are duplicated.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String setupPassword = '/setup-password';
  static const String accessDenied = '/access-denied';

  // Primary shell tabs
  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String orders = '/orders';
  static const String alerts = '/alerts';
  static const String more = '/more';

  // Super Admin
  static const String tenants = '/tenants';
  static String tenantDetail(String id) => '/tenants/$id';
  static const String tenantCreate = '/tenants/create';

  // Inventory sub-routes
  static const String inventoryNew = '/inventory/new';
  static const String inventoryEdit = '/inventory/edit';
  static String inventoryDetail(String id) => '/inventory/$id';

  // Orders sub-routes
  static String salesOrdersList() => '$orders?tab=sales';
  static String purchaseOrdersList() => '$orders?tab=purchase';

  static String salesOrderNew({String? customerId}) =>
      customerId != null ? '/orders/sales/form?customerId=$customerId' : '/orders/sales/form';
  static String salesOrderEdit(String id) => '/orders/sales/form?id=$id';
  static String salesOrderDetail(String id) => '/orders/sales/$id';
  static String salesOrderPreparation(String id) => '/orders/sales/$id/preparation';
  static String salesOrderReview(String id) => '/orders/sales/$id/review';
  static String salesOrderPainting(String id) => '/orders/sales/$id/painting';

  static String purchaseOrderNew({
    String? itemId,
    String? supplierId,
    String? fromAlerts,
  }) {
    final q = <String, String>{
      if (itemId != null && itemId.isNotEmpty) 'itemId': itemId,
      if (supplierId != null && supplierId.isNotEmpty) 'supplierId': supplierId,
      if (fromAlerts != null && fromAlerts.isNotEmpty) 'fromAlerts': fromAlerts,
    };
    return Uri(path: '/orders/purchase/form', queryParameters: q.isEmpty ? null : q).toString();
  }

  static String purchaseOrderEdit(String id) => '/orders/purchase/form?id=$id';
  static String purchaseOrderDetail(String id) => '/orders/purchase/$id';

  // Lookups (Master Data)
  static const String lookups = '/lookups';
  static String lookupTable(String table) => '/lookups/$table';

  // Contacts & Administration
  static const String customers = '/customers';
  static String customerForm({String? id}) =>
      id != null ? '/customers/form?id=$id' : '/customers/form';
  static const String suppliers = '/suppliers';
  static String supplierForm({String? id}) =>
      id != null ? '/suppliers/form?id=$id' : '/suppliers/form';
  static const String notifications = '/notifications';
  static const String users = '/users';
  static String userForm({String? id}) => id != null ? '/users/form?id=$id' : '/users/form';
  static const String roles = '/roles';
  static String settings({String? tab}) =>
      tab != null ? '/settings?tab=$tab' : '/settings';
}
