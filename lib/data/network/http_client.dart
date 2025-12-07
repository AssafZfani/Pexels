import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class HttpClient extends http.BaseClient {
  final http.Client _inner = http.Client();
  final String apiKey;

  HttpClient({required this.apiKey});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    request.headers['Authorization'] = apiKey;

    if (kDebugMode) {
      print('--- NETWORK LOG START ---');
      print('--> ${request.method} ${request.url}');
      print('Headers: ${request.headers}');
    }

    final response = await _inner.send(request);

    if (kDebugMode) {
      print('<-- ${response.statusCode} ${request.method} ${request.url}');
      print('--- NETWORK LOG END ---');
    }

    return response;
  }

  @override
  Future<http.Response> get(Uri url, {Map<String, String>? headers}) async {
    final mergedHeaders = {...?headers, 'Authorization': apiKey};

    final response = await _inner.get(url, headers: mergedHeaders);

    final body = response.body;
    final logBody = body.length > 500 ? '${body.substring(0, 500)}...' : body;
    if (kDebugMode) {
      print('RESPONSE BODY for ${url.path}: $logBody');
    }

    return response;
  }
}
