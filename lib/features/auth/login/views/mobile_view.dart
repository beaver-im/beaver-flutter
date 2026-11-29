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

import 'package:beaver/router/routes.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 手机 / 折叠外屏登录视图。
class LoginMobileView extends StatelessWidget {
  final Widget formSection;

  const LoginMobileView({super.key, required this.formSection});

  static const _pageBackground = BoxDecoration(
    color: Color(0xFFF9FAFB),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x1AFF7D45), Color(0x00FFFFFF)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      showBack: false,
      headerBackground: Colors.transparent,
      showWsStatus: false,
      rightIcon: 'assets/images/common/settings.svg',
      onRightClick: () => context.push(AppRoutes.developer),
      fullScreenBackground: const DecoratedBox(decoration: _pageBackground),
      isScrollable: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset(
              'assets/images/logo.png',
              width: 80,
              height: 80,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const Text(
              '欢迎回来',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D3436),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Container(width: 20, height: 2, color: const Color(0xFFFF7D45)),
            const SizedBox(height: 24),
            const Text(
              '登录您的海狸账号，开启社交新体验',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF636E72)),
            ),
            const SizedBox(height: 32),
            formSection,
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
