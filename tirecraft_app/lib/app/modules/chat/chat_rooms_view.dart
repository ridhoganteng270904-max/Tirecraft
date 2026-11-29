import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/app_formatters.dart';
import '../../core/widgets/empty_state_widget.dart';
import 'chat_controller.dart';

class ChatRoomsView extends GetView<ChatController> {
  const ChatRoomsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Obrolan')),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: controller.loadRooms,
          child: Obx(() {
            if (controller.isLoadingRooms.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            if (controller.rooms.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Belum Ada Percakapan',
                message:
                    'Mulai obrolan dengan pengrajin dari halaman detail produk atau pesanan.',
                actionLabel: 'Muat Ulang',
                onAction: controller.loadRooms,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: controller.rooms.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, idx) {
                final room = controller.rooms[idx];
                final title = room.counterpartName(controller.currentUserId);
                return InkWell(
                  onTap: () => controller.openRoom(room),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child: Text(
                            title.isNotEmpty ? title[0].toUpperCase() : 'C',
                            style: AppTextStyles.h3.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.h3,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                room.lastMessage ?? 'Mulai percakapan...',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySecondary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          AppFormatters.timeShort(room.updatedAt),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
