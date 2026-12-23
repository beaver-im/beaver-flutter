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

import 'package:beaver/common/config/env.dart';
import 'package:beaver/common/request/request.dart';
import 'package:beaver/types/api/agent.dart';

/// 发消息给 Agent。HTTP 只返回 accepted，增量经 IM WebSocket 推送。
Future<BaseResponse<ListAgentConversationsRes>> listAgentConversationsApi() {
  return httpClient.post<ListAgentConversationsRes>(
    '$baseUrl/beaver-ai/api/agent/sync/v1/list_conversations',
    data: {'since': 0, 'limit': 100},
    fromJsonT: (json) => ListAgentConversationsRes.fromJson(Map<String, dynamic>.from(json as Map)),
  );
}

Future<BaseResponse<ListAgentMessagesRes>> listAgentMessagesApi(String topicId) {
  return httpClient.post<ListAgentMessagesRes>(
    '$baseUrl/beaver-ai/api/agent/message/v1/list_messages',
    data: {'topicId': topicId, 'limit': 100},
    fromJsonT: (json) => ListAgentMessagesRes.fromJson(Map<String, dynamic>.from(json as Map)),
  );
}

Future<BaseResponse<SendAgentMessageRes>> sendAgentMessageApi(SendAgentMessageReq data) {
  return httpClient.post<SendAgentMessageRes>(
    '$baseUrl/beaver-ai/api/agent/message/v1/send_message',
    data: data.toJson(),
    fromJsonT: (json) => SendAgentMessageRes.fromJson(Map<String, dynamic>.from(json as Map)),
  );
}

/// 列某会话下的话题（分支）；用于本地无 topicId 时补齐当前话题。
Future<BaseResponse<ListAgentTopicsRes>> listAgentTopicsApi(String conversationId) {
  return httpClient.post<ListAgentTopicsRes>(
    '$baseUrl/beaver-ai/api/agent/sync/v1/list_topics',
    data: {'conversationId': conversationId},
    fromJsonT: (json) => ListAgentTopicsRes.fromJson(Map<String, dynamic>.from(json as Map)),
  );
}

/// 列官方 + 自定义模型（一次返回两组）。模型目录由外部 ai 服务提供，桌面同网关已验证，这里镜像其调用。
Future<BaseResponse<ListAgentModelsRes>> listAgentModelsApi() {
  return httpClient.post<ListAgentModelsRes>(
    '$baseUrl/beaver-ai/api/agent/model/v1/list_models',
    data: {},
    fromJsonT: (json) => ListAgentModelsRes.fromJson(Map<String, dynamic>.from(json as Map)),
  );
}
