import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/missing_person_record.dart';
import '../../providers/locale_provider.dart';
import '../../providers/udb_provider.dart';
import '../widgets/app_footer.dart';
import '../widgets/contact_action_pill.dart';
import '../widgets/udb_image.dart';

class MissingPersonsView extends StatefulWidget {
  final int? initialYear;
  final int? initialIssue;
  final ValueChanged<MissingPersonRecord>? onFindMatches;

  const MissingPersonsView({
    super.key,
    this.initialYear,
    this.initialIssue,
    this.onFindMatches,
  });

  @override
  State<MissingPersonsView> createState() => _MissingPersonsViewState();
}

class _MissingPersonsViewState extends State<MissingPersonsView> {
  final _searchController = TextEditingController();
  String _keywords = '';
  String? _division;
  String? _gender;
  int? _year;
  int? _issue;
  int _currentPage = 1;
  static const int _pageSize = 24;

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear;
    _issue = widget.initialIssue;
  }

  @override
  void didUpdateWidget(MissingPersonsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialYear != oldWidget.initialYear || widget.initialIssue != oldWidget.initialIssue) {
      _year = widget.initialYear;
      _issue = widget.initialIssue;
      _currentPage = 1;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

    final filtered = udb.filterMissingPersons(
      keywords: _keywords,
      division: _division,
      gender: _gender,
      year: _year,
      issue: _issue,
    );

    final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 999);
    final safePage = _currentPage.clamp(1, totalPages);
    final paged = filtered.skip((safePage - 1) * _pageSize).take(_pageSize).toList();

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
                // Header Card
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
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.goldLight,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.gold),
                                ),
                                child: Text(
                                  loc.tr('CIB SECTION 10(গ) REGISTRY', 'সিআইবি গেজেট ১০(গ) তালিকা'),
                                  style: const TextStyle(color: AppColors.goldDark, fontSize: 10, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${filtered.length} ${loc.tr("Records", "টি রেকর্ড")}',
                                style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            loc.tr(
                              'Missing Persons Directory (নিখোঁজ ব্যক্তি তালিকা)',
                              'নিখোঁজ ব্যক্তি তালিকা (Missing Persons Directory)',
                            ),
                            style: TextStyle(color: textPri, fontSize: 20, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            loc.tr(
                              'Verified missing person notices from Bangladesh Police CID Weekly Gazettes (2024–2025).',
                              'বাংলাদেশ পুলিশ সিআইডি সাপ্তাহিক গেজেট (২০২৪–২০২৫) থেকে সংকলিত নিখোঁজ ব্যক্তিদের তথ্য।',
                            ),
                            style: TextStyle(color: textSec, fontSize: 12),
                          ),
                        ],
                      ),
                      if (_year != null || _issue != null || _division != null || _gender != null || _keywords.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _keywords = '';
                              _division = null;
                              _gender = null;
                              _year = null;
                              _issue = null;
                              _currentPage = 1;
                            });
                          },
                          icon: const Icon(Icons.refresh, size: 15),
                          label: Text(loc.tr('Reset Filters', 'ফিল্টার মুছুন')),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Filter Controls Bar
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: isDesktop ? 320 : double.infinity,
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() {
                            _keywords = v;
                            _currentPage = 1;
                          }),
                          decoration: InputDecoration(
                            hintText: loc.tr('Search name, address, GD, clothing...', 'নাম, ঠিকানা, জিডি বা পোশাক লিখুন...'),
                            prefixIcon: const Icon(Icons.search, size: 18),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                      DropdownButton<int?>(
                        value: _year,
                        hint: Text(loc.tr('Year', 'সাল')),
                        items: [
                          DropdownMenuItem(value: null, child: Text(loc.tr('All Years', 'সকল সাল'))),
                          const DropdownMenuItem(value: 2025, child: Text('2025')),
                          const DropdownMenuItem(value: 2024, child: Text('2024')),
                        ],
                        onChanged: (v) => setState(() {
                          _year = v;
                          _issue = null;
                          _currentPage = 1;
                        }),
                      ),
                      DropdownButton<String?>(
                        value: _division,
                        hint: Text(loc.tr('Division', 'বিভাগ')),
                        items: [
                          DropdownMenuItem(value: null, child: Text(loc.tr('All Divisions', 'সকল বিভাগ'))),
                          ...AppConstants.divisions.map((d) => DropdownMenuItem(value: d, child: Text(d))),
                        ],
                        onChanged: (v) => setState(() {
                          _division = v;
                          _currentPage = 1;
                        }),
                      ),
                      DropdownButton<String?>(
                        value: _gender,
                        hint: Text(loc.tr('Gender', 'লিঙ্গ')),
                        items: [
                          DropdownMenuItem(value: null, child: Text(loc.tr('All Genders', 'সকল'))),
                          DropdownMenuItem(value: 'Male', child: Text(loc.tr('Male', 'পুরুষ'))),
                          DropdownMenuItem(value: 'Female', child: Text(loc.tr('Female', 'মহিলা'))),
                        ],
                        onChanged: (v) => setState(() {
                          _gender = v;
                          _currentPage = 1;
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Cards Grid
                if (paged.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Center(
                      child: Text(
                        loc.tr('No matching missing person records found.', 'কোনো নিখোঁজ ব্যক্তির তথ্য পাওয়া যায়নি।'),
                        style: TextStyle(color: textSec, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 430,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 220,
                    ),
                    itemCount: paged.length,
                    itemBuilder: (context, index) => _buildMissingCard(paged[index], cardBg, borderColor, textPri, textSec, loc),
                  ),

                if (totalPages > 1) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Text(
                          loc.tr(
                            'Page $safePage of $totalPages (${filtered.length} missing persons)',
                            'পৃষ্ঠা $safePage / $totalPages (মোট ${filtered.length} জন নিখোঁজ)',
                          ),
                          style: TextStyle(color: textSec, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OutlinedButton.icon(
                              onPressed: safePage > 1 ? () => setState(() => _currentPage = safePage - 1) : null,
                              icon: const Icon(Icons.chevron_left, size: 16),
                              label: Text(loc.tr('Previous', 'পূর্ববর্তী')),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: safePage < totalPages ? () => setState(() => _currentPage = safePage + 1) : null,
                              icon: const Icon(Icons.chevron_right, size: 16),
                              label: Text(loc.tr('Next', 'পরবর্তী')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 40),
                const AppFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMissingCard(
    MissingPersonRecord m,
    Color cardBg,
    Color borderColor,
    Color textPri,
    Color textSec,
    LocaleProvider loc,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showDetailDialog(m, loc),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 86,
                      height: 112,
                      color: AppColors.slate100,
                      child: m.photoUrl != null
                          ? UdbImage(
                              url: m.photoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(Icons.person, size: 36, color: AppColors.slate400),
                            )
                          : const Icon(Icons.person, size: 36, color: AppColors.slate400),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.goldLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                loc.tr('MISSING', 'নিখোঁজ'),
                                style: const TextStyle(color: AppColors.goldDark, fontSize: 9.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                            Text(
                              '${m.gazetteYear} • #${m.gazetteIssue}',
                              style: TextStyle(color: textSec, fontSize: 10, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          m.name,
                          style: TextStyle(color: textPri, fontSize: 14, fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${m.gender == "Male" ? loc.tr("Male", "পুরুষ") : loc.tr("Female", "মহিলা")} • ${m.age} ${loc.tr("yrs", "বছর")} • ${m.heightText}',
                          style: TextStyle(color: textSec, fontSize: 11, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '📅 ${m.dateMissing} • ${m.thana}, ${m.district}',
                          style: TextStyle(color: textSec, fontSize: 10.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '👕 ${m.clothing}',
                          style: TextStyle(color: textPri, fontSize: 10.5),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Divider(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      m.referenceNo,
                      style: const TextStyle(color: AppColors.primary, fontSize: 10.5, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ContactActionPill.phone(
                    label: m.officerPhone,
                    target: m.officerPhone,
                    fontSize: 10,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetailDialog(MissingPersonRecord m, LocaleProvider loc) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 740),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (m.photoUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 100,
                          height: 125,
                          child: UdbImage(url: m.photoUrl!, fit: BoxFit.cover),
                        ),
                      ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.referenceNo, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(m.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                          if (m.guardianName.isNotEmpty) Text(m.guardianName, style: const TextStyle(fontSize: 12, color: AppColors.slate600)),
                          const SizedBox(height: 6),
                          Text('Gazette ${m.gazetteYear} • Issue #${m.gazetteIssue} • Page ${m.gazettePageNo}', style: const TextStyle(fontSize: 11, color: AppColors.goldDark, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
                const Divider(height: 24),
                _detailRow(loc.tr('Source / GD Ref', 'সূত্র ও জিডি'), m.gdCaseReference),
                _detailRow(loc.tr('Address', 'ঠিকানা'), m.address),
                _detailRow(loc.tr('Missing Date & Time', 'হারানোর তারিখ ও সময়'), '${m.dateMissing} (${m.missingDateTime})'),
                _detailRow(loc.tr('Last Seen Location', 'সর্বশেষ অবস্থান'), m.lastSeenLocation),
                _detailRow(loc.tr('Age / Gender / Height', 'বয়স, লিঙ্গ ও উচ্চতা'), '${m.age} yrs • ${m.gender} • ${m.heightText}'),
                _detailRow(loc.tr('Complexion & Build', 'গায়ের রং ও গড়ন'), '${m.complexion} • ${m.bodyBuild}'),
                _detailRow(loc.tr('Hair & Eye Color', 'চুল ও চোখ'), '${m.hair} • ${m.eyeColor}'),
                _detailRow(loc.tr('Clothing', 'পোশাক'), m.clothing),
                if (m.dialect.isNotEmpty) _detailRow(loc.tr('Dialect', 'আঞ্চলিক ভাষা'), m.dialect),
                _detailRow(loc.tr('Special Marks', 'বিশেষ চিহ্ন'), m.specialMarks),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primaryBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.contactInstruction, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      ContactActionPill.phone(
                        label: '${loc.tr("Call Officer / Thana", "থানা / কর্মকর্তাকে কল করুন")}: ${m.officerPhone}',
                        target: m.officerPhone,
                        isEmergency: true,
                      ),
                      if (widget.onFindMatches != null) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              widget.onFindMatches!(m);
                            },
                            icon: const Icon(Icons.compare_arrows_rounded, size: 16),
                            label: Text(
                              loc.tr(
                                'Search Matching Dead Bodies (${m.gender}, ${m.division})',
                                'সম্ভাব্য অজ্ঞাত মৃতদেহের সাথে মিল খুঁজুন (${m.division})',
                              ),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F2646),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.slate600)),
          ),
          Expanded(
            child: Text(value.isNotEmpty ? value : '-', style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
