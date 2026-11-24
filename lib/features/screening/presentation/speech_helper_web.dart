import 'dart:js_interop';
import 'dart:js_interop_unsafe';

class WebSpeechRecognizer {
  JSObject? _recognition;

  JSFunction? _getConstructor() {
    final standard = globalContext.getProperty<JSAny?>('SpeechRecognition'.toJS);
    if (standard != null && standard.isA<JSFunction>()) {
      return standard as JSFunction;
    }
    final webkit =
        globalContext.getProperty<JSAny?>('webkitSpeechRecognition'.toJS);
    if (webkit != null && webkit.isA<JSFunction>()) {
      return webkit as JSFunction;
    }
    return null;
  }

  bool get isSupported => _getConstructor() != null;

  void start({
    required String languageCode,
    required void Function(String transcript) onResult,
    required void Function(String error) onError,
    required void Function() onEnd,
  }) {
    final ctor = _getConstructor();
    if (ctor == null) {
      onError('unsupported');
      return;
    }

    final recognition = ctor.callAsConstructor<JSObject>();
    recognition.setProperty('continuous'.toJS, true.toJS);
    recognition.setProperty('interimResults'.toJS, true.toJS);
    recognition.setProperty('lang'.toJS, languageCode.toJS);

    recognition.setProperty(
      'onresult'.toJS,
      ((JSObject event) {
        final results = event.getProperty<JSObject>('results'.toJS);
        final length = results.getProperty<JSNumber>('length'.toJS).toDartInt;
        final text = StringBuffer();
        for (var i = 0; i < length; i++) {
          final result = results.callMethod<JSObject>('item'.toJS, i.toJS);
          final alt = result.getProperty<JSObject>('0'.toJS);
          text.write(alt.getProperty<JSString>('transcript'.toJS).toDart);
          text.write(' ');
        }
        onResult(text.toString().trim());
      }).toJS,
    );

    recognition.setProperty(
      'onerror'.toJS,
      ((JSObject event) {
        final error = event.getProperty<JSString>('error'.toJS).toDart;
        onError(error);
      }).toJS,
    );

    recognition.setProperty(
      'onend'.toJS,
      (() {
        onEnd();
      }).toJS,
    );

    recognition.callMethod<JSAny?>('start'.toJS);
    _recognition = recognition;
  }

  void stop() {
    try {
      _recognition?.callMethod<JSAny?>('stop'.toJS);
    } catch (_) {}
    _recognition = null;
  }
}
