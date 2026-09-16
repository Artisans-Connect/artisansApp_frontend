import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:artisans_app/core/theme/app_spacing.dart';
import 'package:artisans_app/core/theme/app_typography.dart';
import 'package:artisans_app/core/theme/design_tokens.dart';

/// Card displayed on the Client's Live Tracking screen when an artisan
/// submits Diagnostic Findings & a secondary repair estimate during a Diagnostic job.
class DiagnosticFindingsCard extends StatelessWidget {
  const DiagnosticFindingsCard({
    super.key,
    required this.diagnosticFee,
    required this.additionalLabour,
    required this.sparePartsCost,
    this.diagnosisNotes,
    this.isLoading = false,
    required this.onApprove,
    required this.onDecline,
  });

  final double diagnosticFee;
  final double additionalLabour;
  final double sparePartsCost;
  final String? diagnosisNotes;
  final bool isLoading;
  final VoidCallback onApprove;
  final VoidCallback onDecline;

  double get totalRepairCost => diagnosticFee + additionalLabour + sparePartsCost;
  double get additionalDepositNeeded => additionalLabour + sparePartsCost;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutter,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: DesignTokens.warmSurface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        border: Border.all(color: DesignTokens.warmBorder),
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
                  color: DesignTokens.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                ),
                child: Icon(
                  PhosphorIcons.stethoscope,
                  color: DesignTokens.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'DIAGNOSTIC REPORT & QUOTE',
                      style: AppTypography.labelSmall.copyWith(
                        color: DesignTokens.textMuted,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Artisan findings ready for review',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (diagnosisNotes != null && diagnosisNotes!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                border: Border.all(color: DesignTokens.borderSubtle),
              ),
              child: Text(
                diagnosisNotes!.trim(),
                style: AppTypography.bodySmall.copyWith(
                  color: DesignTokens.textPrimary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _buildRow('Diagnostic Inspection Fee', 'GH₵ ${diagnosticFee.toStringAsFixed(0)} (Paid)'),
          const SizedBox(height: 4),
          _buildRow('Additional Repair Labour', 'GH₵ ${additionalLabour.toStringAsFixed(0)}'),
          if (sparePartsCost > 0) ...[
            const SizedBox(height: 4),
            _buildRow('Estimated Spare Parts', 'GH₵ ${sparePartsCost.toStringAsFixed(0)}'),
          ],
          const Divider(height: 16, color: DesignTokens.warmBorder),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Total Repair Cost',
                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'GH₵ ${totalRepairCost.toStringAsFixed(0)}',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: DesignTokens.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton(
                  onPressed: isLoading ? null : onApprove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DesignTokens.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text('Approve Repair (+GH₵ ${additionalDepositNeeded.toStringAsFixed(0)})'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton(
                onPressed: isLoading ? null : onDecline,
                style: OutlinedButton.styleFrom(
                  foregroundColor: DesignTokens.error,
                  side: const BorderSide(color: DesignTokens.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                ),
                child: const Text('Decline'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: DesignTokens.textSecondary),
        ),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
