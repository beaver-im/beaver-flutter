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

import 'package:beaver/shared/ui/adaptive/layout_spec.dart';
import 'package:flutter/material.dart';

/// 自适应弹窗出口：紧凑屏弹出底部 BottomSheet，大屏/折叠屏展开态自动转为居中限宽 Dialog。
class BeaverAdaptiveModal {
  const BeaverAdaptiveModal._();

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    double maxWidth = 480,
    double maxHeightFactor = 0.82,
    Color backgroundColor = Colors.white,
    bool isScrollControlled = true,
  }) {
    final spec = ShellLayoutSpec.resolve(context);
    if (spec.isCompact) {
      return showModalBottomSheet<T>(
        context: context,
        isScrollControlled: isScrollControlled,
        backgroundColor: backgroundColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: builder,
      );
    }

    final screenHeight = MediaQuery.sizeOf(context).height;
    return showDialog<T>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: screenHeight * maxHeightFactor,
          ),
          child: builder(dialogContext),
        ),
      ),
    );
  }
}
