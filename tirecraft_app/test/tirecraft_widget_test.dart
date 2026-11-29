import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tirecraft_app/app/core/theme/app_colors.dart';
import 'package:tirecraft_app/app/core/theme/app_spacing.dart';
import 'package:tirecraft_app/app/core/theme/app_theme.dart';
import 'package:tirecraft_app/app/core/utils/app_formatters.dart';
import 'package:tirecraft_app/app/core/utils/error_mapper.dart';
import 'package:tirecraft_app/app/core/widgets/app_button.dart';
import 'package:tirecraft_app/app/core/widgets/app_logo.dart';
import 'package:tirecraft_app/app/core/widgets/floating_chat_fab.dart';
import 'package:tirecraft_app/app/core/widgets/order_status_badge.dart';
import 'package:tirecraft_app/app/core/widgets/order_status_stepper.dart';
import 'package:tirecraft_app/app/core/widgets/product_card.dart';
import 'package:tirecraft_app/app/data/models/ai_estimate_model.dart';
import 'package:tirecraft_app/app/data/models/artisan_summary_model.dart';
import 'package:tirecraft_app/app/data/models/cart_item_model.dart';
import 'package:tirecraft_app/app/data/models/chat_model.dart';
import 'package:tirecraft_app/app/data/models/complaint_model.dart';
import 'package:tirecraft_app/app/data/models/order_model.dart';
import 'package:tirecraft_app/app/data/models/payment_record_model.dart';
import 'package:tirecraft_app/app/data/models/product_model.dart';
import 'package:tirecraft_app/app/data/models/review_model.dart';
import 'package:tirecraft_app/app/data/models/user_profile_model.dart';

void main() {
  group('Model, ErrorMapper & Formatter Unit Tests', () {
    test('AppFormatters formats Rupiah and clean dimensions without bullet/symbols', () {
      expect(AppFormatters.rupiah(350000), contains('350.000'));
      final dims = AppFormatters.dimensions(diameterCm: 70, heightCm: 45);
      expect(dims, 'Diameter 70 cm, Tinggi 45 cm');
      expect(dims, isNot(contains('•')));
      expect(dims, isNot(contains('Ø')));
      expect(AppFormatters.dimensions(), '-');
    });

    test('ErrorMapper translates technical exceptions to friendly Indonesian',
        () {
      expect(
        ErrorMapper.parse(const AuthException('Invalid login credentials')),
        'Email atau kata sandi salah.',
      );
      expect(
        ErrorMapper.parse(const PostgrestException(message: 'dup', code: '23505')),
        'Data sudah ada sebelumnya.',
      );
      expect(
        ErrorMapper.parse(TimeoutException('timeout')),
        'Waktu koneksi habis. Periksa jaringan internet Anda.',
      );
      expect(
        ErrorMapper.parse(
          const FunctionException(status: 0, details: 'ClientFailed to fetch'),
        ),
        'Layanan estimasi AI belum tersedia saat ini. Silakan konsultasi via Chat.',
      );
      expect(
        ErrorMapper.parse(Exception('SocketException: Failed host lookup')),
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    });

    test('UserProfileModel parses role and displayArtisanName', () {
      final profile = UserProfileModel.fromJson({
        'id': 'u-1',
        'full_name': 'Budi Santoso',
        'role': 'artisan',
        'workshop_name': 'Bengkel Pak Budi',
        'is_active': true,
        'is_verified': true,
      });
      expect(profile.role, UserRole.pengrajin);
      expect(profile.displayArtisanName, 'Bengkel Pak Budi');
      expect(profile.isVerified, isTrue);
    });

    test('ProductModel parses multi-photo gallery, discount, production origin, and variations',
        () {
      final product = ProductModel.fromJson({
        'id': 'p-9',
        'artisan_id': 'a-1',
        'name': 'Meja Kopi Ban',
        'category': 'Meja & Kursi',
        'price': 350000,
        'original_price': 420000,
        'stock': 4,
        'media_urls': ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
        'production_city': 'Kota Tegal',
        'materials': 'Ban SUV R16, Kaca Tempered',
        'rating_avg': 4.8,
        'review_count': 6,
        'fulfillment_type': 'made_to_order',
        'processing_days': 5,
        'is_customizable': true,
        'variations': [
          {'label': 'Diameter 60 cm', 'price_delta': 0},
          {'label': 'Diameter 80 cm + Kaca', 'price_delta': 75000},
        ],
      });
      expect(product.hasDiscount, isTrue);
      expect(product.discountPercent, 17);
      expect(product.galleryImages.length, 2);
      expect(product.displayCity, 'Kota Tegal');
      expect(product.ratingAvg, 4.8);
      expect(product.reviewCount, 6);
      expect(product.fulfillmentType, FulfillmentType.madeToOrder);
      expect(product.isCustomizable, isTrue);
      expect(product.variations.last.priceDelta, 75000);
    });

    test('PaymentRecordModel parses payment method and confirmation status', () {
      final payment = PaymentRecordModel.fromJson({
        'id': 'pay-1',
        'order_id': 'ord-1',
        'customer_id': 'c-1',
        'artisan_id': 'a-1',
        'amount': 350000,
        'payment_method': 'e_wallet',
        'status': 'confirmed',
        'orders': {'receipt_code': 'TC-261127-1234'},
      });
      expect(payment.paymentMethod, PaymentMethodType.eWallet);
      expect(payment.status, PaymentRecordStatus.confirmed);
      expect(payment.receiptCode, 'TC-261127-1234');
    });

    test('CartItemModel calculates unitPrice and subtotal with variation delta',
        () {
      final cartItem = CartItemModel.fromJson({
        'id': 'ci-1',
        'user_id': 'u-1',
        'product_id': 'p-1',
        'artisan_id': 'a-1',
        'quantity': 2,
        'selected_variation': 'Diameter 80 cm',
        'price_delta': 50000,
        'products': {
          'name': 'Meja Kopi Ban',
          'price': 300000,
          'stock': 5,
        },
        'profiles': {
          'workshop_name': 'Bengkel Pak Budi',
          'full_name': 'Budi',
        },
      });
      expect(cartItem.unitPrice, 350000);
      expect(cartItem.subtotal, 700000);
      expect(cartItem.artisanName, 'Bengkel Pak Budi');
    });

    test('CustomOfferPayload, ReviewModel, and ComplaintModel parse JSON', () {
      final offer = CustomOfferPayload.fromJson({
        'item_name': 'Kursi Teras Set',
        'diameter_cm': 65,
        'height_cm': 45,
        'estimated_days': 6,
        'price': 480000,
        'status': 'pending',
      });
      expect(offer.itemName, 'Kursi Teras Set');
      expect(offer.price, 480000);
      expect(offer.toJson(overrideStatus: 'accepted')['status'], 'accepted');

      final review = ReviewModel.fromJson({
        'id': 'rev-1',
        'order_id': 'ord-1',
        'customer_id': 'c-1',
        'artisan_id': 'a-1',
        'rating': 5,
        'comment': 'Rapi dan kokoh',
        'artisan_reply': 'Terima kasih!',
        'profiles': {'full_name': 'Siti'},
      });
      expect(review.rating, 5);
      expect(review.customerName, 'Siti');

      final complaint = ComplaintModel.fromJson({
        'id': 'cmp-1',
        'order_id': 'ord-1',
        'reporter_id': 'c-1',
        'artisan_id': 'a-1',
        'reason': 'Ada goresan kecil',
        'status': 'escalated_to_admin',
      });
      expect(complaint.status, ComplaintStatus.escalatedToAdmin);
    });

    test('OrderModel parses custom request and OrderStatus SSOT', () {
      final order = OrderModel.fromJson({
        'id': 'o-1',
        'customer_id': 'c-1',
        'artisan_id': 'a-1',
        'order_type': 'custom',
        'quantity': 1,
        'total_price': 375000,
        'status': 'waiting_payment',
        'shipping_address': 'Kota Tegal',
        'custom_requests': {
          'id': 'cr-1',
          'order_id': 'o-1',
          'item_name': 'Meja Kopi Ban',
          'diameter_cm': 70,
          'height_cm': 45,
        },
      });
      expect(order.orderType, OrderType.custom);
      expect(order.status, OrderStatus.waitingPayment);
      expect(order.displayTitle, 'Custom: Meja Kopi Ban');
    });

    test('AiEstimateModel parses JSON response cleanly', () {
      final est = AiEstimateModel.fromJson({
        'recommended_tire_type': 'Ban SUV R16',
        'supporting_materials': ['Kaca 6mm', 'Tali Rami'],
        'estimated_price_range': 'Rp 300.000 - Rp 450.000',
        'estimated_days': '4 - 6 hari kerja',
        'artisan_brief': 'Meja kopi ban R16 diameter 70 cm.',
      });
      expect(est.supportingMaterials.length, 2);
      expect(est.toFormattedSummary(), contains('Ban SUV R16'));
    });
  });

  group('SSOT Android Phone (360dp) & Tablet (601dp) Widget Tests', () {
    testWidgets('OrderStatusBadge renders unified label', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: OrderStatusBadge(status: OrderStatus.inProgress),
          ),
        ),
      );
      expect(find.text('Sedang Dikerjakan'), findsOneWidget);
    });

    testWidgets('OrderStatusStepper renders active and cancelled states',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Column(
              children: [
                OrderStatusStepper(status: OrderStatus.inProgress),
                OrderStatusStepper(status: OrderStatus.cancelled),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Proses'), findsOneWidget);
      expect(find.text('Dikirim'), findsOneWidget);
      expect(find.text('Pesanan ini telah dibatalkan.'), findsOneWidget);
    });

    testWidgets('AppButton enforces min 48dp height & loading state',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppButton(
              label: 'Kirim',
              isLoading: true,
              onPressed: () {},
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(AppButton));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('ProductCard with discount & favorite renders cleanly on 360dp',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      var favTapped = false;
      final product = ProductModel(
        id: 'p-1',
        artisanId: 'a-1',
        name: 'Meja Kopi Ban Bekas Kaca Tempered Minimalis',
        category: 'Meja & Kursi',
        price: 350000,
        originalPrice: 420000,
        stock: 3,
        productionCity: 'Kota Tegal',
        ratingAvg: 4.9,
        reviewCount: 4,
        fulfillmentType: FulfillmentType.madeToOrder,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              gridDelegate: AppSizes.productGridDelegate,
              itemCount: 2,
              itemBuilder: (_, __) => ProductCard(
                product: product,
                isFavorited: true,
                onToggleFavorite: () => favTapped = true,
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.text('Stok 3'), findsNWidgets(2));
      expect(find.text('Diskon 17%'), findsNWidgets(2));
      await tester.tap(find.byIcon(Icons.favorite_rounded).first);
      expect(favTapped, isTrue);
    });

    testWidgets(
        'Responsive ProductGrid renders 3 compact columns without white gap on 601dp Tablet',
        (tester) async {
      tester.view.physicalSize = const Size(601, 1006);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final items = List.generate(
        3,
        (i) => ProductModel(
          id: 'p-$i',
          artisanId: 'a-1',
          name: 'Produk Kerajinan Ban $i',
          category: 'Pot Bunga',
          price: 65000,
          stock: 8,
          productionCity: 'Bandung',
          createdAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              gridDelegate: AppSizes.productGridDelegate,
              itemCount: items.length,
              itemBuilder: (_, idx) => ProductCard(
                product: items[idx],
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      final rect0 = tester.getRect(find.byType(ProductCard).at(0));
      final rect2 = tester.getRect(find.byType(ProductCard).at(2));
      // All 3 cards sit on the same first row at 601dp tablet width, with exact 294dp height!
      expect(rect0.top, equals(rect2.top));
      expect(rect0.height, equals(AppSizes.productCardHeight));
    });

    testWidgets('FloatingChatFab shows unread badge when count > 0',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            floatingActionButton: FloatingChatFab(
              unreadCount: 3,
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
      expect(AppColors.accent.toARGB32(), isNonZero);
    });

    testWidgets('AppLogo renders asset image at SSOT sizes without overflow',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Column(
              children: [
                AppLogo(size: AppSizes.logoSplash),
                AppLogo(size: AppSizes.logoAuth),
                AppLogo(size: AppSizes.logoAppBar),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(AppLogo), findsNWidgets(3));
      expect(find.byType(Image), findsNWidgets(3));
      expect(tester.getSize(find.byType(AppLogo).at(0)),
          const Size(AppSizes.logoSplash, AppSizes.logoSplash));
      expect(tester.getSize(find.byType(AppLogo).at(2)),
          const Size(AppSizes.logoAppBar, AppSizes.logoAppBar));
    });

    testWidgets(
        'OrderModel & OrderStatusStepper support 5-stage shipping tracking cleanly',
        (tester) async {
      final order = OrderModel.fromJson({
        'id': 'ord-ship-1',
        'receipt_code': 'TC-261129-SHIP',
        'customer_id': 'c-1',
        'artisan_id': 'a-1',
        'order_type': 'product',
        'quantity': 1,
        'total_price': 350000,
        'status': 'shipped',
        'shipping_address': 'Jl. Pemuda No. 5, Kota Tegal',
        'courier_name': 'JNE Cargo',
        'tracking_number': 'JNE-TC-998877',
        'shipping_notes': 'Packing kayu aman',
        'shipped_at': '2026-11-29T05:00:00Z',
      });
      expect(order.status, OrderStatus.shipped);
      expect(order.status.label, 'Dikirim');
      expect(order.hasShippingInfo, isTrue);
      expect(order.courierName, 'JNE Cargo');
      expect(order.trackingNumber, 'JNE-TC-998877');

      final summary = ArtisanSummaryModel(
        profile: UserProfileModel.fromJson({
          'id': 'a-1',
          'full_name': 'Budi Santoso',
          'role': 'artisan',
          'workshop_name': 'Bengkel Pak Budi',
          'workshop_city': 'Kota Tegal',
          'is_verified': true,
        }),
        minServicePrice: 150000,
        ratingAvg: 4.9,
        reviewCount: 5,
      );
      expect(summary.displayName, 'Bengkel Pak Budi');
      expect(summary.city, 'Kota Tegal');
      expect(summary.minServicePrice, 150000);

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: OrderStatusStepper(status: OrderStatus.shipped),
            ),
          ),
        ),
      );
      expect(find.text('Dipesan'), findsOneWidget);
      expect(find.text('Bayar'), findsOneWidget);
      expect(find.text('Proses'), findsOneWidget);
      expect(find.text('Dikirim'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
    });

    testWidgets(
        'SSOT ChoiceChip uses white text on selected state and dark text when unselected',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Row(
              children: [
                ChoiceChip(
                  label: const Text('Dipilih'),
                  selected: true,
                  onSelected: (_) {},
                ),
                ChoiceChip(
                  label: const Text('Normal'),
                  selected: false,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      final selectedStyle = tester
          .widget<DefaultTextStyle>(
            find
                .ancestor(
                  of: find.text('Dipilih'),
                  matching: find.byType(DefaultTextStyle),
                )
                .first,
          )
          .style;
      final normalStyle = tester
          .widget<DefaultTextStyle>(
            find
                .ancestor(
                  of: find.text('Normal'),
                  matching: find.byType(DefaultTextStyle),
                )
                .first,
          )
          .style;

      expect(selectedStyle.color, equals(AppColors.surface));
      expect(normalStyle.color, equals(AppColors.textPrimary));
    });
  });
}
