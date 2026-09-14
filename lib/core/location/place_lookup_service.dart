import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'package:artisans_app/core/constants/app_constants.dart';
import 'package:artisans_app/core/network/api_client.dart';

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.description,
  });

  final String placeId;
  final String description;
}

class PlaceLookupResult {
  const PlaceLookupResult({
    required this.position,
    required this.address,
  });

  final LatLng position;
  final String address;
}

class PlaceLookupService {
  static final PlaceLookupService instance = PlaceLookupService._();
  PlaceLookupService._();

  static const String _directBaseUrl = 'https://maps.googleapis.com/maps/api';

  bool get isConfigured =>
      AppConstants.expressApiBaseUrl.isNotEmpty ||
      AppConstants.googleMapsApiKey.isNotEmpty;

  Future<List<PlaceSuggestion>> search(String query) async {
    final String trimmed = query.trim();
    if (trimmed.length < 2) return <PlaceSuggestion>[];

    // 1. Production Recommended: Query through backend proxy
    // Solves browser CORS on Web/PWA, avoids leaking API key, uses server caching.
    try {
      final dynamic res = await ApiClient.instance.get(
        '/places/autocomplete?input=${Uri.encodeComponent(trimmed)}',
      );
      if (res is List) {
        final List<PlaceSuggestion> results = res
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> item) => PlaceSuggestion(
                  placeId: (item['place_id'] ?? '').toString(),
                  description: (item['description'] ?? '').toString(),
                ))
            .where((PlaceSuggestion s) =>
                s.placeId.isNotEmpty && s.description.isNotEmpty)
            .toList();
        if (results.isNotEmpty || kIsWeb) {
          return results;
        }
      }
    } catch (e) {
      debugPrint('PlaceLookupService backend proxy autocomplete error: $e');
      if (kIsWeb) return <PlaceSuggestion>[];
    }

    // 2. Direct fallback (native mobile only; web will fail with CORS)
    if (AppConstants.googleMapsApiKey.isEmpty) return <PlaceSuggestion>[];

    try {
      final Uri uri = Uri.parse('$_directBaseUrl/place/autocomplete/json').replace(
        queryParameters: <String, String>{
          'input': trimmed,
          'key': AppConstants.googleMapsApiKey,
          'components': 'country:gh',
        },
      );
      final http.Response response = await http.get(uri);
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return <PlaceSuggestion>[];
      final dynamic predictions = decoded['predictions'];
      if (predictions is! List) return <PlaceSuggestion>[];
      return predictions
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> item) => PlaceSuggestion(
              placeId: (item['place_id'] ?? '').toString(),
              description: (item['description'] ?? '').toString(),
            ),
          )
          .where((PlaceSuggestion item) =>
              item.placeId.isNotEmpty && item.description.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('PlaceLookupService direct autocomplete error: $e');
      return <PlaceSuggestion>[];
    }
  }

  Future<PlaceLookupResult?> details(String placeId) async {
    final String trimmed = placeId.trim();
    if (trimmed.isEmpty) return null;

    // 1. Try Backend Proxy
    try {
      final dynamic res = await ApiClient.instance.get(
        '/places/details?place_id=${Uri.encodeComponent(trimmed)}',
      );
      if (res is Map<String, dynamic>) {
        final dynamic pos = res['position'];
        final double? lat = (pos?['lat'] as num?)?.toDouble();
        final double? lng = (pos?['lng'] as num?)?.toDouble();
        final String address = (res['address'] ?? '').toString();
        if (lat != null && lng != null) {
          return PlaceLookupResult(
            position: LatLng(lat, lng),
            address: address,
          );
        }
      }
    } catch (e) {
      debugPrint('PlaceLookupService backend proxy details error: $e');
      if (kIsWeb) return null;
    }

    // 2. Direct fallback (native mobile only)
    if (AppConstants.googleMapsApiKey.isEmpty) return null;

    try {
      final Uri uri = Uri.parse('$_directBaseUrl/place/details/json').replace(
        queryParameters: <String, String>{
          'place_id': trimmed,
          'fields': 'formatted_address,geometry',
          'key': AppConstants.googleMapsApiKey,
        },
      );
      final http.Response response = await http.get(uri);
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final dynamic result = decoded['result'];
      if (result is! Map<String, dynamic>) return null;
      final dynamic location = result['geometry']?['location'];
      if (location is! Map<String, dynamic>) return null;
      final double? lat = (location['lat'] as num?)?.toDouble();
      final double? lng = (location['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;
      return PlaceLookupResult(
        position: LatLng(lat, lng),
        address: (result['formatted_address'] ?? '').toString(),
      );
    } catch (e) {
      debugPrint('PlaceLookupService direct details error: $e');
      return null;
    }
  }

  Future<String?> reverseGeocode(LatLng position) async {
    // 1. Try Backend Proxy
    try {
      final dynamic res = await ApiClient.instance.get(
        '/places/reverse-geocode?lat=${position.latitude}&lng=${position.longitude}',
      );
      if (res is Map<String, dynamic>) {
        final String address = (res['formatted_address'] ?? '').toString();
        if (address.isNotEmpty) return address;
      }
    } catch (e) {
      debugPrint('PlaceLookupService backend proxy reverseGeocode error: $e');
      if (kIsWeb) return null;
    }

    // 2. Direct fallback (native mobile only)
    if (AppConstants.googleMapsApiKey.isEmpty) return null;

    try {
      final Uri uri = Uri.parse('$_directBaseUrl/geocode/json').replace(
        queryParameters: <String, String>{
          'latlng': '${position.latitude},${position.longitude}',
          'key': AppConstants.googleMapsApiKey,
        },
      );
      final http.Response response = await http.get(uri);
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final dynamic results = decoded['results'];
      if (results is! List || results.isEmpty) return null;
      final dynamic first = results.first;
      if (first is! Map<String, dynamic>) return null;
      final String address = (first['formatted_address'] ?? '').toString();
      return address.isEmpty ? null : address;
    } catch (e) {
      debugPrint('PlaceLookupService direct reverseGeocode error: $e');
      return null;
    }
  }

  Future<String?> reverseGeocodeToCity(LatLng position) async {
    // 1. Try Backend Proxy
    try {
      final dynamic res = await ApiClient.instance.get(
        '/places/reverse-geocode?lat=${position.latitude}&lng=${position.longitude}',
      );
      if (res is Map<String, dynamic>) {
        final String? city = res['city'] as String?;
        if (city != null && city.isNotEmpty) return city;
        final String? address = res['formatted_address'] as String?;
        if (address != null && address.isNotEmpty) {
          final List<String> parts = address.split(',');
          if (parts.length >= 2) {
            return parts[parts.length - 2].trim();
          }
          return parts.first.trim();
        }
      }
    } catch (e) {
      debugPrint('PlaceLookupService backend proxy reverseGeocodeToCity error: $e');
      if (kIsWeb) return null;
    }

    // 2. Direct fallback (native mobile only)
    if (AppConstants.googleMapsApiKey.isEmpty) return null;

    try {
      final Uri uri = Uri.parse('$_directBaseUrl/geocode/json').replace(
        queryParameters: <String, String>{
          'latlng': '${position.latitude},${position.longitude}',
          'key': AppConstants.googleMapsApiKey,
        },
      );
      final http.Response response = await http.get(uri);
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final dynamic results = decoded['results'];
      if (results is! List || results.isEmpty) return null;

      for (final dynamic result in results) {
        if (result is! Map<String, dynamic>) continue;
        final dynamic components = result['address_components'];
        if (components is! List) continue;

        String? locality;
        String? adminArea2;
        String? adminArea1;

        for (final dynamic comp in components) {
          if (comp is! Map<String, dynamic>) continue;
          final dynamic types = comp['types'];
          if (types is! List) continue;

          if (types.contains('locality')) {
            locality = comp['long_name'] as String?;
          } else if (types.contains('administrative_area_level_2')) {
            adminArea2 = comp['long_name'] as String?;
          } else if (types.contains('administrative_area_level_1')) {
            adminArea1 = comp['long_name'] as String?;
          }
        }

        final String? city = locality ?? adminArea2 ?? adminArea1;
        if (city != null && city.isNotEmpty) {
          return city;
        }
      }

      final dynamic first = results.first;
      if (first is Map<String, dynamic>) {
        final String address = (first['formatted_address'] ?? '').toString();
        if (address.isNotEmpty) {
          final List<String> parts = address.split(',');
          if (parts.length >= 2) {
            return parts[parts.length - 2].trim();
          }
          return parts.first.trim();
        }
      }
      return null;
    } catch (e) {
      debugPrint('PlaceLookupService direct reverseGeocodeToCity error: $e');
      return null;
    }
  }
}
