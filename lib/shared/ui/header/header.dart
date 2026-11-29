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
import 'package:go_router/go_router.dart';

enum HeaderMode { fixed, static, transparent }

class BeaverHeader extends StatelessWidget implements PreferredSizeWidget {
  final HeaderMode mode;
  final String? title;
  final Widget? titleWidget;
  final Color? titleColor;
  final String leftIcon;
  final Color? backButtonColor;
  final String? rightIcon;
  final bool showBack;
  final Color background;
  final VoidCallback? onBack;
  final VoidCallback? onRightClick;
  final Widget? leftSlot;
  final Widget? rightSlot;
  final bool includeStatusBar;

  const BeaverHeader({
    super.key,
    this.mode = HeaderMode.static,
    this.title,
    this.titleWidget,
    this.titleColor = const Color(0xFF333333), // Standard text color
    this.leftIcon =
        'assets/images/common/arrow-back.svg', // Final asset path from rule
    this.backButtonColor = const Color(0xFF333333), // Ensure visible by default
    this.rightIcon,
    this.showBack = true,
    this.background = Colors.transparent,
    this.onBack,
    this.onRightClick,
    this.leftSlot,
    this.rightSlot,
    this.includeStatusBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (includeStatusBar)
            SizedBox(height: MediaQuery.paddingOf(context).top),
          // Header 内容 (44px)
          Container(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Stack(
              children: [
                // 1. 标题层 (居中，且不响应点击，防止遮挡按钮)
                if (titleWidget != null)
                  IgnorePointer(
                    child: Center(child: titleWidget),
                  )
                else if (title != null)
                  IgnorePointer(
                    child: Center(
                      child: Text(
                        title!,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: titleColor ?? const Color(0xFF333333),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                // 2. 交互层 (左右按钮)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [_buildLeft(context), _buildRight(context)],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeft(BuildContext context) {
    if (leftSlot != null) return leftSlot!;
    if (showBack) {
      return _HeaderButton(
        onTap: onBack ?? () => context.pop(),
        child: SvgPicture.asset(
          leftIcon,
          width: 20, // Match 40rpx / 2 = 20px
          height: 20,
          fit: BoxFit.contain,
          colorFilter: ColorFilter.mode(
            backButtonColor ?? const Color(0xFF333333),
            BlendMode.srcIn,
          ),
        ),
      );
    }
    return SizedBox(width: 44, height: 44); // Match uniapp placeholder
  }

  Widget _buildRight(BuildContext context) {
    if (rightSlot != null) return rightSlot!;
    if (rightIcon != null) {
      return _HeaderButton(
        onTap: onRightClick,
        child: SvgPicture.asset(
          rightIcon!,
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
      );
    }
    return SizedBox(width: 44, height: 44);
  }

  @override
  Size get preferredSize => const Size.fromHeight(44);
}

// Micro-animation component matching uniapp &:active
class _HeaderButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _HeaderButton({required this.child, this.onTap});

  @override
  State<_HeaderButton> createState() => _HeaderButtonState();
}

class _HeaderButtonState extends State<_HeaderButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 44, // Sufficient hit area
        height: 44,
        alignment: Alignment.center,
        transform: _isPressed
            ? (Matrix4.identity()..scale(0.95))
            : Matrix4.identity(),
        child: Opacity(opacity: _isPressed ? 0.8 : 1.0, child: widget.child),
      ),
    );
  }
}
