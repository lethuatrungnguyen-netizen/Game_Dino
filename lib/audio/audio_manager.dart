import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  AudioManager._();

  static String bgmPath = 'audio/nhacnen.mp3';

  static final Map<String, String> sfx = {
    'start': 'audio/nhacnen.mp3',
    'gameover': 'audio/gameover.mp3',
    'jump': 'audio/nhay.mp3',
    'hit_ground': 'audio/vacham1.mp3',
    'hit_air': 'audio/vacham2.mp3',
    'pickup_speed': 'audio/mau.mp3',
    'pickup_jump': 'audio/mau.mp3',
    'pickup_heal': 'audio/mau.mp3',
    'pickup_fly': 'audio/sh.mp3',
    'pickup_form3': 'audio/dino3.mp3',
  };

  static bool _inited = false;
  static bool _muted = false;

  static final AudioPlayer _bgm = AudioPlayer();
  static final AudioPlayer _sfx = AudioPlayer();

  static const double _bgmVolume = 0.7;
  static const double _sfxVolume = 1.0;

  static Future<void> init() async {
    if (_inited) return;
    _inited = true;
    await _bgm.setReleaseMode(ReleaseMode.loop);
    await _bgm.setVolume(_muted ? 0 : _bgmVolume);
    await _sfx.setReleaseMode(ReleaseMode.stop);
    await _sfx.setVolume(_muted ? 0 : _sfxVolume);
  }

  static Future<void> dispose() async {
    try {
      await _bgm.stop();
      await _sfx.stop();
    } finally {
      await _bgm.dispose();
      await _sfx.dispose();
    }
  }

  static Future<void> setMuted(bool v) async {
    _muted = v;
    await _bgm.setVolume(_muted ? 0 : _bgmVolume);
    await _sfx.setVolume(_muted ? 0 : _sfxVolume);
  }

  static Future<void> playBgm({String? path}) async {
    if (path != null) bgmPath = path;
    try {
      await _bgm.stop();

      await _bgm.play(AssetSource(bgmPath));
      await _bgm.setVolume(_muted ? 0 : _bgmVolume);
    } catch (e) {
      print('[Audio] playBgm error: $e (path=$bgmPath)');
    }
  }

  static Future<void> pauseBgm() => _bgm.pause();
  static Future<void> resumeBgm() async {
    try {
      await _bgm.resume();
      await _bgm.setVolume(_muted ? 0 : _bgmVolume);
    } catch (e) {
      await playBgm();
    }
  }

  static Future<void> playSfxByKey(String key) async {
    final p = sfx[key];
    if (p == null) return;
    await playSfxPath(p);
  }

  static Future<void> playSfxPath(String assetPath) async {
    if (_muted) return;
    try {
      await _sfx.stop();
      await _sfx.play(AssetSource(assetPath));
      await _sfx.setVolume(_sfxVolume);
    } catch (e) {
      print('[Audio] SFX error: $e ($assetPath)');
    }
  }
}
