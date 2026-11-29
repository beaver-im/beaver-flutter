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

import 'package:equatable/equatable.dart';

/// 主界面底栏 Tab：消息 / 通讯录 / AI / 工作台 / 我的。
/// 所有设备形态共用同一份状态，详情走全屏路由、不在这里存。
enum HomeTab {
  chat(0),
  contact(1),
  ai(2),
  workbench(3),
  mine(4);

  const HomeTab(this.tabIndex);
  final int tabIndex;
}

class WorkspaceNavState extends Equatable {
  final HomeTab currentTab;

  const WorkspaceNavState({this.currentTab = HomeTab.chat});

  @override
  List<Object?> get props => [currentTab];
}
