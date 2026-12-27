/**
 * Copyright (c) 2024-2026 Beaver IM Team
 * SPDX-License-Identifier: Apache-2.0
 * Project: beaver-flutter
 * https://github.com/beaver-im/beaver-flutter
 *
 * 中文：
 * 本文件为海狸 IM（Beaver IM）开源项目源代码。
 * 版权所有 © 2024-2026 Beaver IM Team，基于 Apache-2.0 协议授权。
 * 禁止删除、篡改或替换本文件头部版权与许可声明。
 * 使用与商业授权说明：https://beaver-im.github.io/beaver-docs/community/license.html
 *
 * English:
 * This file is part of the Beaver IM open-source project.
 * Copyright (c) 2024-2026 Beaver IM Team. Licensed under the Apache License, Version 2.0.
 * Do not remove, alter, or replace this copyright and license header.
 * Usage & commercial licensing: https://beaver-im.github.io/beaver-docs/community/license.html
 */

import 'package:beaver/api/file.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/shared/ui/dialog/index.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/types/cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

class CreateCircleDialog extends StatefulWidget {
  final bool submitting;
  final void Function(String name, String? avatarUrl) onConfirm;
  final VoidCallback onCancel;

  const CreateCircleDialog({
    super.key,
    required this.submitting,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  State<CreateCircleDialog> createState() => _CreateCircleDialogState();
}

class _CreateCircleDialogState extends State<CreateCircleDialog> {
  late final TextEditingController _nameController;
  String? _avatarUrl;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    if (widget.submitting || _uploading) return;
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (pickedFile == null) return;
    setState(() => _uploading = true);
    try {
      final res = await uploadFileApi(pickedFile.path);
      if (!mounted) return;
      if (res.code != 0 || res.result == null || res.result!.fileUrl.isEmpty) {
        BeaverToast.show(context, res.msg.isNotEmpty ? res.msg : '头像上传失败');
        return;
      }
      setState(() => _avatarUrl = res.result!.fileUrl);
    } catch (_) {
      if (!mounted) return;
      BeaverToast.show(context, '头像上传失败');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _submit() {
    if (widget.submitting || _uploading) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.onConfirm(name, _avatarUrl);
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _nameController.text.trim().isNotEmpty &&
        !widget.submitting &&
        !_uploading;

    return BeaverDialog(
      title: '创建圈子',
      confirmText: '创建',
      cancelText: '取消',
      maskClosable: !widget.submitting,
      onCancel: widget.onCancel,
      onConfirm: canSubmit ? _submit : () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '圈子头像',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2D3436),
            ),
          ),
          SizedBox(height: 8),
          GestureDetector(
            onTap: _pickAvatar,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFD8DEE6),
                  style: BorderStyle.solid,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _uploading
                  ? const Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _avatarUrl != null
                      ? BeaverCachedImage(
                          fileUrl: _avatarUrl,
                          type: CacheType.avatar,
                          width: 72,
                          height: 72,
                          borderRadius: 12,
                          fit: BoxFit.cover,
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/icons/common/add.svg',
                              width: 16,
                              height: 16,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF636E72),
                                BlendMode.srcIn,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '上传头像',
                              style: TextStyle(
                                fontSize: 11,
                                color: const Color(0xFF636E72),
                              ),
                            ),
                          ],
                        ),
            ),
          ),
          SizedBox(height: 16),
          Text(
            '圈子名称',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2D3436),
            ),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEBEEF5)),
            ),
            child: TextField(
              controller: _nameController,
              maxLength: 32,
              enabled: !widget.submitting,
              style: TextStyle(
                fontSize: 14,
                color: const Color(0xFF2D3436),
              ),
              decoration: const InputDecoration(
                hintText: '例如：前端交流圈',
                hintStyle: TextStyle(color: Color(0xFFB2BEC3)),
                border: InputBorder.none,
                counterText: '',
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (_avatarUrl == null)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '头像可选，创建后可随时修改',
                style: TextStyle(
                  fontSize: 11,
                  color: const Color(0xFFB2BEC3),
                ),
              ),
            ),
          if (widget.submitting)
            Padding(
              padding: EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    '创建中...',
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF636E72),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
