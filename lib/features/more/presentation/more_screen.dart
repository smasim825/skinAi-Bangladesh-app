import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

/// "More" tab featuring UI previews of future roadmap & business model
/// sections from the SkinAI Bangladesh website:
///   1. DocTime Handoff (Phase 1 Partner Preview)
///   2. Phase 2 — Dermatologist Booking (UI Preview)
///   3. Impact & Business Model (Unit Economics & Freemium)
class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
  int _sectionIndex = 0; // 0 = DocTime, 1 = Phase 2, 2 = Impact
  int _selectedDoctorIndex = 0;
  int _selectedDateIndex = 0;
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

  static const _doctors = [
    (
      nameBn: 'ডা. নুসরাত জাহান',
      nameEn: 'Dr. Nusrat Jahan',
      cred: 'MBBS, DDV (Dermatology)',
      hospital: 'Chattogram Medical College',
      fee: '৳500',
    ),
    (
      nameBn: 'ডা. ফারহান আহমেদ',
      nameEn: 'Dr. Farhan Ahmed',
      cred: 'MBBS, FCPS (Dermatology)',
      hospital: 'Dhaka Medical College',
      fee: '৳700',
    ),
    (
      nameBn: 'ডা. তাসনিম রহমান',
      nameEn: 'Dr. Tasnim Rahman',
      cred: 'MBBS, MD (Skin & VD)',
      hospital: 'Rajshahi Medical College',
      fee: '৳500',
    ),
    (
      nameBn: 'ডা. কামাল হোসেন',
      nameEn: 'Dr. Kamal Hossain',
      cred: 'MBBS, DDV',
      hospital: 'Khulna Medical College',
      fee: '৳450',
    ),
    (
      nameBn: 'ডা. সাদিয়া আফরিন',
      nameEn: 'Dr. Sadia Afrin',
      cred: 'MBBS, FCPS',
      hospital: 'Sylhet MAG Osmani MCH',
      fee: '৳550',
    ),
    (
      nameBn: 'ডা. তানভীর চৌধুরী',
      nameEn: 'Dr. Tanvir Chowdhury',
      cred: 'MBBS, MD',
      hospital: 'Mymensingh Medical College',
      fee: '৳500',
    ),
  ];

  static const _dates = ['23 Nov', '24 Nov', '25 Nov', '26 Nov', '27 Nov'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(S.pick(lang, en: 'More & Roadmap', bn: 'আরও ও রোডম্যাপ')),
        actions: [
          IconButton(
            tooltip: S.pick(lang, en: 'History', bn: 'হিস্ট্রি'),
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/history'),
          ),
          IconButton(
            tooltip: S.pick(lang, en: 'Settings', bn: 'সেটিংস'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: Column(
        children: [
          // 3-tab segmented switcher matching website tabs
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Row(
                children: [
                  _TopTab(
                    label: 'DocTime',
                    icon: Icons.add_box_outlined,
                    selected: _sectionIndex == 0,
                    onTap: () => setState(() => _sectionIndex = 0),
                  ),
                  _TopTab(
                    label: 'Phase 2',
                    icon: Icons.public_rounded,
                    selected: _sectionIndex == 1,
                    onTap: () => setState(() => _sectionIndex = 1),
                  ),
                  _TopTab(
                    label: 'Impact',
                    icon: Icons.bar_chart_rounded,
                    selected: _sectionIndex == 2,
                    onTap: () => setState(() => _sectionIndex = 2),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderLight),
          Expanded(
            child: IndexedStack(
              index: _sectionIndex,
              children: [
                _buildDocTimeTab(lang),
                _buildPhase2Tab(lang),
                _buildImpactTab(lang),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 1. DocTime Handoff (UI Preview) ---
  Widget _buildDocTimeTab(AppLanguage lang) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryTeal,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Hand off to a real doctor — via DocTime',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'UI PREVIEW',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Phase 1 launch partner. The AI referral PDF travels with the patient so the DocTime dermatologist sees your AI + diagnosis upfront.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Icon(
                  Icons.medical_information_outlined,
                  size: 40,
                  color: AppTheme.primaryTeal,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Complete screening first',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'প্রথমে Scan ট্যাবে স্ক্রিনিং সম্পন্ন করুন',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Run a skin + triage screening in Scan, then return here once DocTime tele-handoff API integration is live.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => context.go('/screen/capture'),
                  icon: const Icon(Icons.center_focus_strong_rounded, size: 19),
                  label: Text(
                    S.pick(
                      lang,
                      en: 'Go to Scan',
                      bn: 'স্ক্যান ট্যাবে যান',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.local_hospital_outlined,
              color: AppTheme.primaryTeal,
            ),
            title: const Text(
              'Nearest Hospitals & Clinics · নিকটস্থ হাসপাতাল',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: const Text(
              'Live OpenStreetMap + DGHS directory',
              style: TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/hospitals'),
          ),
        ),
      ],
    );
  }

  // --- 2. Phase 2 — Doctor Booking (UI Preview) ---
  Widget _buildPhase2Tab(AppLanguage lang) {
    final selectedDoc = _doctors[_selectedDoctorIndex];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'PHASE 2 · ROADMAP',
                      style: TextStyle(
                        color: Color(0xFFFBBF24),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Our own dermatologist network',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Private network (Faridpur & Rangpur Medical College Hospitals). UI preview for future Phase 2 booking.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Doctor Booking · অ্যাপয়েন্টমেন্ট',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose a Dermatologist (BMDC Registered):',
          style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 10),
        ...List.generate(_doctors.length, (i) {
          final doc = _doctors[i];
          final selected = i == _selectedDoctorIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => setState(() => _selectedDoctorIndex = i),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.softTealBg : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color:
                        selected ? AppTheme.primaryTeal : AppTheme.borderLight,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                '★★★★★ ',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.softTealBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'BMDC',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryTealDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            doc.nameBn,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '${doc.nameEn} · ${doc.cred}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            '${doc.hospital} · ${doc.fee}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryTealDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected
                          ? AppTheme.primaryTeal
                          : AppTheme.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        const Text(
          'Select Date',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_dates.length, (i) {
            final selected = i == _selectedDateIndex;
            return ChoiceChip(
              label: Text(_dates[i]),
              selected: selected,
              selectedColor: AppTheme.primaryTeal,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
              onSelected: (_) => setState(() => _selectedDateIndex = i),
            );
          }),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'YOUR NAME',
                  hintText: 'Rahim',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'MOBILE NUMBER',
                  hintText: '01XXXXXXXXX',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  S.pick(
                    lang,
                    en: 'Preview only: ${selectedDoc.nameEn} on ${_dates[_selectedDateIndex]} — online booking coming soon.',
                    bn: 'এটি শুধুমাত্র প্রিভিউ: ${selectedDoc.nameBn} (${_dates[_selectedDateIndex]}) — অনলাইন বুকিং শীঘ্রই চালু হবে।',
                  ),
                ),
              ),
            );
          },
          icon: const Icon(Icons.calendar_today_rounded, size: 18),
          label: const Text('Confirm Appointment · নিশ্চিত করুন'),
        ),
      ],
    );
  }

  // --- 3. Impact & Business Model (UI Preview) ---
  Widget _buildImpactTab(AppLanguage lang) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryTeal,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Impact, Ethics & Roadmap',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'How SkinAI Bangladesh sustains itself, the safeguards behind every prediction, and how the diaspora can fund it.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Business Model & Sustainability',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryTealDark,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Text(
                      'Patient subscription · Freemium',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'PATIENT CHOICE',
                      style: TextStyle(
                        color: AppTheme.primaryTealDark,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '50 free app screenings, or ৳1/day Banglalink AppLink SMS pass (Pro: ৳300/mo).',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.75,
                children: const [
                  _MetricBox(
                    eyebrow: 'BANGLALINK APPLINK',
                    value: '৳1 / day',
                    caption: 'SMS & Subscription (21213)',
                  ),
                  _MetricBox(
                    eyebrow: 'PRO · MONTHLY',
                    value: '৳300 / mo',
                    caption: 'Unlimited app + 50 free',
                  ),
                  _MetricBox(
                    eyebrow: 'REFERRAL DOC',
                    value: '4x / yr',
                    caption: 'PDF + WhatsApp',
                  ),
                  _MetricBox(
                    eyebrow: 'EMERGENCY',
                    value: 'Always free',
                    caption: 'Tier 3 never paywalled',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Unit Economics',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: const [
              _EconRow(
                label: 'Marginal inference cost',
                value: '~\$0.0002 / screening (INT8 CPU)',
              ),
              Divider(height: 1, color: AppTheme.borderLight),
              _EconRow(
                label: 'Hosting baseline',
                value: '~\$0 / month on HF Spaces CPU Basic',
              ),
              Divider(height: 1, color: AppTheme.borderLight),
              _EconRow(
                label: 'Subscription ARPU',
                value: '৳300 / mo (~\$2.50) · gross margin > 90%',
              ),
              Divider(height: 1, color: AppTheme.borderLight),
              _EconRow(
                label: 'Emergency & free tier',
                value: 'Tier 3 + first 50 screenings cross-subsidised',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopTab extends StatelessWidget {
  const _TopTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppTheme.primaryTeal : AppTheme.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      selected ? AppTheme.textPrimary : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.eyebrow,
    required this.value,
    required this.caption,
  });

  final String eyebrow;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            eyebrow,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _EconRow extends StatelessWidget {
  const _EconRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
