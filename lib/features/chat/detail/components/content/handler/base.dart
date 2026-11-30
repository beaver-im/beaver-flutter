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

import 'package:beaver/core/business/chat/message.dart';
import 'package:beaver/di/injection.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/types/business/message.dart';
import 'package:flutter/material.dart';

class MessageAction {
  final String id;
  final String label;
  final IconData icon;
  final bool isDestructive;

  MessageAction({
    required this.id,
    required this.label,
    required this.icon,
    this.isDestructive = false,
  });
}

abstract class BaseMessageHandler {
  static final copyAction = MessageAction(
    id: 'copy',
    label: '复制',
    icon: Icons.content_copy,
  );
  static final replyAction = MessageAction(
    id: 'reply',
    label: '回复',
    icon: Icons.reply,
  );
  static final forwardAction = MessageAction(
    id: 'forward',
    label: '转发',
    icon: Icons.forward,
  );
  static final multiSelectAction = MessageAction(
    id: 'multiSelect',
    label: '多选',
    icon: Icons.checklist,
  );
  static final recallAction = MessageAction(
    id: 'recall',
    label: '撤回',
    icon: Icons.undo,
  );
  static final deleteAction = MessageAction(
    id: 'delete',
    label: '删除',
    icon: Icons.delete_outline,
    isDestructive: true,
  );
  static final favoriteAction = MessageAction(
    id: 'favorite',
    label: '收藏',
    icon: Icons.favorite_border,
  );
  static final saveToEmojiAction = MessageAction(
    id: 'saveToEmoji',
    label: '存到表情',
    icon: Icons.add_reaction_outlined,
  );

  /// 处理命令 (如：复制, 转发, 撤回, 删除)
  Future<void> handleCommand(BuildContext context, String commandId, MessageModel message);

  /// 获取支持的命令列表
  List<String> getSupportedCommands();

  /// 获取菜单项列表
  List<MessageAction> getMenuItems(MessageModel message) {
    return [];
  }

  /// 撤回消息
  Future<void> recallMessage(BuildContext context, MessageModel message) async {
    if (!message.isSent) {
      return;
    }

    final elapsed = DateTime.now().difference(message.createdAt);
    if (elapsed.inMinutes >= 3) {
      BeaverToast.show(context, '超过3分钟，无法撤回', type: ToastType.error);
      return;
    }

    final err = await getIt<MessageBusiness>().recallMessage(
      message.id,
      message.conversationId,
    );
    if (err != null && context.mounted) {
      BeaverToast.show(context, err, type: ToastType.error);
    }
  }

  /// 删除消息（仅对自己生效）
  Future<void> deleteMessage(BuildContext context, MessageModel message) async {
    final err = await getIt<MessageBusiness>().deleteMessage(
      message.id,
      message.conversationId,
    );
    if (err != null && context.mounted) {
      BeaverToast.show(context, err, type: ToastType.error);
    }
  }
}
