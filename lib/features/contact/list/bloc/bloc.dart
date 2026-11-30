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

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:beaver/di/injection.dart';
import 'package:beaver/features/contact/list/bloc/event.dart';
import 'package:beaver/features/contact/list/bloc/state.dart';
import 'package:beaver/features/contact/list/data/repositories/repository.dart';
import 'package:beaver/store/friend/friend.dart';
import 'package:beaver/core/business/friend/friend.dart';
import 'package:beaver/common/logger/index.dart';

final _logger = Logger('contact-list');

class ContactListBloc extends Bloc<ContactListEvent, ContactListState> {
  final ContactListRepository _contactListRepository;
  final FriendStore _friendStore;
  StreamSubscription? _friendSubscription;

  ContactListBloc({
    ContactListRepository? contactListRepository,
    FriendStore? friendStore,
  }) : _contactListRepository =
           contactListRepository ?? ContactListRepository(),
       _friendStore = friendStore ?? getIt<FriendStore>(),
       super(const ContactListState()) {
    on<LoadContactListEvent>(_onLoadContactList);
    on<UpdateCurrentIndexEvent>(_onUpdateCurrentIndex);

    // 监听全局 FriendStore，好友列表变更
    _friendSubscription = _friendStore.stream
        .map((state) => state.friends)
        .distinct()
        .listen((friends) {
          add(const LoadContactListEvent());
        });
  }

  @override
  Future<void> close() {
    _friendSubscription?.cancel();
    return super.close();
  }

  Future<void> _onLoadContactList(
    LoadContactListEvent event,
    Emitter<ContactListState> emit,
  ) async {
    // 遵循规范：从 Global Store 获取已组装好的数据
    final allFriends = _friendStore.state.friends;
    // 「好友」列表只放人。机器人 / 数字伙伴归「机器人」入口，不混进字母分组。
    final contacts = getIt<FriendBusiness>().getHumanFriends(allFriends);
    _logger.info({
      'text': '加载联系人列表',
      'data': {'本地好友数': allFriends.length, '人数': contacts.length},
    });
    final groupedContacts = _contactListRepository.groupContactsByLetter(
      contacts,
    );
    final indexList = _contactListRepository.getIndexList(groupedContacts);

    emit(
      state.copyWith(
        status: ContactListStatus.success,
        contacts: contacts,
        groupedContacts: groupedContacts,
        indexList: indexList,
      ),
    );
    _logger.info({
      'text': '联系人列表加载完成',
      'data': {'好友数': contacts.length},
    });
  }

  void _onUpdateCurrentIndex(
    UpdateCurrentIndexEvent event,
    Emitter<ContactListState> emit,
  ) {
    emit(state.copyWith(currentIndex: event.index));
  }
}
