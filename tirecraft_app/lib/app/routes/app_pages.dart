import 'package:get/get.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/cart_repository.dart';
import '../data/repositories/chat_repository.dart';
import '../data/repositories/complaint_repository.dart';
import '../data/repositories/favorite_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/payment_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/review_repository.dart';
import '../data/repositories/service_repository.dart';
import '../modules/admin/admin_binding.dart';
import '../modules/admin/admin_dashboard_view.dart';
import '../modules/artisan/feedback/artisan_feedback_controller.dart';
import '../modules/artisan/feedback/artisan_feedback_view.dart';
import '../modules/artisan/products/artisan_product_form_view.dart';
import '../modules/artisan/shell/artisan_shell_binding.dart';
import '../modules/artisan/shell/artisan_shell_view.dart';
import '../modules/auth/auth_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/register_view.dart';
import '../modules/chat/chat_binding.dart';
import '../modules/chat/chat_detail_view.dart';
import '../modules/chat/chat_rooms_view.dart';
import '../modules/customer/cart/cart_controller.dart';
import '../modules/customer/cart/cart_view.dart';
import '../modules/customer/catalog/checkout_view.dart';
import '../modules/customer/catalog/product_detail_view.dart';
import '../modules/customer/favorites/favorites_controller.dart';
import '../modules/customer/favorites/favorites_view.dart';
import '../modules/customer/orders/customer_orders_controller.dart';
import '../modules/customer/orders/order_detail_view.dart';
import '../modules/customer/shell/customer_shell_binding.dart';
import '../modules/customer/shell/customer_shell_view.dart';
import '../modules/customer/shopfront/shopfront_controller.dart';
import '../modules/customer/shopfront/shopfront_view.dart';
import '../modules/profile/help_terms_view.dart';
import '../modules/splash/splash_binding.dart';
import '../modules/splash/splash_view.dart';
import 'app_routes.dart';

void _ensureRepo<T>(T Function() builder) {
  if (!Get.isRegistered<T>()) {
    Get.lazyPut<T>(builder, fenix: true);
  }
}

class AppPages {
  AppPages._();

  static const initial = Routes.splash;

  static final routes = <GetPage>[
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.customerShell,
      page: () => const CustomerShellView(),
      binding: CustomerShellBinding(),
    ),
    GetPage(
      name: Routes.productDetail,
      page: () => const ProductDetailView(),
    ),
    GetPage(
      name: Routes.shopfront,
      page: () => const ShopfrontView(),
      binding: BindingsBuilder(() {
        _ensureRepo(() => AuthRepository());
        _ensureRepo(() => ProductRepository());
        _ensureRepo(() => ServiceRepository());
        _ensureRepo(() => ReviewRepository());
        _ensureRepo(() => FavoriteRepository());
        _ensureRepo(() => ChatRepository());
        Get.lazyPut<ShopfrontController>(
          () => ShopfrontController(
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find(),
          ),
        );
      }),
    ),
    GetPage(
      name: Routes.cart,
      page: () => const CartView(),
      binding: BindingsBuilder(() {
        _ensureRepo(() => CartRepository());
        _ensureRepo(() => OrderRepository());
        _ensureRepo(() => AuthRepository());
        if (!Get.isRegistered<CartController>()) {
          Get.lazyPut<CartController>(
            () => CartController(Get.find(), Get.find(), Get.find()),
            fenix: true,
          );
        }
      }),
    ),
    GetPage(
      name: Routes.favorites,
      page: () => const FavoritesView(),
      binding: BindingsBuilder(() {
        _ensureRepo(() => FavoriteRepository());
        _ensureRepo(() => AuthRepository());
        Get.lazyPut<FavoritesController>(
          () => FavoritesController(Get.find(), Get.find()),
        );
      }),
    ),
    GetPage(
      name: Routes.checkout,
      page: () => const CheckoutView(),
    ),
    GetPage(
      name: Routes.orderDetail,
      page: () => const OrderDetailView(),
      binding: BindingsBuilder(() {
        _ensureRepo(() => OrderRepository());
        _ensureRepo(() => AuthRepository());
        _ensureRepo(() => ChatRepository());
        _ensureRepo(() => ReviewRepository());
        _ensureRepo(() => ComplaintRepository());
        _ensureRepo(() => PaymentRepository());
        if (!Get.isRegistered<CustomerOrdersController>()) {
          Get.lazyPut<CustomerOrdersController>(
            () => CustomerOrdersController(
              Get.find(),
              Get.find(),
              Get.find(),
              Get.find(),
              Get.find(),
              Get.find(),
            ),
            fenix: true,
          );
        }
      }),
    ),
    GetPage(
      name: Routes.helpTerms,
      page: () => const HelpTermsView(),
    ),
    GetPage(
      name: Routes.artisanShell,
      page: () => const ArtisanShellView(),
      binding: ArtisanShellBinding(),
    ),
    GetPage(
      name: Routes.artisanProductForm,
      page: () => const ArtisanProductFormView(),
    ),
    GetPage(
      name: Routes.artisanFeedback,
      page: () => const ArtisanFeedbackView(),
      binding: BindingsBuilder(() {
        _ensureRepo(() => ReviewRepository());
        _ensureRepo(() => ComplaintRepository());
        _ensureRepo(() => AuthRepository());
        Get.lazyPut<ArtisanFeedbackController>(
          () => ArtisanFeedbackController(
            Get.find(),
            Get.find(),
            Get.find(),
          ),
        );
      }),
    ),
    GetPage(
      name: Routes.adminShell,
      page: () => const AdminDashboardView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: Routes.chatRooms,
      page: () => const ChatRoomsView(),
      binding: ChatBinding(),
    ),
    GetPage(
      name: Routes.chatDetail,
      page: () => const ChatDetailView(),
      binding: ChatBinding(),
    ),
  ];
}
