import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:skycast/data/models/weather_model.dart';
import 'package:skycast/core/utils/weather_code_mapper.dart';
import 'package:skycast/data/services/alert_service.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1';
  static const String _geocodingUrl = 'https://geocoding-api.open-meteo.com/v1';

  // Helper method for GET requests
  Future<dynamic> _get(String url) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to load data: ${response.statusCode} ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> _getCoordinates(String city) async {
    final url =
        '$_geocodingUrl/search?name=$city&count=1&language=en&format=json';
    final data = await _get(url);
    if (data['results'] != null && (data['results'] as List).isNotEmpty) {
      return data['results'][0];
    } else {
      throw Exception('City not found: $city');
    }
  }

  // 1. Current / Realtime
  Future<WeatherModel> getCurrentWeather(String city) async {
    final forecastData = await getForecast(city, days: 1);
    return WeatherModel.fromJson(forecastData);
  }

  // 2. Forecast (Primary method for Home Screen to get Weather + Alerts)
  Future<Map<String, dynamic>> getForecast(String city, {int days = 7}) async {
    try {
      final locData = await _getCoordinates(city);
      final double lat = locData['latitude'];
      final double lon = locData['longitude'];
      final String name = locData['name'];

      final url =
          '$_baseUrl/forecast?latitude=$lat&longitude=$lon'
          '&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,wind_speed_10m,wind_direction_10m,wind_gusts_10m,precipitation,rain,showers,snowfall,weather_code,cloud_cover,pressure_msl,surface_pressure'
          '&hourly=temperature_2m,relative_humidity_2m,dew_point_2m,precipitation,apparent_temperature,precipitation_probability,rain,showers,snowfall,snow_depth,weather_code,pressure_msl,surface_pressure,cloud_cover,cloud_cover_low,cloud_cover_mid,cloud_cover_high,visibility,evapotranspiration,et0_fao_evapotranspiration,vapour_pressure_deficit,wind_speed_10m,wind_speed_80m,wind_speed_120m,wind_speed_180m,wind_direction_10m,wind_direction_80m,wind_direction_120m,wind_gusts_10m,wind_direction_180m,temperature_80m,temperature_120m,temperature_180m'
          '&daily=sunrise,daylight_duration,sunset,rain_sum,snowfall_sum,showers_sum,precipitation_sum,precipitation_hours,uv_index_clear_sky_max,sunshine_duration,uv_index_max,weather_code,temperature_2m_max,temperature_2m_min,apparent_temperature_max,apparent_temperature_min,wind_speed_10m_max,wind_gusts_10m_max,wind_direction_10m_dominant,shortwave_radiation_sum,et0_fao_evapotranspiration'
          '&timezone=auto&forecast_days=$days';

      final data = await _get(url);

      // Fetch real alerts using AlertService
      List<dynamic> alertsList = [];
      try {
        final alertService = AlertService();
        final alerts = await alertService.getAlerts(city);
        alertsList = alerts
            .map(
              (a) => {
                'headline': a.headline,
                'msgType': a.msgType,
                'severity': a.severity,
                'urgency': a.urgency,
                'areas': a.areas,
                'event': a.event,
                'desc': a.description,
                'instruction': a.instruction,
              },
            )
            .toList();
      } catch (e) {
        // Silently fail alerts if weather data is still available
      }

      final current = data['current'];
      final daily = data['daily'];

      final currentCode = (current?['weather_code'] as num? ?? 0).toInt();
      final currentDesc = WeatherCodeMapper.getWeatherDescription(currentCode);

      final Map<String, dynamic> adaptedCurrent = {
        'temp_c': current?['temperature_2m'] ?? 0.0,
        'temp_f': ((current?['temperature_2m'] as num? ?? 0.0) * 9 / 5 + 32),
        'is_day': current?['is_day'] ?? 1,
        'condition': {
          'text': currentDesc,
          'icon': '//cdn.weatherapi.com/weather/64x64/day/113.png',
        },
        'wind_kph': current?['wind_speed_10m'] ?? 0.0,
        'wind_mph': ((current?['wind_speed_10m'] as num? ?? 0.0) * 0.621371),
        'humidity': current?['relative_humidity_2m'] ?? 0,
        'pressure_mb': current?['surface_pressure'] ?? 1013.25,
        'pressure_in':
            ((current?['surface_pressure'] as num? ?? 1013.25) * 0.02953),
      };

      final Map<String, dynamic> adaptedLocation = {
        'name': name,
        'lat': lat,
        'lon': lon,
      };

      List<Map<String, dynamic>> forecastDays = [];
      if (daily != null && daily['time'] != null) {
        final List<dynamic> times = daily['time'];
        final List<dynamic>? tempsMax = daily['temperature_2m_max'];
        final List<dynamic>? tempsMin = daily['temperature_2m_min'];
        final List<dynamic>? weatherCodes = daily['weather_code'];

        for (int i = 0; i < times.length; i++) {
          final maxT = (tempsMax?[i] as num? ?? 0.0).toDouble();
          final minT = (tempsMin?[i] as num? ?? 0.0).toDouble();
          final avgT = (maxT + minT) / 2;
          final code = (weatherCodes?[i] as num? ?? 0).toInt();

          forecastDays.add({
            'date': times[i],
            'day': {
              'avgtemp_c': avgT,
              'maxtemp_c': maxT,
              'mintemp_c': minT,
              'weather_code': code,
              'condition': {
                'text': WeatherCodeMapper.getWeatherDescription(code),
              },
            },
          });
        }
      }

      final Map<String, dynamic> adaptedForecast = {
        'forecastday': forecastDays,
      };

      List<Map<String, dynamic>> hourlyList = [];
      final hourly = data['hourly'];
      if (hourly != null && hourly['time'] != null) {
        final List<dynamic> hTimes = hourly['time'];
        final List<dynamic> hTemps = hourly['temperature_2m'];
        final List<dynamic> hFeels = hourly['apparent_temperature'];
        final List<dynamic> hCodes = hourly['weather_code'];

        final DateTime now = DateTime.now();
        int startIndex = 0;

        for (int i = 0; i < hTimes.length; i++) {
          final time = DateTime.tryParse(hTimes[i]) ?? now;
          if (time.year == now.year &&
              time.month == now.month &&
              time.day == now.day &&
              time.hour >= now.hour) {
            startIndex = i;
            break;
          }
        }

        for (
          int i = startIndex;
          i < hTimes.length && i < startIndex + 24;
          i++
        ) {
          hourlyList.add({
            'time': hTimes[i],
            'temp_c': (hTemps[i] as num? ?? 0.0).toDouble(),
            'feels_like_c': (hFeels[i] as num? ?? 0.0).toDouble(),
            'weather_code': (hCodes[i] as num? ?? 0).toInt(),
          });
        }
      }

      final Map<String, dynamic> adaptedResponse = {
        'location': adaptedLocation,
        'current': adaptedCurrent,
        'forecast': adaptedForecast,
        'hourly': hourlyList,
        'alerts': {'alert': alertsList},
      };

      return adaptedResponse;
    } catch (e) {
      throw Exception('Error fetching weather for $city: $e');
    }
  }

  Future<List<dynamic>> searchCity(String query) async {
    if (query.length < 3) return [];
    final url =
        '$_geocodingUrl/search?name=$query&count=5&language=en&format=json';
    try {
      final data = await _get(url);
      if (data['results'] != null) {
        return (data['results'] as List).map((result) {
          return {
            'name': result['name'],
            'region': result['admin1'] ?? '',
            'country': result['country'] ?? '',
            'lat': result['latitude'],
            'lon': result['longitude'],
          };
        }).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<dynamic> getHistory(String city, String date) async => {};
  Future<dynamic> getMarine(String city, {int days = 1}) async => {};
  Future<dynamic> getFutureWeather(String city, String date) async => {};
  Future<dynamic> getTimezone(String city) async => {};
  Future<dynamic> getIpLookup(String ip) async => {};
  Future<dynamic> getAstronomy(String city, String date) async => {};
  Future<dynamic> getSports(String city) async => {};
  Future<List<dynamic>> getAlerts(String city) async => [];
}
