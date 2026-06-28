import '../../core/utils/json_readers.dart';
import 'team_summary_model.dart';

class ScorerModel {
  const ScorerModel({
    required this.playerId,
    required this.playerName,
    required this.nationality,
    required this.team,
    required this.playedMatches,
    required this.goals,
    required this.assists,
    required this.penalties,
  });

  final int playerId;
  final String playerName;
  final String nationality;
  final TeamSummaryModel team;
  final int playedMatches;
  final int goals;
  final int? assists;
  final int? penalties;

  factory ScorerModel.fromJson(JsonMap json) {
    final player = readMap(json, 'player');
    final team = readMap(json, 'team');

    return ScorerModel(
      playerId: readInt(player, 'id'),
      playerName: readString(player, 'name', fallback: 'Unknown Player'),
      nationality: readString(player, 'nationality'),
      team: TeamSummaryModel.fromJson(team),
      playedMatches: readInt(json, 'playedMatches'),
      goals: readInt(json, 'goals'),
      assists: _readNullableInt(json, 'assists'),
      penalties: _readNullableInt(json, 'penalties'),
    );
  }

  String get assistsText {
    if (assists == null) return 'Assists N/A';

    return '$assists assists';
  }
}

int? _readNullableInt(JsonMap json, String key) {
  final value = json[key];

  if (value is int) return value;
  if (value is double) return value.toInt();

  return null;
}