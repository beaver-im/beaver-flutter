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

import 'package:beaver/common/config/config.dart';
import 'package:beaver/common/config/env.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/theme/colors.dart';
import 'package:flutter/material.dart';

/// 演示用开发者选项：切换环境 / 自定义 API 地址
class DeveloperPage extends StatefulWidget {
  const DeveloperPage({super.key});

  @override
  State<DeveloperPage> createState() => _DeveloperPageState();
}

class _DeveloperPageState extends State<DeveloperPage> {
  late Env _selectedEnv;
  late final TextEditingController _baseUrlController;
  late final TextEditingController _wsUrlController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedEnv = currentEnv;
    _baseUrlController = TextEditingController(text: customBaseUrl ?? '');
    _wsUrlController = TextEditingController(text: customWsUrl ?? '');
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _wsUrlController.dispose();
    super.dispose();
  }

  String get _effectiveBaseUrl {
    final custom = _baseUrlController.text.trim();
    if (custom.isNotEmpty) return custom;
    return envPresets[_selectedEnv]?.baseUrl ?? '';
  }

  String get _effectiveWsUrl {
    final customWs = _wsUrlController.text.trim();
    if (customWs.isNotEmpty) return customWs;
    final customBase = _baseUrlController.text.trim();
    if (customBase.isNotEmpty) return deriveWsUrl(customBase);
    return envPresets[_selectedEnv]?.wsUrl ?? '';
  }

  Future<void> _handleSave() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await saveEnvOverrides(
        env: _selectedEnv,
        baseUrlOverride: _baseUrlController.text,
        wsUrlOverride: _wsUrlController.text,
      );
      if (!mounted) return;
      setState(() {});
      BeaverToast.show(context, '已保存，接口地址已立即生效');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _handleReset() async {
    final fallback = envFromName(AppConfig.env) ?? Env.prod;
    await resetEnvOverrides(fallback: fallback);
    if (!mounted) return;
    setState(() {
      _selectedEnv = currentEnv;
      _baseUrlController.text = '';
      _wsUrlController.text = '';
    });
    BeaverToast.show(context, '已重置为默认配置');
  }

  void _fillPresetUrls() {
    final preset = envPresets[_selectedEnv];
    if (preset == null) return;
    setState(() {
      _baseUrlController.text = '';
      _wsUrlController.text = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      title: '开发者选项',
      showWsStatus: false,
      isScrollable: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('运行环境'),
            const SizedBox(height: 12),
            _buildEnvSelector(),
            const SizedBox(height: 8),
            Text(
              '切换预设会清空自定义地址，使用该环境默认配置',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('自定义 API 地址'),
            const SizedBox(height: 12),
            _buildInput(
              controller: _baseUrlController,
              hint: '例如 http://192.168.1.8:20800',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            _buildSectionTitle('自定义 WebSocket 地址（可选）'),
            const SizedBox(height: 12),
            _buildInput(
              controller: _wsUrlController,
              hint: '留空则根据 API 地址自动推导',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('当前生效'),
            const SizedBox(height: 12),
            _buildPreviewCard(),
            const SizedBox(height: 28),
            _buildPrimaryButton(
              label: _saving ? '保存中...' : '保存',
              onTap: _saving ? null : _handleSave,
            ),
            const SizedBox(height: 12),
            _buildSecondaryButton(label: '重置为默认', onTap: _handleReset),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textMain,
      ),
    );
  }

  Widget _buildEnvSelector() {
    return Row(
      children: Env.values.map((env) {
        final selected = env == _selectedEnv;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: env == Env.prod ? 0 : 8,
            ),
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedEnv = env);
                _fillPresetUrls();
              },
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: selected ? AppColors.primaryGradient : null,
                  color: selected ? null : const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: selected
                      ? null
                      : Border.all(color: const Color(0xFFE8EBED)),
                ),
                child: Text(
                  envToName(env).toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppColors.textMain),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textPlaceholder,
            fontSize: 13,
          ),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildPreviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EBED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _previewRow('环境', envToName(_selectedEnv)),
          const SizedBox(height: 10),
          _previewRow('API', _effectiveBaseUrl),
          const SizedBox(height: 10),
          _previewRow('WS', _effectiveWsUrl),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMain,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          gradient: enabled ? AppColors.primaryGradient : null,
          color: enabled ? null : Colors.grey[300],
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    offset: const Offset(0, 4),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8EBED)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
