import 'package:dio/dio.dart';

import '../config.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Config.baseUrl,
      headers: {'Content-Type': 'application/json'},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  static Future<Response> get(String path) => _dio.get(path);
  static Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);
  static Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);
  static Future<Response> delete(String path) => _dio.delete(path);
}
