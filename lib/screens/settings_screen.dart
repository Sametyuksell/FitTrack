import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final int waterGoalMl;
  final ValueChanged<int> onWaterGoalChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.waterGoalMl,
    required this.onWaterGoalChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _waterGoalController;

  @override
  void initState() {
    super.initState();
    _waterGoalController =
        TextEditingController(text: widget.waterGoalMl.toString());
  }

  @override
  void dispose() {
    _waterGoalController.dispose();
    super.dispose();
  }

  void _updateGoal() {
    final parsed = int.tryParse(_waterGoalController.text.trim());
    if (parsed != null && parsed >= 500) {
      widget.onWaterGoalChanged(parsed);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Günlük su hedefi $parsed ml olarak güncellendi.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen en az 500 ml geçerli bir değer girin.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
            subtitle: const Text('Uygulama görünümünü açık/koyu olarak değiştir'),
            secondary: Icon(
              widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged,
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
        ],
      ),
    );
  }
}