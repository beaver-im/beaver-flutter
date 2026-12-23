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

import 'package:get_it/get_it.dart';
import 'package:beaver/core/business/notification/event.dart';
import 'package:beaver/core/business/notification/inbox.dart';
import 'package:beaver/core/business/notification/read_cursor.dart';

/// 通知业务层依赖配置
void configureNotificationBusinessDependencies(GetIt getIt) {
  // 业务模块
  getIt.registerLazySingleton<NotificationEventBusiness>(() => NotificationEventBusiness());
  getIt.registerLazySingleton<NotificationInboxBusiness>(() => NotificationInboxBusiness());
  getIt.registerLazySingleton<NotificationReadCursorBusiness>(() => NotificationReadCursorBusiness());
}
