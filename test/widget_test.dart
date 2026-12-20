import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitrack/main.dart';
import 'package:fitrack/models/exercise.dart';
import 'package:fitrack/models/workout_log.dart';

void main() {
  test('Exercise JSON dönüşümü doğru çalışır', () {
    const exercise = Exercise(
      id: 'ex_test',
      name: 'Bench Press',
      muscleGroup: 'Göğüs',
      equipment: 'Barbell',
      difficulty: 'Orta',
      description: 'Temel göğüs egzersizi',
      instructions: ['Adım 1', 'Adım 2'],
      isFavorite: true,
    );

    final json = exercise.toJson();
    final restored = Exercise.fromJson(json);

    expect(restored.id, exercise.id);
    expect(restored.name, exercise.name);
    expect(restored.muscleGroup, exercise.muscleGroup);
    expect(restored.instructions.length, 2);
    expect(restored.isFavorite, isTrue);
  });

  test('WorkoutLog JSON dönüşümü doğru çalışır', () {
    final now = DateTime(2026, 12, 20, 14, 30);
    final log = WorkoutLog(
      id: 'wl_test',
      title: 'Squat',
      muscleGroup: 'Bacak',
      sets: 4,
      reps: 10,
      weight: 60.0,
      notes: 'İyi form',
      isCompleted: true,
      date: now,
    );

    final restored = WorkoutLog.fromJson(log.toJson());
    expect(restored.id, log.id);
    expect(restored.title, 'Squat');
    expect(restored.totalVolume, 2400.0);
    expect(restored.isCompleted, isTrue);
  });

  testWidgets('FitTrack ana ekran, egzersizler, detay ve istatistik akışı',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitTrackApp());

    // Ana Ekran
    expect(find.text('FitTrack – Ana Ekran'), findsOneWidget);
    expect(find.text('Günlük Su Takibi'), findsOneWidget);

    // Egzersiz Kütüphanesi sekmesine geçiş
    await tester.tap(find.text('Egzersizler'));
    await tester.pumpAndSettle();
    expect(find.text('Egzersiz Kütüphanesi'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);

    // Arama filtresi testi
    await tester.enterText(find.byType(TextField), 'Plank');
    await tester.pumpAndSettle();
    final plankTile = find.widgetWithText(ListTile, 'Plank');
    expect(plankTile, findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Bench Press'), findsNothing);

    // Detay ekranına geçiş
    await tester.tap(plankTile);
    await tester.pumpAndSettle();
    expect(find.text('Nasıl Yapılır?'), findsOneWidget);
    expect(find.text('Antrenman Programıma Ekle'), findsOneWidget);

    // Geri dön
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Egzersiz Kütüphanesi'), findsOneWidget);

    // İstatistik sekmesine geçiş
    await tester.tap(find.text('İstatistik'));
    await tester.pumpAndSettle();
    expect(find.text('İstatistikler ve Geçmiş'), findsOneWidget);
    expect(find.text('Haftalık Antrenman Grafiği'), findsOneWidget);

    // Aylık görünüme geçiş
    await tester.tap(find.text('Aylık'));
    await tester.pumpAndSettle();
    expect(find.text('Aylık Antrenman Grafiği'), findsOneWidget);

    // Ayarlar sekmesine geçiş
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('Profil ve Ayarlar'), findsOneWidget);
  });
}
