import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/fitness_provider.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  runApp(const FitTrackApp());
}

class FitTrackApp extends StatefulWidget {
  const FitTrackApp({super.key});

  @override
  State<FitTrackApp> createState() => _FitTrackAppState();
}

class _FitTrackAppState extends State<FitTrackApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF1B365D);

    return ChangeNotifierProvider(
      create: (_) => FitnessProvider(),
      child: MaterialApp(
        title: 'FitTrack',
        debugShowCheckedModeBanner: false,
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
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
        home: MainNavigationScreen(
          isDarkMode: _isDarkMode,
          onThemeChanged: (val) {
            setState(() => _isDarkMode = val);
          },
        ),
      ),
    );
  }
}