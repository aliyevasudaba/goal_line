import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/match_model.dart';
import '../../matches/screens/match_detail_screen.dart';
import '../../teams/screens/team_detail_screen.dart';
import '../providers/home_provider.dart';
import '../../../data/models/favorite_team_model.dart';
import '../../favorites/providers/favorites_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<HomeProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const _HomeLoadingView();
            }

            if (provider.errorMessage != null) {
              return _HomeErrorView(
                message: provider.errorMessage!,
                onRetry: provider.loadMatches,
              );
            }

            return RefreshIndicator(
              onRefresh: provider.loadMatches,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  const _HomeHeader(),
                  const SizedBox(height: 18),
                  _DateSelector(provider: provider),
                  const SizedBox(height: 18),
                  const _FavoritesPreview(),
                  const SizedBox(height: 22),
                  const _SectionTitle(title: 'Live Now'),
                  const SizedBox(height: 10),
                  _LiveNowSection(matches: provider.liveMatches),
                  const SizedBox(height: 22),
                  _SectionTitle(title: _matchesTitle(provider.selectedDate)),
                  const SizedBox(height: 10),
                  _MatchesByCompetitionSection(
                    groupedMatches: provider.matchesByCompetition,
                  ),
                  const SizedBox(height: 18),
                  const _UpdatedRecently(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'GoalLine',
            style: TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
            ),
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.search_rounded),
          color: AppColors.textPrimary,
        ),
      ],
    );
  }
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({required this.provider});

  final HomeProvider provider;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final tomorrow = now.add(const Duration(days: 1));

    return Row(
      children: [
        _DateChip(
          label: 'Yesterday',
          isSelected: provider.isSelectedDate(yesterday),
          onTap: provider.selectYesterday,
        ),
        const SizedBox(width: 10),
        _DateChip(
          label: 'Today',
          isSelected: provider.isSelectedDate(now),
          onTap: provider.selectToday,
        ),
        const SizedBox(width: 10),
        _DateChip(
          label: 'Tomorrow',
          isSelected: provider.isSelectedDate(tomorrow),
          onTap: provider.selectTomorrow,
        ),
      ],
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: isSelected ? AppColors.primaryGreen : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class _FavoritesPreview extends StatelessWidget {
  const _FavoritesPreview();

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesProvider>(
      builder: (context, provider, _) {
        final favorites = provider.favoriteTeams.take(3).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle(title: 'Favorites'),
            const SizedBox(height: 10),
            if (favorites.isEmpty)
              const _InfoCard(
                icon: Icons.star_border_rounded,
                title: 'No favorite teams yet',
                subtitle: 'Open a team from Standings and tap the star button.',
              )
            else
              Row(
                children: [
                  ...favorites.map(
                    (team) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: _FavoriteTeamBadge(team: team),
                      ),
                    ),
                  ),
                  if (favorites.length < 3) const Expanded(child: _AddFavoriteBadge()),
                ],
              ),
          ],
        );
      },
    );
  }
}
class _FavoriteTeamBadge extends StatelessWidget {
  const _FavoriteTeamBadge({required this.team});

  final FavoriteTeamModel team;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TeamDetailScreen(
                teamId: team.id,
                teamName: team.name,
                competition: team.competition,
              ),
            ),
          );
        },
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shield_rounded,
                color: AppColors.primaryGreen,
                size: 24,
              ),
              const SizedBox(height: 6),
              Text(
                team.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _AddFavoriteBadge extends StatelessWidget {
  const _AddFavoriteBadge();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          Icons.add_rounded,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _LiveNowSection extends StatelessWidget {
  const _LiveNowSection({required this.matches});

  final List<MatchModel> matches;

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return const _InfoCard(
        icon: Icons.sports_soccer_rounded,
        title: 'No live matches right now',
        subtitle: 'Use pull to refresh or check today’s matches below.',
      );
    }

    final match = matches.first;

    return _LiveMatchCard(match: match);
  }
}

class _LiveMatchCard extends StatelessWidget {
  const _LiveMatchCard({required this.match});

  final MatchModel match;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _openMatchDetail(context, match),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.primaryGreen),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                match.competitionName,
                style: const TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _TeamColumn(name: match.homeTeam.shortName)),
                  Text(
                    match.displayScore,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Expanded(child: _TeamColumn(name: match.awayTeam.shortName)),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: _StatusPill(
                  label: match.status,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchesByCompetitionSection extends StatelessWidget {
  const _MatchesByCompetitionSection({required this.groupedMatches});

  final Map<String, List<MatchModel>> groupedMatches;

  @override
  Widget build(BuildContext context) {
    if (groupedMatches.isEmpty) {
      return const _InfoCard(
        icon: Icons.calendar_month_rounded,
        title: 'No matches found',
        subtitle: 'There are no matches for the selected date.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: groupedMatches.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _CompetitionGroup(
            competitionName: entry.key,
            matches: entry.value,
          ),
        );
      }).toList(),
    );
  }
}

class _CompetitionGroup extends StatelessWidget {
  const _CompetitionGroup({
    required this.competitionName,
    required this.matches,
  });

  final String competitionName;
  final List<MatchModel> matches;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          competitionName.toUpperCase(),
          style: const TextStyle(
            color: AppColors.primaryGreen,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        ...matches.map(
          (match) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CompactMatchCard(match: match),
          ),
        ),
      ],
    );
  }
}

class _CompactMatchCard extends StatelessWidget {
  const _CompactMatchCard({required this.match});

  final MatchModel match;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(match.status);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openMatchDetail(context, match),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TeamRow(name: match.homeTeam.shortName),
                    const SizedBox(height: 8),
                    _TeamRow(name: match.awayTeam.shortName),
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
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _StatusPill(label: match.status, color: statusColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.shield_rounded,
          color: AppColors.textSecondary,
          size: 30,
        ),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.shield_rounded,
          color: AppColors.textMuted,
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _UpdatedRecently extends StatelessWidget {
  const _UpdatedRecently();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Updated recently · Pull to refresh',
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryGreen,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLoadingView extends StatelessWidget {
  const _HomeLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HomeHeader(),
          SizedBox(height: 18),
          _SkeletonBox(height: 38),
          SizedBox(height: 18),
          _SkeletonBox(height: 66),
          SizedBox(height: 22),
          _SkeletonBox(height: 150),
          SizedBox(height: 22),
          _SkeletonBox(height: 78),
          SizedBox(height: 10),
          _SkeletonBox(height: 78),
          SizedBox(height: 10),
          _SkeletonBox(height: 78),
        ],
      ),
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.warning,
                size: 44,
              ),
              const SizedBox(height: 14),
              const Text(
                'Could not load matches',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
    );
  }
}

String _matchesTitle(DateTime selectedDate) {
  final now = DateTime.now();

  if (_isSameDay(selectedDate, now)) {
    return "Today's Matches";
  }

  final yesterday = now.subtract(const Duration(days: 1));
  if (_isSameDay(selectedDate, yesterday)) {
    return "Yesterday's Matches";
  }

  final tomorrow = now.add(const Duration(days: 1));
  if (_isSameDay(selectedDate, tomorrow)) {
    return "Tomorrow's Matches";
  }

  return DateFormat('MMM d').format(selectedDate);
}

bool _isSameDay(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

Color _statusColor(String status) {
  return switch (status) {
    'LIVE' || 'IN_PLAY' || 'PAUSED' => AppColors.success,
    'FINISHED' => AppColors.textMuted,
    'SCHEDULED' || 'TIMED' => AppColors.warning,
    _ => AppColors.info,
  };
}

void _openMatchDetail(BuildContext context, MatchModel match) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MatchDetailScreen(
        homeTeam: match.homeTeam.shortName,
        awayTeam: match.awayTeam.shortName,
        score: match.displayScore,
        status: match.status,
        competition: match.competitionName,
        matchTime: _matchTimeText(match),
      ),
    ),
  );
}

String _matchTimeText(MatchModel match) {
  if (match.utcDate == null) return 'Date TBD';

  return DateFormat('MMM d, HH:mm').format(match.utcDate!.toLocal());
}