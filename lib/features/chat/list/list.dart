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
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/core/business/group/group.dart';
import 'package:beaver/di/injection.dart';
import 'package:beaver/store/chat/chat.dart';
import 'package:beaver/store/circle/circle.dart';
import 'package:beaver/store/group/group.dart';
import 'package:beaver/shared/ui/badge/circle_badge.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/types/cache.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/types/business/chat.dart';
import 'package:beaver/features/calls/widgets/incoming_call_banner.dart';
import 'package:beaver/router/adaptive_nav.dart';

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChatListView();
  }
}

class ChatListView extends StatefulWidget {
  const ChatListView({super.key});

  @override
  State<ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<ChatListView> {
  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      title: '消息',
      showHeader: true,
      showBack: false,
      isScrollable: false,
      rightSlot: GestureDetector(
        onTap: () => _showTopMenu(context),
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFFF7D45),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/plus-icon.svg',
              width: 12,
              height: 12,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
      child: BlocBuilder<ChatStore, ChatStoreState>(
        builder: (context, state) {
          final chats = state.conversations;
          final pinnedChats = chats.where((c) => c.isTop).toList();
          final regularChats = chats.where((c) => !c.isTop).toList();

          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: IncomingCallBanner()),
              if (pinnedChats.isNotEmpty) ...[
                _buildSectionHeader('置顶会话'),
                _buildPinnedList(pinnedChats),
              ],
              _buildSectionHeader('消息'),
              _buildRegularList(regularChats),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF636E72),
          ),
        ),
      ),
    );
  }

  Widget _buildPinnedList(List<ChatModel> pinnedChats) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 60,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16),
          itemCount: pinnedChats.length,
          itemBuilder: (context, index) {
            final chat = pinnedChats[index];
            return GestureDetector(
              onTap: () => _handleChatClick(chat),
              child: Container(
                width: 200,
                margin: EdgeInsets.only(right: 10),
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      offset: Offset(0, 1),
                      blurRadius: 3,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Badge(
                      label: chat.unreadCount > 0
                          ? Text(chat.unreadCount.toString())
                          : null,
                      isLabelVisible: chat.unreadCount > 0,
                      child: BeaverCachedImage(
                        fileUrl: chat.avatar,
                        type: CacheType.avatar,
                        width: 32,
                        height: 32,
                        borderRadius: 16,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  chat.nickname,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2D3436),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isCircleConversation(chat.conversationId)) ...[
                                SizedBox(width: 6),
                                const CircleBadge(),
                              ],
                            ],
                          ),
                          SizedBox(height: 2),
                          Text(
                            chat.msgPreview,
                            style: TextStyle(
                              fontSize: 10,
                              color: const Color(0xFF636E72),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRegularList(List<ChatModel> chats) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final chat = chats[index];
        return Slidable(
          key: Key(chat.conversationId),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (context) {
                  getIt<ChatStore>().togglePinChat(
                    chat.conversationId,
                    !chat.isTop,
                  );
                },
                backgroundColor: const Color(0xFFC7C7CC),
                foregroundColor: Colors.white,
                icon: chat.isTop
                    ? Icons.vertical_align_bottom
                    : Icons.vertical_align_top,
                label: chat.isTop ? '取消置顶' : '置顶',
              ),
              SlidableAction(
                onPressed: (context) => _handleDeleteChat(chat),
                backgroundColor: const Color(0xFFFF3B30),
                foregroundColor: Colors.white,
                icon: Icons.delete,
                label: '移除',
              ),
            ],
          ),
          child: GestureDetector(
            onTap: () => _handleChatClick(chat),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  Badge(
                    label: chat.unreadCount > 0
                        ? Text(chat.unreadCount.toString())
                        : null,
                    isLabelVisible: chat.unreadCount > 0,
                    child: BeaverCachedImage(
                      fileUrl: chat.avatar,
                      type: CacheType.avatar,
                      width: 48,
                      height: 48,
                      borderRadius: 24,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      chat.nickname,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF2D3436),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isCircleConversation(
                                    chat.conversationId,
                                  )) ...[
                                    SizedBox(width: 6),
                                    const CircleBadge(),
                                  ],
                                ],
                              ),
                            ),
                            Text(
                              chat.updatedAtStr,
                              style: TextStyle(
                                fontSize: 12,
                                color: const Color(0xFFB2BEC3),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          chat.msgPreview,
                          style: TextStyle(
                            fontSize: 14,
                            color: const Color(0xFF636E72),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }, childCount: chats.length),
    );
  }

  void _showTopMenu(BuildContext context) async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    // Position the menu below the rightSlot (approximate)
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          Offset(MediaQuery.sizeOf(context).width - 10, 0),
          ancestor: overlay,
        ),
        button.localToGlobal(
          Offset(MediaQuery.sizeOf(context).width, 0),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final result = await showMenu<int>(
      context: context,
      position: position,
      color: const Color(0xFF2C2C2C), // True black-ish color
      surfaceTintColor: Colors.transparent, // Fix for M3 surface tint bug
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      items: _homeMenus.map((menu) {
        return PopupMenuItem<int>(
          height: 48,
          value: menu['id'] as int,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                menu['icon'] as String,
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: 12),
              Text(
                menu['title'] as String,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    if (result != null) {
      _handleMenuClick(result);
    }
  }

  void _handleDeleteChat(ChatModel chat) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('提示'),
        content: const Text('确定删除该会话吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      getIt<ChatStore>().deleteChat(chat.conversationId);
      BeaverToast.show(context, '已删除');
    }
  }

  Future<void> _handleChatClick(ChatModel chat) async {
    if (chat.conversationId.startsWith('group_')) {
      final active = await getIt<GroupBusiness>().isGroupConversationActive(
        chat.conversationId,
      );
      if (!active) {
        if (mounted) {
          BeaverToast.show(context, '群聊已解散');
        }
        await getIt<ChatStore>().deleteChat(chat.conversationId);
        getIt<GroupStore>().removeGroup(chat.conversationId);
        return;
      }
    }

    // 圈子会话：进入圈子动态（对标 PC 右侧圈子面板，非聊天页）
    if (chat.conversationId.startsWith('circle_')) {
      final circleId = chat.conversationId.substring('circle_'.length);
      final circle = getIt<CircleStore>().getCircle(chat.conversationId);
      if (!mounted) return;
      AdaptiveNav.openCircleFeed(
        context,
        circleId: circleId,
        circleName: circle?.name.isNotEmpty == true
            ? circle!.name
            : (chat.nickname.isNotEmpty ? chat.nickname : '圈子'),
        memberCount: circle?.memberCount ?? 0,
        role: circle?.role ?? 1,
        avatar: circle?.avatar.isNotEmpty == true
            ? circle!.avatar
            : chat.avatar,
        desc: circle?.description,
      );
      return;
    }

    if (mounted) {
      AdaptiveNav.openChat(context, chat.conversationId);
    }
  }

  void _handleMenuClick(int id) {
    switch (id) {
      case 1: // 发起群聊
        context.push('/group/create');
        break;
      case 2: // 添加朋友
        context.push('/contact/search');
        break;
      case 3: // 扫一扫
        context.push(AppRoutes.scan);
        break;
    }
  }

  final List<Map<String, dynamic>> _homeMenus = [
    {'id': 1, 'title': '发起群聊', 'icon': 'assets/icons/dropdown-group-icon.svg'},
    {'id': 2, 'title': '添加朋友', 'icon': 'assets/icons/add-friend-icon.svg'},
    {'id': 3, 'title': '扫一扫', 'icon': 'assets/icons/scan-icon.svg'},
  ];
}
