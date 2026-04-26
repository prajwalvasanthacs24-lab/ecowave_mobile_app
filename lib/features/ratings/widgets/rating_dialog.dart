import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';

/// Dialog for rating a seller after purchase.
class RatingDialog extends StatefulWidget {
  final String sellerName;
  final Function(double rating, String comment) onSubmit;

  const RatingDialog({
    super.key,
    required this.sellerName,
    required this.onSubmit,
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();

  /// Show the rating dialog.
  static Future<void> show(
    BuildContext context, {
    required String sellerName,
    required Function(double rating, String comment) onSubmit,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => RatingDialog(
        sellerName: sellerName,
        onSubmit: onSubmit,
      ),
    );
  }
}

class _RatingDialogState extends State<RatingDialog> {
  double _rating = 4.0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⭐', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text('Rate ${widget.sellerName}', style: AppTextStyles.h4),
            const SizedBox(height: 4),
            Text(
              'How was your experience?',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 20),

            // Star rating
            RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemSize: 36,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (_, __) => const Icon(
                Icons.star_rounded,
                color: AppColors.warning,
              ),
              onRatingUpdate: (v) => setState(() => _rating = v),
            ),

            const SizedBox(height: 20),

            // Comment field
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Share your experience...',
                hintStyle: AppTextStyles.bodySmall,
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Submit
            CustomButton(
              text: 'Submit Review',
              onPressed: () {
                widget.onSubmit(_rating, _commentController.text.trim());
                Navigator.of(context).pop();
              },
              icon: Icons.check_rounded,
            ),

            const SizedBox(height: 8),

            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Skip'),
            ),
          ],
        ),
      ),
    );
  }
}
