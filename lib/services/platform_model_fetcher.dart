import 'dart:convert';
import 'dart:io';

import '../ai/providers/claude_tool_provider.dart';
import '../models/ai_platform.dart';

/// 从 AI 平台接口拉取可用模型 ID 列表的共享辅助工具。
Future<List<String>> fetchPlatformModelsFromApi(AIPlatform platform) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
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
      final modelsUrl = '$endpoint/models';
      final request = await client.getUrl(Uri.parse(modelsUrl));
      if (platform.apiKey.isNotEmpty) {
        request.headers.add('x-goog-api-key', platform.apiKey);
      }
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception(
          'API returned error: ${response.statusCode}\nURL: $modelsUrl\n$responseBody',
        );
      }

      final data = jsonDecode(responseBody);
      if (data is Map && data.containsKey('models')) {
        final modelsData = data['models'] as List;
        const excludedPatterns = [
          'embedding',
          'imagen',
          'veo',
          '-tts',
          'robotics',
          'computer-use',
          'nano-banana',
          'aqa',
          'deep-research',
        ];
        return modelsData
            .where((m) {
              final name = m['name'] as String? ?? '';
              final methods = m['supportedGenerationMethods'] as List? ?? [];
              if (!methods.contains('generateContent') &&
                  !methods.contains('interactions')) {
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
      final modelsUrl = '$normalizedEndpoint/models';
      final request = await client.getUrl(Uri.parse(modelsUrl));
      if (platform.apiKey.isNotEmpty) {
        request.headers.add('Authorization', 'Bearer ${platform.apiKey}');
      }
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception(
          'API returned error: ${response.statusCode}\n$responseBody',
        );
      }
      final data = jsonDecode(responseBody);
      if (data is Map && data.containsKey('data')) {
        return (data['data'] as List).map((m) => m['id'] as String).toList();
      }
      throw Exception('API returned invalid format');
    }

    if (platform.type == 'claude') {
      final modelsUrl = '$normalizedEndpoint/models';
      final request = await client.getUrl(Uri.parse(modelsUrl));
      request.headers.add('X-Api-Key', platform.apiKey);
      request.headers.add(
        'anthropic-version',
        ClaudeToolProvider.defaultAnthropicVersion,
      );
      request.headers.add('Content-Type', 'application/json');

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception(
          'API returned error: ${response.statusCode}\nURL: $modelsUrl\n$responseBody',
        );
      }
      final data = jsonDecode(responseBody);
      if (data is Map && data.containsKey('data')) {
        return (data['data'] as List)
            .where((m) => m is Map && m['id'] != null)
            .map((m) => m['id'] as String)
            .toList();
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
    final request = await client.getUrl(Uri.parse(modelsUrl));
    if (platform.apiKey.isNotEmpty) {
      request.headers.add('Authorization', 'Bearer ${platform.apiKey}');
      if (platform.type == 'xiaomimimo') {
        request.headers.add('api-key', platform.apiKey);
      }
    }

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode != 200) {
      throw Exception(
        'API returned error: ${response.statusCode}\n$responseBody',
      );
    }
    final data = jsonDecode(responseBody);
    if (data is Map && data.containsKey('data')) {
      return (data['data'] as List).map((m) => m['id'] as String).toList();
    }
    throw Exception('API returned invalid format');
  } finally {
    client.close();
  }
}
