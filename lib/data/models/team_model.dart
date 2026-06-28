import '../../core/utils/json_readers.dart';

class TeamModel {
  const TeamModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tla,
    required this.crestUrl,
    required this.areaName,
    required this.website,
    required this.founded,
    required this.clubColors,
    required this.venue,
  });

  final int id;
  final String name;
  final String shortName;
  final String tla;
  final String? crestUrl;
  final String areaName;
  final String? website;
  final int founded;
  final String clubColors;
  final String venue;

  factory TeamModel.fromJson(JsonMap json) {
    final area = readMap(json, 'area');
    final name = readString(json, 'name', fallback: 'Unknown Team');

    return TeamModel(
      id: readInt(json, 'id'),
      name: name,
      shortName: readString(json, 'shortName', fallback: name),
      tla: readString(json, 'tla'),
      crestUrl: readNullableString(json, 'crest'),
      areaName: readString(area, 'name', fallback: 'Unknown Area'),
      website: readNullableString(json, 'website'),
      founded: readInt(json, 'founded'),
      clubColors: readString(json, 'clubColors'),
      venue: readString(json, 'venue'),
    );
  }
}