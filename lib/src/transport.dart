import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'errors.dart';
import 'page.dart';
import 'token_store.dart';

const sdkVersion = '0.1.0';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');

/// Everything between a resource method and the wire: token, time limit, retries, decoding.
class Transport {
  Transport({
    required String baseUrl,
    required this.username,
    required this.password,
    required this.timeout,
    required this.shipmentTimeout,
    required this.maxRetries,
    http.Client? httpClient,
    this.store,
    DateTime Function()? clock,
    Future<void> Function(Duration delay)? sleep,
  })  : baseUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl,
        _http = httpClient ?? http.Client(),
        _ownsHttp = httpClient == null,
        _clock = clock ?? DateTime.now,
        _sleep = sleep ?? Future<void>.delayed {
    if (username.isEmpty) {
      throw ArgumentError('Shipink: a username is required.');
    }
    if (password.isEmpty) {
      throw ArgumentError('Shipink: a password is required.');
    }
    if (timeout <= Duration.zero || shipmentTimeout <= Duration.zero) {
      throw ArgumentError('Shipink: a time limit must be above zero.');
    }
    if (maxRetries < 0) {
      throw ArgumentError('Shipink: maxRetries cannot be negative.');
    }
  }

  final String baseUrl;
  final String username;
  final String password;
  final Duration timeout;
  final Duration shipmentTimeout;
  final int maxRetries;
  final TokenStore? store;

  final http.Client _http;
  final bool _ownsHttp;
  final DateTime Function() _clock;
  final Future<void> Function(Duration delay) _sleep;

  String? _access;
  String? _refresh;
  DateTime _expiresAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _loaded = false;
  Future<String>? _renewing;

  String get _storeKey => 'shipink-token|$baseUrl|$username';

  void close() {
    if (_ownsHttp) _http.close();
  }

  // ─── What the resources call ──────────────────────────────────────────────

  /// For calls that must return an object.
  Future<T> one<T>(
    String method,
    String path,
    T Function(Map<String, dynamic> json) read, {
    Map<String, dynamic>? body,
    Duration? timeout,
    String? language,
  }) async {
    final (data, _) = await _send(
      method,
      path,
      body: body,
      timeout: timeout,
      language: language,
    );
    if (data is! Map<String, dynamic>) {
      throw ShipinkApiException(
        200,
        null,
        'Shipink answered $path without data.',
      );
    }
    return read(data);
  }

  Future<List<T>> list<T>(
    String method,
    String path,
    T Function(Map<String, dynamic> json) read, {
    Map<String, dynamic>? body,
  }) async {
    final (data, _) = await _send(method, path, body: body);
    return _items(data, read);
  }

  Future<void> delete(String path) async {
    await _send('DELETE', path);
  }

  Future<ShipinkPage<T>> page<T>(
    String path,
    int page,
    int limit,
    T Function(Map<String, dynamic> json) read, {
    Map<String, String?> filter = const {},
  }) async {
    if (page < 1) {
      throw ArgumentError.value(page, 'page', 'Shipink: pages start at 1.');
    }
    if (limit < 1 || limit > 100) {
      throw ArgumentError.value(
        limit,
        'limit',
        'Shipink: limit must be between 1 and 100.',
      );
    }
    final query = StringBuffer('?page=$page&limit=$limit');
    filter.forEach((name, value) {
      if (value != null && value.isNotEmpty) {
        query.write('&$name=${Uri.encodeComponent(value)}');
      }
    });
    final (data, total) = await _send('GET', '$path$query');
    return ShipinkPage(_items(data, read), total, page, limit);
  }

  /// Walks every page, fetching each one when the listener reaches it.
  Stream<T> all<T>(
    String path,
    T Function(Map<String, dynamic> json) read, {
    Map<String, String?> filter = const {},
  }) async* {
    for (var number = 1;; number++) {
      final page = await this.page(path, number, 100, read, filter: filter);
      for (final item in page.items) {
        yield item;
      }
      if (page.items.isEmpty || !page.hasMore) return;
    }
  }

  static String id(String path, String value) {
    if (value.isEmpty) {
      throw ArgumentError('Shipink: an id is required for $path.');
    }
    return '$path/${Uri.encodeComponent(value)}';
  }

  static List<T> _items<T>(
    Object? data,
    T Function(Map<String, dynamic> json) read,
  ) =>
      [
        if (data is List)
          for (final item in data)
            if (item is Map<String, dynamic>) read(item),
      ];

  // ─── One API call ─────────────────────────────────────────────────────────

  /// The data and, for lists, the total.
  Future<(Object?, int?)> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Duration? timeout,
    String? language,
  }) async {
    final payload = body == null ? null : jsonEncode(body);
    final limit = timeout ?? this.timeout;
    final isRead = method == 'GET';
    var reauthenticated = false;

    for (var attempt = 0;; attempt++) {
      final access = await _accessToken();

      final _Response response;
      try {
        response =
            await _roundTrip(method, path, access, payload, limit, language);
      } on ShipinkConnectionException {
        // A read that failed on the network is always safe to repeat. A timeout is not repeated.
        if (isRead && attempt < maxRetries) {
          await _pause(attempt);
          continue;
        }
        rethrow;
      }

      if (response.status == 401 && !reauthenticated) {
        // The token was rejected before its time: get a new one and try once more.
        reauthenticated = true;
        await _invalidate(access);
        attempt--;
        continue;
      }

      final parsed = _parse(response.body);
      // Answers are wrapped as {success, meta, data}. The docs show some of them unwrapped,
      // so a body that is not a wrapper is the data itself.
      final wrapper = parsed is Map<String, dynamic> &&
              (parsed.containsKey('success') ||
                  parsed.containsKey('meta') ||
                  parsed.containsKey('data'))
          ? parsed
          : null;
      final failed = wrapper != null && wrapper['success'] == false;

      if (response.status >= 200 && response.status < 300 && !failed) {
        if (parsed == null &&
            !const ['', 'null'].contains(response.body.trim())) {
          // A proxy's HTML page with a 200, for example.
          throw ShipinkApiException(
            response.status,
            null,
            'Shipink answered $path with something that is not JSON.',
            body: _snippet(response.body),
          );
        }
        if (wrapper == null) return (parsed, null);
        final meta = wrapper['meta'];
        final total = meta is Map<String, dynamic> ? meta['total'] : null;
        return (wrapper['data'], total is int ? total : null);
      }

      final error = _readError(response, parsed);
      final gateway = const [502, 503, 504].contains(response.status);
      if (attempt < maxRetries && (error.isRetryable || (isRead && gateway))) {
        await _pause(attempt);
        continue;
      }
      throw error;
    }
  }

  Future<_Response> _roundTrip(
    String method,
    String path,
    String? access,
    String? payload,
    Duration limit,
    String? language,
  ) async {
    final abort = Completer<void>();
    final request = http.AbortableRequest(
      method,
      Uri.parse('$baseUrl$path'),
      abortTrigger: abort.future,
    );
    request.headers['Accept'] = 'application/json';
    // Not in a browser: there an extra header can fail the cross-origin check.
    if (!_isWeb) request.headers['User-Agent'] = 'shipink-dart/$sdkVersion';
    if (access != null) request.headers['Authorization'] = 'Bearer $access';
    if (language != null && language.isNotEmpty) {
      request.headers['X-Language'] = language;
    }
    if (payload != null) {
      request.headers['Content-Type'] = 'application/json';
      request.bodyBytes = utf8.encode(payload);
    }

    Future<_Response> exchange() async {
      final answer = await _http.send(request);
      final bytes = await answer.stream.toBytes();
      return _Response(
        answer.statusCode,
        utf8.decode(bytes, allowMalformed: true),
      );
    }

    try {
      // One limit for the whole exchange, the body included.
      return await exchange().timeout(limit);
    } on TimeoutException {
      abort.complete(); // drops the connection
      throw ShipinkTimeoutException.of(method, path, limit);
    } on ShipinkException {
      rethrow;
    } on Exception catch (error) {
      throw ShipinkConnectionException(
        'Shipink could not be reached ($method $path): $error',
        cause: error,
      );
    }
  }

  Future<void> _pause(int attempt) =>
      _sleep(Duration(seconds: 1 << attempt)); // 1 s, 2 s, ...

  // ─── Token ────────────────────────────────────────────────────────────────

  /// Signs in once, keeps the token, and renews it shortly before it expires.
  Future<String> _accessToken() async {
    final current = _usable();
    if (current != null) return current;
    // Calls that arrive while a token is on its way wait for that one.
    final renewing = _renewing ??= _renew().whenComplete(() {
      _renewing = null;
    });
    return renewing;
  }

  String? _usable() =>
      _access != null && _clock().isBefore(_expiresAt) ? _access : null;

  Future<String> _renew() async {
    if (!_loaded) {
      _loaded = true;
      final kept = await store?.load(_storeKey);
      if (kept != null) {
        _access = kept.accessToken;
        _refresh = kept.refreshToken;
        _expiresAt = kept.expiresAt;
        final current = _usable();
        if (current != null) return current;
      }
    }

    Map<String, dynamic>? token;
    final refresh = _refresh;
    if (refresh != null) {
      try {
        token = await _requestToken({'refresh_token': refresh});
      } on ShipinkAuthException {
        token = null; // the refresh token expired too: full login
        _refresh = null; // and do not offer it again
      }
    }
    token ??= await _requestToken({'username': username, 'password': password});

    final stated = token['expires_in'];
    final lifetime = stated is num && stated > 0 ? stated.toDouble() : 300.0;
    final margin =
        lifetime / 2 < 60 ? lifetime / 2 : 60.0; // renew a little early

    final renewed = '${token['access_token']}';
    final nextRefresh = token['refresh_token'];
    _access = renewed;
    _refresh = nextRefresh == null ? null : '$nextRefresh';
    _expiresAt = _clock().add(
      Duration(milliseconds: ((lifetime - margin) * 1000).round()),
    );
    await _keep();
    return renewed;
  }

  /// Called when the API rejected a token: the next call gets a new one.
  Future<void> _invalidate(String access) async {
    if (_access != access) return; // another call has renewed it already
    _access = null;
    _expiresAt = DateTime.fromMillisecondsSinceEpoch(0);
    await _keep();
  }

  Future<void> _keep() async {
    await store?.save(
      _storeKey,
      StoredToken(
        accessToken: _access,
        refreshToken: _refresh,
        expiresAt: _expiresAt,
      ),
    );
  }

  Future<Map<String, dynamic>> _requestToken(
    Map<String, String> payload,
  ) async {
    final response = await _roundTrip(
      'POST',
      '/token',
      null,
      jsonEncode(payload),
      timeout,
      null,
    );

    final parsed = _parse(response.body);
    final body = parsed is Map<String, dynamic> ? parsed : <String, dynamic>{};
    final data = body['data'];
    final token = data is Map<String, dynamic> ? data : body;
    final access = token['access_token'];
    if (response.status >= 200 &&
        response.status < 300 &&
        access is String &&
        access.isNotEmpty) {
      return token;
    }

    // /token speaks OAuth: {"error": "invalid_grant", "error_description": "..."}.
    final meta = body['meta'];
    final info = meta is Map<String, dynamic> ? meta : <String, dynamic>{};
    final code = _text(body['error']) ?? _text(info['code']);
    final message = _text(body['error_description']) ??
        _text(info['message']) ??
        _text(body['message']) ??
        'Shipink login failed with HTTP ${response.status}.';
    // Only these say the credentials were turned down. A 5xx or 429 says nothing about them.
    if (const [400, 401, 403].contains(response.status)) {
      throw ShipinkAuthException(
        response.status,
        code,
        message,
        body: _snippet(response.body),
      );
    }
    throw ShipinkApiException(
      response.status,
      code,
      message,
      body: _snippet(response.body),
    );
  }

  // ─── Small helpers ────────────────────────────────────────────────────────

  static Object? _parse(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return null; // gateway error pages are not JSON
    }
  }

  static ShipinkApiException _readError(_Response response, Object? parsed) {
    final body = parsed is Map<String, dynamic> ? parsed : <String, dynamic>{};
    final meta = body['meta'];
    final info = meta is Map<String, dynamic> ? meta : <String, dynamic>{};
    final listed = info['details'];

    return ShipinkApiException(
      response.status,
      _text(info['code']) ?? _text(body['error']),
      _text(info['message']) ??
          _text(body['message']) ??
          _text(body['error_description']) ??
          'Shipink request failed with HTTP ${response.status}.',
      details: [
        if (listed is List)
          for (final detail in listed)
            if (detail is Map<String, dynamic>)
              ErrorDetail(
                _text(detail['field']) ?? '',
                _text(detail['error']) ?? '',
              ),
      ],
      body: _snippet(response.body),
    );
  }

  static String? _text(Object? value) =>
      (value is String || value is num) && '$value'.isNotEmpty
          ? '$value'
          : null;

  static String? _snippet(String body) => body.isEmpty
      ? null
      : (body.length > 2048 ? body.substring(0, 2048) : body);
}

class _Response {
  const _Response(this.status, this.body);

  final int status;
  final String body;
}
