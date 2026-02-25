import 'package:flutter/material.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/widgets/glass_container.dart';
import 'package:skycast/features/home/widgets/city_search_delegate.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.deepNavyGradient : null,
        color: isDark ? null : AppColors.lightBackground,
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: InkWell(
                onTap: () {
                  showSearch(context: context, delegate: CitySearchDelegate());
                },
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  opacity: isDark ? 0.1 : 0.05,
                  child: Row(
                    children: [
                      Icon(
                        Icons.search,
                        color: isDark
                            ? Colors.white70
                            : AppColors.lightInputHint,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Search for a city...',
                        style: TextStyle(
                          color: isDark
                              ? Colors.white70
                              : AppColors.lightInputHint,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_city,
                      size: 80,
                      color: isDark
                          ? Colors.white10
                          : AppColors.lightInputHint.withValues(alpha: 0.1),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Find weather for any city',
                      style: TextStyle(
                        color: isDark
                            ? Colors.white54
                            : AppColors.lightSecondaryText,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
