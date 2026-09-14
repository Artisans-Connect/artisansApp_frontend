import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/shared/widgets/verification_details_modal.dart';

class TieredVerificationBadge extends StatelessWidget {
  const TieredVerificationBadge({
    super.key,
    this.verificationLevel,
    this.compact = false,
    this.interactive = true,
    this.artisanName = 'Artisan',
    this.digitalAddress,
    this.verifiedBadges = const <String>[],
    this.onTap,
  });

  final String? verificationLevel;
  final bool compact;
  final bool interactive;
  final String artisanName;
  final String? digitalAddress;
  final List<String> verifiedBadges;
  final VoidCallback? onTap;

  static String resolveTierName(String? level) {
    final lvl = (level ?? '').toLowerCase().trim();
    if (lvl == 'premium' || lvl == 'master_craftsman' || lvl.contains('master')) {
      return 'Master Craftsman';
    }
    if (lvl == 'professional' || lvl == 'craftmatch_vetted' || lvl.contains('vetted')) {
      return 'CraftMatch Vetted';
    }
    return 'ID Confirmed';
  }

  static Color resolveTierColor(String? level) {
    final lvl = (level ?? '').toLowerCase().trim();
    if (lvl == 'premium' || lvl == 'master_craftsman' || lvl.contains('master')) {
      return const Color(0xFFD97706); // Amber / Gold
    }
    if (lvl == 'professional' || lvl == 'craftmatch_vetted' || lvl.contains('vetted')) {
      return const Color(0xFF059669); // Emerald / Forest
    }
    return const Color(0xFF2563EB); // Royal Blue
  }

  static IconData resolveTierIcon(String? level) {
    final lvl = (level ?? '').toLowerCase().trim();
    if (lvl == 'premium' || lvl == 'master_craftsman' || lvl.contains('master')) {
      return PhosphorIcons.starFill;
    }
    if (lvl == 'professional' || lvl == 'craftmatch_vetted' || lvl.contains('vetted')) {
      return PhosphorIcons.sealCheckFill;
    }
    return PhosphorIcons.shieldCheckFill;
  }

  void _handleTap(BuildContext context) {
    if (onTap != null) {
      onTap!();
      return;
    }
    if (!interactive) return;

    VerificationDetailsModal.show(
      context,
      artisanName: artisanName,
      verificationLevel: verificationLevel,
      digitalAddress: digitalAddress,
      verifiedBadges: verifiedBadges,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String label = resolveTierName(verificationLevel);
    final Color color = resolveTierColor(verificationLevel);
    final IconData icon = resolveTierIcon(verificationLevel);

    Widget badgeContent;

    if (compact) {
      badgeContent = Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    } else {
      badgeContent = Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (interactive) ...<Widget>[
              const SizedBox(width: 3),
              Icon(
                PhosphorIcons.info,
                size: 12,
                color: color.withValues(alpha: 0.7),
              ),
            ],
          ],
        ),
      );
    }

    if (interactive) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(compact ? 6 : 99),
          onTap: () => _handleTap(context),
          child: badgeContent,
        ),
      );
    }

    return badgeContent;
  }
}
