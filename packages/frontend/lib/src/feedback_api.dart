import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_models/shared_models.dart';

/// Defaults to the local Dart Frog dev server. Override at build time with
/// `--dart-define=API_BASE_URL=https://your-cloud-run-url` when pointing the
/// web app at a deployed backend.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);

/// Returns the current user's Firebase ID token, or `null` if signed out.
typedef IdTokenProvider = Future<String?> Function();

class FeedbackApi {
  FeedbackApi({
    this.baseUrl = apiBaseUrl,
    http.Client? client,
    IdTokenProvider? idTokenProvider,
  })  : _client = client ?? http.Client(),
        _idTokenProvider = idTokenProvider ?? (() async => null);

  final String baseUrl;
  final http.Client _client;
  final IdTokenProvider _idTokenProvider;

  Future<Map<String, String>> _authHeaders() async {
    final token = await _idTokenProvider();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<FeedbackItem>> list({String? search, FeedbackCategory? category}) async {
    final uri = Uri.parse('$baseUrl/feedback').replace(queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (category != null) 'category': category.name,
    });
    final response = await _client.get(uri);
    _ensureSuccess(response);
    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .cast<Map<String, dynamic>>()
        .map(FeedbackItem.fromJson)
        .toList();
  }

  Future<FeedbackStats> stats() async {
    final response = await _client.get(Uri.parse('$baseUrl/feedback/stats'));
    _ensureSuccess(response);
    return FeedbackStats.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<FeedbackItem> create(CreateFeedbackRequest request) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/feedback'),
      headers: await _authHeaders(),
      body: jsonEncode(request.toJson()),
    );
    _ensureSuccess(response);
    return FeedbackItem.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/feedback/$id'),
      headers: await _authHeaders(),
    );
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 400) {
      throw HttpException(
        'Request failed with status ${response.statusCode}: ${response.body}',
      );
    }
  }
}

class HttpException implements Exception {
  HttpException(this.message);
  final String message;

  @override
  String toString() => message;
}
