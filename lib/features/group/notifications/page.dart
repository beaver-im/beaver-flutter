/**
 * Copyright (c) 2024-2026 Beaver IM Team
 * SPDX-License-Identifier: MIT
 * Project: beaver-flutter
 * https://github.com/wsrh8888/beaver-flutter
 *
 * 中文：
 * 本文件为海狸 IM（Beaver IM）开源项目源代码。
 * 版权所有 © 2024-2026 Beaver IM Team，基于 MIT 协议授权。
 * 禁止删除、篡改或替换本文件头部版权与许可声明。
 * 使用与商业授权说明：https://wsrh8888.github.io/beaver-docs/community/license.html
 *
 * English:
 * This file is part of the Beaver IM open-source project.
 * Copyright (c) 2024-2026 Beaver IM Team. Licensed under the MIT License.
 * Do not remove, alter, or replace this copyright and license header.
 * Usage & commercial licensing: https://wsrh8888.github.io/beaver-docs/community/license.html
 *
 * beaver-flutter-header-v1
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:beaver/features/group/notifications/bloc/bloc.dart';
import 'package:beaver/features/group/notifications/bloc/event.dart';
import 'package:beaver/features/group/notifications/bloc/state.dart';
import 'package:beaver/types/business/group.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/types/cache.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/router/routes.dart';

class GroupNotificationsPage extends StatelessWidget {
  const GroupNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupNotificationsBloc()..add(const LoadGroupNotificationsEvent()),
      child: const GroupNotificationsView(),
    );
  }
}

class GroupNotificationsView extends StatelessWidget {
  const GroupNotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupNotificationsBloc, GroupNotificationsState>(
      listener: (context, state) {
        if (state.status == GroupNotificationsStatus.error) {
          BeaverToast.show(context, state.errorMessage ?? '发生错误');
        }
      },
      builder: (context, state) {
        return BeaverLayout(
          title: '群通知',
          showBack: true,
          showHeader: true,
          isScrollable: false,
          child: Column(
            children: [
              Expanded(
                child: state.status == GroupNotificationsStatus.loading && state.notifications.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : state.notifications.isEmpty
                        ? _buildEmptyState()
                        : _buildNotificationList(context, state.notifications),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationList(BuildContext context, List<GroupNotification> notifications) {
    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        return _buildNotificationItem(context, notifications[index]);
      },
    );
  }

  Widget _buildNotificationItem(BuildContext context, GroupNotification notification) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openGroupChat(context, notification),
              child: Row(
                children: [
          Stack(
            children: [
              BeaverCachedImage(
                fileUrl: notification.groupAvatar,
                type: CacheType.avatar,
                width: 48,
                height: 48,
                borderRadius: 12,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: BeaverCachedImage(
                      fileUrl: notification.applicantAvatar,
                      type: CacheType.avatar,
                      width: 18,
                      height: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.groupName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D3436),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 12, color: const Color(0xFF636E72)),
                    children: [
                      TextSpan(
                        text: notification.applicantNickname,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const TextSpan(text: ' 申请加入群聊'),
                    ],
                  ),
                ),
                if (notification.message?.isNotEmpty == true) ...[
                  SizedBox(height: 2),
                  Text(
                    '留言: ${notification.message}',
                    style: TextStyle(fontSize: 11, color: const Color(0xFFB2BEC3)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                SizedBox(height: 4),
                Text(
                  notification.createdAt,
                  style: TextStyle(fontSize: 11, color: const Color(0xFFB2BEC3)),
                ),
              ],
            ),
          ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12),
          _buildActions(context, notification),
        ],
      ),
    );
  }

  void _openGroupChat(BuildContext context, GroupNotification notification) {
    if (notification.groupId.isEmpty) return;
    context.push('${AppRoutes.chatDetail}?id=group_${notification.groupId}');
  }

  Widget _buildActions(BuildContext context, GroupNotification notification) {
    if (notification.status == 0) {
      return Row(
        children: [
          _buildActionButton(
            text: '通过',
            isPrimary: true,
            onTap: () => context.read<GroupNotificationsBloc>().add(AcceptGroupRequestEvent(notification.id)),
          ),
          SizedBox(width: 6),
          _buildActionButton(
            text: '拒绝',
            isPrimary: false,
            onTap: () => context.read<GroupNotificationsBloc>().add(RejectGroupRequestEvent(notification.id)),
          ),
        ],
      );
    } else {
      return _buildStatusBadge(notification.status);
    }
  }

  Widget _buildActionButton({
    required String text,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? const LinearGradient(colors: [Color(0xFFFF7D45), Color(0xFFE86835)])
              : null,
          color: isPrimary ? null : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(12),
          border: isPrimary ? null : Border.all(color: const Color(0xFFEBEEF5)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isPrimary ? Colors.white : const Color(0xFF636E72),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(int status) {
    String text;
    Color color;
    Color bgColor;

    if (status == 1) {
      text = '已通过';
      color = const Color(0xFFFF7D45);
      bgColor = const Color(0xFFFF7D45).withValues(alpha: 0.1);
    } else {
      text = '已拒绝';
      color = const Color(0xFFFF5252);
      bgColor = const Color(0xFFFF5252).withValues(alpha: 0.1);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 60,
              color: const Color(0xFFB2BEC3),
            ),
          ),
          SizedBox(height: 32),
          Text(
            '暂无群通知',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2D3436),
            ),
          ),
        ],
      ),
    );
  }
}
