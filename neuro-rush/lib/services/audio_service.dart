import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'storage_service.dart';

class AudioService {
  final StorageService storage;
  late final AudioPlayer _music = AudioPlayer();
  late final List<AudioPlayer> _effects = List.generate(4, (_) => AudioPlayer());
  int _voice = 0;
  bool _started = false;
  AudioService(this.storage);
  Future<void> sync({bool active = true}) async {
    try {
      if (active && storage.music) {
        if (!_started) {
          await _music.setReleaseMode(ReleaseMode.loop);
          await _music.play(AssetSource('audio/neural_loop.wav'), volume: .18);
          _started = true;
        } else {
          await _music.resume();
        }
      } else {
        await _music.pause();
      }
    } catch (_) {
      /* Audio failure must never interrupt gameplay. */
    }
  }

  Future<void> play(String cue) async {
    if (!storage.sound) {
      return;
    }
    try {
      final player = _effects[_voice++ % _effects.length];
      await player.stop();
      await player.play(AssetSource('audio/$cue.wav'), volume: .45);
    } catch (_) {
      /* Device may have no audio output available. */
    }
  }

  Future<void> dispose() async {
    await _music.dispose();
    for (final p in _effects) {
      await p.dispose();
    }
  }
}

class HapticService {
  final StorageService storage;
  HapticService(this.storage);
  void correct() {
    if (storage.vibration) {
      unawaited(HapticFeedback.lightImpact());
    }
  }

  void wrong() {
    if (storage.vibration) {
      unawaited(HapticFeedback.heavyImpact());
    }
  }

  void level() {
    if (storage.vibration) {
      unawaited(HapticFeedback.mediumImpact());
    }
  }
}

