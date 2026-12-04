import 'dart:io';

import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/constants.dart';
import 'package:PiliPlus/plugin/pl_player/models/data_source.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

/// Hands playback to the system mpv process. mpv's own `dmabuf-wayland` /
/// `gpu-next` output can present frames without going through Flutter's
/// compositor, so fullscreen 60fps playback no longer drops frames on weak
/// GPUs.
abstract final class ExternalPlayer {
  static Future<bool> launch(
    DataSource dataSource, {
    Duration? start,
    bool isLive = false,
  }) async {
    final bool isNetwork = dataSource is NetworkSource;
    final String? audio = dataSource.audioSource;
    final List<String> args = [
      '--title=PiliPlus',
      if (Platform.isLinux) '--input-ipc-server=/tmp/piliplus-mpv.sock',
      if (isNetwork)
        '--http-header-fields=User-Agent: ${BrowserUa.pc},'
            'Referer: ${HttpString.baseUrl}',
      if (!isLive && audio != null && audio.isNotEmpty) '--audio-file=$audio',
      if (!isLive && start != null && start > Duration.zero)
        '--start=+${start.inSeconds}',
      dataSource.videoSource,
    ];
    try {
      await Process.start('mpv', args, mode: ProcessStartMode.detached);
      return true;
    } on ProcessException {
      SmartDialog.showToast('未找到 mpv，请先安装系统 mpv');
      return false;
    }
  }
}
