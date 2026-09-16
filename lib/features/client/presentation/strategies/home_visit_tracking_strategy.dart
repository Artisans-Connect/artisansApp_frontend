import 'package:flutter/material.dart';
import 'package:artisans_app/features/client/presentation/models/client_booking.dart';
import 'package:artisans_app/features/client/presentation/strategies/tracking_strategy.dart';

/// Strategy for standard on-site / home visit jobs where the artisan travels to the client.
class HomeVisitTrackingStrategy extends TrackingStrategy {
  const HomeVisitTrackingStrategy(super.booking);

  @override
  bool get hasLiveEnRouteTracking => true;

  @override
  List<TrackingStepConfig> getSteps() => const <TrackingStepConfig>[
        TrackingStepConfig(
          title: 'Confirmed',
          description: 'Job accepted by artisan',
          icon: Icons.check_circle_rounded,
        ),
        TrackingStepConfig(
          title: 'On the Way',
          description: 'Artisan is heading to your location',
          icon: Icons.directions_bike_rounded,
        ),
        TrackingStepConfig(
          title: 'Arrived',
          description: 'Artisan has arrived at your location',
          icon: Icons.location_on_rounded,
        ),
        TrackingStepConfig(
          title: 'Work in Progress',
          description: 'Artisan is working on your job',
          icon: Icons.settings_rounded,
        ),
        TrackingStepConfig(
          title: 'Completed',
          description: 'Job is done. Awaiting your approval',
          icon: Icons.celebration_rounded,
        ),
      ];

  @override
  int stepIndexForStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'on_the_way':
        return 1;
      case 'arrived':
        return 2;
      case 'in_progress':
      case 'termination_requested':
        return 3;
      case 'pending_client_approval':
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
        return 'Artisan is on the way';
      case 'arrived':
        return 'Artisan has arrived';
      case 'in_progress':
        return booking.isDiagnostic
            ? 'Diagnostic inspection in progress'
            : 'Work in progress';
      case 'pending_client_approval':
        return 'Work completed — review & approve';
      case 'completed':
        return 'Job completed';
      default:
        return 'Artisan assigned';
    }
  }

  @override
  String getDetailText(String? status) {
    switch (status?.toLowerCase()) {
      case 'on_the_way':
        return 'The artisan is traveling to your location.';
      case 'arrived':
        return 'The artisan is at your premises and ready to start.';
      case 'in_progress':
        return booking.isDiagnostic
            ? 'The artisan is diagnosing the issue. You will receive an inspection report shortly.'
            : 'Service is currently being performed.';
      case 'pending_client_approval':
        return 'Inspect the completed work and confirm payment release.';
      case 'completed':
        return 'Thank you for using Artisans.';
      default:
        return 'The artisan is preparing for your booking.';
    }
  }
}
