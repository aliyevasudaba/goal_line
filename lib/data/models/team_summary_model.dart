import '../../core/utils/json_readers.dart';

class TeamSummaryModel {
  const TeamSummaryModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tla,
    required this.crestUrl,
  });

  final int id;
  final String name;
  final String shortName;
  final String tla;
  final String? crestUrl;

  factory TeamSummaryModel.fromJson(JsonMap json) {
    final name = readString(json, 'name', fallback: 'Unknown Team');

    return TeamSummaryModel(
      id: readInt(json, 'id'),
      name: name,
      shortName: readString(json, 'shortName', fallback: name),
      tla: readString(json, 'tla'),
      crestUrl: readNullableString(json, 'crest'),
    );
  }
}