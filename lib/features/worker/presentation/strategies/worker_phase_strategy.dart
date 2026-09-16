import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:artisans_app/shared/models/worker_job.dart';
import 'package:artisans_app/features/worker/presentation/state/worker_session_state.dart';

/// Configuration for a step on the worker's phase stepper.
class WorkerStepConfig {
  const WorkerStepConfig({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

/// Abstract contract for worker-side lifecycle phase strategies.
/// Ensures zero feature leakage between Home Visit, Workshop, and Pickup & Delivery.
abstract class WorkerPhaseStrategy {
  const WorkerPhaseStrategy(this.job);

  final WorkerJob job;

  /// Ordered step list displayed in [WorkerPhaseStepper].
  List<WorkerStepConfig> getSteps();

  /// Maps the current [WorkerJobPhase] to a 0-based step index in [getSteps()].
  int getStepIndex(WorkerJobPhase phase);

  /// Top badge text for [WorkerActivePreStartScreen].
  String getPhaseBadgeLabel(WorkerJobPhase phase);

  /// Contextual guidance banner text shown in pre-start.
  String getPhaseHint(WorkerJobPhase phase);

  /// Primary action button label for pre-start screen.
  String getPrimaryActionLabel(WorkerJobPhase phase);

  /// Factory creating the right strategy for a given [WorkerJob].
  static WorkerPhaseStrategy forJob(WorkerJob job) {
    if (job.isWorkshop) {
      return WorkshopWorkerStrategy(job);
    }
    if (job.isPickupDelivery) {
      return PickupDeliveryWorkerStrategy(job);
    }
    return HomeVisitWorkerStrategy(job);
  }
}

/// Traditional on-site job where worker travels to client's location.
class HomeVisitWorkerStrategy extends WorkerPhaseStrategy {
  const HomeVisitWorkerStrategy(super.job);

  @override
  List<WorkerStepConfig> getSteps() => const <WorkerStepConfig>[
        WorkerStepConfig(label: 'En Route', icon: PhosphorIcons.navigationArrow),
        WorkerStepConfig(label: 'Arrived', icon: PhosphorIcons.mapPin),
        WorkerStepConfig(label: 'In Progress', icon: PhosphorIcons.timer),
        WorkerStepConfig(label: 'Review', icon: PhosphorIcons.checkCircle),
      ];

  @override
  int getStepIndex(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
      case WorkerJobPhase.onTheWay:
        return 0; // En Route
      case WorkerJobPhase.arrived:
        return 1; // Arrived
      case WorkerJobPhase.inProgress:
        return 2; // In Progress
      case WorkerJobPhase.pendingApproval:
      case WorkerJobPhase.terminationRequested:
        return 3; // Review
      case WorkerJobPhase.scheduled:
      case WorkerJobPhase.none:
        return 0;
    }
  }

  @override
  String getPhaseBadgeLabel(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
        return 'BOOKING CONFIRMED';
      case WorkerJobPhase.onTheWay:
        return 'EN ROUTE TO CLIENT';
      case WorkerJobPhase.arrived:
        return 'ARRIVED AT SITE';
      default:
        return 'ACTIVE BOOKING';
    }
  }

  @override
  String getPhaseHint(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
        return 'Open navigation maps to preview the route, then tap "I\'m on my way" so the client receives live ETA updates.';
      case WorkerJobPhase.onTheWay:
        return 'Keep navigation active. Tap "I\'ve arrived at site" as soon as you arrive at the job location.';
      case WorkerJobPhase.arrived:
        return 'Meet the client and inspect the work site before tapping "Start Work Now".';
      default:
        return '';
    }
  }

  @override
  String getPrimaryActionLabel(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
        return "I'm on my way";
      case WorkerJobPhase.onTheWay:
        return "I've arrived at site";
      case WorkerJobPhase.arrived:
        return 'Start Work Now';
      default:
        return '';
    }
  }
}

/// Workshop drop-off job: client brings item to worker's workshop.
class WorkshopWorkerStrategy extends WorkerPhaseStrategy {
  const WorkshopWorkerStrategy(super.job);

  @override
  List<WorkerStepConfig> getSteps() => const <WorkerStepConfig>[
        WorkerStepConfig(label: 'Drop-off', icon: PhosphorIcons.storefront),
        WorkerStepConfig(label: 'Received', icon: PhosphorIcons.package),
        WorkerStepConfig(label: 'Servicing', icon: PhosphorIcons.wrench),
        WorkerStepConfig(label: 'Pickup', icon: PhosphorIcons.checkCircle),
      ];

  @override
  int getStepIndex(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
      case WorkerJobPhase.onTheWay:
        return 0; // Awaiting Drop-off
      case WorkerJobPhase.arrived:
        return 1; // Item Received at Workshop
      case WorkerJobPhase.inProgress:
        return 2; // Servicing in Workshop
      case WorkerJobPhase.pendingApproval:
      case WorkerJobPhase.terminationRequested:
        return 3; // Ready for Pickup / Review
      case WorkerJobPhase.scheduled:
      case WorkerJobPhase.none:
        return 0;
    }
  }

  @override
  String getPhaseBadgeLabel(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
      case WorkerJobPhase.onTheWay:
        return 'AWAITING CLIENT DROP-OFF';
      case WorkerJobPhase.arrived:
        return 'ITEM RECEIVED AT WORKSHOP';
      default:
        return 'WORKSHOP JOB';
    }
  }

  @override
  String getPhaseHint(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
      case WorkerJobPhase.onTheWay:
        return 'The client will bring the item to your workshop. Ensure your workshop address and phone number are reachable.';
      case WorkerJobPhase.arrived:
        return 'Inspect the item condition with the client, take intake photos if necessary, then begin servicing.';
      default:
        return '';
    }
  }

  @override
  String getPrimaryActionLabel(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
      case WorkerJobPhase.onTheWay:
        return 'Confirm Item Received';
      case WorkerJobPhase.arrived:
        return 'Start Servicing Item';
      default:
        return '';
    }
  }
}

/// Pick-up and Delivery job: worker collects item, services at workshop, and returns it.
class PickupDeliveryWorkerStrategy extends WorkerPhaseStrategy {
  const PickupDeliveryWorkerStrategy(super.job);

  @override
  List<WorkerStepConfig> getSteps() => const <WorkerStepConfig>[
        WorkerStepConfig(label: 'Pickup', icon: PhosphorIcons.truck),
        WorkerStepConfig(label: 'Collected', icon: PhosphorIcons.package),
        WorkerStepConfig(label: 'Servicing', icon: PhosphorIcons.wrench),
        WorkerStepConfig(label: 'Delivery', icon: PhosphorIcons.checkCircle),
      ];

  @override
  int getStepIndex(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
      case WorkerJobPhase.onTheWay:
        return 0; // En Route for Pickup
      case WorkerJobPhase.arrived:
        return 1; // Item Collected
      case WorkerJobPhase.inProgress:
        return 2; // Servicing
      case WorkerJobPhase.pendingApproval:
      case WorkerJobPhase.terminationRequested:
        return 3; // Out for Delivery / Review
      case WorkerJobPhase.scheduled:
      case WorkerJobPhase.none:
        return 0;
    }
  }

  @override
  String getPhaseBadgeLabel(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
        return 'PICKUP EN ROUTE';
      case WorkerJobPhase.onTheWay:
        return 'HEADED FOR PICKUP';
      case WorkerJobPhase.arrived:
        return 'ITEM COLLECTED';
      default:
        return 'PICKUP & DELIVERY';
    }
  }

  @override
  String getPhaseHint(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
        return 'Navigate to client location to collect the item for workshop servicing.';
      case WorkerJobPhase.onTheWay:
        return 'Headed to client location. Confirm collection once the item has been picked up.';
      case WorkerJobPhase.arrived:
        return 'Item collected. Transport to your workshop and begin repair.';
      default:
        return '';
    }
  }

  @override
  String getPrimaryActionLabel(WorkerJobPhase phase) {
    switch (phase) {
      case WorkerJobPhase.accepted:
        return "I'm on my way to collect";
      case WorkerJobPhase.onTheWay:
        return 'Confirm Item Collected';
      case WorkerJobPhase.arrived:
        return 'Start Servicing';
      default:
        return '';
    }
  }
}
