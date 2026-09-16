import 'package:flutter/material.dart';
import 'package:artisans_app/features/client/presentation/models/client_booking.dart';
import 'package:artisans_app/features/client/presentation/strategies/tracking_strategy.dart';

/// Strategy for workshop drop-off jobs where the client brings the item/device/garment
/// to the artisan's workshop.
class WorkshopTrackingStrategy extends TrackingStrategy {
  const WorkshopTrackingStrategy(super.booking);

  @override
  bool get hasLiveEnRouteTracking => false;

  @override
  List<TrackingStepConfig> getSteps() => const <TrackingStepConfig>[
        TrackingStepConfig(
          title: 'Ready for Drop-off',
          description: 'Artisan is waiting at the workshop',
          icon: Icons.storefront_rounded,
        ),
        TrackingStepConfig(
          title: 'Item Received',
          description: 'Item received & inspected at workshop',
          icon: Icons.inventory_2_rounded,
        ),
        TrackingStepConfig(
          title: 'Servicing in Workshop',
          description: 'Artisan is working on your item',
          icon: Icons.build_circle_rounded,
        ),
        TrackingStepConfig(
          title: 'Ready for Pickup',
          description: 'Work finished — test & collect your item',
          icon: Icons.assignment_turned_in_rounded,
        ),
        TrackingStepConfig(
          title: 'Collected & Approved',
          description: 'Item collected and payment released',
          icon: Icons.verified_rounded,
        ),
      ];

  @override
  int stepIndexForStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'arrived':
        return 1;
      case 'in_progress':
      case 'termination_requested':
        return 2;
      case 'pending_client_approval':
        return 3;
      case 'completed':
        return 4;
      default:
        return 0;
    }
  }

  @override
  String getHeadline(String? status) {
    switch (status?.toLowerCase()) {
      case 'arrived':
        return 'Item received at workshop';
      case 'in_progress':
        return booking.isDiagnostic
            ? 'Bench diagnosis in progress'
            : 'Servicing in progress at workshop';
      case 'pending_client_approval':
        return 'Ready for pickup & testing';
      case 'completed':
        return 'Collected & completed';
      default:
        return 'Ready for workshop drop-off';
    }
  }

  @override
  String getDetailText(String? status) {
    final String workshopLocation = booking.workshopAddress ??
        booking.landmarkDescription ??
        'the artisan workshop';

    switch (status?.toLowerCase()) {
      case 'arrived':
        return 'The artisan has received your item and confirmed physical possession.';
      case 'in_progress':
        return booking.isDiagnostic
            ? 'The artisan is performing diagnostic bench tests. You will receive a repair quote soon.'
            : 'Your item is currently being serviced at $workshopLocation.';
      case 'pending_client_approval':
        return 'Your item is ready for collection! Visit the workshop to test and verify before releasing payment.';
      case 'completed':
        return 'Item collected and inspected. Protected deposit released to artisan.';
      default:
        return 'Bring your item to $workshopLocation. Check the map below for directions.';
    }
  }
}
