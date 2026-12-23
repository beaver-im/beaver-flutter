/**
 * Copyright (c) 2024-2026 Beaver IM Team
 * SPDX-License-Identifier: Apache-2.0
 * Project: beaver-flutter
 * https://github.com/beaver-im/beaver-flutter
 *
 * 中文：
 * 本文件为海狸 IM（Beaver IM）开源项目源代码。
 * 版权所有 © 2024-2026 Beaver IM Team，基于 Apache-2.0 协议授权。
 * 禁止删除、篡改或替换本文件头部版权与许可声明。
 * 使用与商业授权说明：https://beaver-im.github.io/beaver-docs/community/license.html
 *
 * English:
 * This file is part of the Beaver IM open-source project.
 * Copyright (c) 2024-2026 Beaver IM Team. Licensed under the Apache License, Version 2.0.
 * Do not remove, alter, or replace this copyright and license header.
 * Usage & commercial licensing: https://beaver-im.github.io/beaver-docs/community/license.html
 */

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:beaver/common/config/config.dart';
import 'package:beaver/common/config/env.dart';

/// 日志服务
///
/// 对标 PC 端 Logger：控制台输出 + 本地文件持久化 + 云端上报。
/// 云端公共参数与 PC 端完全一致（便于同一套后台聚合检索）：
/// level / message / module / source / user_id / device_id /
/// platform / project_name / version / timestamp
///
/// 约束：调用方传入的 [msg] 必须以中文 `text` 字段描述（不允许纯英文 text），
/// 业务变量统一放入 `data`，例如：
/// ```dart
/// logger.info({ 'text': '开始发送消息', 'data': { 'messageId': id } });
/// ```
class Logger {
  final String moduleName;
  static Directory? _logDir;
  static File? _logFile;
  static String? _logFileDate; // 当前日志文件对应的日期 yyyy-MM-dd
  static const int _logRetentionDays = 7; // 日志保留天数（对标大厂启动清理）

  // ---- 云端上报相关 ----
  // 独立实例：刻意不走 HttpClient 拦截器，避免日志请求再次触发 Logger 造成递归上报
  static const String _cloudPath = '/beaver-observability/api/observability/log_public/v1/report';
  static Dio? _cloudDio;
  static bool _cloudEnabled = false;
  static String? _userId; // 登录成功后由业务层注入
  static final List<Map<String, dynamic>> _buffer = [];
  static bool _flushing = false;
  static Timer? _flushTimer;
  static const int _maxBatch = 10; // 缓冲达到该条数立即上报
  static const Duration _flushInterval = Duration(seconds: 15); // 定时兜底上报

  Logger([this.moduleName = '']);

  /// 注入当前用户 ID（登录成功 / 用户初始化后调用；登出时传 null）
  static void setUserId(String? userId) {
    _userId = userId;
  }

  /// 初始化：本地日志文件 + 云端上报通道
  ///
  /// 本地日志对标大厂与 PC 端：应用级 logs/ 目录（不按账号分），
  /// 一天一个 `yyyy-MM-dd.log` 文件，跨天自动切换，启动时清理过期文件。
  static Future<void> init() async {
    // 1. 本地文件（仅非 Web 平台）
    if (!kIsWeb) {
      try {
        final directory = await getApplicationDocumentsDirectory();
        _logDir = Directory('${directory.path}/logs');
        if (!await _logDir!.exists()) {
          await _logDir!.create(recursive: true);
        }
        _switchLogFileIfNeeded();
        await _cleanExpiredLogs();
      } catch (e) {
        debugPrint('Logger local init failed: $e');
      }
    }

    // 2. 云端上报独立通道（与本地文件解耦，移动端全程可用）
    _initCloud();
  }

  /// 本地日期字符串 yyyy-MM-dd（与 CachePathConfig 风格一致，不引入额外依赖）
  static String _todayString([DateTime? now]) {
    final d = now ?? DateTime.now();
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  /// 跨天切换：日期变化时将写入目标指向当天的日志文件
  static void _switchLogFileIfNeeded() {
    if (_logDir == null) return;
    final today = _todayString();
    if (_logFileDate == today && _logFile != null) return;
    _logFileDate = today;
    _logFile = File('${_logDir!.path}/$today.log');
  }

  /// 启动清理：删除超过 [_logRetentionDays] 天的日志文件
  static Future<void> _cleanExpiredLogs() async {
    final logDir = _logDir;
    if (logDir == null) return;
    final cutoff = DateTime.now().subtract(const Duration(days: _logRetentionDays));
    final pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})\.log$');
    await for (final entity in logDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final match = pattern.firstMatch(entity.uri.pathSegments.last);
      if (match == null) continue;
      final fileDate = DateTime(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
      if (fileDate.isBefore(cutoff)) {
        try {
          await entity.delete();
        } catch (_) {
          // 清理失败不影响启动
        }
      }
    }
  }

  /// 初始化云端上报的独占 Dio（不挂任何拦截器）
  static void _initCloud() {
    try {
      _cloudDio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json;charset=UTF-8'},
        ),
      );
      _cloudEnabled = true;
      // 定时兜底上报：避免仅有 info 日志时缓冲长期不刷新
      _flushTimer?.cancel();
      _flushTimer = Timer.periodic(_flushInterval, (_) => _flushCloud());
    } catch (e) {
      debugPrint('Logger cloud init failed: $e');
    }
  }

  void info(Map<String, dynamic> msg) => _log('info', msg);

  void warn(Map<String, dynamic> msg) => _log('warn', msg);

  void error(Map<String, dynamic> msg) => _log('error', msg);

  /// 组装与 PC 端一致的云端公共参数
  /// [jsonMessage] 为业务 msg 的 JSON 字符串（对标 PC 的 `${JSON.stringify(msg)}`）
  Map<String, dynamic> formatLog(String level, String jsonMessage) {
    String deviceId = '';
    String platform = '';
    String version = '';
    try {
      deviceId = AppConfig.deviceId;
      platform = Platform.isIOS ? 'ios' : 'android';
      version = AppConfig.version;
    } catch (_) {
      // AppConfig 尚未初始化时静默降级，不阻断业务
    }
    return {
      'level': level,
      'message': jsonMessage,
      'module': moduleName,
      'source': 'flutter',
      'user_id': _userId ?? '',
      'device_id': deviceId,
      'platform': platform,
      'project_name': 'beaver-flutter',
      'version': version,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
  }

  void _log(String level, Map<String, dynamic> msg) {
    // 业务数据直接转换为 JSON 字符串作为 message 字段
    final String jsonMessage = jsonEncode(msg);

    // 调用 formatLog 生成包含元数据的完整日志条目
    final Map<String, dynamic> logEntry = formatLog(level, jsonMessage);
    final String fullLog = jsonEncode(logEntry);

    // 1. 控制台输出 (Debug 模式)
    if (kDebugMode) {
      // ignore: avoid_print
      print('[$level][$moduleName] $jsonMessage');
    }

    // 2. 本地持久化 (对标大厂：离线排查、用户反馈附件)
    _writeToLocal(fullLog);

    // 3. 云端上报缓冲（error/warn 实时上报，info 累积或定时上报）
    _bufferLog(logEntry, level);
  }

  /// 追加到缓冲，并按策略触发上报
  void _bufferLog(Map<String, dynamic> entry, String level) {
    if (!_cloudEnabled || _cloudDio == null) return;
    _buffer.add(entry);
    if (level == 'error' || level == 'warn' || _buffer.length >= _maxBatch) {
      unawaited(_flushCloud());
    }
  }

  /// 将缓冲中的日志批量上报至云端（独立 Dio，失败仅本地打印，绝不抛错阻断业务）
  static Future<void> _flushCloud() async {
    if (_cloudDio == null || _buffer.isEmpty) return;
    if (_flushing) return;
    _flushing = true;

    // 复制当前批次并清空缓冲，期间新日志进入下一轮
    final batch = List<Map<String, dynamic>>.from(_buffer);
    _buffer.clear();

    try {
      await _cloudDio!.post(
        '$baseUrl$_cloudPath',
        data: {'logs': batch},
      );
    } catch (e) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Logger cloud upload failed: $e');
      }
    } finally {
      _flushing = false;
    }
  }

  /// 本地写入串行队列：保证追加顺序，避免并发写导致丢行/乱序
  static Future<void> _writeChain = Future.value();

  void _writeToLocal(String log) {
    if (_logDir == null) return;
    _writeChain = _writeChain.catchError((_) {}).then((_) async {
      // 写入前再检查跨天，确保零点跨天后的日志落到新文件
      _switchLogFileIfNeeded();
      final file = _logFile;
      if (file == null) return;
      try {
        // flush: true 保证落盘，进程被杀/崩溃时不丢最后几行
        await file.writeAsString('$log\n', mode: FileMode.append, flush: true);
      } catch (_) {
        // 本地日志失败不影响业务
      }
    });
  }
}

// 默认全局 logger（未指定模块时使用，谨慎依赖；各业务文件应各自在顶部定义自己的 _logger）
final _logger = Logger();
