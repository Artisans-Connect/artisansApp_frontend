import 'package:flutter_test/flutter_test.dart';
import 'package:artisans_app/features/client/presentation/models/client_booking.dart';
import 'package:artisans_app/features/client/presentation/strategies/tracking_strategy.dart';
import 'package:artisans_app/features/client/presentation/strategies/home_visit_tracking_strategy.dart';
import 'package:artisans_app/features/client/presentation/strategies/workshop_tracking_strategy.dart';
import 'package:artisans_app/features/client/presentation/strategies/pickup_delivery_tracking_strategy.dart';
import 'package:artisans_app/features/client/presentation/strategies/scheduled_tracking_strategy.dart';

void main() {
  group('TrackingStrategy Zero-Leakage Tests', () {
    test('Resolves HomeVisitTrackingStrategy for standard on-site job', () {
      const booking = ClientBooking(
        id: 'job-1',
        title: 'Fix kitchen pipe',
        artisan: 'Kwame Mensah',
        profession: 'Plumber',
        status: ClientBookingStatus.accepted,
        date: 'Today',
        amount: 'GHS 120',
        backendStatus: 'on_the_way',
        serviceMode: 'home_visit',
      );

      final strategy = TrackingStrategy.forBooking(booking);
      expect(strategy, isA<HomeVisitTrackingStrategy>());
      expect(strategy.hasLiveEnRouteTracking, isTrue);
      expect(strategy.getSteps().length, 5);
      expect(strategy.stepIndexForStatus('on_the_way'), 1);
      expect(strategy.getHeadline('on_the_way'), 'Artisan is on the way');
    });

    test('Resolves WorkshopTrackingStrategy for workshop drop-off job', () {
      const booking = ClientBooking(
        id: 'job-2',
        title: 'Laptop screen replacement',
        artisan: 'Kofi Tech',
        profession: 'Computer Technician',
        status: ClientBookingStatus.accepted,
        date: 'Today',
        amount: 'GHS 250',
        backendStatus: 'arrived',
        serviceMode: 'workshop',
        workshopAddress: 'Shop 12, Suame Magazine, Kumasi',
      );

      final strategy = TrackingStrategy.forBooking(booking);
      expect(strategy, isA<WorkshopTrackingStrategy>());
      expect(strategy.hasLiveEnRouteTracking, isFalse);
      expect(strategy.getSteps().length, 5);
      expect(strategy.getSteps()[0].title, 'Ready for Drop-off');
      expect(strategy.getSteps()[1].title, 'Item Received');
      expect(strategy.stepIndexForStatus('arrived'), 1);
      expect(strategy.getHeadline('arrived'), 'Item received at workshop');
      expect(strategy.stepIndexForStatus('pending_client_approval'), 3);
      expect(strategy.getSteps()[3].title, 'Ready for Pickup');
    });

    test('Resolves PickupDeliveryTrackingStrategy for pickup & delivery job', () {
      const booking = ClientBooking(
        id: 'job-3',
        title: 'Suit tailoring & adjustment',
        artisan: 'Akosua Fashion',
        profession: 'Tailor',
        status: ClientBookingStatus.accepted,
        date: 'Today',
        amount: 'GHS 180',
        backendStatus: 'in_progress',
        serviceMode: 'pickup_delivery',
      );

      final strategy = TrackingStrategy.forBooking(booking);
      expect(strategy, isA<PickupDeliveryTrackingStrategy>());
      expect(strategy.getSteps().length, 5);
      expect(strategy.getSteps()[0].title, 'Pickup Transit');
      expect(strategy.getSteps()[3].title, 'Return Delivery');
      expect(strategy.stepIndexForStatus('in_progress'), 2);
    });

    test('Resolves ScheduledTrackingStrategy for scheduled confirmed job before activation', () {
      const booking = ClientBooking(
        id: 'job-4',
        title: 'Deep house cleaning',
        artisan: 'CleanPro Kumasi',
        profession: 'Cleaner',
        status: ClientBookingStatus.accepted,
        date: 'Saturday',
        amount: 'GHS 300',
        backendStatus: 'scheduled_confirmed',
        jobMode: 'scheduled',
        scheduledFor: '2026-09-20T09:00:00Z',
      );

      final strategy = TrackingStrategy.forBooking(booking);
      expect(strategy, isA<ScheduledTrackingStrategy>());
      expect(strategy.hasLiveEnRouteTracking, isFalse);
      expect(strategy.getSteps().length, 4);
      expect(strategy.getSteps()[0].title, 'Appointment Confirmed');
      expect(strategy.getHeadline('scheduled_confirmed'), contains('CleanPro Kumasi'));
    });

    test('Resolves ScheduledTrackingStrategy for scheduled_action_required without leaking to home_visit', () {
      const booking = ClientBooking(
        id: 'job-5',
        title: 'Generator repair',
        artisan: 'Mensa Power',
        profession: 'Electrician',
        status: ClientBookingStatus.accepted,
        date: 'Today',
        amount: 'GHS 200',
        backendStatus: 'scheduled_action_required',
        jobMode: 'scheduled',
        scheduledFor: '2026-09-16T14:00:00Z',
      );

      final strategy = TrackingStrategy.forBooking(booking);
      expect(strategy, isA<ScheduledTrackingStrategy>());
      expect(strategy.hasLiveEnRouteTracking, isFalse);
      expect(strategy.getHeadline('scheduled_action_required'), 'Artisan readiness update needed');
      expect(strategy.getDetailText('scheduled_action_required'), contains('hasn\'t confirmed readiness'));
    });
  });
}
