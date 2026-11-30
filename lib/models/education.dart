import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Portfolio education synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.institution,
    required this.degree,
    required this.startedAt,
    this.id,
    this.gpa,
    this.endedAt,
    this.isCurrent = false,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String institution;
  final String degree;
  final String? gpa;
  final String startedAt;
  final String? endedAt;

  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isCurrent;

  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;

  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;

  @JsonKey(defaultValue: '', includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
