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

import 'package:beaver/store/workspace/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 主界面底栏导航状态：只记录当前 Tab。
/// 单栏全屏方案下，详情、设置等一律走 go_router 入栈，不在这里维护。
class WorkspaceNavStore extends Cubit<WorkspaceNavState> {
  WorkspaceNavStore() : super(const WorkspaceNavState());

  void selectTab(HomeTab tab) {
    if (state.currentTab == tab) return;
    emit(WorkspaceNavState(currentTab: tab));
  }

  void selectTabIndex(int index) {
    final safeIndex = index.clamp(0, HomeTab.values.length - 1);
    selectTab(HomeTab.values[safeIndex]);
  }
}
