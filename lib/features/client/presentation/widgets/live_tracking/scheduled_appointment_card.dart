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
    this.isActionRequired = false,
    this.onReviewOptions,
  });

  final String artisanName;
  final String? profession;
  final String? scheduledFor;
  final VoidCallback? onCall;
  final VoidCallback? onMessage;
  final bool isActionRequired;
  final VoidCallback? onReviewOptions;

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
          if (isActionRequired) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Icon(PhosphorIcons.warningCircle, color: Color(0xFFD97706), size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Readiness Confirmation Needed',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$artisanName has not checked in for this appointment. Choose to browse replacements, message them, or get an instant refund.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF78350F),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: onReviewOptions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Review Resolution Options',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...<Widget>[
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
              'The artisan will notify you before departure on the scheduled day. You can message or call them at any time.',
              style: AppTypography.bodySmall.copyWith(
                color: DesignTokens.textMuted,
                height: 1.35,
              ),
            ),
            if (onCall != null || onMessage != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (onMessage != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onMessage,
                        icon: const Icon(PhosphorIcons.chatCircleDots, size: 16),
                        label: const Text('Message'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DesignTokens.primary,
                          side: const BorderSide(color: DesignTokens.borderSubtle),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                          ),
                        ),
                      ),
                    ),
                  if (onCall != null && onMessage != null) const SizedBox(width: 8),
                  if (onCall != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCall,
                        icon: const Icon(PhosphorIcons.phone, size: 16),
                        label: const Text('Call'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DesignTokens.primary,
                          side: const BorderSide(color: DesignTokens.borderSubtle),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.sm + 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: const Row(
              children: <Widget>[
                Icon(PhosphorIcons.shieldCheckFill, size: 14, color: Color(0xFF16A34A)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'CraftMatch Guarantee: 100% payment protection. Reschedule or refund anytime.',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF166534),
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
}
