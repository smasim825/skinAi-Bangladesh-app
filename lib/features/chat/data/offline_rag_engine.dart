import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';

class _KnowledgeChunk {
  const _KnowledgeChunk({
    required this.source,
    required this.topic,
    required this.text,
    required this.searchBlob,
  });

  final String source;
  final String topic;
  final String text;
  final String searchBlob;
}

/// On-device RAG search over bundled WHO / CDC / NIH / DGHS Bangladesh
/// dermatology knowledge chunks for rich offline Ask AI responses.
class OfflineRagEngine {
  OfflineRagEngine._();

  static List<_KnowledgeChunk>? _chunks;

  static const Map<String, List<String>> _synonyms = {
    'দাদ': ['tinea', 'ringworm', 'fungal', 'clotrimazole', 'antifungal'],
    'টিনিয়া': ['tinea', 'ringworm', 'fungal', 'clotrimazole'],
    'ছত্রাক': ['fungal', 'tinea', 'antifungal', 'ringworm'],
    'খোস': ['scabies', 'mite', 'permethrin', 'itching', 'night'],
    'পাঁচড়া': ['scabies', 'mite', 'permethrin', 'itching'],
    'একজিমা': ['eczema', 'atopic', 'dermatitis', 'moisturizer'],
    'অ্যাটোপিক': ['atopic', 'dermatitis', 'eczema'],
    'কন্টাক্ট': ['contact', 'dermatitis', 'allergen', 'irritant'],
    'অ্যালার্জি': ['allergen', 'allergy', 'contact', 'atopic', 'dermatitis'],
    'সেবোরিক': ['seborrheic', 'dermatitis', 'scalp', 'dandruff'],
    'খুশকি': ['seborrheic', 'dandruff', 'scalp'],
    'শ্বেতী': ['vitiligo', 'pigment', 'melanocyte', 'depigmentation'],
    'সাদা দাগ': ['vitiligo', 'depigmentation', 'white', 'patch'],
    'চুলকানি': ['itch', 'itching', 'pruritus', 'scabies', 'tinea', 'eczema'],
    'র‍্যাশ': ['rash', 'patch', 'lesion', 'dermatitis'],
    'দাগ': ['patch', 'lesion', 'rash', 'spot'],
    'জ্বর': ['fever', 'urgent', 'emergency', 'refer', 'hospital'],
    'ব্যথা': ['pain', 'severe', 'urgent', 'emergency', 'infection'],
    'রক্ত': ['bleeding', 'urgent', 'emergency', 'hospital'],
    'পুঁজ': ['pus', 'infection', 'antibiotic', 'urgent', 'refer'],
    'ছড়িয়ে': ['spreading', 'spread', 'urgent', 'refer'],
    'চিকিৎসা': ['treatment', 'management', 'therapy', 'medication', 'cream'],
    'ওষুধ': ['medication', 'medicine', 'drug', 'cream', 'lotion'],
    'ক্রিম': ['cream', 'topical', 'ointment', 'antifungal', 'steroid'],
    'স্টেরয়েড': ['steroid', 'corticosteroid', 'incognito', 'misuse'],
    'ডাক্তার': ['doctor', 'physician', 'refer', 'hospital', 'clinic', 'upazila'],
    'হাসপাতাল': ['hospital', 'upazila', 'clinic', 'district', 'facility'],
    'কখন': ['when', 'urgent', 'emergency', 'warning', 'refer'],
    'শিশু': ['children', 'child', 'pediatric', 'infant'],
    'বাচ্চা': ['children', 'child', 'pediatric', 'infant'],
    'বর্ষা': ['monsoon', 'humid', 'humidity', 'rainy', 'bangladesh'],
    'প্রতিরোধ': ['prevention', 'prevent', 'hygiene', 'avoid'],
    'ক্যান্সার': ['cancer', 'melanoma', 'biopsy', 'sun'],
  };

  static Future<void> _ensureLoaded() async {
    if (_chunks != null) return;
    try {
      final raw =
          await rootBundle.loadString('assets/rag/offline_knowledge.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      _chunks = decoded.whereType<Map<String, dynamic>>().map((item) {
        final source = (item['source'] ?? 'DGHS').toString();
        final topic = (item['topic'] ?? '').toString();
        final text = (item['text'] ?? '').toString();
        return _KnowledgeChunk(
          source: source,
          topic: topic,
          text: text,
          searchBlob: '${topic.toLowerCase()} ${text.toLowerCase()}',
        );
      }).toList(growable: false);
    } catch (_) {
      _chunks = const [];
    }
  }

  static List<String> _expandTerms(String query) {
    final lower = query.toLowerCase();
    final terms = <String>{};

    for (final token in lower.split(RegExp(r'[\s,?.!।/\\-]+'))) {
      if (token.length >= 2) terms.add(token);
    }
    for (final entry in _synonyms.entries) {
      if (lower.contains(entry.key)) {
        terms.addAll(entry.value);
      }
    }
    return terms.toList(growable: false);
  }

  static ConditionInfo? _matchCondition(String query, List<String> terms) {
    final joined = '${query.toLowerCase()} ${terms.join(' ')}';
    for (final info in ConditionCatalog.all) {
      if (info.key == 'Normal') continue;
      final keyWord = info.key.toLowerCase().replaceAll('_', ' ');
      if (joined.contains(keyWord) ||
          joined.contains(info.nameEn.toLowerCase()) ||
          joined.contains(info.nameBn) ||
          (info.key == 'Tinea' && joined.contains('ringworm')) ||
          (info.key == 'Scabies' && joined.contains('scabies')) ||
          (info.key == 'Eczema' && joined.contains('eczema')) ||
          (info.key == 'Vitiligo' && joined.contains('vitiligo'))) {
        return info;
      }
    }
    return null;
  }

  static Future<String> answer(String question, AppLanguage lang) async {
    await _ensureLoaded();
    final isBn = lang == AppLanguage.bn ||
        question.runes.any((r) => r >= 0x0980 && r <= 0x09FF);

    final terms = _expandTerms(question);
    final condition = _matchCondition(question, terms);
    final chunks = _chunks ?? const [];

    // Score chunks by expanded keyword matches + topic boost + DGHS boost.
    final scored = <({int score, _KnowledgeChunk chunk})>[];
    for (final chunk in chunks) {
      var score = 0;
      final topicLower = chunk.topic.toLowerCase();
      for (final term in terms) {
        if (chunk.searchBlob.contains(term)) {
          score += topicLower.contains(term) ? 4 : 2;
        }
      }
      if (score > 0) {
        if (chunk.source.toUpperCase() == 'DGHS') score += 1;
        scored.add((score: score, chunk: chunk));
      }
    }
    scored.sort((a, b) => b.score.compareTo(a.score));

    // Pick up to 2 distinct topics for broad, grounded coverage.
    final top = <_KnowledgeChunk>[];
    final seenTopics = <String>{};
    for (final item in scored) {
      if (seenTopics.add(item.chunk.topic)) {
        top.add(item.chunk);
        if (top.length == 2) break;
      }
    }

    final lower = question.toLowerCase();
    final isUrgentQuery = lower.contains('জ্বর') ||
        lower.contains('রক্ত') ||
        lower.contains('ব্যথা') ||
        lower.contains('পুঁজ') ||
        lower.contains('fever') ||
        lower.contains('bleed') ||
        lower.contains('pus') ||
        lower.contains('urgent') ||
        lower.contains('emergency');

    final buf = StringBuffer();

    if (isBn) {
      if (condition != null) {
        buf.writeln('${condition.nameBn} (${condition.nameEn}):');
        buf.writeln(condition.summaryBn);
        buf.writeln();
        buf.writeln('করণীয় ও যত্ন: ${condition.careTipsBn}');
      }
      if (isUrgentQuery) {
        if (buf.isNotEmpty) buf.writeln();
        buf.writeln(
          'সতর্কতা: জ্বর, দ্রুত ছড়িয়ে পড়া দাগ, তীব্র ব্যথা, পুঁজ বা রক্তপাত থাকলে দেরি না করে আজই জেলা হাসপাতাল বা রেজিস্টার্ড চিকিৎসকের কাছে যান।',
        );
      }
      if (top.isNotEmpty) {
        if (buf.isNotEmpty) buf.writeln();
        buf.writeln('চিকিৎসা নির্দেশিকা (${top.first.source} — ${top.first.topic}):');
        buf.writeln(top.first.text);
        if (top.length > 1) {
          buf.writeln();
          buf.writeln('অতিরিক্ত তথ্য (${top[1].source}): ${top[1].text}');
        }
      }
      if (buf.isEmpty) {
        buf.write(
          'সাধারণ ত্বকের সমস্যায় জায়গাটি পরিষ্কার ও শুষ্ক রাখুন এবং চিকিৎসকের পরামর্শ ছাড়া স্টেরয়েড ক্রিম ব্যবহার করবেন না। জ্বর, তীব্র ব্যথা বা দ্রুত ছড়ালে নিকটস্থ স্বাস্থ্যকেন্দ্রে যান।',
        );
      }
      return buf.toString().trim();
    }

    // English structured RAG response
    if (condition != null) {
      buf.writeln('${condition.nameEn} (${condition.nameBn}):');
      buf.writeln(condition.summaryEn);
      buf.writeln();
      buf.writeln('Care & Prevention: ${condition.careTipsEn}');
    }
    if (isUrgentQuery) {
      if (buf.isNotEmpty) buf.writeln();
      buf.writeln(
        'Urgent Warning: Seek medical care TODAY at a District Hospital or Upazila Health Complex if there is fever, rapid spreading, severe pain, pus, or bleeding.',
      );
    }
    for (final chunk in top) {
      if (buf.isNotEmpty) buf.writeln();
      buf.writeln('[${chunk.source} — ${chunk.topic}]');
      buf.writeln(chunk.text);
    }
    if (buf.isEmpty) {
      buf.write(
        'Keep the affected skin clean and dry, avoid over-the-counter steroid creams without a doctor’s advice, and consult an Upazila Health Complex or dermatologist if symptoms persist or worsen.',
      );
    }
    return buf.toString().trim();
  }
}
