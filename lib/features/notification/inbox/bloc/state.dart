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

enum NotificationInboxStatus { initial, loading, success, error }

/// 通知行上可执行的动作。页面只认动作种类，不认事件类型。
enum NotificationActionKind { friendVerify, groupJoin }

/// 一行通知：收件箱状态 + 事件明细合并后的展示模型。
class NotificationEntry {
  final String eventId;
  final String eventType;
  final String category;
  final String title;
  final String desc;
  final String name;
  final String avatar;
  final String groupId;
  final int createdAt;
  final bool isRead;
  final NotificationActionKind? action;

  /// 动作参数：好友申请为 verifyId，入群申请为 requestId。
  final String actionRef;

  const NotificationEntry({
    required this.eventId,
    required this.eventType,
    required this.category,
    required this.title,
    required this.desc,
    required this.name,
    required this.avatar,
    required this.groupId,
    required this.createdAt,
    required this.isRead,
    this.action,
    this.actionRef = '',
  });

  NotificationEntry copyWith({
    String? title,
    bool? isRead,
    bool clearAction = false,
  }) {
    return NotificationEntry(
      eventId: eventId,
      eventType: eventType,
      category: category,
      title: title ?? this.title,
      desc: desc,
      name: name,
      avatar: avatar,
      groupId: groupId,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      action: clearAction ? null : action,
      actionRef: clearAction ? '' : actionRef,
    );
  }
}

class NotificationInboxState {
  final NotificationInboxStatus status;
  final List<NotificationEntry> entries;
  final bool hasMore;
  final bool loadingMore;
  final String? processingEventId;
  final String? errorMessage;

  const NotificationInboxState({
    this.status = NotificationInboxStatus.initial,
    this.entries = const [],
    this.hasMore = true,
    this.loadingMore = false,
    this.processingEventId,
    this.errorMessage,
  });

  NotificationInboxState copyWith({
    NotificationInboxStatus? status,
    List<NotificationEntry>? entries,
    bool? hasMore,
    bool? loadingMore,
    String? processingEventId,
    bool clearProcessing = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationInboxState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      processingEventId:
          clearProcessing ? null : (processingEventId ?? this.processingEventId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
