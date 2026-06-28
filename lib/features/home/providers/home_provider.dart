import 'package:flutter/foundation.dart';

import '../../../data/models/match_model.dart';
import '../../../data/services/api_exception.dart';
import '../../../data/services/football_api_service.dart';

class HomeProvider extends ChangeNotifier {
  HomeProvider(this._apiService);

  final FootballApiService _apiService;

  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedDate = DateTime.now();
  List<MatchModel> _matches = const <MatchModel>[];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;
  List<MatchModel> get matches => _matches;

  List<MatchModel> get liveMatches {
    return _matches.where((match) => match.isLive).toList();
  }

  Map<String, List<MatchModel>> get matchesByCompetition {
    final groupedMatches = <String, List<MatchModel>>{};

    for (final match in _matches) {
      groupedMatches.putIfAbsent(match.competitionName, () => <MatchModel>[]);
      groupedMatches[match.competitionName]!.add(match);
    }

    return groupedMatches;
  }

  Future<void> loadMatches() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final matches = await _apiService.fetchMatchesByDate(
        date: _selectedDate,
      );

      _matches = matches;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Something went wrong while loading matches.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectDate(DateTime date) async {
    if (_isSameDay(_selectedDate, date)) return;

    _selectedDate = date;
    await loadMatches();
  }

  Future<void> selectYesterday() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return selectDate(yesterday);
  }

  Future<void> selectToday() {
    return selectDate(DateTime.now());
  }

  Future<void> selectTomorrow() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return selectDate(tomorrow);
  }

  bool isSelectedDate(DateTime date) {
    return _isSameDay(_selectedDate, date);
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}