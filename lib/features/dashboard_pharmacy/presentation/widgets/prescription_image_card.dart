import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'full_screen_image_viewer.dart';

/// صورة الروشتة — الضغط عليها بيفتح عارض بزووم (pinch-to-zoom).
/// لو مفيش صورة، الكارت مش بيظهر خالص.
class PrescriptionImageCard extends StatelessWidget {
  final String? imageUrl;

  const PrescriptionImageCard({super.key, required this.imageUrl});

  bool get _hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!_hasImage) return const SizedBox.shrink();

    return Semantics(
      button: true,
      label: 'صورة الروشتة، اضغط للتكبير',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: GestureDetector(
          onTap: () => _openFullScreen(context),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, progress) => progress == null
                      ? child
                      : Container(
                          color: AppColors.primaryBg,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.primaryBg,
                    child: const Center(
                      child: Text(
                        'تعذر تحميل الصورة',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_in_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'اضغط للتكبير',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openFullScreen(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (_, __, ___) => FullScreenImageViewer(imageUrl: imageUrl!),
      ),
    );
  }
}
