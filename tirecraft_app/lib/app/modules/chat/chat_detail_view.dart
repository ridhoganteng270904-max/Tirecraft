import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/models/chat_model.dart';
import 'chat_controller.dart';

class ChatDetailView extends GetView<ChatController> {
  const ChatDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final room = Get.arguments as ChatRoomModel;
    final title = room.counterpartName(controller.currentUserId);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Obx(() {
            if (!controller.isArtisan) return const SizedBox.shrink();
            return TextButton.icon(
              onPressed: () => _openOfferSheet(room.id),
              icon: const Icon(
                Icons.receipt_long_outlined,
                size: 18,
                color: AppColors.accent,
              ),
              label: Text(
                'Penawaran',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (room.orderId != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                color: AppColors.surfaceSubtle,
                child: Text(
                  'Terkait Pesanan #${room.orderId!.substring(0, 6).toUpperCase()}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            Expanded(
              child: StreamBuilder<List<ChatMessageModel>>(
                stream: controller.streamRoomMessages(room.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    );
                  }
                  final messages = snapshot.data ?? [];
                  if (messages.isEmpty) {
                    return Center(
                      child: Text(
                        'Belum ada pesan. Mulai obrolan sekarang.',
                        style: AppTextStyles.bodySecondary,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: messages.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (_, idx) {
                      final msg = messages[idx];
                      final isMe = msg.senderId == controller.currentUserId;

                      if (msg.messageType == ChatMessageType.customOffer &&
                          msg.offerPayload != null) {
                        return _CustomOfferCard(
                          room: room,
                          message: msg,
                          offer: msg.offerPayload!,
                          isMe: isMe,
                          controller: controller,
                        );
                      }

                      return Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78,
                          ),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: isMe ? AppColors.primary : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: isMe
                                ? null
                                : Border.all(color: AppColors.border, width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                msg.messageText,
                                style: AppTextStyles.body.copyWith(
                                  color: isMe
                                      ? AppColors.surface
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.timeShort(msg.createdAt),
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 10,
                                  color: isMe
                                      ? AppColors.surface.withValues(alpha: 0.7)
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Obx(() {
              if (!controller.isArtisan) return const SizedBox.shrink();
              return SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 4,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: ChatController.artisanQuickReplies.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (_, idx) {
                    final qr = ChatController.artisanQuickReplies[idx];
                    return ActionChip(
                      label: Text(qr, style: AppTextStyles.caption),
                      backgroundColor: AppColors.surface,
                      onPressed: () =>
                          controller.sendMessage(room.id, overrideText: qr),
                    );
                  },
                ),
              );
            }),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.messageCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => controller.sendMessage(room.id),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan...',
                        filled: true,
                        fillColor: AppColors.bgPrimary,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    height: AppSpacing.minTouchTarget,
                    width: AppSpacing.minTouchTarget,
                    child: ElevatedButton(
                      onPressed: () => controller.sendMessage(room.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.surface,
                        padding: EdgeInsets.zero,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                      child: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openOfferSheet(String roomId) {
    final itemCtrl = TextEditingController();
    final diaCtrl = TextEditingController();
    final lenCtrl = TextEditingController();
    final heightCtrl = TextEditingController();
    final daysCtrl = TextEditingController(text: '5');
    final priceCtrl = TextEditingController();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Buat Penawaran Custom', style: AppTextStyles.h2),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Nama Barang Custom',
                controller: itemCtrl,
                hint: 'Contoh: Meja Kopi Ban R16',
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Diameter',
                      controller: diaCtrl,
                      suffixText: 'cm',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(
                      label: 'Panjang',
                      controller: lenCtrl,
                      suffixText: 'cm',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(
                      label: 'Tinggi',
                      controller: heightCtrl,
                      suffixText: 'cm',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Estimasi (Hari)',
                      controller: daysCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(
                      label: 'Harga Final (Rp)',
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Obx(
                () => AppButton(
                  label: 'Kirim Penawaran ke Chat',
                  variant: AppButtonVariant.accent,
                  isLoading: controller.isProcessingOffer.value,
                  onPressed: () {
                    final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                    if (itemCtrl.text.trim().isEmpty || price <= 0) {
                      AppSnackbar.error('Isi nama barang dan harga final.');
                      return;
                    }
                    controller.sendCustomOffer(
                      roomId: roomId,
                      offer: CustomOfferPayload(
                        itemName: itemCtrl.text.trim(),
                        diameterCm: double.tryParse(diaCtrl.text),
                        lengthCm: double.tryParse(lenCtrl.text),
                        heightCm: double.tryParse(heightCtrl.text),
                        estimatedDays: int.tryParse(daysCtrl.text) ?? 5,
                        price: price,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _CustomOfferCard extends StatelessWidget {
  final ChatRoomModel room;
  final ChatMessageModel message;
  final CustomOfferPayload offer;
  final bool isMe;
  final ChatController controller;

  const _CustomOfferCard({
    required this.room,
    required this.message,
    required this.offer,
    required this.isMe,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isAccepted = offer.status == 'accepted';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isAccepted ? AppColors.success : AppColors.accent,
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PENAWARAN CUSTOM',
                style: AppTextStyles.caption.copyWith(
                  color: isAccepted ? AppColors.success : AppColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                isAccepted ? 'Disetujui' : 'Menunggu',
                style: AppTextStyles.caption.copyWith(
                  color: isAccepted ? AppColors.success : AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(offer.itemName, style: AppTextStyles.h3),
          Text(
            '${AppFormatters.dimensions(diameterCm: offer.diameterCm, lengthCm: offer.lengthCm, heightCm: offer.heightCm)}, Estimasi ${offer.estimatedDays} hari',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppFormatters.rupiah(offer.price),
            style: AppTextStyles.h2.copyWith(color: AppColors.accent),
          ),
          if (!isAccepted && !controller.isArtisan && !isMe) ...[
            const SizedBox(height: AppSpacing.md),
            Obx(
              () => AppButton(
                label: 'Setujui & Bayar',
                variant: AppButtonVariant.accent,
                isLoading: controller.isProcessingOffer.value,
                onPressed: () => controller.acceptOffer(
                  room: room,
                  message: message,
                  offer: offer,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
