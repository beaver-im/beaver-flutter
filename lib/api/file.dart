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

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:beaver/common/request/request.dart';
import 'package:beaver/common/config/env.dart';
import 'package:beaver/common/logger/index.dart';
import 'package:beaver/types/api/file.dart';
import 'package:beaver/shared/utils/file/info.dart';

final _logger = Logger('fileApi');

const _tokenSkewMs = 60 * 1000;

String _cachedUploadToken = '';
int _cachedUploadExpireAt = 0;
Future<String>? _uploadTokenInflight;

class _UploadTokenResult {
  final String uploadToken;
  final int expiresIn;

  _UploadTokenResult({required this.uploadToken, required this.expiresIn});

  factory _UploadTokenResult.fromJson(Map<String, dynamic> json) {
    return _UploadTokenResult(
      uploadToken: json['uploadToken']?.toString() ?? '',
      expiresIn: json['expiresIn'] is int ? json['expiresIn'] as int : 0,
    );
  }
}

Future<String> _ensureUploadToken() async {
  final now = DateTime.now().millisecondsSinceEpoch;
  if (_cachedUploadToken.isNotEmpty &&
      now < _cachedUploadExpireAt - _tokenSkewMs) {
    return _cachedUploadToken;
  }
  if (_uploadTokenInflight != null) {
    return _uploadTokenInflight!;
  }

  _uploadTokenInflight = () async {
    final response = await httpClient.post<_UploadTokenResult>(
      '$baseUrl/beaver/api/account/asset/v1/upload_token',
      fromJsonT: (json) =>
          _UploadTokenResult.fromJson(json as Map<String, dynamic>),
    );
    if (!response.isSuccess ||
        response.result == null ||
        response.result!.uploadToken.isEmpty) {
      throw Exception(response.msg.isNotEmpty ? response.msg : '获取上传凭证失败');
    }
    final expiresIn = response.result!.expiresIn > 0
        ? response.result!.expiresIn
        : 600;
    _cachedUploadToken = response.result!.uploadToken;
    _cachedUploadExpireAt = now + expiresIn * 1000;
    return _cachedUploadToken;
  }();

  try {
    return await _uploadTokenInflight!;
  } finally {
    _uploadTokenInflight = null;
  }
}

/// 上传文件总入口 (对标 PC uploadFileApi)
Future<BaseResponse<IFileUploadResult>> uploadFileApi(String filePath) async {
  return uploadLocalApi(filePath);
}

/// 上传到默认存储（经 account 代领 uploadToken，直传 asset file_public）
Future<BaseResponse<IFileUploadResult>> uploadLocalApi(String filePath) async {
  return _uploadWithUploadToken(filePath);
}

/// @deprecated 与 [uploadLocalApi] 相同，存储后端由服务端 StorageType 决定
Future<BaseResponse<IFileUploadResult>> uploadQiniuApi(String filePath) async {
  return _uploadWithUploadToken(filePath);
}

Future<BaseResponse<IFileUploadResult>> _uploadWithUploadToken(
  String filePath,
) async {
  final uploadUrl = '$baseUrl/beaver/api/asset/file_public/v1/upload';

  _logger.info({
    'text': '开始上传文件',
    'data': {'path': filePath, 'url': uploadUrl},
  });

  try {
    final uploadToken = await _ensureUploadToken();
    final fileInfo = await getFileInfo(filePath);

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'fileInfo': jsonEncode(fileInfo.toJson()),
    });

    final response = await httpClient.post<IFileUploadResult>(
      uploadUrl,
      data: formData,
      headers: {'Authorization': 'Bearer $uploadToken'},
      fromJsonT: (json) => IFileUploadResult.fromJson(json as Map<String, dynamic>),
    );

    if (response.isSuccess) {
      final fileUrl = response.result?.fileUrl;
      _logger.info({'text': '文件上传成功', 'data': {'fileUrl': fileUrl}});
    } else {
      _logger.error({
        'text': '文件上传服务返回错误',
        'data': {'code': response.code, 'msg': response.msg},
      });
    }
    return response;
  } catch (e) {
    _logger.error({'text': '文件上传异常', 'data': {'error': e.toString()}});
    return BaseResponse(code: 500, msg: '上传异常: $e');
  }
}