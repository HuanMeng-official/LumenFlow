import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../ai/providers/claude_tool_provider.dart';
import '../models/ai_platform.dart';

const Duration _modelFetchTimeout = Duration(seconds: 20);
const int _maxModelResponseBytes = 5 * 1024 * 1024;
const int _maxErrorSnippetChars = 512;

Uri _parseValidatedModelsUri(String rawUrl) {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    throw const FormatException('Invalid API endpoint');
  }
  return uri;
}

String _redactUriForError(Uri uri) {
  return uri.replace(userInfo: '', query: '', fragment: '').toString();
}

String _truncateErrorBody(String body) {
  final trimmed = body.trim();
  if (trimmed.length <= _maxErrorSnippetChars) return trimmed;
  return '${trimmed.substring(0, _maxErrorSnippetChars)}...';
}

Future<String> _readBoundedResponseBody(HttpClientResponse response) async {
  final bytes = <int>[];
  await for (final chunk in response.timeout(_modelFetchTimeout)) {
    if (bytes.length + chunk.length > _maxModelResponseBytes) {
      throw const FormatException('API response exceeds size limit');
    }
    bytes.addAll(chunk);
  }
  return utf8.decode(bytes, allowMalformed: true);
}

List<String> _extractIdList(dynamic rawList) {
  if (rawList is! List) {
    throw Exception('API returned invalid format');
  }
  return rawList
      .whereType<Map<Object?, Object?>>()
      .map((m) => m['id'])
      .whereType<String>()
      .where((id) => id.isNotEmpty)
      .toList();
}

/// 从 AI 平台接口拉取可用模型 ID 列表的共享辅助工具。
Future<List<String>> fetchPlatformModelsFromApi(AIPlatform platform) async {
  final client = HttpClient()..connectionTimeout = _modelFetchTimeout;
  var normalizedEndpoint = platform.endpoint.trim();
  while (normalizedEndpoint.endsWith('/')) {
    normalizedEndpoint =
        normalizedEndpoint.substring(0, normalizedEndpoint.length - 1);
  }

  try {
    if (platform.type == 'gemini') {
      var endpoint = normalizedEndpoint;
      final modelsIndex = endpoint.indexOf('/models/');
      if (modelsIndex >= 0) {
        endpoint = endpoint.substring(0, modelsIndex);
      }
      if (endpoint.endsWith('/')) {
        endpoint = endpoint.substring(0, endpoint.length - 1);
      }
      if (endpoint.endsWith('/interactions')) {
        endpoint = endpoint.substring(
          0,
          endpoint.length - '/interactions'.length,
        );
      }
      if (endpoint.endsWith('/models')) {
        endpoint = endpoint.substring(0, endpoint.length - '/models'.length);
      }
      final modelsUri = _parseValidatedModelsUri('$endpoint/models');
      final request = await client.getUrl(modelsUri).timeout(_modelFetchTimeout);
      request.followRedirects = false;
      if (platform.apiKey.isNotEmpty) {
        request.headers.add('x-goog-api-key', platform.apiKey);
      }
      final response = await request.close().timeout(_modelFetchTimeout);
      final responseBody = await _readBoundedResponseBody(response);

      if (response.statusCode != 200) {
        throw Exception(
          'API returned error: ${response.statusCode}\nURL: ${_redactUriForError(modelsUri)}\n${_truncateErrorBody(responseBody)}',
        );
      }

      final data = jsonDecode(responseBody);
      if (data is Map && data['models'] is List) {
        final modelsData = data['models'] as List;
        const excludedPatterns = [
          'embedding',
          'veo',
          '-tts',
          'robotics',
          'computer-use',
          'aqa',
          'deep-research',
        ];
        return modelsData
            .whereType<Map<Object?, Object?>>()
            .where((m) {
              final name = m['name'];
              if (name is! String || name.isEmpty) return false;
              final rawMethods = m['supportedGenerationMethods'];
              final methods = rawMethods is List ? rawMethods : const <Object?>[];
              if (!methods.contains('generateContent') &&
                  !methods.contains('interactions') &&
                  !methods.contains('predict')) {
                return false;
              }
              for (final pattern in excludedPatterns) {
                if (name.contains(pattern)) return false;
              }
              return true;
            })
            .map((m) => m['name'] as String)
            .toList();
      }
      throw Exception('API returned invalid format');
    }

    if (platform.type == 'zhipu') {
      final modelsUri = _parseValidatedModelsUri('$normalizedEndpoint/models');
      final request = await client.getUrl(modelsUri).timeout(_modelFetchTimeout);
      request.followRedirects = false;
      if (platform.apiKey.isNotEmpty) {
        request.headers.add('Authorization', 'Bearer ${platform.apiKey}');
      }
      final response = await request.close().timeout(_modelFetchTimeout);
      final responseBody = await _readBoundedResponseBody(response);

      if (response.statusCode != 200) {
        throw Exception(
          'API returned error: ${response.statusCode}\n${_truncateErrorBody(responseBody)}',
        );
      }
      final data = jsonDecode(responseBody);
      if (data is Map && data.containsKey('data')) {
        return _extractIdList(data['data']);
      }
      throw Exception('API returned invalid format');
    }

    if (platform.type == 'claude') {
      final modelsUri = _parseValidatedModelsUri('$normalizedEndpoint/models');
      final request = await client.getUrl(modelsUri).timeout(_modelFetchTimeout);
      request.followRedirects = false;
      if (platform.apiKey.isNotEmpty) {
        request.headers.add('X-Api-Key', platform.apiKey);
      }
      request.headers.add(
        'anthropic-version',
        ClaudeToolProvider.defaultAnthropicVersion,
      );
      request.headers.add('Content-Type', 'application/json');

      final response = await request.close().timeout(_modelFetchTimeout);
      final responseBody = await _readBoundedResponseBody(response);

      if (response.statusCode != 200) {
        throw Exception(
          'API returned error: ${response.statusCode}\nURL: ${_redactUriForError(modelsUri)}\n${_truncateErrorBody(responseBody)}',
        );
      }
      final data = jsonDecode(responseBody);
      if (data is Map && data.containsKey('data')) {
        return _extractIdList(data['data']);
      }
      throw Exception('API returned invalid format');
    }

    // OpenAI 兼容端点格式
    final String modelsUrl;
    if (normalizedEndpoint.endsWith('/v1') ||
        normalizedEndpoint.contains('/v1/')) {
      modelsUrl = '$normalizedEndpoint/models';
    } else {
      modelsUrl = '$normalizedEndpoint/v1/models';
    }
    final modelsUri = _parseValidatedModelsUri(modelsUrl);
    final request = await client.getUrl(modelsUri).timeout(_modelFetchTimeout);
    request.followRedirects = false;
    if (platform.apiKey.isNotEmpty) {
      request.headers.add('Authorization', 'Bearer ${platform.apiKey}');
      if (platform.type == 'xiaomimimo') {
        request.headers.add('api-key', platform.apiKey);
      }
    }

    final response = await request.close().timeout(_modelFetchTimeout);
    final responseBody = await _readBoundedResponseBody(response);

    if (response.statusCode != 200) {
      throw Exception(
        'API returned error: ${response.statusCode}\n${_truncateErrorBody(responseBody)}',
      );
    }
    final data = jsonDecode(responseBody);
    if (data is Map && data.containsKey('data')) {
      return _extractIdList(data['data']);
    }
    throw Exception('API returned invalid format');
  } finally {
    client.close(force: true);
  }
}
