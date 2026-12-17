class MissingPersonRecord {
  final String referenceNo;
  final int gazetteYear;
  final int gazetteIssue;
  final int gazettePageNo;
  final String gazetteStartDate;
  final String gazetteEndDate;
  final String sourcePdf;
  final String inputTeam;
  final String name;
  final String guardianName;
  final String address;
  final int age;
  final String gender;
  final String heightText;
  final int? heightCm;
  final String complexion;
  final String bodyBuild;
  final String hair;
  final String eyeColor;
  final String dialect;
  final String clothing;
  final String dateMissing;
  final String missingDateTime;
  final String lastSeenLocation;
  final String specialMarks;
  final String gdCaseReference;
  final String division;
  final String district;
  final String thana;
  final String officerPhone;
  final String contactInstruction;
  final String? photoUrl;

  const MissingPersonRecord({
    required this.referenceNo,
    required this.gazetteYear,
    required this.gazetteIssue,
    required this.gazettePageNo,
    required this.gazetteStartDate,
    required this.gazetteEndDate,
    required this.sourcePdf,
    required this.inputTeam,
    required this.name,
    required this.guardianName,
    required this.address,
    required this.age,
    required this.gender,
    required this.heightText,
    this.heightCm,
    required this.complexion,
    required this.bodyBuild,
    required this.hair,
    required this.eyeColor,
    required this.dialect,
    required this.clothing,
    required this.dateMissing,
    required this.missingDateTime,
    required this.lastSeenLocation,
    required this.specialMarks,
    required this.gdCaseReference,
    required this.division,
    required this.district,
    required this.thana,
    required this.officerPhone,
    required this.contactInstruction,
    this.photoUrl,
  });

  factory MissingPersonRecord.fromJson(Map<String, dynamic> json) {
    return MissingPersonRecord(
      referenceNo: json['referenceNo']?.toString() ?? '',
      gazetteYear: (json['gazetteYear'] as num?)?.toInt() ?? 2025,
      gazetteIssue: (json['gazetteIssue'] as num?)?.toInt() ?? 1,
      gazettePageNo: (json['gazettePageNo'] as num?)?.toInt() ?? 1,
      gazetteStartDate: json['gazetteStartDate']?.toString() ?? '',
      gazetteEndDate: json['gazetteEndDate']?.toString() ?? '',
      sourcePdf: json['sourcePdf']?.toString() ?? '',
      inputTeam: json['inputTeam']?.toString() ?? 'CID Forensics',
      name: json['name']?.toString() ?? 'নাম উল্লেখ নেই',
      guardianName: json['guardianName']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      age: (json['age'] as num?)?.toInt() ?? 25,
      gender: json['gender']?.toString() ?? 'Unknown',
      heightText: json['heightText']?.toString() ?? 'অজানা',
      heightCm: (json['heightCm'] as num?)?.toInt(),
      complexion: json['complexion']?.toString() ?? 'অজানা',
      bodyBuild: json['bodyBuild']?.toString() ?? 'স্বাভাবিক',
      hair: json['hair']?.toString() ?? 'কালো',
      eyeColor: json['eyeColor']?.toString() ?? 'কালো',
      dialect: json['dialect']?.toString() ?? '',
      clothing: json['clothing']?.toString() ?? 'অজানা',
      dateMissing: json['dateMissing']?.toString() ?? '',
      missingDateTime: json['missingDateTime']?.toString() ?? '',
      lastSeenLocation: json['lastSeenLocation']?.toString() ?? '',
      specialMarks: json['specialMarks']?.toString() ?? 'নাই',
      gdCaseReference: json['gdCaseReference']?.toString() ?? '',
      division: json['division']?.toString() ?? 'Dhaka',
      district: json['district']?.toString() ?? 'Dhaka',
      thana: json['thana']?.toString() ?? '',
      officerPhone: json['officerPhone']?.toString() ?? '02-48311051',
      contactInstruction: json['contactInstruction']?.toString() ?? '',
      photoUrl: json['photoUrl']?.toString(),
    );
  }
}

class GazetteIssueSummary {
  final int year;
  final int issue;
  final String startDate;
  final String endDate;
  final String sourcePdf;
  final int udbCount;
  final int missingCount;

  const GazetteIssueSummary({
    required this.year,
    required this.issue,
    required this.startDate,
    required this.endDate,
    required this.sourcePdf,
    required this.udbCount,
    required this.missingCount,
  });
}
