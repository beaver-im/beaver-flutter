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

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:beaver/api/friend.dart';
import 'package:beaver/api/group.dart';
import 'package:beaver/common/logger/index.dart';
import 'package:beaver/core/business/group/group.dart';
import 'package:beaver/core/database/db.dart';
import 'package:beaver/di/injection.dart';
import 'package:beaver/features/notification/inbox/bloc/event.dart';
import 'package:beaver/features/notification/inbox/bloc/state.dart';
import 'package:beaver/types/api/friend.dart';
import 'package:beaver/types/api/group.dart';

final _logger = Logger('notification-inbox');

const _applyListLimit = 1000;

class NotificationInboxBloc
    extends Bloc<NotificationInboxEvent, NotificationInboxState> {
  NotificationInboxBloc() : super(const NotificationInboxState()) {
    on<LoadNotificationInboxEvent>(_onLoad);
    on<LoadMoreNotificationInboxEvent>(_onLoadMore);
    on<HandleNotificationActionEvent>(_onAction);
  }

  Future<void> _onLoad(
    LoadNotificationInboxEvent event,
    Emitter<NotificationInboxState> emit,
  ) async {
    emit(
      state.copyWith(
        status: NotificationInboxStatus.loading,
        entries: const [],
        hasMore: false,
        clearError: true,
      ),
    );

    try {
      final entries = await _fetchEntries();
      emit(
        state.copyWith(
          status: NotificationInboxStatus.success,
          entries: entries,
          hasMore: false,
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
  ) async {}

  Future<List<NotificationEntry>> _fetchEntries() async {
    final friendRes = await getValidListApi(IValidListReq(limit: _applyListLimit));
    if (friendRes.code != 0) {
      throw Exception(friendRes.msg.isEmpty ? '加载好友申请失败' : friendRes.msg);
    }
    final groupRes = await getGroupJoinRequestListApi(
      IGroupJoinRequestListReq(limit: _applyListLimit),
    );
    if (groupRes.code != 0) {
      throw Exception(groupRes.msg.isEmpty ? '加载入群申请失败' : groupRes.msg);
    }

    final currentUserId = DatabaseManager.currentUserId ?? '';
    final entries = <NotificationEntry>[
      ...(friendRes.result?.list ?? const <IFriendValidInfo>[]).map(_fromFriend),
      ...(groupRes.result?.list ?? const <IGroupJoinRequestItem>[])
          .map((row) => _fromGroup(row, currentUserId)),
    ];
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  NotificationEntry _fromFriend(IFriendValidInfo row) {
    final pendingReceive = row.flag == 'receive' && row.status == 0;
    var title = '请求加你为好友';
    if (row.flag == 'send') {
      if (row.status == 1) {
        title = '对方通过了你的好友申请';
      } else if (row.status == 2) {
        title = '对方拒绝了你的好友申请';
      } else {
        title = '等待对方验证';
      }
    } else if (row.status == 1) {
      title = '你已同意该好友申请';
    } else if (row.status == 2) {
      title = '你已拒绝该好友申请';
    }

    return NotificationEntry(
      eventId: 'friend:${row.verifyId}',
      eventType: 'friend_verify',
      category: 'social',
      title: title,
      desc: row.message,
      name: row.nickName,
      avatar: row.avatar,
      groupId: '',
      createdAt: _toMs(row.createdAt),
      isRead: true,
      action: pendingReceive ? NotificationActionKind.friendVerify : null,
      actionRef: pendingReceive ? row.verifyId : '',
    );
  }

  NotificationEntry _fromGroup(IGroupJoinRequestItem row, String currentUserId) {
    final isApplicant = row.applicantId == currentUserId;
    final pendingHandle = !isApplicant && row.status == 0;
    final groupName = row.groupName;
    var title = groupName.isNotEmpty ? '申请加入群聊「$groupName」' : '申请加入你管理的群聊';
    if (isApplicant) {
      if (row.status == 1) {
        title = groupName.isNotEmpty ? '入群申请已通过（$groupName）' : '入群申请已通过';
      } else if (row.status == 2) {
        title = groupName.isNotEmpty ? '入群申请已拒绝（$groupName）' : '入群申请已拒绝';
      } else {
        title = groupName.isNotEmpty ? '等待「$groupName」审核' : '等待群管理员审核';
      }
    } else if (row.status == 1) {
      title = groupName.isNotEmpty ? '已同意加入「$groupName」' : '已同意该入群申请';
    } else if (row.status == 2) {
      title = groupName.isNotEmpty ? '已拒绝加入「$groupName」' : '已拒绝该入群申请';
    }

    return NotificationEntry(
      eventId: 'group:${row.requestId}',
      eventType: 'group_join_request',
      category: 'group',
      title: title,
      desc: row.message,
      name: isApplicant ? (groupName.isEmpty ? '群聊' : groupName) : row.applicantName,
      avatar: isApplicant ? '' : row.applicantAvatar,
      groupId: row.groupId,
      createdAt: _toMs(row.createdAt),
      isRead: true,
      action: pendingHandle ? NotificationActionKind.groupJoin : null,
      actionRef: pendingHandle ? '${row.requestId}' : '',
    );
  }

  int _toMs(int timestamp) {
    if (timestamp <= 0) return 0;
    return timestamp < 1000000000000 ? timestamp * 1000 : timestamp;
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

    try {
      final entries = await _fetchEntries();
      emit(
        state.copyWith(
          entries: entries,
          clearProcessing: true,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessing: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
