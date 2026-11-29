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

import 'package:beaver/features/user/mine/components/mine_shared.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/store/user/user.dart';
import 'package:beaver/types/business/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

/// 手机 / 折叠外屏个人中心视图。
class MineMobileView extends StatelessWidget {
  final UserStoreState userStoreState;
  final UserInfo? userInfo;

  const MineMobileView({
    super.key,
    required this.userStoreState,
    required this.userInfo,
  });

  static const _pageBackground = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment(0.42, -0.91),
      end: Alignment(-0.42, 0.91),
      colors: [Color(0xFFFF7D45), Color(0xFFE86835)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final entries = buildMineMenuEntries(context);
    return BeaverLayout(
      showHeader: false,
      headerBackground: Colors.transparent,
      statusBarIconLight: true,
      showWsStatus: false,
      fullScreenBackground: const DecoratedBox(decoration: _pageBackground),
      isScrollable: false,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: ColoredBox(color: Color(0xFFF9FAFB)),
          ),
          SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildHeader(context),
                _buildContent(context, entries),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final statusBarHeight = MediaQuery.paddingOf(context).top;
    final nickname = resolveMineNickname(userInfo);
    final userId = resolveMineUserId(userInfo, userStoreState);

    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: statusBarHeight + 24,
            left: 16,
            right: 16,
            bottom: 80,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(0.42, -0.91),
              end: Alignment(-0.42, 0.91),
              colors: [Color(0xFFFF7D45), Color(0xFFE86835)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => context.push(AppRoutes.qrcode),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          offset: const Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      'assets/images/common/qrcode.svg',
                      width: 18,
                      height: 18,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => context.push(AppRoutes.profile),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  children: [
                    MineProfileAvatar(userInfo: userInfo, size: 80),
                    const SizedBox(height: 14),
                    Text(
                      nickname,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: $userId',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: statusBarHeight + 20,
          right: 20,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.4, -0.4),
                colors: [
                  Colors.white.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
                stops: const [0.3, 0.6],
              ),
            ),
          ),
        ),
        Positioned(
          top: statusBarHeight + 80,
          left: 10,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.4, -0.4),
                colors: [
                  Colors.white.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
                stops: const [0.3, 0.6],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(32),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, List<MineMenuEntry> entries) {
    final statusBarHeight = MediaQuery.paddingOf(context).top;
    return Container(
      margin: EdgeInsets.only(top: statusBarHeight + 229),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: 56 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              offset: const Offset(0, 8),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 2, bottom: 14),
              child: Text(
                '设置',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
            ),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              MineMenuRow(entry: entries[i]),
            ],
          ],
        ),
      ),
    );
  }
}
