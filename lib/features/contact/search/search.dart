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
import 'package:beaver/features/contact/search/bloc/bloc.dart';
import 'package:beaver/features/contact/search/bloc/event.dart';
import 'package:beaver/features/contact/search/bloc/state.dart';
import 'package:beaver/features/contact/search/data/repositories/repository.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/types/cache.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/shared/ui/toast/index.dart';

class SearchContactPage extends StatefulWidget {
  const SearchContactPage({super.key});

  @override
  State<SearchContactPage> createState() => _SearchContactPageState();
}

class _SearchContactPageState extends State<SearchContactPage> {
  final _searchController = TextEditingController();
  late SearchContactBloc _searchBloc;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final repository = SearchContactRepository();
    _searchBloc = SearchContactBloc(repository);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchBloc.close();
    super.dispose();
  }

  void _handleSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      setState(() => _isSearching = true);
      _searchBloc.add(SearchUserEvent(query));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _searchBloc,
      child: BlocListener<SearchContactBloc, SearchContactState>(
        listener: (context, state) {
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            BeaverToast.show(context, state.errorMessage!);
          }
        },
        child: BeaverLayout(
          title: '添加朋友',
          showBack: true,
          isScrollable: true,
          child: Column(
            children: [
              _buildSearchBar(),
              SizedBox(height: 12),
              _buildSearchContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F6),
                borderRadius: BorderRadius.circular(6),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: const Color(0xFFB2BEC3),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      style: TextStyle(
                        fontSize: 15,
                        color: const Color(0xFF2D3436),
                      ),
                      decoration: InputDecoration(
                        hintText: '账号 / 手机号 / 邮箱',
                        hintStyle: TextStyle(
                          fontSize: 15,
                          color: const Color(0xFFB2BEC3),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onSubmitted: (_) => _handleSearch(),
                      onChanged: (val) {
                        setState(() {}); // 更新清除按钮状态
                        if (val.isEmpty && _isSearching) {
                          setState(() => _isSearching = false);
                        }
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _isSearching = false);
                      },
                      child: Icon(
                        Icons.cancel,
                        color: const Color(0xFFB2BEC3),
                        size: 18,
                      ),
                    ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: _handleSearch,
            child: Text(
              '搜索',
              style: TextStyle(
                fontSize: 15,
                color: const Color(0xFFFF7D45),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchContent() {
    if (_isSearching) {
      return _buildSearchResult();
    }
    return Column(
      children: [
        SizedBox(height: 32),
        _buildMyQrcode(),
      ],
    );
  }

  Widget _buildSearchResult() {
    return BlocBuilder<SearchContactBloc, SearchContactState>(
      builder: (context, state) {
        if (state.status == SearchContactStatus.loading) {
          return Container(
            margin: EdgeInsets.only(top: 40),
            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF7D45)),
            ),
          );
        }

        if (state.status == SearchContactStatus.success && state.user != null) {
          final user = state.user!;
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                BeaverCachedImage(
                  fileUrl: user.avatar,
                  type: CacheType.avatar,
                  width: 50,
                  height: 50,
                  borderRadius: 8,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.nickname,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2D3436),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        '海狸号: ${user.userId}',
                        style: TextStyle(
                          fontSize: 13,
                          color: const Color(0xFFB2BEC3),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    _searchBloc.add(AddFriendEvent(user.userId));
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7D45),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '添加',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state.status == SearchContactStatus.error ||
            (state.status == SearchContactStatus.success &&
                state.user == null)) {
          return Container(
            margin: EdgeInsets.only(top: 40),
            child: Column(
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: const Color(0xFFDFE6E9),
                ),
                SizedBox(height: 16),
                Text(
                  state.errorMessage ?? '未查找到该用户',
                  style: TextStyle(
                    fontSize: 14,
                    color: const Color(0xFFB2BEC3),
                  ),
                ),
              ],
            ),
          );
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildMyQrcode() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.qr_code_2_rounded,
            size: 20,
            color: const Color(0xFF636E72),
          ),
          SizedBox(width: 8),
          Text(
            '我的扫描二维码快速添加',
            style: TextStyle(fontSize: 14, color: const Color(0xFF636E72)),
          ),
          SizedBox(width: 4),
          Icon(
            Icons.keyboard_arrow_right,
            size: 20,
            color: const Color(0xFFB2BEC3),
          ),
        ],
      ),
    );
  }
}
