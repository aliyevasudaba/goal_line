import 'package:flutter/foundation.dart';

import '../../../data/models/competition_model.dart';
import '../../../data/services/api_exception.dart';
import '../../../data/services/football_api_service.dart';

class CompetitionsProvider extends ChangeNotifier {
  CompetitionsProvider(this._apiService);

  final FootballApiService _apiService;

  bool _isLoading = false;
  String? _errorMessage;
  List<CompetitionModel> _competitions = const <CompetitionModel>[];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<CompetitionModel> get competitions => _competitions;

  Future<void> loadCompetitions() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final competitions = await _apiService.fetchCompetitions();

      _competitions = competitions;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Something went wrong while loading competitions.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}