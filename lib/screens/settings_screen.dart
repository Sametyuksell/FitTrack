import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_preferences_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _waterGoalController;

  @override
  void initState() {
    super.initState();
    final initialGoal = context.read<AppPreferencesProvider>().waterGoalMl;
    _waterGoalController = TextEditingController(text: initialGoal.toString());
  }

  @override
  void dispose() {
    _waterGoalController.dispose();
    super.dispose();
  }

  void _updateGoal() {
    final parsed = int.tryParse(_waterGoalController.text.trim());
    if (parsed != null &&
        context.read<AppPreferencesProvider>().updateWaterGoal(parsed)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Günlük su hedefi $parsed ml olarak güncellendi.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Lütfen 500 ml ile 10000 ml arasında geçerli bir değer girin.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<AppPreferencesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil ve Ayarlar'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            leading: CircleAvatar(
              radius: 26,
              child: Icon(Icons.person, size: 28),
            ),
            title: Text(
              'FitTrack Kullanıcısı',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text('Grup: NiğDELİler'),
          ),
          const Divider(height: 32),
          SwitchListTile(
            title: const Text('Karanlık Tema'),
            subtitle:
                const Text('Uygulama görünümünü açık/koyu olarak değiştir'),
            secondary: Icon(
              prefs.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            value: prefs.isDarkMode,
            onChanged: (val) =>
                context.read<AppPreferencesProvider>().setDarkMode(val),
          ),
          const Divider(height: 32),
          const Text(
            'Günlük Su Hedefi (ml)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _waterGoalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    suffixText: 'ml',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _updateGoal,
                child: const Text('Kaydet'),
              ),
            ],
          ),
          const Divider(height: 32),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ListTile(
              leading: Icon(Icons.cloud_outlined),
              title: Text(
                'Veri Kaynağı: wger REST API',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'https://wger.de/api/v2 • Aşama 2 REST API & Provider sürümü',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
