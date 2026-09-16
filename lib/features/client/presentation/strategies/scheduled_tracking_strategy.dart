import 'package:flutter/material.dart';
import 'package:artisans_app/features/client/presentation/models/client_booking.dart';
import 'package:artisans_app/features/client/presentation/strategies/tracking_strategy.dart';

/// Strategy for confirmed scheduled bookings awaiting their calendar date & time window.
class ScheduledTrackingStrategy extends TrackingStrategy {
  const ScheduledTrackingStrategy(super.booking);

  @override
  bool get hasLiveEnRouteTracking => false;

  @override
  List<TrackingStepConfig> getSteps() => const <TrackingStepConfig>[
        TrackingStepConfig(
          title: 'Appointment Confirmed',
          description: 'Artisan confirmed for scheduled slot',
          icon: Icons.event_available_rounded,
        ),
        TrackingStepConfig(
          title: 'En Route on Appointment Day',
          description: 'Artisan heads out at scheduled time',
          icon: Icons.directions_bike_rounded,
        ),
        TrackingStepConfig(
          title: 'Work in Progress',
          description: 'Service performed on scheduled date',
          icon: Icons.settings_rounded,
        ),
        TrackingStepConfig(
          title: 'Completed',
          description: 'Job done and payment released',
          icon: Icons.celebration_rounded,
        ),
      ];

  @override
  int stepIndexForStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'on_the_way':
      case 'arrived':
        return 1;
      case 'in_progress':
      case 'termination_requested':
        return 2;
      case 'pending_client_approval':
      case 'completed':
        return 3;
      default:
        return 0;
    }
  }

  @override
  String getHeadline(String? status) {
    if (status?.toLowerCase() == 'scheduled_action_required') {
      return 'Artisan readiness update needed';
    }
    return 'Appointment confirmed for ${booking.artisan}';
  }

  @override
  String getDetailText(String? status) {
    if (status?.toLowerCase() == 'scheduled_action_required') {
      return 'Your scheduled artisan hasn\'t confirmed readiness. Review your options to choose a replacement, message them, or get an instant refund.';
    }

    final String dateStr = booking.scheduledFor != null
        ? DateTime.tryParse(booking.scheduledFor!)?.toLocal().toString().split('.').first ?? booking.date
        : booking.date;

    return 'Your booking is locked in for $dateStr. The artisan will notify you 2 hours before departure on the scheduled day.';
  }
}
