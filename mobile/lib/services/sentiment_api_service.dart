import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/sentiment_result.dart';

class SentimentApiService {
  // Analyze the submitted text using the FastAPI backend.
  Future<SentimentResult> analyzeText(String text) async {
    if (text.trim().isEmpty) {
      throw const ApiException('Please enter some text.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.analyzeEndpoint}');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'text': text.trim()}),
          )
          .timeout(ApiConfig.requestTimeout);

      // Decode the JSON response.
      final dynamic responseData;

      try {
        responseData = jsonDecode(response.body);
      } on FormatException {
        throw const ApiException('The server returned an invalid response.');
      }

      // Handle unsuccessful HTTP responses.
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          _getErrorMessage(responseData, response.statusCode),
          statusCode: response.statusCode,
        );
      }

      // Verify that the response is a JSON object.
      if (responseData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format from the server.');
      }

      // Convert JSON into our SentimentResult model.
      try {
        return SentimentResult.fromJson(responseData);
      } on TypeError {
        throw const ApiException(
          'The server response has an unexpected structure.',
        );
      }
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Cannot connect to the backend. Check your network connection.',
      );
    } on TimeoutException {
      throw const ApiException('The request timed out. Please try again.');
    } on http.ClientException {
      throw const ApiException('Unable to communicate with the backend.');
    }
  }

  // Extract an error message returned by FastAPI.
  String _getErrorMessage(dynamic data, int statusCode) {
    if (data is Map<String, dynamic>) {
      final detail = data['detail'];

      if (detail is String) {
        return detail;
      }

      if (detail is List) {
        return detail
            .map((item) {
              if (item is Map && item['msg'] != null) {
                return item['msg'].toString();
              }

              return item.toString();
            })
            .join(', ');
      }
    }

    return 'Request failed with status code $statusCode.';
  }
}

// Custom exception for API errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
