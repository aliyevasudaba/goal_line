import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/services/football_api_service.dart';
import 'features/competitions/providers/competitions_provider.dart';
import 'features/favorites/providers/favorites_provider.dart';
import 'features/home/providers/home_provider.dart';
import 'features/splash/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  runApp(const GoalLineApp());
}

class GoalLineApp extends StatelessWidget {
  const GoalLineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider<FootballApiService>(
      create: (_) => FootballApiService(),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<CompetitionsProvider>(
            create: (context) {
              return CompetitionsProvider(
                context.read<FootballApiService>(),
              )..loadCompetitions();
            },
          ),
          ChangeNotifierProvider<HomeProvider>(
            create: (context) {
              return HomeProvider(
                context.read<FootballApiService>(),
              )..loadMatches();
            },
          ),
          ChangeNotifierProvider<FavoritesProvider>(
            create: (_) {
              return FavoritesProvider()..loadFavorites();
            },
          ),
        ],
        child: MaterialApp(
          title: 'GoalLine',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}