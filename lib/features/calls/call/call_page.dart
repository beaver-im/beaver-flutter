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

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:beaver/features/calls/call/bloc/bloc.dart';
import 'package:beaver/features/calls/call/bloc/event.dart';
import 'package:beaver/features/calls/call/bloc/state.dart';
import 'package:beaver/types/call.dart';
import 'package:beaver/features/calls/core/pip_service.dart';
import 'package:beaver/shared/ui/cache/image.dart';
import 'package:beaver/types/cache.dart';
import 'package:beaver/shared/ui/layout/layout.dart';
import 'package:beaver/shared/ui/toast/index.dart';
import 'package:beaver/features/common/select_friend/open_select_friend.dart';

class CallPage extends StatefulWidget {
  final String conversationId;
  final String roomToken;
  final String liveKitUrl;
  final CallType callType;
  final bool isGroup;

  const CallPage({
    super.key,
    required this.conversationId,
    required this.roomToken,
    required this.liveKitUrl,
    required this.callType,
    required this.isGroup,
  });

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  late CallPageBloc _callPageBloc;
  late PiPService _pipService;
  bool _isLocalVideoFullScreen = false;
  bool _isInPiPMode = false;
  int _callDuration = 0;
  bool _isDurationRunning = false;

  @override
  void initState() {
    super.initState();
    _callPageBloc = CallPageBloc();
    _pipService = PiPService();
    _pipService.initialize();
    _pipService.setPiPStateListener((isInPiP) {
      if (mounted) {
        setState(() {
          _isInPiPMode = isInPiP;
        });
      }
    });
    _callPageBloc.add(
      InitializeCallEvent(
        widget.conversationId,
        widget.roomToken,
        widget.liveKitUrl,
        widget.callType,
        isGroup: widget.isGroup,
      ),
    );
    _startCallDuration();
  }

  @override
  void dispose() {
    _callPageBloc.close();
    _isDurationRunning = false;
    if (_isInPiPMode) {
      _pipService.exitPiPMode();
    }
    super.dispose();
  }

  void _startCallDuration() {
    _isDurationRunning = true;
    _tick();
  }

  void _tick() {
    if (!_isDurationRunning || !mounted) return;
    Future.delayed(const Duration(seconds: 1), () {
      if (_isDurationRunning && mounted) {
        setState(() {
          _callDuration++;
        });
        _tick();
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _handleEndCall() {
    _isDurationRunning = false;
    _callPageBloc.add(const EndCallEvent());
  }

  void _handleToggleMute() {
    _callPageBloc.add(const ToggleMuteEvent());
  }

  void _handleToggleCamera() {
    _callPageBloc.add(const ToggleCameraEvent());
  }

  void _handleToggleSpeaker() {
    _callPageBloc.add(const ToggleSpeakerEvent());
  }

  void _handleSwitchVideoView() {
    setState(() {
      _isLocalVideoFullScreen = !_isLocalVideoFullScreen;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _callPageBloc,
      child: BlocConsumer<CallPageBloc, CallPageState>(
        listener: (context, state) {
          if (state.status == CallStatus.error) {
            BeaverToast.show(context, state.errorMessage ?? '发生错误');
          } else if (state.status == CallStatus.ended) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          if (_isInPiPMode) {
            return _buildPiPView(state);
          }

          return PopScope(
            canPop: true,
            child: BeaverLayout(
              showHeader: false,
              showBackground: false,
              isScrollable: false,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: const Color(0xFF000000),
                child: state.isGroup
                    ? _buildGroupCallView(state)
                    : _buildPrivateCallView(state),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPrivateCallView(CallPageState state) {
    if (state.callType == CallType.video) {
      return _buildPrivateVideoView(state);
    }
    return _buildPrivateAudioView(state);
  }

  Widget _buildGroupCallView(CallPageState state) {
    if (state.callType == CallType.video) {
      return _buildGroupVideoView(state);
    }
    return _buildGroupAudioView(state);
  }

  Widget _buildPrivateAudioView(CallPageState state) {
    final participants = state.participants;
    final remoteParticipants = participants
        .where(
          (p) => p.userId != (_callPageBloc.localParticipant?.userId ?? 'me'),
        )
        .toList();
    final otherParticipant = remoteParticipants.isNotEmpty
        ? remoteParticipants[0]
        : const CallParticipant(userId: '', name: '未知');

    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              image: otherParticipant.avatarUrl != null
                  ? DecorationImage(
                      image: NetworkImage(otherParticipant.avatarUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: const Color(0xFF1C1C1E),
            ),
            child: BackdropFilter(
              filter: ColorFilter.mode(
                Colors.black.withOpacity(0.6),
                BlendMode.darken,
              ),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),

        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.picture_in_picture_alt,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () => _pipService.enterPiPMode(),
                    ),
                    _buildCallDurationInfo(),
                    IconButton(
                      icon: Icon(
                        Icons.person_add_alt_1,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: _handleAddParticipant,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),
              Text(
                otherParticipant.name,
                style: TextStyle(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              const Text(
                '正在语音通话...',
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),

              const Spacer(),

              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white12, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: BeaverCachedImage(
                  fileUrl: otherParticipant.avatarUrl,
                  width: 140,
                  height: 140,
                  borderRadius: 70,
                  type: CacheType.avatar,
                ),
              ),

              const Spacer(flex: 2),

              _buildAudioControls(state),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAudioControls(CallPageState state) {
    return Padding(
      padding: EdgeInsets.only(bottom: 60),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildCallButton(
            onTap: _handleToggleMute,
            icon: state.isMuted ? Icons.mic_off : Icons.mic,
            label: '静音',
            isActive: state.isMuted,
          ),
          _buildCallButton(
            onTap: _handleEndCall,
            icon: Icons.call_end,
            label: '',
            color: Colors.redAccent,
            size: 72,
          ),
          _buildCallButton(
            onTap: _handleToggleSpeaker,
            icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
            label: '扬声器',
            isActive: state.isSpeakerOn,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivateVideoView(CallPageState state) {
    final participants = state.participants;
    final remoteParticipants = participants
        .where(
          (p) => p.userId != (_callPageBloc.localParticipant?.userId ?? 'me'),
        )
        .toList();
    final remoteParticipant = remoteParticipants.isNotEmpty
        ? remoteParticipants[0]
        : null;

    return Stack(
      children: [
        Positioned.fill(
          child:
              remoteParticipant?.videoTrack != null &&
                  !remoteParticipant!.isCameraOff
              ? VideoTrackRenderer(
                  remoteParticipant.videoTrack!,
                  fit: VideoViewFit.cover,
                )
              : Container(
                  color: const Color(0xFF1C1C1E),
                  child: Center(
                    child: BeaverCachedImage(
                      fileUrl: remoteParticipant?.avatarUrl,
                      width: 100,
                      height: 100,
                      borderRadius: 50,
                      type: CacheType.avatar,
                    ),
                  ),
                ),
        ),

        if (state.isLocalVideoSmall)
          Positioned(
            top: 60,
            right: 20,
            child: GestureDetector(
              onTap: _handleSwitchVideoView,
              child: Container(
                width: 110,
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildLocalVideoView(state),
              ),
            ),
          ),

        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => _pipService.enterPiPMode(),
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.2),
                      ),
                      child: Icon(
                        Icons.picture_in_picture_alt,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  _buildCallDurationInfo(),
                  GestureDetector(
                    onTap: _handleAddParticipant,
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.2),
                      ),
                      child: Icon(
                        Icons.person_add_alt_1,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        _buildControlsOverlay(state),
      ],
    );
  }

  Widget _buildGroupVideoView(CallPageState state) {
    final participants = state.participants;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _pipService.enterPiPMode(),
                    child: Icon(
                      Icons.picture_in_picture_alt,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    '群视频通话 (${participants.length}人)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  _buildCallDurationInfo(),
                ],
              ),
            ),
          ),
        ),

        Padding(
          padding: EdgeInsets.only(top: 80, bottom: 200),
          child: GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: participants.length <= 4 ? 2 : 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.0,
            ),
            itemCount: participants.length + 1,
            itemBuilder: (context, index) {
              if (index < participants.length) {
                return _buildParticipantGridItem(participants[index], state);
              } else {
                return _buildAddParticipantGridItem();
              }
            },
          ),
        ),
        _buildControlsOverlay(state),
      ],
    );
  }

  Widget _buildGroupAudioView(CallPageState state) {
    final participants = state.participants;

    return Stack(
      children: [
        Positioned.fill(child: Container(color: const Color(0xFF1C1C1E))),

        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _pipService.enterPiPMode(),
                      child: Icon(
                        Icons.picture_in_picture_alt,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const Spacer(),
                    _buildCallDurationInfo(),
                    const Spacer(),
                    SizedBox(width: 32),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.all(24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 24,
                    crossAxisSpacing: 20,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: participants.length + 1,
                  itemBuilder: (context, index) {
                    if (index < participants.length) {
                      final p = participants[index];
                      return Column(
                        children: [
                          BeaverCachedImage(
                            fileUrl: p.avatarUrl,
                            width: 60,
                            height: 60,
                            borderRadius: 12,
                            type: CacheType.avatar,
                          ),
                          SizedBox(height: 8),
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      );
                    } else {
                      return _buildAddParticipantGridItem(isAudio: true);
                    }
                  },
                ),
              ),
              _buildAudioControls(state),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddParticipantGridItem({bool isAudio = false}) {
    return GestureDetector(
      onTap: _handleAddParticipant,
      child: Column(
        children: [
          Container(
            width: isAudio ? 60 : double.infinity,
            height: isAudio ? 60 : double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(isAudio ? 12 : 8),
              border: Border.all(color: Colors.white12, width: 1),
            ),
            child: Icon(Icons.add, color: Colors.white38, size: 30),
          ),
          if (isAudio) ...[
            SizedBox(height: 8),
            Text(
              '添加',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  void _handleAddParticipant() async {
    final state = _callPageBloc.state;
    final currentParticipantIds = state.participants
        .map((p) => p.userId)
        .toList();

    final result = await openSelectFriend(
      context,
      title: '邀请成员',
      disabledUserIds: currentParticipantIds,
    );

    if (result != null && result.isNotEmpty) {
      final userIds = result.map((c) => c.userId).toList();
      _callPageBloc.add(InviteParticipantsEvent(userIds));
      BeaverToast.show(context, '已发送邀请');
    }
  }

  Widget _buildParticipantGridItem(CallParticipant p, CallPageState state) {
    final isLocal =
        p.userId == (_callPageBloc.localParticipant?.userId ?? 'me');
    final isCameraOff = isLocal ? state.isCameraOff : p.isCameraOff;
    final videoTrack = p.videoTrack;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (videoTrack != null && !isCameraOff)
            VideoTrackRenderer(videoTrack, fit: VideoViewFit.cover)
          else
            Center(
              child: BeaverCachedImage(
                fileUrl: p.avatarUrl,
                width: 60,
                height: 60,
                borderRadius: 30,
                type: CacheType.avatar,
              ),
            ),
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                p.name + (isLocal ? ' (我)' : ''),
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
          if (isLocal ? state.isMuted : p.isMuted)
            Positioned(
              top: 8,
              right: 8,
              child: Icon(Icons.mic_off, color: Colors.redAccent, size: 14),
            ),
        ],
      ),
    );
  }

  Widget _buildControlsOverlay(CallPageState state) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(bottom: 40, top: 40),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.8), Colors.transparent],
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCallButton(
                  onTap: _handleToggleSpeaker,
                  icon: state.isSpeakerOn ? Icons.volume_up : Icons.volume_off,
                  label: '扬声器',
                  isActive: state.isSpeakerOn,
                ),
                _buildCallButton(
                  onTap: _handleToggleMute,
                  icon: state.isMuted ? Icons.mic_off : Icons.mic,
                  label: '静音',
                  isActive: state.isMuted,
                ),
                _buildCallButton(
                  onTap: _handleToggleCamera,
                  icon: Icons.repeat,
                  label: '翻转',
                ),
              ],
            ),
            SizedBox(height: 40),
            _buildCallButton(
              onTap: _handleEndCall,
              icon: Icons.call_end,
              label: '',
              color: Colors.redAccent,
              size: 72,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallDurationInfo() {
    return Text(
      _formatDuration(_callDuration),
      style: TextStyle(
        fontSize: 16,
        color: Colors.white,
        fontWeight: FontWeight.w500,
        fontFamily: 'monospace',
      ),
    );
  }

  Widget _buildCallButton({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    Color? color,
    double? size,
    bool isActive = false,
  }) {
    final buttonSize = size ?? 64;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: buttonSize,
            height: buttonSize,
            decoration: BoxDecoration(
              color: color ?? (isActive ? Colors.white : Colors.white10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive && color == null ? Colors.black : Colors.white,
              size: (buttonSize * 0.45),
            ),
          ),
        ),
        if (label.isNotEmpty) ...[
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ],
    );
  }

  Widget _buildLocalVideoView(CallPageState state) {
    final localParticipant = _callPageBloc.localParticipant;
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          if (localParticipant?.videoTrack != null && !state.isCameraOff)
            VideoTrackRenderer(
              localParticipant!.videoTrack!,
              fit: VideoViewFit.cover,
            )
          else
            Center(
              child: BeaverCachedImage(
                fileUrl: localParticipant?.avatarUrl,
                type: CacheType.avatar,
                width: 60,
                height: 60,
                borderRadius: 30,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPiPView(CallPageState state) {
    if (state.isGroup) {
      return Container(
        color: const Color(0xFF1C1C1E),
        child: Center(
          child: Icon(
            state.callType == CallType.video ? Icons.videocam : Icons.call,
            color: Colors.white24,
            size: 40,
          ),
        ),
      );
    }

    final participants = state.participants;
    final remoteParticipants = participants
        .where(
          (p) => p.userId != (_callPageBloc.localParticipant?.userId ?? 'me'),
        )
        .toList();
    final otherParticipant = remoteParticipants.isNotEmpty
        ? remoteParticipants[0]
        : const CallParticipant(userId: '', name: '未知');

    if (state.callType == CallType.video && 
        otherParticipant.videoTrack != null && 
        !otherParticipant.isCameraOff) {
      return VideoTrackRenderer(otherParticipant.videoTrack!, fit: VideoViewFit.cover);
    }

    return Container(
      color: const Color(0xFF1C1C1E),
      child: Center(
        child: BeaverCachedImage(
          fileUrl: otherParticipant.avatarUrl,
          width: 60,
          height: 60,
          borderRadius: 30,
          type: CacheType.avatar,
        ),
      ),
    );
  }
}
