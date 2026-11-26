import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/services/offline/offline_model_manager.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final offlineState = ref.watch(offlineModelProvider);
    final offlineNotifier = ref.read(offlineModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(S.pick(lang, en: 'Profile & Settings', bn: 'প্রোফাইল ও সেটিংস')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Language Switch
          Card(
            child: ListTile(
              leading: const Icon(Icons.translate_rounded,
                  color: AppTheme.primaryTeal),
              title: Text(
                S.pick(lang, en: 'App Language', bn: 'অ্যাপের ভাষা'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                lang == AppLanguage.en ? 'English' : 'বাংলা (Bengali)',
              ),
              trailing: Switch(
                value: lang == AppLanguage.bn,
                activeThumbColor: AppTheme.primaryTeal,
                onChanged: (_) => ref.read(languageProvider.notifier).toggle(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Online / Offline Screening Mode
          _OfflineModeCard(
            lang: lang,
            state: offlineState,
            notifier: offlineNotifier,
          ),
          const SizedBox(height: 12),

          // Upcoming Features
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick(
                      lang,
                      en: 'Upcoming Features',
                      bn: 'আসন্ন সুবিধাসমূহ',
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _UnavailableTile(
                    icon: Icons.picture_as_pdf_outlined,
                    title: S.pick(
                      lang,
                      en: 'PDF Referral Report',
                      bn: 'পিডিএফ রেফারেল রিপোর্ট',
                    ),
                  ),
                  _UnavailableTile(
                    icon: Icons.mic_none_rounded,
                    title: S.pick(
                      lang,
                      en: 'Bengali Voice Symptom Assistant',
                      bn: 'বাংলা ভয়েস লক্ষণ সহকারী',
                    ),
                  ),
                  _UnavailableTile(
                    icon: Icons.video_call_outlined,
                    title: S.pick(
                      lang,
                      en: 'Telemedicine (DocTime) Booking',
                      bn: 'টেলিমেডিসিন বুকিং',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded,
                  color: AppTheme.primaryBlue),
              title: Text(
                S.pick(lang, en: 'About SkinAI Bangladesh', bn: 'SkinAI সম্পর্কে'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/about'),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnavailableTile extends StatelessWidget {
  const _UnavailableTile({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppTheme.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.scaffoldBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: const Text(
              'Unavailable',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineModeCard extends StatelessWidget {
  const _OfflineModeCard({
    required this.lang,
    required this.state,
    required this.notifier,
  });

  final AppLanguage lang;
  final OfflineModelState state;
  final OfflineModelNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final isOffline = state.mode == ScreeningMode.offline;
    final pct = (state.downloadProgress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.offline_bolt_outlined,
                  color: AppTheme.primaryTeal,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.pick(
                      lang,
                      en: 'Screening Mode',
                      bn: 'স্ক্রিনিং মোড',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.softTealBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOffline
                        ? S.pick(lang, en: 'Offline', bn: 'অফলাইন')
                        : S.pick(lang, en: 'Online', bn: 'অনলাইন'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryTeal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              isOffline
                  ? S.pick(
                      lang,
                      en: 'Running AI screening directly on your device without internet.',
                      bn: 'ইন্টারনেট ছাড়াই সরাসরি আপনার ফোনে এআই স্ক্রিনিং চলছে।',
                    )
                  : S.pick(
                      lang,
                      en: 'Uses internet to keep app size small. Download the offline pack below if you need scanning without Wi-Fi or mobile data.',
                      bn: 'অ্যাপের সাইজ ছোট রাখতে ইন্টারনেট ব্যবহার হয়। ওয়াই-ফাই বা মোবাইল ডেটা ছাড়া ব্যবহার করতে চাইলে নিচের অফলাইন প্যাক ডাউনলোড করুন।',
                    ),
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<ScreeningMode>(
              segments: [
                ButtonSegment(
                  value: ScreeningMode.online,
                  icon: const Icon(Icons.wifi_rounded, size: 18),
                  label: Text(S.pick(lang, en: 'Online', bn: 'অনলাইন')),
                ),
                ButtonSegment(
                  value: ScreeningMode.offline,
                  enabled: state.canUseOffline,
                  icon: const Icon(Icons.download_done_rounded, size: 18),
                  label: Text(S.pick(lang, en: 'Offline', bn: 'অফলাইন')),
                ),
              ],
              selected: {state.mode},
              onSelectionChanged: (selected) {
                if (selected.isNotEmpty) {
                  notifier.setMode(selected.first);
                }
              },
            ),
            const SizedBox(height: 12),
            if (state.isDownloading) ...[
              LinearProgressIndicator(
                value: state.downloadProgress > 0 ? state.downloadProgress : null,
                color: AppTheme.primaryTeal,
                backgroundColor: AppTheme.softTealBg,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    S.pick(
                      lang,
                      en: 'Downloading offline AI pack ($pct%)...',
                      bn: 'অফলাইন এআই প্যাক ডাউনলোড হচ্ছে ($pct%)...',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: notifier.cancelDownload,
                    child: Text(S.pick(lang, en: 'Cancel', bn: 'বাতিল')),
                  ),
                ],
              ),
            ] else if (state.isDownloaded) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      S.pick(
                        lang,
                        en: 'Offline AI pack ready (${state.formattedSizeMb})',
                        bn: 'অফলাইন এআই প্যাক প্রস্তুত (${state.formattedSizeMb})',
                      ),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: notifier.deleteOfflinePack,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(S.pick(lang, en: 'Remove', bn: 'মুছুন')),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: notifier.downloadOfflinePack,
                  icon: const Icon(Icons.download_for_offline_outlined, size: 18),
                  label: Text(
                    S.pick(
                      lang,
                      en: 'Download Offline AI Pack',
                      bn: 'অফলাইন এআই প্যাক ডাউনলোড করুন',
                    ),
                  ),
                ),
              ),
            ],
            if (state.errorMessageEn != null) ...[
              const SizedBox(height: 8),
              Text(
                lang == AppLanguage.bn
                    ? (state.errorMessageBn ?? state.errorMessageEn!)
                    : state.errorMessageEn!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.tierUrgent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
