import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../providers/locale_provider.dart';
import '../../providers/udb_provider.dart';
import '../widgets/app_footer.dart';

class GazetteArchiveView extends StatefulWidget {
  final void Function(int year, int issue) onOpenUdbForIssue;
  final void Function(int year, int issue) onOpenMissingForIssue;

  const GazetteArchiveView({
    super.key,
    required this.onOpenUdbForIssue,
    required this.onOpenMissingForIssue,
  });

  @override
  State<GazetteArchiveView> createState() => _GazetteArchiveViewState();
}

class _GazetteArchiveViewState extends State<GazetteArchiveView> {
  int? _selectedYear;

  @override
  Widget build(BuildContext context) {
    final udb = context.watch<UdbProvider>();
    final loc = context.watch<LocaleProvider>();
    final isDesktop = Responsive.isDesktop(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCardBg : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1);
    final textPri = isDark ? AppColors.darkTextPrimary : AppColors.slate900;
    final textSec = isDark ? AppColors.darkTextSecondary : AppColors.slate600;

    final allIssues = udb.gazetteIssues;
    final issues = _selectedYear == null
        ? allIssues
        : allIssues.where((i) => i.year == _selectedYear).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 12, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.tr(
                              'CID Weekly Gazette Archive (Section 10-Ga)',
                              'সিআইডি সাপ্তাহিক গেজেট আর্কাইভ (১০ম খণ্ড - গ)',
                            ),
                            style: TextStyle(color: textPri, fontSize: 20, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            loc.tr(
                              'Browse ${allIssues.length} weekly gazette issues (2024–2025) • Public identification notices only.',
                              '২০২৪–২০২৫ সালের মোট ${allIssues.length}টি সাপ্তাহিক গেজেট সংখ্যা • শুধুমাত্র জনসাধারণের শনাক্তকরণ বিজ্ঞপ্তি।',
                            ),
                            style: TextStyle(color: textSec, fontSize: 12),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(loc.tr('All (${allIssues.length})', 'সকল (${allIssues.length})')),
                            selected: _selectedYear == null,
                            onSelected: (_) => setState(() => _selectedYear = null),
                          ),
                          ChoiceChip(
                            label: const Text('2025'),
                            selected: _selectedYear == 2025,
                            onSelected: (_) => setState(() => _selectedYear = 2025),
                          ),
                          ChoiceChip(
                            label: const Text('2024'),
                            selected: _selectedYear == 2024,
                            onSelected: (_) => setState(() => _selectedYear = 2024),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 430,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 175,
                  ),
                  itemCount: issues.length,
                  itemBuilder: (context, idx) {
                    final item = issues[idx];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F2646),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${item.year} • ${loc.tr("Issue", "সংখ্যা")} #${item.issue}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                              Text(
                                '${item.startDate} → ${item.endDate}',
                                style: TextStyle(color: textSec, fontSize: 10.5, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _statBadge(
                                '${item.udbCount} ${loc.tr("Dead Bodies", "অজ্ঞাত মৃতদেহ")}',
                                AppColors.redLight,
                                AppColors.redDark,
                              ),
                              _statBadge(
                                '${item.missingCount} ${loc.tr("Missing", "নিখোঁজ ব্যক্তি")}',
                                AppColors.goldLight,
                                AppColors.goldDark,
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: item.udbCount > 0 ? () => widget.onOpenUdbForIssue(item.year, item.issue) : null,
                                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
                                  child: Text(loc.tr('Dead Bodies', 'মৃতদেহ দেখুন'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: item.missingCount > 0 ? () => widget.onOpenMissingForIssue(item.year, item.issue) : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0F2646),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  child: Text(loc.tr('Missing', 'নিখোঁজ দেখুন'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 40),
                const AppFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBadge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
