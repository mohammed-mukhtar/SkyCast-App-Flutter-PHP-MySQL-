import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/glass_container.dart';
import 'package:skycast/data/services/locations_service.dart';
import 'package:skycast/data/models/location_model.dart';
import 'package:skycast/data/services/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LocationWeather {
  final double tempC;
  final String description;

  const _LocationWeather({required this.tempC, required this.description});
}

class SavedLocationsScreen extends StatefulWidget {
  final Function(String city)? onLocationSelected;
  const SavedLocationsScreen({super.key, this.onLocationSelected});

  @override
  State<SavedLocationsScreen> createState() => _SavedLocationsScreenState();
}

class _SavedLocationsScreenState extends State<SavedLocationsScreen> {
  final LocationService _locationsService = LocationService();
  final WeatherService _weatherService = WeatherService();
  bool _isLoading = true;
  List<LocationModel> _locations = [];
  final Map<int, _LocationWeather> _weatherById = {};
  final Set<int> _weatherLoading = {};
  int _userId = 1;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      _userId = prefs.getInt('user_id') ?? 1;
      final locations = await _locationsService.getSavedLocations(_userId);
      setState(() {
        _locations = locations;
        _isLoading = false;
      });
      for (final loc in locations) {
        _fetchWeatherForLocation(loc);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchWeatherForLocation(LocationModel loc) async {
    final id = loc.id ?? loc.cityName.hashCode;
    if (_weatherById.containsKey(id) || _weatherLoading.contains(id)) return;
    _weatherLoading.add(id);
    try {
      final weather = await _weatherService.getCurrentWeather(loc.cityName);
      if (!mounted) return;
      setState(() {
        _weatherById[id] = _LocationWeather(
          tempC: weather.temperature,
          description: weather.description,
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {});
    } finally {
      _weatherLoading.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.deepNavyGradient : null,
          color: isDark ? null : AppColors.lightBackground,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    if (Navigator.canPop(context))
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: isDark
                              ? Colors.white
                              : AppColors.lightMainText,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    Text(
                      context.watch<LanguageProvider>().translate(
                        'saved_locations_title',
                      ),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.lightMainText,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: isDark
                              ? Colors.white
                              : AppColors.lightPrimaryButton,
                        ),
                      )
                    : _locations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_off,
                              size: 60,
                              color: isDark
                                  ? Colors.white24
                                  : AppColors.lightInputHint.withValues(
                                      alpha: 0.3,
                                    ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              context.watch<LanguageProvider>().translate(
                                'no_saved_locations',
                              ),
                              style: TextStyle(
                                color: isDark
                                    ? Colors.white70
                                    : AppColors.lightSecondaryText,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _locations.length,
                        itemBuilder: (context, index) {
                          final loc = _locations[index];
                          final id = loc.id ?? loc.cityName.hashCode;
                          final weather = _weatherById[id];
                          final isWeatherLoading =
                              _weatherLoading.contains(id);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: Dismissible(
                              key: Key(loc.id.toString()),
                              background: Container(
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              direction: DismissDirection.endToStart,
                              onDismissed: (direction) async {
                                final id = loc.id;
                                final messenger = ScaffoldMessenger.of(context);
                                final deletedMsg = context
                                    .read<LanguageProvider>()
                                    .translate('location_deleted');
                                try {
                                  if (id != null) {
                                    await _locationsService.deleteLocation(id);
                                  }
                                  if (!mounted) return;
                                  setState(() {
                                    _locations.removeAt(index);
                                    _weatherById.remove(id);
                                    _weatherLoading.remove(id);
                                  });
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(deletedMsg),
                                      backgroundColor: AppColors.accentAmber,
                                    ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to delete: $e'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                  _loadLocations();
                                }
                              },
                              child: GestureDetector(
                                onTap: () {
                                  if (!_weatherById.containsKey(id) &&
                                      !_weatherLoading.contains(id)) {
                                    _fetchWeatherForLocation(loc);
                                  }
                                  if (widget.onLocationSelected != null) {
                                    widget.onLocationSelected!(loc.cityName);
                                  }
                                },
                                child: GlassContainer(
                                  padding: const EdgeInsets.all(20),
                                  opacity: isDark ? 0.1 : 0.05,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              loc.cityName,
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: isDark
                                                    ? Colors.white
                                                    : AppColors.lightMainText,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              weather != null
                                                  ? weather.description
                                                  : (isWeatherLoading
                                                        ? 'Loading weather...'
                                                        : 'Tap to load'),
                                              style: TextStyle(
                                                color: isDark
                                                    ? Colors.white70
                                                    : AppColors
                                                        .lightSecondaryText,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            weather != null
                                                ? '${weather.tempC.round()}°'
                                                : '--',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? Colors.white
                                                  : AppColors.lightMainText,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        color: isDark
                                            ? Colors.white38
                                            : AppColors.lightInputHint,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
