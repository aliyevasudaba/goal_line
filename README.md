# GoalLine

GoalLine is a Flutter mobile app for football live scores, fixtures, results, standings, top scorers, and favorite teams.

The app uses the football-data.org API and is designed as a portfolio-level Flutter project with real API integration, caching, dark UI, and local favorites.

## Features

- Dark premium football UI
- Splash screen
- Bottom navigation
- Real competitions from API
- Today, yesterday, and tomorrow matches
- Match detail screen
- Competition detail screen
  - Standings
  - Fixtures
  - Results
  - Scorers
- Team detail screen
  - Team info
  - Crest/logo
  - Recent results
  - Upcoming matches
- Favorite teams
- Local favorites storage with SharedPreferences
- Basic API response caching
- Clear cache option in Settings
- Error, loading, and empty states

## Tech Stack

- Flutter
- Dart
- Provider
- Dio
- SharedPreferences
- flutter_dotenv
- cached_network_image
- flutter_svg
- football-data.org API

## API Setup

Create a `.env` file in the project root:

```env
FOOTBALL_API_KEY=your_api_key_here
FOOTBALL_BASE_URL=https://api.football-data.org/v4