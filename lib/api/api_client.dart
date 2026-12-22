import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'token_store.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// The user must sign in again: no tokens, or the refresh token was rejected.
class SessionExpired implements Exception {
  const SessionExpired();
}

class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStore tokens,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _baseUri = Uri.parse(baseUrl),
       _store = tokens,
       _http = httpClient ?? http.Client();

  static const _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  final Uri _baseUri;
  final TokenStore _store;
  final http.Client _http;
  final Duration timeout;
  Future<Tokens?>? _refreshing;

  Future<bool> hasSession() async => (await _store.read()) != null;

  Future<void> login(String username, String password) async {
    final response = await _http
        .post(
          _uri('/api/v1/auth/login/'),
          headers: _jsonHeaders,
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(timeout);
    if (response.statusCode == 200) {
      await _store.save(_tokensFrom(response));
      return;
    }
    if (response.statusCode == 401) {
      throw const ApiException(401, 'Wrong username or password.');
    }
    if (response.statusCode == 429) {
      throw const ApiException(
        429,
        'Too many attempts. Wait a minute and try again.',
      );
    }
    throw ApiException(response.statusCode, 'Sign in failed. Try again.');
  }

  Future<void> logout() async {
    final current = await _store.read();
    await _store.clear();
    if (current == null) {
      return;
    }
    try {
      await _http
          .post(
            _uri('/api/v1/auth/logout/'),
            headers: _jsonHeaders,
            body: jsonEncode({'refresh': current.refresh}),
          )
          .timeout(timeout);
    } on Exception {
      // The tokens are already gone from the phone; the server copy expires by itself.
    }
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) async {
    if (!auth) {
      return _decode(await _get(path, query, null));
    }
    final tokens = await _store.read();
    if (tokens == null) {
      throw const SessionExpired();
    }
    var response = await _get(path, query, tokens.access);
    if (response.statusCode == 401) {
      final fresh = await _freshTokens(tokens.access);
      if (fresh == null) {
        throw const SessionExpired();
      }
      response = await _get(path, query, fresh.access);
      if (response.statusCode == 401) {
        await _store.clear();
        throw const SessionExpired();
      }
    }
    return _decode(response);
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      _baseUri.replace(path: path, queryParameters: query);

  Future<http.Response> _get(
    String path,
    Map<String, String>? query,
    String? access,
  ) {
    return _http
        .get(
          _uri(path, query),
          headers: {
            'Accept': 'application/json',
            if (access != null) 'Authorization': 'Bearer $access',
          },
        )
        .timeout(timeout);
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode != 200) {
      throw ApiException(
        response.statusCode,
        'Request failed (${response.statusCode}).',
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// One refresh at a time. If another request already refreshed, use its tokens.
  Future<Tokens?> _freshTokens(String rejectedAccess) async {
    final current = await _store.read();
    if (current != null && current.access != rejectedAccess) {
      return current;
    }
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<Tokens?> _refresh() async {
    final current = await _store.read();
    if (current == null) {
      return null;
    }
    final response = await _http
        .post(
          _uri('/api/v1/auth/refresh/'),
          headers: _jsonHeaders,
          body: jsonEncode({'refresh': current.refresh}),
        )
        .timeout(timeout);
    if (response.statusCode != 200) {
      await _store.clear();
      return null;
    }
    final tokens = _tokensFrom(response);
    await _store.save(tokens);
    return tokens;
  }

  Tokens _tokensFrom(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Tokens(
      access: data['access'] as String,
      refresh: data['refresh'] as String,
    );
  }
}
