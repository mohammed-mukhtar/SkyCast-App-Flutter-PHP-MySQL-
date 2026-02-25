import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/providers/settings_provider.dart';
import 'package:skycast/core/widgets/glass_container.dart';
import 'package:skycast/data/models/weather_model.dart';
import 'package:skycast/data/services/weather_service.dart';
import 'package:skycast/data/models/alert_model.dart';
import 'package:skycast/data/services/notification_service.dart';
import 'package:skycast/features/home/widgets/city_search_delegate.dart';
import 'package:skycast/features/home/screens/more_screen.dart';

import 'package:skycast/features/home/screens/radar_screen.dart';
import 'package:skycast/features/home/screens/saved_locations_screen.dart';
import 'package:skycast/data/services/locations_service.dart';
import 'package:skycast/data/models/location_model.dart';
import 'package:weather_animation/weather_animation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>> _weatherFuture;
  final WeatherService _weatherService = WeatherService();
  // final AlertService _alertService = AlertService();

  int _selectedIndex = 0;
  int _selectedForecastTab = 0; // 0 = Daily, 1 = Monthly
  Map<String, dynamic>? _currentWeatherContext;
  String _currentCity = 'Mogadishu';
  double? _currentLat;
  double? _currentLon;
  bool _isSaved = false;
  int? _savedLocationId; // Holds the ID of the saved location for unsaving
  final LocationService _locationsService = LocationService();

  @override
  void initState() {
    super.initState();
    // Default fallback coordinates
    _currentLat = 2.0469;
    _currentLon = 45.3182;
    // Initialize _weatherFuture synchronously to avoid LateInitializationError
    _fetchData('Mogadishu');

    // Check if we should ask for location
    _checkLocationAskStatus();
  }

  Future<void> _checkLocationAskStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAsked = prefs.getBool('has_asked_location') ?? false;

    if (!mounted) return;
    if (!hasAsked) {
      // Small delay to let the screen settle
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _showLocationPrompt(prefs);
        }
      });
    } else {
      // Previously asked, just try to initialize if permission was already granted
      _initializeLocation();
    }
  }

  void _showLocationPrompt(SharedPreferences prefs) {
    final languageProvider = context.read<LanguageProvider>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: GlassContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 60,
                color: AppColors.accentAmber,
              ),
              const SizedBox(height: 20),
              Text(
                languageProvider.translate('enable_location'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                languageProvider.translate('location_desc'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        await prefs.setBool('has_asked_location', true);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                      },
                      child: Text(
                        languageProvider.translate('deny'),
                        style: const TextStyle(color: Colors.white38),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await prefs.setBool('has_asked_location', true);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        _initializeLocation();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentAmber,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(languageProvider.translate('allow')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _initializeLocation() async {
    try {
      final position = await _locationsService.getCurrentPosition();
      if (position != null) {
        final cityName = await _locationsService.getCityNameFromCoords(
          position.latitude,
          position.longitude,
        );
        if (cityName != null) {
          if (!mounted) return;
          setState(() {
            _currentLat = position.latitude;
            _currentLon = position.longitude;
          });
          _fetchData(cityName);
          return;
        }
      }
    } catch (e) {
      // Fallback
    }
    // Default fallback to Mogadishu
    if (!mounted) return;
    setState(() {
      _currentLat = 2.0469;
      _currentLon = 45.3182;
    });
    _fetchData('Mogadishu');
  }

  void _fetchData(String city) {
    if (!mounted) return;
    _currentCity = city;
    _isSaved = false; // Temporarily reset; will be corrected by _checkIfSaved
    _savedLocationId = null;
    _storeLastCity(city);

    final future = _weatherService.getForecast(city, days: 16).then((data) {
      if (mounted) {
        setState(() {
          _currentWeatherContext = data;
          final loc = data['location'];
          if (loc != null) {
            _currentLat = (loc['lat'] as num?)?.toDouble();
            _currentLon = (loc['lon'] as num?)?.toDouble();
          }
        });

        // Process real alerts
        final alertsData = data['alerts']?['alert'] as List? ?? [];
        if (alertsData.isNotEmpty) {
          final service = context.read<NotificationService>();
          service.addAlertNotifications(alertsData);
        }
      }
      return data;
    });

    if (mounted) {
      setState(() {
        _weatherFuture = future;
      });
    } else {
      _weatherFuture = future;
    }

    // After switching city, check SharedPreferences for saved status
    _checkIfSaved(city);
  }

  Future<void> _storeLastCity(String city) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_city', city);
    } catch (_) {
      // Ignore storage failures
    }
  }

  Future<void> _checkIfSaved(String city) async {
    final saved = await _locationsService.checkIfSaved(city);
    if (!mounted) return;
    setState(() {
      _isSaved = saved != null;
      _savedLocationId = saved?.id;
    });
  }

  Future<void> _toggleSaveLocation() async {
    if (_currentWeatherContext == null) return;

    if (_isSaved && _savedLocationId != null) {
      // Actually delete from storage
      try {
        await _locationsService.deleteLocation(_savedLocationId!);
        if (!mounted) return;
        setState(() {
          _isSaved = false;
          _savedLocationId = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed $_currentCity from saved locations'),
            backgroundColor: Colors.grey.shade700,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to remove: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id') ?? 1;
      final location = _currentWeatherContext!['location'];
      final loc = LocationModel(
        userId: userId,
        cityName: _currentCity,
        latitude: (location?['lat'] as num?)?.toDouble() ?? 0.0,
        longitude: (location?['lon'] as num?)?.toDouble() ?? 0.0,
      );
      final saved = await _locationsService.saveLocation(loc);
      if (!mounted) return;
      if (saved != null) {
        setState(() {
          _isSaved = true;
          _savedLocationId = saved.id;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved $_currentCity!'),
            backgroundColor: AppColors.accentAmber,
          ),
        );
      } else {
        // Already saved previously (duplicate)
        setState(() => _isSaved = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$_currentCity is already saved'),
            backgroundColor: Colors.grey.shade700,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final settings = context.watch<SettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // List of screens to display
    final List<Widget> screens = [
      _buildHomeView(language, settings),
      SavedLocationsScreen(
        onLocationSelected: (city) {
          _fetchData(city);
          setState(() {
            _selectedIndex = 0;
          });
        },
      ),
      RadarScreen(latitude: _currentLat, longitude: _currentLon),
      MoreScreen(
        initialContext: _currentWeatherContext,
        onTabSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody:
          true, // Specific for glassmorphism nav bar if we want it floating
      appBar: _selectedIndex == 0
          ? AppBar(
              title: const Text('SkyCast'),
              actions: [
                IconButton(
                  icon: Icon(
                    Icons.search,
                    color: isDark
                        ? AppColors.textWhite
                        : AppColors.lightMainText,
                  ),
                  onPressed: () async {
                    final result = await showSearch(
                      context: context,
                      delegate: CitySearchDelegate(),
                    );
                    if (result != null && result.isNotEmpty) {
                      _fetchData(result);
                    }
                  },
                ),
                IconButton(
                  icon: Icon(
                    _isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: _isSaved
                        ? AppColors.accentAmber
                        : (isDark
                              ? AppColors.textWhite
                              : AppColors.lightMainText),
                  ),
                  tooltip: _isSaved ? 'Unsave Location' : 'Save Location',
                  onPressed: _toggleSaveLocation,
                ),
              ],
            )
          : null, // Hide AppBar on other screens if desired, or keep it.
      body: screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.black.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.8),
          border: Border(
            top: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.05),
            ),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppColors.accentAmber,
          unselectedItemColor: isDark
              ? AppColors.textWhite70
              : AppColors.lightSecondaryText,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: context.watch<LanguageProvider>().translate('home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bookmark),
              label: context.watch<LanguageProvider>().translate('saved'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.radar),
              label: context.watch<LanguageProvider>().translate('radar'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.grid_view),
              label: context.watch<LanguageProvider>().translate('more'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeView(LanguageProvider language, SettingsProvider settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.deepNavyGradient : null,
        color: isDark ? null : AppColors.lightBackground,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FutureBuilder<Map<String, dynamic>>(
                future: _weatherFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 300,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accentAmber,
                        ),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: isDark ? Colors.red : AppColors.lightError,
                              size: 50,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Error: ${snapshot.error}',
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.textWhite
                                    : AppColors.lightMainText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _fetchData('London');
                                });
                              },
                              child: const Text('Retry (Try London)'),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else if (snapshot.hasData) {
                    final data = snapshot.data!;
                    final weather = WeatherModel.fromJson(data);

                    // Update weather context for AI Chatbot
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        List<Map<String, dynamic>> forecast = [];
                        if (data['forecast'] != null &&
                            data['forecast']['forecastday'] != null) {
                          for (var dayData in data['forecast']['forecastday']) {
                            final date = DateTime.parse(dayData['date']);
                            final dayName = _getShortDayName(date.weekday);
                            forecast.add({
                              'day': dayName,
                              'temp':
                                  (dayData['day']['avgtemp_c'] as num? ?? 0.0)
                                      .toDouble(),
                            });
                          }
                        }
                        setState(() {
                          _currentWeatherContext = {
                            'city': weather.cityName,
                            'temperature': weather.temperature,
                            'description': weather.description,
                            'humidity': weather.humidity,
                            'windSpeed': weather.windSpeed,
                            'forecast': forecast,
                            'hourly': data['hourly'],
                          };
                        });
                      }
                    });

                    // Parse Alerts
                    List<AlertModel> alerts = [];
                    if (data['alerts'] != null &&
                        data['alerts']['alert'] != null) {
                      alerts = (data['alerts']['alert'] as List)
                          .map((json) => AlertModel.fromJson(json))
                          .toList();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Alerts Section
                        if (alerts.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: Column(
                              children: alerts
                                  .map(
                                    (alert) => Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      child: GlassContainer(
                                        padding: const EdgeInsets.all(12),
                                        border: Border.all(
                                          color: Colors.redAccent.withValues(
                                            alpha: 0.5,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.warning_amber_rounded,
                                              color: Colors.redAccent,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    alert.event,
                                                    style: const TextStyle(
                                                      color: Colors.redAccent,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  Text(
                                                    alert.headline,
                                                    style: TextStyle(
                                                      color: isDark
                                                          ? AppColors
                                                                .textWhite70
                                                          : AppColors
                                                                .lightSecondaryText,
                                                      fontSize: 12,
                                                    ),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),

                        // Main Weather HERO Section (Full Width)
                        Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            // Background Animation
                            Positioned.fill(
                              child: Opacity(
                                opacity: 0.6,
                                child: _getWeatherScene(
                                  weather.description,
                                  weather.isDay,
                                ),
                              ),
                            ),
                            // Smoother, more gradual gradient overlay
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: isDark
                                        ? [
                                            Colors.transparent,
                                            AppColors.primaryDark.withValues(
                                              alpha: 0.4,
                                            ),
                                            AppColors.primaryDark.withValues(
                                              alpha: 0.8,
                                            ),
                                            AppColors.primaryDark,
                                          ]
                                        : [
                                            Colors.transparent,
                                            AppColors.lightBackground
                                                .withValues(alpha: 0.2),
                                            AppColors.lightBackground
                                                .withValues(alpha: 0.5),
                                            AppColors.lightBackground,
                                          ],
                                    stops: const [0.0, 0.4, 0.8, 1.0],
                                  ),
                                ),
                              ),
                            ),
                            // Weather Info Content
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                80,
                                20,
                                40,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    weather.cityName,
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.textWhite
                                          : AppColors.lightMainText,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 10,
                                          color: isDark
                                              ? Colors.black45
                                              : Colors.black12,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Image.network(
                                    weather.iconDetails.startsWith('http')
                                        ? weather.iconDetails
                                        : 'https:${weather.iconDetails}',
                                    width: 120,
                                    height: 120,
                                    errorBuilder:
                                        (context, error, stackTrace) => Icon(
                                          _getWeatherIcon(
                                            weather.description,
                                            weather.isDay,
                                          ),
                                          size: 100,
                                          color: isDark
                                              ? AppColors.textWhite
                                              : AppColors.lightMainText,
                                        ),
                                  ),
                                  Text(
                                    _formatTemp(
                                      weather.temperature,
                                      weather.temperatureF,
                                      settings.tempUnit,
                                    ),
                                    style: TextStyle(
                                      fontSize: 86,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.textWhite
                                          : AppColors.lightMainText,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 15,
                                          color: isDark
                                              ? Colors.black54
                                              : Colors.black12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    weather.description,
                                    style: TextStyle(
                                      fontSize: 26,
                                      color: isDark
                                          ? AppColors.textWhite
                                          : AppColors.lightMainText,
                                      fontWeight: FontWeight.w500,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 10,
                                          color: isDark
                                              ? Colors.black54
                                              : Colors.black12,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Lower Details Section (Integrated with Glassmorphism)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildWeatherDetail(
                                      language.translate('wind'),
                                      _formatWind(
                                        weather.windSpeed,
                                        weather.windMPH,
                                        settings.windUnit,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: _buildWeatherDetail(
                                      language.translate('humidity'),
                                      '${weather.humidity}%',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildWeatherDetail(
                                      language.translate(
                                        'atmospheric_pressure',
                                      ),
                                      _formatPressure(
                                        weather.pressureMB,
                                        weather.pressureIN,
                                        settings.pressureUnit,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 30),
                              // Forecast with more breathing room
                              _buildForecastSection(data),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getWeatherIcon(String description, bool isDay) {
    final d = description.toLowerCase();
    if (d.contains('rain') || d.contains('drizzle') || d.contains('shower')) {
      return Icons.water_drop;
    }
    if (d.contains('snow')) return Icons.ac_unit;
    if (d.contains('thunder') || d.contains('storm')) return Icons.bolt;
    if (d.contains('fog') || d.contains('mist')) return Icons.cloud;
    if (d.contains('cloud') || d.contains('overcast')) return Icons.cloud;
    if (d.contains('sun') ||
        d.contains('clear') ||
        d.contains('mainly clear')) {
      return isDay ? Icons.wb_sunny : Icons.nights_stay;
    }
    if (d.contains('partly')) {
      return isDay ? Icons.wb_cloudy : Icons.nights_stay;
    }
    return isDay ? Icons.wb_cloudy : Icons.nights_stay;
  }

  Widget _getWeatherScene(String description, bool isDay) {
    final d = description.toLowerCase();

    // Night palette - Deep Navy to Black
    final List<Color> nightColors = [
      const Color(0xFF0F172A),
      const Color(0xFF020617),
    ];

    WeatherScene scene = WeatherScene.scorchingSun;

    if (d.contains('thunder') || d.contains('storm')) {
      scene = WeatherScene.stormy;
    } else if (d.contains('rain') ||
        d.contains('drizzle') ||
        d.contains('shower')) {
      scene = WeatherScene.rainyOvercast;
    } else if (d.contains('snow')) {
      scene = WeatherScene.snowfall;
    } else if (d.contains('cloud') || d.contains('overcast')) {
      scene = WeatherScene.rainyOvercast;
    } else if (d.contains('sun') ||
        d.contains('clear') ||
        d.contains('mainly clear')) {
      scene = isDay ? WeatherScene.scorchingSun : WeatherScene.sunset;
    } else if (d.contains('partly')) {
      scene = WeatherScene.sunset;
    }

    // Apply night colors if not day
    if (!isDay) {
      return WrapperScene.weather(scene: scene, colors: nightColors);
    }

    return scene.sceneWidget;
  }

  IconData _getWeatherIconForCode(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code >= 1 && code <= 2) return Icons.wb_cloudy;
    if (code == 3) return Icons.cloud;
    if (code >= 45 && code <= 48) return Icons.cloud;
    if (code >= 51 && code <= 67) return Icons.water_drop;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.water_drop;
    if (code >= 85 && code <= 86) return Icons.ac_unit;
    if (code >= 95 && code <= 99) return Icons.bolt;
    return Icons.wb_cloudy;
  }

  // ── Forecast Section ────────────────────────────────────────────────────
  Widget _buildForecastSection(Map<String, dynamic> data) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final forecastDays = (data['forecast']?['forecastday'] as List? ?? []);
    final hourlyList = (data['hourly'] as List? ?? []);
    if (forecastDays.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tab switcher — Hourly | Daily | Monthly
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _forecastTab(
                context.watch<LanguageProvider>().translate('hourly'),
                0,
              ),
              _forecastTab(
                context.watch<LanguageProvider>().translate('daily'),
                1,
              ),
              _forecastTab(
                context.watch<LanguageProvider>().translate('monthly'),
                2,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_selectedForecastTab == 0)
          _buildHourlyForecast(hourlyList)
        else if (_selectedForecastTab == 1)
          _buildDailyForecast(forecastDays.take(7).toList())
        else
          _buildMonthlyForecast(forecastDays),
      ],
    );
  }

  Widget _forecastTab(String label, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedForecastTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedForecastTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentAmber : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? (isDark ? Colors.black87 : AppColors.textWhite)
                : (isDark
                      ? AppColors.textWhite70
                      : AppColors.lightSecondaryText),
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // ── Hourly: horizontal scroll of 24 hours ─────────
  Widget _buildHourlyForecast(List hourlyList) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hourlyList.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final hour = hourlyList[i];
          final timeStr = hour['time'] as String;
          final time = DateTime.tryParse(timeStr) ?? DateTime.now();
          final temp = (hour['temp_c'] as num).toDouble();
          final feels = (hour['feels_like_c'] as num).toDouble();
          final code = (hour['weather_code'] as num).toInt();

          return Container(
            width: 85,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  i == 0
                      ? context.watch<LanguageProvider>().translate('now')
                      : _formatTime(time),
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite70
                        : AppColors.lightSecondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  _getWeatherIconForCode(code),
                  color: AppColors.accentAmber,
                  size: 26,
                ),
                const SizedBox(height: 8),
                Text(
                  '${temp.round()}°',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite
                        : AppColors.lightMainText,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Feels ${feels.round()}°',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite70
                        : AppColors.lightSecondaryText,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final ampm = hour >= 12 ? 'PM' : 'AM';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h $ampm';
  }

  // ── Daily: horizontal scroll of 7 cards ───────────
  Widget _buildDailyForecast(List forecastDays) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: forecastDays.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final day = forecastDays[i];
          final dayMap = day['day'] as Map<String, dynamic>;
          final dateStr = day['date'] as String;
          final date =
              DateTime.tryParse(dateStr) ??
              DateTime.now().add(Duration(days: i));
          final dayLabel = i == 0
              ? context.watch<LanguageProvider>().translate('today')
              : _getShortDayName(date.weekday);
          final maxT =
              (dayMap['maxtemp_c'] as num?)?.toDouble() ??
              (dayMap['avgtemp_c'] as num).toDouble();
          final minT = (dayMap['mintemp_c'] as num?)?.toDouble() ?? maxT;
          final code = (dayMap['weather_code'] as num?)?.toInt() ?? 0;

          return Container(
            width: 80,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dayLabel,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite70
                        : AppColors.lightSecondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  _getWeatherIconForCode(code),
                  color: AppColors.accentAmber,
                  size: 26,
                ),
                const SizedBox(height: 8),
                Text(
                  '${maxT.round()}°',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite
                        : AppColors.lightMainText,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${minT.round()}°',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.textWhite70
                        : AppColors.lightSecondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Monthly: 3-column grid of up to 16 days ───────
  Widget _buildMonthlyForecast(List forecastDays) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemCount: forecastDays.length,
      itemBuilder: (context, i) {
        final day = forecastDays[i];
        final dayMap = day['day'] as Map<String, dynamic>;
        final dateStr = day['date'] as String;
        final date =
            DateTime.tryParse(dateStr) ?? DateTime.now().add(Duration(days: i));
        final avgT = (dayMap['avgtemp_c'] as num).toDouble();
        final code = (dayMap['weather_code'] as num?)?.toInt() ?? 0;
        final label = i == 0
            ? context.watch<LanguageProvider>().translate('today')
            : '${_getShortMonthName(date.month)} ${date.day}';

        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.white.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.05),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isDark
                      ? AppColors.textWhite70
                      : AppColors.lightSecondaryText,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Icon(
                _getWeatherIconForCode(code),
                color: AppColors.accentAmber,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                '${avgT.round()}°C',
                style: TextStyle(
                  color: isDark ? AppColors.textWhite : AppColors.lightMainText,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getShortDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[(weekday - 1) % 7];
  }

  String _getShortMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[(month - 1) % 12];
  }

  Widget _buildWeatherDetail(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      borderRadius: 15,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppColors.textWhite70
                  : AppColors.lightSecondaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWhite : AppColors.lightMainText,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTemp(double celsius, double fahrenheit, TempUnit unit) {
    if (unit == TempUnit.fahrenheit) {
      return '${fahrenheit.round()}°F';
    }
    return '${celsius.round()}°C';
  }

  String _formatWind(double kph, double mph, WindUnit unit) {
    switch (unit) {
      case WindUnit.ms:
        return '${(kph / 3.6).toStringAsFixed(1)} m/s';
      case WindUnit.mph:
        return '${mph.round()} mph';
      case WindUnit.kmh:
        return '${kph.round()} km/h';
    }
  }

  String _formatPressure(double mb, double inHg, PressureUnit unit) {
    switch (unit) {
      case PressureUnit.inHg:
        return '${inHg.toStringAsFixed(2)} inHg';
      case PressureUnit.mmHg:
        return '${(mb * 0.750062).round()} mmHg';
      case PressureUnit.hPa:
        return '${mb.round()} hPa';
    }
  }
}
