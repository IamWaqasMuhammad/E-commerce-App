import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:e_commerce_app/core/constants/api_constants.dart';
import 'package:http/http.dart' as http;

/// Exception thrown when an API request fails or returns `{ "success": false }`.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      statusCode != null ? 'ApiException($statusCode): $message' : message;
}

/// Lightweight REST client wrapper targeting [ApiConstants.baseUrl].
class ApiService {
  ApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConstants.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final filteredQuery = <String, String>{};
    if (queryParameters != null) {
      queryParameters.forEach((key, value) {
        final trimmed = value.trim();
        if (trimmed.isNotEmpty) {
          filteredQuery[key] = trimmed;
        }
      });
    }

    final uri = Uri.parse(
      '$_baseUrl$path',
    ).replace(queryParameters: filteredQuery.isEmpty ? null : filteredQuery);

    try {
      final response = await _client
          .get(
            uri,
            headers: const <String, String>{'Accept': 'application/json'},
          )
          .timeout(ApiConstants.requestTimeout);

      final decoded = _decodeBody(response.body);
      final isSuccessFlag = decoded['success'] as bool?;

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          isSuccessFlag == false) {
        final message =
            (decoded['message'] as String?) ??
            'Request failed with status ${response.statusCode}.';
        throw ApiException(message, statusCode: response.statusCode);
      }

      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Server request timed out. Please verify the API server is running.',
      );
    } on SocketException {
      throw const ApiException(
        'Unable to connect to the catalog API server. Please try again.',
      );
    } on http.ClientException catch (error) {
      throw ApiException('Network error: ${error.message}');
    } on FormatException {
      throw const ApiException('Received malformed JSON from catalog server.');
    }
  }

  Map<String, dynamic> _decodeBody(String rawBody) {
    if (rawBody.trim().isEmpty) return <String, dynamic>{};
    final dynamic parsed = jsonDecode(rawBody);
    if (parsed is Map<String, dynamic>) {
      return parsed;
    }
    throw const FormatException('Expected JSON object envelope.');
  }
}
