import os

base_dir = "/Users/kanaan/Desktop/alum-mobile/albar_mobile/lib"

screens = [
    ("features/auth/login_screen.dart", "LoginScreen", "Login"),
    ("features/dashboard/dashboard_screen.dart", "DashboardScreen", "Dashboard"),
    ("features/inventory/inventory_list_screen.dart", "InventoryListScreen", "Inventory"),
    ("features/sales_orders/sales_orders_screen.dart", "SalesOrdersScreen", "Sales Orders"),
    ("features/alerts/alerts_screen.dart", "AlertsScreen", "Alerts"),
    ("features/more/more_menu_screen.dart", "MoreMenuScreen", "More"),
    ("features/inventory/item_detail_screen.dart", "ItemDetailScreen", "Item Detail"),
    ("features/sales_orders/sales_order_form_screen.dart", "SalesOrderFormScreen", "Sales Order Form"),
    ("features/sales_orders/preparation_screen.dart", "PreparationScreen", "Preparation"),
    ("features/sales_orders/review_screen.dart", "ReviewScreen", "Review"),
    ("features/sales_orders/painting_screen.dart", "PaintingScreen", "Painting"),
    ("features/purchase_orders/purchase_orders_screen.dart", "PurchaseOrdersScreen", "Purchase Orders"),
    ("features/purchase_orders/purchase_order_form_screen.dart", "PurchaseOrderFormScreen", "Purchase Order Form"),
    ("features/contacts/customers_screen.dart", "CustomersScreen", "Customers"),
    ("features/contacts/suppliers_screen.dart", "SuppliersScreen", "Suppliers"),
    ("features/notifications/notifications_screen.dart", "NotificationsScreen", "Notifications"),
    ("features/settings/settings_screen.dart", "SettingsScreen", "Settings"),
    ("features/users/users_screen.dart", "UsersScreen", "Users"),
]

template = """import 'package:flutter/material.dart';
import '../../navigation/app_drawer.dart';

class {class_name} extends StatelessWidget {{
  const {class_name}({{super.key}});

  @override
  Widget build(BuildContext context) {{
    return Scaffold(
      appBar: AppBar(title: const Text('{title}')),
      drawer: const AppDrawer(),
      body: const Center(child: Text('{title}')),
    );
  }}
}}
"""

template_no_drawer = """import 'package:flutter/material.dart';

class {class_name} extends StatelessWidget {{
  const {class_name}({{super.key}});

  @override
  Widget build(BuildContext context) {{
    return Scaffold(
      appBar: AppBar(title: const Text('{title}')),
      body: const Center(child: Text('{title}')),
    );
  }}
}}
"""

for path, class_name, title in screens:
    full_path = os.path.join(base_dir, path)
    os.makedirs(os.path.dirname(full_path), exist_ok=True)
    with open(full_path, "w") as f:
        # We don't add the drawer to every screen, maybe only to specific ones or not at all if we are using bottom nav.
        # Actually, let's just use the basic template without drawer for all, except maybe we will add drawer globally if needed.
        # Bottom nav screens might not need drawer explicitly in their scaffold if they are inside AppScaffold, wait, AppScaffold doesn't provide appbar.
        f.write(template_no_drawer.format(class_name=class_name, title=title))
