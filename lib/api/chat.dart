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

import 'package:beaver/common/request/request.dart';
import 'package:beaver/types/api/chat.dart';
import 'package:beaver/common/config/env.dart';

/// 同步聊天消息
Future<BaseResponse<IChatSyncRes>> chatSyncApi(IChatSyncReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/sync';
  return httpClient.post<IChatSyncRes>(url, data: data.toJson(), fromJsonT: (json) => IChatSyncRes.fromJson(json));
}

/// 批量获取会话数据
Future<BaseResponse<IGetConversationsListByIdsRes>> getConversationsListByIdsApi(IGetConversationsListByIdsReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/get_conversations_list_by_ids';
  return httpClient.post<IGetConversationsListByIdsRes>(url, data: data.toJson(), fromJsonT: (json) => IGetConversationsListByIdsRes.fromJson(json));
}

/// 批量获取用户会话设置数据
Future<BaseResponse<IGetUserConversationSettingsListByIdsRes>> getUserConversationSettingsListByIdsApi(IGetUserConversationSettingsListByIdsReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/get_user_conversation_settings_list_by_ids';
  return httpClient.post<IGetUserConversationSettingsListByIdsRes>(url, data: data.toJson(), fromJsonT: (json) => IGetUserConversationSettingsListByIdsRes.fromJson(json));
}
/// 更新会话已读序列号
Future<BaseResponse<IUpdateReadSeqRes>> updateReadSeqApi(IUpdateReadSeqReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/update_read_seq';
  return httpClient.post<IUpdateReadSeqRes>(url, data: data.toJson(), fromJsonT: (json) => IUpdateReadSeqRes.fromJson(json));
}

/// 置顶/取消置顶会话
Future<BaseResponse<IPinnedChatRes>> pinnedChatApi(IPinnedChatReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/pinned_chat';
  return httpClient.post<IPinnedChatRes>(url, data: data.toJson(), fromJsonT: (json) => IPinnedChatRes.fromJson(json));
}

/// 设置会话免打扰
Future<BaseResponse<IMuteChatRes>> muteChatApi(IMuteChatReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/mute_chat';
  return httpClient.post<IMuteChatRes>(url, data: data.toJson(), fromJsonT: (_) => const IMuteChatRes());
}

/// 获取合并转发详情
Future<BaseResponse<IGetForwardDetailsRes>> getForwardDetailsApi(IGetForwardDetailsReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/get_forward_details';
  return httpClient.get<IGetForwardDetailsRes>(url, queryParameters: data.toJson(), fromJsonT: (json) => IGetForwardDetailsRes.fromJson(json));
}

/// 转发消息
Future<BaseResponse<IForwardMessageRes>> forwardMessageApi(IForwardMessageReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/forward';
  return httpClient.post<IForwardMessageRes>(url, data: data.toJson(), fromJsonT: (json) => IForwardMessageRes.fromJson(json));
}

/// 撤回消息
Future<BaseResponse<IRecallMessageRes>> recallMessageApi(IRecallMessageReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/recall';
  return httpClient.post<IRecallMessageRes>(url, data: data.toJson(), fromJsonT: (json) => IRecallMessageRes.fromJson(json));
}

/// 批量删除消息
Future<BaseResponse<IDeleteMessagesRes>> deleteMessagesApi(IDeleteMessagesReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/delete_messages';
  return httpClient.post<IDeleteMessagesRes>(url, data: data.toJson(), fromJsonT: (json) => IDeleteMessagesRes.fromJson(json));
}

/// 标记消息媒体状态（如语音已听）
Future<BaseResponse<IMarkMessageMediaRes>> markMessageMediaApi(IMarkMessageMediaReq data) {
  final url = '$baseUrl/beaver/api/message/chat/v1/mark_message_media';
  return httpClient.post<IMarkMessageMediaRes>(
    url,
    data: data.toJson(),
    fromJsonT: (_) => const IMarkMessageMediaRes(),
  );
}
