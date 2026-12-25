import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;

import '../contracts/ai_error.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';
import '../transport/ssrf_guard.dart';

/// 支持的卡组织汇率源。
enum CardRateNetwork {
  unionpay(id: 'unionpay', displayName: 'UnionPay', fileName: 'unionpay.json'),
  visa(id: 'visa', displayName: 'Visa', fileName: 'visa.json'),
  mastercard(
    id: 'mastercard',
    displayName: 'Mastercard',
    fileName: 'mastercard.json',
  );

  const CardRateNetwork({
    required this.id,
    required this.displayName,
    required this.fileName,
  });

  final String id;
  final String displayName;
  final String fileName;

  Uri get primaryUri => Uri.parse(
    'https://cdn.jsdelivr.net/gh/cary17/daily-exchange-rates@data/latest/$fileName',
  );

  Uri get fastlyUri => Uri.parse(
    'https://fastly.jsdelivr.net/gh/cary17/daily-exchange-rates@data/latest/$fileName',
  );

  Uri get gcoreUri => Uri.parse(
    'https://gcore.jsdelivr.net/gh/cary17/daily-exchange-rates@data/latest/$fileName',
  );

  Uri get jsdMirrorUri => Uri.parse(
    'https://cdn.jsdmirror.com/gh/cary17/daily-exchange-rates@data/latest/$fileName',
  );

  Uri get fallbackUri => Uri.parse(
    'https://raw.githubusercontent.com/cary17/daily-exchange-rates/data/latest/$fileName',
  );

  List<({String label, Uri uri})> get candidateSources => [
    (label: '$displayName (jsDelivr)', uri: primaryUri),
    (label: '$displayName (jsDelivr Fastly)', uri: fastlyUri),
    (label: '$displayName (jsDelivr Gcore)', uri: gcoreUri),
    (label: '$displayName (jsdMirror)', uri: jsdMirrorUri),
    (label: '$displayName (GitHub Raw)', uri: fallbackUri),
  ];
}

class _NetworkRateTable {
  const _NetworkRateTable({
    required this.effectiveDate,
    required this.ratesByPair,
    required this.sourceLabel,
    required this.fetchedAt,
  });

  final String effectiveDate;

  /// 键为 FROM->TO（全大写，对应 transCur->baseCur），值为 1 transCur = rateData baseCur。
  final Map<String, double> ratesByPair;

  final String sourceLabel;
  final DateTime fetchedAt;
}

/// 聚合UnionPay、Visa 与 Mastercard 每日汇率的内置货币换算工具。
///
/// 数据源（按顺序自动兜底回退）：
/// 1. https://cdn.jsdelivr.net/gh/cary17/daily-exchange-rates@data/latest/{unionpay,visa,mastercard}.json
/// 2. https://fastly.jsdelivr.net/gh/cary17/daily-exchange-rates@data/latest/{unionpay,visa,mastercard}.json
/// 3. https://gcore.jsdelivr.net/gh/cary17/daily-exchange-rates@data/latest/{unionpay,visa,mastercard}.json
/// 4. https://cdn.jsdmirror.com/gh/cary17/daily-exchange-rates@data/latest/{unionpay,visa,mastercard}.json
/// 5. https://raw.githubusercontent.com/cary17/daily-exchange-rates/data/latest/{unionpay,visa,mastercard}.json
///
/// 特点：
/// 1. 默认并发查询三大卡组织并聚合返回对比报价，也支持按 network 指定单个卡组织；
/// 2. 单一卡组织缺币种或请求失败时自动降级，不影响其他卡组织正常返回；
/// 3. 按卡组织独立缓存整日汇率表（默认 1 小时 TTL），连续换算任意币种对零重复请求。
class BuiltInCurrencyConvertTool implements CancellableToolExecutor {
  BuiltInCurrencyConvertTool({
    this.enabled = true,
    this._client,
    this.timeout = const Duration(seconds: 6),
    this.cacheTtl = const Duration(hours: 1),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String toolName = 'builtin__currency_convert';

  static final RegExp _currencyCodePattern = RegExp(r'^[A-Z]{3}$');

  static final Map<CardRateNetwork, _NetworkRateTable> _networkCache =
      <CardRateNetwork, _NetworkRateTable>{};

  @visibleForTesting
  static void clearSharedCache() => _networkCache.clear();

  static const Map<String, String> _currencyAliases = <String, String>{
    'rmb': 'CNY',
    'cn¥': 'CNY',
    '¥': 'CNY',
    '￥': 'CNY',
    '元': 'CNY',
    '人民币': 'CNY',
    '人民幣': 'CNY',
    'yuan': 'CNY',
    'renminbi': 'CNY',
    r'$': 'USD',
    r'us$': 'USD',
    r'usd$': 'USD',
    'dollar': 'USD',
    'dollars': 'USD',
    '美元': 'USD',
    '美金': 'USD',
    '美刀': 'USD',
    '€': 'EUR',
    'euro': 'EUR',
    'euros': 'EUR',
    '欧元': 'EUR',
    '歐元': 'EUR',
    '£': 'GBP',
    'pound': 'GBP',
    'pounds': 'GBP',
    '英镑': 'GBP',
    '英鎊': 'GBP',
    'jp¥': 'JPY',
    'yen': 'JPY',
    '日元': 'JPY',
    '日圆': 'JPY',
    '日圓': 'JPY',
    r'hk$': 'HKD',
    '港币': 'HKD',
    '港幣': 'HKD',
    '港元': 'HKD',
    'mop': 'MOP',
    '澳门元': 'MOP',
    '澳門元': 'MOP',
    '澳门币': 'MOP',
    r'nt$': 'TWD',
    r'tw$': 'TWD',
    '台币': 'TWD',
    '台幣': 'TWD',
    '新台币': 'TWD',
    '新台幣': 'TWD',
    '₩': 'KRW',
    'won': 'KRW',
    '韩元': 'KRW',
    '韓元': 'KRW',
    '韩币': 'KRW',
    r'au$': 'AUD',
    r'a$': 'AUD',
    '澳元': 'AUD',
    '澳币': 'AUD',
    r'ca$': 'CAD',
    r'c$': 'CAD',
    '加元': 'CAD',
    '加币': 'CAD',
    r'nz$': 'NZD',
    '纽元': 'NZD',
    '新西兰元': 'NZD',
    r's$': 'SGD',
    r'sg$': 'SGD',
    '新元': 'SGD',
    '新加坡元': 'SGD',
    '新币': 'SGD',
    '瑞士法郎': 'CHF',
    '瑞郎': 'CHF',
    '฿': 'THB',
    '泰铢': 'THB',
    '泰銖': 'THB',
    '林吉特': 'MYR',
    '马币': 'MYR',
    '越南盾': 'VND',
    '印尼盾': 'IDR',
    '比索': 'PHP',
    '₹': 'INR',
    '卢比': 'INR',
    '盧比': 'INR',
    '印度卢比': 'INR',
    '₽': 'RUB',
    '卢布': 'RUB',
    '盧布': 'RUB',
    '俄罗斯卢布': 'RUB',
    '迪拉姆': 'AED',
  };

  final bool enabled;
  final http.Client? _client;
  final Duration timeout;
  final Duration cacheTtl;
  final DateTime Function() _clock;

  static const AIToolDefinition definition = AIToolDefinition(
    name: toolName,
    description:
        'Convert an amount between global currencies using aggregated daily '
        'exchange rates from UnionPay, Visa, and Mastercard (e.g. USD, CNY, '
        'EUR, JPY, HKD, GBP, KRW, TWD, AUD, CAD, SGD, THB). By default returns '
        'all three card networks side by side for comparison; optionally filter '
        'to a single network via "network". Always mention each network\'s '
        'effective rate date.',
    inputSchema: <String, dynamic>{
      'type': 'object',
      'properties': <String, dynamic>{
        'amount': <String, dynamic>{
          'type': 'number',
          'description': 'Numeric amount to convert (e.g. 199.99).',
        },
        'from': <String, dynamic>{
          'type': 'string',
          'description':
              'Source currency ISO 4217 code or common name (e.g. USD, CNY, EUR, JPY).',
        },
        'to': <String, dynamic>{
          'type': 'string',
          'description':
              'Target currency ISO 4217 code or common name (e.g. CNY, USD, HKD, GBP).',
        },
        'network': <String, dynamic>{
          'type': 'string',
          'enum': <String>['all', 'unionpay', 'visa', 'mastercard'],
          'description':
              'Card network to query: "all" (default, UnionPay + Visa + Mastercard), "unionpay", "visa", or "mastercard".',
        },
      },
      'required': <String>['amount', 'from', 'to'],
      'additionalProperties': false,
    },
  );

  @override
  List<AIToolDefinition> get tools => enabled ? const [definition] : const [];

  @override
  Future<AIToolResult> execute(AIToolCall call) {
    return executeCancellable(call);
  }

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    if (call.name != toolName) {
      return _error(call, 'Unknown tool: ${call.name}');
    }

    final args = call.arguments;
    final rawAmount = args['amount'];
    final double? amount;
    if (rawAmount is num) {
      amount = rawAmount.toDouble();
    } else if (rawAmount is String) {
      amount = double.tryParse(rawAmount.trim());
    } else {
      amount = null;
    }
    if (amount == null || !amount.isFinite) {
      return _error(call, 'Invalid amount: expected a finite number.');
    }

    final from = normalizeCurrencyCode(args['from']?.toString() ?? '');
    if (from == null) {
      return _error(
        call,
        'Invalid source currency code: "${args['from'] ?? ''}".',
      );
    }

    final to = normalizeCurrencyCode(args['to']?.toString() ?? '');
    if (to == null) {
      return _error(
        call,
        'Invalid target currency code: "${args['to'] ?? ''}".',
      );
    }

    final networks = parseNetworkParam(args['network']?.toString());
    if (networks == null) {
      return _error(
        call,
        'Invalid network: "${args['network']}". Use "all", "unionpay", "visa", or "mastercard".',
      );
    }

    final requestedNetworkLabel = networks.length == CardRateNetwork.values.length
        ? 'all'
        : networks.single.id;

    if (from == to) {
      final quotes = <String, Map<String, dynamic>>{
        for (final network in networks)
          network.id: <String, dynamic>{
            'network': network.displayName,
            'rate': 1.0,
            'result': amount,
            'formatted_result': _formatAmount(amount),
            'rate_type': 'identity',
            'cached': false,
          },
      };
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(<String, dynamic>{
          'status': 'ok',
          'amount': amount,
          'from': from,
          'to': to,
          'network': requestedNetworkLabel,
          'quotes': quotes,
        }),
      );
    }

    final client = _client ?? SsrfGuard.createPinnedHttpClient();
    final ownsClient = _client == null;
    final removeCancel = ownsClient
        ? cancellationToken?.addListener(client.close)
        : null;
    try {
      final fetchedEntries = await Future.wait(
        networks.map((network) async {
          try {
            final result = await _loadNetworkTable(
              network,
              client,
              cancellationToken: cancellationToken,
            );
            return (network: network, result: result, error: null as String?);
          } on AIError catch (error) {
            if (error.type == AIErrorType.cancelled) rethrow;
            return (
              network: network,
              result: null as ({_NetworkRateTable table, bool fromCache})?,
              error: error.toString(),
            );
          } catch (error) {
            return (
              network: network,
              result: null as ({_NetworkRateTable table, bool fromCache})?,
              error: error.toString(),
            );
          }
        }),
      );
      cancellationToken?.throwIfCancelled();

      final quotes = <String, Map<String, dynamic>>{};
      final unavailable = <String, String>{};

      for (final item in fetchedEntries) {
        final network = item.network;
        final result = item.result;
        if (result == null) {
          unavailable[network.id] = item.error ?? 'Failed to fetch rates';
          continue;
        }

        final lookup = _resolveRate(result.table.ratesByPair, from, to);
        if (lookup == null || !lookup.rate.isFinite || lookup.rate <= 0) {
          unavailable[network.id] =
              'Pair $from -> $to not available (${result.table.effectiveDate})';
          continue;
        }

        final converted = amount * lookup.rate;
        if (!converted.isFinite) {
          unavailable[network.id] =
              'Converted amount overflowed finite numeric range.';
          continue;
        }
        quotes[network.id] = <String, dynamic>{
          'network': network.displayName,
          'rate': lookup.rate,
          'result': converted,
          'formatted_result': _formatAmount(converted),
          'date': result.table.effectiveDate,
          'rate_type': lookup.rateType,
          'source': result.table.sourceLabel,
          'cached': result.fromCache,
        };
      }

      if (quotes.isEmpty) {
        final reasons = unavailable.entries
            .map((e) => '${e.key}: ${e.value}')
            .join('; ');
        return _error(
          call,
          'No exchange rate available for $from -> $to ($reasons).',
        );
      }

      final payload = <String, dynamic>{
        'status': 'ok',
        'amount': amount,
        'from': from,
        'to': to,
        'network': requestedNetworkLabel,
        'quotes': quotes,
        if (unavailable.isNotEmpty) 'unavailable': unavailable,
      };
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(payload),
      );
    } finally {
      removeCancel?.call();
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// 将输入币种名称或缩写归一化为 3 位大写 ISO 4217 代码，非法格式返回 null。
  static String? normalizeCurrencyCode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final aliased = _currencyAliases[trimmed.toLowerCase()];
    final candidate = (aliased ?? trimmed).toUpperCase();
    if (!_currencyCodePattern.hasMatch(candidate)) {
      return null;
    }
    return candidate;
  }

  /// 解析 network 参数，默认返回全部三个卡组织（UnionPay / Visa / Mastercard）。
  static List<CardRateNetwork>? parseNetworkParam(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return CardRateNetwork.values;
    }
    switch (raw.trim().toLowerCase()) {
      case 'all':
      case '全部':
      case '聚合':
        return CardRateNetwork.values;
      case 'unionpay':
      case 'up':
      case '银联':
      case '銀聯':
        return const [CardRateNetwork.unionpay];
      case 'visa':
      case '维萨':
      case '維薩':
        return const [CardRateNetwork.visa];
      case 'mastercard':
      case 'master':
      case 'mc':
      case '万事达':
      case '萬事達':
        return const [CardRateNetwork.mastercard];
      default:
        return null;
    }
  }

  /// Visa (~2.6 MB) 与 Mastercard (~2.0 MB) 每日全量币种对 JSON 解压后均超过或逼近 2 MB，
  /// 使用与全局 HTTP 响应上限一致的 16 MB 阈值，留足增长余量同时防止异常超大响应耗尽内存。
  static const int _maxRatePayloadBytes = defaultMaxHttpBodyBytes;

  Future<({_NetworkRateTable table, bool fromCache})> _loadNetworkTable(
    CardRateNetwork network,
    http.Client client, {
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    final now = _clock();
    final cached = _networkCache[network];
    if (cached != null && now.difference(cached.fetchedAt) < cacheTtl) {
      return (table: cached, fromCache: true);
    }

    final sources = network.candidateSources;

    final errors = <String>[];
    for (final source in sources) {
      cancellationToken?.throwIfCancelled();
      try {
        final req = http.Request('GET', source.uri)
          ..followRedirects = false
          ..headers['Accept'] = 'application/json';
        final streamed = await raceWithCancellation(
          client.send(req).timeout(timeout),
          cancellationToken,
        );
        if (streamed.statusCode != 200) {
          drainAndIgnore(streamed.stream);
          errors.add('${source.label}: HTTP ${streamed.statusCode}');
          continue;
        }
        final bodyText = await readBoundedUtf8Stream(
          streamed.stream,
          timeout: timeout,
          token: cancellationToken,
          maxBytes: _maxRatePayloadBytes,
        );
        final table = _parsePayload(
          bodyText,
          sourceLabel: source.label,
        );
        _networkCache[network] = table;
        return (table: table, fromCache: false);
      } on AIError catch (error) {
        if (error.type == AIErrorType.cancelled) rethrow;
        errors.add('${source.label}: $error');
      } catch (error) {
        errors.add('${source.label}: $error');
      }
    }

    throw StateError(errors.join('; '));
  }

  _NetworkRateTable _parsePayload(
    String bodyText, {
    required String sourceLabel,
  }) {
    final decoded = jsonDecode(bodyText);
    if (decoded is! Map) {
      throw const FormatException('Invalid exchange rate JSON payload');
    }

    final rawList = decoded['exchangeRateJson'];
    if (rawList is! List || rawList.isEmpty) {
      throw const FormatException('Missing exchangeRateJson entries');
    }

    final ratesByPair = <String, double>{};
    for (final item in rawList) {
      if (item is! Map) continue;
      final transCur = item['transCur']?.toString().trim().toUpperCase() ?? '';
      final baseCur = item['baseCur']?.toString().trim().toUpperCase() ?? '';
      final rawRate = item['rateData'];
      final double? rate;
      if (rawRate is num) {
        rate = rawRate.toDouble();
      } else if (rawRate is String) {
        rate = double.tryParse(rawRate.trim());
      } else {
        rate = null;
      }
      if (transCur.isEmpty ||
          baseCur.isEmpty ||
          rate == null ||
          !rate.isFinite ||
          rate <= 0) {
        continue;
      }
      ratesByPair['$transCur->$baseCur'] = rate;
    }

    if (ratesByPair.isEmpty) {
      throw const FormatException('No valid exchange rate rows found');
    }

    final effectiveDate = decoded['curDate']?.toString().trim() ?? '';
    return _NetworkRateTable(
      effectiveDate: effectiveDate.isNotEmpty ? effectiveDate : 'latest',
      ratesByPair: Map<String, double>.unmodifiable(ratesByPair),
      sourceLabel: sourceLabel,
      fetchedAt: _clock(),
    );
  }

  static ({double rate, String rateType})? _resolveRate(
    Map<String, double> ratesByPair,
    String from,
    String to,
  ) {
    // 1. 直接报价：1 from = rateData to
    final direct = ratesByPair['$from->$to'];
    if (direct != null && direct > 0) {
      return (rate: direct, rateType: 'direct');
    }

    // 2. 反向报价推算
    final reverse = ratesByPair['$to->$from'];
    if (reverse != null && reverse > 0) {
      return (rate: 1.0 / reverse, rateType: 'inverse');
    }

    // 3. 经 CNY 或 USD 交叉换算
    for (final pivot in const ['CNY', 'USD']) {
      if (pivot == from || pivot == to) continue;
      final fromToPivot = ratesByPair['$from->$pivot'];
      final pivotToTarget = ratesByPair['$pivot->$to'];
      if (fromToPivot != null &&
          fromToPivot > 0 &&
          pivotToTarget != null &&
          pivotToTarget > 0) {
        return (
          rate: fromToPivot * pivotToTarget,
          rateType: 'cross_via_${pivot.toLowerCase()}',
        );
      }
      final toToPivot = ratesByPair['$to->$pivot'];
      if (fromToPivot != null &&
          fromToPivot > 0 &&
          toToPivot != null &&
          toToPivot > 0) {
        return (
          rate: fromToPivot / toToPivot,
          rateType: 'cross_via_${pivot.toLowerCase()}',
        );
      }
    }

    return null;
  }

  static String _formatAmount(double value) {
    final abs = value.abs();
    if (abs == 0) return '0.00';
    if (abs >= 1) {
      return value.toStringAsFixed(2);
    }
    if (abs >= 0.01) {
      return value.toStringAsFixed(4);
    }
    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static AIToolResult _error(AIToolCall call, String message) {
    return AIToolResult(
      toolCallId: call.id,
      name: call.name,
      content: jsonEncode(<String, dynamic>{
        'status': 'error',
        'message': message,
      }),
      isError: true,
    );
  }
}
