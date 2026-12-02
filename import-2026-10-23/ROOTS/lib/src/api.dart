import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  const ApiException(this.message, [this.status = 0]);
  final String message;
  final int status;
  @override
  String toString() => message;
}

class RootsApi {
  RootsApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_URL',
            defaultValue: 'http://127.0.0.1:8080/api',
          );
  final http.Client _client;
  final String baseUrl;
  String? token;
  Future<void> restore() async {
    token = (await SharedPreferences.getInstance()).getString(
      'roots.session.v2',
    );
  }

  Future<void> remember(String value) async {
    token = value;
    await (await SharedPreferences.getInstance()).setString(
      'roots.session.v2',
      value,
    );
  }

  Future<void> forget() async {
    token = null;
    await (await SharedPreferences.getInstance()).remove('roots.session.v2');
  }

  Future<dynamic> request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      final request = http.Request(method, Uri.parse('$baseUrl$path'));
      request.headers['Content-Type'] = 'application/json';
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (body != null) request.body = jsonEncode(body);
      final response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 18)),
      ).timeout(const Duration(seconds: 18));
      dynamic decoded;
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        decoded = null;
      }
      if (response.statusCode >= 400) {
        throw ApiException(
          decoded is Map
              ? decoded['message']?.toString() ?? 'Please try again.'
              : 'The service could not complete this request. Try again.',
          response.statusCode,
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The connection is slow. Your changes were not confirmed. Please try again.',
      );
    } catch (_) {
      throw const ApiException(
        'Cannot reach ROOTS. Check the connection and make sure the demo server is running.',
      );
    }
  }

  Future<List<FarmPost>> posts(String path) async =>
      ((await request('GET', path)) as List)
          .map((p) => FarmPost.fromJson(Map<String, dynamic>.from(p)))
          .toList();
  void close() => _client.close();
}

@immutable
class FarmPost {
  const FarmPost({
    required this.id,
    required this.crop,
    required this.title,
    required this.body,
    required this.name,
    required this.village,
    required this.status,
    required this.reason,
    required this.language,
    this.photo,
    this.sample = false,
  });
  final String id, crop, title, body, name, village, status, reason, language;
  final String? photo;
  final bool sample;
  int get localId =>
      id.codeUnits.fold(0, (value, unit) => (value * 31 + unit) & 0x3fffffff);
  factory FarmPost.fromJson(Map<String, dynamic> p) => FarmPost(
    id: p['id'],
    crop: p['crop'],
    title: p['title'],
    body: p['body'],
    name: p['name'],
    village: p['village'],
    status: p['status'],
    reason: p['reason'] ?? '',
    language: p['language'],
    photo: p['photo'],
    sample: p['sample'] == true,
  );
}
