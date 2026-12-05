import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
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
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    request.headers['Content-Type'] = 'application/json';
    if (body != null) request.body = jsonEncode(body);
    return _json(request);
  }

  Map<String, String> get authorization =>
      token == null ? {} : {'Authorization': 'Bearer $token'};

  Uri videoUri(String postId) => Uri.parse('$baseUrl/posts/$postId/video');

  Future<Uint8List> videoBytes(String postId) async {
    final response = await _send(
      http.Request('GET', videoUri(postId)),
      timeout: const Duration(seconds: 90),
    );
    if (response.statusCode != 200) {
      throw ApiException('Video could not be loaded.', response.statusCode);
    }
    return response.bodyBytes;
  }

  Future<void> savePost({
    String? id,
    required Map<String, dynamic> post,
    Uint8List? video,
    String? filename,
  }) async {
    final path = id == null ? '/posts' : '/posts/$id';
    if (video == null) {
      await request(id == null ? 'POST' : 'PATCH', path, post);
      return;
    }
    final upload =
        http.MultipartRequest('POST', Uri.parse('$baseUrl$path/with-video'))
          ..files.addAll([
            http.MultipartFile.fromString(
              'post',
              jsonEncode(post),
              contentType: MediaType('application', 'json'),
            ),
            http.MultipartFile.fromBytes('video', video, filename: filename),
          ]);
    await _json(upload, timeout: const Duration(minutes: 3));
  }

  Future<http.Response> _send(
    http.BaseRequest request, {
    Duration timeout = const Duration(seconds: 18),
  }) {
    request.headers.addAll(authorization);
    return _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(timeout);
  }

  Future<dynamic> _json(
    http.BaseRequest request, {
    Duration timeout = const Duration(seconds: 18),
  }) async {
    try {
      final response = await _send(request, timeout: timeout);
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
    this.video,
    this.sample = false,
  });
  final String id, crop, title, body, name, village, status, reason, language;
  final String? photo, video;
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
    video: p['video'],
    sample: p['sample'] == true,
  );
}
