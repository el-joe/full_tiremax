import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/product_repository.dart';

const _imageTypes = ['jpg', 'jpeg', 'png', 'webp'];
const _videoTypes = ['mp4', 'webm'];

/// True when [path] is a file the review form accepts for [kind].
bool reviewFileOk(String kind, String? path) {
  final ext = (path ?? '').split('.').last.toLowerCase();
  return (kind == 'video' ? _videoTypes : _imageTypes).contains(ext);
}

/// "أضف تجربة" sheet (web `Reviews.tsx` `AddForm`): a written review, or a
/// chat screenshot / photo / video. [label] is the "name · size" line.
Future<void> showWriteReviewSheet(
  BuildContext context,
  int productId, {
  String? label,
  String startKind = 'text',
}) => showTmSheet<void>(
  context,
  title: context.l10n.tmProductRvAddTitle,
  child: _AddForm(productId: productId, label: label, startKind: startKind),
);

class _AddForm extends ConsumerStatefulWidget {
  const _AddForm({
    required this.productId,
    this.label,
    this.startKind = 'text',
  });
  final int productId;
  final String? label;
  final String startKind;

  @override
  ConsumerState<_AddForm> createState() => _AddFormState();
}

class _AddFormState extends ConsumerState<_AddForm> {
  final _comment = TextEditingController();
  late String _kind = widget.startKind;
  int _rating = 5;
  String? _file;
  bool _busy = false;
  String _error = '';

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picker = ImagePicker();
    final f = _kind == 'video'
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);
    if (f != null && mounted) setState(() => _file = f.path);
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final text = _kind == 'text';
    if (text && _comment.text.trim().isEmpty) {
      return setState(() => _error = l.tmProductRvNeedBody);
    }
    if (!text && !reviewFileOk(_kind, _file)) {
      return setState(() => _error = l.tmProductRvBadFile);
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    final repo = ref.read(productRepositoryProvider);
    try {
      final order = await repo.findReviewableOrder(widget.productId);
      if (order == null) {
        _error = l.tmProductRvNotBought;
      } else {
        await repo.submitExperience(
          widget.productId,
          orderId: order,
          rating: _rating,
          kind: _kind,
          comment: text ? _comment.text.trim() : '',
          mediaPath: text ? null : _file,
        );
        ref.invalidate(productExperiencesProvider);
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(SnackBar(content: Text(l.tmProductRvSent)));
        return;
      }
    } catch (e) {
      final err = e is DioException ? e.error : e;
      _error = err is ApiException ? err.message : l.tmProductRvFailed;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const small = TextStyle(
      fontSize: 14,
      color: Color(0xFF575757),
      height: 1.6,
    );
    final kinds = {
      'text': l.tmProductRvKindsText,
      'chat': l.tmProductRvKindsChat,
      'photo': l.tmProductRvKindsPhoto,
      'video': l.tmProductRvKindsVideo,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.label != null) ...[
            Text(widget.label!, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 14),
          ],
          WebDropdown<String>(
            label: l.tmProductRvKind,
            placeholder: '',
            value: _kind,
            items: [
              for (final e in kinds.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() {
              _kind = v ?? _kind;
              _file = null;
            }),
          ),
          const SizedBox(height: 14),
          WebDropdown<int>(
            label: l.tmProductRvRating,
            placeholder: '',
            value: _rating,
            items: [
              for (var n = 5; n >= 1; n--)
                DropdownMenuItem(value: n, child: Text(l.tmProductRvStars(n))),
            ],
            onChanged: (v) => setState(() => _rating = v ?? _rating),
          ),
          const SizedBox(height: 14),
          if (_kind == 'text')
            AppTextField(
              label: l.tmProductRvBody,
              controller: _comment,
              maxLines: 4,
              maxLength: 1000,
            )
          else ...[
            TmButton(
              label:
                  _file?.split('/').last ??
                  (_kind == 'video' ? l.tmProductRvVideo : l.tmProductRvImage),
              style: TmButtonStyle.outline,
              fontSize: 14,
              onPressed: _pick,
            ),
            const SizedBox(height: 8),
            Text(l.tmProductRvConsent, style: small),
          ],
          const SizedBox(height: 8),
          Text(l.tmProductRvPending, style: small),
          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _error,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ),
          const SizedBox(height: 14),
          TmButton(
            label: l.tmProductRvSubmit,
            loading: _busy,
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}
