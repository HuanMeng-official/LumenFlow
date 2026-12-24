import 'dart:convert';

import '../../models/active_platform_config.dart';
import '../../models/ai_platform.dart';
import '../contracts/ai_content_part.dart';
import '../contracts/ai_message.dart';
import '../contracts/ai_request.dart';
import '../contracts/ai_stream_event.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import '../providers/ai_provider_factory.dart';
import '../providers/chat_completions_tool_provider.dart' show AIStreamingProvider;
import '../providers/comfyui_image_client.dart';
import '../providers/image_generation_support.dart';

export '../providers/comfyui_image_client.dart'
    show ComfyUiConfig, ComfyUiImageClient, ComfyUiWorkflowMode;

/// 解析后的图像生成路由目标（平台类型 + 端点 + 密钥 + 目标生图模型，或本地/局域网 ComfyUI）。
class ImageGenerationTarget {
  const ImageGenerationTarget({
    required this.apiType,
    required this.endpoint,
    required this.apiKey,
    required this.model,
    this.platformName = '',
    this.comfyUiConfig,
  });

  static const String comfyUiPlatformId = '__comfyui__';
  static const String comfyUiApiType = 'comfyui';

  final String apiType;
  final String endpoint;
  final String apiKey;
  final String model;
  final String platformName;
  final ComfyUiConfig? comfyUiConfig;

  bool get isComfyUi => apiType == comfyUiApiType && comfyUiConfig != null;
}

/// 根据当前会话平台、已配置平台列表与可选用户手动偏好，自动解析最佳生图模型路由目标。
///
/// 路由优先级：
/// 1. 用户在「工具管理」中显式指定的 ComfyUI 或生图平台与模型；
/// 2. 当前对话平台的 availableModels 中匹配到的生图模型（完美支持 Other 中转站与带 OAI/ 前缀的模型）；
/// 3. 当前对话平台为官方 openai / gemini / grok 时的默认生图模型兜底；
/// 4. 跨平台兜底：扫描其余已启用且已配置的平台（优先已有生图模型列表，其次 openai / gemini / grok）。
ImageGenerationTarget? resolveImageGenerationTarget({
  required ActivePlatformConfig activeConfig,
  required List<AIPlatform> allPlatforms,
  String preferredPlatformId = '',
  String preferredModel = '',
  ComfyUiConfig? comfyUiConfig,
}) {
  final trimmedPrefPlatform = preferredPlatformId.trim();
  final trimmedPrefModel = preferredModel.trim();

  // 0. 用户显式选择了 ComfyUI
  if (trimmedPrefPlatform == ImageGenerationTarget.comfyUiPlatformId) {
    if (comfyUiConfig != null && comfyUiConfig.isConfigured) {
      return ImageGenerationTarget(
        apiType: ImageGenerationTarget.comfyUiApiType,
        endpoint: comfyUiConfig.baseUrl,
        apiKey: '',
        model: comfyUiConfig.displayLabel,
        platformName: 'ComfyUI',
        comfyUiConfig: comfyUiConfig,
      );
    }
  }

  // 1. 用户显式指定了生图平台或模型
  if (trimmedPrefPlatform.isNotEmpty || trimmedPrefModel.isNotEmpty) {
    AIPlatform? chosen;
    if (trimmedPrefPlatform.isNotEmpty) {
      for (final p in allPlatforms) {
        if (p.id == trimmedPrefPlatform && p.isConfigured) {
          chosen = p;
          break;
        }
      }
    }
    if (chosen != null) {
      final model = trimmedPrefModel.isNotEmpty
          ? trimmedPrefModel
          : (_pickBestImageModel(chosen.availableModels) ??
                _defaultImageModelForPlatformType(chosen.type));
      if (model != null && model.isNotEmpty) {
        return ImageGenerationTarget(
          apiType: chosen.type,
          endpoint: chosen.endpoint,
          apiKey: chosen.apiKey,
          model: model,
          platformName: chosen.name,
        );
      }
    } else if (trimmedPrefModel.isNotEmpty && activeConfig.apiKey.isNotEmpty) {
      return ImageGenerationTarget(
        apiType: activeConfig.apiType,
        endpoint: activeConfig.endpoint,
        apiKey: activeConfig.apiKey,
        model: trimmedPrefModel,
      );
    }
  }

  // 2. 优先从当前对话所在平台的模型列表中挑选生图模型（涵盖 Other / OpenRouter / OpenAI / Gemini）
  final currentPlatform = activeConfig.platform;
  if (currentPlatform.isConfigured) {
    final detected = _pickBestImageModel(
      currentPlatform.availableModels,
      activeChatModel: activeConfig.model,
    );
    if (detected != null) {
      return ImageGenerationTarget(
        apiType: currentPlatform.type,
        endpoint: currentPlatform.endpoint,
        apiKey: currentPlatform.apiKey,
        model: detected,
        platformName: currentPlatform.name,
      );
    }
  }

  // 3. 当前对话平台本身支持官方默认生图模型
  final currentDefault = _defaultImageModelForPlatformType(activeConfig.apiType);
  if (currentDefault != null && activeConfig.apiKey.isNotEmpty) {
    return ImageGenerationTarget(
      apiType: activeConfig.apiType,
      endpoint: activeConfig.endpoint,
      apiKey: activeConfig.apiKey,
      model: currentDefault,
      platformName: currentPlatform.name,
    );
  }

  // 4. 跨平台兜底：先找模型列表里已有生图模型的已配置平台，再找官方 openai/gemini/grok
  final configuredOthers = allPlatforms
      .where((p) => p.enabled && p.isConfigured && p.id != currentPlatform.id)
      .toList(growable: false);

  for (final p in configuredOthers) {
    final detected = _pickBestImageModel(p.availableModels);
    if (detected != null) {
      return ImageGenerationTarget(
        apiType: p.type,
        endpoint: p.endpoint,
        apiKey: p.apiKey,
        model: detected,
        platformName: p.name,
      );
    }
  }

  for (final preferredType in const ['openai', 'gemini', 'grok']) {
    for (final p in configuredOthers) {
      if (p.type.toLowerCase() == preferredType) {
        final fallback = _defaultImageModelForPlatformType(p.type);
        if (fallback != null) {
          return ImageGenerationTarget(
            apiType: p.type,
            endpoint: p.endpoint,
            apiKey: p.apiKey,
            model: fallback,
            platformName: p.name,
          );
        }
      }
    }
  }

  return null;
}

String? _defaultImageModelForPlatformType(String apiType) {
  switch (apiType.trim().toLowerCase()) {
    case 'openai':
      return 'gpt-image-1';
    case 'gemini':
      return 'gemini-2.5-flash-image';
    case 'grok':
      return 'grok-2-image';
    default:
      return null;
  }
}

// 在平台的 availableModels 中按质量与同源性优先挑选最佳生图模型。
String? _pickBestImageModel(
  List<String> availableModels, {
  String activeChatModel = '',
}) {
  if (availableModels.isEmpty) return null;

  final candidates = availableModels
      .where(isKnownImageGenerationModel)
      .toList(growable: false);
  if (candidates.isEmpty) return null;

  // 若当前对话模型带中转前缀（如 OAI/gpt-6.3-astra），同前缀生图模型获得额外加分。
  final activeTrimmed = activeChatModel.trim().toLowerCase();
  final activeSlash = activeTrimmed.lastIndexOf('/');
  final activePrefix = activeSlash > 0
      ? activeTrimmed.substring(0, activeSlash + 1)
      : '';
  final activeIsGemini = activeTrimmed.contains('gemini');
  final activeIsGpt = activeTrimmed.contains('gpt');

  int score(String model) {
    final lower = model.trim().toLowerCase();
    final slash = lower.lastIndexOf('/');
    final base = slash >= 0 ? lower.substring(slash + 1) : lower;

    var s = 0;
    if (base.startsWith('gpt-image')) {
      s = 100;
      if (base.contains('1.5') || base.contains('2.')) s += 8;
      if (base.contains('mini')) s -= 5;
      if (activeIsGpt) s += 15;
    } else if (base.contains('-image') || base.contains('nano-banana')) {
      s = 95;
      if (base.contains('gemini-3') || base.contains('pro')) s += 5;
      if (activeIsGemini) s += 15;
    } else if (base.startsWith('imagen')) {
      s = 85;
      if (base.contains('4')) s += 4;
      if (activeIsGemini) s += 10;
    } else if (base.startsWith('gpt-4o-image')) {
      s = 80;
      if (activeIsGpt) s += 10;
    } else if (base.startsWith('dall-e-3')) {
      s = 70;
    } else if (base.startsWith('flux') ||
        base.startsWith('seedream') ||
        base.startsWith('grok-2-image') ||
        base.startsWith('grok-imagine-image') ||
        base.startsWith('ideogram') ||
        base.startsWith('cogview')) {
      s = 65;
    } else {
      s = 50;
    }

    if (activePrefix.isNotEmpty && lower.startsWith(activePrefix)) {
      s += 12;
    }
    return s;
  }

  candidates.sort((a, b) => score(b).compareTo(score(a)));
  return candidates.first;
}

/// 内置自动路由生图工具：让任意对话模型（如 GPT-6 / Gemini 4 / Claude / DeepSeek）
/// 在用户要求画图或修图时自动调用后端生图模型并将图片直接展示给用户。
class BuiltInImageGenerationTool implements CancellableToolExecutor {
  BuiltInImageGenerationTool({
    required this.target,
    this.referenceImages = const [],
    this.imageModeration,
    this.cancellationToken,
    AIStreamingProvider Function(String apiType)? providerFactory,
    this.comfyUiClient,
  }) : _providerFactory = providerFactory ?? AIProviderFactory.create;

  static const String toolName = 'builtin__generate_image';

  final ImageGenerationTarget target;
  final List<AIMediaPart> referenceImages;
  final String? imageModeration;
  final CancellationToken? cancellationToken;
  final AIStreamingProvider Function(String apiType) _providerFactory;
  final ComfyUiImageClient? comfyUiClient;

  static final AIToolDefinition definition = AIToolDefinition(
    name: toolName,
    description:
        'Generate a new image or edit user-attached reference images using the configured image generation model. '
        'ALWAYS call this tool when the user asks to draw, paint, illustrate, design, create, or edit an image. '
        'Never draw ASCII art or claim you cannot generate images when this tool is available. '
        'CRITICAL: Always write "prompt" and "negative_prompt" in English regardless of the conversation language, '
        'because most image generation models only interpret English prompts accurately. '
        'Only keep non-English characters verbatim inside quotation marks when the user explicitly wants that exact text rendered inside the image.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'prompt': {
          'type': 'string',
          'description':
              'MUST be written in clear, detailed English (translate non-English requests into English). '
              'Describe the subject, style, lighting, colors, and composition, or the edit instructions. '
              'Only keep non-English words verbatim inside quotes if they must literally appear as visible text in the image.',
        },
        'negative_prompt': {
          'type': 'string',
          'description':
              'MUST be written in English (e.g., "lowres, blurry, deformed hands, watermark"). '
              'Optional elements to avoid in the generated image (used by local diffusion backends such as ComfyUI).',
        },
        'aspect_ratio': {
          'type': 'string',
          'enum': ['1:1', '16:9', '9:16', '4:3', '3:4'],
          'description':
              'Optional aspect ratio for the generated image. Defaults to 1:1 if unspecified.',
        },
        'use_reference_images': {
          'type': 'boolean',
          'description':
              'Whether to include reference images attached by the user in this turn for image-to-image editing. Defaults to true when user attached images.',
        },
      },
      'required': ['prompt'],
    },
  );

  @override
  List<AIToolDefinition> get tools => [definition];

  bool canHandle(String name) => name == toolName;

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) {
    return execute(call, cancellationToken: cancellationToken);
  }

  @override
  Future<AIToolResult> execute(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    final effectiveCancel = cancellationToken ?? this.cancellationToken;
    effectiveCancel?.throwIfCancelled();

    Map<String, dynamic> args;
    try {
      final decoded = call.argumentsJson.trim().isEmpty
          ? const <String, dynamic>{}
          : jsonDecode(call.argumentsJson);
      if (decoded is! Map) {
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: jsonEncode({'error': 'Arguments must be a JSON object.'}),
          isError: true,
        );
      }
      args = decoded.cast<String, dynamic>();
    } catch (e) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode({'error': 'Invalid arguments JSON: $e'}),
        isError: true,
      );
    }

    final prompt = (args['prompt']?.toString() ?? '').trim();
    if (prompt.isEmpty) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode({'error': 'Missing required parameter: prompt.'}),
        isError: true,
      );
    }

    final negativePrompt = args['negative_prompt']?.toString().trim();
    final aspectRatio = args['aspect_ratio']?.toString().trim();
    final useRefs = args['use_reference_images'] is bool
        ? args['use_reference_images'] as bool
        : referenceImages.isNotEmpty;
    final activeRefs = useRefs ? referenceImages : const <AIMediaPart>[];

    if (target.isComfyUi) {
      final ownsClient = comfyUiClient == null;
      final client = comfyUiClient ?? ComfyUiImageClient();
      try {
        final images = await client.generateImages(
          config: target.comfyUiConfig!,
          prompt: prompt,
          negativePrompt: negativePrompt,
          aspectRatio: aspectRatio,
          referenceImages: activeRefs,
          cancellationToken: effectiveCancel,
        );
        if (images.isEmpty) {
          return AIToolResult(
            toolCallId: call.id,
            name: call.name,
            content: jsonEncode({
              'ok': false,
              'model': target.model,
              'error': 'ComfyUI did not return any image.',
            }),
            isError: true,
          );
        }
        final parts = [
          for (final img in images)
            AIMediaPart(
              mediaType: AIMediaType.image,
              mimeType: img.mimeType,
              base64Data: img.base64Data,
            ),
        ];
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: jsonEncode({
            'ok': true,
            'model': target.model,
            'images_generated': parts.length,
            'note':
                'The generated image has already been displayed directly to the user and is attached to this tool result for your visual inspection. '
                'Base any description strictly on what you actually see in the attached image, and provide a concise natural response without outputting markdown image links or ASCII art.',
          }),
          parts: parts,
        );
      } catch (error) {
        if (effectiveCancel?.isCancelled ?? false) rethrow;
        return AIToolResult(
          toolCallId: call.id,
          name: call.name,
          content: jsonEncode({
            'ok': false,
            'model': target.model,
            'error': error.toString(),
          }),
          isError: true,
        );
      } finally {
        if (ownsClient) {
          client.close();
        }
      }
    }

    final effectivePrompt = (aspectRatio != null &&
            aspectRatio.isNotEmpty &&
            !isDedicatedOpenAiImageModel(target.model))
        ? '$prompt\n\n(Aspect ratio: $aspectRatio)'
        : prompt;

    final userParts = activeRefs.isEmpty
        ? const <AIContentPart>[]
        : <AIContentPart>[AITextPart(effectivePrompt), ...activeRefs];

    final request = AIRequest(
      model: target.model,
      endpoint: target.endpoint,
      apiKey: target.apiKey,
      messages: [AIMessage.user(effectivePrompt, parts: userParts)],
      temperature: 0.7,
      maxTokens: 4096,
      thinkingMode: false,
      tools: const [],
      toolChoice: AIToolChoice.none,
      imageModeration: imageModeration,
      imageSize: _mapAspectRatioToSize(aspectRatio, target.model),
      cancellationToken: effectiveCancel,
    );

    final provider = _providerFactory(target.apiType);
    final generatedParts = <AIMediaPart>[];
    final textNotes = StringBuffer();

    await for (final event in provider.stream(request)) {
      effectiveCancel?.throwIfCancelled();
      if (event is AIGeneratedImageEvent) {
        generatedParts.add(
          AIMediaPart(
            mediaType: AIMediaType.image,
            mimeType: event.mimeType,
            base64Data: event.base64Data,
          ),
        );
      } else if (event is AIAnswerDelta && event.text.isNotEmpty) {
        textNotes.write(event.text);
      }
    }

    if (generatedParts.isEmpty) {
      final fallbackNote = textNotes.toString().trim();
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode({
          'ok': false,
          'model': target.model,
          'error': fallbackNote.isNotEmpty
              ? 'The image model did not return an image. Response: $fallbackNote'
              : 'The image model (${target.model}) did not return any image.',
        }),
        isError: true,
      );
    }

    return AIToolResult(
      toolCallId: call.id,
      name: call.name,
      content: jsonEncode({
        'ok': true,
        'model': target.model,
        'images_generated': generatedParts.length,
        'note':
            'The generated image has already been displayed directly to the user and is attached to this tool result for your visual inspection. '
            'Base any description strictly on what you actually see in the attached image, and provide a concise natural response without outputting markdown image links or ASCII art.',
      }),
      parts: generatedParts,
    );
  }

  static String? _mapAspectRatioToSize(String? aspectRatio, String model) {
    if (aspectRatio == null || aspectRatio.isEmpty) return null;
    if (!isDedicatedOpenAiImageModel(model)) return null;
    final lower = model.trim().toLowerCase();
    final slash = lower.lastIndexOf('/');
    final base = slash >= 0 ? lower.substring(slash + 1) : lower;
    final isDallE3 = base.startsWith('dall-e-3');

    switch (aspectRatio) {
      case '1:1':
        return '1024x1024';
      case '16:9':
      case '4:3':
        return isDallE3 ? '1792x1024' : '1536x1024';
      case '9:16':
      case '3:4':
        return isDallE3 ? '1024x1792' : '1024x1536';
      default:
        return null;
    }
  }
}
