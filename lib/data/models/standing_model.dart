import '../../core/utils/json_readers.dart';
import 'team_summary_model.dart';

class StandingModel {
  const StandingModel({
    required this.position,
    required this.team,
    required this.playedGames,
    required this.won,
    required this.draw,
    required this.lost,
    required this.points,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDifference,
    required this.form,
  });

  final int position;
  final TeamSummaryModel team;
  final int playedGames;
  final int won;
  final int draw;
  final int lost;
  final int points;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDifference;
  final String form;

  factory StandingModel.fromJson(JsonMap json) {
    final team = readMap(json, 'team');

    return StandingModel(
      position: readInt(json, 'position'),
      team: TeamSummaryModel.fromJson(team),
      playedGames: readInt(json, 'playedGames'),
      won: readInt(json, 'won'),
      draw: readInt(json, 'draw'),
      lost: readInt(json, 'lost'),
      points: readInt(json, 'points'),
      goalsFor: readInt(json, 'goalsFor'),
      goalsAgainst: readInt(json, 'goalsAgainst'),
      goalDifference: readInt(json, 'goalDifference'),
      form: readString(json, 'form'),
    );
  }
}