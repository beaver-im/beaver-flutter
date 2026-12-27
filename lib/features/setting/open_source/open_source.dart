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

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:beaver/common/config/config.dart';
import 'package:beaver/shared/ui/layout/layout.dart';

class _RepoItem {
  const _RepoItem({
    required this.name,
    required this.desc,
    required this.url,
  });

  final String name;
  final String desc;
  final String url;
}

/// 开源致谢（署名示范页，对齐桌面端 about / 文档站要求）
class OpenSourcePage extends StatelessWidget {
  const OpenSourcePage({super.key});

  static const _serverRepoUrl = 'https://github.com/beaver-im/beaver-server';
  static const _licenseDocUrl =
      'https://beaver-im.github.io/beaver-docs/community/license.html';
  static const _communityDocUrl =
      'https://beaver-im.github.io/beaver-docs/community/';
  static const _mailUrl = 'mailto:751135385@qq.com';

  /// 对齐官方文档站仓库表（beaver-docs README）
  static const _repos = <_RepoItem>[
    // 核心闭环
    _RepoItem(
      name: 'beaver-server',
      desc: '后端微服务核心仓（完整 IM 闭环）',
      url: 'https://github.com/beaver-im/beaver-server',
    ),
    _RepoItem(
      name: 'beaver-flutter',
      desc: '移动端 Flutter',
      url: 'https://github.com/beaver-im/beaver-flutter',
    ),
    _RepoItem(
      name: 'beaver-desktop',
      desc: '桌面端 Electron',
      url: 'https://github.com/beaver-im/beaver-desktop',
    ),
    // 门户 / SDK / 文档
    _RepoItem(
      name: 'beaver-web-manager',
      desc: '后台管理系统',
      url: 'https://github.com/beaver-im/beaver-web-manager',
    ),
    _RepoItem(
      name: 'beaver-web-open',
      desc: '开放平台门户',
      url: 'https://github.com/beaver-im/beaver-web-open',
    ),
    _RepoItem(
      name: 'beaver-web-oauth',
      desc: 'OAuth 授权登录',
      url: 'https://github.com/beaver-im/beaver-web-oauth',
    ),
    _RepoItem(
      name: 'beaver-sdk',
      desc: 'JS SDK & OpenClaw 插件',
      url: 'https://github.com/beaver-im/beaver-sdk',
    ),
    _RepoItem(
      name: 'beaver-docs',
      desc: '官方文档站',
      url: 'https://github.com/beaver-im/beaver-docs',
    ),
    // 可选服务端增值包
    _RepoItem(
      name: 'beaver-server-ai',
      desc: '服务端增值包 · AI',
      url: 'https://github.com/beaver-im/beaver-server-ai',
    ),
    _RepoItem(
      name: 'beaver-server-backend',
      desc: '服务端增值包 · Backend',
      url: 'https://github.com/beaver-im/beaver-server-backend',
    ),
    _RepoItem(
      name: 'beaver-server-call',
      desc: '服务端增值包 · 音视频通话',
      url: 'https://github.com/beaver-im/beaver-server-call',
    ),
    _RepoItem(
      name: 'beaver-server-observability',
      desc: '服务端增值包 · 可观测性',
      url: 'https://github.com/beaver-im/beaver-server-observability',
    ),
    _RepoItem(
      name: 'beaver-server-online',
      desc: '服务端增值包 · 在线状态',
      url: 'https://github.com/beaver-im/beaver-server-online',
    ),
    _RepoItem(
      name: 'beaver-server-open',
      desc: '服务端增值包 · 开放平台',
      url: 'https://github.com/beaver-im/beaver-server-open',
    ),
    _RepoItem(
      name: 'beaver-server-social',
      desc: '服务端增值包 · 社交',
      url: 'https://github.com/beaver-im/beaver-server-social',
    ),
    // 可选桌面增值包
    _RepoItem(
      name: 'beaver-desktop-ai',
      desc: '桌面端增值包 · AI',
      url: 'https://github.com/beaver-im/beaver-desktop-ai',
    ),
    _RepoItem(
      name: 'beaver-desktop-online',
      desc: '桌面端增值包 · 在线状态',
      url: 'https://github.com/beaver-im/beaver-desktop-online',
    ),
  ];

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BeaverLayout(
      title: '开源致谢',
      showBack: true,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 12, 16, 40),
        child: Column(
          children: [
            _buildHero(),
            SizedBox(height: 16),
            _buildTip(),
            SizedBox(height: 16),
            _buildRepoBlock(),
            SizedBox(height: 16),
            _buildLicenseBlock(),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 28, 20, 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFF7D45).withOpacity(0.12),
            const Color(0xFFFF7D45).withOpacity(0.03),
          ],
        ),
        border: Border.all(
          color: const Color(0xFFFF7D45).withOpacity(0.22),
        ),
      ),
      child: Column(
        children: [
          Image.asset(
            'assets/images/logo.png',
            width: 72,
            height: 72,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 14),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFF7D45).withOpacity(0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '署名示范',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFFF7D45),
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            '本项目使用了开源项目',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF636E72),
            ),
          ),
          SizedBox(height: 8),
          Text(
            '海狸 IM (Beaver IM)',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFFF7D45),
            ),
          ),
          SizedBox(height: 10),
          Text(
            '当前移动端版本 ${AppConfig.version}',
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFFB2BEC3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFFF7D45).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '给二次开发者的说明',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFF7D45),
            ),
          ),
          SizedBox(height: 6),
          Text(
            '上线部署时，请在前端「开源致谢 / 海狸署名」等独立署名页保留与下方同等显著的内容：写明「本项目使用了开源项目 海狸 IM (Beaver IM)」，并列出所用仓库地址。本页即为官方示范，请勿仅把版权藏在代码注释里。',
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFF636E72),
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepoBlock() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBEEF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本项目使用的开源项目',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2D3436),
            ),
          ),
          SizedBox(height: 8),
          Text(
            '以下仓库均属于海狸 IM 开源体系，点击可在浏览器打开：',
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFF636E72),
              height: 1.6,
            ),
          ),
          SizedBox(height: 14),
          ..._repos.map((item) {
            return Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: _buildRepoItem(item),
            );
          }),
          SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '主仓库推荐标注：',
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF636E72),
                ),
              ),
              GestureDetector(
                onTap: () => _openUrl(_serverRepoUrl),
                child: Text(
                  _serverRepoUrl,
                  style: TextStyle(
                    fontSize: 13,
                    color: const Color(0xFFFF7D45),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRepoItem(_RepoItem item) {
    return GestureDetector(
      onTap: () => _openUrl(item.url),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFEBEEF5)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D3436),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    item.desc,
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF636E72),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    item.url,
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFFB2BEC3),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            Text(
              '打开',
              style: TextStyle(
                fontSize: 12,
                color: const Color(0xFFFF7D45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseBlock() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBEEF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '版权与商业授权',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2D3436),
            ),
          ),
          SizedBox(height: 10),
          _buildBullet('开源协议：Apache-2.0（仓库根目录 LICENSE 不得删除）'),
          _buildBullet('闭源自用 / 二次开源：免费，须保留本页类署名'),
          _buildBullet('去署名、闭源交付第三方、对外 SaaS：需采购商业授权'),
          SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildActionButton(
                label: '查看版权与商业授权说明',
                primary: true,
                onTap: () => _openUrl(_licenseDocUrl),
              ),
              _buildActionButton(
                label: '打开文档站社区页',
                primary: false,
                onTap: () => _openUrl(_communityDocUrl),
              ),
            ],
          ),
          SizedBox(height: 16),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '商业授权联系：',
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF636E72),
                ),
              ),
              GestureDetector(
                onTap: () => _openUrl(_mailUrl),
                child: Text(
                  '751135385@qq.com',
                  style: TextStyle(
                    fontSize: 13,
                    color: const Color(0xFFFF7D45),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•  ',
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFF636E72),
              height: 1.8,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: const Color(0xFF636E72),
                height: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required bool primary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: primary ? const Color(0xFFFF7D45) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: primary ? const Color(0xFFFF7D45) : const Color(0xFFEBEEF5),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: primary ? Colors.white : const Color(0xFF2D3436),
          ),
        ),
      ),
    );
  }
}
