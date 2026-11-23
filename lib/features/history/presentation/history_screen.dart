import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/status_badge.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_history_store.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final history = ref.watch(screeningHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.pick(lang, en: 'Screening History', bn: 'স্ক্রিনিং হিস্ট্রি'),
        ),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              tooltip: S.pick(lang, en: 'Clear history', bn: 'হিস্ট্রি মুছুন'),
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(
                      S.pick(
                        lang,
                        en: 'Clear Screening History?',
                        bn: 'স্ক্রিনিং হিস্ট্রি মুছে ফেলবেন?',
                      ),
                    ),
                    content: Text(
                      S.pick(
                        lang,
                        en: 'This removes local screening records from this device.',
                        bn: 'এটি আপনার ডিভাইস থেকে স্থানীয় স্ক্রিনিং তথ্য মুছে ফেলবে।',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(S.pick(lang, en: 'Cancel', bn: 'বাতিল')),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(S.pick(lang, en: 'Clear', bn: 'মুছুন')),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(screeningHistoryProvider.notifier).clearAll();
                }
              },
            ),
        ],
      ),
      body: history.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.history_toggle_off_rounded,
                      size: 56,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      S.pick(
                        lang,
                        en: 'No screening history yet',
                        bn: 'এখনো কোনো স্ক্রিনিং হিস্ট্রি নেই',
                      ),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      S.pick(
                        lang,
                        en: 'Your screening summaries will appear here. Raw skin photos are never saved on your device.',
                        bn: 'আপনার স্ক্রিনিং ফলাফলের সারসংক্ষেপ এখানে দেখা যাবে। কোনো মূল ছবি ডিভাইসে সংরক্ষণ করা হয় না।',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/screen/capture'),
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: Text(
                        S.pick(
                          lang,
                          en: 'Start Skin Screening',
                          bn: 'স্ক্রিনিং শুরু করুন',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: history.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = history[index];
                final pct = (item.confidence * 100).toStringAsFixed(1);
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    title: Text(
                      lang == AppLanguage.bn
                          ? item.diseaseBn
                          : item.displayDiseaseEn,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 3),
                        Text(
                          '${DateFormat('dd MMM yyyy, hh:mm a').format(item.createdAt.toLocal())} · $pct%',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        if (item.caseId != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              'Case: ${item.caseId} (${item.doctorReview?.status ?? "pending"})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.primaryBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    trailing: StatusBadge(
                      label: item.urgencyLabel,
                      color: AppTheme.colorForTier(item.tier),
                    ),
                    onTap: () =>
                        context.push('/history/${item.localId}', extra: item),
                  ),
                );
              },
            ),
    );
  }
}
