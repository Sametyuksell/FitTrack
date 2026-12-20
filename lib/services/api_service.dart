import '../models/exercise.dart';
import 'mock_data_service.dart';

/// REST API istemci servisi (Aşama 2 hazırlığı).
///
/// Planlanan birincil kaynak: wger Workout Manager REST API (`https://wger.de/api/v2/`).
/// Aşama 1 kapsamında çevrimdışı/geçici veri akışı [MockDataService] üzerinden sağlanır;
/// Aşama 2'de `http` paketi eklenerek gerçek HTTP GET istekleri ve JSON ayrıştırma
/// ([Exercise.fromJson]) bu sınıfta etkinleştirilecektir.
class ApiService {
  static const String baseUrl = 'https://wger.de/api/v2';

  Future<List<Exercise>> fetchExercises() async {
    // Aşama 1: Mock veri sağlayıcısından egzersiz listesi döndürülür.
    return MockDataService.getExercises();
  }

  Future<List<Exercise>> fetchExercisesByMuscleGroup(String muscleGroup) async {
    final exercises = await fetchExercises();
    if (muscleGroup == 'Tümü' || muscleGroup.isEmpty) {
      return exercises;
    }
    return exercises
        .where((e) => e.muscleGroup.toLowerCase() == muscleGroup.toLowerCase())
        .toList();
  }
}
