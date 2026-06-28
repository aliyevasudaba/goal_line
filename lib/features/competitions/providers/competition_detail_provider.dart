import 'package:flutter/foundation.dart';

import '../../../data/models/match_model.dart';
import '../../../data/models/scorer_model.dart';
import '../../../data/models/standing_model.dart';
import '../../../data/services/api_exception.dart';
import '../../../data/services/football_api_service.dart';

class CompetitionDetailProvider extends ChangeNotifier {
  CompetitionDetailProvider({
    required FootballApiService apiService,
    required String competitionCode,
  })  : _apiService = apiService,
        _competitionCode = competitionCode;

  final FootballApiService _apiService;
  final String _competitionCode;

  bool _isLoading = false;
  String? _errorMessage;

  List<StandingModel> _standings = const <StandingModel>[];
  List<MatchModel> _fixtures = const <MatchModel>[];
  List<MatchModel> _results = const <MatchModel>[];
  List<ScorerModel> _scorers = const <ScorerModel>[];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<StandingModel> get standings => _standings;
  List<MatchModel> get fixtures => _fixtures;
  List<MatchModel> get results => _results;
  List<ScorerModel> get scorers => _scorers;

  Future<void> loadCompetitionDetail() async {
    if (_isLoading) return;

    if (_competitionCode.isEmpty) {
      _errorMessage = 'This competition does not have a valid API code.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final standings = await _apiService.fetchStandings(
        competitionCode: _competitionCode,
      );

      final fixtures = await _apiService.fetchCompetitionMatches(
        competitionCode: _competitionCode,
        status: 'SCHEDULED',
      );

      final results = await _apiService.fetchCompetitionMatches(
        competitionCode: _competitionCode,
        status: 'FINISHED',
      );

      final scorers = await _apiService.fetchScorers(
        competitionCode: _competitionCode,
      );

      _standings = standings;
      _fixtures = fixtures;
      _results = results;
      _scorers = scorers;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Something went wrong while loading competition detail.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}