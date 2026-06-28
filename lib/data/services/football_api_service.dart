import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';

import '../../core/utils/json_readers.dart';
import '../models/competition_model.dart';
import '../models/match_model.dart';
import '../models/scorer_model.dart';
import '../models/standing_model.dart';
import '../models/team_model.dart';
import 'api_exception.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FootballApiService {
  FootballApiService({Dio? dio}) : _dio = dio ?? Dio() {
    final baseUrl = dotenv.env['FOOTBALL_BASE_URL'] ?? '';
    final apiKey = dotenv.env['FOOTBALL_API_KEY'] ?? '';

    if (baseUrl.isEmpty) {
      throw const ApiException('FOOTBALL_BASE_URL is missing in .env file.');
    }

    if (apiKey.isEmpty || apiKey == 'your_api_key_here') {
      throw const ApiException('FOOTBALL_API_KEY is missing in .env file.');
    }

    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'X-Auth-Token': apiKey,
      },
    );
  }

  final Dio _dio;
static const String _cachePrefix = 'goal_line_cache_';
  Future<List<CompetitionModel>> fetchCompetitions() async {
    final json = await _get('/competitions');
    final competitions = readJsonList(json, 'competitions');

    return competitions.map(CompetitionModel.fromJson).toList();
  }

Future<List<MatchModel>> fetchTodayMatches() {
  return fetchMatchesByDate(date: DateTime.now());
}

Future<List<MatchModel>> fetchMatchesByDate({
  required DateTime date,
}) async {
  final formattedDate = DateFormat('yyyy-MM-dd').format(date);

  final json = await _get(
    '/matches',
    queryParameters: {
      'dateFrom': formattedDate,
      'dateTo': formattedDate,
    },
  );

  final matches = readJsonList(json, 'matches');

  return matches.map(MatchModel.fromJson).toList();
}
Future<List<MatchModel>> fetchCompetitionMatches({
  required String competitionCode,
  String? status,
}) async {
  final json = await _get(
    '/competitions/$competitionCode/matches',
    queryParameters: _withoutNullValues({
      'status': status,
    }),
  );

  final matches = readJsonList(json, 'matches');

  return matches.map(MatchModel.fromJson).toList();
}

  Future<List<StandingModel>> fetchStandings({
    required String competitionCode,
  }) async {
    final json = await _get('/competitions/$competitionCode/standings');
    final standings = readJsonList(json, 'standings');

    if (standings.isEmpty) {
      return const <StandingModel>[];
    }

    final firstStanding = standings.first;
    final table = readJsonList(firstStanding, 'table');

    return table.map(StandingModel.fromJson).toList();
  }

  Future<List<ScorerModel>> fetchScorers({
    required String competitionCode,
  }) async {
    final json = await _get('/competitions/$competitionCode/scorers');
    final scorers = readJsonList(json, 'scorers');

    return scorers.map(ScorerModel.fromJson).toList();
  }

  Future<TeamModel> fetchTeam({
    required int teamId,
  }) async {
    final json = await _get('/teams/$teamId');

    return TeamModel.fromJson(json);
  }

  Future<List<MatchModel>> fetchTeamMatches({
  required int teamId,
  String? status,
  int? limit,
}) async {
  final json = await _get(
    '/teams/$teamId/matches',
    queryParameters: _withoutNullValues({
      'status': status,
      'limit': limit,
    }),
  );

  final matches = readJsonList(json, 'matches');

  return matches.map(MatchModel.fromJson).toList();
}
  Future<JsonMap> _get(
  String path, {
  Map<String, Object?>? queryParameters,
}) async {
  final cacheKey = _buildCacheKey(path, queryParameters);
  final cachedJson = await _readFromCache(
    cacheKey: cacheKey,
    path: path,
  );

  try {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
    );

    final data = response.data;

    if (data is JsonMap) {
      await _saveToCache(
        cacheKey: cacheKey,
        data: data,
      );

      return data;
    }

    if (cachedJson != null) {
      return cachedJson;
    }

    throw const ApiException('Unexpected API response format.');
  } on DioException catch (error) {
    if (cachedJson != null) {
      return cachedJson;
    }

    throw ApiException(_readDioError(error));
  }
}
String _buildCacheKey(
  String path,
  Map<String, Object?>? queryParameters,
) {
  final buffer = StringBuffer(path);

  if (queryParameters != null && queryParameters.isNotEmpty) {
    final sortedKeys = queryParameters.keys.toList()..sort();

    for (final key in sortedKeys) {
      final value = queryParameters[key];

      if (value != null) {
        buffer.write('|$key=$value');
      }
    }
  }

  return '$_cachePrefix${buffer.toString()}';
}

Future<void> _saveToCache({
  required String cacheKey,
  required JsonMap data,
}) async {
  final prefs = await SharedPreferences.getInstance();

  final cacheItem = {
    'savedAt': DateTime.now().toIso8601String(),
    'data': data,
  };

  await prefs.setString(cacheKey, jsonEncode(cacheItem));
}

Future<JsonMap?> _readFromCache({
  required String cacheKey,
  required String path,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final rawCache = prefs.getString(cacheKey);

  if (rawCache == null) return null;

  try {
    final decoded = jsonDecode(rawCache);

    if (decoded is! JsonMap) return null;

    final savedAtRaw = decoded['savedAt'];

    if (savedAtRaw is! String) return null;

    final savedAt = DateTime.tryParse(savedAtRaw);

    if (savedAt == null) return null;

    final cacheAge = DateTime.now().difference(savedAt);
    final maxAge = _cacheDurationForPath(path);

    if (cacheAge > maxAge) return null;

    final data = decoded['data'];

    if (data is JsonMap) {
      return data;
    }

    return null;
  } catch (_) {
    return null;
  }
}

Duration _cacheDurationForPath(String path) {
  if (path == '/competitions') {
    return const Duration(hours: 6);
  }

  if (path.contains('/standings')) {
    return const Duration(days: 7);
  }

  if (path.contains('/scorers')) {
    return const Duration(hours: 12);
  }

  if (path.contains('/teams/')) {
    return const Duration(days: 7);
  }

  if (path.contains('/matches')) {
    return const Duration(minutes: 15);
  }

  return const Duration(hours: 1);
}

static Future<void> clearCache() async {
  final prefs = await SharedPreferences.getInstance();
  final keys = prefs.getKeys();

  for (final key in keys) {
    if (key.startsWith(_cachePrefix)) {
      await prefs.remove(key);
    }
  }
}
  String _readDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    if (responseData is JsonMap) {
      final message = readString(responseData, 'message');

      if (message.isNotEmpty) {
        return message;
      }
    }

    if (statusCode == 401 || statusCode == 403) {
      return 'API key is invalid or access is not allowed.';
    }

    if (statusCode == 429) {
      return 'API rate limit reached. Please try again later.';
    }

    if (statusCode != null) {
      return 'API request failed. Status code: $statusCode';
    }

    return 'Network error. Please check your internet connection.';
  }
  Map<String, Object?> _withoutNullValues(Map<String, Object?> values) {
  return Map<String, Object?>.fromEntries(
    values.entries.where((entry) => entry.value != null),
  );
}
}