import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skycast/core/constants/app_colors.dart';
import 'package:skycast/core/localization/app_translation.dart';
import 'package:skycast/core/localization/language_provider.dart';
import 'package:skycast/core/widgets/auth_form_widgets.dart';
import 'package:skycast/core/widgets/glass_container.dart';
import 'package:skycast/features/auth/screens/api/auth_service.dart';
import 'package:skycast/features/auth/screens/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Mohammed Mukhtar';
  String _email = 'mukhtar@example.com';
  int _userId = 1;
  bool _isChangingPassword = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('user_name') ?? 'Mohammed Mukhtar';
      _email = prefs.getString('user_email') ?? 'mukhtar@example.com';
      _userId = prefs.getInt('user_id') ?? 1;
    });
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all user session data
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showLanguageDialog() {
    final languageProvider = context.read<LanguageProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: GlassContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                languageProvider.translate('select_language'),
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.lightMainText,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: AppTranslation.translations.keys.map((lang) {
                      return _languageOption(lang);
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _languageOption(String lang) {
    final provider = context.watch<LanguageProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      title: Text(
        lang,
        style: TextStyle(
          color: isDark ? Colors.white : AppColors.lightMainText,
        ),
      ),
      trailing: provider.currentLanguage == lang
          ? const Icon(Icons.check, color: AppColors.accentAmber)
          : null,
      onTap: () {
        provider.setLanguage(lang);
        Navigator.pop(context);
      },
    );
  }

  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final provider = context.read<LanguageProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget buildDialogField({
      required TextEditingController controller,
      required String label,
      bool obscure = false,
    }) {
      if (isDark) {
        return TextField(
          controller: controller,
          obscureText: obscure,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.white70),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.lightSecondaryText,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.lightFieldFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: controller,
              obscureText: obscure,
              style: const TextStyle(
                color: AppColors.lightMainText,
                fontSize: 16,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ],
      );
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          content: isDark
              ? GlassContainer(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        provider.translate('change_password'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_isChangingPassword)
                        const CircularProgressIndicator(
                          color: AppColors.accentAmber,
                        )
                      else ...[
                        buildDialogField(
                          controller: oldPasswordController,
                          label: provider.translate('old_password'),
                          obscure: true,
                        ),
                        const SizedBox(height: 16),
                        buildDialogField(
                          controller: newPasswordController,
                          label: provider.translate('new_password'),
                          obscure: true,
                        ),
                      ],
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: _isChangingPassword
                                ? null
                                : () => Navigator.pop(context),
                            child: Text(
                              provider.translate('cancel'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _isChangingPassword
                                ? null
                                : () async {
                                    final oldPw = oldPasswordController.text;
                                    final newPw = newPasswordController.text;

                                    if (oldPw.isEmpty || newPw.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Please fill all fields'),
                                        ),
                                      );
                                      return;
                                    }

                                    setDialogState(
                                      () => _isChangingPassword = true,
                                    );

                                    try {
                                      final result = await AuthService()
                                          .changePassword(
                                        _userId,
                                        oldPw,
                                        newPw,
                                      );
                                      if (!context.mounted) return;
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            result['message'] ??
                                                provider.translate(
                                                  'password_updated',
                                                ),
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      setDialogState(
                                        () => _isChangingPassword = false,
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            e.toString().replaceAll(
                                              'Exception: ',
                                              '',
                                            ),
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    } finally {
                                      if (mounted) {
                                        setState(
                                          () => _isChangingPassword = false,
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentAmber,
                            ),
                            child: Text(provider.translate('change')),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              : Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        provider.translate('change_password'),
                        style: const TextStyle(
                          color: AppColors.lightMainText,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_isChangingPassword)
                        const CircularProgressIndicator(
                          color: AppColors.lightPrimaryButton,
                        )
                      else ...[
                        buildDialogField(
                          controller: oldPasswordController,
                          label: provider.translate('old_password'),
                          obscure: true,
                        ),
                        const SizedBox(height: 16),
                        buildDialogField(
                          controller: newPasswordController,
                          label: provider.translate('new_password'),
                          obscure: true,
                        ),
                      ],
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: _isChangingPassword
                                ? null
                                : () => Navigator.pop(context),
                            child: Text(
                              provider.translate('cancel'),
                              style: const TextStyle(
                                color: AppColors.lightSecondaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _isChangingPassword
                                ? null
                                : () async {
                                    final oldPw = oldPasswordController.text;
                                    final newPw = newPasswordController.text;

                                    if (oldPw.isEmpty || newPw.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Please fill all fields'),
                                        ),
                                      );
                                      return;
                                    }

                                    setDialogState(
                                      () => _isChangingPassword = true,
                                    );

                                    try {
                                      final result = await AuthService()
                                          .changePassword(
                                        _userId,
                                        oldPw,
                                        newPw,
                                      );
                                      if (!context.mounted) return;
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            result['message'] ??
                                                provider.translate(
                                                  'password_updated',
                                                ),
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      setDialogState(
                                        () => _isChangingPassword = false,
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            e.toString().replaceAll(
                                              'Exception: ',
                                              '',
                                            ),
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    } finally {
                                      if (mounted) {
                                        setState(
                                          () => _isChangingPassword = false,
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.lightPrimaryButton,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(provider.translate('change')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LanguageProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.deepNavyGradient : null,
          color: isDark ? null : Colors.white,
        ),
        child: SafeArea(
          child: Column(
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
                      provider.translate('profile'),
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
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      // Removed Profile Picture Stack
                      Icon(
                        Icons.account_circle,
                        size: 100,
                        color: isDark
                            ? AppColors.textWhite70
                            : AppColors.lightSecondaryText,
                      ),
                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AuthFormContainer(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.translate('personal_info'),
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.accentAmber
                                      : AppColors.lightMainText,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildTextField(
                                provider.translate('full_name'),
                                _name,
                                isDark,
                              ),
                              const SizedBox(height: 15),
                              _buildTextField(
                                provider.translate('email'),
                                _email,
                                isDark,
                              ),
                              // Removed Phone Field
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: isDark
                            ? GlassContainer(
                                padding: const EdgeInsets.all(0),
                                opacity: 0.1,
                                child: Column(
                                  children: [
                                    _buildProfileItem(
                                      Icons.lock_outline,
                                      provider.translate('change_password'),
                                      isDark,
                                      onTap: _showChangePasswordDialog,
                                    ),
                                    const Divider(color: Colors.white12),
                                    _buildProfileItem(
                                      Icons.language,
                                      '${provider.translate('language')} (${provider.currentLanguage})',
                                      isDark,
                                      onTap: _showLanguageDialog,
                                    ),
                                    const Divider(color: Colors.white12),
                                    _buildProfileItem(
                                      Icons.logout,
                                      provider.translate('logout'),
                                      isDark,
                                      color: Colors.redAccent,
                                      onTap: _logout,
                                    ),
                                  ],
                                ),
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    _buildProfileItem(
                                      Icons.lock_outline,
                                      provider.translate('change_password'),
                                      isDark,
                                      onTap: _showChangePasswordDialog,
                                    ),
                                    const Divider(
                                      color: AppColors.lightDivider,
                                      height: 1,
                                    ),
                                    _buildProfileItem(
                                      Icons.language,
                                      '${provider.translate('language')} (${provider.currentLanguage})',
                                      isDark,
                                      onTap: _showLanguageDialog,
                                    ),
                                    const Divider(
                                      color: AppColors.lightDivider,
                                      height: 1,
                                    ),
                                    _buildProfileItem(
                                      Icons.logout,
                                      provider.translate('logout'),
                                      isDark,
                                      color: Colors.redAccent,
                                      onTap: _logout,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      const SizedBox(height: 30),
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

  Widget _buildTextField(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? Colors.white70 : AppColors.lightSecondaryText,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : AppColors.lightFieldFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.transparent,
            ),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.lightMainText,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileItem(
    IconData icon,
    String label,
    bool isDark, {
    Color? color,
    required VoidCallback onTap,
  }) {
    final itemColor =
        color ?? (isDark ? Colors.white : AppColors.lightMainText);
    return ListTile(
      leading: Icon(icon, color: itemColor),
      title: Text(label, style: TextStyle(color: itemColor)),
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? Colors.white38 : AppColors.lightInputHint,
      ),
      onTap: onTap,
    );
  }
}
