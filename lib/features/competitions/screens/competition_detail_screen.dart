import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/match_model.dart';
import '../../../data/models/scorer_model.dart';
import '../../../data/models/standing_model.dart';
import '../../teams/screens/team_detail_screen.dart';
import '../providers/competition_detail_provider.dart';

class CompetitionDetailScreen extends StatelessWidget {
  const CompetitionDetailScreen({
    required this.competitionName,
    required this.country,
    required this.competitionCode,
    super.key,
  });

  final String competitionName;
  final String country;
  final String competitionCode;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(title: const Text('Competition Detail')),
        body: Consumer<CompetitionDetailProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return _LoadingView(
                competitionName: competitionName,
                country: country,
              );
            }

            if (provider.errorMessage != null) {
              return _ErrorView(
                message: provider.errorMessage!,
                onRetry: provider.loadCompetitionDetail,
              );
            }

            return Column(
              children: [
                _CompetitionHeader(
                  competitionName: competitionName,
                  country: country,
                  competitionCode: competitionCode,
                ),
                const _CompetitionTabs(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: provider.loadCompetitionDetail,
                    child: TabBarView(
                      children: [
                        _StandingsTab(
                          standings: provider.standings,
                          competitionName: competitionName,
                        ),
                        _MatchesTab(
                          matches: provider.fixtures,
                          emptyMessage: 'No upcoming fixtures found.',
                        ),
                        _MatchesTab(
                          matches: provider.results,
                          emptyMessage: 'No recent results found.',
                        ),
                        _ScorersTab(scorers: provider.scorers),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompetitionHeader extends StatelessWidget {
  const _CompetitionHeader({
    required this.competitionName,
    required this.country,
    required this.competitionCode,
  });

  final String competitionName;
  final String country;
  final String competitionCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: AppColors.primaryGreen,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  competitionName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$country · $competitionCode',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Updated recently · Pull to refresh',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompetitionTabs extends StatelessWidget {
  const _CompetitionTabs();

  @override
  Widget build(BuildContext context) {
    return const TabBar(
      isScrollable: true,
      labelColor: AppColors.primaryGreen,
      unselectedLabelColor: AppColors.textMuted,
      indicatorColor: AppColors.primaryGreen,
      dividerColor: AppColors.border,
      tabs: [
        Tab(text: 'Standings'),
        Tab(text: 'Fixtures'),
        Tab(text: 'Results'),
        Tab(text: 'Scorers'),
      ],
    );
  }
}

class _StandingsTab extends StatelessWidget {
  const _StandingsTab({required this.standings, required this.competitionName});

  final List<StandingModel> standings;
  final String competitionName;

  @override
  Widget build(BuildContext context) {
    if (standings.isEmpty) {
      return const _EmptyView(message: 'No standings found.');
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 760,
            child: Column(
              children: [
                const _StandingHeaderRow(),
                ...standings.map(
                  (standing) => _StandingTeamRow(
                    standing: standing,
                    competitionName: competitionName,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StandingHeaderRow extends StatelessWidget {
  const _StandingHeaderRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SizedBox(width: 34, child: _TableHeaderText('#')),
          SizedBox(width: 190, child: _TableHeaderText('Team')),
          SizedBox(width: 44, child: _TableHeaderText('P')),
          SizedBox(width: 44, child: _TableHeaderText('W')),
          SizedBox(width: 44, child: _TableHeaderText('D')),
          SizedBox(width: 44, child: _TableHeaderText('L')),
          SizedBox(width: 56, child: _TableHeaderText('GD')),
          SizedBox(width: 56, child: _TableHeaderText('Pts')),
          SizedBox(width: 200, child: _TableHeaderText('Form')),
        ],
      ),
    );
  }
}

class _StandingTeamRow extends StatelessWidget {
  const _StandingTeamRow({
    required this.standing,
    required this.competitionName,
  });

  final StandingModel standing;
  final String competitionName;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TeamDetailScreen(
                teamId: standing.team.id,
                teamName: standing.team.name,
                competition: competitionName,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Text(
                  '${standing.position}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(
                width: 190,
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        standing.team.shortName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 44,
                child: _TableValueText('${standing.playedGames}'),
              ),
              SizedBox(width: 44, child: _TableValueText('${standing.won}')),
              SizedBox(width: 44, child: _TableValueText('${standing.draw}')),
              SizedBox(width: 44, child: _TableValueText('${standing.lost}')),
              SizedBox(
                width: 56,
                child: _TableValueText('${standing.goalDifference}'),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  '${standing.points}',
                  style: const TextStyle(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SizedBox(width: 200, child: _FormBadges(form: standing.form)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormBadges extends StatelessWidget {
  const _FormBadges({required this.form});

  final String form;

  @override
  Widget build(BuildContext context) {
    final results = form
        .replaceAll(',', ' ')
        .split(' ')
        .where((item) => item.trim().isNotEmpty)
        .take(5)
        .toList();

    if (results.isEmpty) {
      return const Text(
        'No form',
        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
      );
    }

    return Row(
      children: results.map((result) {
        final color = switch (result) {
          'W' => AppColors.success,
          'D' => AppColors.warning,
          _ => AppColors.danger,
        };

        return Container(
          width: 24,
          height: 24,
          margin: const EdgeInsets.only(right: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            result,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MatchesTab extends StatelessWidget {
  const _MatchesTab({required this.matches, required this.emptyMessage});

  final List<MatchModel> matches;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return _EmptyView(message: emptyMessage);
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: matches.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _MatchListCard(match: matches[index]);
      },
    );
  }
}

class _MatchListCard extends StatelessWidget {
  const _MatchListCard({required this.match});

  final MatchModel match;

  @override
  Widget build(BuildContext context) {
    final matchDate = _formatDate(match.utcDate);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${match.competitionName} · $matchDate',
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MatchTeamName(name: match.homeTeam.shortName)),
              Text(
                match.displayScore,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _MatchTeamName(name: match.awayTeam.shortName),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatusLabel(status: match.status),
        ],
      ),
    );
  }
}

class _MatchTeamName extends StatelessWidget {
  const _MatchTeamName({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _ScorersTab extends StatelessWidget {
  const _ScorersTab({required this.scorers});

  final List<ScorerModel> scorers;

  @override
  Widget build(BuildContext context) {
    if (scorers.isEmpty) {
      return const _EmptyView(message: 'No scorers found.');
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: scorers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _ScorerCard(rank: index + 1, scorer: scorers[index]);
      },
    );
  }
}

class _ScorerCard extends StatelessWidget {
  const _ScorerCard({required this.rank, required this.scorer});

  final int rank;
  final ScorerModel scorer;

  @override
  Widget build(BuildContext context) {
    final assistsText = scorer.assists == null
        ? 'Assists N/A'
        : '${scorer.assists} assists';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text(
            '#$rank',
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 14),
          const Icon(
            Icons.person_rounded,
            color: AppColors.textMuted,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scorer.playerName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  scorer.team.shortName,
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
                '${scorer.goals}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'Goals',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Text(
                assistsText,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'LIVE' || 'IN_PLAY' || 'PAUSED' => AppColors.success,
      'FINISHED' => AppColors.textMuted,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.competitionName, required this.country});

  final String competitionName;
  final String country;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CompetitionHeader(
          competitionName: competitionName,
          country: country,
          competitionCode: 'Loading',
        ),
        const _CompetitionTabs(),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                _SkeletonBox(height: 82),
                SizedBox(height: 12),
                _SkeletonBox(height: 82),
                SizedBox(height: 12),
                _SkeletonBox(height: 82),
                SizedBox(height: 12),
                _SkeletonBox(height: 82),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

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
                'Could not load detail',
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

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 80),
        Icon(
          Icons.info_outline_rounded,
          color: AppColors.textMuted.withValues(alpha: 0.8),
          size: 44,
        ),
        const SizedBox(height: 14),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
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

class _TableHeaderText extends StatelessWidget {
  const _TableHeaderText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _TableValueText extends StatelessWidget {
  const _TableValueText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

String _formatDate(DateTime? dateTime) {
  if (dateTime == null) return 'Date TBD';

  return DateFormat('MMM d, HH:mm').format(dateTime.toLocal());
}
