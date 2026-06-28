import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/favorite_team_model.dart';

class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'favorite_teams_v1';

  bool _isLoading = false;
  List<FavoriteTeamModel> _favoriteTeams = const <FavoriteTeamModel>[];

  bool get isLoading => _isLoading;
  List<FavoriteTeamModel> get favoriteTeams => _favoriteTeams;

  bool isFavorite(int teamId) {
    return _favoriteTeams.any((team) => team.id == teamId);
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final storedItems = prefs.getStringList(_storageKey) ?? const <String>[];

    _favoriteTeams = storedItems
        .map((item) => jsonDecode(item))
        .whereType<Map<String, dynamic>>()
        .map(FavoriteTeamModel.fromJson)
        .where((team) => team.id != 0)
        .toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleFavorite(FavoriteTeamModel team) async {
    if (isFavorite(team.id)) {
      _favoriteTeams = _favoriteTeams
          .where((favoriteTeam) => favoriteTeam.id != team.id)
          .toList();
    } else {
      _favoriteTeams = [
        ..._favoriteTeams,
        team,
      ];
    }

    notifyListeners();
    await _saveFavorites();
  }

  Future<void> removeFavorite(int teamId) async {
    _favoriteTeams = _favoriteTeams
        .where((favoriteTeam) => favoriteTeam.id != teamId)
        .toList();

    notifyListeners();
    await _saveFavorites();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedItems = _favoriteTeams
        .map((team) => jsonEncode(team.toJson()))
        .toList();

    await prefs.setStringList(_storageKey, encodedItems);
  }
}