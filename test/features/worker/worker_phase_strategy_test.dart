import 'package:flutter_test/flutter_test.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:artisans_app/shared/models/worker_job.dart';
import 'package:artisans_app/features/worker/presentation/state/worker_session_state.dart';
import 'package:artisans_app/features/worker/presentation/strategies/worker_phase_strategy.dart';

void main() {
  group('WorkerPhaseStrategy Zero-Leakage Tests', () {
    test('Resolves HomeVisitWorkerStrategy for standard on-site job', () {
      final WorkerJob job = WorkerJob(
        id: 'job-1',
        title: 'Fix Tap',
        category: 'Plumbing',
        description: 'Leaking tap',
        addressLabel: 'Accra Central',
        latitude: 5.6037,
        longitude: -0.1870,
        clientName: 'Kwame Mensah',
        urgency: JobUrgency.asap,
        status: WorkerJobStatus.active,
        serviceMode: 'home_visit',
      );

      final WorkerPhaseStrategy strategy = WorkerPhaseStrategy.forJob(job);
      expect(strategy, isA<HomeVisitWorkerStrategy>());

      final List<WorkerStepConfig> steps = strategy.getSteps();
      expect(steps.length, equals(4));
      expect(steps[0].label, equals('En Route'));
      expect(steps[1].label, equals('Arrived'));
      expect(steps[2].label, equals('In Progress'));
      expect(steps[3].label, equals('Review'));

      expect(strategy.getStepIndex(WorkerJobPhase.accepted), equals(0));
      expect(strategy.getStepIndex(WorkerJobPhase.onTheWay), equals(0));
      expect(strategy.getStepIndex(WorkerJobPhase.arrived), equals(1));
      expect(strategy.getStepIndex(WorkerJobPhase.inProgress), equals(2));

      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.accepted), equals("I'm on my way"));
      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.onTheWay), equals("I've arrived at site"));
      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.arrived), equals('Start Work Now'));
    });

    test('Resolves WorkshopWorkerStrategy for workshop drop-off job', () {
      final WorkerJob job = WorkerJob(
        id: 'job-2',
        title: 'Shoe Stitching',
        category: 'Cobbler',
        description: 'Heel repair',
        addressLabel: 'Osu Oxford Street',
        latitude: 5.5560,
        longitude: -0.1820,
        clientName: 'Abena Osei',
        urgency: JobUrgency.flexible,
        status: WorkerJobStatus.active,
        serviceMode: 'workshop',
        landmarkDescription: 'Opposite Total Filling Station',
      );

      final WorkerPhaseStrategy strategy = WorkerPhaseStrategy.forJob(job);
      expect(strategy, isA<WorkshopWorkerStrategy>());

      final List<WorkerStepConfig> steps = strategy.getSteps();
      expect(steps.length, equals(4));
      expect(steps[0].label, equals('Drop-off'));
      expect(steps[1].label, equals('Received'));
      expect(steps[2].label, equals('Servicing'));
      expect(steps[3].label, equals('Pickup'));

      expect(strategy.getPhaseBadgeLabel(WorkerJobPhase.accepted), equals('AWAITING CLIENT DROP-OFF'));
      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.accepted), equals('Confirm Item Received'));
      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.arrived), equals('Start Servicing Item'));
    });

    test('Resolves PickupDeliveryWorkerStrategy for pickup & delivery job', () {
      final WorkerJob job = WorkerJob(
        id: 'job-3',
        title: 'Dry Cleaning',
        category: 'Laundry',
        description: '3 Suits',
        addressLabel: 'Airport Residential',
        latitude: 5.6050,
        longitude: -0.1800,
        clientName: 'Kofi Boateng',
        urgency: JobUrgency.asap,
        status: WorkerJobStatus.active,
        serviceMode: 'pickup_delivery',
      );

      final WorkerPhaseStrategy strategy = WorkerPhaseStrategy.forJob(job);
      expect(strategy, isA<PickupDeliveryWorkerStrategy>());

      final List<WorkerStepConfig> steps = strategy.getSteps();
      expect(steps.length, equals(4));
      expect(steps[0].label, equals('Pickup'));
      expect(steps[1].label, equals('Collected'));
      expect(steps[2].label, equals('Servicing'));
      expect(steps[3].label, equals('Delivery'));

      expect(strategy.getPhaseBadgeLabel(WorkerJobPhase.accepted), equals('PICKUP EN ROUTE'));
      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.accepted), equals("I'm on my way to collect"));
      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.onTheWay), equals('Confirm Item Collected'));
      expect(strategy.getPrimaryActionLabel(WorkerJobPhase.arrived), equals('Start Servicing'));
    });
  });
}
