import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/competition_model.dart';
import '../providers/competitions_provider.dart';
import 'competition_detail_screen.dart';
import '../../../data/services/football_api_service.dart';
import '../providers/competition_detail_provider.dart';
class CompetitionsScreen extends StatelessWidget {
  const CompetitionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<CompetitionsProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const _CompetitionsLoadingView();
            }

            if (provider.errorMessage != null) {
              return _CompetitionsErrorView(
                message: provider.errorMessage!,
                onRetry: provider.loadCompetitions,
              );
            }

            if (provider.competitions.isEmpty) {
              return const _CompetitionsEmptyView();
            }

            return RefreshIndicator(
              onRefresh: provider.loadCompetitions,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _CompetitionsHeader(),
                    const SizedBox(height: 18),
                    const _SearchBox(),
                    const SizedBox(height: 20),
                    ...provider.competitions.map(
                      (competition) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CompetitionCard(
                          competition: competition,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) {
  final apiService = context.read<FootballApiService>();

  return ChangeNotifierProvider<CompetitionDetailProvider>(
    create: (_) => CompetitionDetailProvider(
      apiService: apiService,
      competitionCode: competition.code,
    )..loadCompetitionDetail(),
    child: CompetitionDetailScreen(
      competitionName: competition.name,
      country: competition.areaName,
      competitionCode: competition.code,
    ),
  );
},
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'Updated recently · Pull to refresh',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CompetitionsHeader extends StatelessWidget {
  const _CompetitionsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GoalLine',
                style: TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Explore competitions',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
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

class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    return const TextField(
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.search_rounded),
        hintText: 'Search leagues, countries, teams',
      ),
    );
  }
}

class _CompetitionCard extends StatelessWidget {
  const _CompetitionCard({
    required this.competition,
    required this.onTap,
  });

  final CompetitionModel competition;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final matchdayText = competition.currentMatchday == 0
        ? 'Current season'
        : 'Matchday ${competition.currentMatchday}';

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      competition.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${competition.areaName} · ${competition.type} · $matchdayText',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompetitionsLoadingView extends StatelessWidget {
  const _CompetitionsLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CompetitionsHeader(),
          SizedBox(height: 18),
          _SkeletonBox(height: 52),
          SizedBox(height: 20),
          _SkeletonBox(height: 82),
          SizedBox(height: 12),
          _SkeletonBox(height: 82),
          SizedBox(height: 12),
          _SkeletonBox(height: 82),
          SizedBox(height: 12),
          _SkeletonBox(height: 82),
        ],
      ),
    );
  }
}

class _CompetitionsErrorView extends StatelessWidget {
  const _CompetitionsErrorView({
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
                'Could not load competitions',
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

class _CompetitionsEmptyView extends StatelessWidget {
  const _CompetitionsEmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(22),
        child: Text(
          'No competitions found.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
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