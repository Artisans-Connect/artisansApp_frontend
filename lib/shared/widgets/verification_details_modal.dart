import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:artisans_app/core/theme/app_colors.dart';
import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/shared/widgets/tiered_verification_badge.dart';

class VerificationDetailsModal extends StatelessWidget {
  const VerificationDetailsModal({
    super.key,
    required this.artisanName,
    this.verificationLevel,
    this.digitalAddress,
    this.verifiedBadges = const <String>[],
  });

  final String artisanName;
  final String? verificationLevel;
  final String? digitalAddress;
  final List<String> verifiedBadges;

  static void show(
    BuildContext context, {
    required String artisanName,
    String? verificationLevel,
    String? digitalAddress,
    List<String> verifiedBadges = const <String>[],
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VerificationDetailsModal(
        artisanName: artisanName,
        verificationLevel: verificationLevel,
        digitalAddress: digitalAddress,
        verifiedBadges: verifiedBadges,
      ),
    );
  }

  bool _hasBadge(String key) {
    if (verifiedBadges.contains(key)) return true;
    final level = (verificationLevel ?? '').toLowerCase();
    switch (key) {
      case 'id_reviewed':
        return level == 'identity' || level == 'professional' || level == 'premium' || level.contains('confirmed') || level.contains('vetted') || level.contains('master');
      case 'address_confirmed':
        return (digitalAddress != null && digitalAddress!.trim().isNotEmpty) ||
            level == 'professional' || level == 'premium' || level.contains('vetted') || level.contains('master');
      case 'references_checked':
        return level == 'professional' || level == 'premium' || level.contains('vetted') || level.contains('master');
      case 'trade_certified':
        return level == 'premium' || level.contains('master');
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String tierName = TieredVerificationBadge.resolveTierName(verificationLevel);
    final Color tierColor = TieredVerificationBadge.resolveTierColor(verificationLevel);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 22,
                backgroundColor: tierColor.withValues(alpha: 0.12),
                child: Icon(
                  TieredVerificationBadge.resolveTierIcon(verificationLevel),
                  color: tierColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      artisanName,
                      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: <Widget>[
                        Text(
                          'CraftMatch Standing: ',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                        Text(
                          tierName,
                          style: AppTypography.bodySmall.copyWith(
                            color: tierColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(PhosphorIcons.x, size: 20, color: AppColors.textSecondary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tierColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tierColor.withValues(alpha: 0.2)),
            ),
            child: Text(
              _getTierSummary(verificationLevel),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'VERIFIED TRUST SIGNALS',
            style: AppTypography.labelCaps.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          _TrustSignalItem(
            title: 'Identity Reviewed',
            subtitle: 'Ghana Card PIN verified & on file (Data Protection Act 843 compliant)',
            isVerified: _hasBadge('id_reviewed'),
            icon: PhosphorIcons.identificationCard,
          ),
          const SizedBox(height: 10),
          _TrustSignalItem(
            title: 'Address Confirmed',
            subtitle: digitalAddress != null && digitalAddress!.isNotEmpty
                ? 'GhanaPostGPS: $digitalAddress (Validated digital address)'
                : 'GhanaPostGPS digital residence coordinates verified',
            isVerified: _hasBadge('address_confirmed'),
            icon: PhosphorIcons.mapPin,
          ),
          const SizedBox(height: 10),
          _TrustSignalItem(
            title: 'References Checked',
            subtitle: 'Vetted by verified Master Craftsmen and Trade Guild Mentors',
            isVerified: _hasBadge('references_checked'),
            icon: PhosphorIcons.usersThree,
          ),
          const SizedBox(height: 10),
          _TrustSignalItem(
            title: 'Trade Certified',
            subtitle: 'Vocational accreditation verified (NVTI, CTVET, or Certified Master Craftsman)',
            isVerified: _hasBadge('trade_certified'),
            icon: PhosphorIcons.certificate,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.warmBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(PhosphorIcons.shieldCheck, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'CraftMatch enforces progressive tiering so verified artisans build trust transparently without costly or unlawful document friction.',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getTierSummary(String? level) {
    final lvl = (level ?? '').toLowerCase();
    if (lvl == 'premium' || lvl.contains('master')) {
      return 'Master Craftsman: Top tier standing. Verified national ID, validated GhanaPostGPS residence, confirmed peer trade references, and accredited vocational certification.';
    }
    if (lvl == 'professional' || lvl.contains('vetted')) {
      return 'CraftMatch Vetted: Comprehensive verification. Confirmed Ghana Card ID, verified GhanaPostGPS address coordinates, and verified trade reference vetting.';
    }
    return 'ID Confirmed: Core identity established. Ghana Card PIN confirmed with matching live selfie photo in compliance with Ghana Data Protection Act 843.';
  }
}

class _TrustSignalItem extends StatelessWidget {
  const _TrustSignalItem({
    required this.title,
    required this.subtitle,
    required this.isVerified,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final bool isVerified;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isVerified
            ? AppColors.surfaceContainerLow
            : AppColors.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isVerified
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.surfaceContainerHighest,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon,
            size: 20,
            color: isVerified ? AppColors.textPrimary : AppColors.textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isVerified ? AppColors.textPrimary : AppColors.textMuted,
                        ),
                      ),
                    ),
                    Icon(
                      isVerified ? PhosphorIcons.checkCircleFill : PhosphorIcons.circle,
                      size: 16,
                      color: isVerified ? AppColors.success : AppColors.textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: isVerified ? AppColors.textSecondary : AppColors.textMuted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
