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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:beaver/features/group/config/bloc/bloc.dart';
import 'package:beaver/features/group/config/bloc/event.dart';
import 'package:beaver/features/group/config/bloc/state.dart';
import 'package:beaver/features/group/config/data/repositories/repository.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/types/cache.dart';
import 'package:beaver/shared/ui/toast/index.dart';

class GroupConfigPage extends StatefulWidget {
  const GroupConfigPage({super.key});

  @override
  State<GroupConfigPage> createState() => _GroupConfigPageState();
}

class _GroupConfigPageState extends State<GroupConfigPage> {
  late GroupConfigBloc _groupConfigBloc;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _groupConfigBloc = GroupConfigBloc(GroupConfigRepository());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _groupConfigBloc.add(LoadGroupInfoEvent('123'));
    });
  }

  @override
  void dispose() {
    _groupConfigBloc.close();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _groupConfigBloc,
      child: BlocConsumer<GroupConfigBloc, GroupConfigState>(
        listener: (context, state) {
          if (state.status == GroupConfigStatus.error) {
            BeaverToast.show(context, state.errorMessage ?? '发生错误');
          } else if (state.status == GroupConfigStatus.success && state.errorMessage != null) {
            BeaverToast.show(context, state.errorMessage!);
            if (state.errorMessage == '已退出群聊') {
              Future.delayed(const Duration(seconds: 1), () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              });
            }
          }
          _nameController.text = state.groupName;
        },
        builder: (context, state) {
          final groupInfo = state.groupInfo;
          final displayMembers = state.groupMembers.take(9).toList();

          return Stack(
            children: [
              BeaverLayout(
                title: '群聊详情',
                showBack: true,
                isScrollable: true,
                child: Container(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      if (groupInfo != null)
                        Container(
                          margin: EdgeInsets.only(bottom: 24),
                          child: Row(
                            children: [
                              BeaverCachedImage(
                                fileUrl: groupInfo.fileName,
                                type: CacheType.avatar,
                                width: 64,
                                height: 64,
                                borderRadius: 32,
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      groupInfo.title,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF2D3436),
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      '${groupInfo.memberCount}人',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: const Color(0xFFB2BEC3),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      Container(
                        margin: EdgeInsets.only(bottom: 24),
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              offset: Offset(0, 4),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.group, size: 20, color: const Color(0xFFFF7D45)),
                                    SizedBox(width: 8),
                                    Text(
                                      '群成员',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF2D3436)),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${state.groupMembers.length}人',
                                  style: TextStyle(fontSize: 14, color: const Color(0xFFFF7D45)),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 5,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1,
                              ),
                              itemCount: displayMembers.length + (state.isAdmin ? 2 : 0),
                              itemBuilder: (context, index) {
                                if (index < displayMembers.length) {
                                  return _buildMemberItem(displayMembers[index]);
                                } else if (index == displayMembers.length && state.isAdmin) {
                                  return _buildActionButton(Icons.add, '添加', const Color(0xFF4CAF50), const Color(0xFFE8F5E8));
                                } else {
                                  return _buildActionButton(Icons.remove, '移除', const Color(0xFFF44336), const Color(0xFFF5E8E8));
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      _buildMenuItem('群聊名称', state.groupName, onTap: () => _groupConfigBloc.add(OpenNameModalEvent())),
                      SizedBox(height: 48),
                      GestureDetector(
                        onTap: () => _groupConfigBloc.add(ExitGroupEvent()),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(color: const Color(0xFFF44336), borderRadius: BorderRadius.circular(24)),
                          alignment: Alignment.center,
                          child: Text('退出群聊', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (state.showNameModal) _buildNameEditModal(state.groupName),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuItem(String title, String value, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(fontSize: 16, color: const Color(0xFF2D3436))),
            Row(
              children: [
                Text(value, style: TextStyle(fontSize: 14, color: const Color(0xFF636E72))),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, size: 16, color: const Color(0xFFB2BEC3)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberItem(member) {
    return Column(
      children: [
        BeaverCachedImage(
          fileUrl: member.fileName,
          type: CacheType.avatar,
          width: 48,
          height: 48,
          borderRadius: 24,
        ),
        SizedBox(height: 4),
        Text(member.nickname, style: TextStyle(fontSize: 10, color: const Color(0xFF2D3436)), maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color iconColor, Color bgColor) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(24)),
          alignment: Alignment.center,
          child: Icon(icon, size: 24, color: iconColor),
        ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: const Color(0xFF2D3436))),
      ],
    );
  }

  Widget _buildNameEditModal(String currentName) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      alignment: Alignment.center,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 40),
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('修改群名称', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF2D3436))),
            SizedBox(height: 24),
            TextField(
              controller: _nameController,
              maxLength: 20,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                hintText: '请输入群名称',
              ),
            ),
            SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: TextButton(onPressed: () => _groupConfigBloc.add(CloseNameModalEvent()), child: const Text('取消'))),
                Expanded(child: ElevatedButton(onPressed: () => _groupConfigBloc.add(SaveGroupNameEvent()), child: const Text('确定'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
