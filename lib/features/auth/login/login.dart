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

import 'package:beaver/di/injection.dart';
import 'package:beaver/features/auth/login/bloc/bloc.dart';
import 'package:beaver/features/auth/login/bloc/event.dart';
import 'package:beaver/features/auth/login/bloc/state.dart';
import 'package:beaver/features/auth/login/components/login_form_section.dart';
import 'package:beaver/features/auth/login/data/repositories/repository.dart';
import 'package:beaver/features/auth/login/views/mobile_view.dart';
import 'package:beaver/features/auth/login/views/pad_view.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/shared/ui/adaptive/adaptive_view.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/shared/utils/qrcode/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(authRepository: getIt<LoginRepository>()),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController(text: '');
  final _passwordController = TextEditingController(text: '');
  bool _obscurePassword = true;
  bool _emailTouched = false;
  bool _passwordTouched = false;

  bool get _isEmailValid {
    final email = _emailController.text.trim();
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }

  void _handleLogin() {
    setState(() {
      _emailTouched = true;
      _passwordTouched = true;
    });

    if (!_isEmailValid) {
      BeaverToast.show(context, '请输入有效的邮箱地址');
      return;
    }
    if (_passwordController.text.isEmpty) {
      BeaverToast.show(context, '请输入登录密码');
      return;
    }

    final isLoading =
        context.read<LoginBloc>().state.status == LoginStatus.loading;
    if (isLoading) return;

    context.read<LoginBloc>().add(
      LoginSubmitEvent(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) async {
        if (state.status == LoginStatus.success) {
          final pendingScene = await consumePendingOAuthScene();
          if (pendingScene != null &&
              pendingScene.isNotEmpty &&
              context.mounted) {
            context.go(
              '${AppRoutes.oauthScanConfirm}?sceneId=${Uri.encodeComponent(pendingScene)}',
            );
            return;
          }
          final pendingCircle = await consumePendingCircleShare();
          if (pendingCircle != null &&
              pendingCircle.isNotEmpty &&
              context.mounted) {
            context.go(
              '${AppRoutes.circleJoin}?circleId=${Uri.encodeComponent(pendingCircle)}',
            );
            return;
          }
          if (context.mounted) {
            context.go(AppRoutes.root);
          }
        } else if (state.status == LoginStatus.error) {
          BeaverToast.show(context, state.errorMessage ?? '登录失败');
        }
      },
      child: AdaptiveView(
        mobile: (_) => LoginMobileView(formSection: _buildFormSection()),
        pad: (_) => LoginPadView(formSection: _buildFormSection()),
      ),
    );
  }

  Widget _buildFormSection() {
    return LoginFormSection(
      emailController: _emailController,
      passwordController: _passwordController,
      obscurePassword: _obscurePassword,
      emailTouched: _emailTouched,
      passwordTouched: _passwordTouched,
      isEmailValid: _isEmailValid,
      onEmailChanged: (_) => setState(() => _emailTouched = true),
      onPasswordChanged: (_) => setState(() => _passwordTouched = true),
      onTogglePassword: () =>
          setState(() => _obscurePassword = !_obscurePassword),
      onSubmit: _handleLogin,
    );
  }
}
