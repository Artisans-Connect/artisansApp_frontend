import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:artisans_app/core/theme/index.dart';

/// Modal bottom sheet presented to the client when a scheduled artisan is delayed
/// or has not confirmed arrival readiness by the scheduled time.
/// Gives the client transparent control to pick a replacement, contact the artisan,
/// or cancel for a 100% immediate escrow refund.
class ScheduledResolutionSheet extends StatelessWidget {
  const ScheduledResolutionSheet({
    super.key,
    required this.jobId,
    required this.artisanName,
    this.profession,
    this.phone,
    required this.onSelectReplacement,
    required this.onMessageArtisan,
    required this.onCancelRefund,
    this.isCancelling = false,
  });

  final String jobId;
  final String artisanName;
  final String? profession;
  final String? phone;
  final VoidCallback onSelectReplacement;
  final VoidCallback onMessageArtisan;
  final VoidCallback onCancelRefund;
  final bool isCancelling;

  static Future<void> show(
    BuildContext context, {
    required String jobId,
    required String artisanName,
    String? profession,
    String? phone,
    required VoidCallback onSelectReplacement,
    required VoidCallback onMessageArtisan,
    required VoidCallback onCancelRefund,
    bool isCancelling = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) => ScheduledResolutionSheet(
        jobId: jobId,
        artisanName: artisanName,
        profession: profession,
        phone: phone,
        onSelectReplacement: onSelectReplacement,
        onMessageArtisan: onMessageArtisan,
        onCancelRefund: onCancelRefund,
        isCancelling: isCancelling,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: DesignTokens.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: DesignTokens.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  PhosphorIcons.warningCircle,
                  color: Color(0xFFD97706),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Artisan Readiness Update',
                      style: TextStyle(
                        fontFamily: AppTypography.displayFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: DesignTokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$artisanName has not confirmed readiness',
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        color: DesignTokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DesignTokens.borderSubtle),
            ),
            child: const Text(
              'Your scheduled time has arrived, but your artisan hasn\'t confirmed arrival readiness. '
              'CraftMatch protects your time and money. Choose how you would like to proceed below.',
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 12,
                color: Color(0xFF4B5563),
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Option 1: Find & Select Replacement
          _ResolutionOptionTile(
            icon: PhosphorIcons.userSwitch,
            iconColor: DesignTokens.primary,
            iconBg: DesignTokens.primary.withValues(alpha: 0.1),
            title: 'Request a New Artisan',
            subtitle: 'Re-assign to another top-rated, verified artisan in your area immediately.',
            onTap: onSelectReplacement,
          ),
          const SizedBox(height: 10),

          // Option 2: Message/Call Artisan
          _ResolutionOptionTile(
            icon: PhosphorIcons.chatCircleDots,
            iconColor: const Color(0xFF2563EB),
            iconBg: const Color(0xFFDBEAFE),
            title: 'Contact $artisanName',
            subtitle: 'Send a quick message or call to check their ETA if you are flexible on time.',
            onTap: onMessageArtisan,
          ),
          const SizedBox(height: 10),

          // Option 3: Cancel & Refund
          _ResolutionOptionTile(
            icon: PhosphorIcons.arrowCounterClockwise,
            iconColor: DesignTokens.error,
            iconBg: DesignTokens.error.withValues(alpha: 0.1),
            title: 'Cancel with 100% Instant Refund',
            subtitle: 'Release full booking deposit immediately back to your wallet or Mobile Money.',
            isLoading: isCancelling,
            onTap: onCancelRefund,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ResolutionOptionTile extends StatelessWidget {
  const _ResolutionOptionTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: DesignTokens.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DesignTokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 11,
                        color: DesignTokens.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 8),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 8),
                  child: Icon(
                    PhosphorIcons.caretRight,
                    size: 16,
                    color: DesignTokens.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
