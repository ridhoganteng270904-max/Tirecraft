import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/error_mapper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/complaint_model.dart';
import '../../../data/models/review_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/complaint_repository.dart';
import '../../../data/repositories/review_repository.dart';

class ArtisanFeedbackController extends GetxController {
  final ReviewRepository _reviewRepo;
  final ComplaintRepository _complaintRepo;
  final AuthRepository _authRepo;

  ArtisanFeedbackController(
    this._reviewRepo,
    this._complaintRepo,
    this._authRepo,
  );

  final reviews = <ReviewModel>[].obs;
  final complaints = <ComplaintModel>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    final user = _authRepo.currentUser;
    if (user == null) return;
    isLoading.value = true;
    try {
      final res = await Future.wait([
        _reviewRepo.fetchArtisanReviews(user.id),
        _complaintRepo.fetchArtisanComplaints(user.id),
      ]);
      reviews.value = res[0] as List<ReviewModel>;
      complaints.value = res[1] as List<ComplaintModel>;
    } catch (e) {
      AppSnackbar.error(ErrorMapper.parse(e));
    } finally {
      isLoading.value = false;
    }
  }

  void promptReplyReview(ReviewModel review) {
    final ctrl = TextEditingController(text: review.artisanReply ?? '');
    AppDialog.sheet(
      title: 'Balas Ulasan Pembeli',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Balasan Bengkel',
            controller: ctrl,
            hint: 'Tulis balasan sopan untuk pembeli',
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Kirim Balasan',
            variant: AppButtonVariant.accent,
            onPressed: () async {
              Get.back();
              try {
                await _reviewRepo.replyReview(
                  reviewId: review.id,
                  replyText: ctrl.text,
                );
                AppSnackbar.success('Balasan terkirim.');
                await loadAll();
              } catch (e) {
                AppSnackbar.error(ErrorMapper.parse(e));
              }
            },
          ),
        ],
      ),
    );
  }

  void promptRespondComplaint(ComplaintModel complaint) {
    final ctrl = TextEditingController(text: complaint.artisanNote ?? '');
    AppDialog.sheet(
      title: 'Tanggapi Kendala',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Tanggapan / Solusi Pengrajin',
            controller: ctrl,
            hint: 'Jelaskan solusi atau tindak lanjut kendala',
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Kirim Tanggapan',
            variant: AppButtonVariant.accent,
            onPressed: () async {
              Get.back();
              try {
                await _complaintRepo.respondAsArtisan(
                  complaintId: complaint.id,
                  note: ctrl.text,
                );
                AppSnackbar.success('Tanggapan terkirim.');
                await loadAll();
              } catch (e) {
                AppSnackbar.error(ErrorMapper.parse(e));
              }
            },
          ),
        ],
      ),
    );
  }
}
