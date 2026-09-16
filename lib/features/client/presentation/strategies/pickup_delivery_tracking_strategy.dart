import 'package:flutter/material.dart';
import 'package:artisans_app/features/client/presentation/models/client_booking.dart';
import 'package:artisans_app/features/client/presentation/strategies/tracking_strategy.dart';

/// Strategy for pick-up & delivery jobs (2-leg transit: collection, servicing, return delivery).
class PickupDeliveryTrackingStrategy extends TrackingStrategy {
  const PickupDeliveryTrackingStrategy(super.booking);

  @override
  bool get hasLiveEnRouteTracking => true;

  @override
  List<TrackingStepConfig> getSteps() => const <TrackingStepConfig>[
        TrackingStepConfig(
          title: 'Pickup Transit',
          description: 'Artisan heading to collect your item',
          icon: Icons.local_shipping_rounded,
        ),
        TrackingStepConfig(
          title: 'Item Collected',
          description: 'Item received & heading to workshop',
          icon: Icons.inventory_rounded,
        ),
        TrackingStepConfig(
          title: 'Servicing in Workshop',
          description: 'Work ongoing at artisan workshop',
          icon: Icons.build_rounded,
        ),
        TrackingStepConfig(
          title: 'Return Delivery',
          description: 'Artisan delivering completed item to you',
          icon: Icons.delivery_dining_rounded,
        ),
        TrackingStepConfig(
          title: 'Delivered & Approved',
          description: 'Item delivered, tested & payment released',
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
      case 'on_the_way':
        return 'Artisan heading for pickup';
      case 'arrived':
        return 'Item collected for servicing';
      case 'in_progress':
        return 'Servicing in progress at workshop';
      case 'pending_client_approval':
        return 'Out for delivery to you';
      case 'completed':
        return 'Delivered & approved';
      default:
        return 'Pickup scheduled';
    }
  }

  @override
  String getDetailText(String? status) {
    switch (status?.toLowerCase()) {
      case 'on_the_way':
        return 'The artisan is on the way to your location to collect the item.';
      case 'arrived':
        return 'The artisan has collected your item and is transporting it to their workshop.';
      case 'in_progress':
        return 'The artisan is actively repairing or servicing your item in the workshop.';
      case 'pending_client_approval':
        return 'Repairs complete! The artisan is returning the item to your address for testing.';
      case 'completed':
        return 'Item delivered and verified. Payment released.';
      default:
        return 'The artisan has accepted this booking and will arrive for collection.';
    }
  }
}
