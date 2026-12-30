import 'package:flutter/foundation.dart';

/// Tema tercihi, günlük su tüketimi ve su hedefi gibi birden fazla ekranın
/// ortaklaşa kullandığı kullanıcı tercihlerini yöneten Provider sınıfı.
class AppPreferencesProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  int _dailyWaterMl = 1000;
  int _waterGoalMl = 2500;

  bool get isDarkMode => _isDarkMode;
  int get dailyWaterMl => _dailyWaterMl;
  int get waterGoalMl => _waterGoalMl;

  double get waterProgress =>
      _waterGoalMl <= 0 ? 0.0 : (_dailyWaterMl / _waterGoalMl).clamp(0.0, 1.0);

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void addWater([int amountMl = 250]) {
    if (amountMl <= 0) return;
    _dailyWaterMl += amountMl;
    notifyListeners();
  }

  void removeWater([int amountMl = 250]) {
    if (amountMl <= 0 || _dailyWaterMl <= 0) return;
    _dailyWaterMl = (_dailyWaterMl - amountMl).clamp(0, 20000);
    notifyListeners();
  }

  bool updateWaterGoal(int newGoalMl) {
    if (newGoalMl < 500 || newGoalMl > 10000) return false;
    if (_waterGoalMl == newGoalMl) return true;
    _waterGoalMl = newGoalMl;
    notifyListeners();
    return true;
  }
}
