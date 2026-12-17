import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/product_repository.dart';

/// Web `WriteReviewForm` as a bottom sheet (Figma "29 Product — reviews").
Future<void> showWriteReviewSheet(BuildContext context, int productId) =>
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _WriteReview(productId: productId),
    );

class _WriteReview extends ConsumerStatefulWidget {
  const _WriteReview({required this.productId});
  final int productId;

  @override
  ConsumerState<_WriteReview> createState() => _WriteReviewState();
}

class _WriteReviewState extends ConsumerState<_WriteReview> {
  final _comment = TextEditingController();
  int _rating = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    if (_rating == 0 || _comment.text.trim().isEmpty) {
      setState(() => _error = l.pleaseFillRequiredFields);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(productRepositoryProvider)
          .submitReview(
            widget.productId,
            rating: _rating,
            comment: _comment.text.trim(),
          );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(content: Text(l.reviewSubmittedPendingApproval)),
      );
    } catch (e) {
      final err = e is ApiException ? e.message : null;
      setState(() {
        _busy = false;
        _error = err ?? l.somethingWentWrong;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l.writeAReview, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.md),
          Text(l.yourRating, style: AppTextStyles.label),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i',
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(
                    i <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 34,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: l.yourComment,
            hint: l.commentPlaceholder,
            controller: _comment,
            maxLines: 4,
            errorText: _error,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: l.submitReview,
            loading: _busy,
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}
