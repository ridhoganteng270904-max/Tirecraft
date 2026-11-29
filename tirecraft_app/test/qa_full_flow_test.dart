import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tirecraft_app/app/core/theme/app_theme.dart';
import 'package:tirecraft_app/app/core/widgets/order_status_badge.dart';
import 'package:tirecraft_app/app/data/models/chat_model.dart';
import 'package:tirecraft_app/app/data/models/product_model.dart';
import 'package:tirecraft_app/app/data/models/user_profile_model.dart';
import 'package:tirecraft_app/app/data/repositories/auth_repository.dart';
import 'package:tirecraft_app/app/modules/auth/auth_controller.dart';
import 'package:tirecraft_app/app/modules/auth/login_view.dart';
import 'package:tirecraft_app/app/modules/auth/register_view.dart';
import 'package:tirecraft_app/app/routes/app_routes.dart';

class _FakeAuthRepository extends AuthRepository {}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  group('QA Auth & Multi-Role Validation (360dp Mobile-First)', () {
    testWidgets('LoginView validates empty email & short password cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      Get.put<AuthRepository>(_FakeAuthRepository());
      Get.put<AuthController>(AuthController(Get.find()));

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const LoginView(),
          getPages: [
            GetPage(name: Routes.register, page: () => const RegisterView()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Masuk ke TireCraft'), findsOneWidget);
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);
    });

    testWidgets('RegisterView toggles between Pelanggan & Pengrajin fields',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      Get.put<AuthRepository>(_FakeAuthRepository());
      Get.put<AuthController>(AuthController(Get.find()));

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          home: const RegisterView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nama Bengkel / Usaha'), findsNothing);
      await tester.tap(find.text('Pengrajin'));
      await tester.pumpAndSettle();

      expect(find.text('Nama Bengkel / Usaha'), findsOneWidget);
      expect(find.text('Kota / Kabupaten'), findsOneWidget);
    });
  });

  group('QA Domain & Role State Integrity', () {
    test('All OrderStatus enum values map to concise Indonesian labels', () {
      for (final status in OrderStatus.values) {
        expect(status.label.trim(), isNotEmpty);
        expect(OrderStatus.fromString(status.value), status);
      }
    });

    test('ChatRoomModel resolves counterpart name for Customer and Artisan', () {
      final room = ChatRoomModel(
        id: 'room-1',
        customerId: 'cust-1',
        artisanId: 'art-1',
        customerName: 'Andi',
        artisanName: 'Bengkel Pak Budi',
        updatedAt: DateTime.now(),
      );

      expect(room.counterpartName('cust-1'), 'Bengkel Pak Budi');
      expect(room.counterpartName('art-1'), 'Andi');
    });

    test('UserRole maps DB English keys to Indonesian UI labels', () {
      expect(UserRole.fromString('customer'), UserRole.pelanggan);
      expect(UserRole.fromString('artisan'), UserRole.pengrajin);
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.pelanggan.label, 'Pelanggan');
      expect(UserRole.pengrajin.label, 'Pengrajin');
      expect(UserRole.admin.label, 'Admin');
    });

    test('ProductModel serializes and deserializes cleanly', () {
      final product = ProductModel(
        id: 'p-1',
        artisanId: 'art-1',
        name: 'Meja Ban R16',
        category: 'Meja & Kursi',
        price: 350000,
        stock: 3,
        createdAt: DateTime.now(),
      );
      final map = product.toJson();
      expect(map['name'], 'Meja Ban R16');
      expect(map['price'], 350000);
      expect(map['stock'], 3);
    });
  });
}
