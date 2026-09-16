import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:artisans_app/core/theme/index.dart';
import 'package:artisans_app/features/worker/presentation/widgets/worker_gradient_button.dart';

/// Pluggable action card displayed on [WorkerActivePreStartScreen] for workshop drop-off jobs.
/// Allows the artisan to confirm client drop-off and intake item into servicing.
class WorkerWorkshopActionCard extends StatelessWidget {
  const WorkerWorkshopActionCard({
    super.key,
    required this.isItemReceived,
    required this.isLoading,
    required this.enabled,
    required this.onConfirmIntake,
    required this.onStartServicing,
    this.clientName,
    this.landmarkDescription,
  });

  final bool isItemReceived;
  final bool isLoading;
  final bool enabled;
  final VoidCallback onConfirmIntake;
  final VoidCallback onStartServicing;
  final String? clientName;
  final String? landmarkDescription;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.md),
      decoration: BoxDecoration(
        color: DesignTokens.surfaceCard,
        borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        border: Border.all(color: DesignTokens.borderSubtle),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: DesignTokens.shadowMid,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: DesignTokens.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isItemReceived ? PhosphorIcons.wrench : PhosphorIcons.storefront,
                  size: 20,
                  color: DesignTokens.primary,
                ),
              ),
              const SizedBox(width: DesignTokens.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      isItemReceived ? 'ITEM READY IN WORKSHOP' : 'WORKSHOP DROP-OFF INTAKE',
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: DesignTokens.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isItemReceived
                          ? 'Item received from client. Begin repair when ready.'
                          : 'Awaiting client arrival with item.',
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        color: DesignTokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (landmarkDescription != null && landmarkDescription!.isNotEmpty) ...<Widget>[
            const SizedBox(height: DesignTokens.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: DesignTokens.surfaceHighlight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(PhosphorIcons.mapPin, size: 14, color: DesignTokens.textMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Client Landmark: $landmarkDescription',
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 11,
                        color: DesignTokens.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: DesignTokens.sm),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: DesignTokens.primary.withValues(alpha: 0.15)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(PhosphorIcons.shieldCheck, size: 16, color: DesignTokens.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    !isItemReceived
                        ? 'Intake logs arrival and protects you against pre-existing damage disputes. Inspect condition with client.'
                        : 'Item is in your workshop custody. Bench repair quotes are funded into escrow before you purchase parts.',
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 11,
                      color: DesignTokens.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.md),
          if (!isItemReceived)
            WorkerGradientButton(
              label: 'Confirm Item Received',
              isLoading: isLoading,
              enabled: enabled,
              onPressed: onConfirmIntake,
            )
          else
            WorkerGradientButton(
              label: 'Start Servicing Item',
              isLoading: isLoading,
              enabled: enabled,
              onPressed: onStartServicing,
            ),
        ],
      ),
    );
  }
}
