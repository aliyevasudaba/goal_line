import '../../core/utils/json_readers.dart';

class CompetitionModel {
  const CompetitionModel({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.areaName,
    required this.emblemUrl,
    required this.currentMatchday,
  });

  final int id;
  final String name;
  final String code;
  final String type;
  final String areaName;
  final String? emblemUrl;
  final int currentMatchday;

  factory CompetitionModel.fromJson(JsonMap json) {
    final area = readMap(json, 'area');
    final currentSeason = readMap(json, 'currentSeason');

    return CompetitionModel(
      id: readInt(json, 'id'),
      name: readString(json, 'name', fallback: 'Unknown Competition'),
      code: readString(json, 'code'),
      type: readString(json, 'type'),
      areaName: readString(area, 'name', fallback: 'Unknown Area'),
      emblemUrl: readNullableString(json, 'emblem'),
      currentMatchday: readInt(currentSeason, 'currentMatchday'),
    );
  }
}