import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:skycast/core/constants/api_config.dart';

class AuthService {
  // Standard XAMPP port is 80. Port 8080 was likely incorrect on some setups.
  // Using a centralized baseUrl for easier maintenance.
  static const String baseUrl = ApiConfig.authBase;

  static const String _loginUrl = '$baseUrl/login.php';
  static const String _signupUrl = '$baseUrl/register.php';
  static const String _signupSendOtpUrl = '$baseUrl/send_signup_otp.php';
  static const String _signupVerifyOtpUrl = '$baseUrl/verify_signup_otp.php';
  static const String _sendOtpUrl = '$baseUrl/send_otp.php';
  static const String _verifyOtpUrl = '$baseUrl/verify_otp.php';
  static const String _resetUrl = '$baseUrl/reset_password.php';
  static const String _changeUrl = '$baseUrl/change_password.php';

  Future<Map<String, dynamic>> login(String email, String password) async {
    return _postRequest(_loginUrl, {'email': email, 'password': password});
  }

  Future<Map<String, dynamic>> signup(
    String name,
    String email,
    String password,
  ) async {
    return _postRequest(_signupUrl, {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> sendSignupOtp(String email) async {
    if (email.isEmpty) {
      throw Exception('Email required');
    }
    return _postRequest(_signupSendOtpUrl, {'email': email});
  }

  Future<Map<String, dynamic>> verifySignupOtp(String email, String otp) async {
    if (email.isEmpty || otp.isEmpty) {
      throw Exception('Email and OTP required');
    }
    return _postRequest(_signupVerifyOtpUrl, {'email': email, 'otp': otp});
  }

  /// Request a reset OTP via email.
  Future<Map<String, dynamic>> sendOtp(String email) async {
    if (email.isEmpty) {
      throw Exception('Email required');
    }
    return _postRequest(_sendOtpUrl, {'email': email});
  }

  /// Verify OTP code.
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    if (email.isEmpty || otp.isEmpty) {
      throw Exception('Email and OTP required');
    }
    return _postRequest(_verifyOtpUrl, {'email': email, 'otp': otp});
  }

  Future<Map<String, dynamic>> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    return _postRequest(_resetUrl, {
      'email': email,
      'otp': otp,
      'new_password': newPassword,
    });
  }

  Future<Map<String, dynamic>> changePassword(
    int userId,
    String oldPassword,
    String newPassword,
  ) async {
    return _postRequest(_changeUrl, {
      'user_id': userId,
      'old_password': oldPassword,
      'new_password': newPassword,
    });
  }

  // --- Helper for DRYer requests ---
  Future<Map<String, dynamic>> _postRequest(
    String url,
    Map<String, dynamic> body, {
    int timeoutSeconds = 15,
    int redirectCount = 0,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(Duration(seconds: timeoutSeconds));

      // Handle temporary redirects (e.g., ngrok HTTP -> HTTPS)
      if ((response.statusCode == 301 ||
              response.statusCode == 302 ||
              response.statusCode == 307 ||
              response.statusCode == 308) &&
          response.headers['location'] != null &&
          redirectCount < 1) {
        final location = response.headers['location']!;
        final newUrl = Uri.parse(url).resolve(location).toString();
        return _postRequest(
          newUrl,
          body,
          timeoutSeconds: timeoutSeconds,
          redirectCount: redirectCount + 1,
        );
      }

      final rawBody = response.body;
      dynamic responseBody;
      try {
        responseBody = jsonDecode(rawBody);
      } on FormatException {
        throw Exception(
          'Invalid server response. Check backend logs. (HTTP ${response.statusCode})',
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseBody is Map<String, dynamic>) {
          return responseBody;
        }
        throw Exception('Unexpected response format from server.');
      } else {
        if (responseBody is Map && responseBody['remaining_seconds'] != null) {
          final remaining = responseBody['remaining_seconds'];
          throw Exception(
            '${responseBody['error'] ?? responseBody['message'] ?? 'Server error'}|$remaining',
          );
        }
        throw Exception(
          responseBody['error'] ??
              responseBody['message'] ??
              'Server error (${response.statusCode})',
        );
      }
    } on http.ClientException {
      throw Exception('Network error. Check your connection.');
    } catch (e) {
      if (e.toString().contains('HandshakeException')) {
        throw Exception(
          'Secure connection failed. If you use ngrok, try the http URL.',
        );
      }
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Request timed out. Please try again.');
      }
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        throw Exception('Server unreachable. Is XAMPP running on port 8080?');
      }
      rethrow;
    }
  }
}
