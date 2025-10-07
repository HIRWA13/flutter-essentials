import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_essentials/core/error/exceptions.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  final http.Client client;
  final String baseUrl;
  final Duration timeout;

  ApiClient({
    required this.client,
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
  });

  Map<String, String> _defaultHeaders(String? token) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) headers['Authorization'] = 'Bearer $token';

    return headers;
  }

  // parse the endpoint path
  Uri _uri(String path) {
    // path
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse(baseUrl + p);
  }

  // post

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = _uri(path);

    try {
      final response = await client
          .post(
            uri,
            headers: _defaultHeaders(token),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout);

      return _processResponse(response);
    } on SocketException {
      throw NetworkException('No internet connection');
    } on TimeoutException {
      throw NetworkException('Request timed out');
    }
  }

  // get
  Future<Map<String, dynamic>> get(String path, {String? token}) async {
    final uri = _uri(path);

    try {
      final response = await client.get(uri, headers: _defaultHeaders(token)).timeout(timeout);

      return _processResponse(response);
    } on SocketException {
      throw NetworkException('No internet connection');
    } on TimeoutException {
      throw NetworkException('Request timed out');
    }
  }

  Map<String, dynamic> _processResponse(http.Response response) {
    final status = response.statusCode;
    final body = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (status >= 200 && status < 300) {
      if (body is Map<String, dynamic>) return body;
      return {'data': body};
    } else {
      final message = (body is Map && body['message'] != null)
          ? body['message'].toString()
          : 'Unexpected error';
      throw ServerException(message, statusCode: status);
    }
  }
}
