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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:beaver/di/injection.dart';
import 'package:beaver/features/notification/inbox/bloc/bloc.dart';
import 'package:beaver/features/notification/inbox/bloc/event.dart';
import 'package:beaver/features/notification/inbox/bloc/state.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/store/notification/notification.dart';
import 'package:beaver/types/cache.dart';

/// 统一通知收件箱：好友申请、入群申请、退群通知都在同一条流里，
/// 不再按来源分段。数据以服务端 get_inbox_list 为权威。
class NotificationInboxPage extends StatelessWidget {
  const NotificationInboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          NotificationInboxBloc()..add(const LoadNotificationInboxEvent()),
      child: const NotificationInboxView(),
    );
  }
}

class NotificationInboxView extends StatefulWidget {
  const NotificationInboxView({super.key});

  @override
  State<NotificationInboxView> createState() => _NotificationInboxViewState();
}

class _NotificationInboxViewState extends State<NotificationInboxView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // 打开通知页即视为已读，和桌面端点通知入口的行为一致。
    // 顺序执行，避免两个分类同时写 store 时互相覆盖。
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final store = getIt<NotificationStore>();
      await store.markCategoryAsViewed('social', force: true);
      await store.markCategoryAsViewed('group', force: true);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 80) {
      context.read<NotificationInboxBloc>().add(
        const LoadMoreNotificationInboxEvent(),
      );
    }
  }

  void _openGroup(String groupId) {
    if (groupId.isEmpty) return;
    context.push('${AppRoutes.chatDetail}?id=group_$groupId&type=group');
  }

  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      title: '通知',
      showHeader: true,
      showBack: true,
      isScrollable: false,
      child: BlocConsumer<NotificationInboxBloc, NotificationInboxState>(
        listenWhen: (previous, current) =>
            current.errorMessage != null &&
            current.errorMessage != previous.errorMessage,
        listener: (context, state) {
          BeaverToast.show(context, state.errorMessage ?? '操作失败，请重试');
        },
        builder: (context, state) {
          if (state.status == NotificationInboxStatus.loading &&
              state.entries.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == NotificationInboxStatus.error &&
              state.entries.isEmpty) {
            return _buildErrorState(context);
          }

          if (state.entries.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: state.entries.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (_, __) => const Divider(
              height: 0.5,
              indent: 72,
              color: Color(0xFFEBEEF5),
            ),
            itemBuilder: (context, index) {
              if (index >= state.entries.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              return _buildEntry(context, state, state.entries[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildEntry(
    BuildContext context,
    NotificationInboxState state,
    NotificationEntry entry,
  ) {
    final processing = state.processingEventId == entry.eventId;

    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => _openGroup(entry.groupId),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  BeaverCachedImage(
                    fileUrl: entry.avatar,
                    type: CacheType.avatar,
                    width: 44,
                    height: 44,
                    borderRadius: 22,
                  ),
                  if (!entry.isRead)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF5252),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            entry.name.isEmpty ? '通知' : entry.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF2D3436),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(entry.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFB2BEC3),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.title,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF636E72),
                      ),
                    ),
                    if (entry.desc.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        entry.desc,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB2BEC3),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (entry.action != null) ...[
                      const SizedBox(height: 10),
                      if (processing)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Row(
                          children: [
                            _buildActionButton(
                              label: '同意',
                              primary: true,
                              onTap: () => context
                                  .read<NotificationInboxBloc>()
                                  .add(
                                    HandleNotificationActionEvent(
                                      entry: entry,
                                      approve: true,
                                    ),
                                  ),
                            ),
                            const SizedBox(width: 8),
                            _buildActionButton(
                              label: '拒绝',
                              primary: false,
                              onTap: () => context
                                  .read<NotificationInboxBloc>()
                                  .add(
                                    HandleNotificationActionEvent(
                                      entry: entry,
                                      approve: false,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required bool primary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? const Color(0xFFFF7D45) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: primary
              ? null
              : Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: primary ? Colors.white : const Color(0xFF636E72),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/icons/common/message.svg',
            width: 60,
            height: 60,
            colorFilter: const ColorFilter.mode(
              Color(0xFFB2BEC3),
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '暂无通知',
            style: TextStyle(fontSize: 16, color: Color(0xFF636E72)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '通知加载失败',
            style: TextStyle(fontSize: 16, color: Color(0xFF636E72)),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => context
                .read<NotificationInboxBloc>()
                .add(const LoadNotificationInboxEvent()),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE5E7EB)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                '重新加载',
                style: TextStyle(fontSize: 13, color: Color(0xFF636E72)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int milliseconds) {
    if (milliseconds <= 0) return '';
    final time = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    final now = DateTime.now();
    final isToday =
        time.year == now.year &&
        time.month == now.month &&
        time.day == now.day;

    if (isToday) {
      return '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}';
    }
    return '${time.month}月${time.day}日';
  }
}
