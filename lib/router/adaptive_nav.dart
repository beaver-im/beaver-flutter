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

import 'package:beaver/features/ai/chat/components/artifact/sheet.dart';
import 'package:beaver/features/ai/types/chat.dart';
import 'package:beaver/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 导航助手：所有设备形态统一全屏入栈，手机、pad、折叠屏行为完全一致。
/// 页面内部可按宽度换排版（见 AdaptiveView），但页面之间永远是一屏一页。
class AdaptiveNav {
  const AdaptiveNav._();

  static void openChat(BuildContext context, String conversationId) {
    context.push('${AppRoutes.chatDetail}?id=$conversationId');
  }

  static void openCircleFeed(
    BuildContext context, {
    required String circleId,
    required String circleName,
    int memberCount = 0,
    int role = 0,
    String? avatar,
    String? desc,
  }) {
    final uri = Uri(
      path: AppRoutes.circleFeed,
      queryParameters: {
        'circleId': circleId,
        'name': circleName,
        'memberCount': '$memberCount',
        'role': '$role',
        if (avatar != null && avatar.isNotEmpty) 'avatar': avatar,
        if (desc != null && desc.isNotEmpty) 'desc': desc,
      },
    );
    context.push(uri.toString());
  }

  static void openContactDetail(BuildContext context, String userId) {
    context.push('/contact/detail/$userId');
  }

  static void openContactRoute(BuildContext context, String route) {
    context.push(route);
  }

  static void openChatSetting(BuildContext context, String conversationId) {
    final route = conversationId.startsWith('group_')
        ? AppRoutes.groupChatSetting
        : AppRoutes.privateChatSetting;
    context.push('$route?id=$conversationId');
  }

  static Future<void> openAiArtifact(
    BuildContext context,
    AiArtifact artifact,
  ) => showAiArtifactSheet(context, artifact);
}
