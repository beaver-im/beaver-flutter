/**
 * Copyright (c) 2024-2026 Beaver IM Team
 * SPDX-License-Identifier: MIT
 * Project: beaver-flutter
 * https://github.com/beaver-im/beaver-flutter
 *
 * 中文：
 * 本文件为海狸 IM（Beaver IM）开源项目源代码。
 * 版权所有 © 2024-2026 Beaver IM Team，基于 MIT 协议授权。
 * 禁止删除、篡改或替换本文件头部版权与许可声明。
 * 使用与商业授权说明：https://beaver-im.github.io/beaver-docs/community/license.html
 *
 * English:
 * This file is part of the Beaver IM open-source project.
 * Copyright (c) 2024-2026 Beaver IM Team. Licensed under the MIT License.
 * Do not remove, alter, or replace this copyright and license header.
 * Usage & commercial licensing: https://beaver-im.github.io/beaver-docs/community/license.html
 *
 * beaver-flutter-header-v1
 */

import 'package:beaver/shared/utils/storage_util.dart';

/// 环境配置 (对标 desktop common/config：dev/test/prod 的 baseUrl、wsUrl)
enum Env { dev, test, prod }

/// 开发者选项持久化 key（登出时需保留）
const String kDevOverrideEnvKey = 'dev_override_env';
const String kDevOverrideBaseUrlKey = 'dev_override_base_url';
const String kDevOverrideWsUrlKey = 'dev_override_ws_url';

const Set<String> kDevOverrideStorageKeys = {
  kDevOverrideEnvKey,
  kDevOverrideBaseUrlKey,
  kDevOverrideWsUrlKey,
};

class EnvConfig {
  final String baseUrl;
  final String wsUrl;
  final String oauthBaseUrl;

  const EnvConfig({
    required this.baseUrl,
    required this.wsUrl,
    required this.oauthBaseUrl,
  });
}

const _configs = <Env, EnvConfig>{
  Env.dev: EnvConfig(
    baseUrl: 'http://192.168.3.4:20800',
    wsUrl: 'ws://192.168.3.4:20800/beaver/api/ws/socket/v1/ws',
    oauthBaseUrl: 'http://192.168.3.4:5173',
  ),
  Env.test: EnvConfig(
    baseUrl: 'https://server.wsrh8888.com',
    wsUrl: 'wss://server.wsrh8888.com/beaver/api/ws/socket/v1/ws',
    oauthBaseUrl: 'https://oauth-test.wsrh8888.com',
  ),
  Env.prod: EnvConfig(
    baseUrl: 'https://server.wsrh8888.com',
    wsUrl: 'wss://server.wsrh8888.com/beaver/api/ws/socket/v1/ws',
    oauthBaseUrl: 'https://oauth.wsrh8888.com',
  ),
};

Env _currentEnv = Env.prod;
String? _customBaseUrl;
String? _customWsUrl;

/// 当前环境
Env get currentEnv => _currentEnv;

void setCurrentEnv(Env env) {
  _currentEnv = env;
}

EnvConfig get currentEnvConfig => _configs[_currentEnv] ?? _configs[Env.test]!;

/// 预设环境对应的配置表（开发者选项展示用）
Map<Env, EnvConfig> get envPresets => Map.unmodifiable(_configs);

String? get customBaseUrl => _customBaseUrl;
String? get customWsUrl => _customWsUrl;

bool get hasCustomBaseUrl =>
    _customBaseUrl != null && _customBaseUrl!.trim().isNotEmpty;

bool get hasCustomWsUrl =>
    _customWsUrl != null && _customWsUrl!.trim().isNotEmpty;

String get baseUrl {
  if (hasCustomBaseUrl) return _customBaseUrl!.trim();
  return currentEnvConfig.baseUrl;
}

String get wsUrl {
  if (hasCustomWsUrl) return _customWsUrl!.trim();
  if (hasCustomBaseUrl) return deriveWsUrl(_customBaseUrl!.trim());
  return currentEnvConfig.wsUrl;
}

String get oauthBaseUrl => currentEnvConfig.oauthBaseUrl;

/// 由 HTTP(S) baseUrl 推导 WebSocket 地址
String deriveWsUrl(String httpBase) {
  final trimmed = httpBase.trim().replaceAll(RegExp(r'/+$'), '');
  final uri = Uri.tryParse(trimmed);
  if (uri == null || uri.host.isEmpty) {
    if (trimmed.startsWith('https://')) {
      return '${trimmed.replaceFirst('https://', 'wss://')}/beaver/api/ws/socket/v1/ws';
    }
    if (trimmed.startsWith('http://')) {
      return '${trimmed.replaceFirst('http://', 'ws://')}/beaver/api/ws/socket/v1/ws';
    }
    return trimmed;
  }
  final scheme = uri.scheme == 'https' ? 'wss' : 'ws';
  return '$scheme://${uri.authority}/beaver/api/ws/socket/v1/ws';
}

Env? envFromName(String? name) {
  switch (name) {
    case 'dev':
      return Env.dev;
    case 'test':
      return Env.test;
    case 'prod':
      return Env.prod;
    default:
      return null;
  }
}

String envToName(Env env) {
  switch (env) {
    case Env.dev:
      return 'dev';
    case Env.test:
      return 'test';
    case Env.prod:
      return 'prod';
  }
}

/// 从本地存储加载开发者选项配置
Future<void> loadEnvOverrides() async {
  final envName = StorageUtil.getString(kDevOverrideEnvKey);
  final parsed = envFromName(envName);
  if (parsed != null) {
    setCurrentEnv(parsed);
  }

  final storedBase = StorageUtil.getString(kDevOverrideBaseUrlKey);
  _customBaseUrl =
      (storedBase != null && storedBase.trim().isNotEmpty) ? storedBase.trim() : null;

  final storedWs = StorageUtil.getString(kDevOverrideWsUrlKey);
  _customWsUrl =
      (storedWs != null && storedWs.trim().isNotEmpty) ? storedWs.trim() : null;
}

/// 保存并立即生效开发者覆盖配置
Future<void> saveEnvOverrides({
  required Env env,
  String? baseUrlOverride,
  String? wsUrlOverride,
}) async {
  setCurrentEnv(env);
  await StorageUtil.setString(kDevOverrideEnvKey, envToName(env));

  final base = baseUrlOverride?.trim() ?? '';
  if (base.isEmpty) {
    _customBaseUrl = null;
    await StorageUtil.remove(kDevOverrideBaseUrlKey);
  } else {
    _customBaseUrl = base;
    await StorageUtil.setString(kDevOverrideBaseUrlKey, base);
  }

  final ws = wsUrlOverride?.trim() ?? '';
  if (ws.isEmpty) {
    _customWsUrl = null;
    await StorageUtil.remove(kDevOverrideWsUrlKey);
  } else {
    _customWsUrl = ws;
    await StorageUtil.setString(kDevOverrideWsUrlKey, ws);
  }
}

/// 清除自定义地址，仅保留当前环境预设
Future<void> clearCustomUrlOverrides() async {
  _customBaseUrl = null;
  _customWsUrl = null;
  await StorageUtil.remove(kDevOverrideBaseUrlKey);
  await StorageUtil.remove(kDevOverrideWsUrlKey);
}

/// 清除全部覆盖，并回到指定环境（默认 prod）
Future<void> resetEnvOverrides({Env fallback = Env.prod}) async {
  setCurrentEnv(fallback);
  _customBaseUrl = null;
  _customWsUrl = null;
  for (final key in kDevOverrideStorageKeys) {
    await StorageUtil.remove(key);
  }
}
