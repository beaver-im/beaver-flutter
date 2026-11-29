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

import 'package:beaver/di/injection.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/store/app/app.dart';
import 'package:beaver/store/user/user.dart';
import 'package:beaver/types/business/user.dart';
import 'package:beaver/types/cache.dart';
import 'package:drift_db_viewer/drift_db_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

/// 个人中心共享跳转与子组件集合：供 MobileView 与 PadView 共用，避免重复定义。
class MineMenuEntry {
  final String icon;
  final String title;
  final Color iconBgColor;
  final VoidCallback onTap;

  const MineMenuEntry({
    required this.icon,
    required this.title,
    required this.iconBgColor,
    required this.onTap,
  });
}

List<MineMenuEntry> buildMineMenuEntries(BuildContext context) {
  return [
    MineMenuEntry(
      icon: 'assets/images/common/settings.svg',
      title: '通用',
      iconBgColor: const Color(0xFFFF7D45).withValues(alpha: 0.1),
      onTap: () => context.push(AppRoutes.settingMain),
    ),
    MineMenuEntry(
      icon: 'assets/images/common/feedback.svg',
      title: '意见反馈',
      iconBgColor: const Color(0xFFFF9650).withValues(alpha: 0.1),
      onTap: () => context.push(AppRoutes.settingFeedback),
    ),
    MineMenuEntry(
      icon: 'assets/images/common/about.svg',
      title: '项目声明',
      iconBgColor: const Color(0xFFFFAF5F).withValues(alpha: 0.1),
      onTap: () => context.push(AppRoutes.settingDisclaimer),
    ),
    MineMenuEntry(
      icon: 'assets/images/common/about.svg',
      title: '关于 Beaver',
      iconBgColor: const Color(0xFFFF7D45).withValues(alpha: 0.1),
      onTap: () => context.push(AppRoutes.settingAbout),
    ),
    MineMenuEntry(
      icon: 'assets/images/common/about.svg',
      title: '开源致谢',
      iconBgColor: const Color(0xFFFFAF5F).withValues(alpha: 0.1),
      onTap: () => context.push(AppRoutes.settingOpenSource),
    ),
    MineMenuEntry(
      icon: 'assets/images/mine/setting.svg',
      title: '检查更新',
      iconBgColor: const Color(0xFFFF9650).withValues(alpha: 0.1),
      onTap: () => context.push(AppRoutes.settingUpdate),
    ),
    MineMenuEntry(
      icon: 'assets/images/common/settings.svg',
      title: '数据库可视化',
      iconBgColor: const Color(0xFFFF7D45).withValues(alpha: 0.1),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DriftDbViewer(getIt<AppStore>().localDatabase),
        ),
      ),
    ),
  ];
}

class MineMenuRow extends StatelessWidget {
  final MineMenuEntry entry;

  const MineMenuRow({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: entry.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFEBEEF5).withValues(alpha: 0.7),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              offset: const Offset(0, 1),
              blurRadius: 3,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: entry.iconBgColor,
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                entry.icon,
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFFF7D45),
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                entry.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2D3436),
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              child: SvgPicture.asset(
                'assets/images/common/jump_right.svg',
                width: 14,
                height: 14,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFB2BEC3),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MineProfileAvatar extends StatelessWidget {
  final UserInfo? userInfo;
  final double size;

  const MineProfileAvatar({
    super.key,
    required this.userInfo,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            offset: const Offset(0, 8),
            blurRadius: 20,
          ),
        ],
      ),
      child: ClipOval(
        child: BeaverCachedImage(
          fileUrl: userInfo?.avatar,
          type: CacheType.avatar,
          width: size,
          height: size,
        ),
      ),
    );
  }
}

String resolveMineNickname(UserInfo? userInfo) =>
    (userInfo?.nickname.isNotEmpty ?? false) ? userInfo!.nickname : 'Beaver';

String resolveMineUserId(UserInfo? userInfo, UserStoreState state) =>
    (userInfo?.userId.isNotEmpty ?? false)
        ? userInfo!.userId
        : (state.currentUserId.isNotEmpty ? state.currentUserId : '未设置');
