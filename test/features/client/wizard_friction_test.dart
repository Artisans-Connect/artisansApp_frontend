import 'package:artisans_app/features/client/presentation/screens/job_post_category_screen.dart';
import 'package:artisans_app/features/client/presentation/screens/job_post_details_screen.dart';
import 'package:artisans_app/features/client/presentation/screens/job_post_location_schedule_screen.dart';
import 'package:artisans_app/features/client/presentation/screens/job_post_subcategory_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JobPostCategoryScreen Friction Eliminators', () {
    testWidgets('renders search bar and filters categories dynamically',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: JobPostCategoryScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Search field is present
      final searchFinder = find.widgetWithText(
        TextField,
        'Search services (e.g. plumbing, wiring, mechanic)…',
      );
      expect(searchFinder, findsOneWidget);

      // Verify category items are visible without an 8-item cap "See more" button
      expect(find.text('See more categories'), findsNothing);

      // Search for Plumbing
      await tester.enterText(searchFinder, 'Plumbing');
      await tester.pump();

      expect(find.text('Plumbing & Water Systems'), findsOneWidget);

      // Search for nonexistent term to verify empty search state
      await tester.enterText(searchFinder, 'NonExistentServiceXYZ');
      await tester.pump();

      expect(
        find.textContaining('No category matching "NonExistentServiceXYZ"'),
        findsOneWidget,
      );
      expect(find.text('Clear search'), findsOneWidget);

      // Clear search restores all
      await tester.tap(find.text('Clear search'));
      await tester.pump();

      expect(find.text('Plumbing & Water Systems'), findsOneWidget);
    });
  });

  group('JobPostSubcategoryScreen Fallback & Resilience', () {
    testWidgets('always displays General / Other fallback card and allows selection',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: JobPostSubcategoryScreen(
            jobData: {
              'categoryId': 'plumbing_water',
              'categoryName': 'Plumbing & Water Systems',
              'categorySubcategories': [
                {
                  'id': 'plumber',
                  'name': 'Plumber',
                  'description': 'Pipe repair and installation',
                },
              ],
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Specific trade is visible
      expect(find.text('Plumber'), findsOneWidget);

      // Fallback card is always present
      final fallbackCardFinder =
          find.text('General / Other Plumbing & Water Systems Work');
      expect(fallbackCardFinder, findsOneWidget);

      // Select fallback card
      await tester.tap(fallbackCardFinder);
      await tester.pump();

      // Verify Next button becomes enabled
      final nextButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Next'),
      );
      expect(nextButton.onPressed, isNotNull);
    });

    testWidgets('shows helpful fallback message when search yields 0 items',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: JobPostSubcategoryScreen(
            jobData: {
              'categoryId': 'plumbing_water',
              'categoryName': 'Plumbing',
              'categorySubcategories': [
                {
                  'id': 'plumber',
                  'name': 'Plumber',
                  'description': 'Pipe repair',
                },
              ],
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final searchFinder = find.widgetWithText(TextField, 'Search service types…');
      await tester.enterText(searchFinder, 'Welding');
      await tester.pump();

      // Should show helpful empty state
      expect(find.text('No trade matching "Welding"'), findsOneWidget);

      // Fallback card remains selectable
      expect(find.text('General / Other Plumbing Work'), findsOneWidget);
    });
  });

  group('JobPostDetailsScreen Archetype Media Guidance', () {
    testWidgets('adapts photo hint based on selected archetype',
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
            jobData: {
              'categoryName': 'Electrical',
              'jobArchetype': 'fixed_scope',
            },
          ),
        ),
      );
      await tester.pump();

      // Fixed scope photo hint
      expect(
        find.text(
            'Add photos of the item and workspace to help artisans assess the job (optional).'),
        findsOneWidget,
      );

      // Switch to Diagnostic
      await tester.tap(find.text('Inspection / Diagnostic Visit'));
      await tester.pump();

      expect(
        find.textContaining(
            'Photos of the error lights, leaking spot, or equipment nameplate'),
        findsOneWidget,
      );

      // Switch to Custom Build
      await tester.tap(find.text('Custom Build & Milestone Project'));
      await tester.pump();

      expect(
        find.textContaining('Include inspiration photos, sketches, or room measurements'),
        findsOneWidget,
      );
    });
  });

  group('JobPostLocationScheduleScreen Intelligent Defaults', () {
    testWidgets('defaults custom_build archetype to flexible bidding urgency',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: JobPostLocationScheduleScreen(
            jobData: {
              'jobArchetype': 'custom_build',
              'locationLat': 6.6732,
              'locationLng': -1.5678,
              'address': 'KNUST Campus, Kumasi',
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Flexible tile should be pre-selected for custom_build
      expect(find.text('Flexible / Bidding'), findsOneWidget);

      // Switch to Drop-off at Workshop
      await tester.tap(find.text('Drop-off at Workshop'));
      await tester.pump();

      // Landmark label should adapt for workshop mode
      expect(find.text('Nearby landmark / neighborhood'), findsOneWidget);
    });
  });
}
