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
import 'package:go_router/go_router.dart';
import 'package:beaver/features/oauth/scan/bloc/bloc.dart';
import 'package:beaver/features/oauth/scan/bloc/event.dart';
import 'package:beaver/features/oauth/scan/bloc/state.dart';
import 'package:beaver/shared/ui/avatar/index.dart';
import 'package:beaver/shared/ui/button/index.dart';
import 'package:beaver/shared/ui/image/image.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/theme/colors.dart';

class OAuthScanConfirmPage extends StatelessWidget {
  final String sceneId;

  const OAuthScanConfirmPage({super.key, required this.sceneId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OAuthScanConfirmBloc()..add(OAuthScanConfirmInitEvent(sceneId)),
      child: OAuthScanConfirmView(sceneId: sceneId),
    );
  }
}

class OAuthScanConfirmView extends StatelessWidget {
  final String sceneId;

  const OAuthScanConfirmView({super.key, required this.sceneId});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OAuthScanConfirmBloc, OAuthScanConfirmState>(
      listener: (context, state) {
        if (state.status == OAuthScanConfirmStatus.success) {
          BeaverToast.show(context, '登录成功');
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        } else if (state.status == OAuthScanConfirmStatus.error && state.errorMessage != null) {
          BeaverToast.show(context, state.errorMessage!);
        } else if (state.status == OAuthScanConfirmStatus.ready && state.errorMessage != null) {
          BeaverToast.show(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        return BeaverLayout(
          title: '登录确认',
          showBack: true,
          showBackground: true,
          isScrollable: false,
          onBack: () => _handleCancel(context),
          child: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, OAuthScanConfirmState state) {
    if (state.status == OAuthScanConfirmStatus.loading ||
        state.status == OAuthScanConfirmStatus.initial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state.status == OAuthScanConfirmStatus.error) {
      return Center(
        child: Text(
          state.errorMessage ?? '二维码无效',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      );
    }

    final submitting = state.status == OAuthScanConfirmStatus.submitting;
    final appName = state.appName.isNotEmpty ? state.appName : '第三方应用';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SizedBox(height: 56),
          _buildAppIcon(state.appIcon),
          SizedBox(height: 24),
          Text(
            appName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textMain,
              height: 1.3,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '网页版登录确认',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: BeaverButton(
              text: submitting ? '登录中...' : '登录',
              loading: submitting,
              disabled: submitting,
              onPressed: submitting
                  ? null
                  : () => context.read<OAuthScanConfirmBloc>().add(
                        const OAuthScanConfirmSubmitEvent(),
                      ),
            ),
          ),
          SizedBox(height: 16),
          TextButton(
            onPressed: submitting ? null : () => _handleCancel(context),
            child: Text(
              '取消登录',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildAppIcon(String icon) {
    final size = 80.0;
    final radius = 16.0;

    if (icon.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BeaverImage(
          url: icon,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    if (icon.isNotEmpty) {
      return BeaverAvatar(
        size: 80,
        avatar: icon,
        borderRadius: radius,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }

  void _handleCancel(BuildContext context) {
    context.read<OAuthScanConfirmBloc>().add(const OAuthScanConfirmCancelEvent());
    if (context.canPop()) {
      context.pop();
    }
  }
}
