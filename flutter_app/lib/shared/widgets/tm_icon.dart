import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Line icons of the approved prototype (web `Ico` in
/// `frontend/components/tm/ui.tsx`, 24px, stroke 1.9) plus the few the native
/// chrome needs (home, store, wrench, user, heart, close, chevron, check).
enum TmIcons {
  cart(
    'M2 3h3l3 13h11l3-9H6M10 20a1 1 0 1 1-2 0 1 1 0 1 1 2 0M20 20a1 1 0 1 1-2 0 1 1 0 1 1 2 0',
  ),
  search('M17 17l5 5M19 10.5a8.5 8.5 0 1 1-17 0 8.5 8.5 0 1 1 17 0'),
  compare('M4 7h16l-4-4M20 17H4l4 4'),
  car('M3 17v-6l3-6h12l3 6v6H3M3 11h18M7 14h1m8 0h1M5 17v2m14-2v2'),
  wheel(
    'M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0M5 5l3 3m8 8 3 3M5 19l3-3m8-8 3-3',
  ),
  truck(
    'M3 17V5h11v12H9m-6 0h2m9-9h4l4 5v4h-2m-6 0h2M9 17a2 2 0 1 1-4 0 2 2 0 1 1 4 0m11 0a2 2 0 1 1-4 0 2 2 0 1 1 4 0',
  ),
  shield('M12 2l9 4v5c0 6-6 10-9 11-3-1-9-5-9-11V6zM8 12l3 3 5-6'),
  pin(
    'M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 1 1 16 0M15 10a3 3 0 1 1-6 0 3 3 0 1 1 6 0',
  ),
  menu('M3 6h18M3 12h18M3 18h18'),

  /// Points left; pass `mirror: true` for a direction-aware back arrow.
  back('M21 12H3m7 7-7-7 7-7'),
  bell('M4 17h16l-2-4V9a6 6 0 1 0-12 0v4zM10 20q2 3 4 0'),
  home('M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10'),
  store('M4 9l1.5-5h13L20 9M4 9v11h16V9M4 9h16M9 20v-6h6v6'),
  wrench(
    'M21 6.5a5 5 0 0 1-6.6 4.7L7 18.6a2 2 0 0 1-2.8-2.8l7.4-7.4A5 5 0 0 1 17.5 3l-3 3 .5 3 3 .5z',
  ),
  user('M20 21a8 8 0 0 0-16 0M16 7a4 4 0 1 1-8 0 4 4 0 1 1 8 0'),
  heart(
    'M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1-1.1a5.5 5.5 0 0 0-7.8 7.8l1 1.1L12 21.3l7.8-7.8 1-1.1a5.5 5.5 0 0 0 0-7.8z',
  ),
  close('M6 6l12 12M18 6L6 18'),

  /// Points right (LTR "forward"); pass `mirror: true` to follow direction.
  chevron('M9 6l6 6-6 6'),
  check('M5 12l5 5 9-10'),
  phone(
    'M5 3h4l2 5-2.5 1.5a11 11 0 0 0 6 6L16 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 5a2 2 0 0 1 2-2',
  ),
  whatsapp('');

  const TmIcons(this.path);
  final String path;
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// One icon of [TmIcons]; colour defaults to the ambient [IconTheme].
class TmIcon extends StatelessWidget {
  const TmIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.filled = false,
    this.mirror = false,
  });

  final TmIcons icon;
  final double size;
  final Color? color;

  /// Fills the shape with [color] (e.g. an active heart).
  final bool filled;

  /// Flips horizontally in RTL (back arrows, chevrons).
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final c = _hex(color ?? IconTheme.of(context).color ?? Colors.black);
    final body = icon == TmIcons.whatsapp
        // web `WaIcon` (32px viewBox)
        ? '<svg viewBox="0 0 32 32"><path d="M5.4 22.3a12.8 12.8 0 1 1 4.5 4.5L3 29l2.4-6.7Z" stroke="$c" stroke-width="2.35" fill="none"/>'
              '<path fill="$c" d="M11.4 8.8c-.6 0-1.2.1-1.6.6-1.1 1.2-1.7 2.4-1.3 4.3.9 4.2 6.8 9.8 11.5 9.9 1.9 0 3.6-1.5 3.7-3.3 0-.6-.1-.8-.6-1.1l-3.4-1.6c-.4-.2-.7-.1-1 .3l-1.4 1.6c-.3.3-.6.3-1.1 0a11.2 11.2 0 0 1-4-3.7c-.3-.5-.2-.7.1-1l1.1-1.4c.2-.3.2-.6.1-1L12 9.2c-.1-.3-.4-.4-.6-.4Z"/></svg>'
        : '<svg viewBox="0 0 24 24"><path d="${icon.path}" fill="${filled ? c : 'none'}" stroke="$c" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></svg>';
    return SvgPicture.string(
      body,
      width: size,
      height: size,
      matchTextDirection: mirror,
      excludeFromSemantics: true,
    );
  }
}
