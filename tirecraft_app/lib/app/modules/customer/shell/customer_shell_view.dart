import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/floating_chat_fab.dart';
import '../../../routes/app_routes.dart';
import '../../profile/profile_view.dart';
import '../cart/cart_controller.dart';
import '../catalog/catalog_view.dart';
import '../custom_order/custom_order_view.dart';
import '../orders/customer_orders_view.dart';
import 'customer_shell_controller.dart';

class CustomerShellView extends GetView<CustomerShellController> {
  const CustomerShellView({super.key});

  static const List<String> _titles = [
    'TireCraft',
    'Ajukan Jasa Custom',
    'Pesanan Saya',
    'Profil Saya',
  ];

  @override
  Widget build(BuildContext context) {
    const pages = [
      CatalogView(),
      CustomOrderView(),
      CustomerOrdersView(),
      ProfileView(),
    ];
    final cartController = Get.find<CartController>();

    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const AppLogo(size: AppSizes.logoAppBar),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _titles[controller.currentIndex.value],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h2.copyWith(fontSize: 17),
                    ),
                    Text(
                      'Kerajinan & Jasa Ban Bekas',
                      style: AppTextStyles.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Obx(() {
              final count = cartController.items.length;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    onPressed: () => Get.toNamed(Routes.cart),
                    tooltip: 'Keranjang',
                    icon: const Icon(Icons.shopping_cart_outlined),
                  ),
                  if (count > 0)
                    Positioned(
                      right: 6,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '$count',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 10,
                            color: AppColors.surface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
        body: SafeArea(
          child: IndexedStack(
            index: controller.currentIndex.value,
            children: pages,
          ),
        ),
        floatingActionButton: controller.currentIndex.value < 3
            ? FloatingChatFab(onTap: controller.openChatRooms)
            : null,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view_rounded),
              label: 'Katalog',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.handyman_outlined),
              activeIcon: Icon(Icons.handyman_rounded),
              label: 'Custom',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2_rounded),
              label: 'Pesanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
