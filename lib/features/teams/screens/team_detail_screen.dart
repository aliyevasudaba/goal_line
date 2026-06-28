import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/team_model.dart';
import '../../../data/services/api_exception.dart';
import '../../../data/services/football_api_service.dart';
import '../../../data/models/match_model.dart';
import '../../../data/models/favorite_team_model.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../../core/widgets/crest_image.dart';
class TeamDetailScreen extends StatefulWidget {
  const TeamDetailScreen({
    required this.teamName,
    required this.competition,
    this.teamId,
    super.key,
  });

  final String teamName;
  final String competition;
  final int? teamId;

  @override
  State<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
 bool _isLoading = false;
String? _errorMessage;
TeamModel? _team;
List<MatchModel> _upcomingMatches = const <MatchModel>[];
List<MatchModel> _recentResults = const <MatchModel>[];
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTeamIfPossible();
    });
  }

  Future<void> _loadTeamIfPossible() async {
  final teamId = widget.teamId;

  if (teamId == null) return;

  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  try {
    final apiService = context.read<FootballApiService>();

    final team = await apiService.fetchTeam(teamId: teamId);

    final upcomingMatches = await apiService.fetchTeamMatches(
      teamId: teamId,
      status: 'SCHEDULED',
      limit: 5,
    );

    final recentResults = await apiService.fetchTeamMatches(
      teamId: teamId,
      status: 'FINISHED',
      limit: 5,
    );

    if (!mounted) return;

    setState(() {
      _team = team;
      _upcomingMatches = upcomingMatches;
      _recentResults = recentResults.reversed.toList();
    });
  } on ApiException catch (error) {
    if (!mounted) return;

    setState(() {
      _errorMessage = error.message;
    });
  } catch (_) {
    if (!mounted) return;

    setState(() {
      _errorMessage = 'Something went wrong while loading team details.';
    });
  }

  if (!mounted) return;

  setState(() {
    _isLoading = false;
  });
}

  @override
  Widget build(BuildContext context) {
    final teamName = _team?.name ?? widget.teamName;
    final competition = widget.competition;

    final country = _team?.areaName ?? 'England';
    final founded = _formatFounded(_team?.founded);
    final stadium = _safeText(_team?.venue, fallback: 'Stadium N/A');
   final website = _formatWebsite(_team?.website);
final favoriteId = _team?.id ?? widget.teamId;
final favoriteName = _team?.name ?? widget.teamName;
final crestUrl = _team?.crestUrl;
final isFavorite = favoriteId != null &&

    context.watch<FavoritesProvider>().isFavorite(favoriteId);
    return Scaffold(
      appBar: AppBar(
        title: Text(teamName),
        actions: [
  IconButton(
    onPressed: favoriteId == null
        ? null
        : () {
            final favoriteTeam = FavoriteTeamModel(
              id: favoriteId,
              name: favoriteName,
              competition: competition,
              areaName: country,
            );

            context.read<FavoritesProvider>().toggleFavorite(favoriteTeam);
          },
    icon: Icon(
      isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
    ),
    color: AppColors.primaryGreen,
  ),
],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_isLoading) ...[
            const _TeamLoadingCard(),
            const SizedBox(height: 14),
          ],
          if (_errorMessage != null) ...[
            _TeamErrorCard(
              message: _errorMessage!,
              onRetry: _loadTeamIfPossible,
            ),
            const SizedBox(height: 14),
          ],
         _TeamHeader(
  teamName: teamName,
  competition: competition,
  crestUrl: crestUrl,
),
          const SizedBox(height: 22),
          const _SectionTitle(title: 'Recent Form'),
          const SizedBox(height: 12),
          const _RecentFormCard(),
          const SizedBox(height: 22),
          const _SectionTitle(title: 'Upcoming Matches'),
const SizedBox(height: 12),
_TeamMatchesSection(
  matches: _upcomingMatches,
  teamName: teamName,
  emptyMessage: 'No upcoming matches found.',
),
          const SizedBox(height: 22),
         const _SectionTitle(title: 'Recent Results'),
const SizedBox(height: 12),
_TeamMatchesSection(
  matches: _recentResults,
  teamName: teamName,
  emptyMessage: 'No recent results found.',
),
          const SizedBox(height: 22),
          const _SectionTitle(title: 'Team Info'),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.public_rounded,
            title: 'Country',
            value: country,
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.calendar_month_rounded,
            title: 'Founded',
            value: founded,
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.stadium_rounded,
            title: 'Stadium',
            value: stadium,
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.language_rounded,
            title: 'Website',
            value: website,
          ),
          const SizedBox(height: 22),
          const _UpdatedRecentlyCard(),
        ],
      ),
    );
  }
}

class _TeamHeader extends StatelessWidget {
  const _TeamHeader({
    required this.teamName,
    required this.competition,
    required this.crestUrl,
  });

  final String teamName;
  final String competition;
  final String? crestUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
     CrestImage(
  imageUrl: crestUrl,
  size: 86,
),
          const SizedBox(height: 16),
          Text(
            teamName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            competition,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.star_border_rounded),
            label: const Text('Add to Favorites'),
          ),
        ],
      ),
    );
  }
}

class _RecentFormCard extends StatelessWidget {
  const _RecentFormCard();

  @override
  Widget build(BuildContext context) {
    const form = ['W', 'W', 'D', 'L', 'W'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Last 5 matches',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...form.map(
            (result) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _FormBadge(result: result),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormBadge extends StatelessWidget {
  const _FormBadge({required this.result});

  final String result;

  @override
  Widget build(BuildContext context) {
    final color = switch (result) {
      'W' => AppColors.success,
      'D' => AppColors.warning,
      _ => AppColors.danger,
    };

    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        result,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}





class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _CardContainer(
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryGreen,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Flexible(
            child: Text(
  value,
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
  textAlign: TextAlign.right,
  style: const TextStyle(
    color: AppColors.textPrimary,
    fontSize: 13,
    fontWeight: FontWeight.w800,
  ),
),
          ),
        ],
      ),
    );
  }
}
class _TeamMatchesSection extends StatelessWidget {
  const _TeamMatchesSection({
    required this.matches,
    required this.teamName,
    required this.emptyMessage,
  });

  final List<MatchModel> matches;
  final String teamName;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return _EmptySmallCard(message: emptyMessage);
    }

    return Column(
      children: matches.map((match) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _RealTeamMatchCard(
            match: match,
            teamName: teamName,
          ),
        );
      }).toList(),
    );
  }
}

class _RealTeamMatchCard extends StatelessWidget {
  const _RealTeamMatchCard({
    required this.match,
    required this.teamName,
  });

  final MatchModel match;
  final String teamName;

  @override
  Widget build(BuildContext context) {
    final opponent = _opponentName(match, teamName);
    final dateText = _formatMatchDate(match.utcDate);
    final result = _resultForTeam(match, teamName);

    return _CardContainer(
      child: Row(
        children: [
          _FormBadge(result: result),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'vs $opponent',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${match.competitionName} · $dateText',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                match.displayScore,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              _StatusPill(status: match.status),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptySmallCard extends StatelessWidget {
  const _EmptySmallCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return _CardContainer(
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.textMuted,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _UpdatedRecentlyCard extends StatelessWidget {
  const _UpdatedRecentlyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.update_rounded,
            color: AppColors.textSecondary,
            size: 22,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Updated recently · Team data is loaded from API when available.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamLoadingCard extends StatelessWidget {
  const _TeamLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Loading team details...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamErrorCard extends StatelessWidget {
  const _TeamErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.warning,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'LIVE' || 'IN_PLAY' || 'PAUSED' => AppColors.success,
      'FINISHED' => AppColors.textMuted,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _CardContainer extends StatelessWidget {
  const _CardContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.primaryGreen,
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

String _safeText(String? value, {required String fallback}) {
  if (value == null || value.trim().isEmpty) {
    return fallback;
  }

  return value;
}

String _formatFounded(int? founded) {
  if (founded == null || founded == 0) {
    return 'Founded N/A';
  }

  return '$founded';
}
String _opponentName(MatchModel match, String teamName) {
  final homeName = match.homeTeam.name;
  final awayName = match.awayTeam.name;

  if (_sameTeam(homeName, teamName) || _sameTeam(match.homeTeam.shortName, teamName)) {
    return match.awayTeam.shortName;
  }

  if (_sameTeam(awayName, teamName) || _sameTeam(match.awayTeam.shortName, teamName)) {
    return match.homeTeam.shortName;
  }

  return match.awayTeam.shortName;
}

String _resultForTeam(MatchModel match, String teamName) {
  if (!match.isFinished || match.homeScore == null || match.awayScore == null) {
    return 'D';
  }

  final isHomeTeam = _sameTeam(match.homeTeam.name, teamName) ||
      _sameTeam(match.homeTeam.shortName, teamName);

  final isAwayTeam = _sameTeam(match.awayTeam.name, teamName) ||
      _sameTeam(match.awayTeam.shortName, teamName);

  if (!isHomeTeam && !isAwayTeam) {
    return 'D';
  }

  if (match.homeScore == match.awayScore) {
    return 'D';
  }

  final homeWon = match.homeScore! > match.awayScore!;

  if (isHomeTeam) {
    return homeWon ? 'W' : 'L';
  }

  return homeWon ? 'L' : 'W';
}

bool _sameTeam(String first, String second) {
  return first.trim().toLowerCase() == second.trim().toLowerCase();
}

String _formatMatchDate(DateTime? dateTime) {
  if (dateTime == null) {
    return 'Date TBD';
  }

  return DateFormat('MMM d, HH:mm').format(dateTime.toLocal());
}
String _formatWebsite(String? website) {
  if (website == null || website.trim().isEmpty) {
    return 'Website N/A';
  }

  return website
      .replaceFirst('https://', '')
      .replaceFirst('http://', '')
      .replaceFirst('www.', '');
}