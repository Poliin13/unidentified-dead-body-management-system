import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/udb_record.dart';
import '../models/missing_person_record.dart';
import '../models/official_access_request.dart';
import '../models/citizen_report.dart';
import '../models/citizen_tip.dart';
import '../core/constants/mock_data.dart';

enum UdbSortOption {
  dateDesc,
  dateAsc,
  ageAsc,
  ageDesc,
  heightDesc,
  referenceAsc,
}

extension UdbSortOptionExtension on UdbSortOption {
  String get label {
    switch (this) {
      case UdbSortOption.dateDesc:
        return 'Recovery Date (Newest First)';
      case UdbSortOption.dateAsc:
        return 'Recovery Date (Oldest First)';
      case UdbSortOption.ageAsc:
        return 'Estimated Age (Youngest First)';
      case UdbSortOption.ageDesc:
        return 'Estimated Age (Oldest First)';
      case UdbSortOption.heightDesc:
        return 'Height (Tallest First)';
      case UdbSortOption.referenceAsc:
        return 'Reference No. (A-Z)';
    }
  }
}

class UdbFilterParams {
  final String? keywords;
  final String? gender;
  final String? ageGroup;
  final int? minAge;
  final int? maxAge;
  final int? minHeight;
  final int? maxHeight;
  final String? complexion;
  final String? clothingKeyword;
  final bool? hasPhotosOnly;
  final String? dateFrom;
  final String? dateTo;
  final String? division;
  final String? district;
  final String? thana;
  final String? status;
  final bool? hasFingerprint;
  final bool? hasDna;
  final String? agency; // 'all', 'CID', 'DMP', 'PBI', 'RAB', 'Railway', 'Highway'
  final String? quickPreset; // 'all', 'withDna', 'withAfis', 'recent', 'floater', 'skeletal'
  final int? gazetteYear;
  final int? gazetteIssue;
  final UdbSortOption sortOption;

  const UdbFilterParams({
    this.keywords,
    this.gender,
    this.ageGroup,
    this.minAge,
    this.maxAge,
    this.minHeight,
    this.maxHeight,
    this.complexion,
    this.clothingKeyword,
    this.hasPhotosOnly,
    this.dateFrom,
    this.dateTo,
    this.division,
    this.district,
    this.thana,
    this.status,
    this.hasFingerprint,
    this.hasDna,
    this.agency,
    this.quickPreset,
    this.gazetteYear,
    this.gazetteIssue,
    this.sortOption = UdbSortOption.dateDesc,
  });

  UdbFilterParams copyWith({
    String? keywords,
    String? gender,
    String? ageGroup,
    int? minAge,
    int? maxAge,
    int? minHeight,
    int? maxHeight,
    String? complexion,
    String? clothingKeyword,
    bool? hasPhotosOnly,
    String? dateFrom,
    String? dateTo,
    String? division,
    String? district,
    String? thana,
    String? status,
    bool? hasFingerprint,
    bool? hasDna,
    String? agency,
    String? quickPreset,
    int? gazetteYear,
    int? gazetteIssue,
    UdbSortOption? sortOption,
  }) {
    return UdbFilterParams(
      keywords: keywords ?? this.keywords,
      gender: gender ?? this.gender,
      ageGroup: ageGroup ?? this.ageGroup,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      minHeight: minHeight ?? this.minHeight,
      maxHeight: maxHeight ?? this.maxHeight,
      complexion: complexion ?? this.complexion,
      clothingKeyword: clothingKeyword ?? this.clothingKeyword,
      hasPhotosOnly: hasPhotosOnly ?? this.hasPhotosOnly,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      division: division ?? this.division,
      district: district ?? this.district,
      thana: thana ?? this.thana,
      status: status ?? this.status,
      hasFingerprint: hasFingerprint ?? this.hasFingerprint,
      hasDna: hasDna ?? this.hasDna,
      agency: agency ?? this.agency,
      quickPreset: quickPreset ?? this.quickPreset,
      gazetteYear: gazetteYear ?? this.gazetteYear,
      gazetteIssue: gazetteIssue ?? this.gazetteIssue,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  bool get isEmpty =>
      (keywords == null || keywords!.trim().isEmpty) &&
      (gender == null || gender!.isEmpty) &&
      (ageGroup == null || ageGroup!.isEmpty) &&
      minAge == null &&
      maxAge == null &&
      minHeight == null &&
      maxHeight == null &&
      (complexion == null || complexion!.isEmpty) &&
      (clothingKeyword == null || clothingKeyword!.trim().isEmpty) &&
      hasPhotosOnly != true &&
      (dateFrom == null || dateFrom!.isEmpty) &&
      (dateTo == null || dateTo!.isEmpty) &&
      (division == null || division!.isEmpty) &&
      (district == null || district!.isEmpty) &&
      (thana == null || thana!.isEmpty) &&
      (status == null || status!.isEmpty) &&
      hasFingerprint != true &&
      hasDna != true &&
      (agency == null || agency == 'all' || agency!.isEmpty) &&
      (quickPreset == null || quickPreset == 'all' || quickPreset!.isEmpty) &&
      gazetteYear == null &&
      gazetteIssue == null;
}

class UdbRepository {
  final List<UdbRecord> _records = MockData.getInitialRecords();
  final List<MissingPersonRecord> _missingPersons = [];
  final List<OfficialAccessRequest> _requests = MockData.getInitialRequests();
  final List<CitizenReport> _citizenReports = MockData.getInitialCitizenReports();
  final List<CitizenTip> _tips = [];
  bool _gazetteLoaded = false;

  bool get isGazetteLoaded => _gazetteLoaded;
  List<UdbRecord> getAllRecords() => List.unmodifiable(_records);
  List<MissingPersonRecord> getAllMissingPersons() => List.unmodifiable(_missingPersons);
  List<OfficialAccessRequest> getAllRequests() => List.unmodifiable(_requests);
  List<CitizenReport> getAllCitizenReports() => List.unmodifiable(_citizenReports);
  List<CitizenTip> getAllTips() => List.unmodifiable(_tips);

  Future<void> loadGazetteData() async {
    if (_gazetteLoaded) return;
    try {
      final udbRaw = await rootBundle.loadString('assets/data/gazette_udb_records.json');
      final List<dynamic> udbList = jsonDecode(udbRaw) as List<dynamic>;
      final existingRefs = _records.map((r) => r.referenceNo).toSet();
      for (final item in udbList) {
        final rec = UdbRecord.fromGazetteJson(item as Map<String, dynamic>);
        if (!existingRefs.contains(rec.referenceNo)) {
          _records.add(rec);
          existingRefs.add(rec.referenceNo);
        }
      }

      final mpRaw = await rootBundle.loadString('assets/data/gazette_missing_persons.json');
      final List<dynamic> mpList = jsonDecode(mpRaw) as List<dynamic>;
      for (final item in mpList) {
        _missingPersons.add(MissingPersonRecord.fromJson(item as Map<String, dynamic>));
      }
      _gazetteLoaded = true;
    } catch (_) {
      // Safe fallback in unit tests or environments without bundled assets
    }
  }

  List<MissingPersonRecord> filterMissingPersons({
    String? keywords,
    String? division,
    String? district,
    String? gender,
    int? year,
    int? issue,
  }) {
    return _missingPersons.where((m) {
      if (year != null && m.gazetteYear != year) return false;
      if (issue != null && m.gazetteIssue != issue) return false;
      if (gender != null && gender.isNotEmpty && m.gender.toLowerCase() != gender.toLowerCase()) return false;
      if (division != null && division.isNotEmpty && m.division.toLowerCase() != division.toLowerCase()) return false;
      if (district != null && district.isNotEmpty && m.district.toLowerCase() != district.toLowerCase()) return false;
      if (keywords != null && keywords.trim().isNotEmpty) {
        final q = keywords.trim().toLowerCase();
        final hay = '${m.referenceNo} ${m.name} ${m.guardianName} ${m.address} ${m.thana} ${m.district} ${m.clothing} ${m.lastSeenLocation} ${m.gdCaseReference}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  List<GazetteIssueSummary> getGazetteIssues() {
    final Map<String, GazetteIssueSummary> map = {};
    for (final r in _records) {
      if (r.gazetteYear == null || r.gazetteIssue == null) continue;
      final key = '${r.gazetteYear}-${r.gazetteIssue}';
      final existing = map[key];
      if (existing == null) {
        map[key] = GazetteIssueSummary(
          year: r.gazetteYear!,
          issue: r.gazetteIssue!,
          startDate: r.dateFound,
          endDate: r.dateFound,
          sourcePdf: r.source,
          udbCount: 1,
          missingCount: 0,
        );
      } else {
        map[key] = GazetteIssueSummary(
          year: existing.year,
          issue: existing.issue,
          startDate: existing.startDate,
          endDate: existing.endDate,
          sourcePdf: existing.sourcePdf,
          udbCount: existing.udbCount + 1,
          missingCount: existing.missingCount,
        );
      }
    }
    for (final m in _missingPersons) {
      final key = '${m.gazetteYear}-${m.gazetteIssue}';
      final existing = map[key];
      if (existing == null) {
        map[key] = GazetteIssueSummary(
          year: m.gazetteYear,
          issue: m.gazetteIssue,
          startDate: m.gazetteStartDate,
          endDate: m.gazetteEndDate,
          sourcePdf: m.sourcePdf,
          udbCount: 0,
          missingCount: 1,
        );
      } else {
        map[key] = GazetteIssueSummary(
          year: existing.year,
          issue: existing.issue,
          startDate: m.gazetteStartDate.isNotEmpty ? m.gazetteStartDate : existing.startDate,
          endDate: m.gazetteEndDate.isNotEmpty ? m.gazetteEndDate : existing.endDate,
          sourcePdf: m.sourcePdf.isNotEmpty ? m.sourcePdf : existing.sourcePdf,
          udbCount: existing.udbCount,
          missingCount: existing.missingCount + 1,
        );
      }
    }
    final list = map.values.toList();
    list.sort((a, b) {
      final yCmp = b.year.compareTo(a.year);
      return yCmp != 0 ? yCmp : b.issue.compareTo(a.issue);
    });
    return list;
  }

  List<UdbRecord> filterRecords(UdbFilterParams filters) {
    final list = _records.where((record) {
      if (filters.gender != null && filters.gender!.isNotEmpty) {
        if (record.gender.toLowerCase() != filters.gender!.toLowerCase()) {
          return false;
        }
      }

      if (filters.ageGroup != null && filters.ageGroup!.isNotEmpty) {
        if (record.ageGroup != filters.ageGroup) {
          return false;
        }
      }

      if (filters.division != null && filters.division!.isNotEmpty) {
        if (record.division.toLowerCase() != filters.division!.toLowerCase()) {
          return false;
        }
      }

      if (filters.district != null && filters.district!.isNotEmpty) {
        if (record.district.toLowerCase() != filters.district!.toLowerCase()) {
          return false;
        }
      }

      if (filters.thana != null && filters.thana!.isNotEmpty) {
        if (!record.thana.toLowerCase().contains(filters.thana!.toLowerCase())) {
          return false;
        }
      }

      if (filters.status != null && filters.status!.isNotEmpty) {
        if (record.status != filters.status) {
          return false;
        }
      }

      if (filters.hasFingerprint == true && !record.hasFingerprint) {
        return false;
      }

      if (filters.hasDna == true && !record.hasDna) {
        return false;
      }

      // Law Enforcement Agency Filter
      if (filters.agency != null && filters.agency!.isNotEmpty && filters.agency != 'all') {
        final a = filters.agency!.toLowerCase();
        final matches = record.inputTeam.toLowerCase().contains(a) ||
                        record.recoveryOfficerUnit.toLowerCase().contains(a) ||
                        record.source.toLowerCase().contains(a) ||
                        record.thana.toLowerCase().contains(a);
        if (!matches) {
          return false;
        }
      }

      // ZIPNET Age & Height Ranges
      if (filters.minAge != null && record.estimatedAge < filters.minAge!) {
        return false;
      }

      if (filters.maxAge != null && record.estimatedAge > filters.maxAge!) {
        return false;
      }

      if (filters.minHeight != null && record.heightCm < filters.minHeight!) {
        return false;
      }

      if (filters.maxHeight != null && record.heightCm > filters.maxHeight!) {
        return false;
      }

      // Complexion & Clothing
      if (filters.complexion != null && filters.complexion!.isNotEmpty) {
        if (!record.complexion.toLowerCase().contains(filters.complexion!.toLowerCase())) {
          return false;
        }
      }

      if (filters.clothingKeyword != null && filters.clothingKeyword!.trim().isNotEmpty) {
        final c = filters.clothingKeyword!.trim().toLowerCase();
        if (!record.clothing.toLowerCase().contains(c) && !record.personalBelongings.toLowerCase().contains(c)) {
          return false;
        }
      }

      // Images filter (ZIPNET "Select Images")
      if (filters.hasPhotosOnly == true && record.photos.isEmpty) {
        return false;
      }

      // Found Date Range
      if (filters.dateFrom != null && filters.dateFrom!.isNotEmpty) {
        if (record.dateFound.compareTo(filters.dateFrom!) < 0) {
          return false;
        }
      }

      if (filters.dateTo != null && filters.dateTo!.isNotEmpty) {
        if (record.dateFound.compareTo(filters.dateTo!) > 0) {
          return false;
        }
      }

      // Quick presets filter
      if (filters.quickPreset != null && filters.quickPreset != 'all') {
        switch (filters.quickPreset) {
          case 'withDna':
            if (!record.hasDna) return false;
            break;
          case 'withAfis':
            if (!record.hasFingerprint) return false;
            break;
          case 'floater':
            final cond = record.bodyCondition.toLowerCase();
            if (!cond.contains('water') && !cond.contains('floater')) return false;
            break;
          case 'skeletal':
            final cond = record.bodyCondition.toLowerCase();
            if (!cond.contains('skeletal') && !cond.contains('decomposed')) return false;
            break;
        }
      }

      if (filters.gazetteYear != null && record.gazetteYear != filters.gazetteYear) {
        return false;
      }

      if (filters.gazetteIssue != null && record.gazetteIssue != filters.gazetteIssue) {
        return false;
      }

      if (filters.keywords != null && filters.keywords!.trim().isNotEmpty) {
        final q = filters.keywords!.trim().toLowerCase();
        final haystack = '${record.referenceNo} ${record.gdCaseReference} ${record.placeFound} '
                '${record.locationFound} ${record.identificationMarks} ${record.tattoos} '
                '${record.scars} ${record.clothing} ${record.personalBelongings} ${record.description}'
            .toLowerCase();
        if (!haystack.contains(q)) {
          return false;
        }
      }

      return true;
    }).toList();

    // Sort
    switch (filters.sortOption) {
      case UdbSortOption.dateDesc:
        list.sort((a, b) => b.dateFound.compareTo(a.dateFound));
        break;
      case UdbSortOption.dateAsc:
        list.sort((a, b) => a.dateFound.compareTo(b.dateFound));
        break;
      case UdbSortOption.ageAsc:
        list.sort((a, b) => a.estimatedAge.compareTo(b.estimatedAge));
        break;
      case UdbSortOption.ageDesc:
        list.sort((a, b) => b.estimatedAge.compareTo(a.estimatedAge));
        break;
      case UdbSortOption.heightDesc:
        list.sort((a, b) => b.heightCm.compareTo(a.heightCm));
        break;
      case UdbSortOption.referenceAsc:
        list.sort((a, b) => a.referenceNo.compareTo(b.referenceNo));
        break;
    }

    return list;
  }

  UdbRecord? findByReference(String ref) {
    try {
      return _records.firstWhere((r) => r.referenceNo.toLowerCase() == ref.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  void addRecord(UdbRecord newRecord) {
    _records.insert(0, newRecord);
  }

  void updateRecord(UdbRecord updated) {
    final idx = _records.indexWhere((r) => r.id == updated.id || r.referenceNo == updated.referenceNo);
    if (idx != -1) {
      _records[idx] = updated;
    }
  }

  void addCaseNote(String referenceNo, CaseNoteEntry note) {
    final idx = _records.indexWhere((r) => r.referenceNo.toLowerCase() == referenceNo.toLowerCase());
    if (idx != -1) {
      final updatedNotes = List<CaseNoteEntry>.from(_records[idx].caseNotes)..insert(0, note);
      _records[idx] = _records[idx].copyWith(caseNotes: updatedNotes);
    }
  }

  // IO Access Requests
  void submitAccessRequest(OfficialAccessRequest req) {
    _requests.insert(0, req);
  }

  OfficialAccessRequest? findAccessRequestByCode(String code) {
    try {
      return _requests.firstWhere(
        (r) => r.requestCode.trim().toLowerCase() == code.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  void reviewAccessRequest({
    required String requestId,
    required bool approve,
    required String reviewerName,
    required String notes,
  }) {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      final token = approve ? 'CID-PASS-${(1000 + idx * 77).toString()}-IO' : null;
      _requests[idx] = _requests[idx].copyWith(
        status: approve ? 'approved' : 'rejected',
        reviewedBy: reviewerName,
        reviewNotes: notes,
        accessToken: token,
        tokenExpiresAt: approve ? '14 Days from Approval' : null,
      );
    }
  }

  // Citizen Reports & Tips
  void submitCitizenReport(CitizenReport report) {
    _citizenReports.insert(0, report);
  }

  CitizenReport? findCitizenReportByReference(String ref) {
    try {
      return _citizenReports.firstWhere(
        (r) => r.reportReference.trim().toLowerCase() == ref.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  void updateCitizenReportStatus(String reportId, String newStatus) {
    final idx = _citizenReports.indexWhere((r) => r.id == reportId);
    if (idx != -1) {
      _citizenReports[idx] = _citizenReports[idx].copyWith(status: newStatus);
    }
  }

  void submitCitizenTip(CitizenTip tip) {
    _tips.insert(0, tip);
  }

  void updateTipStatus(String tipId, String newStatus) {
    final idx = _tips.indexWhere((t) => t.id == tipId);
    if (idx != -1) {
      _tips[idx] = _tips[idx].copyWith(status: newStatus);
    }
  }
}

