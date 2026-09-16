import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:artisans_app/core/theme/index.dart';
import 'package:artisans_app/shared/models/worker_job.dart';
import 'package:artisans_app/features/worker/presentation/state/worker_session_state.dart';
import 'package:artisans_app/features/worker/presentation/strategies/worker_phase_strategy.dart';

class WorkerPhaseStepper extends StatelessWidget {
  const WorkerPhaseStepper({
    super.key,
    required this.currentPhase,
    this.job,
  });

  final WorkerJobPhase currentPhase;
  final WorkerJob? job;

  @override
  Widget build(BuildContext context) {
    final WorkerPhaseStrategy strategy = job != null
        ? WorkerPhaseStrategy.forJob(job!)
        : HomeVisitWorkerStrategy(
            WorkerJob(
              id: '',
              title: '',
              category: '',
              description: '',
              addressLabel: '',
              latitude: 0,
              longitude: 0,
              clientName: '',
              urgency: JobUrgency.asap,
              status: WorkerJobStatus.active,
            ),
          );

    final List<WorkerStepConfig> steps = strategy.getSteps();
    final int activeStep = strategy.getStepIndex(currentPhase);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: DesignTokens.surfaceCard,
        borderRadius: BorderRadius.circular(DesignTokens.radiusXl),
        border: Border.all(color: DesignTokens.borderSubtle),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: DesignTokens.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: List<Widget>.generate(steps.length * 2 - 1, (int index) {
          if (index.isOdd) {
            final int stepBefore = index ~/ 2;
            final bool isDone = stepBefore < activeStep;
            return Expanded(
              child: Container(
                height: 2.5,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isDone ? DesignTokens.successGreen : DesignTokens.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          } else {
            final int stepIdx = index ~/ 2;
            final WorkerStepConfig step = steps[stepIdx];
            final bool isCurrent = stepIdx == activeStep;
            final bool isDone = stepIdx < activeStep;

            Color iconBg = DesignTokens.surfaceHighlight;
            Color iconColor = DesignTokens.textMuted;
            if (isDone) {
              iconBg = DesignTokens.successGreen.withValues(alpha: 0.15);
              iconColor = DesignTokens.successGreen;
            } else if (isCurrent) {
              iconBg = DesignTokens.primary;
              iconColor = Colors.white;
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: isCurrent ? 32 : 28,
                  height: isCurrent ? 32 : 28,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                    boxShadow: isCurrent
                        ? <BoxShadow>[
                            BoxShadow(
                              color: DesignTokens.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      isDone ? PhosphorIcons.checkBold : step.icon,
                      size: isCurrent ? 16 : 14,
                      color: iconColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.label,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 10,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: isCurrent
                        ? DesignTokens.primary
                        : (isDone ? DesignTokens.textPrimary : DesignTokens.textMuted),
                  ),
                ),
              ],
            );
          }
        }),
      ),
    );
  }
}
