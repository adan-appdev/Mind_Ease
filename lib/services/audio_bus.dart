class AudioBus {
  /// diisi oleh MusicScreen
  static Future<void> Function()? stopMusic;

  static Future<void> stop() async {
    final fn = stopMusic;
    if (fn != null) await fn();
  }
}