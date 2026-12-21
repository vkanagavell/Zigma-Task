import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../storage/token_storage.dart';
import '../utils/session_manager.dart';

/// 1. Adds  Authorization: Bearer <access_token>  to every request.
/// 2. When the server answers 401 (access token expired) it calls
///    refresh.php with the refresh token, saves the NEW pair of tokens and
///    repeats the failed request once.
/// 3. When refresh.php also refuses, both tokens are deleted and the app
///    goes back to the login screen.
///
/// It is a QueuedInterceptor: if five requests fail with 401 at the same
/// time, they wait in a line, so the refresh token (single use) is used once.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this.tokens, required String baseUrl})
    : _plain = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Accept': 'application/json'},
          validateStatus: (s) => s != null && s < 500,
        ),
      );

  final TokenStorage tokens;

  /// A Dio without interceptors, used for refresh and for the retry.
  final Dio _plain;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['public'] != true) {
      final token = await tokens.accessToken;
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final req = response.requestOptions;
    final needsRefresh =
        response.statusCode == 401 &&
        req.extra['public'] != true &&
        req.extra['retried'] != true;

    if (!needsRefresh) {
      handler.next(response);
      return;
    }

    // Another request in the line may already have got new tokens.
    String? access = await tokens.accessToken;
    final sent = req.headers['Authorization'];
    if (access == null || sent == 'Bearer $access') {
      try {
        access = await _refresh();
      } on DioException {
        // No internet during refresh: keep the tokens, do not log out.
        handler.next(response);
        return;
      }
    }

    if (access == null) {
      SessionManager.instance.expire();
      handler.next(response);
      return;
    }

    try {
      req.headers['Authorization'] = 'Bearer $access';
      req.extra['retried'] = true;
      final retry = await _plain.fetch<dynamic>(req);
      handler.resolve(retry);
    } on DioException catch (e) {
      handler.reject(e);
    }
  }

  /// Returns the new access token, or null when the refresh token is refused.
  Future<String?> _refresh() async {
    final refresh = await tokens.refreshToken;
    if (refresh == null) return null;

    final res = await _plain.post<dynamic>(
      AppUrls.refresh,
      data: {'refresh_token': refresh, 'client': 'app'},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final body = res.data;
    if (res.statusCode == 200 && body is Map && body['status'] == true) {
      final access = body['access_token'] as String;
      final newRefresh = body['refresh_token'] as String;
      await tokens.save(access, newRefresh);
      return access;
    }

    if (res.statusCode == 401 || res.statusCode == 403) {
      await tokens.clear();
    }
    return null;
  }
}
