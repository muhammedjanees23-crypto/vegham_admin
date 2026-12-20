class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';

  static const String shops = '/shops';
  static const String addShop = '/shops/add';
  static const String editShop = '/shops/:id/edit';
  static const String shopDetails = '/shops/:id';

  static const String products = '/products';
  static const String shopProducts = '/shops/:id/products';

  static String productsForShop(String id) => '/shops/${Uri.encodeComponent(id)}/products';
}
