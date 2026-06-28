import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class MatchDetailScreen extends StatelessWidget {
  const MatchDetailScreen({
    required this.homeTeam,
    required this.awayTeam,
    required this.score,
    required this.status,
    required this.competition,
    required this.matchTime,
    super.key,
  });

  final String homeTeam;
  final String awayTeam;
  final String score;
  final String status;
  final String competition;
  final String matchTime;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Match Detail'),
        ),
        body: Column(
          children: [
            _ScoreboardHeader(
              homeTeam: homeTeam,
              awayTeam: awayTeam,
              score: score,
              status: status,
              competition: competition,
              matchTime: matchTime,
            ),
            const _MatchTabs(),
            Expanded(
              child: TabBarView(
                children: [
                  _OverviewTab(
                    competition: competition,
                    status: status,
                    matchTime: matchTime,
                  ),
                  const _ComingSoonTab(
                    icon: Icons.groups_rounded,
                    title: 'Lineups Coming Soon',
                    subtitle:
                        'Full lineups are not enabled for this MVP version.',
                  ),
                  const _ComingSoonTab(
                    icon: Icons.analytics_rounded,
                    title: 'Stats Coming Soon',
                    subtitle:
                        'Detailed match stats will be added only if API data supports it.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreboardHeader extends StatelessWidget {
  const _ScoreboardHeader({
    required this.homeTeam,
    required this.awayTeam,
    required this.score,
    required this.status,
    required this.competition,
    required this.matchTime,
  });

  final String homeTeam;
  final String awayTeam;
  final String score;
  final String status;
  final String competition;
  final String matchTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            competition,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            matchTime,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _TeamColumn(
                  teamName: homeTeam,
                  alignment: CrossAxisAlignment.start,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  score,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Expanded(
                child: _TeamColumn(
                  teamName: awayTeam,
                  alignment: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _StatusBadge(status: status),
        ],
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({
    required this.teamName,
    required this.alignment,
  });

  final String teamName;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final textAlign = alignment == CrossAxisAlignment.start
        ? TextAlign.left
        : TextAlign.right;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        const Icon(
          Icons.shield_rounded,
          color: AppColors.textSecondary,
          size: 40,
        ),
        const SizedBox(height: 10),
        Text(
          teamName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _MatchTabs extends StatelessWidget {
  const _MatchTabs();

  @override
  Widget build(BuildContext context) {
    return const TabBar(
      labelColor: AppColors.primaryGreen,
      unselectedLabelColor: AppColors.textMuted,
      indicatorColor: AppColors.primaryGreen,
      dividerColor: AppColors.border,
      tabs: [
        Tab(text: 'Overview'),
        Tab(text: 'Lineups'),
        Tab(text: 'Stats'),
      ],
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.competition,
    required this.status,
    required this.matchTime,
  });

  final String competition;
  final String status;
  final String matchTime;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle(title: 'Match Information'),
        const SizedBox(height: 12),
        _InfoTile(
          icon: Icons.emoji_events_rounded,
          title: 'Competition',
          value: competition,
        ),
        const SizedBox(height: 10),
        const _InfoTile(
          icon: Icons.calendar_month_rounded,
          title: 'Matchday',
          value: 'Matchday 32',
        ),
        const SizedBox(height: 10),
        _InfoTile(
          icon: Icons.schedule_rounded,
          title: 'Date & Time',
          value: matchTime,
        ),
        const SizedBox(height: 10),
        _InfoTile(
          icon: Icons.flag_rounded,
          title: 'Status',
          value: status,
        ),
        const SizedBox(height: 22),
        const _SectionTitle(title: 'Venue & Officials'),
        const SizedBox(height: 12),
        const _InfoTile(
          icon: Icons.stadium_rounded,
          title: 'Venue',
          value: 'Emirates Stadium',
        ),
        const SizedBox(height: 10),
        const _InfoTile(
          icon: Icons.sports_rounded,
          title: 'Referee',
          value: 'Michael Oliver',
        ),
        const SizedBox(height: 22),
        const _LastUpdatedCard(),
      ],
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryGreen,
            size: 24,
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
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LastUpdatedCard extends StatelessWidget {
  const _LastUpdatedCard();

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
              'Updated recently · Pull to refresh on match list',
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

class _ComingSoonTab extends StatelessWidget {
  const _ComingSoonTab({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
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
              Icon(
                icon,
                color: AppColors.primaryGreen,
                size: 44,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'LIVE' => AppColors.success,
      'FINISHED' => AppColors.textMuted,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}