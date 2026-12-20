import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Labelled select: a tappable field that opens a bottom-sheet list, so long
/// lists stay within thumb reach (loading/empty -> disabled).
class WebDropdown<T> extends StatelessWidget {
  const WebDropdown({
    super.key,
    required this.label,
    required this.placeholder,
    required this.items,
    required this.value,
    required this.onChanged,
    this.isLoading = false,
    this.radius = 10,
  });

  final String? label;
  final String placeholder;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final bool isLoading;
  final double radius;

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<T>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.card,
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(label ?? placeholder, style: AppTextStyles.title),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  for (final item in items)
                    ListTile(
                      minTileHeight: 52,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      selected: item.value == value,
                      selectedTileColor: AppColors.primarySubtle,
                      selectedColor: AppColors.foregroundLight,
                      title: item.child,
                      trailing: item.value == value
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => Navigator.pop(context, item.value),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final selected = items.where((e) => e.value == value).firstOrNull;
    final enabled = items.isNotEmpty && !isLoading && onChanged != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.foregroundLight,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Semantics(
          button: true,
          enabled: enabled,
          label: label,
          child: Material(
            // web select: white, 1px border, radius 10
            color: enabled ? Colors.white : AppColors.gray4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
              side: const BorderSide(color: AppColors.inputBorder),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: enabled ? () => _pick(context) : null,
              child: Container(
                constraints: const BoxConstraints(minHeight: 49),
                padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: DefaultTextStyle.merge(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: selected == null
                              ? FontWeight.w400
                              : FontWeight.w600,
                          color: selected == null
                              ? AppColors.gray2
                              : AppColors.foregroundLight,
                        ),
                        child: selected?.child ?? Text(placeholder),
                      ),
                    ),
                    if (isLoading)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(
                        Icons.expand_more_rounded,
                        size: 20,
                        color: AppColors.gray2,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
