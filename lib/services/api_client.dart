import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Error dari API / jaringan dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  final int? status;
  const ApiException(this.message, {this.status});

  bool get isUnauthorized => status == 401;

  @override
  String toString() => message;
}

/// Pembungkus http: menambahkan token JWT, meng-encode JSON, dan
/// menerjemahkan format respons backend:
///   sukses -> { "data": ... }
///   gagal  -> { "error": { "message": "...", "code": "..." } }
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  /// Token JWT hasil login (disimpan di memori selama aplikasi berjalan).
  String? token;

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _send('POST', path, body);
  Future<dynamic> put(String path, [Map<String, dynamic>? body]) =>
      _send('PUT', path, body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(String method, String path,
      [Map<String, dynamic>? body]) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final encoded = body == null ? null : jsonEncode(body);

    final http.Response res;
    try {
      final Future<http.Response> req;
      switch (method) {
        case 'POST':
          req = http.post(uri, headers: headers, body: encoded);
        case 'PUT':
          req = http.put(uri, headers: headers, body: encoded);
        case 'DELETE':
          req = http.delete(uri, headers: headers);
        default:
          req = http.get(uri, headers: headers);
      }
      res = await req.timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException('Server tidak merespons, coba lagi');
    } on http.ClientException {
      throw const ApiException(
          'Tidak dapat terhubung ke server. Pastikan API sudah berjalan');
    }

    dynamic json;
    if (res.body.isNotEmpty) {
      try {
        json = jsonDecode(utf8.decode(res.bodyBytes));
      } on FormatException {
        throw ApiException('Respons server tidak valid', status: res.statusCode);
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json is Map<String, dynamic> ? json['data'] : null;
    }

    var message = 'Terjadi kesalahan (${res.statusCode})';
    if (json is Map<String, dynamic> && json['error'] is Map) {
      final m = (json['error'] as Map)['message'];
      if (m is String && m.isNotEmpty) {
        message = m[0].toUpperCase() + m.substring(1);
      }
    }
    throw ApiException(message, status: res.statusCode);
  }
}
