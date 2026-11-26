import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/constants/api_endpoints.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/network/dio_client.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

class _ChatMessage {
  const _ChatMessage({
    required this.isUser,
    required this.text,
  });

  final bool isUser;
  final String text;
}

/// Ask AI (বাংলা/EN) screen matching the SkinAI mobile mockup & split-frontend /api/chat.
class AskAiScreen extends ConsumerStatefulWidget {
  const AskAiScreen({super.key});

  @override
  ConsumerState<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends ConsumerState<AskAiScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _sending = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendQuestion(String rawText) async {
    final question = rawText.trim();
    if (question.isEmpty || _sending) return;

    _inputController.clear();
    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: question));
      _sending = true;
    });
    _scrollToBottom();

    final lang = ref.read(languageProvider);
    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.post<Map<String, dynamic>>(
        ApiEndpoints.chat,
        data: {
          'question': question,
          'lang': lang.name,
        },
      );
      final answer = response.data?['answer']?.toString().trim();
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(
            isUser: false,
            text: (answer != null && answer.isNotEmpty)
                ? answer
                : S.pick(
                    lang,
                    en: 'No answer available right now. Please try again.',
                    bn: 'এই মুহূর্তে কোনো উত্তর পাওয়া যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।',
                  ),
          ),
        );
      });
    } on DioException {
      if (!mounted) return;
      final fallback = _localGroundedAnswer(question, lang);
      setState(() {
        _messages.add(
          _ChatMessage(isUser: false, text: fallback),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  String _localGroundedAnswer(String question, AppLanguage lang) {
    final q = question.toLowerCase();
    final isBn = lang == AppLanguage.bn ||
        question.runes.any((r) => r >= 0x0980 && r <= 0x09FF);

    if (q.contains('ডাক্তার') ||
        q.contains('কখন') ||
        q.contains('doctor') ||
        q.contains('urgent') ||
        q.contains('hospital')) {
      return isBn
          ? 'জ্বর, দ্রুত ছড়িয়ে পড়া দাগ, তীব্র ব্যথা, ফোলা বা রক্তপাত থাকলে আজই জেলা হাসপাতাল বা নিকটস্থ চিকিৎসকের কাছে যান। সাধারণ চর্মরোগ হলে ৪৮ ঘণ্টার মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে দেখাতে পারেন।'
          : 'Seek urgent care TODAY at a District Hospital if you have fever, rapid spreading, severe pain, pus, or bleeding. For routine skin conditions, visit an Upazila Health Complex within 48 hours.';
    }

    if (q.contains('চিকিৎসা') ||
        q.contains('ওষুধ') ||
        q.contains('করণীয়') ||
        q.contains('treatment') ||
        q.contains('medicine') ||
        q.contains('cream')) {
      return isBn
          ? 'সঠিক চিকিৎসা রোগের ধরনের ওপর নির্ভর করে। ছত্রাকজনিত দাদে অ্যান্টিফাঙ্গাল ক্রিম, খোস-পাঁচড়ায় পারমেথ্রিন লোশন এবং একজিমায় ময়েশ্চারাইজার ও চিকিৎসকের পরামর্শে ক্রিম ব্যবহৃত হয়। নিজে থেকে স্টেরয়েড ক্রিম ব্যবহার করবেন না।'
          : 'Treatment depends on the condition: fungal infections (Tinea) need antifungal creams, Scabies requires prescribed permethrin lotion, and Eczema responds to gentle moisturizers and doctor-prescribed topical care.';
    }

    if (q.contains('scabies') || q.contains('খোস') || q.contains('পাঁচড়া')) {
      return isBn
          ? 'খোস-পাঁচড়া (Scabies) একটি ছোঁয়াচে পরজীবীজনিত চর্মরোগ, যা রাতে বেশি চুলকায়। চিকিৎসকের পরামর্শে পরিবারের সবাইকে একসাথে চিকিৎসা নিতে হয়।'
          : 'Scabies is a contagious mite infestation causing intense itching, especially at night. Close household contacts usually need simultaneous treatment.';
    }

    if (q.contains('tinea') ||
        q.contains('ringworm') ||
        q.contains('দাদ') ||
        q.contains('টিনিয়া')) {
      return isBn
          ? 'দাদ (Tinea) একটি ছত্রাকজনিত সংক্রমণ, যাতে গোল বা রিং-আকৃতির চুলকানিযুক্ত দাগ হয়। জায়গাটি শুষ্ক ও পরিষ্কার রাখুন এবং অ্যান্টিফাঙ্গাল ক্রিম ব্যবহার করুন।'
          : 'Tinea (Ringworm) is a fungal infection forming ring-shaped, itchy patches. Keep the area clean and dry, avoid sharing towels, and use an antifungal cream.';
    }

    if (q.contains('vitiligo') || q.contains('শ্বেতী')) {
      return isBn
          ? 'শ্বেতী রোগ (Vitiligo) ছোঁয়াচে নয়। রোদ থেকে ত্বক সুরক্ষিত রাখুন এবং চর্মরোগ বিশেষজ্ঞের পরামর্শ নিন।'
          : 'Vitiligo is not contagious; it causes loss of skin pigment. Protect affected skin from sunburn and consult a dermatologist.';
    }

    if (q.contains('seborrheic') || q.contains('সেবোরিক')) {
      return isBn
          ? 'সেবোরিক ডার্মাটাইটিস সাধারণত মাথার ত্বক বা মুখের তৈলাক্ত অংশে খুশকি ও লালচে ভাব তৈরি করে। মেডিকেটেড শ্যাম্পু ও মৃদু ক্লিনজার ব্যবহারে এটি নিয়ন্ত্রণে থাকে।'
          : 'Seborrheic Dermatitis causes flaky, scaly patches on oily areas like the scalp or face. Medicated shampoos and gentle cleansers help control it.';
    }

    return isBn
        ? 'SkinAI একজিমা, দাদ (টিনিয়া), খোস-পাঁচড়া, অ্যাটোপিক ডার্মাটাইটিস, কন্টাক্ট ডার্মাটাইটিস, সেবোরিক ডার্মাটাইটিস এবং শ্বেতী রোগ সম্পর্কে প্রাথমিক তথ্য দেয়। নির্দিষ্ট রোগের নাম লিখে জিজ্ঞাসা করুন।'
        : 'SkinAI provides guidance on Eczema, Tinea (Ringworm), Scabies, Atopic Dermatitis, Contact Dermatitis, Seborrheic Dermatitis, and Vitiligo. Ask about any condition or when to see a doctor.';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    final quickPrompts = [
      S.pick(lang, en: 'চিকিৎসা করণীয় কী?', bn: 'চিকিৎসা করণীয় কী?'),
      S.pick(lang, en: 'কখন ডাক্তার দেখাবো?', bn: 'কখন ডাক্তার দেখাবো?'),
      'What is Tinea?',
      'Is Scabies contagious?',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask AI (বাংলা/EN)'),
        actions: [
          IconButton(
            tooltip: S.pick(lang, en: 'Health Info', bn: 'স্বাস্থ্য তথ্য'),
            icon: const Icon(
              Icons.menu_book_outlined,
              color: AppTheme.primaryTeal,
            ),
            onPressed: () => context.push('/health-info'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              children: [
                // Initial AI Welcome Card matching mockup
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryTeal,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          'AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: const Text(
                          'নমস্কার / আসসালামু আলাইকুম! ত্বকের যেকোনো সমস্যা সম্পর্কে বাংলায় বা ইংরেজিতে প্রশ্ন করতে পারেন।\n\n'
                          'Grounded skin screening information based on WHO, NIH & DGHS Bangladesh — ask in Bengali or English.',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.5,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Quick Prompt Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: quickPrompts
                        .map(
                          (q) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              label: Text(
                                q,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: AppTheme.borderLight),
                              onPressed: () => _sendQuestion(q),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Conversation Messages
                ..._messages.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Align(
                      alignment:
                          m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: m.isUser
                              ? AppTheme.primaryTeal
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: m.isUser
                              ? null
                              : Border.all(
                                  color: AppTheme.borderLight,
                                ),
                        ),
                        child: Text(
                          m.text,
                          style: TextStyle(
                            color: m.isUser ? Colors.white : AppTheme.textPrimary,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                if (_sending)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Thinking...',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Input Bar matching mockup
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppTheme.borderLight)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendQuestion,
                      decoration: InputDecoration(
                        hintText: S.pick(
                          lang,
                          en: 'বাংলায় প্রশ্ন লিখুন / Type a question...',
                          bn: 'বাংলায় প্রশ্ন লিখুন / Type a question...',
                        ),
                        hintStyle: const TextStyle(fontSize: 13),
                        prefixIcon: const Icon(
                          Icons.mic_none_rounded,
                          color: AppTheme.textSecondary,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _sending
                          ? null
                          : () => _sendQuestion(_inputController.text),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Icon(Icons.arrow_forward_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
