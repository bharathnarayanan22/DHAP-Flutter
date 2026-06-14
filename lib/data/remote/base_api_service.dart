import 'dart:convert';
import 'dart:io';

import 'package:dhap_flutter_project/core/config/api_config.dart';
import 'package:dhap_flutter_project/data/remote/api_exception.dart';
import 'package:dhap_flutter_project/data/remote/authenticated_client.dart';
import 'package:dhap_flutter_project/data/remote/paged_response.dart';
import 'package:http/http.dart' as http;

/// Shared HTTP plumbing for the domain API services (tasks, resources,
/// requests, responses, users, applications). Mirrors the error-mapping
/// conventions established by `AuthApiService`.
abstract class BaseApiService {
  final http.Client client;

  BaseApiService({http.Client? client})
      : client = client ?? AuthenticatedClient();

  Uri uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse('${ApiConfig.baseUrl}$path');
    return (query == null || query.isEmpty)
        ? base
        : base.replace(queryParameters: query);
  }

  /// Performs [method] and returns the decoded JSON body (or null for 204).
  /// Throws [ApiException] with a user-friendly message on failure.
  Future<dynamic> requestJson(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final target = uri(path, query);

    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await client.get(target);
        case 'POST':
          response = await client.post(
            target,
            headers: const {'Content-Type': 'application/json'},
            body: body == null ? null : jsonEncode(body),
          );
        case 'PATCH':
          response = await client.patch(
            target,
            headers: const {'Content-Type': 'application/json'},
            body: body == null ? null : jsonEncode(body),
          );
        case 'DELETE':
          response = await client.delete(target);
        default:
          throw ArgumentError('Unsupported method: $method');
      }
    } on SocketException {
      throw const ApiException('Cannot reach server. Is the backend running?');
    } on http.ClientException {
      throw const ApiException('Cannot reach server. Is the backend running?');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    throw ApiException(errorMessage(response), statusCode: response.statusCode);
  }

  /// Fetches a SINGLE page of a Spring `Page` endpoint (for infinite-scroll
  /// list screens that append page-by-page). Returns the [PagedResponse] so the
  /// caller can read `isLast` / `totalElements`.
  Future<PagedResponse<T>> fetchPage<T>(
    String path,
    T Function(Map<String, dynamic>) itemFromJson, {
    Map<String, String>? query,
    int page = 0,
    int size = 25,
  }) async {
    final json = await requestJson('GET', path, query: {
      ...?query,
      'page': '$page',
      'size': '$size',
    }) as Map<String, dynamic>;
    return PagedResponse.fromJson(json, itemFromJson);
  }

  /// Loops through every page of a Spring `Page` endpoint and returns the
  /// accumulated items. Keeps the app's "load everything locally, UI reads
  /// Couchbase" model — data volumes here are small.
  Future<List<T>> fetchAllPages<T>(
    String path,
    T Function(Map<String, dynamic>) itemFromJson, {
    Map<String, String>? query,
    int size = 20,
  }) async {
    final items = <T>[];
    var page = 0;
    PagedResponse<T> result;
    do {
      final json = await requestJson('GET', path, query: {
        ...?query,
        'page': '$page',
        'size': '$size',
      }) as Map<String, dynamic>;
      result = PagedResponse.fromJson(json, itemFromJson);
      items.addAll(result.content);
      page++;
    } while (!result.isLast && result.content.isNotEmpty);
    return items;
  }

  /// Extracts a user-friendly error from a non-2xx response.
  String errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final msg = decoded['message'] ?? decoded['error'];
        if (msg is String && msg.isNotEmpty) return msg;
      }
    } catch (_) {
      // Body wasn't JSON — fall through to status-based defaults.
    }

    switch (response.statusCode) {
      case 400:
        return 'Invalid request. Please check your details.';
      case 401:
        return 'Session expired. Please log in again.';
      case 403:
        return 'You are not allowed to do that.';
      case 404:
        return 'Not found. It may have been removed.';
      case 409:
        return 'Conflict — this action was already done or is no longer possible.';
      case 415:
        return 'Unsupported file type. Use an image or video.';
      default:
        return 'Something went wrong (${response.statusCode}). Please try again.';
    }
  }
}
