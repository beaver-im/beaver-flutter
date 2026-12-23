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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:beaver/features/contact/list/bloc/bloc.dart';
import 'package:beaver/features/contact/list/bloc/event.dart';
import 'package:beaver/features/contact/list/bloc/state.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/types/cache.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/router/adaptive_nav.dart';
import 'package:beaver/store/friend/friend_verify.dart';
import 'package:beaver/store/group/group_join_request.dart';

class ContactListPage extends StatelessWidget {
  const ContactListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ContactListBloc()..add(const LoadContactListEvent()),
      child: const ContactListView(),
    );
  }
}

class ContactListView extends StatefulWidget {
  const ContactListView({super.key});

  @override
  State<ContactListView> createState() => _ContactListViewState();
}

class _ContactListViewState extends State<ContactListView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _handleContactTap(String userId) {
    AdaptiveNav.openContactDetail(context, userId);
  }

  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      title: '通讯录',
      showHeader: true,
      showBack: false,
      isScrollable: false,
      child: BlocBuilder<ContactListBloc, ContactListState>(
        builder: (context, state) {
          if (state.status == ContactListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Stack(
            children: [
              // 内容区域
              Column(
                children: [
                  // 快捷入口：横排四宫格，钉在顶部不参与滚动
                  BlocBuilder<FriendVerifyStore, FriendVerifyStoreState>(
                    builder: (context, verifyState) {
                      return BlocBuilder<GroupJoinRequestStore, GroupJoinRequestStoreState>(
                        builder: (context, joinState) => _buildQuickEntries(
                          context,
                          verifyState.unreadCount + joinState.unreadCount,
                        ),
                      );
                    },
                  ),
                  // 联系人列表
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount:
                          state.groupedContacts.length +
                          1, // +1 for the empty state
                      itemBuilder: (context, index) {
                        if (state.groupedContacts.isEmpty) {
                          return _buildEmptyState();
                        }

                        if (index >= state.groupedContacts.keys.length) {
                          return const SizedBox(height: 50); // 底部占位
                        }

                        final letter =
                            state.indexList[index +
                                1]; // +1 because indexList starts with '↑'
                        final contacts = state.groupedContacts[letter] ?? [];

                        return _buildContactSection(letter, contacts);
                      },
                    ),
                  ),
                ],
              ),
              // 索引栏
              if (state.indexList.isNotEmpty)
                _buildIndexBar(state.indexList, state.currentIndex),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickEntries(
    BuildContext context,
    int notificationUnread,
  ) {

    return Material(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
        child: Row(
          children: [
            _buildQuickEntry(
              title: '通知',
              icon: 'assets/icons/common/message.svg',
              badgeCount: notificationUnread,
              onTap: () => AdaptiveNav.openContactRoute(
                context,
                AppRoutes.notificationInbox,
              ),
            ),
            _buildQuickEntry(
              title: '圈子',
              icon: 'assets/icons/friend/circle.svg',
              onTap: () =>
                  AdaptiveNav.openContactRoute(context, AppRoutes.circleList),
            ),
            _buildQuickEntry(
              title: '群聊',
              icon: 'assets/icons/friend/group-chat.svg',
              onTap: () =>
                  AdaptiveNav.openContactRoute(context, AppRoutes.groupList),
            ),
            // 机器人与数字伙伴不混在下面的好友列表里，统一走这个入口。
            // 图标用描边款 ai-icon：ai-assistant 自带白色底框，染色后会糊成实心块。
            _buildQuickEntry(
              title: '机器人',
              icon: 'assets/icons/friend/ai-icon.svg',
              onTap: () =>
                  AdaptiveNav.openContactRoute(context, AppRoutes.robotList),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickEntry({
    required String title,
    required String icon,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0E8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        icon,
                        width: 22,
                        height: 22,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFFF7D45),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF5252),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          badgeCount > 99 ? '99+' : badgeCount.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2D3436),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactSection(String letter, List<dynamic> contacts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 分组标题
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: Colors.grey.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                letter,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF636E72),
                ),
              ),
              Text(
                '${contacts.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: const Color(0xFFB2BEC3),
                ),
              ),
            ],
          ),
        ),
        // 联系人列表
        Column(
          children: contacts.map((contact) {
            return GestureDetector(
              onTap: () => _handleContactTap(contact.userId),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFFEBEEF5),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    BeaverCachedImage(
                      fileUrl: contact.avatar,
                      type: CacheType.avatar,
                      width: 48,
                      height: 48,
                      borderRadius: 24,
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        contact.notice?.isNotEmpty == true
                            ? contact.notice!
                            : contact.nickname,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF2D3436),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildIndexBar(List<String> indexList, String currentIndex) {
    return Positioned(
      right: 5,
      // 横排入口区约 86px，索引栏从它下面开始，避免压在入口上。
      top: 96,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: indexList.map((letter) {
            return GestureDetector(
              onTap: () {
                context.read<ContactListBloc>().add(
                  UpdateCurrentIndexEvent(letter),
                );
                if (letter == '↑') {
                  _scrollToTop();
                }
              },
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: currentIndex == letter
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: currentIndex == letter
                        ? const Color(0xFFFF7D45)
                        : const Color(0xFF636E72),
                  ),
                ),
              ),
            );
          }).toList(),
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
            'assets/icons/add-friend-icon.svg',
            width: 60,
            height: 60,
            colorFilter: const ColorFilter.mode(
              Color(0xFFB2BEC3),
              BlendMode.srcIn,
            ),
          ),
          SizedBox(height: 12),
          Text(
            '暂无好友',
            style: TextStyle(fontSize: 16, color: const Color(0xFF636E72)),
          ),
          SizedBox(height: 8),
          Text(
            '点击右上角添加好友',
            style: TextStyle(fontSize: 12, color: const Color(0xFFB2BEC3)),
          ),
        ],
      ),
    );
  }
}
