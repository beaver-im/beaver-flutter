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

import 'package:beaver/features/workbench/home/bloc/bloc.dart';
import 'package:beaver/features/workbench/home/bloc/event.dart';
import 'package:beaver/features/workbench/home/bloc/state.dart';
import 'package:beaver/features/workbench/home/data/repositories/repository.dart';
import 'package:beaver/features/workbench/home/views/workbench_views.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/shared/ui/adaptive/adaptive_view.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/types/api/workbench.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class WorkbenchHomePage extends StatefulWidget {
  final bool showBack;

  const WorkbenchHomePage({
    super.key,
    this.showBack = false,
  });

  @override
  State<WorkbenchHomePage> createState() => _WorkbenchHomePageState();
}

class _WorkbenchHomePageState extends State<WorkbenchHomePage> {
  late final WorkbenchHomeBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = WorkbenchHomeBloc(WorkbenchHomeRepository())
      ..add(const LoadWorkbenchHomeEvent());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<void> _refresh() async {
    _bloc.add(const LoadWorkbenchHomeEvent());
    await _bloc.stream.firstWhere(
      (s) => s.status != WorkbenchHomeStatus.loading,
    );
  }

  Future<void> _openApp(IWorkbenchAppItem app) async {
    final entry = app.resolveEntry();
    if (entry.isEmpty) {
      BeaverToast.show(context, '应用入口无效');
      return;
    }

    if (app.appType == 0 || app.entryConfig.type == 0) {
      if (entry == 'moment') {
        context.push(AppRoutes.momentList);
        return;
      }
      BeaverToast.show(context, '未知内部应用：$entry');
      return;
    }

    if (app.openMode == 1) {
      final uri = Uri.tryParse(entry);
      if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
        BeaverToast.show(context, '应用入口地址无效');
        return;
      }
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        BeaverToast.show(context, '无法打开外部浏览器');
      }
      return;
    }

    final route = Uri(
      path: AppRoutes.webview,
      queryParameters: {
        'url': entry,
        'title': app.name,
      },
    );
    if (!mounted) return;
    context.push(route.toString());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<WorkbenchHomeBloc, WorkbenchHomeState>(
        listener: (context, state) {
          if (state.status == WorkbenchHomeStatus.error &&
              state.errorMessage != null) {
            BeaverToast.show(context, state.errorMessage!);
          }
        },
        builder: (context, state) {
          return AdaptiveView(
            mobile: (_) => WorkbenchMobileView(
              state: state,
              showBack: widget.showBack,
              onRefresh: _refresh,
              onOpenApp: _openApp,
            ),
            pad: (_) => WorkbenchPadView(
              state: state,
              showBack: widget.showBack,
              onRefresh: _refresh,
              onOpenApp: _openApp,
            ),
          );
        },
      ),
    );
  }
}
