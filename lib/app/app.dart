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
import 'package:flutter/services.dart' show DeviceOrientation, SystemChrome;
import 'package:beaver/router/router.dart';
import 'package:beaver/theme/colors.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:beaver/store/user/user.dart';
import 'package:beaver/store/contact/contact.dart';
import 'package:beaver/store/chat/chat.dart';
import 'package:beaver/store/friend/friend.dart';
import 'package:beaver/store/friend/friend_verify.dart';
import 'package:beaver/store/group/group.dart';
import 'package:beaver/store/circle/circle.dart';
import 'package:beaver/store/group/group_member.dart';
import 'package:beaver/store/group/group_join_request.dart';
import 'package:beaver/store/notification/notification.dart';
import 'package:beaver/store/message/message.dart';
import 'package:beaver/store/emoji/emoji.dart';
import 'package:beaver/store/update/update.dart';
import 'package:beaver/store/ws/ws.dart';
import 'package:beaver/store/call/call.dart';
import 'package:beaver/store/call/call_list.dart';
import 'package:beaver/store/ai/ai.dart';
import 'package:beaver/store/app/app.dart';
import 'package:beaver/store/workspace/workspace.dart';
import 'package:beaver/features/setting/update/update_listener.dart';
import 'package:beaver/shared/ui/adaptive/layout_spec.dart';
import 'package:beaver/shared/ui/watermark/demo_watermark.dart';
import 'package:beaver/di/injection.dart';

import 'package:beaver/common/websocket/ws_connection_manager.dart';
import 'package:beaver/core/datasync/manager.dart';

class BeaverApp extends StatefulWidget {
  const BeaverApp({super.key});

  @override
  State<BeaverApp> createState() => _BeaverAppState();
}

class _BeaverAppState extends State<BeaverApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // 1. 尝试唤醒 WS 连接
      getIt<WsConnectionManager>().onAppResume();
      // 2. 触发后台增量同步
      // 对标大厂策略：采用后台静默同步，避免阻塞用户 UI 体验
      syncManager.autoSync(isBackground: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // 核心 App 状态，强制触发 initApp (对标 desktop.initApp)
        BlocProvider<AppStore>(
          lazy: false,
          create: (_) => getIt<AppStore>()..initApp(),
        ),
        BlocProvider<WorkspaceNavStore>(
          create: (_) => getIt<WorkspaceNavStore>(),
        ),
        // 分模块 Store (单例共享)
        BlocProvider<UserStore>(create: (_) => getIt<UserStore>()),
        BlocProvider<ContactStore>(create: (_) => getIt<ContactStore>()),
        BlocProvider<ChatStore>(create: (_) => getIt<ChatStore>()),
        BlocProvider<FriendStore>(create: (_) => getIt<FriendStore>()),
        BlocProvider<FriendVerifyStore>(
          create: (_) => getIt<FriendVerifyStore>(),
        ),
        BlocProvider<GroupStore>(create: (_) => getIt<GroupStore>()),
        BlocProvider<CircleStore>(create: (_) => getIt<CircleStore>()),
        BlocProvider<GroupMemberStore>(
          create: (_) => getIt<GroupMemberStore>(),
        ),
        BlocProvider<GroupJoinRequestStore>(
          create: (_) => getIt<GroupJoinRequestStore>(),
        ),
        BlocProvider<NotificationStore>(
          create: (_) => getIt<NotificationStore>(),
        ),
        BlocProvider<MessageStore>(create: (_) => getIt<MessageStore>()),
        BlocProvider<EmojiStore>(create: (_) => getIt<EmojiStore>()),
        BlocProvider<UpdateStore>(create: (_) => getIt<UpdateStore>()),
        BlocProvider<WsStore>(create: (_) => getIt<WsStore>()),
        BlocProvider<CallStore>(create: (_) => getIt<CallStore>()),
        BlocProvider<CallListStore>(create: (_) => getIt<CallListStore>()),
        BlocProvider<AiStore>(create: (_) => getIt<AiStore>()),
      ],
      child: MaterialApp.router(
        title: '海狸',
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter,
        builder: (context, child) => _OrientationGuard(
          child: UpdateListener(
            child: Stack(
              fit: StackFit.expand,
              children: [
                child ?? const SizedBox.shrink(),
                const DemoWatermark(),
              ],
            ),
          ),
        ),
        theme: ThemeData(
          useMaterial3: true,
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// 按 Window Size Class 控制屏幕方向：窄屏（手机、折叠外屏）锁竖屏，
/// 宽屏（pad、折叠内屏，最短边 >= 600dp）放开四向。
///
/// 判定口径与 [ShellLayoutSpec] 一致，取 MediaQuery 逻辑尺寸的最短边，
/// 恒等于 Android 的 smallestWidth，不受当前横竖屏影响。例如雷电 pad
/// 无论横竖，shortestSide 都是 617dp，始终判为宽屏。
/// 之前在 main 启动瞬间读 physicalSize/devicePixelRatio 的写法受 dpr 上报
/// 偏差影响会把 pad 误判成手机，故改为在 widget 树内判定。
class _OrientationGuard extends StatefulWidget {
  final Widget child;

  const _OrientationGuard({required this.child});

  @override
  State<_OrientationGuard> createState() => _OrientationGuardState();
}

class _OrientationGuardState extends State<_OrientationGuard> {
  bool? _wasWide;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    final shortestSide = size.width < size.height ? size.width : size.height;
    final isWide = shortestSide >= kCompactBreakpoint;

    if (_wasWide == isWide) return;
    _wasWide = isWide;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SystemChrome.setPreferredOrientations(
        isWide
            ? const [
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : const [DeviceOrientation.portraitUp],
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
