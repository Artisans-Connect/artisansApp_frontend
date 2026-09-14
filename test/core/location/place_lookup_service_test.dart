import 'package:flutter_test/flutter_test.dart';
import 'package:artisans_app/core/location/place_lookup_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlaceLookupService', () {
    test('isConfigured evaluates to true if Express API base URL or Google Maps key is set', () {
      expect(PlaceLookupService.instance.isConfigured, isTrue);
    });

    test('search returns empty list for short inputs without throwing', () async {
      final resEmpty = await PlaceLookupService.instance.search('');
      expect(resEmpty, isEmpty);

      final resSingle = await PlaceLookupService.instance.search('k');
      expect(resSingle, isEmpty);

      final resSpaces = await PlaceLookupService.instance.search('   ');
      expect(resSpaces, isEmpty);
    });

    test('details returns null for empty placeId without throwing', () async {
      final res = await PlaceLookupService.instance.details('');
      expect(res, isNull);
    });
  });
}
