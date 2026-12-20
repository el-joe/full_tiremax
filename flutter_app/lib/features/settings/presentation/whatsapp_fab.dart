import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/sheets/whatsapp_help_sheet.dart';
import '../../../shared/widgets/tm_icon.dart';
import '../data/public_settings_repository.dart';

/// Floating "تحتاج مساعدة؟" WhatsApp pill (web `#waFloat`): opens the help
/// sheet. Hidden when disabled in admin or without a number.
class WhatsappFab extends ConsumerWidget {
  const WhatsappFab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(publicSettingsProvider).value;
    if (settings == null ||
        !settings.whatsappButtonEnabled ||
        settings.whatsappNumber.isEmpty) {
      return const SizedBox.shrink();
    }
    return Material(
      color: AppColors.whatsapp,
      elevation: 3,
      shape: const StadiumBorder(
        side: BorderSide(color: Colors.white, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showWhatsAppHelp(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TmIcon(TmIcons.whatsapp, size: 26, color: Colors.white),
              const SizedBox(width: 7),
              Text(
                context.l10n.tmShellNeedHelp,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onWhatsapp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
