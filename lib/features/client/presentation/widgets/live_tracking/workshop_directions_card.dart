import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:artisans_app/core/theme/app_colors.dart';
import 'package:artisans_app/core/theme/app_spacing.dart';
import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/core/theme/design_tokens.dart';
import 'package:artisans_app/shared/widgets/app_toast.dart';

/// Card displayed on the Client's Live Tracking screen for Workshop Drop-off jobs.
/// Shows the artisan's workshop address, neighborhood landmark, and navigation action.
class WorkshopDirectionsCard extends StatelessWidget {
  const WorkshopDirectionsCard({
    super.key,
    required this.artisanName,
    this.workshopAddress,
    this.landmarkDescription,
    this.phone,
    this.lat,
    this.lng,
  });

  final String artisanName;
  final String? workshopAddress;
  final String? landmarkDescription;
  final String? phone;
  final double? lat;
  final double? lng;

  Future<void> _openMaps(BuildContext context) async {
    Uri? uri;
    if (lat != null && lng != null && (lat != 0 || lng != 0)) {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
      );
    } else if (workshopAddress != null && workshopAddress!.trim().isNotEmpty) {
      final String encoded = Uri.encodeComponent(workshopAddress!.trim());
      uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');
    }

    if (uri == null) {
      AppToast.showInfo(context, 'No workshop coordinates available.');
      return;
    }

    try {
      final bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        AppToast.showInfo(context, 'Could not launch maps navigation.');
      }
    } catch (_) {
      if (context.mounted) {
        AppToast.showInfo(context, 'Could not launch maps application.');
      }
    }
  }

  Future<void> _callPhone(BuildContext context) async {
    if (phone == null || phone!.trim().isEmpty) {
      AppToast.showInfo(context, 'No phone number available.');
      return;
    }
    final String cleaned = phone!.replaceAll(RegExp(r'[^0-9+]'), '');
    try {
      await launchUrl(Uri(scheme: 'tel', path: cleaned));
    } catch (_) {
      if (context.mounted) {
        AppToast.showInfo(context, 'Could not launch phone dialer.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String addressText = workshopAddress?.trim().isNotEmpty == true
        ? workshopAddress!.trim()
        : 'Artisan Workshop';
    final String? landmarkText = landmarkDescription?.trim().isNotEmpty == true
        ? landmarkDescription!.trim()
        : null;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutter,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: DesignTokens.surfaceCard,
        borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        border: Border.all(color: DesignTokens.borderSubtle),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: DesignTokens.shadow,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: Icon(
                  PhosphorIcons.storefront,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'WORKSHOP DROP-OFF LOCATION',
                      style: AppTypography.labelSmall.copyWith(
                        color: DesignTokens.textMuted,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$artisanName\'s Workshop',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: DesignTokens.borderSubtle),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(PhosphorIcons.mapPin, size: 16, color: DesignTokens.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      addressText,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (landmarkText != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Landmark: $landmarkText',
                        style: AppTypography.bodySmall.copyWith(
                          color: DesignTokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openMaps(context),
                  icon: Icon(PhosphorIcons.navigationArrow, size: 16),
                  label: const Text('Get Directions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DesignTokens.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              if (phone != null && phone!.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => _callPhone(context),
                  icon: Icon(PhosphorIcons.phone, size: 16),
                  label: const Text('Call Shop'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.primary,
                    side: const BorderSide(color: DesignTokens.borderSubtle),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      PhosphorIcons.shieldCheckFill,
                      size: 16,
                      color: Color(0xFF059669),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'CraftMatch Custody & Escrow Protection',
                      style: AppTypography.labelSmall.copyWith(
                        color: const Color(0xFF065F46),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildProtectionBullet(
                  'Physical Custody Log',
                  'Item is tracked under platform insurance the moment the artisan confirms receipt.',
                ),
                const SizedBox(height: 4),
                _buildProtectionBullet(
                  'Escrow Protection',
                  'Payment stays protected in escrow. Do not pay off-app cash.',
                ),
                const SizedBox(height: 4),
                _buildProtectionBullet(
                  'Test Before Release',
                  'Test your repaired item at pickup before authorizing payout.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildProtectionBullet(String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Icon(Icons.check_circle, size: 11, color: Color(0xFF10B981)),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 11,
                color: Color(0xFF374151),
                height: 1.35,
              ),
              children: <TextSpan>[
                TextSpan(
                  text: '$title: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
