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
import 'package:flutter_svg/flutter_svg.dart';
import 'package:beaver/features/chat/list/list.dart';
import 'package:beaver/features/contact/list/list.dart';
import 'package:beaver/features/user/mine/mine.dart';
import 'package:beaver/features/workbench/home/home.dart';
import 'package:beaver/features/ai/tab.dart';
import 'package:beaver/store/chat/chat.dart';
import 'package:beaver/store/friend/friend_verify.dart';
import 'package:beaver/store/notification/notification.dart';
import 'package:beaver/store/workspace/state.dart';
import 'package:beaver/store/workspace/workspace.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 主界面：所有设备形态统一单栏底栏 + 全屏页面，内容 100% 铺满窗口。
/// 详情、设置等一律 go_router 入栈，手机 / pad / 折叠屏行为完全一致。
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const List<Widget> _pages = [
    ChatListPage(),
    ContactListPage(),
    AiTab(),
    WorkbenchHomePage(showBack: false),
    MinePage(),
  ];

  @override
  Widget build(BuildContext context) => _buildSinglePane();

  Widget _buildSinglePane() {
    return BlocBuilder<WorkspaceNavStore, WorkspaceNavState>(
      builder: (context, nav) {
        final selectedIndex = nav.currentTab.tabIndex;
        return BlocBuilder<ChatStore, ChatStoreState>(
          builder: (context, chatState) {
            return BlocBuilder<FriendVerifyStore, FriendVerifyStoreState>(
              builder: (context, verifyState) {
                return BlocBuilder<NotificationStore, NotificationStoreState>(
                  builder: (context, notificationState) {
                    return Scaffold(
                      body: IndexedStack(
                        index: selectedIndex,
                        children: _pages,
                      ),
                      bottomNavigationBar: _buildBottomBar(
                        context,
                        selectedIndex: selectedIndex,
                        chatUnread: chatState.totalUnreadCount,
                        verifyUnread: verifyState.unreadCount,
                        workbenchUnread: notificationState.momentUnread,
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  /// 固定高度底栏：BottomNavigationBar 在 Material 3 下写死 80dp，
  /// pad 横屏显得过高，这里用 Row 自绘，统一 56dp + 底部安全区。
  Widget _buildBottomBar(
    BuildContext context, {
    required int selectedIndex,
    required int chatUnread,
    required int verifyUnread,
    required int workbenchUnread,
  }) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      height: 56 + bottomInset,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0x1F000000), width: 0.5),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Row(
          children: [
            _buildBottomTab(
              context,
              label: '消息',
              icon: 'new-chat.png',
              activeIcon: 'new-chat-active.png',
              index: HomeTab.chat.tabIndex,
              selectedIndex: selectedIndex,
              badgeCount: chatUnread,
            ),
            _buildBottomTab(
              context,
              label: '通讯录',
              icon: 'new-friend.png',
              activeIcon: 'new-friend-active.png',
              index: HomeTab.contact.tabIndex,
              selectedIndex: selectedIndex,
              badgeCount: verifyUnread,
            ),
            _buildBottomTab(
              context,
              label: 'AI',
              icon: 'assets/icons/tabbar/ai.svg',
              activeIcon: 'assets/icons/tabbar/ai-active.svg',
              index: HomeTab.ai.tabIndex,
              selectedIndex: selectedIndex,
            ),
            _buildBottomTab(
              context,
              label: '工作台',
              icon: 'assets/icons/tabbar/workbench.svg',
              activeIcon: 'assets/icons/tabbar/workbench-active.svg',
              index: HomeTab.workbench.tabIndex,
              selectedIndex: selectedIndex,
              badgeCount: workbenchUnread,
            ),
            _buildBottomTab(
              context,
              label: '我的',
              icon: 'new-mine.png',
              activeIcon: 'new-mine-active.png',
              index: HomeTab.mine.tabIndex,
              selectedIndex: selectedIndex,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomTab(
    BuildContext context, {
    required String label,
    required String icon,
    required String activeIcon,
    required int index,
    required int selectedIndex,
    int badgeCount = 0,
  }) {
    final selected = index == selectedIndex;
    final asset = selected ? activeIcon : icon;
    final image = asset.endsWith('.svg')
        ? SvgPicture.asset(
            asset,
            width: 22,
            height: 22,
            colorFilter: selected
                ? null
                : const ColorFilter.mode(
                    Color(0xFFB2BEC3),
                    BlendMode.srcIn,
                  ),
          )
        : Image.asset(
            'assets/icons/$asset',
            width: 22,
            height: 22,
            color: selected ? null : const Color(0xFFB2BEC3),
          );

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () =>
              context.read<WorkspaceNavStore>().selectTabIndex(index),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                label: badgeCount > 0 ? Text('$badgeCount') : null,
                isLabelVisible: badgeCount > 0,
                child: image,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  color: selected
                      ? const Color(0xFFFF7D45)
                      : const Color(0xFFB2BEC3),
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
