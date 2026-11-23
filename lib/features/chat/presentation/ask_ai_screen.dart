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
    this.isNotice = false,
  });

  final bool isUser;
  final String text;
  final bool isNotice;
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
                    en: 'No answer returned from the server.',
                    bn: 'সার্ভার থেকে কোনো উত্তর পাওয়া যায়নি।',
                  ),
          ),
        );
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final status = e.response?.statusCode;
      final notice = status == 404
          ? S.pick(
              lang,
              en: 'The /api/chat endpoint (RAG assistant) is defined in the split-frontend branch and is not yet deployed on the live server. You can browse the grounded 7-condition guide in Health Info.',
              bn: 'লাইভ সার্ভারে এখনো /api/chat (RAG সহকারী) চালু করা হয়নি। আপনি স্বাস্থ্য তথ্য বিভাগে ৭টি চর্মরোগের বিস্তারিত নির্দেশিকা দেখতে পারেন।',
            )
          : S.pick(
              lang,
              en: 'Unable to reach the AI assistant right now. Please check your internet connection.',
              bn: 'এই মুহূর্তে এআই সহকারীর সাথে সংযোগ করা যাচ্ছে না। আপনার ইন্টারনেট সংযোগ পরীক্ষা করুন।',
            );
      setState(() {
        _messages.add(
          _ChatMessage(isUser: false, text: notice, isNotice: true),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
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
                              : (m.isNotice
                                  ? const Color(0xFFFFFBEB)
                                  : Colors.white),
                          borderRadius: BorderRadius.circular(16),
                          border: m.isUser
                              ? null
                              : Border.all(
                                  color: m.isNotice
                                      ? const Color(0xFFF6E05E)
                                      : AppTheme.borderLight,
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
