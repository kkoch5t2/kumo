import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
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
    try {
      final p = _players.putIfAbsent(name, () => AudioPlayer()..setReleaseMode(ReleaseMode.stop));
      await p.stop();
      await p.play(AssetSource('sfx/$name.wav'), volume: .7);
    } catch (_) {/* sound is optional */}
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

  static Future<bool> speak(String text, {bool slow = false}) async {
    try {
      if (!_ready) {
        await _tts.setLanguage('en-US');
        await _tts.awaitSpeakCompletion(true);
        _ready = true;
      }
      await _tts.setSpeechRate(slow ? .32 : .46);
      await _tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stop() async {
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
    _available ??= await _stt.initialize(onError: (_) {});
    return _available!;
  }

  static bool get listening => _stt.isListening;

  static Future<bool> listen({required void Function(String text, bool isFinal) onWords}) async {
    if (!await available()) return false;
    await _stt.listen(
      onResult: (SpeechRecognitionResult r) => onWords(r.recognizedWords, r.finalResult),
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

  static Future<void> stop() => _stt.stop();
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
