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

import 'package:beaver/features/chat/detail/bloc/bloc.dart';
import 'package:beaver/features/chat/detail/bloc/event.dart';
import 'package:beaver/types/business/message.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/store/emoji/emoji.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StickerGrid extends StatelessWidget {
  final String conversationId;

  const StickerGrid({super.key, required this.conversationId});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BlocBuilder<EmojiStore, EmojiStoreState>(
            builder: (context, state) {
              final favorites = state.favoriteEmojis;
              if (favorites.isEmpty) {
                return _buildEmptyState();
              }

              return GridView.builder(
                padding: EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final sticker = favorites[index];
                  return GestureDetector(
                    onTap: () {
                      final bloc = context.read<ChatBloc>();
                      bloc.add(SendMessageEvent(
                        MessageContentModel(
                          type: MessageType.emoji,
                          emojiMsg: EmojiMsg(
                            fileUrl: sticker.fileKey,
                            emojiId: sticker.emojiId,
                            packageId: sticker.packageId ?? '',
                            width: sticker.width ?? 120,
                            height: sticker.height ?? 120,
                          ),
                        ),
                        conversationId: conversationId,
                      ));
                      bloc.add(const DismissComposerEvent());
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F2F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.all(8),
                      child: BeaverCachedImage(
                        fileUrl: sticker.fileKey,
                        fit: BoxFit.contain,
                        placeholder: const Icon(Icons.image, color: Colors.grey),
                        enableFullscreen: false,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_border, size: 48, color: Colors.grey[300]),
          SizedBox(height: 12),
          Text(
            '暂无收藏表情',
            style: TextStyle(color: Colors.grey[400], fontSize: 13),
          ),
        ],
      ),
    );
  }
}
