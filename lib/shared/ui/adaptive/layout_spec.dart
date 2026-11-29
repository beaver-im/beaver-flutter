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

import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureType;
import 'package:flutter/widgets.dart';

/// 窄屏与宽屏的分界宽度（逻辑像素 dp），对齐 Android smallestWidth 600dp 与
/// Material 3 compact/medium 断点。设备是否为「宽屏」由此唯一判定。
const double kCompactBreakpoint = 600.0;

/// 窗口规格：所有形态（手机 / pad 竖屏 / pad 横屏 / 折叠内屏）共用一套单栏布局。
///
/// 屏幕大小只影响页面内部的排版选择（登录 / 我的 / 工作台的宽屏版式），
/// 主界面始终 100% 铺满窗口。
/// 不再有「列表 + 详情 + 设置」的多栏工作区，所有详情一律全屏入栈。
class ShellLayoutSpec {
  /// 窗口宽度是否小于 600dp（手机、折叠外屏、窄分屏）。
  final bool isCompact;

  /// 窗口是否为宽屏（pad、折叠内屏、宽分屏）。
  final bool isWide;

  /// 宽屏且横向更宽，用于登录 / 个人中心的左右双栏版式。
  final bool isLandscape;

  /// 物理折痕 / 铰链的像素宽度，单栏下作为内容水平避让量。
  final double hingeGap;

  /// 是否存在竖向折痕 / 铰链。
  final bool hasVerticalHinge;

  const ShellLayoutSpec({
    required this.isCompact,
    required this.isWide,
    required this.isLandscape,
    required this.hingeGap,
    required this.hasVerticalHinge,
  });

  /// 根据当前窗口尺寸与系统 DisplayFeature（铰链 / 折痕）解析布局规格。
  factory ShellLayoutSpec.resolve(
    BuildContext context, {
    BoxConstraints? constraints,
  }) {
    final mediaSize = MediaQuery.sizeOf(context);
    final width =
        constraints != null && constraints.hasBoundedWidth
            ? constraints.maxWidth
            : mediaSize.width;
    final height =
        constraints != null && constraints.hasBoundedHeight
            ? constraints.maxHeight
            : mediaSize.height;

    final isCompact = width < kCompactBreakpoint;
    final isWide = !isCompact;
    final isLandscape = isWide && width >= height;

    final features = MediaQuery.maybeDisplayFeaturesOf(context) ??
        const <DisplayFeature>[];
    final hinge = _findVerticalHinge(features, width, height);
    final hingeGap = hinge != null
        ? math.max(1.0, hinge.bounds.width)
        : 0.0;

    return ShellLayoutSpec(
      isCompact: isCompact,
      isWide: isWide,
      isLandscape: isLandscape,
      hingeGap: hingeGap,
      hasVerticalHinge: hinge != null,
    );
  }

  static DisplayFeature? _findVerticalHinge(
    List<DisplayFeature> features,
    double width,
    double height,
  ) {
    for (final feature in features) {
      if (feature.type != DisplayFeatureType.hinge &&
          feature.type != DisplayFeatureType.fold) {
        continue;
      }
      final rect = feature.bounds;
      final isVertical = rect.height > rect.width &&
          rect.height >= height * 0.6 &&
          rect.left > 120 &&
          rect.right < width - 120;
      if (isVertical) return feature;
    }
    return null;
  }
}
