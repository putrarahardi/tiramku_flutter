import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String domain = 'putrarahardi.my.id';

  static String get apiBaseUrl {
    return 'https://$domain/api/';
  }

  static String get mediaBaseUrl {
    return 'https://$domain/';
  }

  static String formatImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    String formatted = path.trim();

    if (formatted.startsWith('http://') || formatted.startsWith('https://')) {
      formatted = formatted.replaceAll('127.0.0.1:8000', domain);
      formatted = formatted.replaceAll('localhost:8000', domain);
      formatted = formatted.replaceAll('10.0.2.2:8000', domain);

      if (formatted.contains(domain) && formatted.startsWith('http://')) {
        formatted = formatted.replaceFirst('http://', 'https://');
      }
      return formatted;
    }

    final cleanPath = formatted.startsWith('/') ? formatted.substring(1) : formatted;
    if (cleanPath.startsWith('storage/')) {
      return '$mediaBaseUrl$cleanPath';
    }
    return '${mediaBaseUrl}storage/$cleanPath';
  }

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  ApiService() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  Future<Response> post(String path, dynamic data) async {
    return await _dio.post(path, data: data);
  }

  Future<Response> get(String path) async {
    return await _dio.get(path);
  }

  Future<Response> put(String path, dynamic data) async {
    return await _dio.put(path, data: data);
  }
}
