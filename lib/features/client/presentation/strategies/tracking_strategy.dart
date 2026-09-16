import 'package:flutter/material.dart';
import 'package:artisans_app/features/client/presentation/models/client_booking.dart';
import 'package:artisans_app/features/client/presentation/strategies/home_visit_tracking_strategy.dart';
import 'package:artisans_app/features/client/presentation/strategies/workshop_tracking_strategy.dart';
import 'package:artisans_app/features/client/presentation/strategies/pickup_delivery_tracking_strategy.dart';
import 'package:artisans_app/features/client/presentation/strategies/scheduled_tracking_strategy.dart';

/// Configuration for a single step along the tracking timeline.
class TrackingStepConfig {
  const TrackingStepConfig({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'title': title,
        'description': description,
        'icon': icon,
      };
}

/// Common contract for all modality tracking strategies.
/// Ensures zero feature leakage between Home Visit, Workshop Drop-off,
/// Pick-up & Delivery, and Scheduled jobs.
abstract class TrackingStrategy {
  const TrackingStrategy(this.booking);

  final ClientBooking booking;

  /// Timeline steps rendered in [LiveTrackingScreen] and [ProgressTimeline].
  List<TrackingStepConfig> getSteps();

  /// Maps the backend status string to the appropriate 0-based active step index.
  int stepIndexForStatus(String? status);

  /// Status badge or headline shown above the timeline.
  String getHeadline(String? status);

  /// Contextual subtitle or guidance shown below the headline.
  String getDetailText(String? status);

  /// Returns whether this modality displays the artisan en-route GPS tracking map.
  bool get hasLiveEnRouteTracking => true;

  /// Factory resolving the proper isolated strategy for a given booking.
  static TrackingStrategy forBooking(ClientBooking booking) {
    final String rawStatus = (booking.backendStatus ?? '').toLowerCase();

    // 1. Scheduled jobs before active dispatch window
    if (booking.isScheduled &&
        (rawStatus == 'scheduled_confirmed' ||
            rawStatus == 'scheduled_action_required' ||
            rawStatus == 'draft')) {
      return ScheduledTrackingStrategy(booking);
    }

    // 2. Workshop drop-off jobs
    if (booking.isWorkshop) {
      return WorkshopTrackingStrategy(booking);
    }

    // 3. Pick-up and delivery jobs
    if (booking.isPickupDelivery) {
      return PickupDeliveryTrackingStrategy(booking);
    }

    // 4. Standard on-site home visit (default)
    return HomeVisitTrackingStrategy(booking);
  }
}
