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
import 'package:flutter/widgets.dart';

/// 视图分发器：只有单栏与多栏两类。
/// 单栏（手机、折叠外屏、pad 竖屏）走 [mobile]，多栏（折叠内屏、pad 横屏）走 [pad]。
///
/// 默认按组件自身的可用宽度判断，而非整个窗口 —— 这样嵌进 master/detail
/// 面板时能正确按面板宽度选视图。只有整页场景才需要把 [useWindowSize] 设为 true。
class AdaptiveView extends StatelessWidget {
  final WidgetBuilder mobile;
  final WidgetBuilder pad;
  final bool useWindowSize;

  const AdaptiveView({
    super.key,
    required this.mobile,
    required this.pad,
    this.useWindowSize = false,
  });

  @override
  Widget build(BuildContext context) {
    if (useWindowSize) {
      final spec = ShellLayoutSpec.resolve(context);
      return (spec.isCompact ? mobile : pad)(context);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final spec = ShellLayoutSpec.resolve(context, constraints: constraints);
        return (spec.isCompact ? mobile : pad)(context);
      },
    );
  }
}
