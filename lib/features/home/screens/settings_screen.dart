import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/providers/settings_provider.dart';
import 'package:skycast/core/widgets/glass_container.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final language = context.watch<LanguageProvider>();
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
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark ? Colors.white : AppColors.lightMainText,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      language.translate('settings_title'),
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildSectionHeader(
                        language.translate('general'),
                        isDark,
                      ),
                      GlassContainer(
                        opacity: isDark ? 0.1 : 0.05,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 10,
                        ),
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: Text(
                                language.translate('notifications'),
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.lightMainText,
                                ),
                              ),
                              subtitle: Text(
                                language.translate('receive_alerts'),
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : AppColors.lightSecondaryText,
                                ),
                              ),
                              value: settings.notificationsEnabled,
                              onChanged: (val) =>
                                  settings.setNotificationsEnabled(val),
                              activeTrackColor: AppColors.accentAmber,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildSectionHeader(language.translate('units'), isDark),
                      GlassContainer(
                        opacity: isDark ? 0.1 : 0.05,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 10,
                        ),
                        child: Column(
                          children: [
                            _buildDropdownTile<TempUnit>(
                              title: language.translate('temp_unit'),
                              value: settings.tempUnit,
                              isDark: isDark,
                              items: [
                                DropdownMenuItem(
                                  value: TempUnit.celsius,
                                  child: Text(language.translate('celsius')),
                                ),
                                DropdownMenuItem(
                                  value: TempUnit.fahrenheit,
                                  child: Text(language.translate('fahrenheit')),
                                ),
                              ],
                              onChanged: (val) => settings.setTempUnit(val!),
                            ),
                            const Divider(color: Colors.white10),
                            _buildDropdownTile<WindUnit>(
                              title: language.translate('wind_speed_unit'),
                              value: settings.windUnit,
                              isDark: isDark,
                              items: [
                                DropdownMenuItem(
                                  value: WindUnit.kmh,
                                  child: Text('km/h'),
                                ),
                                DropdownMenuItem(
                                  value: WindUnit.ms,
                                  child: Text('m/s'),
                                ),
                                DropdownMenuItem(
                                  value: WindUnit.mph,
                                  child: Text('mph'),
                                ),
                              ],
                              onChanged: (val) => settings.setWindUnit(val!),
                            ),
                            const Divider(color: Colors.white10),
                            _buildDropdownTile<PressureUnit>(
                              title: language.translate('pressure_unit'),
                              value: settings.pressureUnit,
                              isDark: isDark,
                              items: [
                                DropdownMenuItem(
                                  value: PressureUnit.hPa,
                                  child: Text('hPa'),
                                ),
                                DropdownMenuItem(
                                  value: PressureUnit.inHg,
                                  child: Text('inHg'),
                                ),
                                DropdownMenuItem(
                                  value: PressureUnit.mmHg,
                                  child: Text('mmHg'),
                                ),
                              ],
                              onChanged: (val) =>
                                  settings.setPressureUnit(val!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildSectionHeader(
                        language.translate('appearance'),
                        isDark,
                      ),
                      GlassContainer(
                        opacity: isDark ? 0.1 : 0.05,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 10,
                        ),
                        child: _buildDropdownTile<ThemeMode>(
                          title: language.translate('theme_mode'),
                          value: settings.themeMode,
                          isDark: isDark,
                          items: [
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text(language.translate('system')),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text(language.translate('light')),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text(language.translate('dark')),
                            ),
                          ],
                          onChanged: (val) => settings.setThemeMode(val!),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildSectionHeader(
                        language.translate('about_title'),
                        isDark,
                      ),
                      GlassContainer(
                        opacity: isDark ? 0.1 : 0.05,
                        padding: const EdgeInsets.all(0),
                        child: ListTile(
                          title: Text(
                            language.translate('privacy_policy'),
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : AppColors.lightMainText,
                            ),
                          ),
                          trailing: Icon(
                            Icons.chevron_right,
                            color: isDark
                                ? Colors.white54
                                : AppColors.lightInputHint,
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: isDark
                                    ? AppColors.primaryDark
                                    : AppColors.lightCard,
                                title: Text(
                                  language.translate('privacy_policy'),
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.lightMainText,
                                  ),
                                ),
                                content: SingleChildScrollView(
                                  child: Text(
                                    language.translate('privacy_desc'),
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : AppColors.lightSecondaryText,
                                    ),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      language.translate('close'),
                                      style: TextStyle(
                                        color: isDark
                                            ? AppColors.accentAmber
                                            : AppColors.lightPrimaryButton,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: isDark
                ? AppColors.accentAmber
                : AppColors.lightPrimaryButton,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownTile<T>({
    required String title,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    required bool isDark,
  }) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white : AppColors.lightMainText,
        ),
      ),
      trailing: DropdownButton<T>(
        value: value,
        dropdownColor: isDark ? AppColors.primaryDark : AppColors.lightCard,
        style: TextStyle(
          color: isDark ? Colors.white : AppColors.lightMainText,
        ),
        underline: const SizedBox(),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
