import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Short sound effects bundled in assets/sfx (generated for this project).
class Sfx {
  Sfx._();
  static bool enabled = true;
  static final _players = <String, AudioPlayer>{};

  static Future<void> play(String name) async {
    if (!enabled) return;
    // Sound is optional: never let a missing or failing audio backend surface.
    await runZonedGuarded(() async {
      final p = _players[name] ??= AudioPlayer();
      await p.setReleaseMode(ReleaseMode.stop);
      await p.stop();
      await p.play(AssetSource('sfx/$name.wav'), volume: .7);
    }, (_, _) {});
  }

  static void haptic(bool good) {
    good ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
  }
}

/// English text-to-speech using the device engine.
class Voice {
  Voice._();
  static final _tts = FlutterTts();
  static bool _ready = false;

  /// True while English audio is playing, so Kumo can "speak" it.
  static final speaking = ValueNotifier<bool>(false);

  static Future<bool> speak(String text, {bool slow = false}) async {
    try {
      if (!_ready) {
        await _tts.setLanguage('en-US');
        await _tts.awaitSpeakCompletion(true);
        _ready = true;
      }
      await _tts.setSpeechRate(slow ? .32 : .46);
      speaking.value = true;
      await _tts.speak(text);
      return true;
    } catch (_) {
      return false;
    } finally {
      speaking.value = false;
    }
  }

  static Future<void> stop() async {
    speaking.value = false;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

/// English speech recognition using the device engine.
class Ears {
  Ears._();
  static final _stt = SpeechToText();
  static bool? _available;

  static Future<bool> available() async {
    _available ??= await _stt.initialize(
      onError: (_) => _ended(),
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') _ended();
      },
    );
    return _available!;
  }

  static bool get listening => _stt.isListening;

  /// True while the microphone is open, so Kumo can listen along.
  static final recording = ValueNotifier<bool>(false);

  static VoidCallback? _onEnd;

  /// Called once when the engine stops on its own (silence, error) or is stopped.
  static void _ended() {
    if (_stt.isListening) return; // a late status from an earlier session
    recording.value = false;
    final cb = _onEnd;
    _onEnd = null;
    cb?.call();
  }

  static Future<bool> listen({required void Function(String text, bool isFinal) onWords, VoidCallback? onEnd}) async {
    if (!await available()) return false;
    _onEnd = onEnd;
    recording.value = true;
    await _stt.listen(
      onResult: (SpeechRecognitionResult r) {
        if (r.finalResult) recording.value = false;
        onWords(r.recognizedWords, r.finalResult);
      },
      listenOptions: SpeechListenOptions(
        localeId: 'en_US',
        partialResults: true,
        listenMode: ListenMode.dictation,
        listenFor: const Duration(seconds: 90),
        pauseFor: const Duration(seconds: 6),
      ),
    );
    return true;
  }

  static Future<void> stop() {
    recording.value = false;
    _onEnd = null;
    return _stt.stop();
  }
}

/// Daily practice reminder at the learner's chosen time (implementation intention).
class Reminder {
  Reminder._();
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _init = false;

  static Future<void> _ensure() async {
    if (_init) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {}
    await _plugin.initialize(settings: const InitializationSettings(android: AndroidInitializationSettings('@drawable/ic_stat_kumo')));
    _init = true;
  }

  /// Schedule (or clear) the daily reminder. [hhmm] is "21:00".
  static Future<bool> schedule({required bool on, required String hhmm}) async {
    try {
      await _ensure();
      await _plugin.cancel(id: 1);
      if (!on) return true;
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission() ?? true;
      if (!granted) return false;
      final parts = hhmm.split(':').map(int.parse).toList();
      final now = tz.TZDateTime.now(tz.local);
      var at = tz.TZDateTime(tz.local, now.year, now.month, now.day, parts[0], parts[1]);
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: 1,
        title: 'Kumo が待ってるよ',
        body: '約束の時間です。5分だけ練習して連続記録をのばそう。',
        scheduledDate: at,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('daily', '毎日のリマインダー', channelDescription: '決めた時間に練習を知らせます', importance: Importance.high, priority: Priority.high),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
