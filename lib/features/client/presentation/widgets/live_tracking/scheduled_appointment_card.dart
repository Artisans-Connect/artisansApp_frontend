import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:artisans_app/core/theme/app_colors.dart';
import 'package:artisans_app/core/theme/app_spacing.dart';
import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/core/theme/design_tokens.dart';

/// Card displayed on the Client's Live Tracking screen for Scheduled bookings
/// prior to the active 2-hour departure lead time.
class ScheduledAppointmentCard extends StatelessWidget {
  const ScheduledAppointmentCard({
    super.key,
    required this.artisanName,
    this.profession,
    this.scheduledFor,
    this.onCall,
    this.onMessage,
  });

  final String artisanName;
  final String? profession;
  final String? scheduledFor;
  final VoidCallback? onCall;
  final VoidCallback? onMessage;

  String get _countdownText {
    if (scheduledFor == null) return 'Upcoming';
    final DateTime? when = DateTime.tryParse(scheduledFor!)?.toLocal();
    if (when == null) return 'Upcoming';
    final Duration diff = when.difference(DateTime.now());
    if (diff.isNegative) return 'Starting soon';
    if (diff.inDays > 1) return 'Starts in ${diff.inDays} days';
    if (diff.inDays == 1) return 'Starts tomorrow';
    if (diff.inHours > 0) return 'Starts in ${diff.inHours}h ${diff.inMinutes % 60}m';
    return 'Starts in ${diff.inMinutes} minutes';
  }

  String get _formattedDate {
    if (scheduledFor == null) return 'Scheduled Appointment';
    final DateTime? when = DateTime.tryParse(scheduledFor!)?.toLocal();
    if (when == null) return 'Scheduled Appointment';
    final List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final String weekday = weekdays[when.weekday - 1];
    final String month = months[when.month - 1];
    final String hour = when.hour.toString().padLeft(2, '0');
    final String minute = when.minute.toString().padLeft(2, '0');
    return '$weekday, ${when.day} $month • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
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
                  PhosphorIcons.calendarBlank,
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
                      'SCHEDULED APPOINTMENT',
                      style: AppTypography.labelSmall.copyWith(
                        color: DesignTokens.textMuted,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formattedDate,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: DesignTokens.accentGold.withAlpha(35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _countdownText,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: DesignTokens.accentGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: DesignTokens.borderSubtle),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Icon(PhosphorIcons.userCheck, size: 18, color: DesignTokens.successGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Artisan confirmed: $artisanName${profession != null ? ' ($profession)' : ''}',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: DesignTokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'The artisan will notify you 2 hours before departure on the scheduled day. You can message or call them at any time.',
            style: AppTypography.bodySmall.copyWith(
              color: DesignTokens.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
