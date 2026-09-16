import 'package:artisans_app/features/client/presentation/models/client_job_draft.dart';
import 'package:artisans_app/features/client/presentation/models/job_post_wizard_step.dart';
import 'package:artisans_app/features/client/presentation/screens/job_post_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClientJobDraft Adaptive Capabilities', () {
    test('defaults to fixed_scope and home_visit', () {
      final draft = ClientJobDraft();
      expect(draft.jobArchetype, 'fixed_scope');
      expect(draft.serviceMode, 'home_visit');
      expect(draft.isFixedScope, isTrue);
      expect(draft.isDiagnostic, isFalse);
      expect(draft.isCustomBuild, isFalse);
      expect(draft.displayArchetype, 'Fixed-Scope Task');
      expect(draft.displayServiceMode, 'Home / Site Visit');
    });

    test('correctly serializes diagnostic inspection payload', () {
      final draft = ClientJobDraft.fromMap({
        'jobArchetype': 'diagnostic',
        'serviceMode': 'home_visit',
        'diagnosticFee': 40.0,
        'title': 'AC making strange vibrating noise',
        'description': 'The unit turns on but makes a loud rattling sound and does not cool.',
        'categoryId': 'cat-appliance-repair',
        'subcategoryId': 'sub-ac-repair',
        'locationAddress': 'KNUST Campus, Hall 7',
        'locationLat': 6.6732,
        'locationLng': -1.5678,
        'urgency': 'asap',
        'landmarkDescription': 'Directly opposite Brunei Complex',
      });

      expect(draft.isDiagnostic, isTrue);
      expect(draft.displayArchetype, 'Inspection / Diagnostic Visit');
      expect(draft.displayServiceMode, 'Home / Site Visit');
      expect(draft.landmarkDescription, 'Directly opposite Brunei Complex');

      final payload = draft.toCreateJobPayload();
      expect(payload['job_archetype'], 'diagnostic');
      expect(payload['service_type'], 'home_visit');
      expect(payload['diagnostic_fee'], 40.0);
      expect(payload['landmark_description'], 'Directly opposite Brunei Complex');
      expect(payload['title'], 'AC making strange vibrating noise');
    });

    test('serializes workshop drop-off mode and milestone payload', () {
      final draft = ClientJobDraft();
      draft.merge({
        'jobArchetype': 'custom_build',
        'serviceMode': 'workshop',
        'landmarkDescription': 'Next to Anloga Wood Market, Kumasi',
        'archetypePayload': {
          'milestone_stages': ['Timber Sourcing', 'Frame Construction', 'Finishing & Polish'],
        },
        'title': 'Custom 6-seater Mahogany Dining Set',
        'description': 'Handcrafted dining table and chairs with traditional Adinkra wood carvings.',
        'categoryId': 'cat-carpentry',
        'locationAddress': 'Anloga, Kumasi',
        'locationLat': 6.6900,
        'locationLng': -1.6100,
      });

      expect(draft.isCustomBuild, isTrue);
      expect(draft.displayArchetype, 'Custom Build & Fabrication');
      expect(draft.displayServiceMode, 'Drop-off at Workshop');
      expect(draft.landmarkDescription, 'Next to Anloga Wood Market, Kumasi');

      final payload = draft.toCreateJobPayload();
      expect(payload['job_archetype'], 'custom_build');
      expect(payload['service_type'], 'workshop');
      expect(payload['landmark_description'], 'Next to Anloga Wood Market, Kumasi');
      expect(payload['archetype_payload'], isNotNull);
      final dynamic archetypeData = payload['archetype_payload'];
      expect(archetypeData['milestone_stages'], hasLength(3));
    });

    test('validates details step required fields', () {
      final draft = ClientJobDraft();
      expect(draft.isValidForStep(JobPostWizardStep.details), isFalse);

      draft.merge({'title': 'Fix pipe'});
      expect(draft.isValidForStep(JobPostWizardStep.details), isFalse);

      draft.merge({'description': 'Short'});
      expect(draft.isValidForStep(JobPostWizardStep.details), isFalse);

      draft.merge({'description': 'This description is more than twenty characters long.'});
      expect(draft.isValidForStep(JobPostWizardStep.details), isTrue);
    });

    test('validates locationSchedule step and requires preferredDate if scheduled', () {
      final draft = ClientJobDraft.fromMap({
        'address': 'Ayeduase Gate, Kumasi',
        'locationLat': 6.6732,
        'locationLng': -1.5678,
        'urgency': 'asap',
      });
      expect(draft.isValidForStep(JobPostWizardStep.locationSchedule), isTrue);

      // Switch to scheduled without preferredDate
      draft.merge({'urgency': 'scheduled'});
      expect(draft.isValidForStep(JobPostWizardStep.locationSchedule), isFalse);

      // Add preferredDate
      draft.merge({'preferredDate': DateTime.now().add(const Duration(days: 2))});
      expect(draft.isValidForStep(JobPostWizardStep.locationSchedule), isTrue);
    });

    test('scheduled ISO payload generation only triggers when urgency is scheduled', () {
      final draft = ClientJobDraft.fromMap({
        'categoryId': 'cat-1',
        'title': 'Leaking Sink',
        'description': 'Kitchen sink is leaking under the basin',
        'address': 'Ayeduase Gate, Kumasi',
        'locationLat': 6.6732,
        'locationLng': -1.5678,
        'urgency': 'asap',
        'preferredDate': DateTime.now().add(const Duration(days: 2)),
      });

      final asapPayload = draft.toCreateJobPayload();
      expect(asapPayload['job_mode'], 'asap');
      expect(asapPayload.containsKey('scheduled_for'), isFalse);

      draft.merge({'urgency': 'scheduled'});
      final scheduledPayload = draft.toCreateJobPayload();
      expect(scheduledPayload['job_mode'], 'scheduled');
      expect(scheduledPayload['scheduled_for'], isNotNull);
    });
  });

  group('JobPostDetailsScreen Adaptive UI Widgets', () {
    testWidgets('renders archetype selection cards and allows switching to diagnostic',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: JobPostDetailsScreen(
            jobData: <String, dynamic>{
              'categoryName': 'Electrical',
            },
          ),
        ),
      );
      await tester.pump();

      // Archetype options are visible
      expect(find.text('What kind of job is this?'), findsOneWidget);
      expect(find.text('Standard / Known Fix'), findsOneWidget);
      expect(find.text('Inspection / Diagnostic Visit'), findsOneWidget);
      expect(find.text('Custom Build & Milestone Project'), findsOneWidget);

      // Initially, Diagnostic callout banner is not visible
      expect(
        find.textContaining('Diagnostic Visit: You only pay a GH₵40'),
        findsNothing,
      );

      // Switch to Diagnostic Inspection
      await tester.tap(find.text('Inspection / Diagnostic Visit'));
      await tester.pump();

      // Diagnostic banner should now be visible
      expect(
        find.textContaining('Diagnostic Visit: You only pay a GH₵40'),
        findsOneWidget,
      );
    });

    testWidgets('suggestion chip switches archetype to Diagnostic Inspection',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: JobPostDetailsScreen(
            jobData: <String, dynamic>{
              'categoryName': 'Plumbing',
              'jobArchetype': 'fixed_scope',
            },
          ),
        ),
      );
      await tester.pump();

      // The chip should be visible when in fixed_scope
      final chipFinder = find.text('Not sure of the cause? Switch to Inspection Visit');
      expect(chipFinder, findsOneWidget);

      // Ensure visible and tap the suggestion chip
      await tester.ensureVisible(chipFinder);
      await tester.tap(chipFinder);
      await tester.pump();

      // Should now show the diagnostic banner
      expect(
        find.textContaining('Diagnostic Visit: You only pay a GH₵40'),
        findsOneWidget,
      );

      // The chip should now disappear since diagnostic is active
      expect(find.text('Not sure of the cause? Switch to Inspection Visit'), findsNothing);
    });

    testWidgets('adapts title suggestions and hint text based on selected archetype',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: JobPostDetailsScreen(
            jobData: <String, dynamic>{
              'categoryName': 'Electrical & Power',
              'subcategoryName': 'Generator Repair & Service',
              'jobArchetype': 'fixed_scope',
            },
          ),
        ),
      );
      await tester.pump();

      // Fixed scope suggestions (cleaned "Generator Repair & Service" -> "Generator")
      expect(find.text('Repair / fix Generator'), findsOneWidget);
      expect(find.text('Install or replace Generator'), findsOneWidget);

      // Switch to Diagnostic Inspection
      await tester.tap(find.text('Inspection / Diagnostic Visit'));
      await tester.pump();

      // Suggestions should now be diagnostic
      expect(find.text('Inspect & diagnose Generator issue'), findsOneWidget);
      expect(find.text('Troubleshoot fault / noise in Generator'), findsOneWidget);

      // Tap one of the diagnostic suggestion chips to fill the title field
      await tester.tap(find.text('Inspect & diagnose Generator issue'));
      await tester.pump();

      expect(
        find.widgetWithText(TextField, 'Inspect & diagnose Generator issue'),
        findsOneWidget,
      );

      // Switch to Custom Build
      await tester.tap(find.text('Custom Build & Milestone Project'));
      await tester.pump();

      // Suggestions should now be custom build
      expect(find.text('Custom build & fabricate new Generator'), findsOneWidget);
      expect(find.text('Design & make bespoke Generator'), findsOneWidget);
    });
  });
}
