import 'package:flutter/material.dart';
import 'package:skinai_bangladesh/core/constants/app_constants.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

/// Compact district selector that opens a clean, searchable scrollable sheet
/// instead of a full-screen dropdown menu.
class DistrictPickerField extends StatelessWidget {
  const DistrictPickerField({
    super.key,
    required this.selectedDistrict,
    required this.onChanged,
    required this.lang,
  });

  final String selectedDistrict;
  final ValueChanged<String> onChanged;
  final AppLanguage lang;

  Future<void> _openSheet(BuildContext context) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _DistrictSheet(
        selectedDistrict: selectedDistrict,
        lang: lang,
      ),
    );
    if (chosen != null) {
      onChanged(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openSheet(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppTheme.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 19,
              color: AppTheme.primaryTeal,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                selectedDistrict,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _DistrictSheet extends StatefulWidget {
  const _DistrictSheet({
    required this.selectedDistrict,
    required this.lang,
  });

  final String selectedDistrict;
  final AppLanguage lang;

  @override
  State<_DistrictSheet> createState() => _DistrictSheetState();
}

class _DistrictSheetState extends State<_DistrictSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = AppConstants.bangladeshDistricts
        .where((d) => d.toLowerCase().contains(_query.trim().toLowerCase()))
        .toList();

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.56,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick(
                      widget.lang,
                      en: 'Select District',
                      bn: 'জেলা নির্বাচন করুন',
                    ),
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    autofocus: false,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: S.pick(
                        widget.lang,
                        en: 'Search district...',
                        bn: 'জেলা খুঁজুন...',
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      filled: true,
                      fillColor: AppTheme.surfaceAlt,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final d = filtered[index];
                  final isSelected = d == widget.selectedDistrict;
                  return ListTile(
                    dense: true,
                    title: Text(
                      d,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppTheme.primaryTeal
                            : AppTheme.textPrimary,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.primaryTeal,
                            size: 20,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, d),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
