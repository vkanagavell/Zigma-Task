import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../storage/token_storage.dart';
import '../utils/api_exception.dart';
import 'auth_interceptor.dart';

/// One Dio client for the whole app (same idea as the reference DioApiClient).
/// The PHP backend reads form data ($_POST), so POST uses x-www-form-urlencoded.
class DioApiClient {
  final Dio dio;

  DioApiClient({
    String baseUrl = AppUrls.baseUrl,
    required TokenStorage tokenStorage,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 15),
           sendTimeout: const Duration(seconds: 10),
           extra: {
             'app_name': 'Zigma - RBMC',
             'debug': true,
           },
           headers: { 'Authorization': 'Bearer Token',
             'Accept': 'application/json',
             'Content-Type': 'application/json',},
           preserveHeaderCase: false,
           responseType: ResponseType.json,
           // 401/403/404/409/422 come back as normal responses with a JSON
           // body, so the app can show the server message.
           validateStatus: (status) => status != null && status < 500,
           receiveDataWhenStatusError: true,
           followRedirects: true,
           maxRedirects: 5,
           persistentConnection: true,
           requestEncoder: (request, options) {
             return utf8.encode(request.toString());
           },
         ),
       ) {
    dio.interceptors.add(
      AuthInterceptor(tokens: tokenStorage, baseUrl: baseUrl),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
        ),
      );
    }
  }

  /// POST (form data). Returns the decoded JSON when `status == true`,
  /// otherwise throws [ApiException].
  Future<Map<String, dynamic>> createData(
    String endpoint,
    Map<String, dynamic> data, {
    bool public = false,
  }) async {
    try {
      final res = await dio.post<dynamic>(
        endpoint,
        // client=app tells the PHP backend "this is the mobile app" (no cookie session)
        data: {...data, 'client': 'app'},
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          extra: {'public': public},
        ),
      );
      return _decode(res);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  /// GET. Same result rules as [createData].
  Future<Map<String, dynamic>> readData(
    String endpoint, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final q = <String, dynamic>{};
      query?.forEach((k, v) {
        if (v != null && '$v'.isNotEmpty) q[k] = v;
      });
      final res = await dio.get<dynamic>(endpoint, queryParameters: q);
      return _decode(res);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }
}

Map<String, dynamic> _decode(Response<dynamic> res) {
  dynamic body = res.data;
  if (body is String) {
    try {
      body = jsonDecode(body);
    } catch (_) {
      throw ApiException(
        'Invalid response from the server',
        statusCode: res.statusCode,
      );
    }
  }
  if (body is! Map) {
    throw ApiException(
      'Invalid response from the server',
      statusCode: res.statusCode,
    );
  }

  final map = Map<String, dynamic>.from(body);
  if (map['status'] == true) return map;

  final errors = <String, String>{};
  if (map['errors'] is Map) {
    (map['errors'] as Map).forEach((k, v) => errors['$k'] = '$v');
  }
  throw ApiException(
    (map['message'] ?? 'Request failed').toString(),
    statusCode: res.statusCode,
    errors: errors,
  );
}

ApiException _toApiException(DioException e) {
  final network =
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.unknown;
  return ApiException(
    handleError(e),
    statusCode: e.response?.statusCode,
    isNetwork: network,
  );
}

String handleError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'The server is taking too long. Check your connection';
    case DioExceptionType.connectionError:
      return 'No internet connection or the server is not reachable';
    case DioExceptionType.cancel:
      return 'Request cancelled';
    case DioExceptionType.badCertificate:
      return 'Bad certificate';
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) return 'Unauthorized';
      if (code == 404) return 'The requested resource was not found';
      if (code == 500) return 'Internal server error';
      return 'Server error ($code)';
    default:
      return 'No internet connection or the server is not reachable';
  }
}
