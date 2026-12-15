import 'package:equatable/equatable.dart';
import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';

class CampusLinkEntity extends Equatable {
  const CampusLinkEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.url,
    this.openMode = 'EXTERNAL',
  });

  factory CampusLinkEntity.fromJson(Map<String, dynamic> json) {
    return CampusLinkEntity(
      id: JsonValueParser.asString(json['id']),
      title: JsonValueParser.asString(json['title']),
      subtitle: JsonValueParser.asString(json['subtitle']),
      category: JsonValueParser.asString(
        json['category'],
        defaultValue: 'ACADEMIC',
      ).toUpperCase(),
      url: JsonValueParser.asString(json['url']),
      openMode: JsonValueParser.asString(
        json['open_mode'],
        defaultValue: 'EXTERNAL',
      ).toUpperCase(),
    );
  }

  static const List<CampusLinkEntity> defaults = <CampusLinkEntity>[
    CampusLinkEntity(
      id: 'default-academic',
      title: DashboardStrings.campusAcademicTitle,
      subtitle: DashboardStrings.campusAcademicSubtitle,
      category: 'ACADEMIC',
      url: 'https://portal.school.edu.vn',
    ),
    CampusLinkEntity(
      id: 'default-library',
      title: DashboardStrings.campusLibraryTitle,
      subtitle: DashboardStrings.campusLibrarySubtitle,
      category: 'LIBRARY',
      url: 'https://library.school.edu.vn',
    ),
    CampusLinkEntity(
      id: 'default-scholarship',
      title: DashboardStrings.campusScholarshipTitle,
      subtitle: DashboardStrings.campusScholarshipSubtitle,
      category: 'SCHOLARSHIP',
      url: 'https://ctsv.school.edu.vn',
    ),
  ];

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String url;
  final String openMode;

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    subtitle,
    category,
    url,
    openMode,
  ];
}
