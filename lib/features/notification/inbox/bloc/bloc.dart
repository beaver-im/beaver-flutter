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
 */

import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:beaver/api/friend.dart';
import 'package:beaver/api/notification.dart';
import 'package:beaver/common/logger/index.dart';
import 'package:beaver/core/business/group/group.dart';
import 'package:beaver/di/injection.dart';
import 'package:beaver/features/notification/inbox/bloc/event.dart';
import 'package:beaver/features/notification/inbox/bloc/state.dart';
import 'package:beaver/store/contact/contact.dart';
import 'package:beaver/types/api/friend.dart';
import 'package:beaver/types/api/notification.dart';

final _logger = Logger('notification-inbox');

/// 通讯录「通知」页只收社交与群申请；朋友圈互动有自己的入口。
const _inboxCategories = ['social', 'group'];
const _pageSize = 20;

class _Presentation {
  final String title;
  final NotificationActionKind? action;
  final String actionRef;

  const _Presentation(this.title, {this.action, this.actionRef = ''});
}

class _PageResult {
  final List<NotificationEntry> entries;
  final bool hasMore;

  const _PageResult(this.entries, this.hasMore);
}

class NotificationInboxBloc
    extends Bloc<NotificationInboxEvent, NotificationInboxState> {
  int _cursor = 0;
  bool _fetching = false;

  NotificationInboxBloc() : super(const NotificationInboxState()) {
    on<LoadNotificationInboxEvent>(_onLoad);
    on<LoadMoreNotificationInboxEvent>(_onLoadMore);
    on<HandleNotificationActionEvent>(_onAction);
  }

  Future<void> _onLoad(
    LoadNotificationInboxEvent event,
    Emitter<NotificationInboxState> emit,
  ) async {
    _cursor = 0;
    emit(
      state.copyWith(
        status: NotificationInboxStatus.loading,
        entries: const [],
        hasMore: true,
        clearError: true,
      ),
    );

    try {
      final page = await _fetchPage();
      emit(
        state.copyWith(
          status: NotificationInboxStatus.success,
          entries: page.entries,
          hasMore: page.hasMore,
        ),
      );
    } catch (e) {
      _logger.error({'text': '加载通知失败', 'data': {'error': e.toString()}});
      emit(
        state.copyWith(
          status: NotificationInboxStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    LoadMoreNotificationInboxEvent event,
    Emitter<NotificationInboxState> emit,
  ) async {
    if (_fetching || !state.hasMore || state.loadingMore) return;

    emit(state.copyWith(loadingMore: true));
    try {
      final page = await _fetchPage();
      emit(
        state.copyWith(
          entries: [...state.entries, ...page.entries],
          loadingMore: false,
          hasMore: page.hasMore,
        ),
      );
    } catch (e) {
      _logger.warn({'text': '加载更多通知失败', 'data': {'error': e.toString()}});
      emit(state.copyWith(loadingMore: false));
    }
  }

  Future<_PageResult> _fetchPage() async {
    if (_fetching) return const _PageResult([], false);
    _fetching = true;
    try {
      final res = await getInboxListApi(
        IGetInboxListReq(
          categories: _inboxCategories,
          limit: _pageSize,
          beforeId: _cursor == 0 ? null : _cursor,
        ),
      );
      if (res.code != 0) {
        throw Exception(res.msg.isEmpty ? '加载通知失败' : res.msg);
      }

      final result = res.result;
      final rows = result?.items ?? const <INotificationListItem>[];
      _cursor = result?.nextCursor ?? _cursor;

      // 申请人往往还不是好友，联系人缓存里没有他；先按 userId 补齐再组装，
      // 否则会出现只有文案、没有昵称头像的空行。
      final contactStore = getIt<ContactStore>();
      final unknownUserIds = rows
          .map((row) => row.fromUserId)
          .whereType<String>()
          .where((id) => id.isNotEmpty && contactStore.getContact(id) == null)
          .toSet()
          .toList();
      if (unknownUserIds.isNotEmpty) {
        await contactStore.updateContactsByIds(unknownUserIds);
      }

      return _PageResult(
        rows.map(_toEntry).toList(),
        result?.hasMore ?? false,
      );
    } finally {
      _fetching = false;
    }
  }

  NotificationEntry _toEntry(INotificationListItem row) {
    final payload = _parsePayload(row.payload);
    final presentation = _present(row.eventType, row.targetId, payload);
    final fromUserId = row.fromUserId ?? '';
    final contact = fromUserId.isEmpty
        ? null
        : getIt<ContactStore>().getContact(fromUserId);
    final groupId = row.targetType == 'group'
        ? (row.targetId ?? '')
        : (payload['groupId']?.toString() ?? '');

    return NotificationEntry(
      eventId: row.eventId,
      eventType: row.eventType,
      category: row.category,
      title: presentation.title,
      desc: payload['message']?.toString() ?? '',
      name: contact?.nickname ?? '',
      avatar: contact?.avatar ?? '',
      groupId: groupId,
      createdAt: row.createdAt,
      isRead: row.isRead,
      action: presentation.action,
      actionRef: presentation.actionRef,
    );
  }

  Map<String, dynamic> _parsePayload(String raw) {
    if (raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : const <String, dynamic>{};
    } catch (_) {
      return const <String, dynamic>{};
    }
  }

  _Presentation _present(
    String eventType,
    String? targetId,
    Map<String, dynamic> payload,
  ) {
    switch (eventType) {
      case 'friend_request':
        final verifyId = (targetId ?? '').isNotEmpty
            ? targetId!
            : (payload['verifyId']?.toString() ?? '');
        return _Presentation(
          '请求加你为好友',
          action: NotificationActionKind.friendVerify,
          actionRef: verifyId,
        );
      case 'friend_request_accept':
        return const _Presentation('通过了你的好友申请');
      case 'friend_request_reject':
        return const _Presentation('拒绝了你的好友申请');
      case 'group_join_request':
        return _Presentation(
          '申请加入你管理的群聊',
          action: NotificationActionKind.groupJoin,
          actionRef: payload['requestId']?.toString() ?? '',
        );
      case 'group_left':
        return const _Presentation('退出了群聊');
      default:
        return const _Presentation('你有一条新通知');
    }
  }

  Future<void> _onAction(
    HandleNotificationActionEvent event,
    Emitter<NotificationInboxState> emit,
  ) async {
    final entry = event.entry;
    final action = entry.action;
    if (action == null || entry.actionRef.isEmpty) return;
    if (state.processingEventId != null) return;

    emit(state.copyWith(processingEventId: entry.eventId, clearError: true));

    final status = event.approve ? 1 : 2;
    var success = false;
    var failureMessage = '操作失败，请重试';

    try {
      if (action == NotificationActionKind.friendVerify) {
        final res = await valiFriendApi(
          IValiFriendReq(verifyId: entry.actionRef, status: status),
        );
        success = res.code == 0;
        if (res.msg.isNotEmpty) failureMessage = res.msg;
      } else {
        final requestId = int.tryParse(entry.actionRef);
        if (requestId == null) {
          failureMessage = '该申请已失效，请刷新后重试';
        } else {
          success = await getIt<GroupBusiness>().updateGroupRequestStatus(
            requestId,
            status,
          );
        }
      }
    } catch (e) {
      _logger.error({
        'text': '处理通知动作失败',
        'data': {'eventType': entry.eventType, 'error': e.toString()},
      });
    }

    if (!success) {
      emit(
        state.copyWith(
          clearProcessing: true,
          errorMessage: failureMessage,
        ),
      );
      return;
    }

    // 处理成功：本地收敛这一行，并按事件标记已读。
    await markReadByEventApi(IMarkReadByEventReq(eventId: entry.eventId));
    final updated = state.entries
        .map(
          (item) => item.eventId == entry.eventId
              ? item.copyWith(
                  title: event.approve ? '你已同意该申请' : '你已拒绝该申请',
                  isRead: true,
                  clearAction: true,
                )
              : item,
        )
        .toList();

    emit(
      state.copyWith(
        entries: updated,
        clearProcessing: true,
        clearError: true,
      ),
    );
  }
}
