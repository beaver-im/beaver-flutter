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
import 'package:beaver/shared/ui/adaptive/layout_spec.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Pad / 折叠屏展开态登录视图：横屏采用左右品牌展示+登录卡，竖屏采用居中卡片。
class LoginPadView extends StatelessWidget {
  final Widget formSection;

  const LoginPadView({super.key, required this.formSection});

  static const _pageBackground = BoxDecoration(
    color: Color(0xFFF5F6F8),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x1AFF7D45), Color(0xFFF5F6F8)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final spec = ShellLayoutSpec.resolve(context);
    final isWide = spec.isLandscape;

    return BeaverLayout(
      showHeader: true,
      showBack: false,
      headerBackground: Colors.transparent,
      showWsStatus: false,
      rightIcon: 'assets/images/common/settings.svg',
      onRightClick: () => context.push(AppRoutes.developer),
      fullScreenBackground: const DecoratedBox(decoration: _pageBackground),
      isScrollable: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 840 : 460),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    offset: const Offset(0, 14),
                    blurRadius: 36,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: isWide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 5, child: _buildBrandBanner()),
                          Expanded(
                            flex: 6,
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '账号登录',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2D3436),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    '多端消息实时同步，随时随地高效沟通',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF636E72),
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  formSection,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(36),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            width: 72,
                            height: 72,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            '欢迎回到海狸 IM',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2D3436),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '登录您的海狸账号，开启社交新体验',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF636E72),
                            ),
                          ),
                          const SizedBox(height: 28),
                          formSection,
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandBanner() {
    return Container(
      padding: const EdgeInsets.all(36),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF7D45), Color(0xFFE86835)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Image.asset(
              'assets/images/logo.png',
              width: 52,
              height: 52,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            '海狸 IM',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '开源即时通讯与多端协同空间',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          _featureBullet('实时私聊 / 群聊 / 圈子协同'),
          const SizedBox(height: 8),
          _featureBullet('平板横竖屏 & 折叠屏自适应'),
          const SizedBox(height: 8),
          _featureBullet('内置 AI 助手与云端联动'),
        ],
      ),
    );
  }

  Widget _featureBullet(String text) {
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 16,
          color: Colors.white.withValues(alpha: 0.9),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}
