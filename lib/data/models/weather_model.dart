class WeatherModel {
  final double temperature;
  final double temperatureF;
  final String description;
  final String iconDetails;
  final double windSpeed;
  final double windMPH;
  final int humidity;
  final double pressureMB;
  final double pressureIN;
  final String cityName;
  final bool isDay;

  WeatherModel({
    required this.temperature,
    required this.temperatureF,
    required this.description,
    required this.iconDetails,
    required this.windSpeed,
    required this.windMPH,
    required this.humidity,
    required this.pressureMB,
    required this.pressureIN,
    required this.cityName,
    required this.isDay,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    final location = json['location'] as Map<String, dynamic>? ?? {};
    final condition = current['condition'] as Map<String, dynamic>? ?? {};

    return WeatherModel(
      temperature: (current['temp_c'] as num? ?? 0.0).toDouble(),
      temperatureF: (current['temp_f'] as num? ?? 0.0).toDouble(),
      description: condition['text'] ?? 'Unknown',
      iconDetails: condition['icon'] != null
          ? (condition['icon'].toString().startsWith('http')
                ? condition['icon']
                : 'https:${condition['icon']}')
          : 'https://cdn.weatherapi.com/weather/64x64/day/113.png',
      windSpeed: (current['wind_kph'] as num? ?? 0.0).toDouble(),
      windMPH: (current['wind_mph'] as num? ?? 0.0).toDouble(),
      humidity: (current['humidity'] as num? ?? 0).toInt(),
      pressureMB: (current['pressure_mb'] as num? ?? 1013.25).toDouble(),
      pressureIN: (current['pressure_in'] as num? ?? 29.92).toDouble(),
      cityName: location['name'] ?? 'Unknown',
      isDay: (current['is_day'] as num? ?? 1) == 1,
    );
  }
}
