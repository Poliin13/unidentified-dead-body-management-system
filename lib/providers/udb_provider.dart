import 'package:flutter/material.dart';
import '../models/udb_record.dart';
import '../models/missing_person_record.dart';
import '../services/udb_repository.dart';

class UdbProvider extends ChangeNotifier {
  final UdbRepository _repository = UdbRepository();
  UdbFilterParams _filters = const UdbFilterParams();
  bool _blurSensitive = true;
  String? _selectedCaseReference;

  UdbProvider() {
    initGazetteData();
  }

  Future<void> initGazetteData() async {
    await _repository.loadGazetteData();
    notifyListeners();
  }

  bool get isGazetteLoaded => _repository.isGazetteLoaded;
  UdbFilterParams get filters => _filters;
  bool get blurSensitive => _blurSensitive;
  String? get selectedCaseReference => _selectedCaseReference;
  UdbRepository get repository => _repository;

  List<UdbRecord> get allRecords => _repository.getAllRecords();
  List<MissingPersonRecord> get allMissingPersons => _repository.getAllMissingPersons();
  List<GazetteIssueSummary> get gazetteIssues => _repository.getGazetteIssues();

  List<MissingPersonRecord> filterMissingPersons({
    String? keywords,
    String? division,
    String? district,
    String? gender,
    int? year,
    int? issue,
  }) {
    return _repository.filterMissingPersons(
      keywords: keywords,
      division: division,
      district: district,
      gender: gender,
      year: year,
      issue: issue,
    );
  }

  List<UdbRecord> get filteredRecords => _repository.filterRecords(_filters);

  UdbRecord? get selectedRecord => _selectedCaseReference != null
      ? _repository.findByReference(_selectedCaseReference!)
      : null;

  // KPI Calculations
  int get totalRecords => _repository.getAllRecords().length;

  int get recentRecoveriesCount {
    return _repository.getAllRecords().length; // active recoveries
  }

  int get afisAvailableCount =>
      _repository.getAllRecords().where((r) => r.hasFingerprint).length;

  int get dnaAvailableCount =>
      _repository.getAllRecords().where((r) => r.hasDna).length;

  int get activeMatchingCount => _repository
      .getAllRecords()
      .where((r) => r.status.toLowerCase().contains('active') || r.status.toLowerCase().contains('verification'))
      .length;

  void toggleBlur() {
    _blurSensitive = !_blurSensitive;
    notifyListeners();
  }

  void setFilters(UdbFilterParams newFilters) {
    _filters = newFilters;
    notifyListeners();
  }

  void updateKeywords(String keywords) {
    _filters = _filters.copyWith(keywords: keywords);
    notifyListeners();
  }

  void updateSort(UdbSortOption sort) {
    _filters = _filters.copyWith(sortOption: sort);
    notifyListeners();
  }

  void updateQuickPreset(String? preset) {
    _filters = _filters.copyWith(quickPreset: preset);
    notifyListeners();
  }

  void updateAgency(String? agency) {
    _filters = _filters.copyWith(agency: agency);
    notifyListeners();
  }

  void resetFilters() {
    _filters = const UdbFilterParams();
    notifyListeners();
  }

  void filterByGazette(int year, int issue) {
    _filters = UdbFilterParams(gazetteYear: year, gazetteIssue: issue);
    notifyListeners();
  }

  void selectCase(String? ref) {
    _selectedCaseReference = ref;
    notifyListeners();
  }

  void addRecord(UdbRecord record) {
    _repository.addRecord(record);
    notifyListeners();
  }

  void updateRecord(UdbRecord record) {
    _repository.updateRecord(record);
    notifyListeners();
  }

  void addCaseNote(String referenceNo, CaseNoteEntry note) {
    _repository.addCaseNote(referenceNo, note);
    notifyListeners();
  }

  UdbRecord? findRecord(String referenceNo) {
    return _repository.findByReference(referenceNo);
  }
}

