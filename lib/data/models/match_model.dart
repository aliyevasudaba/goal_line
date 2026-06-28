import '../../core/utils/json_readers.dart';
import 'team_summary_model.dart';

class MatchModel {
  const MatchModel({
    required this.id,
    required this.competitionName,
    required this.homeTeam,
    required this.awayTeam,
    required this.status,
    required this.utcDate,
    required this.matchday,
    required this.stage,
    required this.homeScore,
    required this.awayScore,
    required this.winner,
  });

  final int id;
  final String competitionName;
  final TeamSummaryModel homeTeam;
  final TeamSummaryModel awayTeam;
  final String status;
  final DateTime? utcDate;
  final int matchday;
  final String stage;
  final int? homeScore;
  final int? awayScore;
  final String? winner;

  factory MatchModel.fromJson(JsonMap json) {
    final competition = readMap(json, 'competition');
    final homeTeam = readMap(json, 'homeTeam');
    final awayTeam = readMap(json, 'awayTeam');
    final score = readMap(json, 'score');
    final fullTime = readMap(score, 'fullTime');

    return MatchModel(
      id: readInt(json, 'id'),
      competitionName: readString(
        competition,
        'name',
        fallback: 'Unknown Competition',
      ),
      homeTeam: TeamSummaryModel.fromJson(homeTeam),
      awayTeam: TeamSummaryModel.fromJson(awayTeam),
      status: readString(json, 'status', fallback: 'UNKNOWN'),
      utcDate: readDateTime(json, 'utcDate'),
      matchday: readInt(json, 'matchday'),
      stage: readString(json, 'stage'),
      homeScore: _readNullableInt(fullTime, 'home'),
      awayScore: _readNullableInt(fullTime, 'away'),
      winner: readNullableString(score, 'winner'),
    );
  }

  bool get hasScore => homeScore != null && awayScore != null;

  String get displayScore {
    if (hasScore) {
      return '$homeScore - $awayScore';
    }

    if (utcDate == null) {
      return 'TBD';
    }

    final localDate = utcDate!.toLocal();
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  bool get isLive {
    return status == 'LIVE' || status == 'IN_PLAY' || status == 'PAUSED';
  }

  bool get isFinished => status == 'FINISHED';

  bool get isScheduled => status == 'SCHEDULED' || status == 'TIMED';
}

int? _readNullableInt(JsonMap json, String key) {
  final value = json[key];

  if (value is int) return value;
  if (value is double) return value.toInt();

  return null;
}