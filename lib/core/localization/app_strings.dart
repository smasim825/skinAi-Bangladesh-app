import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { en, bn }

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>(
  (ref) => LanguageNotifier(),
);

class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.en) {
    _load();
  }

  static const _prefKey = 'app_language';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'bn') {
      state = AppLanguage.bn;
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, lang.name);
  }

  void toggle() {
    setLanguage(state == AppLanguage.en ? AppLanguage.bn : AppLanguage.en);
  }
}

/// Lightweight bilingual text helper (English + বাংলা).
class S {
  const S._();

  static String pick(AppLanguage lang, {required String en, required String bn}) {
    return lang == AppLanguage.bn ? bn : en;
  }
}
