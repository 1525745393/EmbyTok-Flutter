// 基于 Dio 的 API 客户端封装：统一配置、Token 注入、错误处理与日志
// 改造说明：
// - 错误处理统一返回 AppError，替代裸 String
// - GET 请求支持按需指数退避重试（retry: true）
// - 去重 key 加入 baseUrl + token，修复跨账号错误复用问题

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_error.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/formatters.dart';

class ApiClient {

  ApiClient({String? baseUrl, bool? validateCertificate})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl ?? '',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          contentType: Headers.jsonContentType,
          // 使用 Emby 官方客户端风格的 User-Agent，避免 Cloudflare WAF
          // 拦截 Dart 默认 UA (Dart/x.x.x) 的 DELETE 等写操作请求
          headers: {
            'User-Agent': 'EmbyTok/1.0.0 (Android)',
          },
        )) {
    // 优先使用传入参数，否则使用全局配置
    final shouldValidate =
        validateCertificate ?? !_globalAllowSelfSignedCertificate;
    _setupCertificateValidation(shouldValidate);
    _setupInterceptors();
  }

  /// 测试友好的构造函数，允许注入自定义 Dio 实例
  ApiClient.withDio(this._dio, {String? baseUrl}) {
    if (baseUrl != null) {
      _dio.options.baseUrl = baseUrl;
    }
    _setupInterceptors();
  }
  final Dio _dio;
  String? _token;

  /// 收到 401 时回调（由持有者注入，如 auth 层登出）。
  ///
  /// 回调携带本次失败请求的 baseUrl，持有者据此定位失效的目标会话槽，
  /// 避免旧台迟到的 401 误失效当前激活台。登录页服务器探测等临时 ApiClient
  /// 实例不注入此回调，避免「未登录访问受保护接口」被误判为登出事件。
  void Function(String? baseUrl)? onUnauthorized;

  /// 全局配置：是否允许自签名证书（在 App 启动时加载）
  ///
  /// 所有 ApiClient 实例在创建时读取此配置，
  /// 修改后需要重启 App 才能生效。
  static bool _globalAllowSelfSignedCertificate = false;

  /// 加载全局证书校验配置（推荐在 main() 中调用）
  static Future<void> loadGlobalSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _globalAllowSelfSignedCertificate =
          prefs.getBool(kStorageKeyAllowSelfSignedCertificate) ?? false;
    } catch (_) {
      // 加载失败时使用默认值（启用证书校验）
      _globalAllowSelfSignedCertificate = false;
    }
  }

  // GET 请求去重：相同 path + queryParameters 的并发请求复用同一个 Future
  final Map<String, Completer<Response<dynamic>>> _pendingGets = {};

  /// 配置 SSL 证书校验
  ///
  /// [validateCertificate] 为 true 时启用证书校验（默认），
  /// 为 false 时允许自签名证书（仅内网调试用，存在安全风险）。
  /// 双向切换：true → 恢复默认 adapter，false → 注入 badCertificateCallback。
  void _setupCertificateValidation(bool validateCertificate) {
    try {
      if (validateCertificate) {
        // 恢复默认 adapter（含正常证书校验）
        _dio.httpClientAdapter = IOHttpClientAdapter();
      } else {
        // Dio 5.x：用 IOHttpClientAdapter.createHttpClient 注入 badCertificateCallback
        _dio.httpClientAdapter = IOHttpClientAdapter(
          createHttpClient: () => HttpClient()
            ..badCertificateCallback = (X509Certificate cert, String host, int port) => true,
        );
      }
    } catch (e, st) {
      debugPrint('切换证书校验失败: $e\n$st');
    }
  }

  /// 运行时切换证书校验
  ///
  /// 注意：切换后已建立的连接不受影响，仅对新连接生效。
  void setValidateCertificate(bool validate) {
    _setupCertificateValidation(validate);
  }

  /// 从 baseUrl 提取 Origin（scheme://host:port），用于设置 Origin/Referer 头
  static String? _originFromBaseUrl(String baseUrl) {
    try {
      final uri = Uri.parse(baseUrl);
      if (uri.host.isEmpty) return null;
      return '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
    } catch (_) {
      return null;
    }
  }

  /// 暴露内部 Dio 实例，用于测试验证
  Dio get dio => _dio;

  /// 当前配置的 baseUrl（供 service 层判断是否需要切换）
  String? get optionsBaseUrl => _dio.options.baseUrl;

  // Emby 客户端标识前缀（不含 Token）
  // Token 在拦截器中动态内嵌，避免登录前后头部格式不一致
  static const _clientAuthPrefix =
      'MediaBrowser Client="EmbyTok", Device="Mobile",'
      ' DeviceId="embytok-client", Version="1.0.0"';

  // 注册拦截器：自动注入符合 Emby 规范的 X-Emby-Authorization 头
  //
  // Emby API 规范要求 Token 内嵌在 X-Emby-Authorization 中：
  //   MediaBrowser Client="...", ..., Token="<token>"
  // 同时保留 X-Emby-Token 头以兼容旧版 Emby 服务器（双头策略）。
  // 未登录时（token 为 null）仅发送客户端标识，用于登录请求本身。
  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.extra['_startTime'] = DateTime.now().millisecondsSinceEpoch;
          final token = _token;
          if (token != null && token.isNotEmpty) {
            // 已登录：将 Token 内嵌到 X-Emby-Authorization（Emby 规范要求）
            options.headers['X-Emby-Authorization'] =
                '$_clientAuthPrefix, Token="$token"';
            // 同时发送多种 Token 头兼容不同版本/反代配置的 Emby 服务器
            options.headers['X-Emby-Token'] = token;
            options.headers['X-MediaBrowser-Token'] = token;
          } else {
            // 未登录（如登录请求本身）：仅发送客户端标识
            options.headers['X-Emby-Authorization'] = _clientAuthPrefix;
          }
          // 仅在请求未指定 Accept 时设置默认值
          // 字幕请求需要 Accept: text/plain，不能被覆盖
          options.headers.putIfAbsent('Accept', () => 'application/json');
          // 加 Origin/Referer 头，避免 Cloudflare Bot Fight Mode 拦截
          // 无 Origin 的请求被识别为机器人，DELETE 等写操作返回 403
          final base = _dio.options.baseUrl;
          if (base.isNotEmpty) {
            final origin = _originFromBaseUrl(base);
            if (origin != null) {
              options.headers.putIfAbsent('Origin', () => origin);
              options.headers.putIfAbsent('Referer', () => '$origin/');
            }
          }
          // DELETE 请求：移除额外 Token 头，只保留 X-Emby-Authorization
          // 参考 EmbyX 实现：Cloudflare WAF 可能拦截带旧版 Token 头的 DELETE
          if (options.method.toUpperCase() == 'DELETE') {
            options.headers.remove('X-Emby-Token');
            options.headers.remove('X-MediaBrowser-Token');
          }
          // DELETE 无 body 时移除 content-type 头，避免 Cloudflare WAF
          // 因"有 Content-Type: application/json 但无 body"的 DELETE 请求返回 403
          if (options.method.toUpperCase() == 'DELETE' && options.data == null) {
            options.headers.remove('content-type');
            options.headers.remove('Content-Type');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          final req = response.requestOptions;
          final start = req.extra['_startTime'] as int?;
          final ms = start != null ? DateTime.now().millisecondsSinceEpoch - start : null;
          final data = {
            'method': req.method,
            'path': req.path,
            'status': response.statusCode,
            if (ms != null) 'ms': ms,
          };
          if (ms != null && ms > 3000) {
            AppLogger.warn('慢请求', tag: 'network', data: data);
          } else {
            AppLogger.info('API 响应', tag: 'network', data: data);
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          final req = error.requestOptions;
          final start = req.extra['_startTime'] as int?;
          final ms = start != null ? DateTime.now().millisecondsSinceEpoch - start : null;
          AppLogger.warn('API 请求失败', tag: 'network', data: {
            'method': req.method,
            'path': req.path,
            'status': error.response?.statusCode,
            'type': error.type.name,
            'error': error.message,
            if (ms != null) 'ms': ms,
          });
          if (error.response?.statusCode == 403) {
            AppLogger.warn('HTTP 403 请求详情', data: {
              'method': req.method,
              'path': req.path,
              'contentType': req.contentType,
              'hasBody': req.data != null,
              'headers': req.headers.keys.toList(),
              'responseHeaders': error.response?.headers.map.map((k, v) => MapEntry(k, v.join(','))),
            });
          }
          return handler.next(error);
        },
      ),
    );
  }

  // 更新 baseUrl
  void setBaseUrl(String url) {
    // 本地模式 serverUrl 为 local://，Dio 不接受非 http(s) URL，直接忽略
    if (!url.startsWith('http://') && !url.startsWith('https://')) return;
    _dio.options.baseUrl = url;
  }

  // 设置 Token（会被拦截器注入到请求头）
  void setToken(String token) {
    _token = token;
  }

  // 清除 Token
  void clearToken() {
    _token = null;
  }

  /// 清空全部认证凭据（Token + baseUrl），与 setupAuth/clearAuth 对称；
  /// 登出/重置后调用，避免旧凭据随下次裸请求残留到请求头。
  void clearCredentials() {
    _token = null;
    _dio.options.baseUrl = '';
  }

  // 统一错误处理：将 DioException 转换为 AppError
  //
  // 返回 AppError 而非 String，让上层能根据 type 做差异化处理
  // （如 401 跳登录、网络错误自动重试等）
  AppError _handleError(DioException e, {StackTrace? stackTrace}) {
    final st = stackTrace ?? e.stackTrace;
    // 超时类
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return AppError.timeout(debugMessage: e.toString(), stackTrace: st);
    }
    // 连接错误（DNS、握手、连接被拒绝等）
    if (e.type == DioExceptionType.connectionError || e.response == null) {
      return AppError.network(debugMessage: e.toString(), stackTrace: st);
    }
    // 有 HTTP 响应的错误，按状态码分类
    final status = e.response?.statusCode;
    final data = e.response?.data;
    String detail = '';
    if (data is Map<String, dynamic>) {
      detail =
          (data['detail'] as String?) ?? (data['message'] as String?) ?? '';
    } else if (data is String) {
      detail = data;
    }
    // HTML 解码错误信息（服务器可能返回 HTML 编码的错误）
    detail = htmlDecode(detail);

    if (status == 401) {
      // 触发全局登出回调（如 token 过期自动回登录页）；回调由持有者
      // 保证幂等（AuthNotifier.logout 有防重入），多次 401 并发安全。
      // 带上本次请求 baseUrl，供持有者按端点定位失效槽。
      onUnauthorized?.call(e.requestOptions.baseUrl);
      return AppError(
        type: ErrorType.unauthorized,
        message: detail.isNotEmpty ? detail : '登录已失效，请重新登录',
        debugMessage: e.toString(),
        statusCode: status,
        stackTrace: st,
      );
    }
    if (status == 403) {
      return AppError(
        type: ErrorType.forbidden,
        message: detail.isNotEmpty ? detail : '访问被拒绝',
        debugMessage: e.toString(),
        statusCode: status,
        stackTrace: st,
      );
    }
    if (status == 404) {
      return AppError(
        type: ErrorType.notFound,
        message: detail.isNotEmpty ? detail : '资源未找到',
        debugMessage: e.toString(),
        statusCode: status,
        stackTrace: st,
      );
    }
    if (status != null && status >= 500) {
      return AppError.serverError(
        statusCode: status,
        message: detail.isNotEmpty ? '服务器错误：$detail' : '服务器错误',
        debugMessage: e.toString(),
        stackTrace: st,
      );
    }
    return AppError.unknown(
      message: detail.isNotEmpty ? detail : '请求失败：${e.message}',
      debugMessage: e.toString(),
      stackTrace: st,
    );
  }

  Future<Response<T>> _request<T>(
    String path, {
    required String method,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.request<T>(
        path,
        options: Options(
          method: method,
          headers: headers,
        ),
        queryParameters: queryParameters,
        data: data,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e, st) {
      // 统一转换为 AppError 抛出，上层 catch AppError 即可
      throw _handleError(e, stackTrace: st);
    } catch (e, st) {
      // 非 DioException（如序列化错误），统一包装为未知错误
      throw AppError.unknown(
        message: '请求异常：$e',
        debugMessage: e.toString(),
        stackTrace: st,
      );
    }
  }

  /// GET 请求：支持去重和按需指数退避重试
  ///
  /// 参数：
  /// - [retry] 是否启用指数退避重试，默认 false
  ///   启用后对可重试错误（网络错误/超时/5xx）自动重试，最多 2 次
  ///   初始延迟 500ms，退避因子 2.0（500ms → 1000ms）
  /// - [cancelToken] 传了 cancelToken 的请求不参与去重，
  ///   避免一个调用方取消导致所有复用方都被取消的问题。
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool retry = false,
    CancelToken? cancelToken,
  }) async {
    // 有 cancelToken 的请求不参与去重：避免一个调用方取消导致所有复用方都被取消
    if (cancelToken != null) {
      return retry
          ? await _requestWithRetry<T>(
              path,
              queryParameters: queryParameters,
              headers: headers,
              cancelToken: cancelToken,
            )
          : await _request<T>(path,
              method: 'GET',
              queryParameters: queryParameters,
              headers: headers,
              cancelToken: cancelToken);
    }

    // 生成请求去重 key：baseUrl + token + path + 排序后的 queryParameters
    // 加入 baseUrl 和 token 防止跨账号请求错误复用
    final key = _buildDedupeKey(path, queryParameters, headers);
    // 如果已有相同 key 的请求在进行中，等待其完成并复用结果
    final existing = _pendingGets[key];
    if (existing != null) {
      final cached = await existing.future;
      // 不直接 cast Response<dynamic> as Response<T>（跨泛型 T 会 TypeError），
      // 而是按字段重建 Response<T>，让 data 层的 cast 更安全
      return Response<T>(
        data: cached.data as T,
        requestOptions: cached.requestOptions,
        statusCode: cached.statusCode,
        statusMessage: cached.statusMessage,
        headers: cached.headers,
        isRedirect: cached.isRedirect,
        redirects: cached.redirects,
        extra: cached.extra,
      );
    }
    // 创建新的 Completer 并发起新请求
    final completer = Completer<Response<dynamic>>();
    _pendingGets[key] = completer;
    try {
      final response = retry
          ? await _requestWithRetry<T>(
              path,
              queryParameters: queryParameters,
              headers: headers,
            )
          : await _request<T>(path,
              method: 'GET',
              queryParameters: queryParameters,
              headers: headers);
      completer.complete(response);
      return response;
    } catch (e) {
      // 注册默认错误处理 listener，避免 completeError 在没有其他监听者时
      // 产生未处理异步错误（测试框架会因此失败）。
      // 当有复用方在 await existing.future 时，它也会收到错误
      // （Future 支持多个 listener，错误会广播到所有 listener）。
      unawaited(completer.future.then((_) {}, onError: (Object _) {}));
      completer.completeError(e);
      rethrow;
    } finally {
      // 无论成功或失败，都从 map 中移除 key，确保下次请求可以正常发送
      _pendingGets.remove(key);
    }
  }

  /// 指数退避重试：仅用于 GET 请求
  ///
  /// 重试策略：
  /// - 最多重试 2 次（共 3 次请求）
  /// - 初始延迟 500ms，退避因子 2.0（500ms → 1000ms）
  /// - 仅对可重试错误重试（网络错误、超时、5xx 服务器错误）
  /// - 4xx 错误（401/403/404）不重试，重试无意义
  Future<Response<T>> _requestWithRetry<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    const maxRetries = 2;

    Object? lastError;
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await _request<T>(
          path,
          method: 'GET',
          queryParameters: queryParameters,
          headers: headers,
          cancelToken: cancelToken,
        );
      } on AppError catch (e) {
        lastError = e;
        // 不可重试的错误直接抛出
        if (!e.isRetryable) rethrow;
        // 已达最大重试次数，抛出最后一次错误
        if (attempt == maxRetries) rethrow;
        // 计算退避延迟：500ms * 2^attempt（500, 1000, 2000...）
        // 使用整数乘法避免 double.pow 的导入
        final delayMs = 500 * (1 << attempt); // 1<<0=1, 1<<1=2, 1<<2=4
        await Future<void>.delayed(Duration(milliseconds: delayMs));
      } catch (e) {
        // 非 AppError 错误直接抛出（理论上不会走到这里，_request 已统一转换）
        rethrow;
      }
    }
    // 理论上不会走到这里，但为了让分析器满意
    throw lastError ?? AppError.unknown(message: '重试失败');
  }

  /// 生成 GET 请求去重 key：baseUrl + token + path + queryParameters + headers
  ///
  /// 加入 headers 防止同路径不同 Accept 类型等场景下错误复用。
  String _buildDedupeKey(String path, Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers) {
    final baseUrl = _dio.options.baseUrl;
    final token = _token ?? '';
    final prefix = '$baseUrl|$token|';
    String key = '$prefix$path';
    if (queryParameters != null && queryParameters.isNotEmpty) {
      final sortedKeys = queryParameters.keys.toList()..sort();
      final parts = <String>[];
      for (final k in sortedKeys) {
        parts.add('$k=${queryParameters[k]}');
      }
      key += '?${parts.join('&')}';
    }
    // 将自定义 headers 也纳入 key，区分不同 Accept 等配置的请求
    if (headers != null && headers.isNotEmpty) {
      final headerKeys = headers.keys.toList()..sort();
      final headerParts = <String>[];
      for (final k in headerKeys) {
        headerParts.add('$k:${headers[k]}');
      }
      key += '#${headerParts.join(';')}';
    }
    return key;
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) =>
      _request<T>(path,
          method: 'POST',
          data: data,
          queryParameters: queryParameters,
          headers: headers,
          cancelToken: cancelToken);

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) =>
      _request<T>(path,
          method: 'PUT',
          data: data,
          queryParameters: queryParameters,
          headers: headers,
          cancelToken: cancelToken);

  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    dynamic data,
    CancelToken? cancelToken,
  }) =>
      _request<T>(path,
          method: 'DELETE',
          queryParameters: queryParameters,
          headers: headers,
          data: data,
          cancelToken: cancelToken);
}
