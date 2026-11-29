/**
 * Copyright (c) 2024-2026 Beaver IM Team
 * SPDX-License-Identifier: MIT
 * Project: beaver-flutter
 * https://github.com/wsrh8888/beaver-flutter
 *
 * 中文：
 * 本文件为海狸 IM（Beaver IM）开源项目源代码。
 * 版权所有 © 2024-2026 Beaver IM Team，基于 MIT 协议授权。
 * 禁止删除、篡改或替换本文件头部版权与许可声明。
 * 使用与商业授权说明：https://wsrh8888.github.io/beaver-docs/community/license.html
 *
 * English:
 * This file is part of the Beaver IM open-source project.
 * Copyright (c) 2024-2026 Beaver IM Team. Licensed under the MIT License.
 * Do not remove, alter, or replace this copyright and license header.
 * Usage & commercial licensing: https://wsrh8888.github.io/beaver-docs/community/license.html
 *
 * beaver-flutter-header-v1
 */

import 'package:beaver/features/workbench/home/bloc/bloc.dart';
import 'package:beaver/features/workbench/home/bloc/event.dart';
import 'package:beaver/features/workbench/home/bloc/state.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/types/api/workbench.dart';
import 'package:beaver/types/cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 手机 / 折叠外屏工作台视图：4 列固定网格。
class WorkbenchMobileView extends StatelessWidget {
  final WorkbenchHomeState state;
  final bool showBack;
  final Future<void> Function() onRefresh;
  final ValueChanged<IWorkbenchAppItem> onOpenApp;

  const WorkbenchMobileView({
    super.key,
    required this.state,
    required this.showBack,
    required this.onRefresh,
    required this.onOpenApp,
  });

  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      title: '工作台',
      showBack: showBack,
      isScrollable: false,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: _buildSections(context),
        ),
      ),
    );
  }

  List<Widget> _buildSections(BuildContext context) {
    if (state.status == WorkbenchHomeStatus.loading && state.isEmpty) {
      return const [
        SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.isEmpty) {
      return [
        Container(
          margin: const EdgeInsets.only(top: 40),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              SvgPicture.asset(
                'assets/icons/tabbar/workbench.svg',
                width: 40,
                height: 40,
              ),
              const SizedBox(height: 12),
              const Text(
                '暂无应用',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '管理员在后台配置并上架后，应用会出现在这里',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF636E72),
                ),
              ),
            ],
          ),
        ),
      ];
    }

    final widgets = <Widget>[];
    for (final group in state.groups) {
      if (group.list.isEmpty) continue;
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: 12));
      }
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Text(
            group.categoryName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF636E72),
            ),
          ),
        ),
      );
      widgets.add(
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.88,
          ),
          itemCount: group.list.length,
          itemBuilder: (_, index) => WorkbenchAppTile(
            app: group.list[index],
            onTap: () => onOpenApp(group.list[index]),
          ),
        ),
      );
    }
    return widgets;
  }
}

/// Pad / 折叠屏展开态工作台视图：分组卡片化展示，网格列数随屏幕宽度自动扩展。
class WorkbenchPadView extends StatelessWidget {
  final WorkbenchHomeState state;
  final bool showBack;
  final Future<void> Function() onRefresh;
  final ValueChanged<IWorkbenchAppItem> onOpenApp;

  const WorkbenchPadView({
    super.key,
    required this.state,
    required this.showBack,
    required this.onRefresh,
    required this.onOpenApp,
  });

  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      title: '工作台',
      showBack: showBack,
      isScrollable: false,
      rightSlot: IconButton(
        tooltip: '刷新应用',
        onPressed: () =>
            context.read<WorkbenchHomeBloc>().add(const LoadWorkbenchHomeEvent()),
        icon: const Icon(Icons.refresh, size: 20, color: Color(0xFF636E72)),
      ),
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _buildSections(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSections() {
    if (state.status == WorkbenchHomeStatus.loading && state.isEmpty) {
      return const [
        SizedBox(
          height: 240,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              SvgPicture.asset(
                'assets/icons/tabbar/workbench.svg',
                width: 48,
                height: 48,
              ),
              const SizedBox(height: 14),
              const Text(
                '暂无应用',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '管理员在后台配置并上架后，应用会出现在这里',
                style: TextStyle(fontSize: 13, color: Color(0xFF636E72)),
              ),
            ],
          ),
        ),
      ];
    }

    final cards = <Widget>[];
    for (final group in state.groups) {
      if (group.list.isEmpty) continue;
      if (cards.isNotEmpty) {
        cards.add(const SizedBox(height: 16));
      }
      cards.add(
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                offset: const Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.categoryName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 120,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.92,
                ),
                itemCount: group.list.length,
                itemBuilder: (_, index) => WorkbenchAppTile(
                  app: group.list[index],
                  iconSize: 52,
                  onTap: () => onOpenApp(group.list[index]),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return cards;
  }
}

class WorkbenchAppTile extends StatelessWidget {
  final IWorkbenchAppItem app;
  final VoidCallback onTap;
  final double iconSize;

  const WorkbenchAppTile({
    super.key,
    required this.app,
    required this.onTap,
    this.iconSize = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BeaverCachedImage(
              fileUrl: app.icon,
              type: CacheType.image,
              width: iconSize,
              height: iconSize,
              borderRadius: 12,
            ),
            const SizedBox(height: 6),
            Text(
              app.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.2,
                color: Color(0xFF2D3436),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
