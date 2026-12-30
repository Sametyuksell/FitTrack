import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/app_preferences_provider.dart';
import 'providers/fitness_provider.dart';
import 'screens/main_navigation_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const FitTrackApp());
}

class FitTrackApp extends StatelessWidget {
  final ApiService? apiService;

  const FitTrackApp({super.key, this.apiService});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF1B365D);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FitnessProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(create: (_) => AppPreferencesProvider()),
      ],
      child: Consumer<AppPreferencesProvider>(
        builder: (context, prefs, _) {
          return MaterialApp(
            title: 'FitTrack',
            debugShowCheckedModeBanner: false,
            themeMode: prefs.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: seedColor,
                brightness: Brightness.dark,
              ),
            ),
            home: const MainNavigationScreen(),
          );
        },
      ),
    );
  }
}
