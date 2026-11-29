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

import 'package:flutter/material.dart';

/// 演示水印：全屏斜向平铺（CustomPainter，避免布局溢出）
class DemoWatermark extends StatelessWidget {
  const DemoWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: CustomPaint(
        painter: _DemoWatermarkPainter(),
        child: SizedBox.expand(),
      ),
    );
  }
}

class _DemoWatermarkPainter extends CustomPainter {
  const _DemoWatermarkPainter();

  static const _lines = <String>[
    '海狸开源IM演示',
    '热爱祖国 · 仅供交流学习',
    '不得从事任何违法活动',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final side = math.sqrt(size.width * size.width + size.height * size.height);
    const tileW = 220.0;
    const tileH = 110.0;
    final cols = (side / tileW).ceil() + 1;
    final rows = (side / tileH).ceil() + 1;

    final titleStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: const Color(0xFF2D3436).withValues(alpha: 0.11),
      height: 1.2,
    );
    final subStyle = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: const Color(0xFF636E72).withValues(alpha: 0.11),
      height: 1.2,
    );

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-30 * math.pi / 180);
    canvas.translate(-side / 2, -side / 2);

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final cx = col * tileW + tileW / 2;
        final cy = row * tileH + tileH / 2;
        _paintTile(canvas, Offset(cx, cy), titleStyle, subStyle);
      }
    }

    canvas.restore();
  }

  void _paintTile(
    Canvas canvas,
    Offset center,
    TextStyle titleStyle,
    TextStyle subStyle,
  ) {
    var y = center.dy - 22;
    for (var i = 0; i < _lines.length; i++) {
      final style = i == 0 ? titleStyle : subStyle;
      final painter = TextPainter(
        text: TextSpan(text: _lines[i], style: style),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 210);
      painter.paint(
        canvas,
        Offset(center.dx - painter.width / 2, y),
      );
      y += painter.height + (i == 0 ? 4 : 2);
    }
  }

  @override
  bool shouldRepaint(covariant _DemoWatermarkPainter oldDelegate) => false;
}
