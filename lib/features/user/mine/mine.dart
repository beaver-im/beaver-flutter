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

import 'package:beaver/features/user/mine/bloc/bloc.dart';
import 'package:beaver/features/user/mine/bloc/state.dart';
import 'package:beaver/features/user/mine/views/mobile_view.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/store/contact/contact.dart';
import 'package:beaver/store/user/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key});

  @override
  State<MinePage> createState() => _MinePageState();
}

class _MinePageState extends State<MinePage> {
  late final MineBloc _mineBloc;

  @override
  void initState() {
    super.initState();
    _mineBloc = MineBloc();
  }

  @override
  void dispose() {
    _mineBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _mineBloc,
      child: BlocBuilder<UserStore, UserStoreState>(
        builder: (context, userStoreState) {
          final userInfo = context
              .watch<ContactStore>()
              .getContact(userStoreState.currentUserId);

          return BlocConsumer<MineBloc, MineState>(
            listener: (context, state) {
              if (state.status == MineStatus.error) {
                BeaverToast.show(context, state.errorMessage ?? '发生错误');
              }
            },
            builder: (context, state) {
              return MineMobileView(
                userStoreState: userStoreState,
                userInfo: userInfo,
              );
            },
          );
        },
      ),
    );
  }
}
