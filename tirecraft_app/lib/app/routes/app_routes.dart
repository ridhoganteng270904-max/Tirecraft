abstract class Routes {
  Routes._();

  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const profile = '/profile';

  // Pelanggan
  static const customerShell = '/customer';
  static const productDetail = '/customer/product-detail';
  static const shopfront = '/customer/shopfront';
  static const cart = '/customer/cart';
  static const checkout = '/customer/checkout';
  static const orderDetail = '/customer/order-detail';
  static const favorites = '/customer/favorites';
  static const helpTerms = '/help-terms';

  // Pengrajin
  static const artisanShell = '/artisan';
  static const artisanProductForm = '/artisan/product-form';
  static const artisanFeedback = '/artisan/feedback';

  // Admin
  static const adminShell = '/admin';

  // Chat (Floating & Kontekstual)
  static const chatRooms = '/chat/rooms';
  static const chatDetail = '/chat/detail';
}
