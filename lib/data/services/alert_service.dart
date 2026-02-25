import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:skycast/data/models/alert_model.dart';
import 'package:flutter/foundation.dart';

class AlertService {
  static const String _baseUrl = 'https://weatherapi-com.p.rapidapi.com/alerts.json';
  static const String _rapidApiKey = 'a4562bc4d6msh4018c82e4a7b994p1abcb8jsnaed9758806d5';
  static const String _rapidApiHost = 'weatherapi-com.p.rapidapi.com';

  Future<List<AlertModel>> getAlerts(String city) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?q=$city'),
        headers: {
          'X-Rapidapi-Key': _rapidApiKey,
          'X-Rapidapi-Host': _rapidApiHost,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data.containsKey('alerts')) {
            // "alerts" field contains a list named "alert" usually or just the list?
            // WeatherAPI docs say: root object contains 'alerts' array.
            // Wait, looking at docs: response is Object -> alerts -> alert: [list]
            // Let's handle both structures safely.
            
            // Check if 'alerts' is a List (some APIs) or Object with 'alert' list (WeatherAPI)
            final alertsData = data['alerts'];
            List<dynamic> list = [];
            
            if (alertsData is List) {
                list = alertsData;
            } else if (alertsData is Map<String, dynamic> && alertsData.containsKey('alert')) {
                list = alertsData['alert'] as List<dynamic>; // Cast safely
            } else {
                 return []; // No alerts format recognized or empty
            }

            return list.map((json) => AlertModel.fromJson(json)).toList();
        }
        return [];
      } else {
        throw Exception('Failed to load alerts: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching alerts: $e');
      // Return empty list on error to not crash UI
      return []; 
    }
  }
}
