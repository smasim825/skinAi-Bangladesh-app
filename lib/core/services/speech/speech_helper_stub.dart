class WebSpeechRecognizer {
  bool get isSupported => false;

  void start({
    required String languageCode,
    required void Function(String transcript) onResult,
    required void Function(String error) onError,
    required void Function() onEnd,
  }) {
    onError('unsupported');
  }

  void stop() {}
}
