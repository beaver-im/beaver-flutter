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

class IGetNotificationEventsByIdsReq {
  final List<String> eventIds;

  IGetNotificationEventsByIdsReq({required this.eventIds});

  Map<String, dynamic> toJson() => {'eventIds': eventIds};
}

class INotificationEventItem {
  final String eventId;
  final String eventType;
  final String category;
  final int version;
  final String? fromUserId;
  final String? targetId;
  final String targetType;
  final String payload;
  final int priority;
  final int status;
  final String? dedupHash;
  final int createdAt;
  final int updatedAt;

  INotificationEventItem({
    required this.eventId,
    required this.eventType,
    required this.category,
    required this.version,
    this.fromUserId,
    this.targetId,
    required this.targetType,
    required this.payload,
    required this.priority,
    required this.status,
    this.dedupHash,
    required this.createdAt,
    required this.updatedAt,
  });

  factory INotificationEventItem.fromJson(Map<String, dynamic> json) =>
      INotificationEventItem(
        eventId: json['eventId'] ?? '',
        eventType: json['eventType'] ?? '',
        category: json['category'] ?? '',
        version: (json['version'] as num?)?.toInt() ?? 0,
        fromUserId: json['fromUserId'],
        targetId: json['targetId'],
        targetType: json['targetType'] ?? '',
        payload: json['payload'] ?? '',
        priority: (json['priority'] as num?)?.toInt() ?? 5,
        status: (json['status'] as num?)?.toInt() ?? 1,
        dedupHash: json['dedupHash'],
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      );
}

class IGetNotificationEventsByIdsRes {
  final List<INotificationEventItem> events;

  IGetNotificationEventsByIdsRes({required this.events});
}

class IGetNotificationInboxByIdsReq {
  final List<String> eventIds;

  IGetNotificationInboxByIdsReq({required this.eventIds});

  Map<String, dynamic> toJson() => {'eventIds': eventIds};
}

class INotificationInboxItem {
  final String eventId;
  final String eventType;
  final String category;
  final int version;
  final bool isRead;
  final int readAt;
  final int status;
  final bool isDeleted;
  final bool silent;
  final int createdAt;
  final int updatedAt;

  INotificationInboxItem({
    required this.eventId,
    required this.eventType,
    required this.category,
    required this.version,
    required this.isRead,
    required this.readAt,
    required this.status,
    required this.isDeleted,
    required this.silent,
    required this.createdAt,
    required this.updatedAt,
  });

  factory INotificationInboxItem.fromJson(Map<String, dynamic> json) =>
      INotificationInboxItem(
        eventId: json['eventId'] ?? '',
        eventType: json['eventType'] ?? '',
        category: json['category'] ?? '',
        version: (json['version'] as num?)?.toInt() ?? 0,
        isRead: json['isRead'] == true,
        readAt: (json['readAt'] as num?)?.toInt() ?? 0,
        status: (json['status'] as num?)?.toInt() ?? 1,
        isDeleted: json['isDeleted'] == true,
        silent: json['silent'] == true,
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      );
}

class IGetNotificationInboxByIdsRes {
  final List<INotificationInboxItem> inbox;

  IGetNotificationInboxByIdsRes({required this.inbox});
}

class IGetInboxListReq {
  final List<String>? categories;
  final int? limit;
  final int? beforeId;

  IGetInboxListReq({this.categories, this.limit, this.beforeId});

  Map<String, dynamic> toJson() => {
    if (categories != null) 'categories': categories,
    if (limit != null) 'limit': limit,
    if (beforeId != null) 'beforeId': beforeId,
  };
}

/// 服务端权威的通知列表行：收件箱状态 + 事件明细合并
class INotificationListItem {
  final int id;
  final String eventId;
  final String eventType;
  final String category;
  final int version;
  final bool isRead;
  final int readAt;
  final int status;
  final bool isDeleted;
  final bool silent;
  final String payload;
  final String? fromUserId;
  final String? targetId;
  final String targetType;
  final int createdAt;
  final int updatedAt;

  INotificationListItem({
    required this.id,
    required this.eventId,
    required this.eventType,
    required this.category,
    required this.version,
    required this.isRead,
    required this.readAt,
    required this.status,
    required this.isDeleted,
    required this.silent,
    required this.payload,
    this.fromUserId,
    this.targetId,
    required this.targetType,
    required this.createdAt,
    required this.updatedAt,
  });

  factory INotificationListItem.fromJson(Map<String, dynamic> json) =>
      INotificationListItem(
        id: (json['id'] as num?)?.toInt() ?? 0,
        eventId: json['eventId'] ?? '',
        eventType: json['eventType'] ?? '',
        category: json['category'] ?? '',
        version: (json['version'] as num?)?.toInt() ?? 0,
        isRead: json['isRead'] == true,
        readAt: (json['readAt'] as num?)?.toInt() ?? 0,
        status: (json['status'] as num?)?.toInt() ?? 0,
        isDeleted: json['isDeleted'] == true,
        silent: json['silent'] == true,
        payload: json['payload'] ?? '',
        fromUserId: json['fromUserId'],
        targetId: json['targetId'],
        targetType: json['targetType'] ?? '',
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
      );
}

class IGetInboxListRes {
  final List<INotificationListItem> items;
  final bool hasMore;
  final int nextCursor;

  IGetInboxListRes({
    required this.items,
    required this.hasMore,
    required this.nextCursor,
  });

  factory IGetInboxListRes.fromJson(Map<String, dynamic> json) =>
      IGetInboxListRes(
        items: (json['items'] as List?)
                ?.map((e) => INotificationListItem.fromJson(
                      Map<String, dynamic>.from(e as Map),
                    ))
                .toList() ??
            [],
        hasMore: json['hasMore'] == true,
        nextCursor: (json['nextCursor'] as num?)?.toInt() ?? 0,
      );
}

class IGetNotificationReadCursorsReq {
  final List<String>? categories;

  IGetNotificationReadCursorsReq({this.categories});

  Map<String, dynamic> toJson() => {
    if (categories != null) 'categories': categories,
  };
}

class INotificationReadCursorItem {
  final String category;
  final int version;
  final int lastReadAt;

  INotificationReadCursorItem({
    required this.category,
    required this.version,
    required this.lastReadAt,
  });

  factory INotificationReadCursorItem.fromJson(Map<String, dynamic> json) =>
      INotificationReadCursorItem(
        category: json['category'] ?? '',
        version: (json['version'] as num?)?.toInt() ?? 0,
        lastReadAt: (json['lastReadAt'] as num?)?.toInt() ?? 0,
      );
}

class IGetNotificationReadCursorsRes {
  final List<INotificationReadCursorItem> cursors;

  IGetNotificationReadCursorsRes({required this.cursors});
}

class IMarkReadByEventReq {
  final String eventId;

  IMarkReadByEventReq({required this.eventId});

  Map<String, dynamic> toJson() => {'eventId': eventId};
}

class IMarkReadByCategoryReq {
  final String category;

  IMarkReadByCategoryReq({required this.category});

  Map<String, dynamic> toJson() => {'category': category};
}

class IMarkReadByCategoryRes {
  final int affected;

  IMarkReadByCategoryRes({required this.affected});

  factory IMarkReadByCategoryRes.fromJson(Map<String, dynamic> json) =>
      IMarkReadByCategoryRes(
        affected: (json['affected'] as num?)?.toInt() ?? 0,
      );
}
