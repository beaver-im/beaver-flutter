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

import 'package:beaver/features/auth/login/bloc/bloc.dart';
import 'package:beaver/features/auth/login/bloc/state.dart';
import 'package:beaver/router/routes.dart';
import 'package:beaver/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// 登录表单共享组件：供 MobileView 与 PadView 复用，保持输入与状态完全一致。
class LoginFormSection extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool emailTouched;
  final bool passwordTouched;
  final bool isEmailValid;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onPasswordChanged;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  const LoginFormSection({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.emailTouched,
    required this.passwordTouched,
    required this.isEmailValid,
    required this.onEmailChanged,
    required this.onPasswordChanged,
    required this.onTogglePassword,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.watch<LoginBloc>().state.status == LoginStatus.loading;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildInput(
          controller: emailController,
          hint: '邮箱地址',
          onChanged: onEmailChanged,
          errorText: (emailTouched && !isEmailValid) ? '请输入有效邮箱地址' : null,
        ),
        const SizedBox(height: 17),
        _buildInput(
          controller: passwordController,
          hint: '登录密码',
          obscureText: obscurePassword,
          onToggle: onTogglePassword,
          isPassword: true,
          onChanged: onPasswordChanged,
          errorText: (passwordTouched && passwordController.text.isEmpty)
              ? '请输入登录密码'
              : null,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () => context.go(AppRoutes.forgotPassword),
            child: const Text(
              '忘记密码?',
              style: TextStyle(
                color: Color(0xFFFF7D45),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: onSubmit,
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: !isLoading ? AppColors.primaryGradient : null,
              color: !isLoading ? null : Colors.grey[300],
              borderRadius: BorderRadius.circular(14),
              boxShadow: !isLoading
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF7D45).withValues(alpha: 0.2),
                        offset: const Offset(0, 4),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    '登录',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '还没有账号? ',
              style: TextStyle(color: Color(0xFF636E72), fontSize: 14),
            ),
            GestureDetector(
              onTap: () => context.go(AppRoutes.register),
              child: const Text(
                '立即注册',
                style: TextStyle(
                  color: Color(0xFFFF7D45),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggle,
    required ValueChanged<String> onChanged,
    String? errorText,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                offset: const Offset(0, 2),
                blurRadius: 6,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  obscureText: obscureText,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF2D3436),
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: const TextStyle(
                      color: Color(0xFFB2BEC3),
                      fontSize: 15,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              if (isPassword)
                GestureDetector(
                  onTap: onToggle,
                  child: Icon(
                    obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: const Color(0xFFB2BEC3),
                  ),
                ),
            ],
          ),
        ),
        if (errorText != null)
          Positioned(
            bottom: -16,
            left: 16,
            child: Text(
              errorText,
              style: const TextStyle(color: Color(0xFFFF7D45), fontSize: 12),
            ),
          ),
      ],
    );
  }
}
