import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:skycast/core/constants/api_config.dart';
import 'package:skycast/data/models/location_model.dart';

class LocationService {
  static const String _storageKey = 'saved_locations';
  static const String _listUrl = '${ApiConfig.locationsBase}/list.php';
  static const String _addUrl = '${ApiConfig.locationsBase}/add.php';
  static const String _deleteUrl = '${ApiConfig.locationsBase}/delete.php';
  static const int _timeoutSeconds = 15;

  Future<List<LocationModel>> getSavedLocations(int userId) async {
    try {
      final remote = await _fetchRemoteLocations(userId);
      await _cacheLocations(remote);
      return remote;
    } catch (_) {
      return _getLocalLocations(userId);
    }
  }

  Future<LocationModel?> saveLocation(LocationModel location) async {
    final saved = await _saveRemoteLocation(location);
    final userId = location.userId;
    final locations = await getSavedLocations(userId);
    await _cacheLocations(locations);
    return saved;
  }

  /// Returns the saved [LocationModel] for [cityName] if it exists, or null.
  Future<LocationModel?> checkIfSaved(String cityName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? jsonList = prefs.getStringList(_storageKey);
      if (jsonList == null) return null;
      final all = jsonList
          .map((item) => LocationModel.fromJson(jsonDecode(item)))
          .toList();
      final match = all.where(
        (loc) => loc.cityName.toLowerCase() == cityName.toLowerCase(),
      );
      return match.isNotEmpty ? match.first : null;
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteLocation(int id) async {
    await _deleteRemoteLocation(id);
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = prefs.getStringList(_storageKey) ?? [];
    final List<LocationModel> models = jsonList
        .map((item) => LocationModel.fromJson(jsonDecode(item)))
        .toList();
    models.removeWhere((loc) => (loc.id ?? -1) == id);
    final List<String> updatedJsonList = models
        .map((loc) => jsonEncode(loc.toJsonWithId()))
        .toList();
    await prefs.setStringList(_storageKey, updatedJsonList);
  }

  Future<List<LocationModel>> _fetchRemoteLocations(int userId) async {
    final uri = Uri.parse('$_listUrl?user_id=$userId');
    final response = await _getWithRedirect(uri.toString());
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data.map((e) => LocationModel.fromJson(e)).toList();
      }
      return [];
    }
    throw Exception('Failed to fetch locations (${response.statusCode})');
  }

  Future<LocationModel?> _saveRemoteLocation(LocationModel location) async {
    final response = await _postWithRedirect(_addUrl, location.toJson());

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data['id'] != null) {
        return LocationModel(
          id: int.tryParse(data['id'].toString()),
          userId: location.userId,
          cityName: location.cityName,
          latitude: location.latitude,
          longitude: location.longitude,
        );
      }
      return location;
    }
    if (response.statusCode == 409) return null;
    throw Exception('Failed to save location (${response.statusCode})');
  }

  Future<void> _deleteRemoteLocation(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id') ?? 0;
    final response = await _postWithRedirect(_deleteUrl, {
      'id': id,
      'user_id': userId,
    });
    if (response.statusCode == 200) return;
    throw Exception('Failed to delete location (${response.statusCode})');
  }

  Future<http.Response> _getWithRedirect(
    String url, {
    int redirectCount = 0,
  }) async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: _timeoutSeconds));

    if (_isRedirect(response) &&
        response.headers['location'] != null &&
        redirectCount < 1) {
      final location = response.headers['location']!;
      final newUrl = Uri.parse(url).resolve(location).toString();
      return _getWithRedirect(newUrl, redirectCount: redirectCount + 1);
    }
    return response;
  }

  Future<http.Response> _postWithRedirect(
    String url,
    Map<String, dynamic> body, {
    int redirectCount = 0,
  }) async {
    final response = await http
        .post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: _timeoutSeconds));

    if (_isRedirect(response) &&
        response.headers['location'] != null &&
        redirectCount < 1) {
      final location = response.headers['location']!;
      final newUrl = Uri.parse(url).resolve(location).toString();
      return _postWithRedirect(
        newUrl,
        body,
        redirectCount: redirectCount + 1,
      );
    }
    return response;
  }

  bool _isRedirect(http.Response response) {
    final code = response.statusCode;
    return code == 301 || code == 302 || code == 307 || code == 308;
  }

  Future<List<LocationModel>> _getLocalLocations(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? jsonList = prefs.getStringList(_storageKey);
      if (jsonList == null) return [];
      return jsonList
          .map((item) => LocationModel.fromJson(jsonDecode(item)))
          .where((loc) => loc.userId == userId)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _cacheLocations(List<LocationModel> locations) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList =
        locations.map((loc) => jsonEncode(loc.toJsonWithId())).toList();
    await prefs.setStringList(_storageKey, jsonList);
  }

  /// Gets the current device position. Returns null if permission is denied.
  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition();
  }

  /// Gets the city name from latitude and longitude.
  Future<String?> getCityNameFromCoords(double lat, double lon) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        return placemarks.first.locality ?? placemarks.first.name;
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}

extension LocationModelExt on LocationModel {
  // Helper to include ID in JSON for local storage
  Map<String, dynamic> toJsonWithId() {
    final map = toJson();
    map['id'] = id;
    return map;
  }
}
