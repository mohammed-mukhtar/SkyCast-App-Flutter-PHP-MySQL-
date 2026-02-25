import 'package:flutter/material.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/data/services/weather_service.dart';

class CitySearchDelegate extends SearchDelegate<String> {
  final WeatherService _weatherService = WeatherService();

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSuggestions(context);
  }

  Widget _buildSuggestions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (query.isEmpty) {
      return Center(
        child: Text(
          'Enter a city name to search',
          style: TextStyle(
            color: isDark ? Colors.white70 : AppColors.lightSecondaryText,
          ),
        ),
      );
    }

    return FutureBuilder<List<dynamic>>(
      future: _weatherService.searchCity(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              color: isDark
                  ? AppColors.accentAmber
                  : AppColors.lightPrimaryButton,
            ),
          );
        } else if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: TextStyle(
                color: isDark ? AppColors.error : AppColors.lightError,
              ),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'No cities found',
              style: TextStyle(
                color: isDark ? Colors.white70 : AppColors.lightSecondaryText,
              ),
            ),
          );
        }

        final results = snapshot.data!;

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final city = results[index];
            final cityName = city['name'];
            final region = city['region'];
            final country = city['country'];

            return ListTile(
              title: Text(
                cityName,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.lightMainText,
                ),
              ),
              subtitle: Text(
                '$region, $country',
                style: TextStyle(
                  color: isDark ? Colors.white70 : AppColors.lightSecondaryText,
                ),
              ),
              onTap: () {
                close(context, cityName);
              },
            );
          },
        );
      },
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ThemeData theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.primaryDark : AppColors.lightNavBar,
        iconTheme: IconThemeData(
          color: isDark ? AppColors.textWhite : Colors.white,
        ),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(
          color: isDark ? AppColors.textWhite70 : Colors.white70,
        ),
        border: InputBorder.none,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: isDark ? AppColors.accentAmber : Colors.white,
      ),
      textTheme: theme.textTheme.copyWith(
        titleLarge: const TextStyle(color: Colors.white),
      ),
    );
  }
}
