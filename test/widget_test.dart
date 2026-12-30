import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fitrack/main.dart';
import 'package:fitrack/models/exercise.dart';
import 'package:fitrack/models/workout_log.dart';
import 'package:fitrack/services/api_service.dart';

ApiService _createMockApiService() {
  final mockClient = MockClient((request) async {
    final path = request.url.path;

    if (path.endsWith('/exercisecategory/')) {
      return http.Response(
        jsonEncode({
          'count': 2,
          'next': null,
          'previous': null,
          'results': [
            {'id': 11, 'name': 'Chest'},
            {'id': 10, 'name': 'Abs'},
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (path.endsWith('/exerciseinfo/73/')) {
      return http.Response(
        jsonEncode({
          'id': 73,
          'category': {'id': 11, 'name': 'Chest'},
          'muscles': [
            {'id': 4, 'name': 'Pectoralis major', 'name_en': 'Chest'},
          ],
          'muscles_secondary': [
            {'id': 5, 'name': 'Triceps brachii', 'name_en': 'Triceps'},
          ],
          'equipment': [
            {'id': 1, 'name': 'Barbell'},
          ],
          'license_author': 'sistab2',
          'images': [],
          'translations': [
            {
              'id': 192,
              'language': 2,
              'name': 'Bench Press',
              'description':
                  '<ol><li>Sehpaya sırt üstü uzanın.</li><li>Barı kontrollü indirip kaldırın.</li></ol>',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (path.endsWith('/exerciseinfo/41/')) {
      return http.Response(
        jsonEncode({
          'id': 41,
          'category': {'id': 10, 'name': 'Abs'},
          'muscles': [
            {'id': 6, 'name': 'Rectus abdominis', 'name_en': 'Abs'},
          ],
          'muscles_secondary': [],
          'equipment': [],
          'images': [],
          'translations': [
            {
              'id': 310,
              'language': 2,
              'name': 'Plank',
              'description':
                  '<ol><li>Ön kollarınız üzerinde pozisyon alın.</li><li>Gövdenizi düz tutarak bekleyin.</li></ol>',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (path.endsWith('/exerciseinfo/')) {
      final category = request.url.queryParameters['category'];
      final allItems = [
        {
          'id': 73,
          'category': {'id': 11, 'name': 'Chest'},
          'muscles': [
            {'id': 4, 'name': 'Pectoralis major', 'name_en': 'Chest'},
          ],
          'muscles_secondary': [],
          'equipment': [
            {'id': 1, 'name': 'Barbell'},
          ],
          'images': [],
          'translations': [
            {
              'id': 192,
              'language': 2,
              'name': 'Bench Press',
              'description': '<p>Temel göğüs egzersizi.</p>',
            },
          ],
        },
        {
          'id': 41,
          'category': {'id': 10, 'name': 'Abs'},
          'muscles': [
            {'id': 6, 'name': 'Rectus abdominis', 'name_en': 'Abs'},
          ],
          'muscles_secondary': [],
          'equipment': [],
          'images': [],
          'translations': [
            {
              'id': 310,
              'language': 2,
              'name': 'Plank',
              'description': '<p>Karın dayanıklılık egzersizi.</p>',
            },
          ],
        },
      ];

      final filtered = category == null
          ? allItems
          : allItems
              .where(
                (item) =>
                    (item['category'] as Map<String, dynamic>)['id']
                        .toString() ==
                    category,
              )
              .toList();

      return http.Response(
        jsonEncode({
          'count': filtered.length,
          'next': null,
          'previous': null,
          'results': filtered,
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    return http.Response('{"detail":"Not found."}', 404);
  });

  return ApiService(client: mockClient);
}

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

  testWidgets(
      'FitTrack ana ekran, API egzersizleri, detay, favori senkronizasyonu ve istatistik akışı',
      (WidgetTester tester) async {
    await tester.pumpWidget(FitTrackApp(apiService: _createMockApiService()));

    // Ana Ekran
    expect(find.text('FitTrack – Ana Ekran'), findsOneWidget);
    expect(find.text('Günlük Su Takibi'), findsOneWidget);

    // Egzersiz Kütüphanesi sekmesine geçiş ve API yüklemesi
    await tester.tap(find.text('Egzersizler'));
    await tester.pumpAndSettle();
    expect(find.text('Egzersiz Kütüphanesi'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Bench Press'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Plank'), findsOneWidget);

    // Debounce'lu arama filtresi testi
    await tester.enterText(find.byType(TextField), 'Plank');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    final plankTile = find.widgetWithText(ListTile, 'Plank');
    expect(plankTile, findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Bench Press'), findsNothing);

    // Detay ekranına geçiş (GET /exerciseinfo/41/)
    await tester.tap(plankTile);
    await tester.pumpAndSettle();
    expect(find.text('Çalıştırılan Kas Grupları'), findsOneWidget);
    expect(find.text('Antrenman Programıma Ekle'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Nasıl Yapılır?'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Nasıl Yapılır?'), findsOneWidget);

    // Detay ekranından favoriye ekle
    await tester.tap(find.byTooltip('Favorilere ekle'));
    await tester.pumpAndSettle();

    // Geri dön
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Egzersiz Kütüphanesi'), findsOneWidget);

    // Ana Ekrana dön ve favorinin ortak Provider ile yansıdığını doğrula
    await tester.tap(find.text('Ana Ekran'));
    await tester.pumpAndSettle();
    expect(find.text('Favori Egzersizlerim'), findsOneWidget);
    expect(find.text('Plank'), findsOneWidget);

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
