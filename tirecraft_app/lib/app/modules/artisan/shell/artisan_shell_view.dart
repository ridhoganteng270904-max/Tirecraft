import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/floating_chat_fab.dart';
import '../../profile/profile_view.dart';
import '../orders/artisan_orders_view.dart';
import '../products/artisan_products_view.dart';
import '../services/artisan_services_view.dart';
import 'artisan_shell_controller.dart';

class ArtisanShellView extends GetView<ArtisanShellController> {
  const ArtisanShellView({super.key});

  static const List<String> _titles = [
    'Pesanan Masuk',
    'Produk Saya',
    'Layanan Jasa',
    'Profil Bengkel',
  ];

  @override
  Widget build(BuildContext context) {
    const pages = [
      ArtisanOrdersView(),
      ArtisanProductsView(),
      ArtisanServicesView(),
      ProfileView(),
    ];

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
                      'Panel Pengrajin TireCraft',
                      style: AppTextStyles.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long_rounded),
              label: 'Pesanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2_rounded),
              label: 'Produk',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.handyman_outlined),
              activeIcon: Icon(Icons.handyman_rounded),
              label: 'Layanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
